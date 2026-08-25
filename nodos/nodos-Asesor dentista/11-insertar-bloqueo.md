# Nodo 11: Insertar bloqueo

- **ID en n8n**: `ecee59cc-23f9-40c9-89bf-07ee471da4f7`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Insertar bloqueo
- **Grupo funcional**: Persistencia del bloqueo de agenda
- **Estado**: Productivo, probado con casos reales (un solo día y rango multi-día) el 2026-08-09 y el 2026-08-11.

- **Descripción**:
  Inserta una fila en `bloqueos_agenda` por cada día del rango pedido, con
  `generate_series`, calculando la hora de inicio/fin de cada fila según si
  es el primer día, el último, o uno intermedio.

- **Rol en el sistema**:
  Es la escritura real del bloqueo — la tabla `bloqueos_agenda` es nueva
  (decisión 5 de `asesor-dentista.md`, en vez de un turno "fantasma" en
  `turnos`, que tiene `cliente_id NOT NULL`). Este nodo es el único punto
  del sistema que escribe en esa tabla.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ dentista_id, fecha_inicio, fecha_fin, hora_inicio?, hora_fin?, motivo? }`.
  - Viene de: `When Executed by Another Workflow`.

- **Parámetros técnicos**:
  - Query:
    ```sql
    INSERT INTO bloqueos_agenda (dentista_id, fecha, hora_inicio, hora_fin, motivo)
    SELECT
      $1,
      dia::date,
      CASE WHEN dia::date = $2::date THEN COALESCE($4::time, '00:00:00') ELSE '00:00:00' END,
      CASE WHEN dia::date = $3::date THEN COALESCE($5::time, '23:59:59') ELSE '23:59:59' END,
      $6
    FROM generate_series($2::date, $3::date, interval '1 day') AS dia
    RETURNING id, dentista_id, to_char(fecha, 'YYYY-MM-DD') AS fecha, hora_inicio, hora_fin, motivo
    ```
  - Query Replacement: `={{ [$json.dentista_id, $json.fecha_inicio, $json.fecha_fin, $json.hora_inicio || null, $json.hora_fin || null, $json.motivo || null] }}`.

- **Expresiones clave**:
  - `$json.hora_inicio || null` → si el campo llega vacío (string vacío
    desde el trigger), lo convierte a `null` para que `COALESCE` en SQL
    aplique el default correcto.

- **Comportamiento**:
  - Genera una fila por día entre `fecha_inicio` y `fecha_fin` (inclusive).
  - El primer día (`dia = fecha_inicio`) usa `hora_inicio` si se mandó, si
    no bloquea desde las `00:00:00`.
  - El último día (`dia = fecha_fin`) usa `hora_fin` si se mandó, si no
    bloquea hasta las `23:59:59`.
  - Los días intermedios siempre quedan `00:00:00`–`23:59:59` (día completo).
  - Con `fecha_inicio = fecha_fin` (un solo día), se comporta igual que el
    diseño original de una sola fecha.

- **Salidas**:
  - N filas (una por día) con `{ id, dentista_id, fecha (texto plano
    YYYY-MM-DD), hora_inicio, hora_fin, motivo }`.
  - Va a: `Buscar calendario del dentista`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `Buscar calendario del dentista`.

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - **Bug real encontrado y corregido el 2026-08-11 (bis)**: el `RETURNING`
    original devolvía `fecha` sin castear (columna `date` nativa de
    Postgres). El plan asumía que llegaba como ISO string
    (`2026-08-17T00:00:00.000Z`, formato visto en el log de ejecuciones) y
    que alcanzaba con `.slice(0,10)` en el nodo de Google Calendar. En la
    práctica, dentro del sandbox de expresiones de n8n el valor no se
    comportaba como string ni como `Date` de JS — ni `.slice()` ni
    `.toISOString()` ni `.toISODate()` (Luxon) lo resolvían (los tres daban
    vacío/`undefined`, confirmado en el expression preview de n8n). Se
    resolvió de raíz devolviendo `fecha` ya como texto plano
    (`to_char(fecha, 'YYYY-MM-DD')`) directo desde Postgres, sacando la
    ambigüedad de tipo. Diagnóstico completo con `n8n_executions`
    (ejecuciones `3086`/`3088`/`3091`) en `asesor-dentista-proceso.md`,
    sección "2026-08-11 (bis)".
  - **Cambio 2026-08-11**: el `RETURNING` original solo devolvía `id`. Se
    amplió a `id, dentista_id, fecha, hora_inicio, hora_fin, motivo` porque
    los 3 nodos nuevos de Google Calendar (agregados ese día) necesitan esos
    campos por fila.
  - Este nodo corre una sola vez por invocación (no una vez por día) — es
    la sentencia SQL la que genera N filas de salida vía `generate_series`,
    no n8n iterando.

- **Historial de cambios**:
  - 2026-08-09: nodo creado con `RETURNING id` solo, sin conexión de salida.
  - 2026-08-11: `RETURNING` ampliado y conectado a los 3 nodos nuevos de
    Google Calendar (ver `12-buscar-calendario-del-dentista.md` y
    siguientes). Corregido el bug de `fecha` sin castear.
