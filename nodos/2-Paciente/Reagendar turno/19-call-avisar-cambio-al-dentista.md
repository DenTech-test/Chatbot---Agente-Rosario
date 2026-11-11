# Nodo 19: Call 'Avisar cambio al dentista'

- **ID en n8n**: `722a2a21-93cf-482f-8d0c-baa5af908ed3`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Avisar cambio al dentista'
- **Grupo funcional**: Aviso al dentista — cierre del flujo feliz
- **Estado**: Productivo (versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador)

- **Descripción**:
  Solicita el aviso al dentista por el turno que el paciente acaba de
  mover, sin esperar a que el sub-workflow termine de enviarlo.

- **Rol en el sistema**:
  Es la forma en que el dentista se entera de que un paciente cambió el
  horario de un turno (con la regla de "cuántas horas de antelación avisar"
  que decide el sub-workflow invocado). Corre después de cerrar la
  renegociación para poder indicar si el reagendo resolvió una. Si no
  estuviera, el dentista no sabría que su agenda cambió.

- **Credenciales**:
  N/A (las del envío viven dentro del sub-workflow invocado).

- **Entradas**:
  - Ítem de `Cerrar renegociación si corresponde` (`main`, output 0 →
    input 0); los datos que usa los lee por nombre de nodo (ver parámetros).

- **Parámetros técnicos**:

```json
{
  "source": "database",
  "workflowId": {
    "__rl": true,
    "mode": "id",
    "value": "30sSU3xC2lEeiRWb"
  },
  "mode": "once",
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "turno_id": "={{ $('Reagendar turno').item.json.turno_id }}",
      "accion": "movio",
      "fecha_anterior": "={{ new Date($('Traer turno').item.json.fecha).toISOString().slice(0, 10) }}",
      "hora_anterior": "={{ String($('Traer turno').item.json.hora_inicio).slice(0, 5) }}",
      "es_renegociacion": "={{ $('Cerrar renegociación si corresponde').all().some(i => i.json.id) ? 'true' : 'false' }}",
      "origen": "paciente"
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
        "id": "accion",
        "displayName": "accion",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "fecha_anterior",
        "displayName": "fecha_anterior",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "hora_anterior",
        "displayName": "hora_anterior",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "es_renegociacion",
        "displayName": "es_renegociacion",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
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
  },
  "options": {
    "waitForSubWorkflow": false
  }
}
```

- **Expresiones clave**:
  - `$('Reagendar turno').item.json.turno_id` → id del turno movido, del
    trigger.
  - `new Date($('Traer turno').item.json.fecha).toISOString().slice(0, 10)`
    → fecha **anterior** del turno (`AAAA-MM-DD`), leída por `Traer turno`
    antes de `Actualizar turno`.
  - `String($('Traer turno').item.json.hora_inicio).slice(0, 5)` → hora
    **anterior** (`HH:MM`).
  - `$('Cerrar renegociación si corresponde').all().some(i => i.json.id) ?
    'true' : 'false'` → `'true'` solo si el `UPDATE ... RETURNING id` del
    nodo 13 cerró alguna renegociación (con 0 filas ese nodo emite un ítem
    vacío sin `id`, que da `'false'`).
  - `accion` = `movio` y `origen` = `paciente` son valores fijos.

- **Comportamiento**:
  Llama al sub-workflow compartido "Avisar cambio al dentista"
  (`30sSU3xC2lEeiRWb`) con `waitForSubWorkflow: false`: lo dispara y sigue
  de inmediato a `Responder éxito`, sin esperar el resultado del envío. El
  sub-workflow decide si corresponde avisar según la antelación configurada
  del dentista y arma el texto en su idioma ("era ... , ahora es ...", o la
  variante de renegociación si `es_renegociacion` es `'true'`).

- **Salidas**:
  - Salida regular hacia `Responder éxito`; no se usa el resultado del
    aviso.

- **Conexiones**:
  - Nodo(s) anterior(es):

    | Origen | Tipo / output | Destino / input |
    |---|---|---|
    | `Cerrar renegociación si corresponde` | `main` / 0 | `Call 'Avisar cambio al dentista'` / 0 |

  - Nodo(s) siguiente(s):

    | Origen | Tipo / output | Destino / input |
    |---|---|---|
    | `Call 'Avisar cambio al dentista'` | `main` / 0 | `Responder éxito` / 0 |

- **Manejo de errores (configuración)**:
  - `onError`: `"continueRegularOutput"` — si el aviso falla, el flujo sigue
    a `Responder éxito` (el aviso es de mejor esfuerzo y no debe tirar abajo
    un reagendo ya hecho).
  - `retryOnFail`, `maxTries`, `waitBetweenTries`, `alwaysOutputData`:
    no configurados.

- **Sub-workflow invocado**:
  - **Workflow invocado**: "Avisar cambio al dentista" (`30sSU3xC2lEeiRWb`,
    grupo `4-Compartidas`).
  - **Tools que expone**: N/A (`Execute Workflow` normal, no lo invoca un
    AI Agent).
  - **Input que espera**: `{ turno_id: number, accion: string,
    fecha_anterior: string, hora_anterior: string, es_renegociacion:
    string, origen: string }` (todos los campos de `workflowInputs.schema`
    arriba).
  - **Output que devuelve**: no se usa; el nodo no espera la respuesta
    (`waitForSubWorkflow: false`).

- **Notas / gotchas**:
  - `es_renegociacion` depende de que el nodo 13 conserve `RETURNING id` y
    `alwaysOutputData: true`; si se sacara alguno de los dos, siempre daría
    `'false'` o el flujo se cortaría antes.
  - Este nodo está en la rama de éxito: si falla la sincronización con
    Calendar (`¿Sync exitosa?` rama false) no se avisa al dentista, porque
    el turno se revierte.
  - Estaba publicado sin nota propia hasta el 2026-11-11.

- **Historial de cambios**:
  - 2026-11-11: nota creada contra n8n (`updatedAt`
    `2026-10-28T02:48:35.015Z`, versión publicada
    `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador). El nodo ya estaba en
    el workflow sin documentar; la fecha en que se agregó no está
    registrada en esta carpeta.
