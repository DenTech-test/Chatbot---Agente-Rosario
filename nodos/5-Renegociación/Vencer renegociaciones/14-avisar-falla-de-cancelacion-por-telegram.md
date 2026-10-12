# Nodo 14: Avisar falla de cancelación por telegram

- **ID en n8n**: `97186f54-2702-40b1-b4ca-3233bbb92a23`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar falla de cancelación por telegram
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Informa si volvió a pendiente o si quedó vencida con el turno confirmado y requiere revisión manual; después vuelve al loop.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - `Aviso de errores` (id `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: Resultado de Volver a pendiente: `id` si se restauró, ítem vacío o error si no; el texto distingue esos casos.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=No pude cancelar el turno {{ $('Renegociaciones a vencer').item.json.turno_id }} ({{ $('Renegociaciones a vencer').item.json.paciente_nombre }}) al vencer la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }}. {{ $json.id ? 'La dejé otra vez pendiente: la próxima corrida lo reintenta. Si este aviso se repite, revisar \"Cancelar turno\".' : 'Tampoco pude dejarla otra vez pendiente: quedó vencida y el turno sigue confirmado. Revisar a mano.' }}",
  "additionalFields": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
=No pude cancelar el turno {{ $('Renegociaciones a vencer').item.json.turno_id }} ({{ $('Renegociaciones a vencer').item.json.paciente_nombre }}) al vencer la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }}. {{ $json.id ? 'La dejé otra vez pendiente: la próxima corrida lo reintenta. Si este aviso se repite, revisar "Cancelar turno".' : 'Tampoco pude dejarla otra vez pendiente: quedó vencida y el turno sigue confirmado. Revisar a mano.' }}
```

- **Comportamiento**: Informa si volvió a pendiente o si quedó vencida con el turno confirmado y requiere revisión manual; después vuelve al loop.

- **Salidas**: Ítems según los parámetros técnicos. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Volver a pendiente` | `main` / 0 | `Avisar falla de cancelación por telegram` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar falla de cancelación por telegram` | `main` / 0 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).
  - T5c no pudo reproducir una falla dentro de Cancelar turno. Una entrada no numérica puede salir por la salida regular antes de invocar el sub-workflow; no se afirma que la recuperación haya quedado probada.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Informa si volvió a pendiente o si quedó vencida con el turno confirmado y requiere revisión manual; después vuelve al loop. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
