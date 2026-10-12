# Nodo 15: Avisar turno no vigente por telegram

- **ID en n8n**: `ae36b694-7503-4ccf-a443-cbc0ac62fa55`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar turno no vigente por telegram
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Informa que no se canceló porque el turno ya no estaba confirmado; pide revisar un posible aviso previo perdido y vuelve al loop.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - `Aviso de errores` (id `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=Venció la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }}, pero el turno {{ $('Renegociaciones a vencer').item.json.turno_id }} ({{ $('Renegociaciones a vencer').item.json.paciente_nombre }}) ya no estaba confirmado, así que no se canceló ni se avisó al paciente. Si lo canceló un intento anterior que falló, el paciente no recibió el aviso: revisar.",
  "additionalFields": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
=Venció la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }}, pero el turno {{ $('Renegociaciones a vencer').item.json.turno_id }} ({{ $('Renegociaciones a vencer').item.json.paciente_nombre }}) ya no estaba confirmado, así que no se canceló ni se avisó al paciente. Si lo canceló un intento anterior que falló, el paciente no recibió el aviso: revisar.
```

- **Comportamiento**: Informa que no se canceló porque el turno ya no estaba confirmado; pide revisar un posible aviso previo perdido y vuelve al loop.

- **Salidas**: Ítems según los parámetros técnicos. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Se canceló?` | `main` / 1 | `Avisar turno no vigente por telegram` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar turno no vigente por telegram` | `main` / 0 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Informa que no se canceló porque el turno ya no estaba confirmado; pide revisar un posible aviso previo perdido y vuelve al loop. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
