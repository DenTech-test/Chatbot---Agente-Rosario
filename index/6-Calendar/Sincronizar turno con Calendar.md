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
hablar directo con la API de Google Calendar.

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

## Conexiones y lógica

### Entrada y lectura del turno

- **`When Executed by Another Workflow` → `Traer turno completo`**
  - **Razón**: el sub-workflow no confía en los datos que le mande el
    llamador (solo `turno_id`) — vuelve a leer el turno completo desde
    Supabase para evitar condiciones de carrera.
  - **Lógica**: `JOIN` a `clientes` para traer también el
    `google_calendar_id` del dentista dueño del turno.

- **`Traer turno completo` → `¿estado = 'cancelado'?`**
  - **Razón**: primera bifurcación — decide entre la rama de borrado y la
    rama de crear/actualizar.
  - **Lógica**: compara `estado` contra `'cancelado'` (cualquier otro
    valor, incluido `'error'`, cae en la rama de crear/actualizar).

### Rama de borrado (turno cancelado)

- **`¿estado = 'cancelado'?` (true) → `¿tiene google_event_id?`**
  - **Razón**: no tiene sentido intentar borrar un evento que nunca
    existió.
  - **Lógica**: chequea `google_event_id` no vacío.

  | Rama / output | Condición | Nodo destino |
  |---|---|---|
  | true | `google_event_id` no vacío | `Borrar turno en Google Calendar` |
  | false | `google_event_id` vacío | `Marcar sync exitosa2` (éxito trivial) |

- **`Borrar turno en Google Calendar` → `Marcar sync exitosa3` / `Marcar borrado fallido`**
  - **Razón**: el `DELETE` contra la API de Google puede fallar (evento ya
    borrado del lado de Google, error de red, etc.) — se resuelve con
    `onError: continueErrorOutput` en vez de tirar todo el sub-workflow.
  - **Lógica**: éxito → `sync_exitosa: true`; error → `sync_exitosa: false`
    + `motivo: " No se pudo borrar el evento del calendario"`.

### Rama de crear/actualizar (turno no cancelado)

- **`¿estado = 'cancelado'?` (false) → `¿tiene google_event_id? (confirmado)`**
  - **Razón**: decide si hay un evento existente para actualizar, o si hay
    que crear uno nuevo.
  - **Lógica**: mismo chequeo que la rama de borrado, aplicado del lado
    contrario.

  | Rama / output | Condición | Nodo destino |
  |---|---|---|
  | true | `google_event_id` no vacío | `Actualizar evento` |
  | false | `google_event_id` vacío | `Buscar nombre del paciente` |

- **`Actualizar evento` → `Marcar sync exitosa1` / `Buscar nombre del paciente`**
  - **Razón**: si el `PATCH` del horario falla (por ejemplo, el evento ya
    no existe del lado de Google), el sub-workflow no se rinde — cae a
    crear un evento nuevo desde cero en vez de reintentar indefinidamente
    el `PATCH`.
  - **Lógica**: éxito → `sync_exitosa: true` (`Marcar sync exitosa1`);
    error → converge en `Buscar nombre del paciente`, el mismo nodo al que
    también llega la rama "sin evento previo".

- **`Buscar nombre del paciente` → `Buscar tratamiento` → `Crear turno en Google Calendar1`**
  - **Razón**: el evento nuevo necesita un `summary` armado con el nombre
    del paciente y del tratamiento — dos consultas secuenciales antes del
    `POST`.
  - **Lógica**: cada una trae un `nombre` de una tabla distinta
    (`clientes`, `tratamientos`).

- **`Crear turno en Google Calendar1` → `Guardar google_event_id` → `Marcar sync exitosa` / `Marcar sync fallida`**
  - **Razón**: si el `POST` funciona, hay que guardar el `id` del evento
    nuevo en `turnos.google_event_id` antes de responder éxito — si no se
    guarda, la próxima sincronización de este turno lo trataría otra vez
    como "sin evento" y crearía un duplicado.
  - **Lógica**: éxito → `UPDATE turnos SET google_event_id = ...` →
    `sync_exitosa: true`; error → `sync_exitosa: false` (sin `motivo`, a
    diferencia de la rama de borrado — ver `17-marcar-sync-fallida.md`).

## Estado actual del flujo

- **Implementados**: los 17 nodos, activo y en producción en n8n (id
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
