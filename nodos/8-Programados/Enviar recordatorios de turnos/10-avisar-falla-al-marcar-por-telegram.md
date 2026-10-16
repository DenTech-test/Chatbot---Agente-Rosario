# Nodo 10: Avisar falla al marcar por Telegram

- **ID en n8n**: `23c0d5ae-6dd7-4cb7-b39c-9db2b9b64d2f`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar falla al marcar por Telegram.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Avisa que no se pudo guardar el resultado y quedó reservado.

- **Rol en el sistema**: Pide revisar manualmente si el envío salió, sin intentar enviarlo otra vez.

- **Credenciales**:
  - `Aviso de errores` (ID `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: Error de Marcar resultado; reserva_id de Armar recordatorio y turno_id del loop.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=El aviso de la reserva {{ $('Armar recordatorio').item.json.reserva_id }} (turno {{ $('Loop Over Items').item.json.turno_id }}) se procesó, pero no pude guardar el resultado: quedó como 'reservado'. Revisar a mano si salió.",
  "additionalFields": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
=El aviso de la reserva {{ $('Armar recordatorio').item.json.reserva_id }} (turno {{ $('Loop Over Items').item.json.turno_id }}) se procesó, pero no pude guardar el resultado: quedó como 'reservado'. Revisar a mano si salió.
```

- **Comportamiento**: Avisa que no se pudo guardar el resultado y quedó reservado. El aviso puede haber sido entregado; no liberar la reserva ni reintentar automáticamente. Con alwaysOutputData también vuelve la salida normal del UPDATE (observación a). Pie automático por defecto.

- **Salidas**: Resultado o error de Telegram de vuelta al Loop Over Items.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Marcar resultado` | `main` / 1 | `Avisar falla al marcar por Telegram` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar falla al marcar por Telegram` | `main` / 0 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - El aviso puede haber sido entregado; no liberar la reserva ni reintentar automáticamente. Con alwaysOutputData también vuelve la salida normal del UPDATE (observación a). Pie automático por defecto.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

