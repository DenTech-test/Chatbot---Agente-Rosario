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
  - Ítem de `Marcar turno con error de sync`; id tomado de `Preparar id para sync` y datos de fecha/hora/dentista del trigger `Agendar turno`.

- **Parámetros técnicos**:
  - `chatId`: `=<TELEGRAM_CHAT_ID>`.
  - `text` completo (una sola línea):

```
= Falló la sincronización con Calendar. Turno {{ $('Preparar id para sync').item.json.id }}, dentista {{ $('Agendar turno').item.json.dentista_id }}, {{ $('Agendar turno').item.json.fecha }} {{ $('Agendar turno').item.json.hora_inicio }}
```

  - `additionalFields`: `{}`.
  - `webhookId`: `b903c444-1646-4638-aca4-5867379f0eb3`.

- **Expresiones clave**:
  - `{{ $('Preparar id para sync').item.json.id }}` → id común a la inserción y la reactivación.
  - `{{ $('Agendar turno').item.json.dentista_id }}`, `{{ $('Agendar turno').item.json.fecha }}`, `{{ $('Agendar turno').item.json.hora_inicio }}` → datos del trigger.

- **Comportamiento**: Envía el mensaje a un chat de Telegram fijo.

- **Salidas**: confirmación de envío de Telegram. Nodo terminal.

- **Conexiones**:
  - Nodo(s) anterior(es): `Marcar turno con error de sync`.
  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`: una falla de Telegram continúa por la salida regular y no detiene el workflow; este nodo no tiene destino conectado. Sin reintentos configurados.

- **Notas / gotchas**:
  - El id se obtiene de `Preparar id para sync`, que corre en ambas rutas; el aviso ya no depende de que se haya ejecutado `Insertar turno`.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: publicado el id desde `Preparar id para sync` y `onError: continueRegularOutput`.
