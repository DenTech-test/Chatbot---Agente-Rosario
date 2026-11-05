# Nodo 12: Avisar falla de consulta por telegram

- **ID en n8n**: `25596b1b-1322-4d1d-adfb-12b93b7d3a0c`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: `n8n-nodes-base.telegram` (v1.2).
- **Nombre visible**: Avisar falla de consulta por telegram
- **Grupo funcional**: Preguntar por turno terminado, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:32.255Z`.

- **Descripción**: Informa la falla de la consulta de pendientes del dentista y vuelve al loop. continueRegularOutput evita cortar el lote si falla Telegram.
- **Rol en el sistema**: Hace visible que a un dentista no se le pudo preguntar, sin frenar a los demás.
- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`, `telegramApi`).
- **Entradas**: `Call 'Consultar turnos pendientes de cierre'` (main, salida 1 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=No pude preguntarle por los turnos terminados a {{ $('Loop Over Items').item.json.dentista_nombre }}: falló la consulta de turnos pendientes.",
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
