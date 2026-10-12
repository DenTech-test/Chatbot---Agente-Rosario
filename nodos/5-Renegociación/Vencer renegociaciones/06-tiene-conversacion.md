# Nodo 06: ¿Tiene conversación?

- **ID en n8n**: `4e8caba2-dffe-4f0a-8a1f-dc440d395624`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Tiene conversación?
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Exige Number(conversation_id) > 0. Una conversación nula o cero pasa a Telegram, sin intentar enviar a la conversación 0.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "strict",
      "version": 3
    },
    "conditions": [
      {
        "id": "6ffe8247-37d3-4ebc-9722-089f19b11afc",
        "leftValue": "={{ Number($('Renegociaciones a vencer').item.json.conversation_id) > 0 }}",
        "rightValue": "",
        "operator": {
          "type": "boolean",
          "operation": "true",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ Number($('Renegociaciones a vencer').item.json.conversation_id) > 0 }}
```

- **Comportamiento**: Exige Number(conversation_id) > 0. Una conversación nula o cero pasa a Telegram, sin intentar enviar a la conversación 0.

- **Salidas**: Output 0: condición verdadera. Output 1: condición falsa; conserva el ítem evaluado. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Se canceló?` | `main` / 0 | `¿Tiene conversación?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Tiene conversación?` | `main` / 0 | `Preparar mensaje de cierre` / 0 |
  | `¿Tiene conversación?` | `main` / 1 | `Avisar gap por telegram` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado con operador `boolean`/`is not empty` (bug 2 latente).
  - 2026-09-08/09 (Dueño, `retest-renegociacion-pendientes.md` bug 2): cambiado a `Number(...)` + operador `number`/`notEmpty` — parcialmente corregido, caso `NULL` sin confirmar.
  - 2026-09-24: primera documentación (L7).
  - 2026-10-12: tanda-renegociacion; Exige Number(conversation_id) > 0. Una conversación nula o cero pasa a Telegram, sin intentar enviar a la conversación 0. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
