# Nodo 05: Actualizar stock_actual

- **ID en n8n**: `95625ef6-888a-4ec8-84d8-d49ff5e5c31d`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Actualizar stock_actual
- **Grupo funcional**: Ajustar stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-10-22T03:22:13.327Z`.

- **Descripción**: Inserta el movimiento de ajuste confirmado y actualiza el saldo en una única sentencia con CTE mov. Devuelve stock_actual como float8; si la sentencia falla, no queda un movimiento aislado.
- **Rol en el sistema**: Es el cambio real del saldo y el registro del movimiento, en una sola sentencia: si algo falla, no queda un movimiento sin su cambio de saldo.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `If: ¿insumo resuelto?` (main, salida 0 → entrada 0)

## Parámetros técnicos

`query` literal:

```sql
WITH mov AS (
  INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, dentista_id, confirmado, nota)
  VALUES ($1, 'ajuste', $2, $3, true, $4)
  RETURNING insumo_id
)
UPDATE insumos
SET stock_actual = stock_actual + $2, updated_at = now()
WHERE id = (SELECT insumo_id FROM mov)
RETURNING stock_actual::float8 AS stock_actual
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Evaluar coincidencias').item.json.insumo_id, $('Evaluar coincidencias').item.json.delta, $('Evaluar coincidencias').item.json.dentista_id, $('Evaluar coincidencias').item.json.nota] }}"
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Inserta el movimiento de ajuste confirmado y actualiza el saldo en una única sentencia con CTE mov. Devuelve stock_actual como float8; si la sentencia falla, no queda un movimiento aislado.
- **Salidas**: `{stock_actual: number}`; cero filas corta la rama antes de sincronizar y responder.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿insumo resuelto?` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Call 'Sincronizar pantalla de stock'` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: El `UPDATE` no repite el filtro por consultorio: confía en la validación de `Buscar insumo`. `now()` solo en `updated_at`, sin comparaciones de fecha. Sin `alwaysOutputData`: si devuelve cero filas, no se ejecutan los destinos.

## Historial de cambios

- 2026-09-15 (`today's plan/control-de-stock.md`): nodo creado con el
    workflow.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
