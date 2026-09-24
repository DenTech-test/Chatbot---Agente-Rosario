# Nodo 04: Guardar etiquetas

- **ID en n8n**: `77f2fbb9-0968-4300-a1a6-96a4fee3953f`
- **Workflow / archivo**: "Derivar a dentista" (`z976901fyjbuhaBy`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Guardar etiquetas
- **Grupo funcional**: Derivación mínima real a dentista
- **Estado**: Productivo, confirmado visualmente en el panel de Chatwoot el 2026-08-10.

- **Descripción**:
  Manda la lista combinada de etiquetas (actuales + `necesita-dentista`) a
  la API de Chatwoot.

- **Rol en el sistema**:
  Es la escritura real que deja la conversación etiquetada para que un
  dentista la vea en el panel — cierra el mecanismo de derivación mínima
  (decisión 8).

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`).

- **Entradas**: `{ labels, account_id, conversation_id }`. Viene de: `Agregar etiqueta nueva`.

- **Parámetros técnicos**:
  - Method: `POST`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/labels`.
  - Authentication: `Generic Credential Type` → `Header Auth`.
  - Body → JSON: `={{ { labels: $json.labels } }}`.

- **Expresiones clave**:
  - `{{ $json.labels }}` → array combinado armado por `Agregar etiqueta nueva`.

- **Comportamiento**: Reemplaza la lista completa de etiquetas de la
  conversación por `$json.labels` (comportamiento de la API de Chatwoot,
  por eso el paso previo de GET+combine).

- **Salidas**: respuesta de Chatwoot (array de labels actualizado). No es la
  respuesta final al paciente — es el resultado de una tool, no un
  `{ output: <texto> }`. Nodo final del workflow.

- **Conexiones**:
  - Nodo(s) anterior(es): `Agregar etiqueta nueva`.
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Prerrequisito no técnico**: la etiqueta `necesita-dentista` tiene que
    existir de antes en Chatwoot (`Settings → Labels → Add label`) — hay un
    bug conocido de Chatwoot (issue `chatwoot/chatwoot#12792`) donde
    etiquetas creadas solo vía API a veces no aparecen bien en la UI si no
    están pre-registradas a nivel cuenta. Confirmado hecho y aprobado por
    Dueño antes de la prueba del 2026-08-10.
  - Probado con datos reales el 2026-08-10 (ejecución `2766`, disparada
    desde "Cerebro del agente"): trajo las etiquetas actuales, agregó
    `necesita-dentista` sin borrar las existentes, guardó — confirmado
    también visualmente en el panel de Chatwoot.

- **Historial de cambios**:
  - 2026-08-10: nodo creado, probado y verificado.
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Derivar a dentista/`
    (estructura nueva del L4), renumerada de `35` a `04`. Revisada contra
    n8n (updatedAt 2026-09-06T20:01:03.695Z); sin cambios de comportamiento.
