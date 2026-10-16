# Nodo 04: Call 'Generar lista de compras'

- **ID en n8n**: `15b391ad-5e10-4a82-a10f-4a6b7948451e`
- **Workflow / archivo**: Generar lista de compra (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Generar lista de compras'
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

- **Descripción**: Llama una vez por consultorio al generador en plural y espera su respuesta; si Postgres emite success sin consultorio puede hacer una llamada vacía sin generar listas.
- **Rol en el sistema**: Llama una vez por consultorio al generador en plural y espera su respuesta; si Postgres emite success sin consultorio puede hacer una llamada vacía sin generar listas.
- **Credenciales**: N/A.
- **Entradas**: `Consultorios que compran mañana` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "workflowId": {
    "__rl": true,
    "value": "01UuCF3kex78L22W",
    "mode": "list",
    "cachedResultUrl": "/workflow/01UuCF3kex78L22W",
    "cachedResultName": "Generar lista de compras"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "consultorio_id": "={{ $json.consultorio_id }}"
    },
    "matchingColumns": [
      "consultorio_id"
    ],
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
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": true
  },
  "options": {
    "waitForSubWorkflow": true
  },
  "mode": "each"
}
```

## Expresiones clave

**`workflowInputs.value.consultorio_id`**:

```text
={{ $json.consultorio_id }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Llama una vez por consultorio al generador en plural y espera su respuesta; si Postgres emite success sin consultorio puede hacer una llamada vacía sin generar listas.

## Salidas

`{resultado: {listas_vencidas, listas}}`, con lista_id, proveedor e ítems de compra en listas.

`Armar mensaje de lista` (main, output 0 → entrada 0)

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

## Conexiones

- **Nodo(s) anterior(es)**: `Consultorios que compran mañana` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Armar mensaje de lista` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

El cambio está **en borrador sin publicar**. No confundir estado de documentación completo con cron activado. Falta configurar `errorWorkflow` antes del paso 46. `lista_enviada_para` y `recordada_at` se marcan antes del envío: un fallo de envío no libera esas reservas automáticamente.

## Sub-workflow invocado

- **Workflow invocado**: Generar lista de compras (`01UuCF3kex78L22W`).
- **Tools que expone**: N/A; invoca la operación del workflow indicado.
- **Input que espera**: `workflowInputs.value` y `schema`, copiados completos arriba; N/A si no se envían campos.
- **Output que devuelve**: `{resultado: {listas_vencidas, listas}}` por consultorio.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
