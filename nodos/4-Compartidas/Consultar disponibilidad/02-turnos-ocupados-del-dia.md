# Nodo 02: Turnos ocupados del día

- **ID en n8n**: `4327d7b0-5b0b-4687-989e-0c82beb69f05`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Turnos ocupados del día
- **Grupo funcional**: consulta de disponibilidad
- **Estado**: Productivo, con un bug de draft/publish ya corregido (ver "Notas / gotchas").

- **Descripción**:
  Trae todos los intervalos ocupados de un dentista en una fecha dada:
  turnos confirmados de pacientes (`turnos`) — del propio dentista **y de
  cualquier otro que comparta su mismo `consultorio_id`** — más los bloqueos
  de agenda del propio dentista (`bloqueos_agenda`).

- **Rol en el sistema**:
  Es el único lugar del sistema donde se calculan los horarios libres — si
  un horario ocupado (por un turno, un bloqueo, o un turno de un compañero
  de consultorio) no se resta acá, un paciente lo va a poder reservar igual,
  sin importar qué tan bien esté armada la tool de bloqueo. Por eso
  "Bloquear horario" no duplica esta lógica, solo inserta filas que esta
  query después consume.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ dentista_id, fecha, excluir_turno_id? }`. Viene de:
  `Consultar disponibilidad` (trigger).

- **Parámetros técnicos**:
  - Query:
    ```sql
    SELECT hora_inicio, hora_fin
    FROM turnos t
    WHERE t.fecha = $2
      AND t.estado = 'confirmado'
      AND ($3::int IS NULL OR t.id <> $3)
      AND t.dentista_id IN (
        SELECT id FROM clientes c2
        WHERE c2.id = $1
           OR (c2.consultorio_id IS NOT NULL
               AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
      )
    UNION ALL
    SELECT hora_inicio, hora_fin
    FROM bloqueos_agenda
    WHERE dentista_id = $1
      AND fecha = $2
    ORDER BY hora_inicio
    ```
  - Query Replacement: `={{ [$json.dentista_id, $json.fecha, $json.excluir_turno_id ?? null] }}`.

- **Expresiones clave**:
  - `$json.dentista_id`, `$json.fecha`, `$json.excluir_turno_id` → parámetros
    posicionales `$1`/`$2`/`$3` de la query.

- **Comportamiento**:
  Filtra solo turnos `confirmado` — turnos cancelados no bloquean horarios.
  El cruce por `consultorio_id` (subquery contra `clientes`) hace que un
  turno confirmado de un dentista bloquee también la agenda de quien
  comparte su consultorio (hoy: Dentista A/Dentista B); un dentista sin
  `consultorio_id` asignado (`NULL`) solo se ve a sí mismo. El `UNION ALL`
  con `bloqueos_agenda` sigue siendo solo por el propio dentista — un
  bloqueo propio no reserva la sala para el compañero. Si se pasa
  `excluir_turno_id`, ese turno puntual se excluye del cálculo (para que,
  al revalidar disponibilidad durante un reagendamiento, el turno que se
  está moviendo no cuente como "ocupado" contra sí mismo). Devuelve tantas
  filas como turnos/bloqueos ocupados haya ese día (puede ser cero).

- **Salidas**: `{ hora_inicio, hora_fin }[]`. Va a: `Merge`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultar disponibilidad` (trigger).
  - Nodo(s) siguiente(s): `Merge`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `Calcular slots libres` (nodo siguiente en la cadena, después de
    `Merge`) trata cualquier fila de este nodo como un intervalo ocupado
    genérico, sin importar si viene de `turnos` o de `bloqueos_agenda`.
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
