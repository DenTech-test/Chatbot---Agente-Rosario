# Índice del flujo: Consultar disponibilidad

## Visión global

Sub-workflow compartido, invocado como tool por "Cerebro del agente"
(pacientes), "Asesor dentista" y "Renegociación de turno", para responder
qué horarios están libres para un dentista, tratamiento y fecha dados.
Compara el horario de atención de la clínica contra los turnos ya
confirmados ese día (propios y de cualquier dentista que comparta
consultorio) y contra los bloqueos de agenda, y devuelve la lista de slots
disponibles del dentista principal. Con `hora_deseada` y
`otros_dentistas_ids` comprueba esa hora con los demás en la misma llamada
(`hora_deseada_en_otros`). Es el único lugar del sistema donde se calcula disponibilidad
— ningún otro workflow duplica esta lógica.

## Nodos principales

- `01-trigger.md` → recibe `dentista_id`, `tratamiento_id`, `fecha`,
  `hora_deseada`, `excluir_turno_id` y `otros_dentistas_ids` desde quien lo invoque.
- `02-turnos-ocupados-del-dia.md` → trae los turnos confirmados y los
  bloqueos de la fecha pedida, etiquetados por `para_dentista`.
- `03-duracion-del-tratamiento.md` → trae la duración del tratamiento
  solicitado.
- `04-merge.md` → sincroniza las dos consultas en paralelo antes de
  calcular.
- `05-calcular-slots-libres.md` → calcula los horarios libres (código JS) y,
  si se pidió, si una hora está libre para el principal y los otros IDs.

## Conexiones y lógica

### Consulta en paralelo

- **`Consultar disponibilidad` → `Turnos ocupados del día`** (output `main` 0 → input 0)
  - **Razón**: obtener ocupados para todos los IDs consultados.
  - **Lógica**: recibe `dentista_id`, `fecha`, `excluir_turno_id` y el texto
    opcional `otros_dentistas_ids`. Devuelve `para_dentista`, `hora_inicio`,
    `hora_fin`; cruza turnos por consultorio para cada ID, pero no bloqueos.

- **`Consultar disponibilidad` → `Duración del tratamiento`** (output `main` 0 → input 0)
  - **Razón**: consultar la duración en paralelo.
  - **Lógica**: usa `tratamiento_id` para traer `duracion_minutos`.

- **`Turnos ocupados del día` → `Merge`** (output `main` 0 → input 0)
  - **Razón**: sincronizar ocupados y duración.
  - **Lógica**: puede devolver 0 filas; no tiene `alwaysOutputData`.
    `Merge` incluye ítems sin pareja (`includeUnpaired: true`).

- **`Duración del tratamiento` → `Merge`** (output `main` 0 → input 1)
  - **Razón**: completar la sincronización.
  - **Lógica**: `combineByPosition`; el cálculo relee los nodos originales.

### Cálculo de disponibilidad

- **`Merge` → `Calcular slots libres`** (output `main` 0 → input 0)
  - **Razón**: calcular una vez resueltas ambas consultas.
  - **Lógica**: separa ocupados por `para_dentista` y genera slots solo del
    principal, en pasos de 15 minutos dentro de `{{HORARIO}}`. Con hora
    pedida calcula `hora_deseada_disponible`; con otros IDs, también
    `hora_deseada_en_otros: [{ dentista_id, disponible }]`.
    Sin hora o sin otros IDs conserva los cuatro campos originales.
    Sin atención, slots vacíos y booleanos evaluados en `false`.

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

- 2026-10-01 (18:34 UTC): input `otros_dentistas_ids`, query con
  `para_dentista` y salida `hora_deseada_en_otros`. Documentado el
  2026-10-05 contra la versión publicada `8317af12-b831-440e-aca1-a50003c58409`;
  cinco conexiones sin cambios. `updatedAt` 2026-10-02T21:00:03.333Z
  corresponde a MCP access, no a otro cambio de contenido.
