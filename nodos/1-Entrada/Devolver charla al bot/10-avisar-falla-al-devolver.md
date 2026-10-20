# Nodo 10: Avisar falla al devolver

- **ID en n8n**: `ac622fa7-16fc-4aa7-83bc-49be2e166753`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar falla al devolver
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Avisa por Telegram qué nodo falló al devolver la charla al bot.
- **Rol en el sistema**: onError=continueRegularOutput evita que falle la devolución por fallar también el aviso.
- **Credenciales**: Aviso de errores (`MPve2V985WcfShFv`, telegramApi).
- **Entradas**: `Borrar silencio del bot` (main, output 1 → input 0); `Sacar asignación` (main, output 1 → input 0); `Leer etiquetas actuales` (main, output 1 → input 0); `Sacar etiqueta necesita-dentista` (main, output 1 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "={{ 'Al resolver la charla ' + $('Datos de la charla').item.json.conversation_id + ' no pude terminar de devolvérsela al bot (falló ' + $prevNode.name + '). Revisala en Chatwoot: si quedó asignada, sacale la asignación a mano.' }}",
  "additionalFields": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Avisa por Telegram qué nodo falló al devolver la charla al bot.
- **Salidas**: Respuesta de Telegram, sin continuación.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Borrar silencio del bot` | main / 1 | `Avisar falla al devolver` / 0 |
| `Sacar asignación` | main / 1 | `Avisar falla al devolver` / 0 |
| `Leer etiquetas actuales` | main / 1 | `Avisar falla al devolver` / 0 |
| `Sacar etiqueta necesita-dentista` | main / 1 | `Avisar falla al devolver` / 0 |

Sin conexiones de salida: termina en este nodo.

- **Manejo de errores (configuración)**: `onError=continueRegularOutput`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: onError=continueRegularOutput evita que falle la devolución por fallar también el aviso.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Avisa por Telegram qué nodo falló al devolver la charla al bot.
