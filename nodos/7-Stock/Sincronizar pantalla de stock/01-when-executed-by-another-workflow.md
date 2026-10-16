# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `10dfd633-3c64-48fb-986f-1b26adc86f62`
- **Workflow / archivo**: Sincronizar pantalla de stock (`Cycu3ROINJr965W0`).
- **Tipo**: `n8n-nodes-base.executeWorkflowTrigger` (v1.2).
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `99512b90-ae61-406c-8595-3590609a97d9`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:57:13.311Z`. Productivo; versión publicada `99512b90-ae61-406c-8595-3590609a97d9`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Recibe consultorio_id. Dispara tanto el refresco de Sheets como Avisar críticos (sin esperar), desde la misma salida main 0.
- **Rol en el sistema**: Recibe consultorio_id. Dispara tanto el refresco de Sheets como Avisar críticos (sin esperar), desde la misma salida main 0.
- **Credenciales**: N/A.
- **Entradas**: None (entrada del workflow).

## Parámetros técnicos


```json
{
  "workflowInputs": {
    "values": [
      {
        "name": "consultorio_id",
        "type": "number"
      }
    ]
  }
}
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Recibe consultorio_id. Dispara tanto el refresco de Sheets como Avisar críticos (sin esperar), desde la misma salida main 0.

## Salidas

Ítem con campos declarados: `consultorio_id: number`.

`Consultar stock de planilla` (main, output 0 → entrada 0); `Call 'Avisar críticos'` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: None (entrada del workflow).
- **Nodo(s) siguiente(s)**: `Consultar stock de planilla` (main, output 0 → entrada 0); `Call 'Avisar críticos'` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:57:13.311Z`.
