# Nodo 12: Call 'Registrar compra'

- **ID en n8n**: `6fd5b778-df5f-45de-88e0-cbf9fd135056`
- **Workflow / archivo**: Stock (`p3z8kXAtFMURi26C`).
- **Tipo**: `@n8n/n8n-nodes-langchain.toolWorkflow` (v2.2).
- **Nombre visible**: Call 'Registrar compra'
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `fae7237f-4f72-407a-934e-6bff14a755cd`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:00:01.479Z`. Productivo; versión publicada `fae7237f-4f72-407a-934e-6bff14a755cd`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Tool del pipeline 10: confirma las listas y excepciones obtenidas de Consultar listas de compra, suma stock de forma idempotente y avisa al resto.
- **Rol en el sistema**: Tool del pipeline 10: confirma las listas y excepciones obtenidas de Consultar listas de compra, suma stock de forma idempotente y avisa al resto.
- **Credenciales**: N/A.
- **Entradas**: None (entrada del workflow).

## Parámetros técnicos


```json
{
  "workflowId": {
    "__rl": true,
    "value": "nYSR0XPXOvnZEz0b",
    "mode": "id"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "dentista_id": "={{ $json.dentista_id }}",
      "lista_ids": "={{ JSON.parse($fromAI('lista_ids', `Texto JSON con los lista_id (números) de las listas que el dentista dice que compró, sacados de \"Consultar listas de compra\". Si dijo que compró todo, todas las pendientes. Ejemplo: [12,13]`, 'string') || '[]') }}",
      "excepciones": "={{ JSON.parse($fromAI('excepciones', `Texto JSON con una lista de objetos con exactamente estas claves: item_id, cantidad. Uno por cada ítem de la lista cuya cantidad comprada difiere de la sugerida; cantidad es lo que compró, en la unidad de la lista (cajas, frascos), y 0 si no lo consiguió. Ejemplo: [{\"item_id\":45,\"cantidad\":2}]. Si compró todo tal cual, el texto []`, 'string') || '[]') }}"
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "dentista_id",
        "displayName": "dentista_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "lista_ids",
        "displayName": "lista_ids",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "array",
        "removed": false
      },
      {
        "id": "excepciones",
        "displayName": "excepciones",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "array",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": false
  }
}
```

**`description` literal:**

```text
=Registra que el dentista compró una o más listas de compra: las marca compradas, suma al stock lo recibido (la sugerida, o lo de excepciones) y avisa a los demás dentistas del consultorio. El primero que confirma una lista la cierra: si otro ya la había cargado, vuelve en ya_cargadas y no suma de nuevo. No pedir dentista_id, se completa solo. Si alguna excepción trae un item_id que no es de esas listas, no registra nada y devuelve excepcion_invalida. Devuelve {resultado: ok | ya_cargada | sin_pendientes | excepcion_invalida | sin_consultorio | error, registradas, items, stock_nuevo, ya_cargadas, no_encontradas, excepciones_invalidas}. ya_cargada, sin_pendientes y excepcion_invalida no son errores del sistema.
```

## Expresiones clave

**`workflowInputs.value.dentista_id`**:

```text
={{ $json.dentista_id }}
```

**`workflowInputs.value.lista_ids`**:

```text
={{ JSON.parse($fromAI('lista_ids', `Texto JSON con los lista_id (números) de las listas que el dentista dice que compró, sacados de "Consultar listas de compra". Si dijo que compró todo, todas las pendientes. Ejemplo: [12,13]`, 'string') || '[]') }}
```

**`workflowInputs.value.excepciones`**:

```text
={{ JSON.parse($fromAI('excepciones', `Texto JSON con una lista de objetos con exactamente estas claves: item_id, cantidad. Uno por cada ítem de la lista cuya cantidad comprada difiere de la sugerida; cantidad es lo que compró, en la unidad de la lista (cajas, frascos), y 0 si no lo consiguió. Ejemplo: [{"item_id":45,"cantidad":2}]. Si compró todo tal cual, el texto []`, 'string') || '[]') }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Tool del pipeline 10: confirma las listas y excepciones obtenidas de Consultar listas de compra, suma stock de forma idempotente y avisa al resto.

## Salidas

`{resultado, registradas, items, stock_nuevo, ya_cargadas, no_encontradas, excepciones_invalidas}`; resultado: ok, ya_cargada, sin_pendientes, excepcion_invalida, sin_consultorio o error.

`AI Agent` (ai_tool, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: None (entrada del workflow).
- **Nodo(s) siguiente(s)**: `AI Agent` (ai_tool, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Sub-workflow invocado

- **Workflow invocado**: Registrar compra (`nYSR0XPXOvnZEz0b`).
- **Tools que expone**: N/A; invoca la operación del workflow indicado.
- **Input que espera**: `workflowInputs.value` y `schema`, copiados completos arriba; N/A si no se envían campos.
- **Output que devuelve**: `{resultado, registradas, items, stock_nuevo, ya_cargadas, no_encontradas, excepciones_invalidas}`. resultado puede ser ok, ya_cargada, sin_pendientes, excepcion_invalida, sin_consultorio o error.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:00:01.479Z`.
