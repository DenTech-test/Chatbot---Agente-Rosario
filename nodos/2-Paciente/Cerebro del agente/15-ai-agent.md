# Nodo 15: AI Agent

- **ID en n8n**: `5985527e-ef54-416d-a623-1217b5a1ff22`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: AI Agent (`@n8n/n8n-nodes-langchain.agent`, v3.1)
- **Nombre visible**: AI Agent
- **Grupo funcional**: Generación de la respuesta del agente de pacientes
- **Estado**: Productivo

- **Descripción**:
  Es el "cerebro" del lado paciente: recibe el mensaje del cliente, su
  identidad, el contexto temporal y las notas de renegociación, y genera la
  respuesta de texto — agendar, cancelar, reagendar, consultar
  disponibilidad, derivar a dentista, etc., vía las tools conectadas.

- **Rol en el sistema**:
  Es el único nodo que decide qué le contesta el bot a un paciente (cuando
  no hay renegociación activa ni el mensaje es de un dentista). Su salida
  va directo a la cola de salida real (`Filtrar cierre`, nodo 32) — la
  cadena de verificación de grounding (nodos 25-31) está armada en el
  canvas pero desconectada, ver "Notas / gotchas".

- **Credenciales**: N/A directamente (usa la credencial del `OpenAI Chat
  Model` conectado).

- **Entradas**:
  - `{ conversationId, accountId, notaRenegociacionPendiente,
    notaRenegociacionVencida }` (main, de `Edit Fields`) + `OpenAI Chat
    Model` (`ai_languageModel`) + `Postgres Chat Memory` (`ai_memory`) + 7
    tools (`ai_tool`, ver "Tools adjuntas"). El `text` del agente lee
    `chatInput` de `Preparar entrada` directo (ver "Parámetros técnicos"),
    no de `Edit Fields`.

- **Parámetros técnicos**:
  - `promptType`: `define`.
  - `text`: `={{ $('Preparar entrada').item.json.chatInput }}`.
  - `options.systemMessage`: ver bloque "Configuración de IA" abajo.

- **Expresiones clave**:
  - `{{ $('Preparar entrada').item.json.chatInput }}` → mensaje actual del
    paciente, tomado de `Preparar entrada` (no de `Edit Fields`, que solo
    propaga 4 campos, ninguno es `chatInput`).
  - Dentro del `systemMessage`, varias referencias a `$('Preparar
    entrada')` y a `$('Edit Fields')` (las dos notas de renegociación) — ver
    el archivo del prompt.

- **Comportamiento**:
  Genera una respuesta en texto siguiendo el `systemMessage` (identidad,
  seguridad, tablas de referencia, resolución de fechas, tono, pipelines de
  acción 0-8). No tiene lógica condicional propia en n8n — toda la lógica
  de negocio vive en el prompt + las tools.

- **Salidas**:
  - `output`: texto de respuesta generado por el modelo (puede ser el
    sentinel `NO_RESPONDER`).
  - Va a: `Filtrar cierre`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Edit Fields` (main), `OpenAI Chat Model`
    (ai_languageModel), `Postgres Chat Memory` (ai_memory), 7 tools
    (ai_tool: `Call 'Agendar turno'`, `Call 'Consultar mis turnos'`, `Call
    'Cancelar turno'`, `Call 'Consultar disponibilidad'`, `Call 'Reagendar
    turno'`, `Call 'Derivar a dentista'`, `Call 'Guardar nombre
    completo'`).
  - Nodo(s) siguiente(s): `Filtrar cierre` (main).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - La salida de este nodo va **directo** a `Filtrar cierre` — la cadena de
    verificación de grounding con reintento (nodos 25-31) está armada en el
    canvas desde el 2026-08-10, pero sigue **desconectada** desde el bypass
    del 2026-08-17 (`futuras mejoras/plan-verificar-grounding.md`):
    confirmado de nuevo el 2026-09-24 (modo `structure`), nada alimenta
    `Verificar grounding`. El L2 de esta documentación había registrado por
    error que la cadena estaba reconectada; corregido en el L5b. Ver
    `today's plan/hallazgos-documentacion.md`, tema 3.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z). Documentó
    — por error — la salida como conectada a `Verificar grounding`.
  - 2026-09-24 (L5b, corrección post-auditoría): corregido — la salida real
    va a `Filtrar cierre`; la cadena de verificación de grounding sigue
    desconectada. Verificado contra n8n de nuevo (modo `structure`).
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `systemMessage` con la regla 5 nueva (`motivo: "turno_no_encontrado"`) y la excepción en la regla 4 (v33). Revisada contra n8n (updatedAt 2026-10-03T00:02:34.978Z); tools y conexiones sin cambios.
  - 2026-10-03 (`Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md`): `systemMessage` pasa a la v34 (pipeline 9 "Consultar mis turnos", encuadre de cierre en Tono, uso de `sin_turnos` y `dia_semana`). Solo cambió el prompt (updatedAt 2026-10-03T04:07:41.441Z); no se releyó el resto del workflow.

---

## Configuración de IA

- **Modelo**: `gpt-5.6-terra` (vía `OpenAI Chat Model`, ver
  `16-openai-chat-model.md`).
- **Temperature / parámetros de generación**: no configurados explícitamente
  (`options: {}` vacío) — ver discrepancia sobre `reasoningEffort` en
  `16-openai-chat-model.md`.
- **System prompt**: puntero a `prompt de agentes/cerebro/prompt-cerebro.md`
  (no se copia acá, ~14.000 caracteres).
  - **Comparación con el archivo de referencia** (paso 5 de la sección 3 del
    plan de documentación, cierra también la verificación 0.1 del Omega):
    las primeras ~15 líneas y las últimas ~10 del `systemMessage` real
    coinciden exactamente con `prompt-cerebro.md` (a partir de la línea 471,
    después del separador `---` que cierra el changelog en la línea 469).
    **No coincide completo**: el archivo (encabezado "v31") declara, en su
    sección "Índice" y como pipeline propio, un punto **"9. Consultar mis
    turnos"** — pero el `systemMessage` real de este nodo no tiene esa
    sección: se detiene en el pipeline "8. Cierre de conversación" y salta
    directo a "## Contexto de esta conversación". El índice real (dentro
    del propio `systemMessage`) es internamente consistente consigo mismo
    (no lista un bullet 9), solo está desactualizado respecto del archivo
    del repo. Ver fila de "Discrepancias" en
    `project status/node-list-sistema.md`.
  - **Cambio del 2026-10-02 (v33, `Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`)**:
    la sección "Regla dura" suma la **regla 5** — si "Cancelar turno" o
    "Reagendar turno" devuelve `motivo: "turno_no_encontrado"`, no es un
    error ni se reintenta: el turno dejó de estar vigente; vuelve a llamar a
    "Consultar mis turnos", le cuenta al paciente que ese turno ya no figura
    y qué turnos tiene ahora (o ninguno), y pregunta cómo seguir. La **regla
    4** (`disponible: false` / `cancelado: false` → contar lo que pasó y
    "ofrecele reintentar en un rato") quedó con la excepción "(salvo el caso
    de la regla 5)". Verificado contra n8n (updatedAt
    2026-10-03T00:02:34.978Z): ambas reglas están en el `systemMessage`
    publicado. (Al 2026-10-02 el resto del prompt publicado todavía no incluía el pipeline 9
    ni el encuadre de cierre en Tono; superado por la v34, abajo.)
  - **Prompt vigente: v34 (2026-10-03, `Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md`)**:
    se subió la v30 que faltaba y el repo y n8n vuelven a coincidir. Suma el
    pipeline 9 "Consultar mis turnos" (con su bullet en el índice), el
    encuadre de cierre en Tono, y el uso de los campos nuevos de la tool:
    `dia_semana` por turno (pipelines 9 y 3 paso 2: el modelo lo nombra sin
    calcularlo) y `sin_turnos` / `mensaje` cuando el paciente no tiene
    turnos. También los ejemplos de horario de "Ejemplos de estilo" usan
    `{{HORARIO}}` entero. Solo cambió el `systemMessage`; tools, conexiones y
    el resto de los parámetros siguen igual. Copia en
    `prompt de agentes/cerebro/prompt-cerebro.md`.
- **Tools adjuntas** (conectadas al puerto `ai_tool`; ver nota propia de  - `Call 'Agendar turno'` → sub-workflow `Agendar turno` (`mzjO31ZGj9opz0d4`).
  - `Call 'Consultar mis turnos'` → sub-workflow `Consultar mis turnos`
    (`SuvpnwCy2yUryDpF`).
  - `Call 'Cancelar turno'` → sub-workflow `Cancelar turno`
    (`PG4C3sSwatVgIMjx`).
  - `Call 'Consultar disponibilidad'` → sub-workflow `Consultar
    disponibilidad` (`O0HPAy2gzbT3uveh`).
  - `Call 'Reagendar turno'` → sub-workflow `Reagendar turno`
    (`ffX2QZ5G98mx0J4U`).
  - `Call 'Derivar a dentista'` → sub-workflow `Derivar a dentista`
    (`z976901fyjbuhaBy`).
  - `Call 'Guardar nombre completo'` → sub-workflow `Guardar nombre
    completo` (`2aHYnB21hGXWIoKQ`).
  - Las 7 tools están conectadas también a `AI Agent(reintento)` (nodo 29).
- **Memoria / contexto**: `Postgres Chat Memory` (nodo 17), `sessionKey =
  {{ $json.conversationId.toString() }}`, `contextWindowLength = 15`.
  Solo conectada a este nodo, no a `AI Agent(reintento)`.
