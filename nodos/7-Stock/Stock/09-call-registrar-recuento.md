# Nodo 09: Call 'Registrar recuento'

- **ID en n8n**: `16c6f748-2fe4-48c5-948c-951627a2c93a`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: Tool Workflow (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Registrar recuento'
- **Grupo funcional**: Tools del agente de Stock (escritura, recuento)
- **Estado**: Productivo

- **Descripción**:
  Tool que registra un recuento físico: fija el `stock_actual` de uno o
  varios insumos en el valor que dio el dentista (número o estado
  aproximado).

- **Rol en el sistema**:
  Es el paso 3 del pipeline 4 (recuento periódico). A diferencia del ajuste
  (pipeline 2), no pide confirmación ni calcula deltas: lo que dijo el
  dentista ya es el dato final.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**:
  - Del `AI Agent` (ai_tool): `conteos` (texto JSON). `dentista_id` sale del
    ítem del trigger.

- **Parámetros técnicos**:
  - `workflowId`: `dMjF0o2XoLA8Ykgn` (`mode: list`, "Registrar recuento").
  - `workflowInputs.mappingMode`: `defineBelow`; `attemptToConvertTypes:
    false`, `convertFieldsToString: false`; `matchingColumns: []`.
  - Esquema: `dentista_id` (number), `conteos` (array).
  - `description` (literal):

```
=Registra un recuento físico
  de stock: para cada `{insumo_id, valor}` de `conteos`, fija `stock_actual` en
  ese valor (no lo suma) e inserta un movimiento tipo recuento. `valor` es
  texto: un número si el dentista contó, o uno de `lleno`/`mitad`/`casi_vacio`/
  `vacio` si describió un estado aproximado. No pedir dentista_id. Devuelve
  {resultado: ok, insumos_actualizados: [{insumo_id, nombre, unidad,
  stock_actual}], insumos_no_encontrados: [insumo_id...]}.
```

- **Expresiones clave** (literales):
  - `dentista_id`: `={{ $json.dentista_id }}`
  - `conteos`:
    `={{ JSON.parse($fromAI('conteos', 'Texto JSON con la lista de conteos [{insumo_id, valor}]. valor es un número como texto o uno de lleno/mitad/casi_vacio/vacio. Ejemplo: [{"insumo_id":1,"valor":"300"},{"insumo_id":9,"valor":"mitad"}]. Si no hay nada que registrar, el texto []', 'string') || '[]') }}`

- **Comportamiento**:
  Ejecuta el sub-workflow y devuelve su resultado al agente.

- **Salidas**:
  - Al `AI Agent` (ai_tool): `{ resultado: 'ok', insumos_actualizados: [...], insumos_no_encontrados: [...] }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `AI Agent` (ai_tool, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `$fromAI` con lista: string + `JSON.parse(... || '[]')` (gotcha de la
    sección 5 del plan de documentación). Un texto no JSON hace fallar la
    tool.
  - Esta tool usa comillas simples para la descripción del `$fromAI`
    (las otras usan backticks); no cambia nada.
  - El sub-workflow **no filtra por consultorio** los `insumo_id` que recibe:
    ver `nodos/7-Stock/Registrar recuento/workflow.md` y "A confirmar con
    Dueño".

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): tool creada
    con el recuento periódico.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).

---

## Sub-workflow invocado

- **Workflow invocado**: "Registrar recuento" (`dMjF0o2XoLA8Ykgn`),
  documentado en `nodos/7-Stock/Registrar recuento/workflow.md`.
- **Tools que expone**: N/A.
- **Input que espera**: `{ dentista_id: number, conteos: [{ insumo_id: number, valor: string }] }`.
- **Output que devuelve**: `{ resultado: 'ok', insumos_actualizados: [{insumo_id, nombre, unidad, stock_actual}], insumos_no_encontrados: [insumo_id...] }`.
