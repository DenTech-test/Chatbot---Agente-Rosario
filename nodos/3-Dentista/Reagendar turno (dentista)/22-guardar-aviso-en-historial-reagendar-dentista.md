# Nodo 22: Guardar aviso en historial (reagendar dentista)

- **ID en n8n**: `1fe744bf-7e74-4da6-afe8-72d0eb2b1b45`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Guardar aviso en historial (reagendar dentista)
- **Grupo funcional**: Aviso al paciente — registro en historial
- **Estado**: Productivo.

- **Descripción**:
  Guarda el mensaje de aviso de reagendado en `mensajes_historial`, con
  `rol = 'assistant'`.

- **Rol en el sistema**:
  Sin este registro, el "Cerebro del agente" no tendría en su contexto que
  el paciente ya fue avisado si responde algo relacionado.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ conversationId, mensajeReagendado, ... }`. Viene de: `Avisar al paciente (reagendar dentista)`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Query: `INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido) VALUES ($1, $2, 'assistant', $3)`.
  - Query Replacement: `={{ [$('Preparar mensaje de reagendado').item.json.conversationId, $('Traer turno').item.json.telefono_paciente, $('Preparar mensaje de reagendado').item.json.mensajeReagendado] }}`.

- **Expresiones clave**:
  - `$('Preparar mensaje de reagendado').item.json.conversationId` / `.mensajeReagendado` → mismo texto/conversación exactos que se mandaron.
  - `$('Traer turno').item.json.telefono_paciente` → teléfono del paciente.

- **Comportamiento**: Inserta una fila con `rol = 'assistant'`.

- **Salidas**: N/A (nodo final del workflow).

- **Conexiones**:
  - Nodo(s) anterior(es): `Avisar al paciente (reagendar dentista)`.
  - Nodo(s) siguiente(s): `None` (nodo final del workflow).

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`. Si falla el guardado en `mensajes_historial`, no se tira el sub-workflow a `error` ni se hace creer al agente que la acción falló cuando ya se aplicó.

- **Notas / gotchas**: Desde 2026-10-03 (fecha-en-avisos) `Preparar mensaje
  de reagendado`, `Avisar al paciente (reagendar dentista)` y este nodo tienen
  `onError: continueRegularOutput`: un fallo del aviso ya no tira todo el
  sub-workflow a error aunque `Responder éxito` (nodo 13) haya corrido y el
  turno esté movido y sincronizado (bug confirmado en vivo con las
  ejecuciones 8464/8465, de `today's plan/aviso-al-paciente-no-rompe-respuesta.md`).
  Los nodos de búsqueda (18-19) siguen sin `onError`.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-03 (fecha-en-avisos): `onError: continueRegularOutput`. Verificado contra n8n (updatedAt 2026-10-03T02:28:55.144Z).
