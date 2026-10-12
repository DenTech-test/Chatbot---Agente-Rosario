# Nodo 10: Avisar gap por telegram

- **ID en n8n**: `63c23789-8aaf-47d1-8e4a-c70d912ba8ef`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar gap por telegram
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Informa que se canceló el turno pero faltó conversation_id y hay que contactar al paciente a mano; su falla no corta el loop.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - `Aviso de errores` (id `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=No pude avisar al paciente del vencimiento de la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }} (turno {{ $('Renegociaciones a vencer').item.json.turno_id }}, {{ $('Renegociaciones a vencer').item.json.paciente_nombre }}): la fila no tiene conversation_id. El turno se canceló igual. Contactar al paciente a mano.",
  "additionalFields": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
=No pude avisar al paciente del vencimiento de la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }} (turno {{ $('Renegociaciones a vencer').item.json.turno_id }}, {{ $('Renegociaciones a vencer').item.json.paciente_nombre }}): la fila no tiene conversation_id. El turno se canceló igual. Contactar al paciente a mano.
```

- **Comportamiento**: Informa que se canceló el turno pero faltó conversation_id y hay que contactar al paciente a mano; su falla no corta el loop.

- **Salidas**: Ítems según los parámetros técnicos. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Tiene conversación?` | `main` / 1 | `Avisar gap por telegram` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar gap por telegram` | `main` / 0 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
  - 2026-10-12: tanda-renegociacion; Informa que se canceló el turno pero faltó conversation_id y hay que contactar al paciente a mano; su falla no corta el loop. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
