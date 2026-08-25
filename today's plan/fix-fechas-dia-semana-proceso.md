# Proceso de investigación — 2026-08-22

### 1. Ante contradicción día/fecha, el bot siempre pregunta
Fuente: pregunta directa a Dueño vía `AskUserQuestion` (trade-off de producto,
fricción conversacional vs. seguridad — no tiene respuesta técnica objetiva).

### 2. La regla se agrega a los dos prompts, no solo al del Asesor Dentista
Fuente: lectura directa de `prompt de agentes/cerebro/prompt-cerebro.md`
(líneas 427-434 antes del fix) y `prompt de agentes/asesor de
dentista/prompt-asesor-dentista.md` (líneas 103-165 antes del fix) — en
ninguno de los dos existía una regla que cubriera contradicciones en la
entrada del usuario, solo autochequeo de la salida del propio agente
(cerebro) o de datos ya provistos por una tool (asesor dentista).

### 3. Se replica la tabla de "Resolución de fechas ambiguas" en el Asesor Dentista
Fuente: comparación directa de ambos archivos — `prompt-cerebro.md` líneas
436-483 (tabla completa desde v19) vs. `prompt-asesor-dentista.md`, que no
tenía ninguna sección equivalente (confirmado con `Grep` de "Resolución de
fechas" y revisión completa de pipelines 3/5/6, que capturan fecha en texto
libre sin ninguna guía).

### 4. `dia_semana` se agrega a "Consultar disponibilidad" y "Consultar mis turnos"
Fuente: `mcp__n8n-mcp__n8n_get_workflow` en vivo contra la instancia real de
n8n:
- `OiYh8KSPIoyxcnIX` ("Consultar agenda propia"), modo `filtered` sobre el
  nodo "Code in JavaScript" → confirmado que el fix documentado el 17/08 SÍ
  está aplicado (`Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone:
  'UTC' })` sobre `new Date($json.fecha)`).
- `O0HPAy2gzbT3uveh` ("Consultar disponibilidad"), modo `filtered` sobre
  "Calcular slots libres" → confirmado que la función arma `diaSemana`
  (índice numérico) pero nunca lo expone en el `return`.
- `SuvpnwCy2yUryDpF` ("Consultar mis turnos"), modo `full` → confirmado que
  el workflow termina en el nodo Postgres sin ningún Code node después, cero
  procesamiento de `fecha`.
- Contraste adicional: `PG4C3sSwatVgIMjx` ("Cancelar turno"),
  `ffX2QZ5G98mx0J4U` ("Reagendar turno"), `dOYqA4iAM1OVenKT` ("Cancelar
  turno (dentista)") — revisados en modo `structure` para descartar el mismo
  problema; el riesgo ahí es menor porque la fecha que confirman ya fue
  mencionada por el agente en un paso previo (grounded en `Consultar mis
  turnos`/`Consultar agenda propia`), no se investigó más a fondo por no ser
  la fuente del bug de hoy.

### 5. En "Consultar disponibilidad" no se fuerza `timeZone: 'UTC'`
Fuente: lectura del código exacto de "Calcular slots libres" (ver punto 4) —
`fecha` llega ahí como parámetro plano `"YYYY-MM-DD"` del tool call del
agente (confirmado contra la ejecución real `6051`: params `{ fecha:
"2026-08-26", ... }`), a diferencia de "Consultar agenda propia" donde
`$json.fecha` es una columna Postgres serializada como ISO con `Z`
(confirmado en `pickup/handoff/latest.md`, entrada del 17/08: `"fecha":
"2026-08-26T00:00:00.000Z"`). El código ya usa
`new Date(fecha + 'T00:00:00').getDay()` (sin `Z`) para indexar
`HORARIO_ATENCION`, y ese cálculo ya es correcto en producción — razonamiento
propio (no de ninguna fuente externa) que forzar `timeZone: 'UTC'` en el
`Intl.DateTimeFormat` nuevo desacoplaría el nombre del día de esa misma base,
pudiendo introducir un desfasaje si el proceso de n8n no corre en UTC.

## Hallazgos investigados y descartados / dejados fuera

- Ejecución real del bug: `n8n_executions` (`action: list` filtrado por
  workflow/fecha, luego `action: get` con `mode: full`) sobre "Cerebro del
  agente" `5ap95dap1xBGUVTw` → ejecución `6048`; sub-ejecución en "Asesor
  dentista" `ATCmt3cnHKezcwZw` → `6049`; tool call en "Consultar
  disponibilidad" → `6051`. Texto exacto del usuario y de la respuesta del
  bot tomados de ahí, no de la memoria de Dueño (que recordaba "miércoles"
  en la respuesta del bot; el texto real dice "jueves 26" — el bot repitió
  el error, no lo corrigió a medias).
- `Verificar grounding` (nodo de "Cerebro del agente"): confirmado que no
  está conectado en la rama `rol === "dentista"` — descartado de este fix
  porque ya es el tema del plan abierto `today's plan/cambio-prompt-
  agente.md` (memoria `project_plan_cambio_prompt_agente`), Dueño pidió
  explícitamente no mezclar esa discusión con otras.
- Horario de atención incompleto en "Calcular slots libres" (solo
  martes/miércoles/jueves): preguntado directamente a Dueño vía
  `AskUserQuestion` — confirmado a propósito para las pruebas actuales, no
  se toca.
