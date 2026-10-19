# Nodo 02: Dentistas a revisar

- **ID en n8n**: `32aa7513-03e1-482f-8063-ee22c833cb32`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Dentistas a revisar
- **Grupo funcional**: Cron de la pregunta por turno terminado (cada 15 min): pregunta al dentista 15 minutos después de que termina un turno
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Trae los dentistas que tienen un turno confirmado que terminó hace entre 0 y 15 minutos (más los 15 minutos de espera), con su última conversación de Chatwoot.

- **Rol en el sistema**:
  Es lo que hace que el cron de cada 15 minutos pregunte una sola vez por turno: cada turno cae en una única ventana de 15 minutos. También lleva la guarda `hora_cierre_dia IS NOT NULL` de los otros crons.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: El ítem vacío de `Schedule Trigger1`; no lo usa.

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
  AND EXISTS (
        SELECT 1 FROM turnos t
         WHERE t.dentista_id = d.id
           AND t.estado = 'confirmado'
           AND t.fecha + t.hora_fin + interval '15 minutes'
               >  (now() AT TIME ZONE 'America/Argentina/Buenos_Aires') - interval '15 minutes'
           AND t.fecha + t.hora_fin + interval '15 minutes'
               <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires'))
ORDER BY d.id
```
  - Sin `queryReplacement`.

- **Expresiones clave**: N/A.

- **Comportamiento**: Un dentista entra si tiene un turno `confirmado` cuyo `fecha + hora_fin + 15 min` cae en los últimos 15 minutos (hora de {{CIUDAD}}). Como el cron corre cada 15 minutos, cada turno entra en una sola corrida.

- **Salidas**: Un ítem por dentista `{ dentista_id, dentista_nombre, telefono, conversation_id }` a `Loop Over Items`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Schedule Trigger1`.
  - Nodo(s) siguiente(s): `Loop Over Items` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, **sin `alwaysOutputData`**. Con 0 filas (la mayoría de las corridas) el flujo termina acá sin hacer nada, que es lo esperado en un cron.

- **Notas / gotchas**:
  - **Zona horaria**: correcta. `t.fecha + t.hora_fin` es un `timestamp` sin zona y se compara contra `now() AT TIME ZONE 'America/Argentina/Buenos_Aires'` (hora de {{CIUDAD}}), no contra `now()` directo.
  - La ventana cuenta solo el turno que termina en esta corrida; la lista completa de turnos pendientes la trae el paso siguiente.
  - No escribe en `turnos`.

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
