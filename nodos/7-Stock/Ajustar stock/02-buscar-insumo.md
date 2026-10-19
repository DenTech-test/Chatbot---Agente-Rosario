# Nodo 02: Buscar insumo

- **ID en n8n**: `686b9d08-83c1-435b-bd19-4027a29b1867`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Buscar insumo
- **Grupo funcional**: Validación del insumo antes del ajuste
- **Estado**: Productivo

- **Descripción**:
  Busca el insumo por `id`, comprobando que pertenece al consultorio del
  dentista y que está activo.

- **Rol en el sistema**:
  Impide que un dentista toque un insumo de otro consultorio aunque el agente
  pase un id equivocado (decisión 35 / paso 34d), y trae nombre, unidad y
  stock para armar el mensaje.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: `{ dentista_id, insumo_id, delta, nota }` de `When Executed
  by Another Workflow`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operación `executeQuery`:

```sql
SELECT id, nombre, stock_actual, unidad_consumo
FROM insumos
WHERE id = $2
  AND consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)
  AND activo
```
  - `queryReplacement`: `={{ [$json.dentista_id, $json.insumo_id] }}`

- **Expresiones clave**: la de `queryReplacement`, arriba.

- **Comportamiento**: devuelve 1 fila si el insumo es del consultorio y está
  activo; 0 filas si no.

- **Salidas**: `{ id, nombre, stock_actual, unidad_consumo }` o `{}` (0
  filas), a `Evaluar coincidencias`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `Evaluar coincidencias` (Output 0).

- **Manejo de errores (configuración)**: `alwaysOutputData: true`; sin
  `onError` ni reintentos. Con 0 filas manda `{}` y el Code siguiente lo
  filtra (`r && r.id`) y devuelve `no_encontrado`: bien resuelto.

- **Notas / gotchas**:
  - El `SELECT` no castea (`id`, `stock_actual` pueden llegar como texto,
    regla de tipos del paso 32 de `today's plan/control-de-stock.md`); acá no
    daña porque el resultado se usa en un Code y en un mensaje de texto.
  - Zona horaria: no compara fechas.

- **Historial de cambios**:
  - 2026-09-23 (paso 34d): búsqueda por `id` en vez de por nombre con `ILIKE`.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
