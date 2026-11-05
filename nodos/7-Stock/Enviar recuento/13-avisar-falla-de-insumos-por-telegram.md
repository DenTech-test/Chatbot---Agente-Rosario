# Nodo 13: Avisar falla de insumos por telegram

- **ID en n8n**: `40f1c04f-f32f-4c41-96d3-f31794bfb960`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: `n8n-nodes-base.telegram` (v1.2).
- **Nombre visible**: Avisar falla de insumos por telegram
- **Grupo funcional**: Enviar recuento, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:39:09.003Z`.

- **Descripción**: Avisa una vez por dentista que falló la consulta de insumos. Continúa por la salida regular y devuelve el control al loop incluso si Telegram falla.
- **Rol en el sistema**: Hace visible que a un dentista no se le pudo mandar el recuento, sin frenar a los demás.
- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`, `telegramApi`).
- **Entradas**: `¿Falló la consulta de insumos?` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=No pude mandar el recuento a {{ $('Loop Over Items1').item.json.dentista_nombre }}: falló la consulta de insumos.",
  "additionalFields": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Avisa una vez por dentista que falló la consulta de insumos. Continúa por la salida regular y devuelve el control al loop incluso si Telegram falla.
- **Salidas**: Respuesta de Telegram al enviar el aviso, o ítem de error por continueRegularOutput; los destinos no dependen del contenido del aviso.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Falló la consulta de insumos?` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Loop Over Items1` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
