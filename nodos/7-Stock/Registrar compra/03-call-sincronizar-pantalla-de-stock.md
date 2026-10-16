# Nodo 03: Call 'Sincronizar pantalla de stock'

- **ID en n8n**: `c76bc29a-b294-46d2-a101-905cb5662999`
- **Workflow / archivo**: Registrar compra (`nYSR0XPXOvnZEz0b`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Sincronizar pantalla de stock'
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:28.451Z`. Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Refresca Sheets después de la sentencia SQL y espera su respuesta. El consultorio_id está fijado en 1, aunque la compra sea de otro consultorio; queda advertido para una segunda sede.
- **Rol en el sistema**: Refresca Sheets después de la sentencia SQL y espera su respuesta. El consultorio_id está fijado en 1, aunque la compra sea de otro consultorio; queda advertido para una segunda sede.
- **Credenciales**: N/A.
- **Entradas**: `Registrar compra` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "source": "database",
  "workflowId": {
    "__rl": true,
    "value": "Cycu3ROINJr965W0",
    "mode": "id"
  },
  "mode": "once",
  "options": {
    "waitForSubWorkflow": true
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "consultorio_id": 1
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
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": false
  }
}
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Refresca Sheets después de la sentencia SQL y espera su respuesta. El consultorio_id está fijado en 1, aunque la compra sea de otro consultorio; queda advertido para una segunda sede.

## Salidas

La llamada espera la rama de refresco de Sheets; no debe devolver 0 ítems si el flujo de compra tiene que continuar. El aviso crítico se dispara sin espera dentro de la sincronización.

`Preparar aviso al resto` (main, output 0 → entrada 0)

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

## Conexiones

- **Nodo(s) anterior(es)**: `Registrar compra` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Preparar aviso al resto` (main, output 0 → entrada 0)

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

- **Workflow invocado**: Sincronizar pantalla de stock (`Cycu3ROINJr965W0`).
- **Tools que expone**: N/A; invoca la operación del workflow indicado.
- **Input que espera**: `workflowInputs.value` y `schema`, copiados completos arriba; N/A si no se envían campos.
- **Output que devuelve**: salida de la rama de Sheets; la rama de críticos se inicia sin esperar.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:28.451Z`.
