# Nodo 23: Guardar aviso en historial (agendar dentista)

- **ID en n8n**: `4d337268-43d4-4adb-ad7a-a19a63311fae`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Guardar aviso en historial (agendar dentista)
- **Grupo funcional**: Aviso al paciente — registro en historial
- **Estado**: Productivo.

- **Descripción**:
  Guarda el mensaje de aviso en `mensajes_historial`, como si lo hubiera
  dicho el asistente.

- **Rol en el sistema**:
  Sin este registro, el "Cerebro del agente" no tendría en su memoria/contexto
  que el paciente ya fue avisado si responde algo relacionado — mismo patrón
  que usa "Vencer renegociaciones" al avisar cancelaciones.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ conversationId, mensajeAgendado, ... }`. Viene de: `Avisar al paciente (agendar dentista)`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Query: `INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido) VALUES ($1, $2, 'assistant', $3)`.
  - Query Replacement: `={{ [$('Preparar mensaje de agendado').item.json.conversationId, $('Traer datos de contacto').item.json.telefono_paciente, $('Preparar mensaje de agendado').item.json.mensajeAgendado] }}`.

- **Expresiones clave**:
  - `$('Preparar mensaje de agendado').item.json.conversationId` / `.mensajeAgendado` → mismo texto/conversación exactos que se mandaron.
  - `$('Traer datos de contacto').item.json.telefono_paciente` → teléfono del paciente.

- **Comportamiento**: Inserta una fila con `rol = 'assistant'`.

- **Salidas**: N/A (nodo final de esta rama, sin conexión saliente).

- **Conexiones**:
  - Nodo(s) anterior(es): `Avisar al paciente (agendar dentista)`.
  - Nodo(s) siguiente(s): `None` (nodo final del workflow).

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`; sin `retryOnFail` ni `alwaysOutputData`.
  Una falla continúa por la salida regular: el aviso es secundario y el turno ya
  está agendado y sincronizado. No se transforma la confirmación en error.

- **Notas / gotchas**:
  - Los seis nodos del aviso (18-23) tienen `onError: continueRegularOutput`.
    Las búsquedas también quedan protegidas; una falla del aviso no revierte el turno.
  - Si el envío falló, el guardado igual se intenta: una fila de historial
    no demuestra por sí sola que el mensaje llegó al paciente.

- **Historial de cambios**:
  - 2026-09-12: nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-03 (fecha-en-avisos): `onError: continueRegularOutput`, para que una falla del guardado no tire el sub-workflow. Verificado contra n8n (updatedAt 2026-10-03T02:28:37.899Z).
  - 2026-10-06 (tanda 1): Cadena de aviso completa con `onError: continueRegularOutput` (nodos 18-23). Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
