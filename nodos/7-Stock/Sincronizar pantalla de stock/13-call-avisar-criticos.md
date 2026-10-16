# Nodo 13: Call 'Avisar críticos'

- **ID en n8n**: `d3e461f9-3b72-4956-89fd-617373040bba`
- **Workflow / archivo**: Sincronizar pantalla de stock (`Cycu3ROINJr965W0`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Avisar críticos'
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `99512b90-ae61-406c-8595-3590609a97d9`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:57:13.311Z`. Productivo; versión publicada `99512b90-ae61-406c-8595-3590609a97d9`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Dispara la revisión global de críticos en paralelo al refresco de Sheets, mode once, sin esperar su respuesta; Avisar críticos tiene su propio errorWorkflow.
- **Rol en el sistema**: Dispara la revisión global de críticos en paralelo al refresco de Sheets, mode once, sin esperar su respuesta; Avisar críticos tiene su propio errorWorkflow.
- **Credenciales**: N/A.
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "source": "database",
  "workflowId": {
    "__rl": true,
    "value": "GQnLCLDo45VTzuBd",
    "mode": "id"
  },
  "mode": "once",
  "options": {
    "waitForSubWorkflow": false
  }
}
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Dispara la revisión global de críticos en paralelo al refresco de Sheets, mode once, sin esperar su respuesta; Avisar críticos tiene su propio errorWorkflow.

## Salidas

`{ok: true, avisos, a_reintentar}`; a_reintentar cuenta insumos.

None (devuelve el resultado al llamador o termina esta rama).

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

## Conexiones

- **Nodo(s) anterior(es)**: `When Executed by Another Workflow` (main, output 0 → entrada 0)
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

## Sub-workflow invocado

- **Workflow invocado**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tools que expone**: N/A; invoca la operación del workflow indicado.
- **Input que espera**: `workflowInputs.value` y `schema`, copiados completos arriba; N/A si no se envían campos.
- **Output que devuelve**: `{ok: true, avisos, a_reintentar}`.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:57:13.311Z`.
