# Índice del flujo: Agendar turno

## Visión global

Sub-workflow de n8n invocado por "Cerebro del agente" como tool para
confirmar un turno nuevo. Revalida que el horario siga disponible, calcula
la hora de fin según la duración del tratamiento, inserta el turno en la
tabla `turnos` con estado `confirmado`, y sincroniza el evento en el
Google Calendar del dentista correspondiente.

## Nodos principales

- `01-trigger.md` → recibe `cliente_id`, `dentista_id`, `tratamiento_id`, `fecha`, `hora_inicio` desde Cerebro del agente.
- `02-revalidar-slot-libre.md` → revalida en DB que el horario sigue libre.
- `03-slot-libre-if.md` → bifurca según disponibilidad.
- `04-responder-no-disponible.md` → responde error si el slot ya no está libre.
- `05-duracion-tratamiento.md` → trae duración y nombre del tratamiento.
- `06-calcular-hora-fin.md` → calcula `hora_fin` sumando duración a `hora_inicio`.
- `07-insertar-turno.md` → inserta el turno en la tabla `turnos` (estado `confirmado`).
- `08-buscar-calendario-dentista.md` → trae el `google_calendar_id` del dentista.
- `09-buscar-nombre-paciente.md` → trae el nombre del cliente/paciente.
- `10-crear-turno-google-calendar.md` → crea el evento en Google Calendar (HTTP Request).
- `11-guardar-google-event-id.md` → guarda el `google_event_id` en el turno.
- `12-create-an-event-deprecado.md` → nodo nativo de Google Calendar, desconectado/deprecado, reemplazado por el nodo 10.

## Conexiones y lógica

### Validación de disponibilidad

- **`Agendar turno` (trigger) → `Revalidar slot libre`**
  - **Razón**: antes de tocar nada, hay que confirmar que el horario sigue libre — pudo haberse ocupado entre que el cliente consultó disponibilidad y confirmó el turno.
  - **Lógica**: consulta si existe un turno `confirmado` para ese dentista
    (o para otro dentista que comparta su `consultorio_id`, desde
    2026-08-23) en esa fecha/hora exacta.

- **`Revalidar slot libre` → `¿Slot libre?`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa el booleano `ocupado` devuelto por la query.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `ocupado == true` | `Responder no dispobible` |
| Output 1 (false) | `ocupado == false` | `Duración del tratamiento` |

- **`¿Slot libre?` → `Responder no dispobible`** (rama true)
  - **Razón**: cortar el flujo temprano si el horario ya no está disponible, sin llegar a tocar la base de datos de turnos.
  - **Lógica**: arma una respuesta fija de error para que el agente se la comunique al cliente.

### Cálculo y persistencia del turno

- **`¿Slot libre?` → `Duración del tratamiento`** (rama false)
  - **Razón**: para calcular `hora_fin` hace falta saber cuánto dura el tratamiento.
  - **Lógica**: trae `duracion_minutos` y `nombre` del tratamiento solicitado.

- **`Duración del tratamiento` → `Calcular hora_fin`**
  - **Razón**: el cálculo de horario de fin es lógica pura, no requiere otra consulta a DB.
  - **Lógica**: convierte `hora_inicio` a minutos, suma la duración, reconvierte a `HH:MM`.

- **`Calcular hora_fin` → `Insertar turno`**
  - **Razón**: con `hora_inicio` y `hora_fin` calculados, ya se puede persistir el turno.
  - **Lógica**: insert (sin matching de `id`, siempre crea fila nueva) con estado `confirmado`.

### Sincronización con Google Calendar

- **`Insertar turno` → `Buscar calendario del dentista`**
  - **Razón**: hace falta el `google_calendar_id` del dentista para saber en qué calendario crear el evento.
  - **Lógica**: consulta `clientes` (tabla compartida entre dentistas y pacientes) filtrando por `dentista_id`.

- **`Buscar calendario del dentista` → `Buscar nombre del paciente`**
  - **Razón**: el título del evento de Google Calendar necesita el nombre del paciente.
  - **Lógica**: consulta `clientes` filtrando por `cliente_id`.

- **`Buscar nombre del paciente` → `Crear turno en Google Calendar`**
  - **Razón**: con calendario, nombre de paciente, nombre de tratamiento y horarios ya resueltos, se puede crear el evento.
  - **Lógica**: POST directo a la API REST de Google Calendar (`events.insert`), no usa el nodo nativo.

- **`Crear turno en Google Calendar` → `Guardar google_event_id`**
  - **Razón**: hay que guardar la referencia al evento de Google para poder editarlo/cancelarlo después.
  - **Lógica**: update de la fila del turno con el `id` del evento devuelto por la API.

### Nodo desconectado

- **`Create an event`** — nodo nativo de Google Calendar (v1.3), sin conexiones entrantes ni salientes. Reemplazado por `Crear turno en Google Calendar` (HTTP Request) por el bug 400 del nodo nativo. Se mantiene en el canvas sin borrar.

## Estado actual del flujo

- **Implementados**: los 12 nodos, activo y en producción en n8n (id `mzjO31ZGj9opz0d4`).
- **En desarrollo**: ninguno.
- **Pendientes**: ninguno.

## Historial de cambios

- 2026-08-07: Documentación inicial, junto con "Cancelar turno", bajo un
  índice compartido `index-Calendario.md` que agrupaba ambos sub-workflows
  del flujo de turnos.
- 2026-08-07: Separado en su propio índice independiente — el agrupador
  "Calendario" se descartó porque no reflejaba cómo se terminó organizando
  el proyecto (cada sub-workflow de turnos se documenta y archiva por
  separado, igual que cualquier otro flujo).
- 2026-08-23: `Revalidar slot libre` ahora cruza también contra turnos de
  otro dentista que comparta `consultorio_id` (Dentista A/Dentista B) — ver
  `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`.
