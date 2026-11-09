# Nodo 05: Call 'Avisar a dentistas del consultorio'

- **ID en n8n**: `7fb88b5f-bead-4785-8ba7-7d748f3d02f1`
- **Workflow / archivo**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Avisar a dentistas del consultorio'
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo.


- **Descripción**: Envía por consultorio con mode each y espera para saber cuántos destinatarios lo recibieron; excepto_dentista_id 0 incluye a todos.
- **Rol en el sistema**: Envía por consultorio con mode each y espera para saber cuántos destinatarios lo recibieron; excepto_dentista_id 0 incluye a todos.
- **Credenciales**: N/A.
- **Entradas**: `Armar aviso de críticos` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `b17ca4fb-77d3-4089-ad39-5dbe5f9c4d05`; `updatedAt: 2026-11-09T17:35:03.583Z`; leído el 2026-11-09. Publicado = borrador.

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
      "excepto_dentista_id": 0,
      "texto_pt": "={{ $json.texto_pt }}"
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
      },
      {
        "id": "texto_pt",
        "displayName": "texto_pt",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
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

**`workflowInputs.value.texto_pt`**:

```text
={{ $json.texto_pt }}
```

## Comportamiento

Genera y pasa texto_pt además de texto. Traduce insumos conocidos y unidades; conserva los nombres desconocidos y el camino sin críticos.

Envía por consultorio con mode each y espera para saber cuántos destinatarios lo recibieron; excepto_dentista_id 0 incluye a todos.

## Salidas

`{ok: true, dentistas, enviados}`; enviados suma todos los envíos exitosos, no solo la última vuelta del loop.

`Juntar no enviados` (main, output 0 → entrada 0)

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

## Conexiones

- **Nodo(s) anterior(es)**: `Armar aviso de críticos` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Juntar no enviados` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "onError": "continueRegularOutput"
}
```


- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

Se conserva el ítem vacío cuando no hay críticos para devolver un resumen a Sincronizar. Puede llamar al enviador con consultorio 0 sin mandar mensajes. Se deja así por decisión del 13/10. Un crítico incluido en la lista de mañana también puede producir su aviso urgente: ambos mensajes se conservan a propósito.

## Sub-workflow invocado

- **Workflow invocado**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tools que expone**: N/A; invoca la operación del workflow indicado.
- **Input que espera**: `workflowInputs.value` y `schema`, copiados completos arriba; N/A si no se envían campos.
- **Output que devuelve**: `{ok: true, dentistas, enviados}`.

## Historial de cambios

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:53.889Z`.
