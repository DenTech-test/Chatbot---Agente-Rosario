# Índice del flujo: Agregar insumo

## Visión global

Solo sincroniza la pantalla si el alta es ok; los demás resultados responden directamente.

**Fuente**: `n8n-nativo.get_workflow_details`; `updatedAt: 2026-11-01T01:39:15.830Z`. Productivo; publicado = borrador.

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/7-Stock/Agregar insumo/01-when-executed-by-another-workflow.md>) → `When Executed by Another Workflow`.
- [02-agregar-insumo-a-la-base.md](<../../nodos/7-Stock/Agregar insumo/02-agregar-insumo-a-la-base.md>) → `Agregar insumo a la base`.
- [03-se-agrego.md](<../../nodos/7-Stock/Agregar insumo/03-se-agrego.md>) → `¿Se agregó?`.
- [04-call-sincronizar-pantalla-de-stock.md](<../../nodos/7-Stock/Agregar insumo/04-call-sincronizar-pantalla-de-stock.md>) → `Call 'Sincronizar pantalla de stock'`.
- [05-respuesta.md](<../../nodos/7-Stock/Agregar insumo/05-respuesta.md>) → `Respuesta`.

## Conexiones y lógica

- **`When Executed by Another Workflow` → `Agregar insumo a la base`** (main, salida 0, entrada 0).
  - **Razón**: Valida consultorio, duplicados, stock inicial obligatorio y mínimo opcional; inserta el insumo y su movimiento de alta cuando corresponde. Siempre devuelve una fila resultado; los errores de negocio no disparan sincronización.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Agregar insumo a la base` → `¿Se agregó?`** (main, salida 0, entrada 0).
  - **Razón**: Evalúa resultado.resultado igual a ok. Solo true sincroniza la pantalla; false entrega Respuesta directamente, sin llamar a Sincronizar.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Se agregó?` → `Call 'Sincronizar pantalla de stock'`** (main, salida 0, entrada 0).
  - **Razón**: Refresca la planilla del consultorio configurado. En Agregar insumo toma resultado.consultorio_id sin fallback a 1 y se ejecuta solo después de un alta ok.
  - **Lógica**: True; los parámetros y condiciones literales están en la nota del nodo.

- **`Call 'Sincronizar pantalla de stock'` → `Respuesta`** (main, salida 0, entrada 0).
  - **Razón**: Devuelve el resultado original de Agregar insumo a la base, tanto después de sincronizar un alta ok como directamente para resultados que no agregaron nada.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Se agregó?` → `Respuesta`** (main, salida 1, entrada 0).
  - **Razón**: Devuelve el resultado original de Agregar insumo a la base, tanto después de sincronizar un alta ok como directamente para resultados que no agregaron nada.
  - **Lógica**: False; los parámetros y condiciones literales están en la nota del nodo.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Configuración |
|---|---|---|
| `Call 'Sincronizar pantalla de stock'` | `Cycu3ROINJr965W0` | options: `{}`; onError: `continueRegularOutput` |

## Estado actual del flujo

- **Implementados**: 5 nodos y 5 conexiones enumeradas individualmente.
- **En desarrollo**: N/A.
- **Pendientes**: N/A en el alcance documental de esta tanda.

## Historial de cambios

- 2026-11-03: nodos y conexiones cotejados uno por uno con n8n-nativo; mantenimiento de tanda 4.
