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
  - `id` (del turno, vía `Insertar turno`), `dentista_id`, `fecha`,
    `hora_inicio` (vía `Agendar turno`, trigger) — viene de `Marcar turno
    con error de sync`.

- **Parámetros técnicos**:
  - `chatId`: `<TELEGRAM_CHAT_ID>` (expresión con un valor fijo)
  - `text`: `= Falló la sincronización con Calendar. Turno {{
    $('Insertar turno').item.json.id }}, dentista {{ $('Agendar
    turno').item.json.dentista_id }}, {{ $('Agendar turno').item.json.fecha
    }} {{ $('Agendar turno').item.json.hora_inicio }}`
  - `additionalFields`: `{}` (sin opciones extra)
  - `webhookId`: `e47fb513-5202-4428-a922-d51c0823b74c`

- **Expresiones clave**:
  - `$('Insertar turno').item.json.id` → id del turno (⚠️ referencia al
    nodo `Insertar turno`, que no corre si el turno vino de la rama de
    reactivación — ver "Notas / gotchas").
  - `$('Agendar turno').item.json.dentista_id` / `.fecha` / `.hora_inicio`
    → datos del trigger original.

- **Comportamiento**:
  Envía el mensaje de texto armado a un chat de Telegram fijo.

- **Salidas**:
  - Confirmación de envío de Telegram.
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Marcar turno con error de sync`
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  A diferencia de `Marcar turno con error de sync` (nodo 12, que sí se
  corrigió para usar `Preparar id para sync`), este nodo sigue
  referenciando `$('Insertar turno').item.json.id` directamente. Si el
  turno que falló viene de la rama de reactivación (`Reactiva turno
  existente`), `Insertar turno` no corrió en esa ejecución y esta
  expresión queda vacía/rota — el mensaje de Telegram saldría con el id
  del turno en blanco. **A confirmar con Dueño**: si esto es un descuido
  del fix de duplicados (se corrigió la referencia en el nodo 12 pero no
  acá) o si es aceptable porque es solo un aviso interno, no una respuesta
  al paciente.

- **Historial de cambios**:
  - Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
