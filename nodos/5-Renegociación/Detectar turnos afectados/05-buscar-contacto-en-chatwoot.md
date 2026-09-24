# Nodo 05: Buscar contacto en Chatwoot

- **ID en n8n**: `f1dff52a-db80-484e-b3da-506a3a767a05`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4, GET)
- **Nombre visible**: Buscar contacto en Chatwoot
- **Grupo funcional**: Mensaje saliente iniciado por el bot (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Busca en Chatwoot el contacto correspondiente al paciente del turno afectado, por su número de teléfono, para poder ubicar su conversación en el siguiente nodo.

- **Rol en el sistema**:
  Primer paso de la decisión 1 del plan: en vez de reusar un `conversation_id` guardado de antes (puede quedar viejo sin forma de enterarse), se consulta a Chatwoot en el momento de mandar el mensaje.

- **Credenciales**: `Header Auth - Agente (chatwoot admin)` (Header Auth) — **no** la credencial de Agent Bot que usa el resto del sistema para mandar mensajes.

- **Entradas**: `{ id }` de `Insertar renegociaciones`; lee `telefono`/`account_id` de otros nodos (ver Expresiones clave).

- **Parámetros técnicos**:
  - Método: GET.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('When Executed by Another Workflow').item.json.account_id }}/contacts/search?q={{ $('Turnos afectados').item.json.telefono }}`
  - Authentication: `genericCredentialType` → `httpHeaderAuth`.

- **Expresiones clave**:
  - `$('Turnos afectados').item.json.telefono` → el teléfono no viene del nodo inmediato anterior (`Insertar renegociaciones`, que solo devuelve `{ id }`), se referencia el nodo original de la query.

- **Comportamiento**: Busca contactos que matcheen el número de teléfono. Devuelve un array `payload` con los contactos encontrados (en la prueba real, 1 contacto con 4 `contact_inboxes` distintos en el mismo inbox).

- **Salidas**: `{ meta: {...}, payload: [{ id, name, phone_number, contact_inboxes: [...], ... }] }` → a `Buscar conversación vigente`, que usa `payload[0].id`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Insertar renegociaciones`.
  - Nodo(s) siguiente(s): `Buscar conversación vigente`.

- **Manejo de errores (configuración)**: N/A (comportamiento por defecto).

- **Notas / gotchas**:
  - **Hallazgo bloqueante durante la construcción (2026-08-11)**: probado primero con la credencial de Agent Bot (`Header Auth - Agent Bot (Recepción Anterior)`, la misma que usa "Cerebro del agente" para mandar mensajes), devolvió `401 - "Access to this endpoint is not authorized for bots"`. Confirmado contra la documentación real de Chatwoot (Context7): los endpoints de gestión de contactos requieren el security scheme `userApiKey` (header `api_access_token` de un **agente/usuario humano**), no el token de Agent Bot, que solo tiene permiso sobre `POST conversations/{id}/messages`. Se creó la credencial nueva `Header Auth - Agente (chatwoot admin)` para este nodo y el siguiente.
  - Un contacto puede tener varios `contact_inboxes` (varias sesiones/canales asociados) sin que eso implique varias conversaciones — de ahí la necesidad del nodo siguiente en vez de asumir una conversación única.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 3 del plan), credencial nueva creada y confirmada contra la respuesta real de Chatwoot.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-08T13:19:57.372Z); renumerada de 06 a 05, sin cambios de contenido.
