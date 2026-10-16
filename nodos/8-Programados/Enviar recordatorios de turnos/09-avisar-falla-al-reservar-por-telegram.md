# Nodo 09: Avisar falla al reservar por Telegram

- **ID en n8n**: `b17ae313-5244-4e01-a6bf-f0d748b21c59`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar falla al reservar por Telegram.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Avisa que falló reservar el aviso y que no se mandó.

- **Rol en el sistema**: Permite continuar el lote haciendo visible la falla de la base.

- **Credenciales**:
  - `Aviso de errores` (ID `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: Error de Reservar aviso; turno_id y aviso_orden del ítem enlazado del loop.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=No pude reservar el aviso {{ $('Loop Over Items').item.json.aviso_orden }} del turno {{ $('Loop Over Items').item.json.turno_id }}: no se mandó. Error: {{ $json.error?.message || $json.message || 'sin detalle' }}",
  "additionalFields": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
=No pude reservar el aviso {{ $('Loop Over Items').item.json.aviso_orden }} del turno {{ $('Loop Over Items').item.json.turno_id }}: no se mandó. Error: {{ $json.error?.message || $json.message || 'sin detalle' }}
```

- **Comportamiento**: Avisa que falló reservar el aviso y que no se mandó. El ítem vacío de la salida normal puede volver también al loop; Telegram puede llegar cruzado (observación a). Pie automático por defecto.

- **Salidas**: Resultado o error de Telegram de vuelta al Loop Over Items.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Reservar aviso` | `main` / 1 | `Avisar falla al reservar por Telegram` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar falla al reservar por Telegram` | `main` / 0 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - El ítem vacío de la salida normal puede volver también al loop; Telegram puede llegar cruzado (observación a). Pie automático por defecto.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

