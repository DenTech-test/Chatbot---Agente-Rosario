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

- **Manejo de errores (configuración)**: N/A por defecto (sin `onError: continue`).

- **Notas / gotchas**:
  - Toda la cadena de aviso (nodos 18-23) no tiene `onError: continue` en
    ninguno de sus nodos — si cualquiera falla (Chatwoot caído, contacto no
    encontrado, etc.), el sub-workflow completo termina en `error` aunque
    `Responder éxito` (nodo 11) ya haya corrido en paralelo con el turno ya
    agendado y sincronizado. Es el mismo bug que motivó
    `today's plan/aviso-al-paciente-no-rompe-respuesta.md`, confirmado en
    vivo (ejecuciones 8464/8465) en "Reagendar turno (dentista)" — ese plan
    lista las 3 cadenas a corregir (incluida esta), y sigue sin aplicarse.

- **Historial de cambios**:
  - 2026-09-12: nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
