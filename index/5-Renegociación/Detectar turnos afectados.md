# Índice del flujo: Detectar turnos afectados

## Visión global

Primer eslabón de la cascada de renegociación (Fase 3): cuando "Bloquear
horario" termina de confirmar un bloqueo, dispara este workflow con los
datos del rango bloqueado. Encuentra los turnos ya `confirmado` que quedan
pisados por ese rango, y por cada uno crea la fila `pendiente` de
`renegociaciones_activas`, ubica al paciente en Chatwoot y arranca
"Renegociación de turno" con un mensaje sintético `[SISTEMA]` — el bot le
escribe primero, sin que el paciente haya mandado nada.

## Nodos principales

- `01-when-executed-by-another-workflow-detectar.md` → recibe el bloqueo
  recién confirmado.
- `02-turnos-afectados.md` → detecta el solapamiento con turnos
  `confirmado`.
- `03-loop-over-items-detectar.md` → procesa los turnos afectados de a
  uno.
- `04-insertar-renegociaciones.md` → crea el estado `pendiente`.
- `05-buscar-contacto-en-chatwoot.md` → ubica al paciente en Chatwoot.
- `06-buscar-conversacion-vigente.md` → ubica su conversación vigente.
- `07-guardar-conversation-id-en-renegociacion.md` → persiste el
  `conversation_id` (para el barrido de vencimiento).
- `08-call-renegociacion-de-turno-detectar.md` → arranca la negociación
  (`es_inicio = true`).

## Conexiones y lógica

### Detección del solapamiento

- **`When Executed by Another Workflow` → `Turnos afectados` → `Loop Over Items`**
  - **Razón**: separar "detectar" de "actuar" — la query de solapamiento
    corre una sola vez, después se procesa cada turno afectado de a uno.
  - **Lógica**: `Turnos afectados` filtra `turnos` por
    `dentista_id`/`fecha`/`estado='confirmado'` con el chequeo de
    solapamiento (`hora_inicio < fin_bloqueo AND hora_fin > inicio_bloqueo`).
    Si no hay filas, el workflow termina ahí sin mandar nada.

### Por cada turno afectado (dentro del loop)

- **`Loop Over Items` → `Insertar renegociaciones` → `Buscar contacto en Chatwoot` → `Buscar conversación vigente` → `Guardar conversation_id en renegociación` → `Call 'Renegociación de turno'` → (vuelta a `Loop Over Items`)**
  - **Razón**: secuencia completa para pasar de "hay un turno pisado" a "el
    paciente recibió un mensaje real por WhatsApp y hay un agente esperando
    su respuesta", persistiendo en el camino todo lo que el barrido de
    vencimiento (`Vencer renegociaciones`) va a necesitar más adelante.
  - **Lógica**: crea el estado `pendiente` primero (para que ya quede
    registrado aunque algo falle después), ubica al contacto y su
    conversación vigente en Chatwoot consultando en el momento (no reusa
    datos guardados), guarda ese `conversation_id` en la fila recién creada
    (de forma no-bloqueante: si falla, el ítem sigue igual — ver nota 07),
    y arranca "Renegociación de turno" con `es_inicio = true` y un
    `content` sintético `[SISTEMA]`.

## Estado actual del flujo

- **Implementados**: los 8 nodos, activo y en producción en n8n (id
  `QQNHlE4sFH5Lt74l`), probado de punta a punta el 2026-08-11 (turno `38`,
  `renegociaciones_activas.id=12`).
- **En desarrollo**: ninguno.
- **Pendientes**: ninguno propio de este workflow — ver "A confirmar con
  Dueño" del node-list-sistema.md para lo que queda abierto en
  "Renegociación de turno" y "Vencer renegociaciones".

## Historial de cambios

- 2026-08-11: diseño y construcción completa (plan
  `today's plan/renegociacion-turnos.md`, ya archivado en
  `Archivo/Renegociación de turno/planes/2026-08-11.md`).
- 2026-08-11: sumado `t.tratamiento_id` a `Turnos afectados` y
  `dentista_id`/`tratamiento_id` a `Call 'Renegociación de turno'` (paso 7
  del plan original, fix de un bug real).
- 2026-08-11: prueba end-to-end en producción exitosa.
- 2026-09-08 (`today's plan/plan maestro de mejora/renegociacion-vencida.md`,
  Parte A): nodo nuevo `Guardar conversation_id en renegociación`,
  intercalado entre `Buscar conversación vigente` y
  `Call 'Renegociación de turno'`.
- 2026-09-24: índice reescrito en `index/5-Renegociación/` (estructura nueva
  del L7). El índice viejo combinado (`index/index-Renegociación de
  turno.md`) cubría los 5 workflows de la Fase 3 en un solo archivo; este
  cubre solo este workflow. Notas renumeradas de `02-08` a `01-08` (el L0
  las había movido sin renumerar) y agregada la nota 07, que no existía.
