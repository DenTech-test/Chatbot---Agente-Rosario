# Nodo 02: Dentistas a revisar

- **ID en n8n**: `a18196b5-622c-4909-bb85-98eb06f8ebde`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Dentistas a revisar
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Trae los dentistas de los consultorios que tienen el cierre de día prendido, con su teléfono y su última conversación de Chatwoot.

- **Rol en el sistema**:
  Define a quién se le va a preguntar. La guarda `hora_cierre_dia IS NOT NULL` es el interruptor por consultorio: con esa columna en `NULL` el cron no hace nada aunque alguien lo active por error (sección "Guarda de los crons de cierre y barrido" de `today's plan/control-de-stock.md`).

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: El ítem vacío del `Schedule Trigger`; no lo usa.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operación `executeQuery`:

```sql
SELECT d.id::int AS dentista_id,
       d.nombre  AS dentista_nombre,
       d.numero  AS telefono,
       (SELECT h.conversation_id
          FROM mensajes_historial h
         WHERE h.telefono = d.numero
         ORDER BY h.created_at DESC
         LIMIT 1) AS conversation_id
FROM clientes d
JOIN consultorios c ON c.id = d.consultorio_id
WHERE d.rol = 'dentista'
  AND c.hora_cierre_dia IS NOT NULL
ORDER BY d.id
```
  - Sin `queryReplacement`.

- **Expresiones clave**: N/A.

- **Comportamiento**: Una fila por dentista de un consultorio con `hora_cierre_dia` cargada. La `conversation_id` es la de su último mensaje en `mensajes_historial` (por `telefono`); si nunca escribió, sale `NULL`.

- **Salidas**: Un ítem por dentista `{ dentista_id, dentista_nombre, telefono, conversation_id }` a `Loop Over Items`. Los ids salen `::int` (regla de tipos del paso 32).

- **Conexiones**:
  - Nodo(s) anterior(es): `Schedule Trigger`.
  - Nodo(s) siguiente(s): `Loop Over Items` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, **sin `alwaysOutputData`**. Con 0 filas (ningún consultorio con `hora_cierre_dia`, o ningún dentista) el flujo termina acá sin hacer nada: es lo que se quiere en un cron, y nadie espera una respuesta (no es el patrón de "sub-workflow sin respuesta").

- **Notas / gotchas**:
  - **Zona horaria**: no compara contra `now()` ni `CURRENT_DATE`: no aplica.
  - **Guarda corregida el 2026-09-22**: antes filtraba por "el consultorio tiene insumos activos" (siempre verdadero con la semilla); ver la nota 01.
  - No escribe en `turnos`.

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-22 (`today's plan/control-de-stock.md`, "Guarda de los crons"): filtro cambiado a `hora_cierre_dia IS NOT NULL`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
