# Nodo 12: Avisar falla de consulta por telegram

- **ID en n8n**: `cb2daccb-7b3a-4785-b868-e7d45a0587f7`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: `n8n-nodes-base.telegram` (v1.2).
- **Nombre visible**: Avisar falla de consulta por telegram
- **Grupo funcional**: Enviar cierre de día, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-22T03:21:42.295Z`.

- **Descripción**: Informa la falla de la consulta de pendientes del dentista y vuelve al loop. continueRegularOutput evita cortar el lote si falla Telegram.
- **Rol en el sistema**: Hace visible que a un dentista no se le pudo preguntar el cierre, sin frenar a los demás.
- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`, `telegramApi`).
- **Entradas**: `Call 'Consultar turnos pendientes de cierre'` (main, salida 1 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=No pude armar el cierre de día de {{ $('Loop Over Items').item.json.dentista_nombre }}: falló la consulta de turnos pendientes.",
  "additionalFields": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Informa la falla de la consulta de pendientes del dentista y vuelve al loop. continueRegularOutput evita cortar el lote si falla Telegram.
- **Salidas**: Respuesta de Telegram al enviar el aviso, o ítem de error por continueRegularOutput; los destinos no dependen del contenido del aviso.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Consultar turnos pendientes de cierre'` (main, salida 1 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Loop Over Items` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
