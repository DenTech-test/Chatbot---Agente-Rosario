# Nodo 08: Call 'Registrar cierre de día'

- **ID en n8n**: `dd68c5e3-4e22-49ce-85a8-98542a6133d2`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: Tool Workflow (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Registrar cierre de día'
- **Grupo funcional**: Tools del agente de Stock (escritura, cierre de día)
- **Estado**: Productivo

- **Descripción**:
  Tool que cierra los turnos pendientes del dentista: marca ausentes y
  atendidos y descuenta los insumos según la receta, con ajustes por turno.

- **Rol en el sistema**:
  Es el paso 6 del pipeline 3 (cierre de día). El agente le pasa qué turnos
  faltaron, qué ajustes de insumo hubo y a qué turnos acotar el cierre.
  Sin ella el dentista no podría corregir por WhatsApp lo que el cron de las
  20:00 o el aviso por turno terminado le pidieron.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**:
  - Del `AI Agent` (ai_tool): `ausentes`, `ajustes`, `turno_ids` (los tres
    como texto JSON, que la expresión convierte en lista). `dentista_id`
    sale del ítem del trigger; `confirmado` es fijo.

- **Parámetros técnicos**:
  - `workflowId`: `fsXcGxrDrZO6IbQS` (`mode: list`, "Registrar cierre de
    día").
  - `workflowInputs.mappingMode`: `defineBelow`; `attemptToConvertTypes:
    false`, `convertFieldsToString: false`; `matchingColumns: []`.
  - Esquema (orden real): `dentista_id` (number), `ausentes` (array),
    `ajustes` (array), `confirmado` (boolean), `turno_ids` (array).
  - `description` (literal):

```
=Cierra turnos pendientes del dentista: marca ausentes los turno_id de ausentes, marca atendidos a los demás y descuenta los insumos según la receta. turno_ids acota a qué turnos se aplica: si viene con ids, solo se cierran esos y el resto sigue pendiente; si viene vacío, se cierran todos los pendientes. Cada elemento de ajustes reemplaza (no suma) la cantidad de la receta para ese turno e insumo. No pedir dentista_id ni confirmado, se completan solos. Es idempotente: llamarla dos veces no descuenta dos veces. Devuelve {resultado: ok | sin_pendientes | error, atendidos, ausentes, movimientos, insumos_afectados, ausentes_no_encontrados, turno_ids_no_encontrados, ajustes_ignorados}. sin_pendientes significa que no había nada por marcar, no es un error.
```

- **Expresiones clave** (literales):
  - `confirmado`: `true` (valor fijo, no expresión).
  - `dentista_id`: `={{ $json.dentista_id }}`
  - `ausentes`:
    `={{ JSON.parse($fromAI('ausentes', `Texto JSON con la lista de turno_id (números) de los turnos a los que el paciente NO vino. Ejemplo: [97,99]. Si vinieron todos, el texto []`, 'string') || '[]') }}`
  - `ajustes`:
    `={{ JSON.parse($fromAI('ajustes', `Texto JSON con una lista de objetos con exactamente estas claves: turno_id, insumo_id, cantidad. Uno por cada insumo cuya cantidad usada difiere de la receta; cantidad es el total usado en ese turno. Ejemplo: [{"turno_id":99,"insumo_id":3,"cantidad":2}]. Si no hay ajustes, el texto []`, 'string') || '[]') }}`
  - `turno_ids`:
    `={{ JSON.parse($fromAI('turno_ids', `Texto JSON con la lista de turno_id (números) de los turnos que el dentista nombró. Ejemplo: [97,99]. Si vinieron todos, o si la respuesta es al mensaje de cierre de la noche, el texto []`, 'string') || '[]') }}`

- **Comportamiento**:
  Ejecuta el sub-workflow y devuelve el resultado. `confirmado: true`
  significa que el dentista ya confirmó (el cron de barrido, en cambio, usa
  `false`).

- **Salidas**:
  - Al `AI Agent` (ai_tool): `{ resultado: ok | sin_pendientes | error, atendidos, ausentes, movimientos, insumos_afectados, ausentes_no_encontrados, turno_ids_no_encontrados, ajustes_ignorados }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `AI Agent` (ai_tool, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **`$fromAI` con lista**: pide un string y hace
    `JSON.parse(... || '[]')` (gotcha de `$fromAI(..., 'json')` que no
    acepta listas vacías; sección 5 del plan de documentación). Si el modelo
    manda un texto que no es JSON válido, `JSON.parse` falla y la tool da
    error.
  - **Escribe en `turnos` sin completar `modificado_por`**: ver la nota del
    sub-workflow (`nodos/7-Stock/Registrar cierre de día/workflow.md`).

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): tool creada.
  - 2026-09-23 (paso 34c, v6 del prompt): el prompt pasa a mandar
    `turno_ids` para acotar el cierre a los turnos nombrados o
    preguntados.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).

---

## Sub-workflow invocado

- **Workflow invocado**: "Registrar cierre de día" (`fsXcGxrDrZO6IbQS`),
  documentado en `nodos/7-Stock/Registrar cierre de día/workflow.md`.
- **Tools que expone**: N/A.
- **Input que espera**: `{ dentista_id: number, ausentes: number[], ajustes: [{turno_id, insumo_id, cantidad}], confirmado: boolean, turno_ids: number[] }`.
- **Output que devuelve**: `{ resultado, atendidos, ausentes, movimientos, insumos_afectados, ausentes_no_encontrados, turno_ids_no_encontrados, ajustes_ignorados }`.
