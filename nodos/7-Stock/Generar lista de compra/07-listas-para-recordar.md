# Nodo 07: Listas para recordar

- **ID en n8n**: `115400f8-fb8c-4e6a-9552-bdae9fc361fc`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Listas para recordar
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Lee listas programadas pendientes con al menos 47 horas y recordada_at nulo; agrupa IDs y proveedores por consultorio. No marca el recordatorio antes del envío.
- **Rol en el sistema**: Encuentra las compras sin confirmar para el recordatorio único. Solo lee: la marca se escribe después de entregarlo, para poder reintentar.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `Schedule Trigger` (main, salida 0 → entrada 0)

## Parámetros técnicos

`query` literal:

```sql
SELECT l.consultorio_id::int AS consultorio_id,
       string_agg(l.id::text, ',' ORDER BY l.id) AS lista_ids,
       string_agg(COALESCE(p.nombre, 'lo que no tiene proveedor'), ', ' ORDER BY p.nombre) AS proveedores
FROM listas_compra l
JOIN consultorios c ON c.id = l.consultorio_id
LEFT JOIN proveedores p ON p.id = l.proveedor_id
WHERE c.avisos_stock_activos
  AND l.estado = 'pendiente'
  AND l.motivo = 'programada'
  AND l.recordada_at IS NULL
  AND l.created_at <= now() - interval '47 hours'
GROUP BY l.consultorio_id
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Lee listas programadas pendientes con al menos 47 horas y recordada_at nulo; agrupa IDs y proveedores por consultorio. No marca el recordatorio antes del envío.
- **Salidas**: `{consultorio_id: number, lista_ids: string, proveedores: string}` por consultorio.

- **Conexiones**:
  - Nodo(s) anterior(es): `Schedule Trigger` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Armar recordatorio` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`, `alwaysOutputData: true`, `executeOnce: true`
- **Notas / gotchas**: Con cero filas emite `{}` por `alwaysOutputData: true`; el siguiente nodo recibe un ítem.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Solo selecciona listas, devuelve lista_ids y reintenta la lectura; no marca antes del envío.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
