# Índice del flujo: Consultar disponibilidad

## Visión global

Sub-workflow compartido, invocado como tool por "Cerebro del agente"
(pacientes), "Asesor dentista" y "Renegociación de turno", para responder
qué horarios están libres para un dentista, tratamiento y fecha dados.
Compara el horario de atención de la clínica contra los turnos ya
confirmados ese día (propios y de cualquier dentista que comparta
consultorio) y contra los bloqueos de agenda, y devuelve la lista de slots
disponibles. Es el único lugar del sistema donde se calcula disponibilidad
— ningún otro workflow duplica esta lógica.

## Nodos principales

- `01-trigger.md` → recibe `dentista_id`, `tratamiento_id`, `fecha`,
  `hora_deseada` y `excluir_turno_id` desde quien lo invoque.
- `02-turnos-ocupados-del-dia.md` → trae los turnos confirmados y los
  bloqueos de agenda que ocupan la fecha pedida.
- `03-duracion-del-tratamiento.md` → trae la duración del tratamiento
  solicitado.
- `04-merge.md` → sincroniza las dos consultas en paralelo antes de
  calcular.
- `05-calcular-slots-libres.md` → calcula los horarios libres (código JS) y,
  si se pidió, si una hora puntual está disponible.

## Conexiones y lógica

### Consulta en paralelo

- **`Consultar disponibilidad` (trigger) → `Turnos ocupados del día` y `Duración del tratamiento`**
  - **Razón**: ambas consultas son independientes entre sí (una mira turnos
    ocupados, la otra la duración del tratamiento), así que corren en
    paralelo para no encadenar tiempos de espera innecesarios.
  - **Lógica**: la primera trae `hora_inicio`/`hora_fin` de turnos
    `confirmado` de ese dentista/fecha (y de cualquier otro dentista que
    comparta su `consultorio_id`) más los bloqueos de `bloqueos_agenda`
    propios; la segunda trae `duracion_minutos` del tratamiento.

- **`Turnos ocupados del día` → `Merge` (input 0)** / **`Duración del tratamiento` → `Merge` (input 1)**
  - **Razón**: `Calcular slots libres` necesita que ambas consultas hayan
    terminado antes de correr.
  - **Lógica**: `Merge` en modo Combine by Position actúa como barrera de
    sincronización — el nodo de cálculo vuelve a leer los datos originales
    por nombre de nodo, no depende del output combinado del Merge.

### Cálculo de disponibilidad

- **`Merge` → `Calcular slots libres`**
  - **Razón**: con ambas consultas resueltas, se puede calcular qué
    horarios quedan libres y, si se pidió una hora puntual, si esa hora
    está libre.
  - **Lógica**: recorre el horario de atención (marcador `{{HORARIO}}`,
    hardcodeado en el código — ver `05-calcular-slots-libres.md`) en pasos
    de 15 minutos, generando slots de la duración del tratamiento y
    descartando los que se solapan con turnos/bloqueos ocupados. Si el día
    no tiene horario de atención definido, devuelve `slots: []`. Si se
    mandó `hora_deseada`, además calcula `hora_deseada_disponible` en
    código, sin que el modelo tenga que inferirlo mirando la lista.

## Estado actual del flujo

- **Implementados**: los 5 nodos, activo y en producción en n8n (id
  `O0HPAy2gzbT3uveh`).
- **En desarrollo**: ninguno.
- **Pendientes**:
  - `Call 'Consultar disponibilidad'` del workflow "Asesor dentista" no
    mapea `hora_deseada` ni cita `hora_deseada_disponible` en su
    `description` — pendiente, documentado en `nodos/3-Dentista/Asesor
    dentista/` (L5).

## Historial de cambios

- 2026-08-07: documentación inicial (en `Archivo/Consultar disponibilidad/`).
- 2026-08-09/11: agregado el `UNION ALL` contra `bloqueos_agenda` (con un
  bug de draft/publish detectado y corregido el 2026-08-11, ver
  `02-turnos-ocupados-del-dia.md`).
- 2026-08-11: agregado el cálculo de `hora_deseada`/`hora_deseada_disponible`
  en `Calcular slots libres`.
- 2026-08-23: agregado el cruce por `consultorio_id` compartido (Dentista
  A/Dentista B) en `Turnos ocupados del día`, más el parámetro
  `excluir_turno_id` en el trigger y en la query — ver
  `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`.
- 2026-09-24: índice reescrito en `index/4-Compartidas/` (estructura nueva
  del L4), a partir del borrador de `Archivo/Consultar disponibilidad/index.md`
  y de las 5 notas verificadas contra n8n (updatedAt
  2026-08-23T17:02:46.951Z). El borrador archivado describía el horario de
  atención como "9 a 18, lunes a viernes" — desactualizado, corregido y
  enmascarado como `{{HORARIO}}` (ver "Discrepancias" del node-list).
