# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `cc0b8c58-4c5f-4c7b-9a59-21f940d83c78`
- **Workflow / archivo**: Registrar compra (`nYSR0XPXOvnZEz0b`).
- **Tipo**: `n8n-nodes-base.executeWorkflowTrigger` (v1.2).
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:28.451Z`. Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Recibe dentista_id, lista_ids y excepciones [{item_id, cantidad}] en unidades de compra.
- **Rol en el sistema**: Recibe dentista_id, lista_ids y excepciones [{item_id, cantidad}] en unidades de compra.
- **Credenciales**: N/A.
- **Entradas**: None (entrada del workflow).

## Parámetros técnicos


```json
{
  "inputSource": "workflowInputs",
  "workflowInputs": {
    "values": [
      {
        "name": "dentista_id",
        "type": "number"
      },
      {
        "name": "lista_ids",
        "type": "array"
      },
      {
        "name": "excepciones",
        "type": "array"
      }
    ]
  }
}
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Recibe dentista_id, lista_ids y excepciones [{item_id, cantidad}] en unidades de compra.

## Salidas

Ítem con campos declarados: `dentista_id: number`, `lista_ids: array`, `excepciones: array`.

`Registrar compra` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: None (entrada del workflow).
- **Nodo(s) siguiente(s)**: `Registrar compra` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

La sincronización está fijada en consultorio 1; revisar antes de incorporar otro consultorio. La escritura de compra ya ocurrió si Sheets falla después. El resultado usa campos originales del nodo SQL, no la salida de Sheets.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:28.451Z`.
