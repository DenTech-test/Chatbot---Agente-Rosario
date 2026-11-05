# Índice del flujo: Sincronizar pantalla de stock

## Visión global

Consulta y arma los movimientos mensuales antes de borrar cada pestaña. Conserva la rama independiente de alertas críticas.

**Fuente**: `n8n-nativo.get_workflow_details`; `updatedAt: 2026-10-22T03:22:15.017Z`. Productivo; publicado = borrador.

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/01-when-executed-by-another-workflow.md>) → `When Executed by Another Workflow`.
- [02-clear-sheet.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/02-clear-sheet.md>) → `Clear sheet`.
- [03-consultar-stock-de-planilla.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/03-consultar-stock-de-planilla.md>) → `Consultar stock de planilla`.
- [04-escribir-filas.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/04-escribir-filas.md>) → `Escribir filas`.
- [05-meses-a-sincronizar.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/05-meses-a-sincronizar.md>) → `Meses a sincronizar`.
- [06-create-sheet.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/06-create-sheet.md>) → `Create sheet`.
- [07-esperar-pestana.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/07-esperar-pestana.md>) → `Esperar pestaña`.
- [08-vaciar-pestana-del-mes.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/08-vaciar-pestana-del-mes.md>) → `Vaciar pestaña del mes`.
- [09-consultar-movimientos-del-mes.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/09-consultar-movimientos-del-mes.md>) → `Consultar movimientos del mes`.
- [10-armar-hoja-del-mes.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/10-armar-hoja-del-mes.md>) → `Armar hoja del mes`.
- [11-escribir-hoja-del-mes.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/11-escribir-hoja-del-mes.md>) → `Escribir hoja del mes`.
- [12-recuperar-filas-de-stock.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/12-recuperar-filas-de-stock.md>) → `Recuperar filas de stock`.
- [13-call-avisar-criticos.md](<../../nodos/7-Stock/Sincronizar pantalla de stock/13-call-avisar-criticos.md>) → `Call 'Avisar críticos'`.

## Conexiones y lógica

- **`When Executed by Another Workflow` → `Consultar stock de planilla`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Consultar stock de planilla` → `Clear sheet`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Clear sheet` → `Recuperar filas de stock`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Recuperar filas de stock` → `Escribir filas`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Escribir filas` → `Meses a sincronizar`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Meses a sincronizar` → `Create sheet`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Create sheet` → `Esperar pestaña`** (main, salida 0, entrada 0).
  - **Razón**: Espera las dos entradas y devuelve los meses de Input 2. La salida consulta los movimientos antes de borrar la pestaña.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Esperar pestaña` → `Consultar movimientos del mes`** (main, salida 0, entrada 0).
  - **Razón**: Consulta los movimientos del consultorio y mes. Se ejecuta antes de borrar la pestaña; si falla la consulta, el borrado no llega a ejecutarse.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Consultar movimientos del mes` → `Armar hoja del mes`** (main, salida 0, entrada 0).
  - **Razón**: Agrupa los movimientos por día y construye values para cada mes. Sin movimientos genera una fila explícita; entrega la tabla al borrado de la pestaña.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Armar hoja del mes` → `Vaciar pestaña del mes`** (main, salida 0, entrada 0).
  - **Razón**: Borra la pestaña después de consultar y armar su contenido. Obtiene pestana del ítem entrante de Armar hoja del mes.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Vaciar pestaña del mes` → `Escribir hoja del mes`** (main, salida 0, entrada 0).
  - **Razón**: Escribe por PUT desde A1 la tabla del mes, después del borrado. Lee pestana y values de Armar hoja del mes para conservarlos aunque el borrado cambie el ítem.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Meses a sincronizar` → `Esperar pestaña`** (main, salida 0, entrada 1).
  - **Razón**: Espera las dos entradas y devuelve los meses de Input 2. La salida consulta los movimientos antes de borrar la pestaña.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`When Executed by Another Workflow` → `Call 'Avisar críticos'`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Configuración |
|---|---|---|
| `Call 'Avisar críticos'` | `GQnLCLDo45VTzuBd` | options: `{"waitForSubWorkflow": false}`; onError: `continueRegularOutput` |

## Estado actual del flujo

- **Implementados**: 13 nodos y 13 conexiones enumeradas individualmente.
- **En desarrollo**: N/A.
- **Pendientes**: N/A en el alcance documental de esta tanda.

## Historial de cambios

- 2026-09-22 (`today's plan/control-de-stock.md`, pasos 38/39): workflow
  creado con la pestaña `Stock`.
- 2026-09-23 (paso 39c): pestañas mensuales de movimientos; paso 40b: columna
  `Estado`.
- 2026-09-26 (paso 47): regla del stock mínimo (`<=`).
- 2026-09-28 (L10b): índice nuevo, escrito contra n8n (updatedAt
  2026-09-28T21:55:59.476Z).
- 2026-10-06 (tanda 1): conexiones contrastadas una por una contra la versión
  publicada `65469fb5-951c-4630-9849-da8658c58262` (updatedAt 2026-10-06T22:18:24.526Z);
  nodos nuevos y respuestas para resultados vacíos documentados.

- 2026-10-15: vista estado_compra_insumos, nuevo llamador Registrar compra y rama hacia Avisar críticos. 13 nodos, 13 conexiones main verificadas. Versión publicada `99512b90-ae61-406c-8595-3590609a97d9`, igual al borrador; `updatedAt: 2026-10-13T15:57:13.311Z`.
- 2026-11-03: nodos y conexiones cotejados uno por uno con n8n-nativo; mantenimiento de tanda 4.
