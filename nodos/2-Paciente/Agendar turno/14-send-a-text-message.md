# Nodo 14: Send a text message

- **ID en n8n**: `53ef812b-b4a8-41d1-a761-c22373b9b639`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Send a text message
- **Grupo funcional**: Aviso de errores — notificación a Dueño
- **Estado**: Productivo

- **Descripción**:
  Manda un mensaje de Telegram avisando que falló la sincronización con
  Calendar de un turno.

- **Rol en el sistema**:
  Aviso directo a Dueño (fuera de WhatsApp) para que se entere de fallas de
  sincronización sin tener que revisar ejecuciones de n8n.

- **Credenciales**:
  - `Aviso de errores` (`telegramApi`, id `MPve2V985WcfShFv`)

- **Entradas**:
  - Ítem de `Marcar turno con error de sync`; id tomado de `Preparar id para sync` y datos de fecha/hora/dentista del trigger `Agendar turno`.

- **Parámetros técnicos**:
  - `chatId`: `=<TELEGRAM_CHAT_ID>`.
  - `text` completo (una sola línea):

```
= Falló la sincronización con Calendar. Turno {{ $('Preparar id para sync').item.json.id }}, dentista {{ $('Agendar turno').item.json.dentista_id }}, {{ $('Agendar turno').item.json.fecha }} {{ $('Agendar turno').item.json.hora_inicio }}
```

  - `additionalFields`: `{}`.
  - `webhookId`: `e47fb513-5202-4428-a922-d51c0823b74c`.

- **Expresiones clave**:
  - `{{ $('Preparar id para sync').item.json.id }}` → id común a la inserción y la reactivación.
  - `{{ $('Agendar turno').item.json.dentista_id }}`, `{{ $('Agendar turno').item.json.fecha }}`, `{{ $('Agendar turno').item.json.hora_inicio }}` → datos del trigger.

- **Comportamiento**:
  Envía el mensaje de texto armado a un chat de Telegram fijo.

- **Salidas**:
  - Confirmación de envío de Telegram.
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Marcar turno con error de sync`
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`: una falla de Telegram continúa por la salida regular y no detiene el workflow; este nodo no tiene destino conectado. Sin reintentos configurados.

- **Notas / gotchas**:
  - El id se obtiene de `Preparar id para sync`, que corre en ambas rutas; el aviso ya no depende de que se haya ejecutado `Insertar turno`.

- **Historial de cambios**:
  - Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: publicado el id desde `Preparar id para sync` y `onError: continueRegularOutput`.
