# Nodo 25: ¿Es agente humano?

- **ID en n8n**: `873112f0-ceba-401a-afe5-d61c0cd49f34`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Es agente humano?
- **Grupo funcional**: Handoff bot-humano (Opción C — detección)
- **Estado**: Productivo

- **Descripción**:
  Evalúa, para un mensaje saliente (`outgoing`), si quien lo escribió fue un agente humano (y no el propio bot).

- **Rol en el sistema**:
  Es el disparador del mecanismo de silencio temporal del bot: cuando un humano responde manualmente desde Chatwoot, este nodo lo detecta para activar el flag de Redis que hace que el bot se calle por 15 minutos.

- **Credenciales**: N/A.

- **Entradas**:
  - Body del webhook (mensaje outgoing).
  - Viene de: `¿es incoming?` (rama FALSE).

- **Parámetros técnicos**:
  - Condición única, combinador `and`.
    - `{{ $('Webhook1').item.json.body.sender?.type }}` (string, `equals`) `user`.

- **Expresiones clave**:
  - `{{ $('Webhook1').item.json.body.sender?.type }}` → `user` si lo mandó un agente humano de Chatwoot; `agent_bot` si lo mandó el bot.

- **Comportamiento**:
  - TRUE (`sender.type === "user"`) → fue un humano → sigue a `Marcar humano activo`.
  - FALSE (cualquier otro valor, ej. `agent_bot`) → fue el propio bot → rama sin conectar, no se activa el silencio.

- **Salidas**:
  - Mismo body de entrada, sin modificar, en rama TRUE.
  - A qué nodo(s) va: `Marcar humano activo` (solo rama TRUE conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿es incoming?` (rama FALSE).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | TRUE | `sender.type == "user"` (agente humano) | `Marcar humano activo` |
    | FALSE | otro valor (ej. `agent_bot`) | (sin conectar — no hace nada) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "Detecta si el mensaje OUTGOING lo mandó un humano. sender.type = 'user' (agente humano) -> marcar silencio. Si tu bot responde como AgentBot, sus mensajes salen con sender.type = 'agent_bot' y NO entran acá (correcto). IMPORTANTE: si tu bot responde como usuario/agente normal, sus propias respuestas también caerían acá y se auto-silenciaría -> en ese caso hay que excluir el user.id del bot."
  - Este gotcha es crítico: si en algún momento se cambia la forma en que el bot manda mensajes en Chatwoot (de "AgentBot" a un usuario/agente normal), este nodo empezaría a auto-silenciar al bot con sus propias respuestas — habría que agregar una exclusión por `user.id`.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
