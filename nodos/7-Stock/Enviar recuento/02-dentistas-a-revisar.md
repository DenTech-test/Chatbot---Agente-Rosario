# Nodo 02: Dentistas a revisar

- **ID en n8n**: `a917a9b8-9038-4cdc-ba78-27ac0d1bc65e`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Dentistas a revisar
- **Grupo funcional**: Cron del recuento de stock (07:00): pide al dentista que cuente los insumos cuando el recuento está vencido
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Trae los dentistas de los consultorios con el recuento vencido, con su teléfono, su consultorio y su última conversación de Chatwoot.

- **Rol en el sistema**:
  Implementa la decisión 25: no hay tabla de sesión; el recuento está "vencido" cuando no hay ningún movimiento de tipo `recuento` más nuevo que la frecuencia del consultorio (7 días si es `semanal`, 30 si no). Apenas cualquiera de los dentistas registra un recuento, el consultorio deja de estar vencido y el cron no vuelve a preguntar hasta el próximo ciclo. Lleva la misma guarda `hora_cierre_dia IS NOT NULL` que los otros crons.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: El ítem vacío del `Schedule Trigger`; no lo usa.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operación `executeQuery`:

```sql
SELECT d.id::int AS dentista_id,
       d.nombre  AS dentista_nombre,
       d.numero  AS telefono,
       d.consultorio_id::int AS consultorio_id,
       (SELECT h.conversation_id FROM mensajes_historial h
        WHERE h.telefono = d.numero ORDER BY h.created_at DESC LIMIT 1) AS conversation_id
FROM clientes d
JOIN consultorios c ON c.id = d.consultorio_id
WHERE d.rol = 'dentista'
  AND c.hora_cierre_dia IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM movimientos_stock m
    JOIN insumos i ON i.id = m.insumo_id
    WHERE i.consultorio_id = c.id
      AND m.tipo = 'recuento'
      AND m.created_at > now() - (CASE c.frecuencia_recuento WHEN 'semanal' THEN interval '7 days' ELSE interval '30 days' END)
  )
ORDER BY d.id;
```
  - Sin `queryReplacement`.

- **Expresiones clave**: N/A.

- **Comportamiento**: Una fila por dentista del consultorio con recuento vencido. Se manda a todos los dentistas del consultorio, no a uno solo: el stock es del consultorio y un solo destinatario sería un punto único de falla. Límite aceptado (paso 36): si los dos contestan juntos, el segundo pisa el conteo del primero.

- **Salidas**: Un ítem por dentista `{ dentista_id, dentista_nombre, telefono, consultorio_id, conversation_id }` a `Loop Over Items1`. Los ids salen `::int`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Schedule Trigger`.
  - Nodo(s) siguiente(s): `Loop Over Items1` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, `alwaysOutputData: false` (puesto explícitamente). Con 0 filas (recuento al día, o ningún consultorio con `hora_cierre_dia`) el flujo termina acá: lo esperado en un cron, y nadie espera respuesta.

- **Notas / gotchas**:
  - **Zona horaria**: `m.created_at` es `timestamptz` y se compara contra `now() - interval`: son instantes absolutos, no hay problema de zona.
  - Si nadie contesta, el consultorio sigue vencido y el cron vuelve a preguntar todos los días a las 07:00 (consecuencia de derivar el vencimiento de los datos, decisión 25).
  - No escribe en `turnos`.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
