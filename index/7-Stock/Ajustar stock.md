# Índice del flujo: Ajustar stock

## Visión global

Aplica un ajuste manual (con signo) al stock de un insumo del consultorio del
dentista: valida que el insumo sea del consultorio, inserta un movimiento de
tipo `ajuste`, actualiza `stock_actual`, refresca la planilla y devuelve un
mensaje ya redactado. Lo llama la tool `Call 'Ajustar stock'` del agente
"Stock" (pipeline 2). Termina en `Respuesta ok`.

## Nodos principales

- `01-when-executed-by-another-workflow.md` → recibe `dentista_id`,
  `insumo_id`, `delta`, `nota`.
- `02-buscar-insumo.md` → busca el insumo por id, del consultorio y activo.
- `03-evaluar-coincidencias.md` → arma `ok` o `no_encontrado`.
- `04-if-insumo-resuelto.md` → deja pasar solo `ok`.
- `05-insertar-movimiento-de-ajuste.md` → registra el movimiento.
- `06-actualizar-stock-actual.md` → suma el delta al saldo.
- `07-call-sincronizar-pantalla-de-stock.md` → refresca la planilla.
- `08-respuesta-ok.md` → arma la respuesta.

## Conexiones y lógica

### Validación del insumo

- **`When Executed by Another Workflow` → `Buscar insumo`** (Output 0)
  - **Razón**: comprobar antes de escribir que el `insumo_id` existe y es del
    consultorio del dentista.
  - **Lógica**: `SELECT` por `id`, cruzado con `clientes.consultorio_id` y
    `activo`.

- **`Buscar insumo` → `Evaluar coincidencias`** (Output 0)
  - **Razón**: `alwaysOutputData` devuelve `{}` si no hay fila; el Code lo
    convierte en un ítem explícito.
  - **Lógica**: `ok` (con los datos del ajuste) o `no_encontrado` (con
    mensaje).

- **`Evaluar coincidencias` → `If: ¿insumo resuelto?`** (Output 0)
  - **Razón**: decidir si se aplica el ajuste.
  - **Lógica**: `resultado == 'ok'`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `resultado == 'ok'` | `Insertar movimiento de ajuste` |
| Output 1 (false) | cualquier otro | sin nodo conectado (ver "A confirmar con Dueño") |

### Aplicación del ajuste

- **`If: ¿insumo resuelto?` → `Insertar movimiento de ajuste`** (Output 0, true)
  - **Razón**: dejar el historial del cambio.
  - **Lógica**: `INSERT INTO movimientos_stock` tipo `ajuste`.

- **`Insertar movimiento de ajuste` → `Actualizar stock_actual`** (Output 0)
  - **Razón**: cambiar el saldo.
  - **Lógica**: `UPDATE insumos SET stock_actual = stock_actual + delta`.

- **`Actualizar stock_actual` → `Call 'Sincronizar pantalla de stock'`** (Output 0)
  - **Razón**: la planilla es la vista del stock.
  - **Lógica**: llamada con `consultorio_id` fijo en 1, con
    `onError: continueRegularOutput`.

### Respuesta

- **`Call 'Sincronizar pantalla de stock'` → `Respuesta ok`** (Output 0)
  - **Razón**: confirmar el ajuste al agente.
  - **Lógica**: asigna `resultado`, `stock_actual` y `mensaje` leyendo por
    nombre de nodo (no depende de lo que devuelva la sincronización).

## Estado actual del flujo

- **Implementados**: los 8 nodos, activo (id `EDgQdsBlFBtw5kWW`).
- **En desarrollo**: ninguno.
- **Pendientes**: rama false del If sin nodo terminal; pinData del trigger
  desactualizado (ver notas 01 y 04).

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Refrescar la planilla de Google Sheets |

## Historial de cambios

- 2026-09-15 (`today's plan/control-de-stock.md`): workflow creado.
- 2026-09-23 (paso 34d): recibe `insumo_id` en vez del nombre.
- 2026-09-28 (L10a): índice nuevo, escrito contra n8n (updatedAt
  2026-09-23T19:10:36.396Z).
