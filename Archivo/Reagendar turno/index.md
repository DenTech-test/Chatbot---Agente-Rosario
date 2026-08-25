# Índice del flujo: Reagendar turno

## Visión global

Sub-workflow de n8n invocado por "Cerebro del agente" como tool para mover
un turno existente a un nuevo horario. Valida que el turno exista, esté
confirmado y pertenezca al cliente; revalida que el nuevo horario esté
libre; actualiza el turno en la tabla `turnos` (mismo `id`, sin crear fila
nueva); y sincroniza el evento correspondiente en Google Calendar.

## Nodos principales

- `01-trigger.md` → recibe `cliente_id`, `turno_id`, `nueva_fecha`, `nueva_hora_inicio` desde Cerebro del agente.
- `02-traer-turno.md` → busca el turno, valida titularidad y estado `confirmado`.
- `03-if-turno-existe.md` → bifurca según si el turno fue encontrado.
- `04-edit-fields.md` → responde error si el turno no existe/no es del cliente/ya no está confirmado.
- `05-revalidar-slot-libre.md` → revalida en DB que el nuevo horario sigue libre.
- `06-if-slot-libre.md` → bifurca según disponibilidad del nuevo horario.
- `07-horario-no-disponible.md` → responde error si el nuevo horario ya está ocupado.
- `08-duracion-tratamiento.md` → trae la duración del tratamiento del turno original.
- `09-calcular-nueva-hora-fin.md` → calcula `nueva_hora_fin` sumando duración a `nueva_hora_inicio`.
- `10-actualizar-turno.md` → actualiza fecha/hora del turno existente en la tabla `turnos`.
- `11-actualizar-evento.md` → actualiza el horario del evento en Google Calendar (HTTP Request PATCH).

## Conexiones y lógica

### Validación de titularidad del turno

- **`Reagendar turno` (trigger) → `Traer turno`**
  - **Razón**: antes de reagendar hay que confirmar que el turno existe,
    está confirmado y pertenece al cliente que pide el cambio.
  - **Lógica**: join `turnos`/`clientes` filtrando por `id`, `cliente_id` y
    `estado = 'confirmado'`; trae también los datos necesarios para
    revalidar el nuevo horario y actualizar el evento de Google Calendar.

- **`Traer turno` → `If: ¿turno existe?`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa si `dentista_id` vino con valor (turno encontrado) o
    vacío (no encontrado/no autorizado).

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `dentista_id` no vacío (turno encontrado) | `Revalidar slot libre` |
| Output 1 (false) | `dentista_id` vacío (turno no encontrado) | `Edit Fields` |

- **`If: ¿turno existe?` → `Edit Fields`** (rama false)
  - **Razón**: cortar el flujo temprano si el turno no es válido para
    reagendar, sin llegar a revalidar horarios ni tocar Google Calendar.
  - **Lógica**: arma una respuesta fija de error para que el agente se la
    comunique al cliente.

### Validación de disponibilidad del nuevo horario

- **`If: ¿turno existe?` → `Revalidar slot libre`** (rama true)
  - **Razón**: el horario pedido para el nuevo día pudo haberse ocupado
    entre que el cliente lo consultó y confirmó el cambio.
  - **Lógica**: consulta si existe otro turno `confirmado` del mismo
    dentista (o de otro que comparta su `consultorio_id`, desde 2026-08-23)
    en esa fecha/hora, excluyendo el propio turno (`id <> $4`) para que no
    choque consigo mismo.

- **`Revalidar slot libre` → `If: ¿Slot libre?`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa el booleano `ocupado` devuelto por la query.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `ocupado == true` | `horario no disponible` |
| Output 1 (false) | `ocupado == false` | `Duración del tratamiento` |

- **`If: ¿Slot libre?` → `horario no disponible`** (rama true)
  - **Razón**: cortar el flujo si el nuevo horario ya no está disponible,
    sin tocar base de datos ni Google Calendar.
  - **Lógica**: arma una respuesta fija de error para que el agente se la
    comunique al cliente.

### Cálculo y persistencia del nuevo horario

- **`If: ¿Slot libre?` → `Duración del tratamiento`** (rama false)
  - **Razón**: el tratamiento no cambia al reagendar, pero hace falta su
    duración para calcular la nueva `hora_fin`.
  - **Lógica**: trae `duracion_minutos` del `tratamiento_id` original
    (traído por `Traer turno`).

- **`Duración del tratamiento` → `Calcular nueva_hora_fin`**
  - **Razón**: el cálculo de horario de fin es lógica pura, no requiere otra
    consulta a DB.
  - **Lógica**: convierte `nueva_hora_inicio` a minutos, suma la duración,
    reconvierte a `HH:MM`.

- **`Calcular nueva_hora_fin` → `Actualizar turno`**
  - **Razón**: con `nueva_hora_inicio` y `nueva_hora_fin` calculados, ya se
    puede persistir el cambio.
  - **Lógica**: update de la fila existente (mismo `id`, no crea turno
    nuevo) con la nueva `fecha`, `hora_inicio`, `hora_fin`.

### Sincronización con Google Calendar

- **`Actualizar turno` → `Actualizar evento`**
  - **Razón**: hay que mover el evento en Google Calendar para que el
    calendario del dentista quede consistente con el nuevo horario.
  - **Lógica**: PATCH directo a la API REST de Google Calendar
    (`events.patch`) sobre el `google_event_id` existente, actualizando
    solo `start`/`end`.

## Estado actual del flujo

- **Implementados**: los 11 nodos, activo y en producción en n8n (id `ffX2QZ5G98mx0J4U`).
- **En desarrollo**: ninguno.
- **Pendientes**: ninguno.

## Historial de cambios

- 2026-08-07: Documentación inicial.
- 2026-08-23: `Revalidar slot libre` ahora cruza también contra turnos de
  otro dentista que comparta `consultorio_id` (Dentista A/Dentista B) — ver
  `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`.
