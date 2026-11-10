# Nodo 14: Avisar lista sin entregar por telegram

- **ID en n8n**: `68726f75-950b-4612-8ee9-69deea35219f`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.telegram` (v1.2).
- **Nombre visible**: Avisar lista sin entregar por telegram
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Avisa que ningún dentista recibió la lista. La marca no se escribe y los reintentos de las 13 y 17 pueden volver a intentarlo.
- **Rol en el sistema**: Hace visible que nadie recibió la lista, sin escribir la marca.
- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`, `telegramApi`).
- **Entradas**: `¿Le llegó la lista a alguien?` (main, salida 1 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=[{{NOMBRE_ASISTENTE}}] La lista de compra del consultorio {{ $('Armar mensaje de lista').item.json.consultorio_id }} no le llegó a ningún dentista (arriba tenés el aviso de cada uno).\nQué hacer: se vuelve a intentar sola a las 13 y a las 17. Si a las 17 tampoco salió, revisá Chatwoot o que los dentistas tengan charla con el asistente.",
  "additionalFields": {
    "appendAttribution": false
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Avisa que ningún dentista recibió la lista. La marca no se escribe y los reintentos de las 13 y 17 pueden volver a intentarlo.
- **Salidas**: Respuesta de Telegram al enviar el aviso, o ítem de error por continueRegularOutput; los destinos no dependen del contenido del aviso.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Le llegó la lista a alguien?` (main, salida 1 → entrada 0)
  - Nodo(s) siguiente(s):
  - None (nodo final).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Agrega aviso de lista sin entregar y conserva la posibilidad de reintentar.

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
