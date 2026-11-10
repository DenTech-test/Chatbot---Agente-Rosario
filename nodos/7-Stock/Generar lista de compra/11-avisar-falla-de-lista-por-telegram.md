# Nodo 11: Avisar falla de lista por telegram

- **ID en n8n**: `2b8775de-842b-4589-852e-d8726686c24e`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.telegram` (v1.2).
- **Nombre visible**: Avisar falla de lista por telegram
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Avisa que falló el generador de listas. No marca la lista como enviada; el errorWorkflow común sigue configurado para otros fallos.
- **Rol en el sistema**: Hace visible que el generador falló; la lista queda sin marcar y se reintenta.
- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`, `telegramApi`).
- **Entradas**: `Call 'Generar lista de compras'` (main, salida 1 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=[{{NOMBRE_ASISTENTE}}] No pude armar la lista de compra del consultorio {{ $('Consultorios que compran mañana').item.json.consultorio_id }}: falló el generador.\nQué hacer: nada si pasa una vez (se vuelve a intentar sola a las 13 y a las 17). Si se repite, revisá la base. Es tema tuyo, no de la clínica.",
  "additionalFields": {
    "appendAttribution": false
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Avisa que falló el generador de listas. No marca la lista como enviada; el errorWorkflow común sigue configurado para otros fallos.
- **Salidas**: Respuesta de Telegram al enviar el aviso, o ítem de error por continueRegularOutput; los destinos no dependen del contenido del aviso.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Generar lista de compras'` (main, salida 1 → entrada 0)
  - Nodo(s) siguiente(s):
  - None (nodo final).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Agrega aviso de falla del generador por Telegram, sin marcar entrega.

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
