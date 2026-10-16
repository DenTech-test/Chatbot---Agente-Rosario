# Índice del flujo: Sincronizar pantalla de stock

## Visión global

Refresca la planilla de Google Sheets "Control de stock", que es la pantalla
de stock de los dentistas (decisión 13 de `today's plan/control-de-stock.md`).
Primero consulta la base; solo después vacía y reescribe Stock. Si el SELECT falla, Stock conserva sus datos. Sin insumos activos escribe una fila explícita y sigue al historial.
Además inicia Avisar críticos sin esperar su respuesta desde la salida del trigger. En la rama de Sheets hace dos cosas en serie: reescribe la pestaña `Stock` (una fila por insumo,
con estado de compra) y reescribe la pestaña del mes en curso
`Movimientos <mes> <año>` (historial), creándola si no existe; el día 1 también
reescribe la del mes anterior. Lo llaman 5 workflows de conversación después de
cada cambio de stock y un cron diario. La rama de Sheets termina en `Escribir hoja del mes`.

## Nodos principales

**Entrada**
- `01-when-executed-by-another-workflow.md` → recibe `consultorio_id`.
- `13-call-avisar-criticos.md` → inicia revisión global de críticos sin esperar.

**Pestaña "Stock"**
- `03-consultar-stock-de-planilla.md` → lee la vista estado_compra_insumos antes de borrar, sin duplicar la fórmula de estado.
- `02-clear-sheet.md` → borra `Stock!B3:H` una sola vez.
- `12-recuperar-filas-de-stock.md` → recupera las filas, o arma «Sin insumos activos».
- `04-escribir-filas.md` → agrega las filas a la pestaña.

**Historial "Movimientos <mes> <año>"**
- `05-meses-a-sincronizar.md` → mes en curso (y el anterior el día 1).
- `06-create-sheet.md` → crea la pestaña; si existe, sigue.
- `07-esperar-pestana.md` → espera la creación y deja pasar los meses.
- `08-vaciar-pestana-del-mes.md` → vacía la pestaña del mes.
- `09-consultar-movimientos-del-mes.md` → movimientos del mes en texto.
- `10-armar-hoja-del-mes.md` → arma la tabla con títulos por día.
- `11-escribir-hoja-del-mes.md` → escribe la tabla con la API de Sheets.

## Conexiones y lógica

### Rama de alertas (desde el mismo trigger)

- **`When Executed by Another Workflow` → `Call 'Avisar críticos'`** (main, output 0, entrada 0)
  - **Razón**: revisar críticos después de cambios de stock sin hacer depender el refresco de Sheets del envío.
  - **Lógica**: mode once, waitForSubWorkflow false, sin inputs; revisa todos los consultorios. El workflow invocado tiene errorWorkflow propio.

### Pestaña Stock: consultar, borrar y recuperar

- **`When Executed by Another Workflow` → `Consultar stock de planilla`** (Output 0, entrada 0)
  - **Razón**: SELECT antes de borrar Stock; `queryReplacement` lee `$('When Executed by Another Workflow').first().json.consultorio_id`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Consultar stock de planilla` → `Clear sheet`** (Output 0, entrada 0)
  - **Razón**: Borra `Stock!B3:H` una sola vez (`executeOnce: true`), incluso con muchas filas; el SELECT emite `{}` si no hay insumos.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Clear sheet` → `Recuperar filas de stock`** (Output 0, entrada 0)
  - **Razón**: Lee todos los resultados del SELECT por nombre y descarta `{}`. Sin filas válidas crea «Sin insumos activos».
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Recuperar filas de stock` → `Escribir filas`** (Output 0, entrada 0)
  - **Razón**: Escribe cada insumo o la fila de stock vacío, con el mapeo existente de siete columnas.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Historial mensual (sin cambios de conexiones)

- **`Escribir filas` → `Meses a sincronizar`** (Output 0, entrada 0)
  - **Razón**: Elige el mes actual y, el día 1, también el anterior.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Meses a sincronizar` → `Create sheet`** (Output 0, entrada 0)
  - **Razón**: Intenta crear la pestaña mensual; continúa si ya existe.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Meses a sincronizar` → `Esperar pestaña`** (Output 0, entrada 1)
  - **Razón**: Merge espera ambas entradas y devuelve los meses de Input 2 (`useDataOfInput: 2`).
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Create sheet` → `Esperar pestaña`** (Output 0, entrada 0)
  - **Razón**: Merge espera ambas entradas y devuelve los meses de Input 2 (`useDataOfInput: 2`).
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Esperar pestaña` → `Vaciar pestaña del mes`** (Output 0, entrada 0)
  - **Razón**: Borra la pestaña del mes antes de escribir su historial; este orden mensual no cambió.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Vaciar pestaña del mes` → `Consultar movimientos del mes`** (Output 0, entrada 0)
  - **Razón**: SELECT de movimientos por consultorio y mes; `alwaysOutputData` permite meses vacíos.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Consultar movimientos del mes` → `Armar hoja del mes`** (Output 0, entrada 0)
  - **Razón**: Agrupa movimientos por día e ignora el ítem vacío.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Armar hoja del mes` → `Escribir hoja del mes`** (Output 0, entrada 0)
  - **Razón**: PUT a Sheets desde A1 con RAW.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

## Notas del canvas

Sin sticky notes.

## Estado actual del flujo

- **Implementados**: los 13 nodos, workflow activo (id `Cycu3ROINJr965W0`).
- **En desarrollo**: ninguno.
- **Pendientes**: `consultorio_id` fijo en 1 en los llamadores (decisión 24); sin `errorWorkflow` en los ajustes del
  workflow.

## Llamadas a otros workflows

Invoca `Avisar críticos` (`GQnLCLDo45VTzuBd`) desde `Call 'Avisar críticos'` (Execute Workflow, sin esperar). Quién lo llama:

| Llamador (workflow → nodo) | Llama a (workflow, ID) | Tipo |
|---|---|---|
| Ajustar stock (`EDgQdsBlFBtw5kWW`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Registrar cierre de día (`fsXcGxrDrZO6IbQS`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Registrar recuento (`dMjF0o2XoLA8Ykgn`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Agregar insumo (`8vA87uY3ucUcZoJ7`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Registrar compra (`nYSR0XPXOvnZEz0b`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Actualizar planilla de stock (`Dr5qi021lbslILWt`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |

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
