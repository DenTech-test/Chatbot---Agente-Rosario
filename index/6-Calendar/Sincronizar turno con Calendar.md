# Índice del flujo: Sincronizar turno con Calendar

## Visión global

Sub-workflow compartido que centraliza toda la integración con Google
Calendar (crear, actualizar, borrar eventos) para los workflows que tocan
un `turno`. Recibe solo un `turno_id`, vuelve a leer el estado real del
turno desde Supabase, y decide sola qué operación de Calendar corresponde:
borrar el evento (turno cancelado), actualizar el horario de un evento
existente (turno reprogramado), o crear un evento nuevo (turno sin evento
previo, o cuya actualización falló). Reemplazó a los bloques de nodos que
"Agendar turno", "Reagendar turno" y "Cancelar turno" tenían antes para
hablar directo con la API de Google Calendar. Con 0 filas devuelve
`{ sync_exitosa: false, motivo: "turno_no_encontrado" }` sin llamar a Google.

## Nodos principales

- `01-when-executed-by-another-workflow.md` → recibe `turno_id`.
- `02-traer-turno-completo.md` → trae el turno completo (estado, horario,
  `google_event_id`, calendario del dentista).
- `03-estado-cancelado-if.md` → bifurca entre "borrar" y "crear/actualizar".
- `04-tiene-google-event-id-if.md` → dentro de "borrar", decide si hay algo
  que borrar.
- `05-borrar-turno-en-google-calendar.md` → `DELETE` del evento.
- `06-marcar-sync-exitosa3.md` → éxito, tras borrar.
- `07-marcar-borrado-fallido.md` → error, el `DELETE` falló.
- `08-marcar-sync-exitosa2.md` → éxito, no había nada que borrar.
- `09-tiene-google-event-id-confirmado-if.md` → dentro de
  "crear/actualizar", decide si hay un evento existente.
- `10-actualizar-evento.md` → `PATCH` del horario del evento existente.
- `11-marcar-sync-exitosa1.md` → éxito, tras actualizar.
- `12-buscar-nombre-del-paciente.md` → primer dato para el título del
  evento nuevo.
- `13-buscar-tratamiento.md` → segundo dato para el título del evento
  nuevo.
- `14-crear-turno-en-google-calendar1.md` → `POST` del evento nuevo.
- `15-guardar-google-event-id.md` → guarda el `id` del evento nuevo en
  `turnos`.
- `16-marcar-sync-exitosa.md` → éxito, tras crear y guardar.
- `17-marcar-sync-fallida.md` → error, la creación también falló.

- `18-turno-encontrado-if.md` → Comprueba que el SELECT devolvió un `id` antes de elegir una operación de Calendar.
- `19-marcar-turno-no-encontrado.md` → Devuelve una respuesta explícita cuando la consulta no encontró el turno.

## Conexiones y lógica

### Entrada y existencia del turno

- **`When Executed by Another Workflow` → `Traer turno completo`** (Output 0, entrada 0)
  - **Razón**: Lee el turno y el calendario del dentista con el `turno_id` recibido.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Traer turno completo` → `¿Turno encontrado?`** (Output 0, entrada 0)
  - **Razón**: `alwaysOutputData: true` entrega `{}` con 0 filas; la guarda usa `number exists` sobre `$json.id`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`¿Turno encontrado?` → `¿estado = 'cancelado'?`** (Output 0, entrada 0)
  - **Razón**: Solo llega un turno encontrado; compara `estado` con `cancelado`.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿Turno encontrado?` → `Marcar turno no encontrado`** (Output 1, entrada 0)
  - **Razón**: Sin `id`: devuelve `{ sync_exitosa: false, motivo: "turno_no_encontrado" }` y no llama a Calendar.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

### Decisión por estado y borrado

- **`¿estado = 'cancelado'?` → `¿tiene google_event_id?`** (Output 0, entrada 0)
  - **Razón**: Turno cancelado: comprueba si hay un evento para borrar.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿estado = 'cancelado'?` → `¿tiene google_event_id? (confirmado)`** (Output 1, entrada 0)
  - **Razón**: Turno no cancelado: comprueba si hay un evento previo para actualizar.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

- **`¿tiene google_event_id?` → `Borrar turno en Google Calendar`** (Output 0, entrada 0)
  - **Razón**: Con evento: DELETE; tiene reintentos y salida de error.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿tiene google_event_id?` → `Marcar sync exitosa2`** (Output 1, entrada 0)
  - **Razón**: Sin evento que borrar: devuelve `sync_exitosa: true`.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

- **`Borrar turno en Google Calendar` → `Marcar sync exitosa3`** (Output 0, entrada 0)
  - **Razón**: DELETE exitoso: devuelve `sync_exitosa: true`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Borrar turno en Google Calendar` → `Marcar borrado fallido`** (Output 1, entrada 0)
  - **Razón**: Error del DELETE: devuelve `sync_exitosa: false` y `motivo: " No se pudo borrar el evento del calendario"`.
  - **Lógica**: salida de error; pasa el ítem al destino indicado.

### Actualización o creación

- **`¿tiene google_event_id? (confirmado)` → `Actualizar evento`** (Output 0, entrada 0)
  - **Razón**: Con evento previo: PATCH del horario; tiene reintentos y salida de error.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿tiene google_event_id? (confirmado)` → `Buscar nombre del paciente`** (Output 1, entrada 0)
  - **Razón**: Sin evento previo o tras un PATCH fallido: consulta el nombre del paciente.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

- **`Actualizar evento` → `Marcar sync exitosa1`** (Output 0, entrada 0)
  - **Razón**: PATCH exitoso: devuelve `sync_exitosa: true`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Actualizar evento` → `Buscar nombre del paciente`** (Output 1, entrada 0)
  - **Razón**: Sin evento previo o tras un PATCH fallido: consulta el nombre del paciente.
  - **Lógica**: salida de error; pasa el ítem al destino indicado.

- **`Buscar nombre del paciente` → `Buscar tratamiento`** (Output 0, entrada 0)
  - **Razón**: Consulta el nombre del tratamiento para armar el título del evento.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Buscar tratamiento` → `Crear turno en Google Calendar1`** (Output 0, entrada 0)
  - **Razón**: POST del evento con título, fecha y horas; tiene reintentos y salida de error.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Crear turno en Google Calendar1` → `Guardar google_event_id`** (Output 0, entrada 0)
  - **Razón**: POST exitoso: guarda el ID del evento en el turno.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Crear turno en Google Calendar1` → `Marcar sync fallida`** (Output 1, entrada 0)
  - **Razón**: Error del POST: devuelve `sync_exitosa: false`.
  - **Lógica**: salida de error; pasa el ítem al destino indicado.

- **`Guardar google_event_id` → `Marcar sync exitosa`** (Output 0, entrada 0)
  - **Razón**: Después de guardar el ID: devuelve `sync_exitosa: true`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

## Estado actual del flujo

- **Implementados**: los 19 nodos, activo y en producción en n8n (id
  `EiYAShjmkhLNSSpj`), invocado hoy por "Agendar turno", "Reagendar turno"
  y "Cancelar turno" (grupo `2-Paciente`, documentados en el L3).
- **En desarrollo**: ninguno.
- **Pendientes**: confirmar si los 3 workflows "(dentista)" (grupo
  `3-Dentista`, L6) también invocan este mismo sub-workflow compartido —
  `Archivo/Integridad Calendar-DB/planes/2026-08-16.md` (Próximos pasos,
  pasos 4-5) sugiere que sí, pero no se confirmó leyendo esos 3 workflows
  en este lote (fuera de alcance del L4). Ver "A confirmar con Dueño" del
  node-list.

## Historial de cambios

- 2026-08-14: workflow creado.
- Antes de 2026-08-16: corregido el bug del `:00` extra en el `dateTime` de
  `Actualizar evento` (ver `Archivo/Integridad Calendar-DB/planes/2026-08-16.md`).
- 2026-09-24: índice escrito por primera vez en `index/6-Calendar/`
  (estructura nueva del L4). No existía documentación previa de este
  workflow en el repo (no estaba en `Archivo/`) — se documentó
  completamente desde cero, verificado contra n8n (updatedAt
  2026-09-06T20:49:08.954Z).
- 2026-10-06 (tanda 1): conexiones contrastadas una por una contra la versión
  publicada `34736c88-4847-4c4e-8d81-5c52860ab4d7` (updatedAt 2026-10-06T22:18:22.282Z);
  nodos nuevos y respuestas para resultados vacíos documentados.
