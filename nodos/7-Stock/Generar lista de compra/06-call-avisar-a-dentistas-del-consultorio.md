# Nodo 06: Call 'Avisar a dentistas del consultorio'

- **ID en n8n**: `c5b146c2-c416-4f08-874c-be19cdb90ab5`
- **Workflow / archivo**: Generar lista de compra (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Avisar a dentistas del consultorio'
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

- **Descripción**: Envía la lista de mañana a todos los dentistas del consultorio; mode each, espera el resultado.
- **Rol en el sistema**: Envía la lista de mañana a todos los dentistas del consultorio; mode each, espera el resultado.
- **Credenciales**: N/A.
- **Entradas**: `Armar mensaje de lista` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "source": "database",
  "workflowId": {
    "__rl": true,
    "value": "otYrSWpO3WHdnBSQ",
    "mode": "id"
  },
  "mode": "each",
  "options": {
    "waitForSubWorkflow": true
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "consultorio_id": "={{ $json.consultorio_id }}",
      "texto": "={{ $json.texto }}",
      "excepto_dentista_id": 0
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

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Envía la lista de mañana a todos los dentistas del consultorio; mode each, espera el resultado.

## Salidas

`{ok: true, dentistas, enviados}`; enviados suma todos los envíos exitosos, no solo la última vuelta del loop.

None (devuelve el resultado al llamador o termina esta rama).

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

## Conexiones

- **Nodo(s) anterior(es)**: `Armar mensaje de lista` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: None (devuelve el resultado al llamador o termina esta rama).

## Manejo de errores (configuración)


```json
{
  "onError": "continueRegularOutput"
}
```


- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

El cambio está **en borrador sin publicar**. No confundir estado de documentación completo con cron activado. Falta configurar `errorWorkflow` antes del paso 46. `lista_enviada_para` y `recordada_at` se marcan antes del envío: un fallo de envío no libera esas reservas automáticamente.

## Sub-workflow invocado

- **Workflow invocado**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tools que expone**: N/A; invoca la operación del workflow indicado.
- **Input que espera**: `workflowInputs.value` y `schema`, copiados completos arriba; N/A si no se envían campos.
- **Output que devuelve**: `{ok: true, dentistas, enviados}`.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
