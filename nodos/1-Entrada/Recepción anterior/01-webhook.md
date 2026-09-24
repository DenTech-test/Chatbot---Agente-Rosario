# Nodo 01: Webhook

- **ID en n8n**: `75734b9a-1f1b-4e02-9586-b33b110f42d9`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Webhook (`n8n-nodes-base.webhook`, v2.1)
- **Nombre visible**: Webhook
- **Grupo funcional**: Entrada del flujo — punto de disparo desde Chatwoot
- **Estado**: Productivo

- **Descripción**:
  Recibe vía POST los eventos que dispara Chatwoot (mensajes creados, entre otros eventos posibles) y arranca todo el flujo de recepción.

- **Rol en el sistema**:
  Es la única puerta de entrada del flujo. Sin este nodo no hay forma de que n8n se entere de que llegó (o salió) un mensaje en Chatwoot.

- **Credenciales**:
  N/A (webhook público, no requiere credencial de n8n).

- **Entradas**:
  - Body crudo del webhook de Chatwoot, con forma similar a (ejemplo real, `pinData` del nodo):
    ```json
    {
      "event": "message_created",
      "content": "hola????????",
      "content_type": "text",
      "message_type": "incoming",
      "conversation": { "id": 7, "meta": { "assignee": null }, "messages": [ { "id": 2481, "attachments": undefined } ] },
      "sender": { "type": "contact", "name": "<redactado>", "phone_number": "<redactado>", "identifier": "<redactado>" },
      "account": { "id": 1, "name": "DenTech" },
      "source_id": "WAID:3EB0B0D5FA881AF29A6218",
      "created_at": "2026-08-17T16:23:31.262Z",
      "id": 2481
    }
    ```
  - De qué nodo(s) viene: `None` (nodo de inicio).

- **Parámetros técnicos**:
  - Método: POST.
  - Path: `<redactado>` (URL pública de entrada; ver n8n).
  - Opciones adicionales: ninguna configurada (`options: {}`).

- **Expresiones clave**:
  N/A (nodo de entrada, no evalúa expresiones — pero es la fuente de casi todas las expresiones `$('Webhook').item.json...` usadas en el resto del flujo).

- **Comportamiento**:
  Recibe cualquier evento que Chatwoot esté configurado para enviar a esta URL. No filtra nada acá — el filtrado por tipo de evento ocurre en el siguiente nodo (`Mensaje Creado`).

- **Salidas**:
  - El body completo del webhook, sin modificar.
  - Va a: `Mensaje Creado`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Mensaje Creado`.

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n). A nivel workflow, `settings.errorWorkflow` apunta a `Notificación de error` (`GauPCQRT2vpzfG9C`).

- **Notas / gotchas**:
  - Todo el flujo depende de que Chatwoot esté configurado para pegarle a esta URL con los eventos correctos habilitados (al menos `message_created`).
  - Casi todos los nodos posteriores referencian datos de este nodo directamente vía `$('Webhook').item.json...` en lugar de encadenar los datos nodo a nodo — importante tenerlo en cuenta si se mueve o renombra este nodo, porque rompería muchas expresiones en cascada.
  - Tiene `pinData` cargado en n8n (un evento de ejemplo real usado para pruebas manuales del canvas) — no afecta producción.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (entonces bajo el nombre "Webhook1").
  - 2026-07-24: Renombrado de "Webhook1" a "Webhook" y corregidos ID/path/ruta de workflow para que coincidan con `Recepción anterior(1).json`, sin cambios de comportamiento.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); movida a `nodos/1-Entrada/Recepción anterior/` (operación de documentación por grupos); sin cambios de contenido salvo formato del campo "Workflow / archivo".
