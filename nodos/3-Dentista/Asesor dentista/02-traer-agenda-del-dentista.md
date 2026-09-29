# Nodo 02: Traer agenda del dentista

- **ID en n8n**: `b2c203f0-4113-43ff-8b58-0f5d79b17a3b`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Traer agenda del dentista
- **Grupo funcional**: Preparación del contexto de la conversación — datos que el `AI Agent` necesita antes de generar la respuesta
- **Estado**: Productivo

- **Descripción**:
  Trae los días y horario de atención del dentista que escribe, más un
  booleano `cierre_pendiente` que indica si tiene turnos ya terminados sin
  marcar asistencia.

- **Rol en el sistema**:
  Sin este nodo, el `systemMessage` no tendría forma de acotar los bloqueos
  de rango a los días reales de atención del dentista (pipeline 3) ni de
  detectar cuándo un mensaje suelto del dentista ("vino Dueño", "faltó
  José") corresponde a un cierre de turnos pendiente y hay que derivarlo a
  Stock (pipeline 7) en vez de tratarlo como un tema de agenda. Nodo nuevo
  agregado por `today's plan/agenda-dentista-y-preview-afectados.md` (paso
  4) y extendido después por `today's plan/control-de-stock.md` (pasos
  16/34/34b) para el cálculo de `cierre_pendiente`.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ dentista_id, nombre, chatInput, conversationId, contextoTemporal, rol }`.
  - Viene de: `When Executed by Another Workflow`.

- **Parámetros técnicos**:
  - Query:
    ```sql
    SELECT c.dias_atencion, c.hora_atencion_inicio, c.hora_atencion_fin,
      EXISTS (
        SELECT 1 FROM turnos t
        WHERE t.dentista_id = c.id AND t.estado = 'confirmado'
          AND t.fecha >= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - 3
          AND (t.fecha + t.hora_fin) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
      ) AS cierre_pendiente
    FROM clientes c WHERE c.id = $1
    ```
  - Query Replacement: `={{ [$json.dentista_id] }}`.

- **Expresiones clave**:
  - `{{ [$json.dentista_id] }}` → toma el `dentista_id` recibido del trigger.

- **Comportamiento**:
  - Trae en una sola fila los 3 datos de agenda del dentista (`dias_atencion`,
    `hora_atencion_inicio`, `hora_atencion_fin`, columnas `text`/`time`/`time`
    en `clientes`) y calcula `cierre_pendiente`: `true` si hay al menos un
    turno confirmado de ese dentista, de hasta 3 días atrás, cuyo horario de
    fin ya pasó (hora Argentina) — es decir, un turno que ya terminó y sigue
    en `confirmado` (nadie lo marcó `atendido`/`ausente`).
  - Corrige (versión 2026-09-24 frente al diseño original documentado en
    `control-de-stock.md`) una condición extra que exigía además un mensaje
    de cierre de día enviado en las últimas 72 h (`EXISTS` sobre
    `mensajes_historial`) — se sacó en el paso 34b/34 del plan: hoy
    `cierre_pendiente` solo depende de si hay turnos pendientes de cierre,
    sin exigir que el sistema haya escrito primero. Por eso la query real usa
    solo `$1`, no `$1`/`$2` como preveía una versión intermedia del plan.

- **Salidas**:
  - `{ dias_atencion, hora_atencion_inicio, hora_atencion_fin, cierre_pendiente }`.
  - Va a: `Edit Fields`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `Edit Fields`.

- **Manejo de errores (configuración)**: N/A (default de n8n — sin
  `alwaysOutputData`; si `dentista_id` no matchea ninguna fila de `clientes`,
  la query devuelve 0 filas y el workflow se corta acá, ya que no hay guarda
  después). `⚠️ a confirmar con Dueño` si esto puede pasar en la práctica
  (ver "A confirmar con Dueño").

- **Notas / gotchas**:
  - **Zona horaria manejada correctamente**: como el resto de las queries
    del proyecto (corregidas el 2026-09-26, plan en
    `Archivo/Reagendar turno/planes/2026-09-28.md`), usa
    `now() AT TIME ZONE 'America/Argentina/Buenos_Aires'` en las dos
    comparaciones de fecha/hora.
  - Sin `alwaysOutputData`: si el `dentista_id` no existe en `clientes` (no
    debería pasar en la práctica — el trigger lo recibe ya resuelto desde
    "Cerebro del agente" — pero no hay una guarda explícita acá), la query
    devuelve 0 filas y el siguiente nodo (`Edit Fields`, que lee `$json.*`
    directo) recibe un ítem vacío; sin más nodos entre medio y el `AI Agent`,
    el `systemMessage` terminaría con `dias_atencion`/`hora_atencion_inicio`/
    `hora_atencion_fin` en `undefined`.

- **Historial de cambios**:
  - 2026-09-16: nodo creado (`agenda-dentista-y-preview-afectados.md`, paso
    4), con `dias_atencion`/`hora_atencion_inicio`/`hora_atencion_fin`
    solamente.
  - 2026-09-2x (fecha exacta no registrada en ningún plan del repo): se sumó
    `cierre_pendiente` a la query (`control-de-stock.md`, paso 16/decisión
    25), con la condición extra sobre `mensajes_historial`.
  - 2026-09-2x (paso 34b de `control-de-stock.md`, "Cambios que hace Dueño en
    n8n" punto 4): se sacó la condición extra sobre `mensajes_historial`;
    `cierre_pendiente` quedó en su forma actual, con un solo parámetro `$1`.
  - 2026-09-24: nota nueva, escrita contra n8n (updatedAt
    2026-09-23T15:05:14.818Z).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
