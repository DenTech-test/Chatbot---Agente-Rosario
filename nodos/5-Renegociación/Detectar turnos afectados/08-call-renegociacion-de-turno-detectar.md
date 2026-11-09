# Nodo 08: Call 'Renegociación de turno'

- **ID en n8n**: `c930cee5-e127-4776-a26f-a8e86dee80c9`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
- **Tipo**: `n8n-nodes-base.executeWorkflow`, v1.3.
- **Nombre visible**: Call 'Renegociación de turno'
- **Grupo funcional**: 5-Renegociación — Detectar turnos afectados.
- **Estado**: Productivo.

- **Descripción**: Inicia la negociación del turno afectado con fecha legible, hora HH:MM y motivo interno del bloqueo.

- **Rol en el sistema**: Decisión 1: formar fecha y hora antes de invocar al agente evita texto literal sin evaluar y errores del modelo al calcular el día. El motivo se da como contexto interno, sin exponer detalles personales del dentista.

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `984476e3-d2c7-45c9-9bcf-735cf8716f0d`; `updatedAt: 2026-11-09T17:36:20.415Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

```json
{
  "workflowId": {
    "__rl": true,
    "value": "qaIjHARdOqVI2nIt",
    "mode": "list",
    "cachedResultUrl": "/workflow/qaIjHARdOqVI2nIt",
    "cachedResultName": "Renegociación de turno"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "es_inicio": true,
      "content": "={{ \"[SISTEMA] Hay que reprogramar un turno de este paciente: su dentista bloqueó la agenda y no va a poder atenderlo. Turno: el \" + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('When Executed by Another Workflow').item.json.fecha) + \" a las \" + String($('Turnos afectados').item.json.hora_inicio).slice(0, 5) + \". Motivo que anotó el dentista (es para vos, no lo repitas tal cual): \" + ($('When Executed by Another Workflow').item.json.motivo || \"sin motivo\") + \". Iniciá la conversación con el paciente ofreciendo buscarle un horario nuevo.\" }}",
      "conversation_id": "={{ $('Buscar conversación vigente').item.json.payload.sort((a,b) =>\nb.last_activity_at - a.last_activity_at)[0].id }}",
      "account_id": "={{ $('When Executed by Another Workflow').item.json.account_id }}",
      "telefono": "={{ $('Turnos afectados').item.json.telefono }}",
      "nombre": "={{ $('Turnos afectados').item.json.nombre_paciente }}",
      "cliente_id": "={{ $('Turnos afectados').item.json.cliente_id.toNumber() }}",
      "turno_id": "={{ $('Turnos afectados').item.json.turno_id.toNumber() }}",
      "dentista_id": "={{ $('When Executed by Another Workflow').item.json.dentista_id }}",
      "tratamiento_id": "={{ $('Turnos afectados').item.json.tratamiento_id.toNumber() }}",
      "idioma": "={{ $('Turnos afectados').item.json.idioma }}"
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "content",
        "displayName": "content",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "conversation_id",
        "displayName": "conversation_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "account_id",
        "displayName": "account_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "telefono",
        "displayName": "telefono",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "nombre",
        "displayName": "nombre",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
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
      },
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
        "id": "es_inicio",
        "displayName": "es_inicio",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "boolean",
        "removed": false
      },
      {
        "id": "dentista_id",
        "displayName": "dentista_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "tratamiento_id",
        "displayName": "tratamiento_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "idioma",
        "displayName": "idioma",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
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

**`workflowInputs.value.content`**:

```text
={{ "[SISTEMA] Hay que reprogramar un turno de este paciente: su dentista bloqueó la agenda y no va a poder atenderlo. Turno: el " + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('When Executed by Another Workflow').item.json.fecha) + " a las " + String($('Turnos afectados').item.json.hora_inicio).slice(0, 5) + ". Motivo que anotó el dentista (es para vos, no lo repitas tal cual): " + ($('When Executed by Another Workflow').item.json.motivo || "sin motivo") + ". Iniciá la conversación con el paciente ofreciendo buscarle un horario nuevo." }}
```

**`workflowInputs.value.conversation_id`**:

```text
={{ $('Buscar conversación vigente').item.json.payload.sort((a,b) =>
b.last_activity_at - a.last_activity_at)[0].id }}
```

**`workflowInputs.value.account_id`**:

```text
={{ $('When Executed by Another Workflow').item.json.account_id }}
```

**`workflowInputs.value.telefono`**:

```text
={{ $('Turnos afectados').item.json.telefono }}
```

**`workflowInputs.value.nombre`**:

```text
={{ $('Turnos afectados').item.json.nombre_paciente }}
```

**`workflowInputs.value.cliente_id`**:

```text
={{ $('Turnos afectados').item.json.cliente_id.toNumber() }}
```

**`workflowInputs.value.turno_id`**:

```text
={{ $('Turnos afectados').item.json.turno_id.toNumber() }}
```

**`workflowInputs.value.dentista_id`**:

```text
={{ $('When Executed by Another Workflow').item.json.dentista_id }}
```

**`workflowInputs.value.tratamiento_id`**:

```text
={{ $('Turnos afectados').item.json.tratamiento_id.toNumber() }}
```

**`workflowInputs.value.idioma`**:

```text
={{ $('Turnos afectados').item.json.idioma }}
```

- **Comportamiento**: Inicia la negociación del turno afectado con fecha legible, hora HH:MM y motivo interno del bloqueo.

La consulta agrega el idioma del paciente y la llamada lo pasa desde Turnos afectados. La semilla [SISTEMA] sigue en español: Renegociación decide el idioma de respuesta.

- **Salidas**: Resultado del sub-workflow invocado. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar conversation_id en renegociación` | `main` / 0 | `Call 'Renegociación de turno'` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Renegociación de turno'` | `main` / 0 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - N/A.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-08-11: nodo creado (paso 3 del plan).
  - 2026-08-11: agregados los inputs `dentista_id`/`tratamiento_id` (paso 7, fix del bug de arriba).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-08T13:19:57.372Z); predecesor actualizado a `Guardar conversation_id en renegociación` (nodo nuevo del 2026-09-08, sin registrar antes en esta nota), referencias cruzadas renumeradas.
  - 2026-10-12: tanda-renegociacion; Inicia la negociación del turno afectado con fecha legible, hora HH:MM y motivo interno del bloqueo. Decisión 1: formar fecha y hora antes de invocar al agente evita texto literal sin evaluar y errores del modelo al calcular el día. El motivo se da como contexto interno, sin exponer detalles personales del dentista. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:37.377Z`.

## Sub-workflow invocado

- **Workflow invocado**: `Renegociación de turno` (`qaIjHARdOqVI2nIt`).
- **Tools que expone**: N/A: esta nota describe la llamada, no un nuevo agente.
- **Input que espera**: el esquema y el mapeo completos de `workflowInputs` figuran arriba, incluidos los `$fromAI` con todos sus argumentos.
- **Output que devuelve**: Resultado del sub-workflow invocado.
