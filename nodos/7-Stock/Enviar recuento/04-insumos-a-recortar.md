# Nodo 04: Insumos a recortar

- **ID en n8n**: `ac1920e9-9be3-41e9-9a84-a292df32ab67`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Insumos a recortar
- **Grupo funcional**: Enviar recuento, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:39:09.003Z`.

- **Descripción**: Consulta los insumos activos del consultorio y clasifica numero o estado. Un error sale por la salida regular como error y se evalúa después de agrupar; con cero filas emite {}.
- **Rol en el sistema**: Es la lista que se le manda al dentista. La decisión 26 pide que los insumos que no se pueden contar (unidad `uso`, o sin consumo diario estimado) se contesten con un estado (lleno / mitad / casi vacío / vacío) en vez de un número.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `Loop Over Items1` (main, salida 1 → entrada 0)

## Parámetros técnicos

`query` literal:

```sql
SELECT id::int AS insumo_id, nombre, unidad_consumo,
  (CASE WHEN unidad_consumo = 'uso' OR consumo_diario_estimado IS NULL THEN 'estado' ELSE 'numero' END) AS tipo
FROM insumos
WHERE consultorio_id = $1 AND activo
ORDER BY tipo, nombre;
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.consultorio_id] }}"
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Consulta los insumos activos del consultorio y clasifica numero o estado. Un error sale por la salida regular como error y se evalúa después de agrupar; con cero filas emite {}.
- **Salidas**: Una fila por insumo activo, con `tipo` = `numero` o `estado`, hacia `Agrupar insumos`; con error, un ítem con `error` por la salida regular.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items1` (main, salida 1 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Agrupar insumos` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`, `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`, `alwaysOutputData: true`
- **Notas / gotchas**: Con cero filas emite `{}` por `alwaysOutputData: true`; `Agrupar insumos` lo descarta. Nombre: en `today's plan/control-de-stock.md` (paso 36) se llama `Insumos a recontar`; en n8n, `Insumos a recortar` (ver "Discrepancias" del node-list). `insumo_id` sale `::int`. Sin comparaciones de fecha: no aplica zona horaria. No escribe en `turnos`.

## Historial de cambios

- 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-22 (paso 36): al construir se desvió por error a `Consultar turnos pendientes de cierre` (dos nodos sobrantes de la copia); corregido conectándolo directo a `¿Tiene conversación?`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
