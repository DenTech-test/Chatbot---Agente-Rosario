# Nodo 02: Call 'Cancelar turno'

- **ID en n8n**: `60eb3cfd-29ac-413b-b268-22600b3dcebf`
- **Workflow / archivo**: "Cancelar turno (renegociación)" (`D13joDImr3hO0bnL`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Cancelar turno'
- **Grupo funcional**: Cancelación desde una renegociación
- **Estado**: Productivo.

Fuente: n8n-nativo.get_workflow_details; versión publicada `c1759c01-4465-4d65-83a1-73146f9ea6bc`; publicado = borrador; `updatedAt: 2026-10-31T23:49:36.387Z`; leído el 2026-11-10.

- **Descripción**:
  Ejecuta la cancelación real reutilizando Cancelar turno (`PG4C3sSwatVgIMjx`).

- **Rol en el sistema**:
  Comparte la ruta usada por el Cerebro y el lado dentista; el wrapper no escribe directamente en turnos ni completa modificado_por.

- **Credenciales**: N/A.

- **Entradas**:
  `turno_id`, `cliente_id` desde When Executed by Another Workflow.

- **Parámetros técnicos**:

```json
{
  "workflowId": {
    "__rl": true,
    "value": "PG4C3sSwatVgIMjx",
    "mode": "list",
    "cachedResultUrl": "/workflow/PG4C3sSwatVgIMjx",
    "cachedResultName": "Cancelar turno"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "turno_id": "={{ $json.turno_id }}",
      "cliente_id": "={{ $json.cliente_id}}"
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "turno_id",
        "displayName": "turno_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "cliente_id",
        "displayName": "cliente_id",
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
  "options": {}
}
```

- **Expresiones clave**:
  Las expresiones literales figuran completas en los parámetros anteriores; N/A si no hay expresiones.

- **Comportamiento**:
  El sub-workflow verifica titularidad y estado confirmado, evalúa si se puede cancelar, cambia el estado, borra el evento vía Sincronizar turno con Calendar y avisa por Telegram si el borrado falla.

- **Salidas**:
  `{ cancelado: boolean, mensaje: string, motivo?: string }` hacia ¿Se canceló?.

- **Conexiones**:
  - Anterior: `When Executed by Another Workflow`.
  - Output 0 → `¿Se canceló?`, input 0.

- **Manejo de errores (configuración)**:
  N/A (sin reintento ni alwaysOutputData explícitos; un error técnico se propaga).

- **Notas / gotchas**:
  - No pasa `origen`: el sub-workflow usa `paciente` y el aviso al dentista lleva `es_renegociacion: false`. Es lo publicado.
  - Si el llamado no emite ítems, este nodo no fuerza salida: el If no corre y el wrapper no responde.

- **Historial de cambios**:
  - 2026-09-09: llamada reutilizable creada.
  - 2026-10-31: salida conectada a ¿Se canceló?, en lugar de cerrar directamente.
  - 2026-11-10: nota separada; publicado el 01/11, verificado contra n8n.

- **Workflow invocado**: Cancelar turno (`PG4C3sSwatVgIMjx`).
- **Tools que expone**: N/A.
- **Input que espera**: `turno_id`, `cliente_id` numéricos; `origen` no se envía.
- **Output que devuelve**: éxito o rechazo de negocio con `cancelado` y `mensaje`; `motivo` cuando corresponde.
