# Nodo 04: ¿es incoming?

- **ID en n8n**: `846ca8a8-0e21-4ec5-aa1f-df3409e27412`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿es incoming?
- **Grupo funcional**: Enrutamiento cliente/dentista + handoff bot-humano
- **Estado**: Productivo

- **Descripción**:
  Separa los mensajes entrantes del cliente (`incoming`) de los mensajes salientes (`outgoing`, mandados por el bot o por un agente humano desde Chatwoot).

- **Rol en el sistema**:
  Es el punto de bifurcación entre dos lógicas totalmente distintas: procesar un mensaje del cliente (rama TRUE, continúa hacia el gate de handoff y el buffer) vs. detectar si un humano acaba de responder manualmente para activar el silencio del bot (rama FALSE, ver `¿Es agente humano?`).

- **Credenciales**: N/A.

- **Entradas**:
  - Body del webhook (ya validado por los dos filtros anteriores).
  - Viene de: `¿Tiene contenido?`.

- **Parámetros técnicos**:
  - Condición única, combinador `and`.
    - Condición: `{{ $('Webhook').item.json.body.message_type }}` (string, `equals`) `incoming`.

- **Expresiones clave**:
  - `{{ $('Webhook').item.json.body.message_type }}` → `incoming` (cliente) u `outgoing` (bot o agente humano).

- **Comportamiento**:
  - TRUE (`incoming`, viene del cliente) → sigue hacia `Leer flag humano` (se evalúa si el bot puede responder).
  - FALSE (`outgoing`, viene del bot o de un humano) → sigue hacia `¿Es agente humano?` (se evalúa si fue un humano el que escribió, para activar el silencio del bot).

- **Salidas**:
  - Mismo body de entrada en ambas ramas, sin modificar.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tiene contenido?`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | TRUE | `message_type == "incoming"` (cliente) | `Leer flag humano` |
    | FALSE | `message_type == "outgoing"` (agente o bot) | `¿Es agente humano?` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "TRUE (incoming = cliente) -> se lee el flag humano y se evalúa el gate. FALSE (outgoing = agente o bot) -> se evalúa si fue un humano para marcar silencio."
  - Este nodo es el eje del sticky note "Handoff bot -> humano (Opción A + C)" del canvas: documenta que la Opción A es el chequeo de `assignee` y la Opción C es el timeout de Redis, ambos evaluados más adelante en las dos ramas que salen de acá.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y la referencia `Webhook1` → `Webhook` en la expresión; movida a `nodos/1-Entrada/Recepción anterior/`.
