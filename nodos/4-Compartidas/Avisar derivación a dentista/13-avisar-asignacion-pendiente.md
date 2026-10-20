# Nodo 13: Avisar asignación pendiente

- **ID en n8n**: `9079e8ca-0b0b-4ce8-954d-cbea7b2c33f9`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar asignación pendiente
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.
- **Descripción**: Avisa por Telegram que falta el usuario de Chatwoot, la etiqueta o falló la petición de lectura/asignación.
- **Rol en el sistema**: El publicado dice 'no tiene cargado su usuario de Chatwoot en la base.', sin el nombre técnico de la columna que figuraba en el encargo.
- **Credenciales**: Aviso de errores (`MPve2V985WcfShFv`, telegramApi).
- **Entradas**: `¿Qué hacer con la asignación?` (main, output 1 → input 0); `Leer etiquetas de la charla` (main, output 1 → input 0); `¿Tiene la etiqueta de derivación?` (main, output 1 → input 0); `Asignar la charla al dentista` (main, output 1 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "={{ ($('Armar avisos').item.json.asignacion === 'falta_agente' ? 'La charla derivada no se asignó: ' + $('Armar avisos').item.json.dentista_nombre + ' no tiene cargado su usuario de Chatwoot en la base.' : 'No le asigné la charla derivada a ' + $('Armar avisos').item.json.dentista_nombre + ' en Chatwoot (no tenía la etiqueta necesita-dentista o falló el pedido). Asignala a mano si hace falta.') + ' Charla del paciente: ' + $('Armar avisos').item.json.paciente_conversation_id + '. Motivo: ' + $('Armar avisos').item.json.motivo }}",
  "additionalFields": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Avisa por Telegram que falta el usuario de Chatwoot, la etiqueta o falló la petición de lectura/asignación.
- **Salidas**: Respuesta de Telegram; termina esta rama.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Qué hacer con la asignación?` | main / 1 | `Avisar asignación pendiente` / 0 |
| `Leer etiquetas de la charla` | main / 1 | `Avisar asignación pendiente` / 0 |
| `¿Tiene la etiqueta de derivación?` | main / 1 | `Avisar asignación pendiente` / 0 |
| `Asignar la charla al dentista` | main / 1 | `Avisar asignación pendiente` / 0 |

Sin conexiones de salida: termina en este nodo.

- **Manejo de errores (configuración)**: `onError=continueRegularOutput`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: El publicado dice 'no tiene cargado su usuario de Chatwoot en la base.', sin el nombre técnico de la columna que figuraba en el encargo.
- **Versión consultada**: `updatedAt=2026-10-19T15:54:12.670Z`; `activeVersionId=9f06d430-5814-4086-9b3b-e072c28d0e38`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Avisa por Telegram que falta el usuario de Chatwoot, la etiqueta o falló la petición de lectura/asignación.
