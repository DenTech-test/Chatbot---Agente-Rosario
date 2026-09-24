# Nodo 10: Avisar gap por telegram

- **ID en n8n**: `63c23789-8aaf-47d1-8e4a-c70d912ba8ef`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Avisar gap por telegram
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo.

- **Descripción**:
  Avisa a Dueño por Telegram cuando una renegociación vencida no tiene `conversation_id` — la fila igual se marcó `vencida` y el turno igual se canceló, solo no se le pudo avisar al paciente por WhatsApp.

- **Rol en el sistema**:
  Caso borde de `¿Tiene conversación?` (nota 06, rama `false`): sin este aviso, el paciente quedaría con un turno cancelado sin ningún tipo de notificación y nadie se enteraría.

- **Credenciales**: `Aviso de errores` (`telegramApi`, `MPve2V985WcfShFv`) — misma credencial que usa "Notificación de error" (grupo `8-Programados`).

- **Entradas**: la fila actual (rama `false` de `¿Tiene conversación?`).

- **Parámetros técnicos**:
  - Chat ID: `<TELEGRAM_CHAT_ID>`.
  - Text:
    ```
    =No pude avisar al paciente del vencimiento de la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }} (turno {{ $('Renegociaciones a vencer').item.json.turno_id }}, {{ $('Renegociaciones a vencer').item.json.paciente_nombre }}): la fila no tiene conversation_id. El turno se canceló igual. Contactar al paciente a mano.
    ```

- **Expresiones clave**: N/A más allá de lo listado.

- **Comportamiento**: Un mensaje de Telegram por cada renegociación vencida sin `conversation_id`.

- **Salidas**: no se consume → vuelta a `Loop Over Items`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tiene conversación?` (rama `false`).
  - Nodo(s) siguiente(s): `Loop Over Items` (vuelta).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Cubre dos orígenes posibles de "sin `conversation_id`": filas viejas creadas antes de que existiera la columna (previas al 2026-09-08), y el modo de falla no-bloqueante de `Guardar conversation_id en renegociación` en "Detectar turnos afectados" (nota 07) — si ese `UPDATE` falla, la fila queda `pendiente` con `conversation_id` NULL, y termina acá cuando venza.
  - Este nodo también es la ruta de salida del riesgo sin confirmar del bug 2 (ver nota 06): si `Number(NULL)` evaluara mal y mandara el ítem a la rama `true` en vez de acá, este aviso de Telegram nunca se dispararía para ese caso — parte de por qué el caso `NULL` sigue en "A confirmar con Dueño".

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
