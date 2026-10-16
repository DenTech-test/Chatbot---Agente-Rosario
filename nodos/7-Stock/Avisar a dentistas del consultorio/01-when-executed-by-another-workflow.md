# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `39908e3f-36e5-4474-8453-8970188f1aa4`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.executeWorkflowTrigger` (v1.2).
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:39:34.986Z`. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Recibe consultorio_id, texto y excepto_dentista_id; centraliza el envío de listas, confirmaciones y alertas.
- **Rol en el sistema**: Recibe consultorio_id, texto y excepto_dentista_id; centraliza el envío de listas, confirmaciones y alertas.
- **Credenciales**: N/A.
- **Entradas**: None (entrada del workflow).

## Parámetros técnicos


```json
{
  "inputSource": "workflowInputs",
  "workflowInputs": {
    "values": [
      {
        "name": "consultorio_id",
        "type": "number"
      },
      {
        "name": "texto",
        "type": "string"
      },
      {
        "name": "excepto_dentista_id",
        "type": "number"
      }
    ]
  }
}
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Recibe consultorio_id, texto y excepto_dentista_id; centraliza el envío de listas, confirmaciones y alertas.

## Salidas

Ítem con campos declarados: `consultorio_id: number`, `texto: string`, `excepto_dentista_id: number`.

`Dentistas del consultorio` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: None (entrada del workflow).
- **Nodo(s) siguiente(s)**: `Dentistas del consultorio` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
