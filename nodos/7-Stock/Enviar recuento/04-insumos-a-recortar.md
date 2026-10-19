# Nodo 04: Insumos a recortar

- **ID en n8n**: `ac1920e9-9be3-41e9-9a84-a292df32ab67`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Insumos a recortar
- **Grupo funcional**: Cron del recuento de stock (07:00): pide al dentista que cuente los insumos cuando el recuento está vencido
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Trae los insumos activos del consultorio del dentista, marcando si se cuentan con un número o con un estado.

- **Rol en el sistema**:
  Es la lista que se le manda al dentista. La decisión 26 pide que los insumos que no se pueden contar (unidad `uso`, o sin consumo diario estimado) se contesten con un estado (lleno / mitad / casi vacío / vacío) en vez de un número.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: El dentista actual, de `Loop Over Items1` (Output 1); lee `$json.consultorio_id`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operación `executeQuery`:

```sql
SELECT id::int AS insumo_id, nombre, unidad_consumo,
  (CASE WHEN unidad_consumo = 'uso' OR consumo_diario_estimado IS NULL THEN 'estado' ELSE 'numero' END) AS tipo
FROM insumos
WHERE consultorio_id = $1 AND activo
ORDER BY tipo, nombre;
```
  - `queryReplacement`: `={{ [$json.consultorio_id] }}`

- **Expresiones clave**: `={{ [$json.consultorio_id] }}` → el consultorio del dentista.

- **Comportamiento**: Una fila por insumo activo, con `tipo` = `numero` (grupo 1, contable) o `estado` (grupos 2 y 3). Ordena por `tipo` y `nombre`.

- **Salidas**: Un ítem por insumo `{ insumo_id, nombre, unidad_consumo, tipo }` a `¿Tiene conversación?`. Con 0 insumos activos sale un ítem `{}` (`alwaysOutputData`).

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items1` (Output 1).
  - Nodo(s) siguiente(s): `¿Tiene conversación?` (Output 0).

- **Manejo de errores (configuración)**: `alwaysOutputData: true`; sin `onError`, sin `retryOnFail`.

- **Notas / gotchas**:
  - **Nombre**: en `today's plan/control-de-stock.md` (paso 36) el nodo se llama `Insumos a recontar`; en n8n se llama `Insumos a recortar` (ver "Discrepancias" del node-list).
  - **`alwaysOutputData` y 0 insumos**: con el consultorio sin insumos activos sale un solo ítem `{}`; `Armar mensaje de recuento` lo filtra (sus dos filtros piden `tipo`) y arma un mensaje con las dos listas vacías, que igual se manda (ver nota 06).
  - **Regla de tipos**: `insumo_id` sale `::int`. Sin comparaciones de fecha: no aplica zona horaria.
  - No escribe en `turnos`.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-22 (paso 36): al construir se desvió por error a `Consultar turnos pendientes de cierre` (dos nodos sobrantes de la copia); corregido conectándolo directo a `¿Tiene conversación?`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
