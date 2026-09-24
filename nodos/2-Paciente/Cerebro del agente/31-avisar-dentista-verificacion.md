# Nodo 31: Avisar dentista (verificación)

- **ID en n8n**: `c41f34b2-ca57-4803-a1bb-72373db7016c`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Avisar dentista (verificación)
- **Grupo funcional**: Verificación de grounding — aviso al dentista cuando la respuesta no se pudo respaldar
- **Estado**: Pendiente de implementar — parte de la cadena de grounding
  desconectada (nodos 25-31), nunca se ejecuta. Ver `25-verificar-grounding.md`.

- **Descripción**:
  Etiqueta la conversación en Chatwoot (vía "Derivar a dentista") cuando el
  agente no logró una respuesta respaldada por herramienta ni siquiera
  después del reintento, para que un dentista la revise a mano.

- **Rol en el sistema**:
  Cierra el ciclo de la cadena de verificación: el paciente recibe un
  mensaje neutro (nodo 30) y, en paralelo, un dentista queda avisado de que
  hay que revisar esa conversación puntual.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: `{ output, motivoInterno }` de `Armar mensaje de fallback`;
  lee `accountId`/`conversationId` de `Edit Fields`. Viene de: `Armar
  mensaje de fallback`.

- **Parámetros técnicos**:
  - Source: Database → workflow "Derivar a dentista" (`z976901fyjbuhaBy`).
  - Workflow Inputs (`mappingMode: defineBelow`):
    - `account_id`: `={{ $('Edit Fields').item.json.accountId }}`.
    - `conversation_id`: `={{ $('Edit Fields').item.json.conversationId }}`.
    - `motivo`: `={{ 'Respuesta del agente sin respaldo de herramienta (verificado por código, tras reintento): ' + ($json.motivoInterno || 'motivo noespecificado') }}`.

- **Expresiones clave**:
  - `{{ $('Edit Fields').item.json.accountId }}` / `.conversationId` →
    mismo patrón de referencia segura que usa `Call 'Derivar a dentista'`
    (nodo 23), tomado de `Edit Fields`, no del `AI Agent` ni de una
    referencia cruzada dentro de sub-nodos.
  - `'motivo noespecificado'` → typo real en el string (sin espacio entre
    "no" y "especificado"), se cita literal tal cual está en n8n.

- **Comportamiento**: Ejecuta "Derivar a dentista" con el motivo compuesto
  por el `motivoInterno` que armó `Armar mensaje de fallback`.

- **Salidas**: array de labels actualizado (respuesta de Chatwoot) — no se
  consume, nodo terminal.

- **Conexiones**:
  - Nodo(s) anterior(es): `Armar mensaje de fallback`.
  - Nodo(s) siguiente(s): ninguno — nodo terminal, a propósito.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Typo cosmético confirmado en n8n**: `'motivo noespecificado'` sin
    espacio — no rompe nada, solo se ve así en el label si `motivoInterno`
    viene vacío.
  - Es la segunda vía de `Execute Workflow` (no tool) hacia "Derivar a
    dentista" en este mismo workflow, junto con `Call 'Derivar a dentista'`
    (nodo 23, que sí es tool del `AI Agent`) — ambas llaman al mismo
    sub-workflow con propósitos distintos: una es una acción que decide el
    modelo, la otra es automática desde el código de verificación.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
  - 2026-09-24 (L5b, corrección post-auditoría): corregido el Estado
    ("Pendiente de implementar", no "Productivo") — la cadena de grounding
    sigue desconectada, ver `25-verificar-grounding.md`.
