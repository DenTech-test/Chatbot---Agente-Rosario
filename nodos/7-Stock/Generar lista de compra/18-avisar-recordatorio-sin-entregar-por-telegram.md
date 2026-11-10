# Nodo 18: Avisar recordatorio sin entregar por telegram

- **ID en n8n**: `822c0a92-9623-4669-b705-2935b75d8b6d`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.telegram` (v1.2).
- **Nombre visible**: Avisar recordatorio sin entregar por telegram
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Avisa que nadie recibió el recordatorio. Al no marcar recordada_at, queda disponible para una corrida posterior.
- **Rol en el sistema**: Hace visible que nadie recibió el recordatorio, sin escribir la marca.
- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`, `telegramApi`).
- **Entradas**: `¿Llegó el recordatorio?` (main, salida 1 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=[{{NOMBRE_ASISTENTE}}] El recordatorio de compra del consultorio {{ $('Armar recordatorio').item.json.consultorio_id }} no le llegó a ningún dentista (arriba tenés el aviso de cada uno).\nQué hacer: nada, se vuelve a intentar mañana a las 9. Si se repite, revisá Chatwoot o que los dentistas tengan charla con el asistente.",
  "additionalFields": {
    "appendAttribution": false
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Avisa que nadie recibió el recordatorio. Al no marcar recordada_at, queda disponible para una corrida posterior.
- **Salidas**: Respuesta de Telegram al enviar el aviso, o ítem de error por continueRegularOutput; los destinos no dependen del contenido del aviso.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Llegó el recordatorio?` (main, salida 1 → entrada 0)
  - Nodo(s) siguiente(s):
  - None (nodo final).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Agrega aviso de recordatorio sin entregar; queda pendiente para la próxima corrida.

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
