# Índice del flujo: Sincronizar pantalla de stock

## Visión global

Refresca la planilla de Google Sheets "Control de stock", que es la pantalla
de stock de los dentistas (decisión 13 de `today's plan/control-de-stock.md`).
Hace dos cosas en serie: reescribe la pestaña `Stock` (una fila por insumo,
con estado de compra) y reescribe la pestaña del mes en curso
`Movimientos <mes> <año>` (historial), creándola si no existe; el día 1 también
reescribe la del mes anterior. Lo llaman 4 workflows de conversación después de
cada cambio de stock y un cron diario. Termina en `Escribir hoja del mes`.

## Nodos principales

**Entrada**
- `01-when-executed-by-another-workflow.md` → recibe `consultorio_id`.

**Pestaña "Stock"**
- `02-clear-sheet.md` → borra `Stock!B3:H`.
- `03-consultar-stock-de-planilla.md` → calcula stock y estado de compra por
  insumo.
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

### Pestaña "Stock"

- **`When Executed by Another Workflow` → `Clear sheet`** (Output 0)
  - **Razón**: la pestaña se reescribe entera, así que primero se borra.
  - **Lógica**: sin transformación; el `consultorio_id` viaja en el ítem.

- **`Clear sheet` → `Consultar stock de planilla`** (Output 0)
  - **Razón**: con la pestaña vacía, se calcula lo que hay que mostrar.
  - **Lógica**: consulta por `$json.consultorio_id`; una fila por insumo
    activo, con `estado`.

- **`Consultar stock de planilla` → `Escribir filas`** (Output 0)
  - **Razón**: escribir el resultado.
  - **Lógica**: una fila por ítem, mapeada por encabezado. Con 0 filas (sin
    `alwaysOutputData`) el flujo se corta acá y no devuelve nada.

### Elección de meses

- **`Escribir filas` → `Meses a sincronizar`** (Output 0)
  - **Razón**: pasar de la pestaña `Stock` al historial.
  - **Lógica**: un solo ítem por corrida, sin importar cuántas filas se
    escribieron; devuelve 1 ítem (2 el día 1).

### Creación de la pestaña del mes

`Meses a sincronizar` tiene dos conexiones desde el mismo Output 0:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (conexión 1) | siempre | `Create sheet` (entrada 0) |
| Output 0 (conexión 2) | siempre | `Esperar pestaña` (entrada 1, "Input 2") |

- **`Meses a sincronizar` → `Create sheet`** (Output 0)
  - **Razón**: la pestaña del mes tiene que existir antes de escribirla.
  - **Lógica**: si ya existe, Google responde error y el nodo sigue
    (`onError: continueRegularOutput` y `alwaysOutputData`).

- **`Create sheet` → `Esperar pestaña`** (Output 0, entrada 0)
  - **Razón**: avisar que terminó de crear.
  - **Lógica**: lo que sale no se usa, solo sirve para desbloquear el Merge.

- **`Meses a sincronizar` → `Esperar pestaña`** (Output 0, entrada 1)
  - **Razón**: el Merge devuelve los ítems de esta entrada (bien ligados a su
    mes) y no la salida irregular de `Create sheet`.
  - **Lógica**: `useDataOfInput: 2`.

### Escritura del historial

- **`Esperar pestaña` → `Vaciar pestaña del mes`** (Output 0)
  - **Razón**: la pestaña se reescribe entera.
  - **Lógica**: por ítem, lee el nombre con `$('Meses a sincronizar').item`.

- **`Vaciar pestaña del mes` → `Consultar movimientos del mes`** (Output 0)
  - **Razón**: leer los movimientos con la pestaña ya vacía.
  - **Lógica**: consulta con `$1` = consultorio y `$2` = mes; con
    `alwaysOutputData`, un mes sin movimientos da un ítem `{}`.

- **`Consultar movimientos del mes` → `Armar hoja del mes`** (Output 0)
  - **Razón**: pasar de filas de base de datos a la tabla de la hoja.
  - **Lógica**: ignora el ítem vacío, agrupa por día y arma títulos y
    encabezados.

- **`Armar hoja del mes` → `Escribir hoja del mes`** (Output 0)
  - **Razón**: escribir la tabla en una sola llamada.
  - **Lógica**: `PUT` a la API de valores de Sheets, desde `A1`, con `RAW`.

## Notas del canvas

Sin sticky notes.

## Estado actual del flujo

- **Implementados**: los 11 nodos, workflow activo (id `Cycu3ROINJr965W0`).
- **En desarrollo**: ninguno.
- **Pendientes**: `consultorio_id` fijo en 1 en los llamadores (decisión 24);
  sin `alwaysOutputData` en `Consultar stock de planilla` (0 insumos activos
  cortan el flujo sin respuesta); sin `errorWorkflow` en los ajustes del
  workflow.

## Llamadas a otros workflows

Este workflow no llama a ningún otro. Quién lo llama:

| Llamador (workflow → nodo) | Llama a (workflow, ID) | Tipo |
|---|---|---|
| Ajustar stock (`EDgQdsBlFBtw5kWW`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Registrar cierre de día (`fsXcGxrDrZO6IbQS`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Registrar recuento (`dMjF0o2XoLA8Ykgn`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Agregar insumo (`8vA87uY3ucUcZoJ7`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Actualizar planilla de stock (`Dr5qi021lbslILWt`) → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |

## Historial de cambios

- 2026-09-22 (`today's plan/control-de-stock.md`, pasos 38/39): workflow
  creado con la pestaña `Stock`.
- 2026-09-23 (paso 39c): pestañas mensuales de movimientos; paso 40b: columna
  `Estado`.
- 2026-09-26 (paso 47): regla del stock mínimo (`<=`).
- 2026-09-28 (L10b): índice nuevo, escrito contra n8n (updatedAt
  2026-09-28T21:55:59.476Z).
