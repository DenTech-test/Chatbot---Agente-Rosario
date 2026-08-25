# Índice del flujo: Cerebro del agente

## Visión global

Este flujo es el "cerebro" del bot: recibe los datos que le manda el flujo "Recepción de mensajes" (mensaje, teléfono, conversación), resuelve quién escribe (cliente o dentista), arma el contexto (historial + fecha/hora real), genera la respuesta con un AI Agent, y la manda de vuelta a Chatwoot dividida en varios mensajes cortos con pausas entre cada uno, para simular una conversación humana. Empieza en `Llamada de recepción` y termina en `HTTP Request` (dentro de un loop por cada mensaje de la respuesta).

Fuente de verdad (al momento de archivar, 2026-07-25): `Cerebro del agente(7).json` — de los tres exports conservados en esta carpeta (`(4)`, `(6)`, `(7)`), el de número más alto es siempre el más reciente/vigente. `(4)` es previo a la existencia del nodo `Guardar respuesta del agente`; `(6)` y `(7)` ya lo incluyen con la query de INSERT corregida (sin el bug del `-` de más, ver `nodes/16-guardar-respuesta-del-agente.md`). Los tres se conservan como historial de versiones, no se borran.

## Nodos principales

**Resolución de identidad del cliente**
- `01-llamada-de-recepcion.md` → entrada del sub-workflow, recibe los datos de "Recepción de mensajes".
- `02-buscar-cliente-por-telefono.md` → busca si el número ya está en `clientes`.
- `03-cliente-existe.md` → bifurca según si el cliente ya existe o es nuevo.
- `04-crear-cliente-nuevo.md` → da de alta el cliente si no existía.

**Persistencia — historial de conversación**
- `05-traer-historial-de-conversacion.md` → trae hasta 10 mensajes previos de Postgres.
- `06-guardar-mensaje-del-usuario.md` → guarda el mensaje actual del usuario (corre después de `Preparar entrada`, ver nota de reordenamiento en Conexiones).
- `16-guardar-respuesta-del-agente.md` → guarda la respuesta del bot (rama en paralelo desde `AI Agent`), para que el historial quede completo de los dos lados.

**Preparación del contexto para el AI Agent**
- `07-preparar-entrada.md` → arma el input completo del agente (mensaje, rol, historial en texto, fecha/hora real). Corre entre `Traer historial de conversacion` y `Guardar mensaje del usuario`.

**Generación de la respuesta del bot**
- `08-openai-chat-model.md` → modelo de lenguaje (`gpt-4.1-mini` desde 2026-07-27, antes `gpt-4o-mini`) conectado al agente.
- `09-ai-agent.md` → genera la respuesta según el system prompt (tono, reglas de negocio), con 4 tools de turnos conectadas (desde 2026-07-26) y memoria nativa `Postgres Chat Memory` (desde 2026-07-27).

**Formateo de la respuesta para WhatsApp**
- `10-sanitizar-formato.md` → convierte markdown a formato WhatsApp.
- `11-dividir-respuestas.md` → separa la respuesta en mensajes cortos (patrón multi-mensaje humanizado).
- `12-limpiar-mensajes.md` → recorta espacios y descarta mensajes vacíos.

**Envío de la respuesta**
- `13-loop-over-items.md` → procesa los mensajes de a uno.
- `14-esperar-2-segundos.md` → pausa entre cada mensaje enviado.
- `15-http-request.md` → manda cada mensaje a la API de Chatwoot.

## Conexiones y lógica

### Resolución de identidad del cliente

- **`Llamada de recepción` → `Buscar cliente por telefono`**
  - **Razón**: antes de generar cualquier respuesta, hay que saber quién escribe (cliente conocido o nuevo, y su rol).
  - **Lógica**: pasa los datos del trigger sin modificar.

- **`Buscar cliente por telefono` → `Cliente existe`**
  - **Razón**: decidir si hace falta dar de alta al cliente antes de continuar.
  - **Lógica**: `SELECT id, nombre, rol FROM clientes WHERE numero = $1`.

`Cliente existe` bifurca el flujo:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (TRUE) | `id !== undefined` (cliente ya existe) | `Traer historial de conversacion` |
| Output 1 (FALSE) | `id === undefined` (cliente nuevo) | `Crear cliente nuevo` |

- **`Cliente existe` (FALSE) → `Crear cliente nuevo`**
  - **Razón**: persistir al cliente nuevo con `rol: 'cliente'` antes de seguir (los dentistas se dan de alta manualmente).
  - **Lógica**: `INSERT INTO clientes (numero, nombre, rol) VALUES ($1, $2, 'cliente') RETURNING id, nombre, rol`.

- **`Crear cliente nuevo` → `Traer historial de conversacion`**
  - **Razón**: converge con la rama del cliente existente — a partir de acá el flujo es el mismo sin importar si el cliente era nuevo o no.
  - **Lógica**: pasa el resultado del INSERT.

### Persistencia — historial de conversación

- **`Traer historial de conversacion` → `Preparar entrada`**
  - **Razón**: primero se lee el historial *previo* (sin el mensaje actual), y se consolida directo en `Preparar entrada` — así el nodo que guarda el mensaje actual (`Guardar mensaje del usuario`) queda después, recibiendo un solo item en vez de correr una vez por cada fila del historial (ver nota de reordenamiento abajo).
  - **Lógica**: `SELECT contenido, rol FROM mensajes_historial WHERE conversation_id = $1 ORDER BY created_at DESC LIMIT 10` (N=10, confirmado 2026-07-25).

### Preparación del contexto y generación de la respuesta

- **`Preparar entrada` → `Guardar mensaje del usuario`**
  - **Razón**: `Preparar entrada` consolida las hasta 10 filas de historial a un solo item; recién ahí conviene persistir el mensaje actual, para que el INSERT corra una sola vez (no una vez por fila de historial).
  - **Lógica**: arma el objeto de contexto completo (ver más abajo) y lo pasa de largo.

- **`Guardar mensaje del usuario` → `AI Agent`**
  - **Razón**: dejar persistido el mensaje actual antes de generar la respuesta, para que quede en el historial de la próxima vez. Gracias a `Always Output Data`, el objeto de contexto armado por `Preparar entrada` sigue de largo hacia el agente (el INSERT en sí no tiene `RETURNING`).
  - **Lógica**: `INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido) VALUES ($1, $2, 'user', $3)`.
  - **Nota de reordenamiento (2026-07-25)**: `Preparar entrada` y `Guardar mensaje del usuario` intercambiaron posición respecto al diseño original — antes iba `Traer historial → Guardar mensaje del usuario → Preparar entrada`, lo que hacía que el INSERT del mensaje del usuario se ejecutara una vez por cada fila de historial (hasta 10 duplicados). Ver `06-guardar-mensaje-del-usuario.md` para el detalle del bug y el fix.

- **`OpenAI Chat Model` (ai_languageModel) → `AI Agent`**
  - **Razón**: provee el modelo de lenguaje (`gpt-4o-mini`) que el agente usa para generar texto — conexión especial de LangChain, no es parte del flujo `main`.
  - **Lógica**: N/A (solo expone el modelo configurado).

- **`AI Agent` → `Sanitizar formato`** (camino principal) y **`AI Agent` → `Guardar respuesta del agente`** (rama en paralelo)
  - **Razón**: el LLM devuelve markdown estándar; hay que convertirlo al formato de énfasis de WhatsApp antes de dividir/enviar. En paralelo, sin bloquear ni afectar esa respuesta, se guarda la respuesta cruda del agente en `mensajes_historial` con `rol = 'assistant'` — para que el propio agente tenga memoria de lo que dijo en turnos anteriores (antes solo se guardaban los mensajes del usuario, historial de un solo lado).
  - **Lógica**: el agente genera la respuesta según el `systemMessage` (tono rosarino, reglas de negocio — ver bloque "Configuración de IA" en `09-ai-agent.md`). En esta etapa no tiene tools conectadas: para agendar/cambiar/cancelar turnos o ver disponibilidad, deriva al teléfono de la clínica. `Guardar respuesta del agente` corre `INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido) VALUES ($1, $2, 'assistant', $3)` con `$3 = {{ $json.output }}` (texto crudo, antes de sanitizar/dividir) y no tiene conexión de salida (nodo hoja).

### Formateo de la respuesta para WhatsApp

- **`Sanitizar formato` → `Dividir respuestas`**
  - **Razón**: una vez normalizado el formato, hay que separar el texto en mensajes cortos para simular una conversación humana.
  - **Lógica**: `**negrita**` → `*negrita*`, `- ` → `• `.

- **`Dividir respuestas` → `Limpiar mensajes`**
  - **Razón**: descartar fragmentos vacíos que puede haber dejado el split, antes de entrar al loop de envío.
  - **Lógica**: divide el texto por `\n\n+` (doble salto de línea) en N items `{ mensaje, conversationId, accountId }`.

- **`Limpiar mensajes` → `Loop Over Items`**
  - **Razón**: entregar al loop de envío solo mensajes ya limpios (sin espacios sobrantes ni items vacíos).
  - **Lógica**: `trim()` de cada mensaje + filtro de vacíos.

### Envío de la respuesta

`Loop Over Items` controla el envío de a un mensaje por vez:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (done) | ya no quedan mensajes | (sin conectar) |
| Output 1 (loop) | queda al menos un mensaje | `Esperar 2 segundos` |

- **`Loop Over Items` (loop) → `Esperar 2 segundos`**
  - **Razón**: pausar antes de mandar cada mensaje, para que no lleguen todos pegados (delataría que es un bot).
  - **Lógica**: espera fija de 2 segundos.

- **`Esperar 2 segundos` → `HTTP Request` y `Esperar 2 segundos` → `Loop Over Items`** (fan-out desde el mismo output)
  - **Razón**: después de la pausa, dos cosas pasan en paralelo — se manda el mensaje actual (`HTTP Request`) y se le pide al loop el siguiente item (`Loop Over Items`). A diferencia del caso de `Recepción de mensajes` (`Merge`, ver ese índice), acá las dos ramas no vuelven a converger en un nodo común más adelante, así que este fan-out no genera el problema de doble ejecución.
  - **Lógica**: sin transformación de datos, solo enrutamiento.

- **`HTTP Request`**
  - **Razón**: entrega real del mensaje al cliente vía la API de Chatwoot.
  - **Lógica**: `POST /api/v1/accounts/{account_id}/conversations/{conversation_id}/messages` con `{ content: mensaje }`. Nodo final de esta rama — sin conexión saliente.

## Estado actual del flujo

- **Implementados**: resolución de identidad, historial de auditoría en Postgres de doble vía (usuario y agente, ya no es la fuente de contexto del LLM), memoria nativa de chat (`Postgres Chat Memory`), generación de respuesta con AI Agent con 4 tools conectadas (Consultar disponibilidad, Agendar turno, Consultar mis turnos, Cancelar turno), formateo y envío multi-mensaje a Chatwoot — 16 nodos "de flujo" + 4 tools + 1 nodo de memoria documentados (parcialmente, ver `node-list.md` para el detalle de qué nota falta escribir) en `nodos/nodos-cerebro-del-agente/` (más 1 Sticky Note en el canvas, solo anotación visual).
- **En desarrollo**: ronda de pruebas end-to-end de "Consultar disponibilidad" y "Agendar turno" con los fixes del 2026-07-27 (memoria, parámetros de tools, `Query Replacement`) — ver `today's plan/latest.md` para el estado exacto y lo que falta probar.
- **Pendientes**:
  - Terminar de probar el flujo completo de reserva (dentista → tratamiento → disponibilidad → agendar) con todos los fixes de hoy aplicados juntos.
  - Revocar `GRANT CREATE ON SCHEMA public TO n8n_app` (dado temporalmente para que `Postgres Chat Memory` pudiera crear su tabla) y reemplazarlo por permisos puntuales sobre `n8n_chat_histories`, una vez cerrada la ronda de pruebas — ver `09-ai-agent.md` para el SQL exacto.
  - Conectar "Reagendar turno" (todavía no tiene tool ni workflow n8n armado) y el workflow `Calendario - Recordatorios`.
  - Escribir notas de nodo individuales para las 4 tools y `Postgres Chat Memory` (hoy documentadas solo dentro de `09-ai-agent.md`, no como nota propia — ver `node-list.md`).
  - Limpiar la query muerta de `Traer historial de conversacion` (trae 10 filas de `mensajes_historial` en cada mensaje pero `Preparar entrada` nunca la referencia — corregido el detalle en `09-ai-agent.md`, quedaba mal descripto ahí como si el campo muerto estuviera en `Preparar entrada`) — borrar el nodo o conectar su resultado a algo, a definir con Dueño.
  - Reemplazar los datos genéricos de la clínica (nombre, dirección, horarios, teléfono, tratamientos reales) en el `systemMessage` del `AI Agent` por los reales de Dentech/Clínica Rosaio.

## Historial de cambios

- 2026-07-24: Creación del archivo siguiendo la plantilla de `guías de escritura/2. index/readme-index.md`, a partir de `flows/Cerebro/Cerebro del agente(4).json` (único flujo activo dentro de `flows/Cerebro/`).
- 2026-07-24: Corregido bug en `Crear cliente nuevo` (key `'nombre '` con espacio de más, hacía que los clientes nuevos quedaran guardados con `nombre = NULL`) — ver `nodos/nodos-cerebro-del-agente/04-crear-cliente-nuevo.md`.
- 2026-07-25: Confirmado N=10 en `Traer historial de conversacion` (ya no es pendiente). Agregado el nodo `Guardar respuesta del agente` (rama en paralelo desde `AI Agent`, guarda la respuesta del bot en `mensajes_historial`). Reordenados `Traer historial de conversacion → Preparar entrada → Guardar mensaje del usuario → AI Agent` (antes `Traer historial → Guardar mensaje del usuario → Preparar entrada → AI Agent`) para arreglar un bug de mensajes duplicados. Corregido bug de `rol` undefined para clientes nuevos en `Preparar entrada` — ver notas de nodo `05`, `06`, `07`, `09` y `16` para el detalle de cada fix.
- 2026-07-25: Corregido bug de sintaxis SQL en `Guardar respuesta del agente` (carácter `-` de más al final de la query, rompía el INSERT en cada respuesta) — detectado vía los avisos reales del nuevo Error Workflow ("Notificación de errores"), ver `nodos/nodos-cerebro-del-agente/16-guardar-respuesta-del-agente.md`.
- 2026-07-26: Conectadas 4 tools de turnos (`Call 'Consultar disponibilidad'`, `Call 'Agendar turno'`, `Call 'Consultar mis turnos'`, `Call 'Cancelar turno'`) al `AI Agent`, y actualizado el `systemMessage` para reflejar las nuevas capacidades (dejó de decir "sin herramientas conectadas"). No reflejado en este índice hasta la actualización del día siguiente.
- 2026-07-27: Sesión de pruebas de "Consultar disponibilidad" y "Agendar turno" por chat real — encontrados y corregidos 4 bugs en cadena: (1) `Query Replacement` de Postgres armado como string con comas en vez de array, truncaba mensajes con coma adentro y rompía la memoria manual del agente; (2) falta de memoria nativa — agregado `Postgres Chat Memory` (`ai_memory`) y sacada la línea de `historial` de texto plano del `systemMessage`; (3) permiso `CREATE` faltante en el schema `public` de Supabase para que el nodo de memoria creara su tabla (`GRANT CREATE` temporal, pendiente revocar); (4) parámetros de `Call 'Consultar disponibilidad'`/`Call 'Agendar turno'` en modo vacío en vez de `$fromAI`, y `fecha`/`hora_inicio` sin mapear en Agendar turno. De paso, cambiado el modelo a `gpt-4.1-mini`. Detalle completo en `nodos/nodos-cerebro-del-agente/09-ai-agent.md` y en `today's plan/latest.md`. Ronda de pruebas todavía no cerrada.
- 2026-08-10 (segunda ronda, prompt v7): tono ajustado (ejemplo "te tiro" → "te paso", regla explícita contra verbos de colegueo) y corregido un bug real de expresiones — `{{ $json.nombre }}`/`{{ $json.contextoTemporal }}` en el `systemMessage` resolvían vacíos en producción porque `Edit Fields` solo pasa `conversationId`/`accountId` al `AI Agent`, no el resto de los campos de `Preparar entrada`. Sin `contextoTemporal`, todo el bloque de resolución de fechas ambiguas del prompt no tenía fecha real de la cual partir. Corregido con referencia explícita `$('Preparar entrada').item.json.campo`. Sacadas del `systemMessage` las líneas muertas "Historial de la conversación" y "Mensaje actual". Reglas de ortografía repartidas entre prompt (lo que necesita criterio: más/mas, sí/si, tú/tu, él/el, cuándo/cuando) y `Sanitizar formato` (lo mecánico sin riesgo: `¿`/`¡`, qué/cómo/acá). Detalle completo en `nodos/nodos-cerebro-del-agente/09-ai-agent.md`, `10-sanitizar-formato.md` y `Archivo/cerebro del agente/planes/2026-08-10-2.md`.
