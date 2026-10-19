# Nodo 14: Guardar aviso en historial (cancelar dentista)

- **ID en n8n**: `3ee38bf1-19ca-4fc3-a94b-2717e9ed4c62`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Guardar aviso en historial (cancelar dentista)
- **Grupo funcional**: Aviso al paciente — registro en historial
- **Estado**: Productivo.

- **Descripción**:
  Guarda el mensaje de aviso de cancelación en `mensajes_historial`, con
  `rol = 'assistant'`.

- **Rol en el sistema**:
  Mismo rol que su equivalente en "Agendar"/"Reagendar" (dentista): sin este
  registro, el "Cerebro del agente" no tendría en su contexto que el
  paciente ya fue avisado.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ conversationId, mensajeCancelacion, ... }`. Viene de: `Avisar al paciente (cancelar dentista)`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Query: `INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido) VALUES ($1, $2, 'assistant', $3)`.
  - Query Replacement: `={{ [$('Preparar mensaje de cancelación').item.json.conversationId, $('Traer turno').item.json.telefono_paciente, $('Preparar mensaje de cancelación').item.json.mensajeCancelacion] }}`.

- **Expresiones clave**:
  - `$('Preparar mensaje de cancelación').item.json.conversationId` / `.mensajeCancelacion` → mismo texto/conversación exactos que se mandaron.
  - `$('Traer turno').item.json.telefono_paciente` → teléfono del paciente.

- **Comportamiento**: Inserta una fila con `rol = 'assistant'`.

- **Salidas**: N/A (nodo final de esta rama).

- **Conexiones**:
  - Nodo(s) anterior(es): `Avisar al paciente (cancelar dentista)`.
  - Nodo(s) siguiente(s): `None` (nodo final del workflow).

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`. Si falla el guardado en `mensajes_historial`, no se tira el sub-workflow a `error` ni se hace creer al agente que la acción falló cuando ya se aplicó.

- **Notas / gotchas**:
  - Desde 2026-10-03 (fecha-en-avisos) `Preparar mensaje de cancelación`,
    `Avisar al paciente (cancelar dentista)` y este nodo tienen
    `onError: continueRegularOutput`: una falla del aviso o del guardado ya
    no tira el sub-workflow a `error` ("no se pudo") cuando la cancelación ya
    se aplicó. Los nodos de búsqueda (10-11) siguen sin `onError`. Ver
    `today's plan/aviso-al-paciente-no-rompe-respuesta.md`.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-03 (fecha-en-avisos): `onError: continueRegularOutput`. Verificado contra n8n (updatedAt 2026-10-03T02:28:25.753Z).
