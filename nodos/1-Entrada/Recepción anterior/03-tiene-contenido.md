# Nodo 03: ¿Tiene contenido?

- **ID en n8n**: `06eb63bb-7138-4744-aa05-6242234beb1f`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Tiene contenido?
- **Grupo funcional**: Filtros iniciales — validación de contenido del mensaje
- **Estado**: Productivo

- **Descripción**:
  Verifica que el mensaje entrante realmente tenga contenido útil: texto (`content`) o al menos un adjunto (attachment), antes de seguir procesándolo.

- **Rol en el sistema**:
  Evita que el flujo siga adelante con eventos `message_created` "vacíos" (por ejemplo, mensajes de sistema o eventos sin texto ni adjunto) que no tienen nada que el bot pueda interpretar.

- **Credenciales**: N/A.

- **Entradas**:
  - Body del webhook (ya filtrado por `Mensaje Creado`).
  - Viene de: `Mensaje Creado`.

- **Parámetros técnicos**:
  - Condición única, combinador `and`, `typeValidation: strict`, versión 3.
    - Condición (boolean, `true`, singleValue): `{{ !!$json.body.content || $json.body.conversation.messages.find(m => m.id === $json.body.id)?.attachments?.length > 0 }}`.

- **Expresiones clave**:
  - `{{ !!$json.body.content }}` → true si el mensaje trae texto.
  - `{{ $json.body.conversation.messages.find(m => m.id === $json.body.id)?.attachments?.length > 0 }}` → true si el mensaje disparador (buscado por id dentro de `conversation.messages`) tiene al menos un adjunto. El `?.` evita error si `attachments` no existe.

- **Comportamiento**:
  - TRUE si hay texto O hay al menos un adjunto.
  - FALSE si no hay ni texto ni adjunto → el flujo corta ahí.

- **Salidas**:
  - Output TRUE: el mismo body, sin modificar.
  - A qué nodo(s) va: `¿es incoming?` (solo rama TRUE conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Mensaje Creado`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | TRUE | hay `content` o hay adjunto | `¿es incoming?` |
    | FALSE | no hay ni texto ni adjunto | (sin conectar — fin del flujo) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Usa `.find(m => m.id === $json.body.id)` para ubicar el mensaje exacto dentro del array `conversation.messages` — no asume que sea el último del array. Ver sticky note del canvas ("por qué no usar .conversation"): es importante no confundir `body.created_at`/`body.id` (el mensaje puntual) con `conversation.created_at` (cuándo nació la conversación completa).

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n; movida a `nodos/1-Entrada/Recepción anterior/`. Sin cambios en la expresión ni en el comportamiento.
