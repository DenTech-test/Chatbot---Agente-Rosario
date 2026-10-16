# Nodo 06: Call 'Avisar a dentistas del consultorio'

- **ID en n8n**: `fcfdb132-f9cc-468e-ad10-7db98c0c3857`
- **Workflow / archivo**: Registrar compra (`nYSR0XPXOvnZEz0b`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Avisar a dentistas del consultorio'
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:28.451Z`. Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Inicia el aviso al resto sin esperar (waitForSubWorkflow false). El error posterior del enviador se notifica por su errorWorkflow; la respuesta de compra no depende de su envío.
- **Rol en el sistema**: Inicia el aviso al resto sin esperar (waitForSubWorkflow false). El error posterior del enviador se notifica por su errorWorkflow; la respuesta de compra no depende de su envío.
- **Credenciales**: N/A.
- **Entradas**: `¿Avisar al resto?` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "source": "database",
  "workflowId": {
    "__rl": true,
    "value": "otYrSWpO3WHdnBSQ",
    "mode": "id"
  },
  "mode": "once",
  "options": {
    "waitForSubWorkflow": false
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "consultorio_id": "={{ $json.consultorio_id }}",
      "texto": "={{ $json.texto }}",
      "excepto_dentista_id": "={{ $json.excepto_dentista_id }}"
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "consultorio_id",
        "displayName": "consultorio_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "texto",
        "displayName": "texto",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "excepto_dentista_id",
        "displayName": "excepto_dentista_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": false
  }
}
```

## Expresiones clave

**`workflowInputs.value.consultorio_id`**:

```text
={{ $json.consultorio_id }}
```

**`workflowInputs.value.texto`**:

```text
={{ $json.texto }}
```

**`workflowInputs.value.excepto_dentista_id`**:

```text
={{ $json.excepto_dentista_id }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Inicia el aviso al resto sin esperar (waitForSubWorkflow false). El error posterior del enviador se notifica por su errorWorkflow; la respuesta de compra no depende de su envío.

## Salidas

`{ok: true, dentistas, enviados}`; enviados suma todos los envíos exitosos, no solo la última vuelta del loop.

`Armar respuesta` (main, output 0 → entrada 0)

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

## Conexiones

- **Nodo(s) anterior(es)**: `¿Avisar al resto?` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Armar respuesta` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "onError": "continueRegularOutput"
}
```


- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

La sincronización está fijada en consultorio 1; revisar antes de incorporar otro consultorio. La escritura de compra ya ocurrió si Sheets falla después. El resultado usa campos originales del nodo SQL, no la salida de Sheets.

## Sub-workflow invocado

- **Workflow invocado**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tools que expone**: N/A; invoca la operación del workflow indicado.
- **Input que espera**: `workflowInputs.value` y `schema`, copiados completos arriba; N/A si no se envían campos.
- **Output que devuelve**: `{ok: true, dentistas, enviados}`.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:28.451Z`.
