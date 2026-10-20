# Aviso de derivación por Chatwoot — investigación (19/10)

Se lee solo si hace falta el detalle. Las decisiones están en
`aviso-derivacion-chatwoot.md`.

## Lo que se leyó en n8n (n8n-nativo, 19/10)

- `Avisar derivación a dentista` (`pU7IB0AHZpsh0brO`), 8 nodos, publicado =
  borrador, updatedAt 2026-10-16T20:54:54.506Z. `Armar avisos` arma el texto
  con `paciente_telefono` y "Escribile cuando puedas". No asigna nada.
- `Recepción anterior` (`v0AU0ExcDt4flZK9`), updatedAt 2026-10-16T20:55:04.495Z.
  `Verificar label humano` calla al bot con cualquier `meta.assignee` (Opción A)
  o con el flag `{conversation_id}_humano` de Redis (Opción C, TTL 15 min, lo
  pone `Marcar humano activo` con cada mensaje saliente de un humano).
- Ejecución 15839 de la Recepción (mensaje entrante del 19/10): el body trae
  `conversation.labels` (array) y `conversation.meta.assignee`. Con eso se
  puede distinguir una asignación por derivación sin leer Chatwoot otra vez.
- Ningún workflow escucha "Resolver": Chatwoot deja la charla asignada al
  resolverla, así que con la asignación el bot se habría quedado mudo para
  siempre en esa charla.
- Credenciales de Chatwoot en n8n: `Header Auth - Agent Bot (Recepción
  Anterior)` (`FYcxpI51skYx27JV`, manda mensajes), `Header Auth - Agent Bot`
  (`hn2aBXV1fKJ9tcZt`) y `Header Auth - Agente (chatwoot admin)`
  (`Go0HhtlskCjSC2sV`, la usan los nodos que buscan contactos y charlas).

## API de Chatwoot (Context7, swagger de la aplicación)

- `POST /api/v1/accounts/{account_id}/conversations/{conversation_id}/assignments`
  con `assignee_id` (usuario) o `team_id`. Si viene `assignee_id`, el
  `team_id` se ignora.
- Sacar la asignación con `assignee_id: null`: no figura en el swagger. Se
  confirma en V5/V9; si no anda, la alternativa es mandar un id inexistente
  (el controlador busca el usuario y asigna `nil` si no lo encuentra), y si
  tampoco, `PATCH` de la conversación.
- Etiquetas: `POST .../conversations/{id}/labels` con `labels` reemplaza el
  conjunto entero (ya lo usa `Derivar a dentista`).
- Si Chatwoot asigna solo la charla al agente que contesta primero no quedó
  confirmado (la búsqueda no trajo nada de Chatwoot). Solo importa para el
  caso "aviso a todos" y no cambia el diseño.
- Evento de webhook de cuenta `conversation_status_changed`: el payload es la
  conversación (`id`, `status`, `meta`, `labels`, `account`). Los nombres
  exactos se confirman con la primera ejecución real (V9); `Datos de la
  charla` tiene alternativa para `account_id`.

## Opciones que se le mostraron a Dueño (19/10)

| Opción | Qué pasaba | Elegida |
|---|---|---|
| Asignar sin callar | Aviso de la app + "Mías"; el bot sigue hasta que el dentista escribe; toca la Recepción | ✅ |
| Asignar y callar | La decisión 5 literal; el "sí" del paciente al turno ofrecido quedaba sin respuesta hasta "Resolver" | |
| No asignar | Solo el texto; un nodo; el dentista busca la charla a mano | |
