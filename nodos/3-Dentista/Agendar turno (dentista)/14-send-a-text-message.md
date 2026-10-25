# Nodo 14: Send a text message

- **ID en n8n**: `548efe9d-5e1f-47d9-8156-4a1547ad4b22`

- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).

- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)

- **Nombre visible**: Send a text message

- **Grupo funcional**: Aviso de errores — notificación a Dueño

- **Estado**: Productivo.

- **Descripción**:

  Manda un mensaje de Telegram avisando que falló la sincronización con
  Calendar de un turno agendado por el dentista.

- **Rol en el sistema**:

  Aviso directo a Dueño (fuera de WhatsApp) para que se entere de fallas de
  sincronización sin revisar ejecuciones de n8n.

- **Credenciales**:

  - `Aviso de errores` (`telegramApi`, id `MPve2V985WcfShFv`).

- **Entradas**:

  - Ítem de `Marcar turno con error de sync` → `Send a text message` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "chatId": "=<TELEGRAM_CHAT_ID>",
  "text": "= Falló la sincronización con Calendar. Turno {{ $('Preparar id para sync').item.json.id }}, dentista {{ $('Agendar turno').item.json.dentista_id }}, {{ $('Agendar turno').item.json.fecha }} {{ $('Agendar turno').item.json.hora_inicio }}",
  "additionalFields": {}
}
```

  - `webhookId`: `b903c444-1646-4638-aca4-5867379f0eb3`.

- **Expresiones clave**:

```text
= Falló la sincronización con Calendar. Turno {{ $('Preparar id para sync').item.json.id }}, dentista {{ $('Agendar turno').item.json.dentista_id }}, {{ $('Agendar turno').item.json.fecha }} {{ $('Agendar turno').item.json.hora_inicio }}
```

- **Comportamiento**:

  - Intenta enviar el aviso interno de Calendar a `<TELEGRAM_CHAT_ID>`. Luego continúa al destino conectado, incluso si el envío falla.

- **Salidas**:

  - Respuesta de Telegram o ítem de error por la salida regular; no es la respuesta final del sub-workflow.
  - Sigue por `Send a text message` → `Responder error de sincronización` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Marcar turno con error de sync` | `main` / 0 | `Send a text message` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Send a text message` | `main` / 0 | `Responder error de sincronización` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - `onError: continueRegularOutput` permite llegar al `Responder…` final aunque Telegram falle.

- **Historial de cambios**:

  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: publicado el id desde `Preparar id para sync` y `onError: continueRegularOutput`.
  - 2026-10-25: documentado W2 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
