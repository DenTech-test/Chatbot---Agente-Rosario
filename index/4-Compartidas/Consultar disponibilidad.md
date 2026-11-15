# Índice del flujo: Consultar disponibilidad

## Visión global

Calcula disponibilidad por dentista y fecha a partir de turnos, bloqueos, duración y franjas de horarios_atencion. Devuelve slots, atiende_ese_dia y, cuando corresponde, dias_que_atiende, hora_deseada_en_otros o slots_en_otros. Filtra por compatibilidad de obra social cuando corresponde y señala los solicitados que no la toman.

- **ID**: `O0HPAy2gzbT3uveh` · **Grupo**: `4-Compartidas` · **Estado**: Productivo.
- **Versión consultada**: `updatedAt=2026-11-01T18:33:56.532Z`; `activeVersionId=fcabb10f-a704-46d8-ab7e-aa0c458d9a7f`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-11-15.
- **Nodos reales**: 7. Sin errorWorkflow configurado.

## Nodos principales

- [01-trigger.md](<../../nodos/4-Compartidas/Consultar disponibilidad/01-trigger.md>) → Consultar disponibilidad.
- [02-turnos-ocupados-del-dia.md](<../../nodos/4-Compartidas/Consultar disponibilidad/02-turnos-ocupados-del-dia.md>) → Turnos ocupados del día.
- [03-duracion-del-tratamiento.md](<../../nodos/4-Compartidas/Consultar disponibilidad/03-duracion-del-tratamiento.md>) → Duración del tratamiento.
- [04-merge.md](<../../nodos/4-Compartidas/Consultar disponibilidad/04-merge.md>) → Merge.
- [06-horario-de-atencion.md](<../../nodos/4-Compartidas/Consultar disponibilidad/06-horario-de-atencion.md>) → Horario de atención.
- [07-quien-toma-su-obra-social.md](<../../nodos/4-Compartidas/Consultar disponibilidad/07-quien-toma-su-obra-social.md>) → Quién toma su obra social.
- [05-calcular-slots-libres.md](<../../nodos/4-Compartidas/Consultar disponibilidad/05-calcular-slots-libres.md>) → Calcular slots libres.

## Conexiones y lógica

### Consultar disponibilidad

- **`Consultar disponibilidad` → `Turnos ocupados del día`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Consulta ocupados por dentista, con cruce de consultorio y bloqueos.
- **`Consultar disponibilidad` → `Duración del tratamiento`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Consulta la duración para calcular el fin de cada slot.

### Turnos ocupados del día

- **`Turnos ocupados del día` → `Merge`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Sincroniza ocupados y duración antes de consultar el horario de atención.

### Duración del tratamiento

- **`Duración del tratamiento` → `Merge`** (`main`, output 0 → input 1).
  - **Razón y lógica**: Sincroniza ocupados y duración antes de consultar el horario de atención.

### Merge

- **`Merge` → `Horario de atención`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Consulta todas las franjas de los dentistas pedidos en horarios_atencion y calcula el día ISO de la fecha en Postgres.

### Horario de atención

- **`Horario de atención` → `Quién toma su obra social`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Consulta la cobertura después de obtener las franjas. Lee los inputs del trigger para determinar si filtra y quién acepta la obra social.

### Quién toma su obra social

- **`Quién toma su obra social` → `Calcular slots libres`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Entrega `filtra`, `obra_social` y `aceptan_ids`. El Code recupera franjas y ocupados por nombre, conserva otros compatibles y calcula slots en pasos de 15 minutos con la duración del tratamiento. Sin hora pedida devuelve `slots_en_otros`; con ella, `hora_deseada_en_otros`. Si el principal no acepta la cobertura, vacía sus slots y señala los incompatibles con `no_toman_su_obra_social`.

### Ramas terminales y casos sin datos

La agregación de Horario de atención devuelve una fila aun sin franjas. Calcular slots libres termina con un ítem; si no atiende ese día, slots=[] y dias_que_atiende indica otros días (o [] si no hay horario). Horario de atención y Quién toma su obra social ejecutan una vez aunque Merge emita varios ítems. La consulta de cobertura devuelve una fila; además tiene alwaysOutputData=true y onError=continueRegularOutput. Los dos Postgres previos no tienen alwaysOutputData; la agregación nueva no modifica ese comportamiento y el Merge conserva includeUnpaired=true.

## Estado actual del flujo

- **Implementados**: todos los nodos y conexiones anteriores, publicados y activos.
- **En desarrollo**: N/A en este mantenimiento documental.
- **Pendientes**: N/A para estos cambios; no se ejecutaron pruebas en esta tarea.

## Historial de cambios

- 2026-11-15: documentado el publicado de 2026-11-01: siete nodos y siete conexiones main verificadas una por una; agregado Quién toma su obra social antes del Code y las salidas de cobertura y slots_en_otros. No hay nodos que invoquen otros workflows en este publicado.

- 2026-10-20: documentación del publicado de horario por dentista; conexiones verificadas una por una contra n8n-nativo.

### Historial anterior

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

- 2026-10-01 (18:34 UTC): input `otros_dentistas_ids`, query con
  `para_dentista` y salida `hora_deseada_en_otros`. Documentado el
  2026-10-05 contra la versión publicada `8317af12-b831-440e-aca1-a50003c58409`;
  cinco conexiones sin cambios. `updatedAt` 2026-10-02T21:00:03.333Z
  corresponde a MCP access, no a otro cambio de contenido.
