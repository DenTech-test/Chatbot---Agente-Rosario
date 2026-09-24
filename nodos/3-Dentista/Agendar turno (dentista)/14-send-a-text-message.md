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

- **Entradas**: ítem de `Marcar turno con error de sync`, más referencias
  cruzadas a `Insertar turno` y `Agendar turno` (trigger).

- **Parámetros técnicos**:
  - `chatId`: `=<TELEGRAM_CHAT_ID>` (valor real en n8n: número de chat fijo de Dueño en Telegram).
  - `text`: `= Falló la sincronización con Calendar. Turno {{ $('Insertar turno').item.json.id }}, dentista {{ $('Agendar turno').item.json.dentista_id }}, {{ $('Agendar turno').item.json.fecha }} {{ $('Agendar turno').item.json.hora_inicio }}`.
  - `additionalFields`: `{}`.
  - `webhookId`: `b903c444-1646-4638-aca4-5867379f0eb3`.

- **Expresiones clave**:
  - `$('Insertar turno').item.json.id` → id del turno (⚠️ ver "Notas / gotchas").
  - `$('Agendar turno').item.json.dentista_id` / `.fecha` / `.hora_inicio` → datos del trigger.

- **Comportamiento**: Envía el mensaje a un chat de Telegram fijo.

- **Salidas**: confirmación de envío de Telegram. Nodo terminal.

- **Conexiones**:
  - Nodo(s) anterior(es): `Marcar turno con error de sync`.
  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Mismo gotcha ya registrado para "Agendar turno" (paciente, nodo 14 de
    `nodos/2-Paciente/Agendar turno/14-send-a-text-message.md`): referencia
    `$('Insertar turno').item.json.id` directo, sin pasar por `Preparar id
    para sync` (a diferencia de `Marcar turno con error de sync`, que sí usa
    ese punto de fusión). Si el turno que falló viene de la rama de
    reactivación (`Reactiva turno existente`), el aviso de Telegram sale con
    el id del turno vacío/roto. El clon heredó el mismo descuido del
    original — ver "A confirmar con Dueño" en el node-list.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
