# Índice del flujo: Cerebro del agente

- **ID del workflow**: `5ap95dap1xBGUVTw`
- **Grupo**: `2-Paciente`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-10-18T19:29:03.895Z; publicado = borrador; 42 nodos reales (incluye Sticky Note), 41 notas de nodos funcionales. Mantenimiento de horario por dentista y Ronda 1, leído el 2026-10-20.

## Visión global

Este es el workflow central del sistema: recibe cada mensaje ya normalizado
que le pasa "Recepción anterior", resuelve la identidad del cliente
(existente o nuevo), decide si quien escribe es paciente o dentista, y —
del lado paciente — si tiene una renegociación de turno activa antes de
llegar al `AI Agent` que genera la respuesta real. La respuesta del `AI
Agent` va **directo** a `Filtrar cierre` antes de sanitizarse a formato
WhatsApp, dividirse en mensajes cortos y enviarse a Chatwoot con una pausa
entre cada uno. Hay una cadena de verificación de grounding con reintento
(nodos 25-31) armada en el canvas, pero **desconectada**: nada la alimenta,
así que nunca se ejecuta (ver "Verificación de grounding" más abajo y
`today's plan/hallazgos-documentacion.md`, tema 3). Empieza en `Llamada de
recepción` (trigger) y termina en `HTTP Request` (envío) y `Execute a SQL
query` (persistencia del historial), ambos nodos hoja.

A nivel workflow, `settings.errorWorkflow` apunta a `Notificación de error`
(`GauPCQRT2vpzfG9C`, grupo `8-Programados`).

## Nodos principales

**Resolución de identidad del cliente**
- `01-llamada-de-recepcion.md` → trigger, entrada desde "Recepción anterior".
- `02-buscar-cliente-por-telefono.md` → busca el cliente por teléfono.
- `03-cliente-existe.md` → bifurca existente/nuevo.
- `04-crear-cliente-nuevo.md` → crea el registro si no existía (rama lateral).

**Preparación del contexto**
- `05-traer-historial-de-conversacion.md` → últimos 10 mensajes (para el reintento).
- `06-preparar-entrada.md` → arma el ítem único que usa el resto del flujo.
- `07-guardar-mensaje-del-usuario.md` → persiste el mensaje entrante.

**Enrutamiento cliente/dentista**
- `08-if-es-dentista.md` → bifurca paciente/dentista.
- `09-call-asesor-dentista.md` → ejecuta "Asesor dentista" (rama dentista).
- `10-filtrar-cierre1.md` → corte `NO_RESPONDER` de la rama dentista.

**Enrutamiento cliente/renegociación (Fase 3)**
- `11-buscar-renegociacion-activa.md` → chequea renegociación pendiente/vencida.
- `12-if-tiene-renegociacion-activa.md` → bifurca a Renegociación o al flujo normal.
- `13-call-renegociacion-de-turno.md` → ejecuta "Renegociación de turno" (rama lateral, terminal).

**Generación de la respuesta (agente de pacientes)**
- [41-traer-horarios-de-atencion.md](<../../nodos/2-Paciente/Cerebro del agente/41-traer-horarios-de-atencion.md>) → consulta horarios visibles antes de Edit Fields.
- `14-edit-fields.md` → arma `conversationId`/`accountId` + notas de renegociación.
- `15-ai-agent.md` → genera la respuesta del agente de pacientes.
- `16-openai-chat-model.md` → modelo de lenguaje (compartido con el reintento).
- `17-postgres-chat-memory.md` → memoria de conversación (solo agente principal).
- `18-call-agendar-turno.md` → tool: agendar turno nuevo.
- `19-call-consultar-mis-turnos.md` → tool: traer turnos vigentes.
- `20-call-cancelar-turno.md` → tool: cancelar turno.
- `21-call-consultar-disponibilidad.md` → tool: horarios libres.
- `22-call-reagendar-turno.md` → tool: reagendar turno.
- `23-call-derivar-a-dentista.md` → tool: derivar a dentista.
- `24-call-guardar-nombre-completo.md` → tool: guardar nombre completo.
- `40-call-consultar-precios.md` → tool: consultar precios por tratamiento, generales o por dentista y rangos.

**Verificación de grounding (con reintento)**
- `25-verificar-grounding.md` → chequea si la respuesta está respaldada por herramienta.
- `26-if-grounded.md` → bifurca ok/reintento.
- `27-if-ya-reintento.md` → bifurca primer intento/ya reintentó.
- `28-preparar-reintento.md` → arma el texto del segundo intento.
- `29-ai-agent-reintento.md` → segundo intento del agente (sin memoria).
- `30-armar-mensaje-de-fallback.md` → mensaje neutro tras agotar el reintento.
- `31-avisar-dentista-verificacion.md` → avisa al dentista del fallo de grounding.

**Detección de fin de conversación**
- `32-filtrar-cierre.md` → corte `NO_RESPONDER` de la rama paciente.

**Persistencia y envío por WhatsApp**
- `33-execute-a-sql-query.md` → guarda la respuesta del agente.
- `34-sanitizar-formato.md` → markdown → formato WhatsApp.
- `35-dividir-respuestas.md` → separa en mensajes cortos.
- `36-limpiar-mensajes.md` → recorta y descarta mensajes vacíos.
- `37-loop-over-items.md` → itera mensaje por mensaje.
- `38-esperar-2-segundos.md` → pausa entre mensajes.
- `39-http-request.md` → envía cada mensaje a Chatwoot.

## Conexiones y lógica

### Resolución de identidad del cliente

- **`Llamada de recepción` → `Buscar cliente por telefono`**
  - **Razón**: primer paso de todo el flujo, resolver quién escribe.
  - **Lógica**: pasa el ítem del trigger sin modificar.

- **`Buscar cliente por telefono` → `Cliente existe`**
  - **Razón**: decidir si hace falta crear el cliente antes de seguir.
  - **Lógica**: `SELECT ... WHERE numero = $1`, `alwaysOutputData` (0 filas → `{}`).

`Cliente existe` bifurca entre cliente existente y cliente nuevo:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | `id !== undefined` | `Traer historial de conversacion` |
| false | `id === undefined` | `Crear cliente nuevo` |

- **`Crear cliente nuevo` → `Traer historial de conversacion`**
  - **Razón**: rama lateral — una vez creado el cliente nuevo, converge al
    mismo punto que la rama de cliente existente.
  - **Lógica**: `INSERT INTO clientes (...) VALUES ($1, $2, 'cliente') RETURNING ...`.

### Preparación del contexto

- **`Traer historial de conversacion` → `Preparar entrada`**
  - **Razón**: el historial reciente hace falta armado antes de construir
    el ítem único del flujo (lo usa `Preparar reintento` más adelante).
  - **Lógica**: `SELECT contenido, rol ... ORDER BY created_at DESC LIMIT 10`.

- **`Preparar entrada` → `Guardar mensaje del usuario`**
  - **Razón**: recién con el ítem único armado (10 campos) se puede
    persistir el mensaje entrante con los datos correctos.
  - **Lógica**: Code node — junta trigger + cliente + fecha/hora de {{CIUDAD}}.

- **`Guardar mensaje del usuario` → `If: ¿es dentista?`**
  - **Razón**: el mensaje se guarda **siempre**, incluso si el agente
    después decide no responder.
  - **Lógica**: `INSERT INTO mensajes_historial (...) VALUES ($1, $2, 'user', $3)`.

### Enrutamiento cliente/dentista

`If: ¿es dentista?` es el punto de bifurcación completa de qué agente responde:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | `rol == "dentista"` | `Call 'Asesor dentista'` |
| false | `rol != "dentista"` | `Buscar renegociación activa` |

- **`Call 'Asesor dentista'` → `Filtrar cierre1`**
  - **Razón**: la respuesta del sub-agente dentista también puede cortarse
    en un cierre de cortesía, con su propio filtro duplicado.
  - **Lógica**: ejecuta el sub-workflow "Asesor dentista" con 7 inputs mapeados; suma `idioma: string` desde `Preparar entrada` (escalón 4b, 2026-11-10), sin cambios de conexión.

- **`Filtrar cierre1` → `Execute a SQL query`, `Sanitizar formato`** (fan-out)
  - **Razón**: converge al mismo destino que la rama paciente, para no
    duplicar la lógica de persistencia/envío.
  - **Lógica**: `output != 'NO_RESPONDER'` dejar pasar.

### Enrutamiento cliente/renegociación (Fase 3)

- **`If: ¿es dentista?` (false) → `Buscar renegociación activa`**
  - **Razón**: antes de llegar al `AI Agent` normal, hay que chequear si
    el paciente tiene una renegociación pendiente o recién vencida.
  - **Lógica**:
    ```sql
    SELECT r.id, r.turno_id, r.dentista_id, t.tratamiento_id,
           r.estado, r.motivo,
           t.fecha, t.hora_inicio,
           to_char(t.fecha, 'YYYY-MM-DD') AS turno_fecha,
           t.hora_inicio                  AS turno_hora,
           den.nombre                     AS dentista_nombre
    FROM renegociaciones_activas r
    JOIN turnos   t   ON t.id  = r.turno_id
    JOIN clientes den ON den.id = r.dentista_id
    WHERE r.cliente_id = $1
      AND (
            r.estado = 'pendiente'
         OR (r.estado = 'vencida' AND r.updated_at > now() - interval '7 days')
      )
    ORDER BY r.created_at DESC
    LIMIT 1
    ```
    Query Replacement: `={{ [$('Preparar entrada').item.json.clienteId] }}`.

- **`Buscar renegociación activa` → `If: ¿tiene renegociación activa?`**
  - **Razón**: traducir la fila (o su ausencia) a una decisión de ruteo.
  - **Lógica**: `alwaysOutputData`, 0 o 1 fila.

`If: ¿tiene renegociación activa?` bifurca entre atender con el agente de
Renegociación o seguir el flujo normal de pacientes:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | `estado === 'pendiente'` | `Call 'Renegociación de turno'` (terminal) |
| false / main 1 | sin fila `pendiente` (vacío, o `vencida`) | `Traer horarios de atención` (input 0) |

### Generación de la respuesta (agente de pacientes)

- **`If: ¿tiene renegociación activa?` → `Traer horarios de atención`** (`main`, output 1 → input 0).
  - **Razón**: la rama sin negociación activa carga el horario variable de los dentistas visibles.
  - **Lógica**: agrega horarios_atencion_texto con mostrar_a_pacientes; siempre devuelve una fila, incluso 'sin horarios cargados'.
- **`Traer horarios de atención` → `Edit Fields`** (`main`, output 0 → input 0).
  - **Razón**: Ronda 1: restaurar los campos del contexto antes del agente.
  - **Lógica**: Edit Fields recupera por nombre conversationId, accountId y las notas de renegociación. El systemMessage v41 lee horarios por nombre desde Traer horarios de atención.

Un nodo justo antes del AI Agent cambia el `$json` que ven sus subnodos: la consulta solo emite horarios, pero Postgres Chat Memory exige conversationId y Derivar a dentista exige conversationId/accountId. Por eso el orden publicado es consulta → Edit Fields → AI Agent; poner consulta después de Edit Fields produjo 'Key parameter is empty'.

- **`Edit Fields` → `AI Agent`** (`main`, output 0 → input 0)
  - **Razón**: antes de entrar al agente, arma un contexto seguro
    (`conversationId`/`accountId`) y las notas de renegociación
    pendiente/vencida que el `systemMessage` interpola.
  - **Lógica**: 4 assignments, 2 fijos y 2 con ternario sobre `estado`.

- **`AI Agent` → `Filtrar cierre`** (main)
  - **Razón**: la respuesta del modelo pasa directo a la detección de cierre
    de conversación. La cadena de verificación de grounding (nodos 25-31)
    está armada pero **desconectada** — no se interpone acá (ver bloque
    "Verificación de grounding" abajo).
  - **Lógica**: `text = {{ $('Preparar entrada').item.json.chatInput }}`, `systemMessage` con prompt completo (ver `prompt de agentes/cerebro/prompt-cerebro.md`).

Conexiones LangChain del `AI Agent` (no son `main`, se cuentan aparte):
`OpenAI Chat Model` → `ai_languageModel` (a `AI Agent` y `AI
Agent(reintento)`); `Postgres Chat Memory` → `ai_memory` (solo a `AI
Agent`); las 7 tools previas (`Call 'Agendar turno'`, `Call 'Consultar mis
turnos'`, `Call 'Cancelar turno'`, `Call 'Consultar disponibilidad'`,
`Call 'Reagendar turno'`, `Call 'Derivar a dentista'`, `Call 'Guardar
nombre completo'`) → `ai_tool` (a los dos agentes, `AI Agent` y `AI
Agent(reintento)`).

Nueva tool (v40), conexiones verificadas una por una en la versión publicada:

- **`Call 'Consultar precios'` → `AI Agent`**: output `ai_tool` 0 → input `ai_tool` 0.
- **`Call 'Consultar precios'` → `AI Agent(reintento)`**: output `ai_tool` 0 → input `ai_tool` 0.

**Razón**: dar precios reales cuando el paciente los pide. **Lógica**: el pipeline 10 pasa `tratamiento_id` (0 para todos), usa los importes formateados sin calcular y elige precio general, del dentista o rango. Precio faltante y presupuestos particulares se derivan por el pipeline 5. El agente principal tiene ahora ocho tools; el enlace al reintento existe dentro de su cadena desconectada. Contrato literal en `nodos/2-Paciente/Cerebro del agente/40-call-consultar-precios.md`.

Contrato de `Call 'Consultar disponibilidad'` (nota `21-call-consultar-disponibilidad.md`):
pasa `dentista_id`, `tratamiento_id`, `fecha` y los opcionales `hora_deseada`,
`excluir_turno_id`, `otros_dentistas_ids` mediante `$fromAI`.
La lista es texto separado por comas (ejemplo `"10,11,12"`), con default vacío.
La respuesta conserva slots del principal y agrega
`hora_deseada_en_otros: [{ dentista_id, disponible }]` solo con hora y otros IDs.
El chequeo cruzado usa ese campo en una llamada. Conexiones verificadas:
output `ai_tool` 0 → `AI Agent`, input 0; output `ai_tool` 0 →
`AI Agent(reintento)`, input 0. Sin recableado.

### Verificación de grounding (con reintento) — desconectada, código muerto

**Ningún nodo del flujo alimenta a `Verificar grounding`** (confirmado
2026-09-24, modo `structure`): `AI Agent` conecta directo a `Filtrar
cierre` (ver arriba), no a `Verificar grounding`. La única conexión de
entrada a `Verificar grounding` es la que cierra el loop, desde `AI
Agent(reintento)` — pero nada dispara ese nodo en primer lugar, porque
`Preparar reintento` (que lo alimenta) tampoco tiene forma de arrancar sin
que `Verificar grounding` haya corrido antes. Es un subgrafo cerrado sobre
sí mismo, inalcanzable desde el resto del workflow: los 7 nodos (25-31)
están completos en el canvas pero nunca se ejecutan. Las conexiones de
abajo documentan cómo está cableado el subgrafo (por si se reconecta), no
un camino que hoy recorra una ejecución real. Ver
`today's plan/hallazgos-documentacion.md`, tema 3.

- **`Verificar grounding` → `If: ¿grounded?`**
  - **Razón**: separar el camino feliz del camino de reintento.
  - **Lógica**: Code — 4 chequeos de texto (disponibilidad, agendado,
    cancelado, reagendado) contra si la tool correspondiente corrió en
    este turno.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | `grounded === true` | `Filtrar cierre` |
| false | `grounded === false` | `If: ¿ya reintentó?` |

`If: ¿ya reintentó?` decide si corresponde un segundo intento o el fallback final:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| false | `esReintento === false` | `Preparar reintento` |
| true | `esReintento === true` | `Armar mensaje de fallback` |

- **`Preparar reintento` → `AI Agent(reintento)`**
  - **Razón**: arma el texto de entrada del segundo intento (historial +
    corrección interna con el motivo del fallo), ya que el reintento no
    tiene memoria de LangChain conectada.
  - **Lógica**: Code — invierte el historial de `Traer historial de
    conversacion` y arma un único string.

- **`AI Agent(reintento)` → `Verificar grounding`** (loop)
  - **Razón**: la segunda respuesta pasa por el mismo chequeo que la
    primera — si vuelve a fallar, `esReintento: true` corta el loop en
    `If: ¿ya reintentó?`.
  - **Lógica**: `text = {{ $json.textoParaReintento }}`, mismas 7 tools,
    `systemMessage` drifteado respecto al de `AI Agent` (ver
    `29-ai-agent-reintento.md`).

- **`Armar mensaje de fallback` → `Filtrar cierre`, `Avisar dentista
  (verificación)`** (fan-out)
  - **Razón**: cuando ni el intento original ni el reintento lograron una
    respuesta respaldada, se manda un mensaje neutro al paciente y se
    avisa a un dentista en paralelo.
  - **Lógica**: Code — elige 1 de 3 mensajes neutros al azar.

### Detección de fin de conversación

- **`AI Agent` → `Filtrar cierre`** (única entrada real hoy)
  - **Razón**: único punto de corte de `NO_RESPONDER` para toda la rama
    paciente.
  - **Lógica**: `output != 'NO_RESPONDER'` deja pasar.

`Filtrar cierre` también recibe, por cableado, de `If: ¿grounded?` (true) y
de `Armar mensaje de fallback` — pero esas dos conexiones son parte del
subgrafo desconectado de "Verificación de grounding" de arriba: nunca
aportan un ítem en una ejecución real, porque nada dispara ese subgrafo.

### Persistencia y envío por WhatsApp

- **`Filtrar cierre` → `Sanitizar formato`, `Execute a SQL query`** (fan-out)
  - **Razón**: mismo destino que recibe la rama dentista desde `Filtrar
    cierre1` — el resto del pipeline de salida es compartido entre ambos
    roles.
  - **Lógica**: fan-out directo, sin transformar.

- **`Sanitizar formato` → `Dividir respuestas`**
  - **Razón**: convertir el markdown del modelo a formato WhatsApp antes
    de dividirlo en mensajes.
  - **Lógica**: negrita `**`→`*`, viñetas, saca `¿`/`¡`, relaja 3 tildes.

- **`Dividir respuestas` → `Limpiar mensajes`**
  - **Razón**: separar el texto en párrafos, cada uno un mensaje.
  - **Lógica**: `split(/\n\n+/)`.

- **`Limpiar mensajes` → `Loop Over Items`** (main, output 0 → input 0)
  - **Razón**: última limpieza antes de iterar.
  - **Lógica**: `.trim()` + filtra vacíos.

`Loop Over Items` itera mensaje por mensaje:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| done (output 0) | lote agotado | (sin conexión) |
| loop (output 1) | quedan ítems | `Esperar 2 segundos` (main, input 0) |

- **`Esperar 2 segundos` → `HTTP Request`** (main, output 0 → input 0)
  - **Razón**: pausar 2 segundos antes de enviar cada mensaje.
  - **Lógica**: `Wait` fijo de 2 segundos.

- **`HTTP Request` → `Loop Over Items`** (main, output 0 → input 0)
  - **Razón**: completar el envío a Chatwoot antes de pedir el siguiente
    mensaje. La tanda 3 quitó el retorno directo de la espera al loop:
    ese fan-out podía recorrer todas las esperas antes de enviar y terminar
    mandando los mensajes juntos y al revés, según la posición de los nodos.
  - **Lógica**: `POST /api/v1/accounts/{account_id}/conversations/{conversation_id}/messages`;
    su respuesta vuelve al loop. La secuencia espera → envío → siguiente
    ítem conserva el orden y una pausa de 2 segundos antes de cada envío,
    para pacientes y dentistas. Si falla el HTTP, se detiene el loop en ese
    mensaje y aplica `errorWorkflow: GauPCQRT2vpzfG9C`.

- **`Execute a SQL query`** (nodo hoja, recibe de `Filtrar cierre1` y
  `Filtrar cierre`)
  - **Razón**: persiste la respuesta del agente en `mensajes_historial`.
  - **Lógica**: `INSERT ... VALUES ($1, $2, 'assistant', $3)`.

## Notas del canvas

- **Sticky Note** (`d7d87779-d4a0-4392-ae3a-474eaafdaae4`): "## DEFINIR — si
  no hay match (cliente nuevo), definir con Dueño qué pasa --> ¿se crea el
  registro acá o lo hace una herramienta del agente más adelante? (queda
  pendiente, no bloquea la estructura base)." — **quedó desactualizada**:
  en la práctica el nodo `Crear cliente nuevo` (04) sí crea el registro
  acá, dentro del flujo principal. Ver `03-cliente-existe.md`.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Consultar precios'` (tool) | Consultar precios (`8zsPQItpmQqBjxc6`) | Precios por tratamiento con importes escritos, cobertura general y por dentista, y rango; `sin_precio` si no hay |
| `Call 'Asesor dentista'` | Asesor dentista (`ATCmt3cnHKezcwZw`) | Generar la respuesta cuando quien escribe es un dentista |
| `Call 'Renegociación de turno'` | Renegociación de turno (`qaIjHARdOqVI2nIt`) | Atender al paciente mientras tiene una renegociación de turno pendiente |
| `Call 'Agendar turno'` (tool) | Agendar turno (`mzjO31ZGj9opz0d4`) | Agendar un turno nuevo |
| `Call 'Consultar mis turnos'` (tool) | Consultar mis turnos (`SuvpnwCy2yUryDpF`) | Traer los turnos vigentes del paciente (cada uno con `dia_semana` e `id`, `dentista_id` y `tratamiento_id` numéricos; si no hay, `{ sin_turnos: true, mensaje }`) |
| `Call 'Cancelar turno'` (tool) | Cancelar turno (`PG4C3sSwatVgIMjx`) | Cancelar un turno existente |
| `Call 'Consultar disponibilidad'` (tool) | Consultar disponibilidad (`O0HPAy2gzbT3uveh`) | Traer horarios libres antes de agendar/reagendar; `otros_dentistas_ids` comprueba la hora pedida con varios dentistas en una llamada |
| `Call 'Reagendar turno'` (tool) | Reagendar turno (`ffX2QZ5G98mx0J4U`) | Reagendar un turno existente |
| `Call 'Derivar a dentista'` (tool) | Derivar a dentista (`z976901fyjbuhaBy`) | Etiquetar la conversación cuando ninguna otra tool resuelve el pedido |
| `Call 'Guardar nombre completo'` (tool) | Guardar nombre completo (`2aHYnB21hGXWIoKQ`) | Guardar el nombre completo de un paciente nuevo |
| `Avisar dentista (verificación)` | Derivar a dentista (`z976901fyjbuhaBy`) | Avisar a un dentista cuando la respuesta no se pudo respaldar ni con el reintento |

## Estado actual del flujo

- **Implementados**: resolución de identidad, enrutamiento
  paciente/dentista, enrutamiento a renegociación, generación de la
  respuesta con 8 tools, sanitizado y envío por WhatsApp — 40 nodos
  funcionales documentados en `nodos/2-Paciente/Cerebro del agente/` (más 1
  Sticky Note, resumida arriba).
- **En desarrollo**: N/A.
- **Pendientes**:
  - La cadena de verificación de grounding con reintento (nodos 25-31) está
    construida pero **desconectada** (confirmado 2026-09-24: `AI Agent` →
    `Filtrar cierre` directo, nada alimenta `Verificar grounding`). Es el
    mismo estado que describe `futuras mejoras/plan-verificar-grounding.md`
    desde el bypass del 2026-08-17 — no hubo reconexión ni cambio de
    estado. Ese plan también sigue listando, como pendiente, un "quinto
    chequeo" en `Verificar grounding` (reagendar/cancelar sin haber llamado
    antes a `Call 'Consultar mis turnos'`) — todavía no está en el código.
    Decisión pendiente del dueño (reconectar tras resolver el bug de
    razonamiento filtrado, o borrar la cadena): ver
    `today's plan/hallazgos-documentacion.md`, tema 3.
  - `AI Agent(reintento)` tiene el `systemMessage` drifteado respecto al
    de `AI Agent` (le falta la sección de seguridad, el pipeline de ruteo,
    y tiene un horario de atención desactualizado) — ver
    `29-ai-agent-reintento.md`.

## Historial de cambios
  - 2026-10-20: Horario por dentista: nodo 41 y conexiones de Ronda 1 verificadas contra publicado; el horario se lee por nombre y Edit Fields mantiene el $json de memoria/tools.

- 2026-10-08 (tanda 3, tema 28; publicado el 09/10): envío en serie.
  Retirada `Esperar 2 segundos` output 0 → `Loop Over Items` input 0;
  conservada `Esperar 2 segundos` output 0 → `HTTP Request` input 0;
  agregada `HTTP Request` output 0 → `Loop Over Items` input 0 (todas main).
  Loop output 1 → espera input 0; done (output 0) sin conexión. Verificado
  el 2026-10-19 con n8n-nativo: publicado = borrador, `updatedAt`
  `2026-10-18T19:29:03.895Z`. Lectura puntual de los nodos del encargo y sus
  conexiones; sin cambios de llamadas entre workflows en esta tanda.

- 2026-10-18: AI Agent con prompt v40 y nueva tool Consultar precios, enlazada a los dos agentes; publicado = borrador, `updatedAt` 2026-10-18T17:21:11.434Z. Solo se releyeron los dos nodos y las conexiones que los involucran.

- 2026-07-24 y siguientes: versiones previas de este índice
  (`index/index-Cerebro del agente.md`), reemplazadas por esta.
- 2026-09-24 (L2, operación `documentacion-flujos.md`): índice reescrito en
  `index/2-Paciente/` con el formato nuevo agrupado por función. Verificado
  nodo por nodo contra `n8n_get_workflow` (updatedAt
  2026-09-10T02:21:58.090Z). Documentó — por error — la cadena de
  verificación de grounding como reconectada; corregido en el L5b.
- 2026-09-24 (L5b, corrección post-auditoría): corregida la conexión real
  de `AI Agent` (va a `Filtrar cierre`, no a `Verificar grounding`) y el
  estado de la cadena de verificación de grounding: sigue **desconectada**
  (nada alimenta a `Verificar grounding`), no reconectada como documentó el
  L2 por error. Verificado de nuevo contra `n8n_get_workflow` modo
  `structure` (35/35 conexiones `main` una por una). Ver
  `today's plan/hallazgos-documentacion.md`, tema 3.
- 2026-09-25 (L9b): copiada completa la query de `Buscar renegociación
  activa` (antes abreviada con `...`), verificada contra n8n modo
  `filtered`.
- 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `systemMessage` del `AI Agent` con la regla 5 nueva (`motivo: "turno_no_encontrado"`, v33) y excepción en la regla 4. Revisado contra n8n (`updatedAt` 2026-10-03T00:02:34.978Z): conexiones sin cambios. El prompt publicado sigue sin el pipeline 9 de la copia del repo (tema 7 de `today's plan/hallazgos-documentacion.md`).

- 2026-10-01: contrato de `Call 'Consultar disponibilidad'` ampliado con
  `otros_dentistas_ids` y `hora_deseada_en_otros`. Documentado el
  2026-10-05 contra ese nodo publicado; no se releyeron los otros 39 nodos.

- 2026-10-16: `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md` (tema 48); actualizada la salida de Consultar mis turnos con los tres IDs numéricos. Conexiones y llamadas sin cambios.
