# Índice del flujo: Ajustar stock

## Visión global

Valida el insumo y registra movimiento y saldo en una sentencia atómica; después sincroniza y responde.

**Fuente**: `n8n-nativo.get_workflow_details`; `updatedAt: 2026-10-22T03:22:13.327Z`. Productivo; publicado = borrador.

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/7-Stock/Ajustar stock/01-when-executed-by-another-workflow.md>) → `When Executed by Another Workflow`.
- [02-buscar-insumo.md](<../../nodos/7-Stock/Ajustar stock/02-buscar-insumo.md>) → `Buscar insumo`.
- [03-evaluar-coincidencias.md](<../../nodos/7-Stock/Ajustar stock/03-evaluar-coincidencias.md>) → `Evaluar coincidencias`.
- [04-if-insumo-resuelto.md](<../../nodos/7-Stock/Ajustar stock/04-if-insumo-resuelto.md>) → `If: ¿insumo resuelto?`.
- [05-actualizar-stock-actual.md](<../../nodos/7-Stock/Ajustar stock/05-actualizar-stock-actual.md>) → `Actualizar stock_actual`.
- [06-call-sincronizar-pantalla-de-stock.md](<../../nodos/7-Stock/Ajustar stock/06-call-sincronizar-pantalla-de-stock.md>) → `Call 'Sincronizar pantalla de stock'`.
- [07-respuesta-ok.md](<../../nodos/7-Stock/Ajustar stock/07-respuesta-ok.md>) → `Respuesta ok`.
- [08-respuesta-no-encontrado.md](<../../nodos/7-Stock/Ajustar stock/08-respuesta-no-encontrado.md>) → `Respuesta no encontrado`.

## Conexiones y lógica

- **`When Executed by Another Workflow` → `Buscar insumo`** (main, salida 0, entrada 0).
  - **Razón**: Busca el insumo activo del consultorio del dentista por ID; devuelve id como int y stock_actual como float8. Sin coincidencias entrega un ítem vacío por alwaysOutputData.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Buscar insumo` → `Evaluar coincidencias`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Evaluar coincidencias` → `If: ¿insumo resuelto?`** (main, salida 0, entrada 0).
  - **Razón**: Si resultado es ok, pasa directamente a Actualizar stock_actual. En false devuelve Respuesta no encontrado sin escribir.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`If: ¿insumo resuelto?` → `Actualizar stock_actual`** (main, salida 0, entrada 0).
  - **Razón**: Inserta el movimiento de ajuste confirmado y actualiza el saldo en una única sentencia con CTE mov. Devuelve stock_actual como float8; si la sentencia falla, no queda un movimiento aislado.
  - **Lógica**: True; los parámetros y condiciones literales están en la nota del nodo.

- **`Actualizar stock_actual` → `Call 'Sincronizar pantalla de stock'`** (main, salida 0, entrada 0).
  - **Razón**: Refresca la planilla del consultorio configurado. En Agregar insumo toma resultado.consultorio_id sin fallback a 1 y se ejecuta solo después de un alta ok.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Call 'Sincronizar pantalla de stock'` → `Respuesta ok`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`If: ¿insumo resuelto?` → `Respuesta no encontrado`** (main, salida 1, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: False; los parámetros y condiciones literales están en la nota del nodo.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Configuración |
|---|---|---|
| `Call 'Sincronizar pantalla de stock'` | `Cycu3ROINJr965W0` | options: `{}`; onError: `continueRegularOutput` |

## Estado actual del flujo

- **Implementados**: 8 nodos y 7 conexiones enumeradas individualmente.
- **En desarrollo**: N/A.
- **Pendientes**: N/A en el alcance documental de esta tanda.

## Historial de cambios

- 2026-09-15 (`today's plan/control-de-stock.md`): workflow creado.
- 2026-09-23 (paso 34d): recibe `insumo_id` en vez del nombre.
- 2026-09-28 (L10a): índice nuevo, escrito contra n8n (updatedAt
  2026-09-23T19:10:36.396Z).
- 2026-10-06 (tanda 1): conexiones contrastadas una por una contra la versión
  publicada `e05f410f-417f-40e6-8f8c-a6811badf131` (updatedAt 2026-10-06T22:18:24.161Z);
  nodos nuevos y respuestas para resultados vacíos documentados.
- 2026-11-03: nodos y conexiones cotejados uno por uno con n8n-nativo; mantenimiento de tanda 4.
