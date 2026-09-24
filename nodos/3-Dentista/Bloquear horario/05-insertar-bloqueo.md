# Nodo 05: Insertar bloqueo

- **ID en n8n**: `ecee59cc-23f9-40c9-89bf-07ee471da4f7`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Insertar bloqueo
- **Grupo funcional**: Persistencia del bloqueo de agenda
- **Estado**: Productivo

- **Descripción**:
  Inserta una fila en `bloqueos_agenda` por cada tramo sin cubrir que
  calculó `Calcular tramos sin cubrir` — a diferencia del diseño anterior,
  ya no genera los días con `generate_series` dentro de la misma sentencia:
  ahora recibe un ítem por tramo y hace un `INSERT` simple por ítem.

- **Rol en el sistema**:
  Es la escritura real del bloqueo — la tabla `bloqueos_agenda` es nueva
  (decisión 5 de `asesor-dentista.md`, en vez de un turno "fantasma" en
  `turnos`, que tiene `cliente_id NOT NULL`). Este nodo sigue siendo el
  único punto del sistema que escribe en esa tabla, pero ahora inserta solo
  lo que de verdad falta cubrir (nunca vuelve a escribir un tramo que ya
  estaba bloqueado), gracias al rediseño de cobertura parcial.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ dentista_id, fecha, hora_inicio, hora_fin, motivo, hubo_bloqueo_previo }`
    — un ítem por tramo sin cubrir (uno o más por día, según cuántos huecos
    haya dejado la resta contra los bloqueos existentes).
  - Viene de: `If: ¿Hay bloqueo existente?` (rama `false`).

- **Parámetros técnicos**:
  - Query:
    ```sql
    INSERT INTO bloqueos_agenda (dentista_id, fecha, hora_inicio, hora_fin, motivo)
    VALUES ($1, $2::date, $3::time, $4::time, $5)
    RETURNING id, dentista_id, to_char(fecha, 'YYYY-MM-DD') AS fecha, hora_inicio, hora_fin, motivo
    ```
  - Query Replacement: `={{ [$json.dentista_id, $json.fecha, $json.hora_inicio, $json.hora_fin, $json.motivo || null] }}`.

- **Expresiones clave**:
  - `$json.fecha` (no `fecha_inicio`/`fecha_fin`) → el campo cambió de
    nombre respecto al diseño anterior, porque cada ítem ya representa un
    tramo puntual (un día, con su propio `hora_inicio`/`hora_fin` ya
    resueltos), no un rango.

- **Comportamiento**:
  - n8n ejecuta este nodo **una vez por cada ítem que le llega** — si
    "Calcular tramos sin cubrir" devolvió 3 tramos, esta query corre 3
    veces, una por tramo, cada una con su propia fila `RETURNING`.
  - Ya no calcula el `CASE WHEN` por primer/último/día intermedio dentro de
    la SQL: ese cálculo (y la fusión con bloqueos existentes) ya lo hizo
    `Calcular tramos sin cubrir` en JS. Este nodo solo inserta lo que le
    llega, tal cual.

- **Salidas**:
  - Un ítem por tramo insertado, `{ id, dentista_id, fecha (texto plano
    YYYY-MM-DD), hora_inicio, hora_fin, motivo }`.
  - Va a: `Buscar calendario del dentista`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Hay bloqueo existente?` (rama `false`).
  - Nodo(s) siguiente(s): `Buscar calendario del dentista`.

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - **Rediseño completo de la query** (ver "Discrepancias" en
    `project status/node-list-sistema.md`): la nota anterior (heredada del
    L0) documentaba un `INSERT ... SELECT ... FROM generate_series` que
    generaba N filas en una sola ejecución de la sentencia SQL. Ese diseño
    ya no existe — `plan maestro de mejora/cobertura-parcial-bloqueo.md`
    (paso 2d) lo reemplazó por este `INSERT ... VALUES` de una sola fila,
    ejecutado N veces (una por ítem/tramo) por el propio n8n. El motivo:
    con cobertura parcial, cuántos tramos hay que insertar y con qué
    horarios exactos ya no es calculable con un solo `generate_series`
    parametrizado — depende de qué bloqueos existentes se solapan, calculado
    en JS por `Calcular tramos sin cubrir`.
  - El bug histórico de `fecha` sin castear (2026-08-11, resuelto con
    `to_char(fecha, 'YYYY-MM-DD')` en el `RETURNING`) sigue aplicado en la
    query nueva — el `RETURNING` conserva el mismo casteo.

- **Historial de cambios**:
  - 2026-08-09: nodo creado, diseño original `INSERT ... SELECT ...
    generate_series`, `RETURNING id` solo, sin conexión de salida.
  - 2026-08-11: `RETURNING` ampliado a `id, dentista_id, fecha, hora_inicio,
    hora_fin, motivo`; corregido el bug de `fecha` sin castear
    (`to_char()`).
  - 2026-09-2x (`plan maestro de mejora/cobertura-parcial-bloqueo.md`, paso
    2d): Query y Query Replacement reemplazados por el `INSERT ... VALUES`
    de una sola fila (rediseño de cobertura parcial).
  - 2026-09-24 (L5): nota reescrita completa, renumerada de 11 a 05.
    Verificado contra n8n (updatedAt 2026-09-11T23:19:35.699Z): query real
    confirmada como el `INSERT ... VALUES` nuevo, no el `generate_series`
    heredado.
