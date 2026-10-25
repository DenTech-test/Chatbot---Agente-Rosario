# Nodo 06: Postgres Chat Memory (Asesor dentista)

- **ID en n8n**: `85eba9ec-71ea-431b-b6af-7ea3cc828fde`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Postgres Chat Memory (`@n8n/n8n-nodes-langchain.memoryPostgresChat`, v1.4)
- **Nombre visible**: Postgres Chat Memory
- **Grupo funcional**: Configuración de IA — memoria de conversación del `AI Agent` de este workflow
- **Estado**: Productivo

- **Descripción**:
  Guarda y recupera el historial de la conversación con el dentista en la
  tabla `n8n_chat_histories`, con ventana de 15 mensajes — misma
  infraestructura de memoria que usa "Cerebro del agente", pero con su
  propia clave de sesión.

- **Rol en el sistema**:
  Sin memoria, el `AI Agent` no recordaría nada de la conversación entre un
  mensaje y el siguiente (ej. olvidaría qué turno estaba por cancelar apenas
  el dentista lo confirmara).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: N/A por `main` (sub-nodo, se conecta al `AI Agent` vía `ai_memory`).

- **Parámetros técnicos**:
  - `sessionIdType`: `customKey`.
  - `sessionKey`: `={{ $json.conversationId }}`.
  - `contextWindowLength`: `15`.

- **Expresiones clave**:
  - `{{ $json.conversationId }}` → id de la conversación de Chatwoot, usado
    como clave para agrupar los mensajes de esta sesión.

- **Comportamiento**: Antes de cada respuesta, recupera hasta 15 mensajes
  previos de la misma sesión; después de cada turno, guarda el mensaje nuevo.

- **Salidas**:
  - Conexión `ai_memory` hacia `AI Agent`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (no recibe conexión `main`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_memory`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **2 bugs reales corregidos el 2026-08-10 (ver `asesor-dentista-proceso.md`, sección "2026-08-10")**:
    1. `sessionKey` había quedado en `{{ $json.sessionId }}` (campo que no
       existe en el input real) en vez de `{{ $json.conversationId }}` —
       causaba `NodeOperationError: No session ID found` en toda ejecución
       (confirmado con `n8n_executions`, ejecución `2628`). Corregido.
    2. `contextWindowLength` había quedado en `5` en vez de `25` (valor de
       diseño, igual que "Cerebro del agente"). Corregido en el mismo panel.
  - A diferencia de la memoria de "Cerebro del agente" (que en algún punto
    tuvo que migrar de `$('Nombre del nodo')` a `$json` por un bug de
    referencia cruzada al llamar tools que disparan sub-workflows, ver
    `Archivo/cerebro del agente/nodes/09-ai-agent.md`), acá `sessionKey` ya
    usa `$json` desde el diseño original — no se reprodujo ese bug en este
    agente hasta la fecha de esta nota.

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado como parte del paso 6.2.
  - 2026-08-10: corregidos los 2 bugs de configuración (`sessionKey` y
    `contextWindowLength`, este último puesto en `25`) durante la prueba
    manual del paso 6.8.
  - 2026-09-2x (fecha exacta no registrada en ningún plan del repo, ver
    `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` paso 2 que ya cita
    "`contextWindowLength` 15 en Postgres Chat Memory" como dato vigente):
    `contextWindowLength` bajado de `25` a `15`, alineado con el mismo valor
    que usa "Cerebro del agente".
  - 2026-09-24 (L5): nota revisada y renumerada de 03 a 06 contra n8n
    (updatedAt 2026-09-23T15:05:14.818Z); `contextWindowLength` corregido de
    25 a 15 (valor real).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
