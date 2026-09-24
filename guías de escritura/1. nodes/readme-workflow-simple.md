# Template para workflows simples (una sola nota)

## Qué es esto
Plantilla para documentar un workflow chico entero en una sola nota, en vez de
una nota por nodo. Se usa cuando el workflow tiene **4 nodos o menos y ninguna
rama** (If / Switch / Filter). Si un workflow simple crece y suma una rama o
pasa de 4 nodos, se pasa a una nota por nodo con `readme-nodes-2.md`.

Se guarda como `nodos/<grupo>/<workflow>/workflow.md`. Si un campo no aplica,
se escribe `N/A`, sin borrarlo.

---

## PLANTILLA

# Workflow: [nombre exacto en n8n]

- **ID del workflow**: `…`
- **Grupo**: `N-Nombre`
- **Estado**: Productivo / En pruebas / Deprecado
- **`updatedAt` documentado**: fecha de n8n de la versión que describe esta nota

## Propósito
Qué resuelve, en 1-3 frases, y qué pasaría si no existiera.

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|

## Entrada (trigger)
- Inputs que espera (nombre, tipo y ejemplo real).
- Si lo llama un AI Agent: la descripción de la tool y los `$fromAI(...)` literales.

## Nodos, en orden
Por cada nodo:

### N. [Nombre visible] — `[tipo n8n]` — ID `…`
- **Qué hace**: 1-2 frases.
- **Parámetros / query / expresiones**: literales, en bloque de código.
- **Credencial**: nombre (id `…`), o N/A.
- **Manejo de errores**: `onError`, `retryOnFail`, `alwaysOutputData`, o N/A.

## Conexiones
`Nodo A` → `Nodo B` → … (una línea por conexión).

## Salida
Qué devuelve al que lo llamó (shape o ejemplo real). Qué pasa si no hay
resultados (0 filas).

## Notas / gotchas
Configuraciones críticas o cosas que ya rompieron antes.

## Historial de cambios
- AAAA-MM-DD: descripción.
