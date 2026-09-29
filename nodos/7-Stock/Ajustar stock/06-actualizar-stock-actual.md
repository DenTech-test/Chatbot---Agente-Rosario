# Nodo 06: Actualizar stock_actual

- **ID en n8n**: `95625ef6-888a-4ec8-84d8-d49ff5e5c31d`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Actualizar stock_actual
- **Grupo funcional**: Aplicación del ajuste (rama true)
- **Estado**: Productivo

- **Descripción**:
  Suma el `delta` al `stock_actual` del insumo y devuelve el saldo nuevo.

- **Rol en el sistema**:
  Es el cambio real del saldo; el movimiento del nodo anterior es solo el
  registro.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: ítem `{ id }` de `Insertar movimiento de ajuste`; los datos
  del ajuste se leen por nombre de nodo de `Evaluar coincidencias`.

- **Parámetros técnicos**:
  - Operación `executeQuery`:

```sql
UPDATE insumos
SET stock_actual = stock_actual + $2, updated_at = now()
WHERE id = $1
RETURNING stock_actual
```
  - `queryReplacement`: `={{ [$('Evaluar coincidencias').item.json.insumo_id, $('Evaluar coincidencias').item.json.delta] }}`

- **Expresiones clave**: la de `queryReplacement`.

- **Comportamiento**: actualiza 1 fila (el `id` ya fue validado en
  `Buscar insumo`).

- **Salidas**: `{ stock_actual }`, a `Call 'Sincronizar pantalla de stock'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Insertar movimiento de ajuste`.
  - Nodo(s) siguiente(s): `Call 'Sincronizar pantalla de stock'` (Output 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Este `UPDATE` no repite el filtro por consultorio: confía en la
    validación de `Buscar insumo`.
  - `stock_actual` puede llegar como texto (regla de tipos, sin `::float8`);
    `Respuesta ok` lo asigna con tipo `number`.
  - `now()` solo en `updated_at`, sin comparaciones de fecha.

- **Historial de cambios**:
  - 2026-09-15 (`today's plan/control-de-stock.md`): nodo creado con el
    workflow.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
