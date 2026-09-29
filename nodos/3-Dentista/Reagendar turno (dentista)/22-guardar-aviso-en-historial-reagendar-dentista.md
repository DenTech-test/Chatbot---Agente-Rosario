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

- **Manejo de errores (configuración)**: N/A por defecto (sin `onError: continue`).

- **Notas / gotchas**: Cadena de aviso completa (nodos 18-22) sin
  `onError: continue` — mismo gotcha ya registrado en "Agendar turno
  (dentista)" (nota 23) y confirmado en vivo para este mismo workflow
  (ejecuciones 8464/8465, citadas en
  `today's plan/aviso-al-paciente-no-rompe-respuesta.md`): un fallo acá tira
  todo el sub-workflow a error aunque `Responder éxito` (nodo 13) ya haya
  corrido y el turno ya esté movido y sincronizado.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
