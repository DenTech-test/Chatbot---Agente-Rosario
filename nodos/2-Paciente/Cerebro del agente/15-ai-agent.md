# Nodo 15: AI Agent

- **ID en n8n**: `5985527e-ef54-416d-a623-1217b5a1ff22`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: `@n8n/n8n-nodes-langchain.agent`, v3.1.
- **Nombre visible**: AI Agent
- **Grupo funcional**: 2-Paciente — Cerebro del agente.
- **Estado**: Productivo.

- **Descripción**: Genera la respuesta del paciente. Prompt con escalón 4b publicado: secciones por idioma desde `Preparar entrada.L`. Incluye el pipeline 10 «Consultar precios» y su herramienta; informa precios solo cuando el paciente los pide. Conserva las reglas de reagendar y derivar de v39. Las reglas incorporadas por la tanda 3 y la Ronda 1 figuran en el historial.

- **Rol en el sistema**: Decisión 3: pasar cliente_id permite elegir al dentista del paciente. El motivo debe resumir su pedido sin diagnosticar; la respuesta no promete resolución ni plazo porque el aviso se ejecuta aparte.

- **Credenciales**:
  - N/A.

- **Entradas**: Ítem de Edit Fields con `conversationId`, `accountId` y notas de renegociación; el texto lee `Preparar entrada.chatInput`. Los subnodos adjuntan modelo, memoria y ocho tools.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "promptType": "define",
  "text": "={{ $('Preparar entrada').item.json.chatInput }}",
  "options": {
    "systemMessage": "Referencia del cuerpo: prompt de agentes/cerebro/prompt-cerebro.md; secciones variables: Preparar entrada.L (escalón 4b)"
  }
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ $('Preparar entrada').item.json.chatInput }}
```


**Interpolaciones publicadas del escalón 4b:**

```text
{{ $('Preparar entrada').item.json.L.identidad }}
{{ $('Preparar entrada').item.json.L.datos }}
{{ $('Preparar entrada').item.json.L.tablas }}
{{ $('Preparar entrada').item.json.L.fechas }}
{{ $('Preparar entrada').item.json.L.tono }}
{{ $('Preparar entrada').item.json.L.ejemplos }}
{{ $('Preparar entrada').item.json.L.capa }}
```

`L.capa` se inserta inmediatamente antes de `## Contexto de esta conversación`. Solo `pt-BR` activa la capa portuguesa: traduce resultados y ejemplos sin alterar nombres de herramientas ni sentinels; `es-AR` conserva el texto español y su capa vacía. El parámetro `text` no cambia. Los bloques completos viven en `06-preparar-entrada.md`.

Las seis secciones variables son identidad, datos de la clínica, tablas, fechas, tono y ejemplos. No se modificó `AI Agent(reintento)`.

- **Comportamiento**: Genera la respuesta del paciente con las secciones por idioma del escalón 4b. Conserva la consulta del nombre solo cuando falta y la confirmación conjunta del reagendo, incorporadas por la tanda 3. Pipeline 5: deriva con un motivo breve en palabras del paciente sin diagnosticar; dice que pasó la consulta a un dentista, sin prometer resolución ni plazo. En el pipeline 4, paso 4, consulta disponibilidad con `dentista_id`, `tratamiento_id` y `excluir_turno_id = id` del turno devuelto por "Consultar mis turnos" en este mismo mensaje (paso 1), aunque lo haya sacado otra persona o en otra conversación; nunca los toma de la memoria del chat.

- **Salidas**: `{ output: string }`, que puede contener `NO_RESPONDER`. Los destinos y sus índices figuran uno por uno abajo.

- **Precios (v40)**: Pipeline 10 nuevo; el índice, «Datos de la clínica», el ruteo 0 y el pipeline 6 remiten a él. Solo consulta si el paciente pide precios. Si pide precio y turno, resuelve el precio y sigue el pipeline 2 en la misma respuesta. Si pregunta por un turno existente, primero consulta sus turnos para identificar tratamiento y dentista; pregunta si hay ambigüedad. Usa los importes textuales de la tool sin cuentas, redondeos ni cambios. Con dentista elegido prioriza su precio y luego el general si `cubre_a_todos`; sin dentista usa precio común o rango. Sin cobertura general identifica los dentistas a los que aplica; si varía, da el rango sin enumerarlos. Un precio «desde» o rango sin tope lleva la aclaración de que el precio final lo confirma el dentista; un fijo no. La lista completa sigue en texto corrido. Precio faltante (`sin_precio` o falta del precio pedido), descuentos, obras sociales, cuotas y presupuesto particular van al pipeline 5. El pipeline 4 mantiene los IDs de la consulta del mismo mensaje y el 5 conserva la derivación sin diagnóstico ni promesas.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `OpenAI Chat Model` | `ai_languageModel` / 0 | `AI Agent` / 0 |
  | `Call 'Agendar turno'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Consultar mis turnos'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Cancelar turno'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Consultar disponibilidad'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Postgres Chat Memory` | `ai_memory` / 0 | `AI Agent` / 0 |
  | `Call 'Reagendar turno'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Derivar a dentista'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Edit Fields` | `main` / 0 | `AI Agent` / 0 |
  | `Call 'Guardar nombre completo'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Consultar precios'` | `ai_tool` / 0 | `AI Agent` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `AI Agent` | `main` / 0 | `Filtrar cierre` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - AI Agent sale directamente a Filtrar cierre. La cadena de verificación de grounding y AI Agent(reintento) permanece desconectada; no valida esta respuesta.
  - N/A.

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): SystemMessage interpola secciones `L` y `L.capa`; herramientas, conexiones y entrada de texto sin cambios. Publicado `5bedaa38-8674-45d1-9bf5-7c258da01516` = borrador; `updatedAt: 2026-11-10T11:24:34.753Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-10-20: Horarios por dentista desde horarios_atencion, mediante la vista horarios_atencion_texto y Traer horarios de atención. Solo mostrar_a_pacientes; si no atiende el día, lo distingue de agenda sin lugar. Sin días cargados deriva. Publicado v41; horario variable y sin {{HORARIO}}. Actualización documental, sin modificar prompt.
  - 2026-10-08 (tanda 3; publicado el 09/10): v35. Pipelines 0/1 piden
    nombre completo solo si falta. Pipeline 5 incluye pedidos de stock o
    corrección interna y distingue derivar de haber resuelto o guardado el
    pedido, sin prometer plazos. Pipeline 4 chequea disponibilidad antes de
    una sola confirmación conjunta del turno y el nuevo horario; con un
    único turno y destino ya indicado no pregunta aparte cuál mover.
  - 2026-10-09 (Ronda 1): v36. Pipeline 5 ofrece buscar turno al derivar una
    pregunta por un dato faltante o una duda clínica; omite esa pregunta
    ante reclamos o pedidos ajenos al paciente. Pipeline 6 manda los datos
    no cargados al pipeline 5 sin inventarlos. Es el alcance histórico de
    esta ronda: el texto vigente incorpora cambios posteriores con cierre
    propio. Leído el publicado el 2026-10-19 con n8n-nativo: prompt **v41**,
    publicado = borrador, `updatedAt` `2026-10-18T19:29:03.895Z`. Versión
    identificada por cotejo del cuerpo con el texto armado local; n8n no
    incluye el encabezado de versión. Solo se documenta aquí esta tanda y
    la Ronda 1; no se audita el resto del workflow.
  - 2026-10-18: prompt v40 y tool `Call 'Consultar precios'` (nota 40). Leídos ambos nodos y sus conexiones con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-18T17:21:11.434Z`. Mantenimiento puntual, sin auditoría del resto del workflow.
  - 2026-10-16 (tema 46 + nombre del asistente): prompt v39. Incorpora {{NOMBRE_ASISTENTE}}: solo lo dice si el paciente pregunta cómo se llama; no se presenta ni firma, para evitar un saludo de contestador automático. Verificado el `systemMessage` con n8n-nativo: publicado = borrador; `updatedAt` `2026-10-16T20:23:45.429Z`.
  - 2026-10-16: `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md` (tema 48); prompt v38, pipeline 4 paso 4: los tres IDs para consultar disponibilidad salen de "Consultar mis turnos" de ese mismo mensaje, nunca de la memoria. Nodo leído del respaldo `respaldos-n8n/5ap95dap1xBGUVTw-2026-10-16-1328.json`, igual al publicado según el encargo; `updatedAt` de n8n-nativo: 2026-10-16T16:27:20.540Z.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z). Documentó
    — por error — la salida como conectada a `Verificar grounding`.
  - 2026-09-24 (L5b, corrección post-auditoría): corregido — la salida real
    va a `Filtrar cierre`; la cadena de verificación de grounding sigue
    desconectada. Verificado contra n8n de nuevo (modo `structure`).
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `systemMessage` con la regla 5 nueva (`motivo: "turno_no_encontrado"`) y la excepción en la regla 4 (v33). Revisada contra n8n (updatedAt 2026-10-03T00:02:34.978Z); tools y conexiones sin cambios.
  - 2026-10-03 (`Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md`): `systemMessage` pasa a la v34 (pipeline 9 "Consultar mis turnos", encuadre de cierre en Tono, uso de `sin_turnos` y `dia_semana`). Solo cambió el prompt (updatedAt 2026-10-03T04:07:41.441Z); no se releyó el resto del workflow.
  - 2026-10-12: tanda-renegociacion; Genera la respuesta del paciente. Prompt v37, pipeline 5: deriva con un motivo breve en palabras del paciente sin diagnosticar; dice que pasó la consulta a un dentista, sin prometer resolución ni plazo. Decisión 3: pasar cliente_id permite elegir al dentista del paciente. El motivo debe resumir su pedido sin diagnosticar; la respuesta no promete resolución ni plazo porque el aviso se ejecuta aparte. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:40.213Z`.

## Configuración de IA

- **Modelo**: `gpt-5.6-terra`, vía OpenAI Chat Model.
- **Temperature / parámetros de generación**: `{"promptCacheKey": "cerebro"}`.
- **System prompt**: `prompt de agentes/cerebro/prompt-cerebro.md` (referencia histórica v41, leída el 2026-10-19). El publicado del 4b compone ese cuerpo con las secciones de `Preparar entrada.L` documentadas arriba; no debe reconstruirse solo con la referencia histórica.
- **Tools adjuntas**: `Call 'Agendar turno'` (reservar), `Call 'Consultar mis turnos'` (turnos vigentes), `Call 'Cancelar turno'` (cancelar), `Call 'Consultar disponibilidad'` (horarios libres), `Call 'Reagendar turno'` (mover turno), `Call 'Derivar a dentista'` (derivar), `Call 'Guardar nombre completo'` (guardar nombre), `Call 'Consultar precios'` (importes por tratamiento); consultar cada nota para su contrato.
- **Memoria / contexto**: `Postgres Chat Memory`, configuración publicada:

```json
{
  "sessionIdType": "customKey",
  "sessionKey": "={{ $json.conversationId.toString() }}",
  "contextWindowLength": 15
}
```

## Horario por dentista — publicado v41

Horarios por dentista desde horarios_atencion, mediante la vista horarios_atencion_texto y Traer horarios de atención. Solo mostrar_a_pacientes; si no atiende el día, lo distingue de agenda sin lugar. Sin días cargados deriva. El horario está en el bloque variable final, `Contexto de esta conversación`; `{{HORARIO}}` salió del cuerpo publicado. La ausencia de ese marcador se comprobó en el `systemMessage` real.

Línea literal del bloque variable:

```text
Horarios de atención (por dentista): {{ $('Traer horarios de atención').first().json.horarios }}
```

- **Referencia del prompt**: `prompt de agentes/cerebro/prompt-cerebro.md` (v41). n8n no incluye el encabezado de versión; la identificación se cruza con el contenido del publicado y la referencia. El cuerpo coincide con la copia local preparada en _para-pegar (comparación de checksum del texto completo, sin modificarla).
- **Lectura**: n8n-nativo, 2026-10-20; `updatedAt` `2026-10-18T19:29:03.895Z`; `activeVersionId` `c2cf24db-1dd7-4a8f-999b-b0a4a470d50c`; publicado = borrador.
- **Ronda 1**: el orden es If sin renegociación (main 1) → Traer horarios de atención → Edit Fields → AI Agent. Edit Fields restaura conversationId/accountId y notas; Postgres Chat Memory usa `={{ $json.conversationId.toString() }}` y Derivar a dentista usa esos IDs desde `$json`. Colocar la consulta justo antes del agente deja solo horarios y rompe esos subnodos.
