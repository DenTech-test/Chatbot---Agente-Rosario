# Decisiones estructurales — Cerebro del agente (Flujo B)

Registro de preguntas/respuestas sobre el diseño del Flujo B
(`today's plan/cerebro-del-agente.md`), para entender más adelante el
"por qué" de algunas decisiones sin tener que reconstruir la conversación.
Fecha: 2026-07-19.

## 1. ¿Hace falta un nodo que agregue mensajes a `mensajes_historial`, o alcanza con contarlos?

Sí hace falta agregar, no alcanza con contar/leer. Son nodos distintos:

- **Postgres — Traer historial de conversación**: solo lee (`SELECT ...
  LIMIT N`), es el que arma el contexto para el prompt.
- **Postgres — Guardar mensaje del usuario**: `INSERT` con `rol = 'user'`.
- **Postgres — Guardar respuesta del agente**: `INSERT` con
  `rol = 'assistant'`.

Sin los dos `INSERT`, la tabla queda vacía para siempre y el `SELECT`
siempre trae 0 filas — no hay memoria de conversación posible.

## 2. ¿Se guardan también los mensajes del agente? ¿Se guarda todo o solo lo "importante"?

- **Sí, se guarda también la respuesta del agente** (no solo la del
  usuario). Si no, el historial que lee el LLM en el próximo turno es
  la mitad de la conversación: no sabría qué contestó él mismo antes.
- **Se guarda todo, en crudo** — no una síntesis ni un filtro de
  "mensajes importantes". Decidir en tiempo real qué es "importante"
  requeriría que el LLM lo juzgue en cada turno (no determinístico) y
  arriesga perder contexto justo cuando se necesita. El ahorro de tokens
  se resuelve en la lectura (`LIMIT N`), no en la escritura — así se
  puede ajustar cuánto contexto se manda al prompt sin perder nunca el
  historial completo en la base.
- Esto corrigió una inconsistencia que había quedado en la sección 2 del
  plan (mencionaba "guardar una síntesis"), ya actualizada.

## 3. ¿El nodo "Buscar cliente por teléfono" es necesario si ya existe `es_primer_mensaje` (contando mensajes) en "recepción de mensajes"?

Sí, sigue siendo necesario — miden cosas distintas:

- **`es_primer_mensaje`** (flujo "recepción de mensajes", nodos
  `Contar Mensajes Previos` / `Es Primer Mensaje`) cuenta mensajes en
  `mensajes_historial` filtrando por **`conversation_id`**: dice si es
  el primer mensaje de *esta conversación* (este hilo de Chatwoot).
- **"Buscar cliente por teléfono"** busca en `clientes` filtrando por
  **`numero` (teléfono)**: dice si esta *persona* ya existe como cliente
  registrado, sin importar la conversación.

Un mismo cliente puede tener varios `conversation_id` a lo largo del
tiempo (Chatwoot abre un hilo nuevo si el anterior se resolvió/cerró).
En ese caso `es_primer_mensaje` daría `true` aunque el cliente ya exista
en `clientes` — usar solo ese flag para decidir "crear cliente nuevo"
generaría duplicados.

Además, el nodo de búsqueda por teléfono resuelve el **`rol`**
(cliente/dentista), algo que `es_primer_mensaje` no provee en absoluto y
que el AI Agent necesita antes de responder.

## 4. ¿Qué diferencia hay entre las 2 ramas de "recepción de mensajes" (`Datos para Flujo Principal` / `(No)`)?

Una sola diferencia: el valor fijo de `es_primer_mensaje` (`true` en una
rama, `false` en la otra). El resto del payload
(`content, conversation_id, telefono, nombre, account_id`) es idéntico
en ambas ramas — son el mismo Set node duplicado.

## 5. ¿Qué cambia en la respuesta del bot según `es_primer_mensaje`?

**Todavía no está decidido** — es un punto pendiente, no una decisión
tomada. El flag ya viaja hasta el AI Agent (vía `Code — Preparar
Entrada`, campo `esPrimerMensaje`), pero el prompt del agente todavía no
está escrito. La intención original (comentario del nodo `Es Primer
Mensaje` en n8n) es que el cerebro pueda dar un saludo/bienvenida
distinto en el primer contacto vs. responder directo en una conversación
en curso, evitando repetir la presentación en cada mensaje de
seguimiento. Esto se resuelve cuando se escriba el "Prompt (User
Message)" del AI Agent en modo profesor (ver checklist en
`today's plan/cerebro-del-agente.md`).
