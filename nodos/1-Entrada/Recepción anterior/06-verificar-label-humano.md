# Nodo 06: Verificar label humano

- **ID en n8n**: `9fc1df10-ffbc-4023-9c40-a64fcbf6123b`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: Verificar label humano
- **Grupo funcional**: Handoff bot-humano (gate combinado Opción A + Opción C)
- **Estado**: Productivo

- **Descripción**:
  Gate final del handoff: decide si el bot tiene permiso para responder, combinando dos chequeos independientes.

- **Rol en el sistema**:
  Es el punto único donde se decide "el bot puede hablar o no". Si no existiera, el bot podría pisarle la respuesta a un agente humano que ya está atendiendo la conversación (manualmente asignada, o que acaba de escribir).

- **Credenciales**: N/A.

- **Entradas**:
  - Body del webhook + `flag_humano` leído de Redis.
  - Viene de: `Leer flag humano`.

- **Parámetros técnicos**:
  - Dos condiciones combinadas con `and`:
    1. (boolean, `true`, singleValue) `{{ !$('Webhook').item.json.body.conversation.meta.assignee }}` → true si NO hay agente asignado.
    2. (string, `empty`, singleValue) `{{ $('Leer flag humano').item.json.flag_humano }}` → true si el flag de Redis está vacío (nadie escribió como humano recientemente).

- **Expresiones clave**:
  - `{{ !$('Webhook').item.json.body.conversation.meta.assignee }}` → true si `meta.assignee` es null/vacío (Opción A).
  - `{{ $('Leer flag humano').item.json.flag_humano }}` → vacío/null si no hay silencio activo (Opción C).

- **Comportamiento**:
  - TRUE solo si se cumplen las DOS condiciones: no hay assignee Y no hay flag de silencio activo → el bot puede responder, sigue el flujo.
  - FALSE si cualquiera de las dos falla (hay agente asignado, o hay flag de silencio activo) → el bot se calla, rama sin conectar.

- **Salidas**:
  - Output TRUE: mismo body de entrada, sin modificar.
  - A qué nodo(s) va: `Edit Fields` (solo rama TRUE conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Leer flag humano`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | TRUE | sin assignee Y sin flag humano activo | `Edit Fields` |
    | FALSE | hay assignee O hay flag humano activo | (sin conectar — bot se calla) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "Gate handoff (Opción A + C). Deja pasar (TRUE) SOLO si se cumplen las DOS: (A) NO hay agente asignado (meta.assignee vacío) Y (C) NO hay flag de silencio activo en Redis. Si cualquiera falla -> FALSE -> el bot se calla (rama FALSE sin conectar = fin)."
  - Ver sticky note "Handoff bot -> humano (Opción A + C)" del canvas para el resumen completo del mecanismo.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y la referencia `Webhook1` → `Webhook`; movida a `nodos/1-Entrada/Recepción anterior/`.
