# Nodo 02: Traer etiquetas actuales

- **ID en n8n**: `799c4fe6-5667-4192-ab2d-046c1221a6a8`
- **Workflow / archivo**: "Derivar a dentista" (`z976901fyjbuhaBy`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Traer etiquetas actuales
- **Grupo funcional**: Derivación mínima real a dentista
- **Estado**: Productivo.

- **Descripción**:
  Trae la lista actual de etiquetas de la conversación en Chatwoot, antes de
  agregar `necesita-dentista`.

- **Rol en el sistema**:
  Necesario porque la API de labels de Chatwoot **reemplaza** la lista
  completa de etiquetas de una conversación, no la agrega (confirmado
  contra la documentación oficial de Chatwoot,
  `developers.chatwoot.com/api-reference/conversations/add-labels`). Sin
  este GET previo, un `POST` directo con solo `['necesita-dentista']`
  borraría cualquier otra etiqueta que la conversación ya tuviera.

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`) —
    mismo credential que ya usa el `HTTP Request` real de "Cerebro del
    agente" para hablar con Chatwoot.

- **Entradas**: `{ account_id, conversation_id, motivo? }`. Viene de: `When Executed by Another Workflow`.

- **Parámetros técnicos**:
  - Method: `GET` (implícito, default).
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/labels`.
  - Authentication: `Generic Credential Type` → `Header Auth`.

- **Expresiones clave**:
  - `{{ $json.account_id }}` / `{{ $json.conversation_id }}` → del trigger.

- **Comportamiento**: Devuelve el array de etiquetas actuales de la conversación.

- **Salidas**: `{ payload: string[] }` (formato de respuesta de la API de
  Chatwoot para labels). Va a: `Agregar etiqueta nueva`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `Agregar etiqueta nueva`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Reusa el mismo host (`<CHATWOOT_HOST>`) y credencial que ya usaba el
    proyecto para hablar con Chatwoot desde "Cerebro del agente"
    (`nodos/2-Paciente/Cerebro del agente/39-http-request.md`) — no se
    inventó un patrón nuevo.

- **Historial de cambios**:
  - 2026-08-10: nodo creado.
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Derivar a dentista/`
    (estructura nueva del L4), renumerada de `33` a `02`; corregida la
    referencia cruzada al nodo de Chatwoot de "Cerebro del agente"
    (`39-http-request.md` en la estructura nueva, antes citaba una ruta
    vieja). Revisada contra n8n (updatedAt 2026-09-06T20:01:03.695Z); sin
    cambios de comportamiento.
