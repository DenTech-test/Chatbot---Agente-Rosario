# Nodo 10: Call 'Agregar insumo'

- **ID en n8n**: `d3ed1595-16fa-4229-b60c-233b2c9ab94d`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: Tool Workflow (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Agregar insumo'
- **Grupo funcional**: Tools del agente de Stock (escritura, alta)
- **Estado**: Productivo

- **Descripción**:
  Tool que da de alta un insumo nuevo en el consultorio del dentista, con su
  unidad, cuántos hay ahora y (opcional) un mínimo a tener.

- **Rol en el sistema**:
  Es el paso 5 del pipeline 8 (agregar insumo). Nació de la reunión del
  23/09: los dentistas preguntaron por insumos no cargados (ej. implantes)
  y no había forma de darlos de alta (decisión 36, paso 47 de
  `today's plan/control-de-stock.md`).

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**:
  - Del `AI Agent` (ai_tool): `nombre`, `unidad`, `stock_inicial`,
    `stock_minimo`. `dentista_id` sale del ítem del trigger.

- **Parámetros técnicos**:
  - `workflowId`: `8vA87uY3ucUcZoJ7` (`mode: list`, "Agregar insumo").
  - `workflowInputs.mappingMode`: `defineBelow`; `attemptToConvertTypes:
    false`, `convertFieldsToString: false`; `matchingColumns: []`.
  - Esquema (orden real): `dentista_id` (number), `nombre` (string),
    `unidad` (string), `stock_inicial` (number), `stock_minimo` (string).
  - `description` (literal; **sin** el `=` inicial, a diferencia de las
    demás tools):

```
Agrega un insumo nuevo al stock del consultorio del dentista que está escribiendo. Usar solo después de llamar a Consultar stock y confirmar que no hay ningún insumo parecido cargado, y después de que el dentista confirmó los datos. stock_inicial es cuántos tiene ahora (0 si no tiene). stock_minimo es opcional: texto vacío si no lo dio. No pedir dentista_id, se completa solo. Devuelve resultado: 'ok' (con mensaje ya armado), 'ya_existe' (con el nombre del que ya está), 'sin_consultorio' o 'error'.
```

- **Expresiones clave** (literales):
  - `dentista_id`: `={{ $json.dentista_id }}`
  - `stock_inicial`:
    ```
    ={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('stock_inicial', `Cuántos tiene ahora, en esa unidad. 
    TIpo 'number'`, 'number') }}
    ```
  - `nombre`:
    `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nombre', `Nombre del insumo nuevo, como lo dijo el dentista, con la mayúscula inicial. Tipo 'string'`, 'string') }}`
  - `unidad`:
    ```
    ={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('unidad', `Cómo se cuenta: unidad, par, caja, frasco, etc.
    Tipo 'string'`, 'string') }}
    ```
  - `stock_minimo`:
    ```
    ={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('stock_minimo', `Cuántos quiere tener siempre como mínimo; texto vacío si no dio mínimo.
    Tipo 'string'`, 'string') }}
    ```

- **Comportamiento**:
  Ejecuta el sub-workflow y devuelve su resultado al agente.

- **Salidas**:
  - Al `AI Agent` (ai_tool): `{ resultado: ok | ya_existe | sin_consultorio | error, mensaje, consultorio_id, insumo, movimientos }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `AI Agent` (ai_tool, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Las descripciones de los `$fromAI` traen un typo de origen (`TIpo`) y
    repiten "Tipo 'number'/'string'" a mano; se copian tal cual.
  - `stock_minimo` es string y no number: su descripción dice "texto vacío
    si no dio mínimo", y el sub-workflow lo convierte con
    `NULLIF(trim($5), '')::numeric`. (El motivo de elegir string no está
    escrito en n8n; es coherente con el gotcha de `$fromAI` y valores
    vacíos de la sección 5 del plan de documentación.)

- **Historial de cambios**:
  - 2026-09-26 (`today's plan/control-de-stock.md`, paso 47): tool creada
    junto con el workflow "Agregar insumo" (creado en n8n el 2026-09-26).
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).

---

## Sub-workflow invocado

- **Workflow invocado**: "Agregar insumo" (`8vA87uY3ucUcZoJ7`), documentado en
  `nodos/7-Stock/Agregar insumo/workflow.md`.
- **Tools que expone**: N/A.
- **Input que espera**: `{ dentista_id: number, nombre: string, unidad: string, stock_inicial: number, stock_minimo: string }`.
- **Output que devuelve**: `{ resultado, mensaje, consultorio_id, insumo, movimientos }` (ver el `workflow.md`).
