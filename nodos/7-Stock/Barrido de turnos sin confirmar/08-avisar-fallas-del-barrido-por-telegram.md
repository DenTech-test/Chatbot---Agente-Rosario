# Nodo 08: Avisar fallas del barrido por telegram

- **ID en n8n**: `d6e7cbf8-c68f-43b7-8e68-beea05e563b8`
- **Workflow / archivo**: "Barrido de turnos sin confirmar" (`E4G8z2LvH7jl2XnI`).
- **Tipo**: `n8n-nodes-base.telegram` (v1.2).
- **Nombre visible**: Avisar fallas del barrido por telegram
- **Grupo funcional**: Barrido de turnos sin confirmar, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:43.175Z`.

- **Descripción**: Envía un solo resumen con los IDs fallidos y su detalle. No afirma que sus turnos se cerraron o que se descontó el stock; el nodo termina la rama.
- **Rol en el sistema**: Es lo que hace visible una falla del barrido, que corre sin que nadie lo mire.
- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`, `telegramApi`).
- **Entradas**: `¿Hubo fallos?` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=El barrido de turnos sin confirmar falló con {{ $json.fallidos.length }} de {{ $json.total }} dentistas (ids {{ $json.fallidos.join(', ') }}). No pude confirmar si sus turnos de ayer se cerraron y descontaron: revisalos.\n{{ $json.detalle }}",
  "additionalFields": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Envía un solo resumen con los IDs fallidos y su detalle. No afirma que sus turnos se cerraron o que se descontó el stock; el nodo termina la rama.
- **Salidas**: Respuesta de Telegram al enviar el aviso, o ítem de error por continueRegularOutput; los destinos no dependen del contenido del aviso.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Hubo fallos?` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - None (nodo final).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
