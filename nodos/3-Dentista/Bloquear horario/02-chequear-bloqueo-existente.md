# Nodo 02: Chequear bloqueo existente

- **ID en n8n**: `c5598a51-1679-409d-a99f-7d6c72a46fb5`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Chequear bloqueo existente
- **Grupo funcional**: Cálculo de cobertura parcial del bloqueo pedido
- **Estado**: Productivo

- **Descripción**:
  Trae los bloqueos ya guardados en `bloqueos_agenda` que se solapan con el
  rango pedido (`fecha_inicio`-`fecha_fin`, con la hora de corte del primer
  y último día si vinieron), respetando la misma ventana por día que usa
  "Insertar bloqueo".

- **Rol en el sistema**:
  Es el primer paso del rediseño de `plan maestro de mejora/cobertura-parcial-bloqueo.md`:
  antes de este nodo, el workflow no distinguía "el rango ya está
  completamente bloqueado" de "una parte ya estaba bloqueada, falta
  cubrir el resto" — cualquiera de los dos casos insertaba filas nuevas
  potencialmente duplicadas. Este nodo trae la materia prima (los
  bloqueos existentes que se solapan) que el nodo siguiente (`Calcular
  tramos sin cubrir`) usa para calcular qué falta bloquear de verdad.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ dentista_id, fecha_inicio, fecha_fin, hora_inicio?, hora_fin?, motivo? }`.
  - Viene de: `When Executed by Another Workflow`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Query:
    ```sql
    SELECT b.id, to_char(b.fecha, 'YYYY-MM-DD') AS fecha, b.hora_inicio, b.hora_fin, b.motivo
    FROM bloqueos_agenda b
    JOIN (
      SELECT dia::date AS fecha,
             CASE WHEN dia::date = $2::date THEN COALESCE($4::time, '00:00:00') ELSE '00:00:00' END AS hora_inicio,
             CASE WHEN dia::date = $3::date THEN COALESCE($5::time, '23:59:59') ELSE '23:59:59' END AS hora_fin
      FROM generate_series($2::date, $3::date, interval '1 day') AS dia
    ) nuevo ON nuevo.fecha = b.fecha
    WHERE b.dentista_id = $1
      AND b.hora_inicio < nuevo.hora_fin
      AND b.hora_fin > nuevo.hora_inicio
    ORDER BY b.fecha
    ```
  - Query Replacement: `={{ [$json.dentista_id, $json.fecha_inicio, $json.fecha_fin, $json.hora_inicio || null, $json.hora_fin || null] }}`.

- **Expresiones clave**:
  - `$json.hora_inicio || null` → convierte string vacío a `null` para que
    `COALESCE` aplique el default correcto (mismo patrón que ya usaba
    "Insertar bloqueo" en su versión anterior).

- **Comportamiento**:
  - Usa el mismo `generate_series` por día del rango pedido que definía la
    ventana de "Insertar bloqueo" en su diseño anterior, pero acá solo para
    calcular la ventana de comparación (`nuevo.hora_inicio`/`nuevo.hora_fin`
    por día), no para insertar.
  - Devuelve una fila por cada bloqueo existente cuyo rango horario se
    solapa (`<` / `>` estrictos, overlap clásico) con la ventana pedida ese
    día — puede haber más de un bloqueo por día si hay varios tramos ya
    guardados.

- **Salidas**: N filas `{ id, fecha, hora_inicio, hora_fin, motivo }` (0 si
  no hay ningún solapamiento). Va a: `Calcular tramos sin cubrir`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `Calcular tramos sin cubrir`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: `true`.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - **Este nodo ya existía antes del rediseño de cobertura parcial** —
    `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` (2026-09-05) ya lo nombra
    junto con `If: ¿Hay bloqueo existente?` y `Bloqueo ya existente` como
    parte del diseño de 9 nodos que documentaron las notas movidas por el
    L0. Nunca había tenido nota propia hasta ahora (el L0 solo movió notas
    de `Insertar bloqueo` en adelante). El nodo que sí es nuevo, agregado
    por `plan maestro de mejora/cobertura-parcial-bloqueo.md` (paso 2a), es
    `Calcular tramos sin cubrir`, insertado entre este nodo y el `If`.

- **Historial de cambios**:
  - 2026-09-0x (fecha exacta no registrada en ningún plan del repo; ya
    activo el 2026-09-05 según `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`): nodo
    creado como parte del diseño original de "Bloquear horario", sin nota
    propia hasta este lote.
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-11T23:19:35.699Z).
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:29:28.909Z`.
