# Nodo 07: Call 'Reagendar turno'

- **ID en n8n**: `5f8ca314-7ba2-4ddc-8b7d-40949c628dcb`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: `@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2.
- **Nombre visible**: Call 'Reagendar turno'
- **Grupo funcional**: 5-Renegociación — Renegociación de turno.
- **Estado**: Productivo.

- **Descripción**: Mueve el turno fijo tras consultar disponibilidad y confirmar fecha y hora; el modelo solo propone nueva_fecha y nueva_hora_inicio, no ids.

- **Rol en el sistema**: Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente.

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "description": "Mueve el turno que estás reprogramando (ya viene dado: no hace falta pasar ningún id) a una fecha y hora nuevas, y actualiza el calendario. Usala solo cuando el paciente confirmó una fecha y una hora que ya chequeaste con Consultar disponibilidad. Parámetros: nueva_fecha (YYYY-MM-DD) y nueva_hora_inicio (HH:MM). Si responde que ese horario ya no está disponible, volvé a Consultar disponibilidad y ofrecé otro.",
  "workflowId": {
    "__rl": true,
    "value": "ffX2QZ5G98mx0J4U",
    "mode": "list",
    "cachedResultUrl": "/workflow/ffX2QZ5G98mx0J4U",
    "cachedResultName": "Reagendar turno"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "turno_id": "={{ $('When Executed by Another Workflow').item.json.turno_id }}",
      "cliente_id": "={{ $('When Executed by Another Workflow').item.json.cliente_id }}",
      "nueva_fecha": "={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_fecha', ``, 'string') }}",
      "nueva_hora_inicio": "={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_hora_inicio', ``, 'string') }}"
    },
    "matchingColumns": [],
    "schema": [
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
        "id": "nueva_fecha",
        "displayName": "nueva_fecha",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "nueva_hora_inicio",
        "displayName": "nueva_hora_inicio",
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

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ $('When Executed by Another Workflow').item.json.turno_id }}
```
```text
={{ $('When Executed by Another Workflow').item.json.cliente_id }}
```
```text
={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_fecha', ``, 'string') }}
```
```text
={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_hora_inicio', ``, 'string') }}
```

- **Comportamiento**: Mueve el turno fijo tras consultar disponibilidad y confirmar fecha y hora; el modelo solo propone nueva_fecha y nueva_hora_inicio, no ids.

- **Salidas**: Resultado del sub-workflow invocado. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):
  - None.

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Reagendar turno'` | `ai_tool` / 0 | `AI Agent` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - N/A.

- **Historial de cambios**:
  - 2026-08-11: tool conectada (paso 4 del plan). Confirmada en producción moviendo un turno real (ejecución `3420`).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 15 a 07, `$fromAI(...)` completados literales, referencia a `Cerrar renegociación si corresponde` corregida (nota 13 de "Reagendar turno").
  - 2026-09-25 (L9b): agregado el `description` literal de la tool y el
    gotcha de que manda a usar "Consultar mis turnos" (tool que este agente
    no tiene); los dos `$fromAI(...)` pasados a bloque de código con la
    expresión completa.
  - 2026-10-12: tanda-renegociacion; Mueve el turno fijo tras consultar disponibilidad y confirmar fecha y hora; el modelo solo propone nueva_fecha y nueva_hora_inicio, no ids. Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:37.942Z`.

## Sub-workflow invocado

- **Workflow invocado**: `Reagendar turno` (`ffX2QZ5G98mx0J4U`).
- **Tools que expone**: N/A: esta nota describe la llamada, no un nuevo agente.
- **Input que espera**: el esquema y el mapeo completos de `workflowInputs` figuran arriba, incluidos los `$fromAI` con todos sus argumentos.
- **Output que devuelve**: Resultado del sub-workflow invocado.
