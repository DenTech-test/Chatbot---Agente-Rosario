# Nodo 02: Mensaje Creado

- **ID en n8n**: `3cb1e681-af03-41bd-a0d5-ce8da35c7d9d`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.2)
- **Nombre visible**: Mensaje Creado
- **Grupo funcional**: Filtros iniciales — validación de tipo de evento
- **Estado**: Productivo

- **Descripción**:
  Filtra los eventos de Chatwoot para quedarse solo con los que son de tipo `message_created`, descartando cualquier otro evento que Chatwoot pueda mandar a este webhook.

- **Rol en el sistema**:
  Chatwoot puede enviar múltiples tipos de eventos al mismo webhook (creación de conversación, cambios de estado, etc.). Sin este filtro, el flujo intentaría procesar como mensaje cosas que no lo son, rompiendo los nodos siguientes que asumen que existe `body.content`, `body.conversation`, etc.

- **Credenciales**: N/A.

- **Entradas**:
  - Body completo del webhook de Chatwoot.
  - Viene de: `Webhook`.

- **Parámetros técnicos**:
  - If: condición única, combinador `and`.
    - Condición: `{{ $json.body.event }}` (string, `equals`) `message_created`.
  - `caseSensitive: true`, `typeValidation: strict`.

- **Expresiones clave**:
  - `{{ $json.body.event }}` → tipo de evento que mandó Chatwoot.

- **Comportamiento**:
  - Si `body.event === "message_created"` → TRUE → sigue el flujo.
  - Si no → FALSE → rama sin conectar, el flujo termina ahí para ese evento.

- **Salidas**:
  - Output TRUE: el mismo body de entrada, sin modificar.
  - A qué nodo(s) va: `¿Tiene contenido?` (solo rama TRUE conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Webhook`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | TRUE | `body.event == "message_created"` | `¿Tiene contenido?` |
    | FALSE | cualquier otro evento | (sin conectar — fin del flujo) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - La rama FALSE no está conectada a nada — es intencional, actúa como descarte silencioso de eventos que no interesan.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n (el que tenía la nota pertenecía a un workflow previo, no a "Recepción anterior") y el nodo anterior en Conexiones (`Webhook1` → `Webhook`); movida a `nodos/1-Entrada/Recepción anterior/`.
