# Nodo 10: Call 'Avisar críticos'

- **ID en n8n**: `e927c081-3a8a-4d82-a71a-e3ae8bf57f30`
- **Workflow / archivo**: Generar lista de compra (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Avisar críticos'
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

- **Descripción**: En una rama independiente de la lista y los recordatorios, revisa críticos globales. Usa mode once y espera; a las 09:00 cae dentro de la ventana de alertas.
- **Rol en el sistema**: En una rama independiente de la lista y los recordatorios, revisa críticos globales. Usa mode once y espera; a las 09:00 cae dentro de la ventana de alertas.
- **Credenciales**: N/A.
- **Entradas**: `Schedule Trigger` (main, output 0 → entrada 0)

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
    "waitForSubWorkflow": true
  }
}
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

En una rama independiente de la lista y los recordatorios, revisa críticos globales. Usa mode once y espera; a las 09:00 cae dentro de la ventana de alertas.

## Salidas

`{ok: true, avisos, a_reintentar}`; a_reintentar cuenta insumos.

None (devuelve el resultado al llamador o termina esta rama).

Si el sub-workflow devuelve 0 ítems, esta rama no alimenta al siguiente nodo; no hay `alwaysOutputData` que fabrique una respuesta.

## Conexiones

- **Nodo(s) anterior(es)**: `Schedule Trigger` (main, output 0 → entrada 0)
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

- **Workflow invocado**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tools que expone**: N/A; invoca la operación del workflow indicado.
- **Input que espera**: `workflowInputs.value` y `schema`, copiados completos arriba; N/A si no se envían campos.
- **Output que devuelve**: `{ok: true, avisos, a_reintentar}`.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
