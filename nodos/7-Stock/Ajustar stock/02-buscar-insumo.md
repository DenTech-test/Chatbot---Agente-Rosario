# Nodo 02: Buscar insumo

- **ID en n8n**: `686b9d08-83c1-435b-bd19-4027a29b1867`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Buscar insumo
- **Grupo funcional**: Ajustar stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-10-22T03:22:13.327Z`.

- **Descripción**: Busca el insumo activo del consultorio del dentista por ID; devuelve id como int y stock_actual como float8. Sin coincidencias entrega un ítem vacío por alwaysOutputData.
- **Rol en el sistema**: Impide que un dentista toque un insumo de otro consultorio aunque el agente pase un id equivocado (decisión 35 / paso 34d), y trae nombre, unidad y stock para armar el mensaje.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `When Executed by Another Workflow` (main, salida 0 → entrada 0)

## Parámetros técnicos

`query` literal:

```sql
SELECT id::int AS id, nombre, stock_actual::float8 AS stock_actual, unidad_consumo FROM insumos WHERE id = $2 AND consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1) AND activo
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id, $json.insumo_id] }}"
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Devuelve 1 fila si el insumo es del consultorio y está activo. Si no, 0 filas, y `alwaysOutputData` entrega un ítem vacío `{}` a `Evaluar coincidencias`.
- **Salidas**: `{id: number, nombre: string, stock_actual: number, unidad_consumo: string}`; sin coincidencia, `{}`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Evaluar coincidencias` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`, `alwaysOutputData: true`
- **Notas / gotchas**: Con cero filas emite `{}` por `alwaysOutputData: true`; el siguiente nodo recibe un ítem. No compara fechas: no aplica zona horaria.

## Historial de cambios

- 2026-09-23 (paso 34d): búsqueda por `id` en vez de por nombre con `ILIKE`.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
