# Nodo 05: Call 'Cancelar turno'

- **ID en n8n**: `68d34db4-9a9c-4058-a445-0a650954941a`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Cancelar turno'
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo.

- **Sub-workflow invocado**:
  - **Workflow invocado**: "Cancelar turno" (`PG4C3sSwatVgIMjx`), sin clonar — mismo workflow que usan el Cerebro, "Cancelar turno (renegociación)" y el lado dentista.
  - **Tools que expone**: N/A (Execute Workflow, no toolWorkflow).
  - **Input que espera**: `turno_id` (Number), `cliente_id` (Number), `origen` (String; este cron envía `sistema`).
  - **Output que devuelve**: no se consume (se ignora la salida).

- **Descripción**:
  Cancela el turno afectado por la renegociación que se acaba de vencer — reutiliza "Cancelar turno", que verifica que esté `confirmado`, lo pasa a `cancelado`, borra el evento de Google Calendar vía "Sincronizar turno con Calendar" y avisa por Telegram si ese borrado falla.

- **Rol en el sistema**:
  Sin este nodo, la fila pasaría a `vencida` pero el turno seguiría `confirmado` en un día bloqueado — ocupando el slot y apareciendo en "Consultar mis turnos"/"Consultar agenda propia" sin que nadie vaya a atenderlo.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: `{ id }` o nada de `Marcar renegociación vencida`; lee `turno_id`/`cliente_id` de `Renegociaciones a vencer`.

- **Parámetros técnicos**:
  - Workflow: `Cancelar turno` (`PG4C3sSwatVgIMjx`), `mode: list`.
  - `workflowInputs` completo:

```json
{
  "mappingMode": "defineBelow",
  "value": {
    "turno_id": "={{ Number($('Renegociaciones a vencer').item.json.turno_id) }}",
    "cliente_id": "={{ Number($('Renegociaciones a vencer').item.json.cliente_id) }}",
    "origen": "sistema"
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
    },
    {
      "id": "origen",
      "displayName": "origen",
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
}
```

  - `options`: `{}`.

- **Expresiones clave**:
  - `Number(...)` en ambos campos → fix del "Bug 1" (`retest-renegociacion-pendientes.md`, sección 2): el `SELECT` de `Renegociaciones a vencer` trae `turno_id`/`cliente_id` como **string** (columnas `bigint` de Postgres, n8n las trae como texto), y "Cancelar turno" los espera `number` con validación estricta — sin el cast, tiraba `Invalid input for 'turno_id': expects a number but we got '90'` (ejecuciones con error `7849`/`7850`). Confirmado en n8n que el fix ya está aplicado.

- **Comportamiento**: Cancela el turno correspondiente a la fila que se acaba de marcar `vencida`, pasando `origen = 'sistema'` para distinguir el vencimiento automático de una cancelación pedida por el paciente.

- **Salidas**: la salida de "Cancelar turno" (no se consume) → `¿Tiene conversación?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Marcar renegociación vencida`.
  - Nodo(s) siguiente(s): `¿Tiene conversación?`.

- **Manejo de errores (configuración)**: sin `onError`, reintentos ni `alwaysOutputData` configurados. Si el sub-workflow devuelve 0 ítems, el If `¿Tiene conversación?` no corre y no retorna ningún ítem al loop: termina la corrida sin procesar el resto del lote.

- **Notas / gotchas**:
  - El borrado del evento de Google Calendar puede fallar por el bug recurrente de la credencial OAuth2 (`futuras mejoras/google-oauth-produccion.md`) — no es un bug de este barrido: "Cancelar turno" lo maneja avisando por Telegram y el resto de la cadena sigue igual (fila `vencida`, turno `cancelado`, WhatsApp de cierre).

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado, inputs sin castear (bug 1 latente).
  - 2026-09-08/09 (Dueño, `retest-renegociacion-pendientes.md` bug 1): inputs casteados con `Number(...)`, confirmado en n8n.
  - 2026-09-24: primera documentación (L7).
  - 2026-10-08: publicada la entrada `origen: sistema` en el valor y el esquema de la llamada.
