# Índice del flujo: Consultar disponibilidad

## Visión global

Sub-workflow de n8n invocado por "Cerebro del agente" como tool para
responder qué horarios están libres para un dentista, tratamiento y fecha
dados. Compara el horario de atención de la clínica contra los turnos ya
confirmados ese día y devuelve la lista de slots disponibles.

## Nodos principales

- `01-trigger.md` → recibe `dentista_id`, `tratamiento_id`, `fecha` desde Cerebro del agente.
- `02-turnos-ocupados-del-dia.md` → trae los turnos confirmados de ese dentista/fecha.
- `03-duracion-tratamiento.md` → trae la duración del tratamiento solicitado.
- `04-merge.md` → sincroniza las dos consultas en paralelo antes de calcular.
- `05-calcular-slots-libres.md` → calcula los horarios libres (código JS).

## Conexiones y lógica

### Consulta en paralelo

- **`Consultar disponibilidad` (trigger) → `Turnos ocupados del día` y `Duración del tratamiento`**
  - **Razón**: ambas consultas son independientes entre sí (una mira turnos
    ocupados, la otra la duración del tratamiento), así que corren en
    paralelo para no encadenar tiempos de espera innecesarios.
  - **Lógica**: la primera trae `hora_inicio`/`hora_fin` de turnos
    `confirmado` de ese dentista/fecha **y de cualquier otro dentista que
    comparta su `consultorio_id`** (desde 2026-08-23, ver Historial); la
    segunda trae `duracion_minutos` del tratamiento.

- **`Turnos ocupados del día` → `Merge` (input 0)** / **`Duración del tratamiento` → `Merge` (input 1)**
  - **Razón**: `Calcular slots libres` necesita que ambas consultas hayan
    terminado antes de correr.
  - **Lógica**: `Merge` en modo Combine by Position actúa como barrera de
    sincronización — el nodo de cálculo vuelve a leer los datos originales
    por nombre de nodo, no depende del output combinado del Merge.

### Cálculo de disponibilidad

- **`Merge` → `Calcular slots libres`**
  - **Razón**: con ambas consultas resueltas, se puede calcular qué
    horarios quedan libres.
  - **Lógica**: recorre el horario de atención (09:00–18:00, lunes a
    viernes, hardcodeado en el código) en pasos de 15 minutos, generando
    slots de la duración del tratamiento y descartando los que se solapan
    con turnos ocupados. Si el día no tiene horario de atención definido
    (sábado/domingo), devuelve `slots: []`.

## Estado actual del flujo

- **Implementados**: los 5 nodos, activo y en producción en n8n (id `O0HPAy2gzbT3uveh`).
- **En desarrollo**: ninguno.
- **Pendientes**: ninguno.

## Historial de cambios

- 2026-08-07: Documentación inicial.
- 2026-08-23: `Turnos ocupados del día` ahora cruza también contra turnos de
  otro dentista que comparta `consultorio_id` (Dentista A/Dentista B comparten
  consultorio y camilla físicos) — ver
  `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`.
