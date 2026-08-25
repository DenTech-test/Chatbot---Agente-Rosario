# Nodo 01: Webhook

- **ID en n8n**: `75734b9a-1f1b-4e02-9586-b33b110f42d9`
- **Workflow / archivo**: `flows/Recepción de mensajes/Recepción anterior(1).json`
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
  - Body crudo del webhook de Chatwoot, con forma similar a:
    ```json
    {
      "event": "message_created",
      "content": "texto del mensaje",
      "content_type": "text",
      "message_type": "incoming",
      "conversation": { "id": 123, "meta": { "assignee": null }, "messages": [...] },
      "sender": { "type": "user" | "contact", "name": "...", "phone_number": "...", "identifier": "..." },
      "account": { "id": 1 },
      "source_id": "...",
      "created_at": 1699999999,
      "id": 456
    }
    ```
  - De qué nodo(s) viene: `None` (nodo de inicio).

- **Parámetros técnicos**:
  - Método: POST.
  - Path: `<WEBHOOK_PATH>`.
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
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  - Todo el flujo depende de que Chatwoot esté configurado para pegarle a esta URL con los eventos correctos habilitados (al menos `message_created`).
  - Casi todos los nodos posteriores referencian datos de este nodo directamente vía `$('Webhook').item.json...` en lugar de encadenar los datos nodo a nodo — importante tenerlo en cuenta si se mueve o renombra este nodo, porque rompería muchas expresiones en cascada.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
  - 2026-07-24: Renombrado de "Webhook1" a "Webhook" y corregidos ID/path/ruta de workflow para que coincidan con `Recepción anterior(1).json` (flujo activo actual), sin cambios de comportamiento.
