# Nodo 05: Insertar movimiento de ajuste

- **ID en n8n**: `8edfe279-d33d-4673-a855-3857fb6e73d1`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Insertar movimiento de ajuste
- **Grupo funcional**: Aplicación del ajuste (rama true)
- **Estado**: Deprecado; nodo eliminado en la Parte 1 de tanda 4. Movimiento integrado en Actualizar stock_actual.

- **Descripción**:
  Inserta en `movimientos_stock` un movimiento de tipo `ajuste` con el
  `delta` con signo.

- **Rol en el sistema**:
  Deja el historial del cambio (quién, cuánto, por qué) antes de tocar el
  saldo.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: ítem `ok` de `Evaluar coincidencias` (vía el If).

- **Parámetros técnicos**:
  - Operación `executeQuery`:

```sql
INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, dentista_id, nota)
VALUES ($1, 'ajuste', $2, $3, $4)
RETURNING id
```
  - `queryReplacement`: `={{ [$json.insumo_id, $json.delta, $json.dentista_id, $json.nota] }}`

- **Expresiones clave**: la de `queryReplacement`, arriba.

- **Comportamiento**: una fila insertada por llamada.

- **Salidas**: `{ id }` del movimiento, a `Actualizar stock_actual`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿insumo resuelto?` (Output 0).
  - Nodo(s) siguiente(s): `Actualizar stock_actual` (Output 0).

- **Manejo de errores (configuración)**: N/A (sin `alwaysOutputData`, sin
  `onError`). El `INSERT ... RETURNING` siempre devuelve 1 fila.

- **Notas / gotchas**:
  - No pasa `confirmado`: usa el valor por defecto de la columna (a
    diferencia de "Registrar cierre de día" y "Registrar recuento", que lo
    mandan `true`). ⚠️ El default no se leyó en esta sesión.
  - **No es atómico con `Actualizar stock_actual`**: son dos nodos
    separados; si el segundo falla queda el movimiento sin el cambio de
    saldo.
  - Zona horaria: no compara fechas. No escribe en `turnos`.

- **Historial de cambios**:
  - 2026-09-15 (`today's plan/control-de-stock.md`): nodo creado con el
    workflow.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
