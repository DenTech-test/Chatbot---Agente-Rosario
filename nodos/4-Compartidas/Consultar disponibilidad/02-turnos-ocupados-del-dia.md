# Nodo 02: Turnos ocupados del día

- **ID en n8n**: `4327d7b0-5b0b-4687-989e-0c82beb69f05`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Turnos ocupados del día
- **Grupo funcional**: consulta de disponibilidad
- **Estado**: Productivo, con un bug de draft/publish ya corregido (ver "Notas / gotchas").

- **Descripción**:
  Trae intervalos ocupados del dentista principal y de los IDs opcionales
  de `otros_dentistas_ids` para la fecha pedida. Cada fila identifica con
  `para_dentista` a quién bloquea: turnos confirmados propios o del consultorio
  compartido, más bloqueos de agenda propios.

- **Rol en el sistema**:
  Es el único lugar del sistema donde se calculan los horarios libres — si
  un horario ocupado (por un turno, un bloqueo, o un turno de un compañero
  de consultorio) no se resta acá, un paciente lo va a poder reservar igual,
  sin importar qué tan bien esté armada la tool de bloqueo. Por eso
  "Bloquear horario" no duplica esta lógica, solo inserta filas que esta
  query después consume.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ dentista_id, fecha, excluir_turno_id?, otros_dentistas_ids? }`. Viene de:
  `Consultar disponibilidad` (trigger).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query (`executeQuery`).
  - Query:
    ```sql
    WITH dentistas AS (
      SELECT DISTINCT unnest(ARRAY[$1::int] || COALESCE(string_to_array(NULLIF($4, ''), ',')::int[], '{}')) AS id
    )
    SELECT d.id AS para_dentista, t.hora_inicio, t.hora_fin
    FROM dentistas d
    JOIN clientes c ON c.id = d.id
    JOIN turnos t
      ON t.fecha = $2
     AND t.estado = 'confirmado'
     AND ($3::int IS NULL OR t.id <> $3)
     AND (t.dentista_id = d.id
          OR (c.consultorio_id IS NOT NULL
              AND t.dentista_id IN (SELECT id FROM clientes WHERE consultorio_id = c.consultorio_id)))
    UNION ALL
    SELECT b.dentista_id, b.hora_inicio, b.hora_fin
    FROM bloqueos_agenda b
    WHERE b.dentista_id IN (SELECT id FROM dentistas)
      AND b.fecha = $2
    ORDER BY hora_inicio
    ```
  - Query Replacement:
    ```js
    ={{ [$json.dentista_id, $json.fecha, $json.excluir_turno_id ?? null, $json.otros_dentistas_ids || ''] }}
    ```

- **Expresiones clave**:
  - `$1`: `dentista_id`; `$2`: `fecha`; `$3`: `excluir_turno_id ?? null`;
    `$4`: `otros_dentistas_ids || ''`.
  - `NULLIF($4, '')` convierte la lista vacía en `NULL`; `COALESCE` usa un
    array vacío. `DISTINCT unnest` elimina IDs repetidos, incluido el principal.

- **Comportamiento**:
  La CTE `dentistas` reúne el ID principal y la lista separada por comas.
  Para cada ID, busca en `clientes` su consultorio y trae turnos de esa fecha
  con estado `confirmado`: propios o de otro dentista del mismo consultorio.
  Con `consultorio_id = NULL`, solo incluye turnos propios. Cada intervalo
  se etiqueta con el ID cuya disponibilidad afecta (`para_dentista`), aunque
  el turno sea de un compañero. `excluir_turno_id` excluye ese turno para
  todos los IDs consultados durante un reagendamiento.
  El `UNION ALL` agrega bloqueos propios de los IDs consultados: los bloqueos
  no cruzan por consultorio. Ordena por `hora_inicio`. Sin lista adicional
  (vacía o nula), conserva los intervalos del principal, ahora etiquetados
  con `para_dentista`. Puede devolver cero filas.

- **Salidas**:
  - `{ para_dentista, hora_inicio, hora_fin }` por intervalo ocupado.
  - Output `main` 0 → `Merge`, input 0.

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultar disponibilidad`, output `main` 0 → input 0.
  - Nodo(s) siguiente(s): output `main` 0 → `Merge`, input 0.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `alwaysOutputData` no está configurado. Con 0 filas, este Postgres no
    emite ítems; no hay un If posterior. `Merge` incluye ítems sin pareja
    (`includeUnpaired: true`), ver `04-merge.md`.
  - La query convierte la lista a `int[]`: texto no numérico puede fallar
    en SQL. El filtrado del Code ocurre después de esta consulta.
  - `Calcular slots libres` (nodo siguiente en la cadena, después de
    `Merge`) filtra las filas por `para_dentista` antes de
    comparar intervalos, tanto de `turnos` como de `bloqueos_agenda`.
  - **Bug real encontrado el 2026-08-11**: el `UNION ALL` contra
    `bloqueos_agenda` ya estaba escrito y marcado ✅ desde una sesión
    anterior (2026-08-09), pero solo existía en el **draft** del workflow —
    la versión **activa/publicada** todavía era la anterior, sin el `UNION
    ALL`. Un paciente (Paciente P2) pudo pedir un turno dentro de un rango
    bloqueado y el bot lo dejó pasar. Diagnosticado comparando
    `n8n_get_workflow` en modo `active` vs `full`/draft. No fue un bug de
    código — el fix ya estaba escrito, solo no estaba publicado. Moraleja:
    confirmar siempre el modo `active`, no solo el draft, antes de dar un
    cambio por "hecho" en producción.
  - **Consultorio compartido (2026-08-23)**: Dentista A y Dentista B
    comparten físicamente consultorio y camilla — atienden "sobre la
    marcha", así que no pueden tener turnos confirmados superpuestos entre
    sí. La columna `clientes.consultorio_id` se agregó para modelar esto
    explícitamente, en vez de reusar `google_calendar_id` (que ya estaba
    igualado entre ambos por motivos puramente visuales, ver
    `Archivo/Consultorios y calendarios/planes/cambios-en-consultorios-y-calendarios.md`).
    Un bloqueo propio (`Bloquear horario`) **no** reserva la sala para el
    compañero — por eso el `UNION ALL` con `bloqueos_agenda` no cruza por
    `consultorio_id`. Dentista C queda con `consultorio_id = NULL` a
    propósito (agenda en papel aparte, sin compañero real). Ver
    `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`.

- **Historial de cambios**:
  - 2026-10-01 (18:34 UTC): query multidentista con `$4` y `para_dentista`.
    Documentada el 2026-10-05 contra la versión publicada
    `8317af12-b831-440e-aca1-a50003c58409`, igual al borrador.
  - 2026-08-07: Documentación inicial en
    `Archivo/Consultar disponibilidad/nodes/02-turnos-ocupados-del-dia.md`
    (query solo contra `turnos`, sin `bloqueos_agenda` ni `consultorio_id`).
  - 2026-08-09: query modificada con el `UNION ALL` contra `bloqueos_agenda`
    (marcada ✅, pero sin publicar hasta el fix de abajo).
  - 2026-08-11: publicado el draft, confirmando el `UNION ALL` en producción.
  - 2026-08-23: agregado el cruce por `consultorio_id` compartido (Dentista
    A/Dentista B) y el parámetro `excluir_turno_id`.
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Consultar disponibilidad/`
    (estructura nueva del L4), renumerada de `40` a `02` y reescrita para
    reflejar la query real (el borrador que traía desde el L0 estaba
    desactualizado: no tenía el cruce por `consultorio_id` ni
    `excluir_turno_id`). Verificada contra n8n (updatedAt
    2026-08-23T17:02:46.951Z).
