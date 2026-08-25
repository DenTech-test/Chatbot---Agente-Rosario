# References

## Examples of good work
- **Sub-agent separation pattern**: instead of building one monolithic n8n flow that handles everything, split responsibilities across multiple sub-agents. Example (dental clinic bot): one agent receives the incoming message, another interprets it and generates the reply, and separate agents handle tool usage (database queries, calendar operations). This avoids overloading a single flow and makes each piece easier to debug and test independently.
- **Reference conversation screenshots**: folder `C:\Users\Dueño\PARA System\1- Projects\Agente clínica Rosaio\resultados esperados` contains screenshots taken from demo videos showing example conversations — these illustrate the expected tone, phrasing, and flow of how the bot should respond.
- **Conversation annotation file**: `C:\Users\Dueño\PARA System\1- Projects\Agente clínica Rosaio\resultados esperados\Reglas de converesación.txt` clarifies which messages in those screenshots come from the agent and which come from the client — use this to correctly attribute each line when studying the examples.
- **Anti-pattern (avoid)**: generic/neutral Spanish that sounds robotic — e.g. replies like "no tengo acceso al calendario en este momento" (a stiff, textbook phrasing). This breaks the expected regional, human voice and should not be replicated.

## Relevant links
- n8n docs: use the **Context7 MCP** (`resolve-library-id` → `/n8n-io/n8n-docs`, then `query-docs`) as the primary source for n8n documentation questions — tested against fetching https://docs.n8n.io/ directly and found more complete (pulls concrete code examples across multiple related pages in one query) and lighter on tokens. Fall back to fetching https://docs.n8n.io/ directly (or its `llms.txt` index) only if Context7 doesn't have what's needed, e.g. very new features or a specific page linked by the user. Avoid Playwright for reading docs — reserve it for cases requiring real interaction (clicks, JS-rendered content) since it's far heavier on tokens.
- n8n-mcp repo: https://github.com/czlonkowski/n8n-mcp 
- n8n skills repo: https://github.com/czlonkowski/n8n-skills
- Santi Ferreti synthesis: `C:\Users\Dueño\PARA System\1- Projects\Agente clínica Rosaio\resultados esperados\SANTI_FERRETI_SINTESIS.md` — extracted best practices from ~8 tutorial videos on building WhatsApp agents with n8n, organized by topic (n8n flows, Chatwoot-equivalent dashboard, Google Calendar, Supabase, general business practices). Reference this when designing flow architecture, human-handoff logic, or lead follow-up sequences.

## Uso del MCP de n8n (n8n-mcp)

`n8n-mcp` (https://github.com/czlonkowski/n8n-mcp) es, del catálogo del autor
`czlonkowski`, el que corresponde usar acá. El repo hermano
`n8n-manager-for-ai-agents` está abandonado — sus funciones (CRUD de
workflows + lectura de ejecuciones) se absorbieron dentro de `n8n-mcp`, no
usar ese otro repo.

### Dos bloques de herramientas

- **Documentación** (sin API key): `search_nodes`, `get_node`,
  `validate_node`, `search_templates`, `get_template`, `validate_workflow`,
  `tools_documentation`. Consulta pura de nodos/plantillas, no toca la
  instancia real.
- **Gestión** (requiere `N8N_API_URL`/`N8N_API_KEY` de la instancia real de
  Dueño): CRUD de workflows, `n8n_executions` (list/get/delete),
  credenciales, audit, `health_check`.

**Nivel de acceso de este proyecto: solo lectura** sobre la instancia real —
`n8n_executions` (list/get), workflows (get/list), `health_check`.
Bloqueado vía `DISABLED_TOOLS`: create/update/delete de workflows y gestión
de credenciales. Esto es intencional: preserva el modo "profesor" — Dueño
ejecuta los cambios en la UI de n8n, Claude nunca escribe el flujo
directamente, ni siquiera con esta API conectada.

### Buenas prácticas de uso (adaptadas del README del autor)

- **Ejecución en paralelo**: cuando haya que consultar varios nodos o
  ejecuciones independientes entre sí, lanzar esas llamadas MCP en paralelo
  en vez de una por una.
- **Templates primero**: antes de diseñar un nodo/flujo desde cero, revisar
  si `search_templates`/`get_template` ya tiene algo parecido en la
  librería (2000+ plantillas) — complementa la investigación de buenas
  prácticas del paso 2 del "Flujo de trabajo: construir una feature nueva".
- **Validación en niveles**: `validate_node(mode:'minimal')` (chequeo rápido
  de campos requeridos) → `validate_node(mode:'full')` (validación completa)
  → `validate_workflow` (conexiones/expresiones del flujo completo). Este es
  el orden a seguir en el paso 3 del flujo de feature nueva.
- **Nunca confiar en los valores por defecto**: la causa #1 de fallos en
  runtime de n8n son parámetros que se dejaron en su default sin
  configurar explícitamente. Como Dueño ejecuta manualmente en la UI (modo
  profesor), esto importa el doble: si al explicar un nodo no se menciona
  un valor explícito para cada campo relevante, Dueño puede terminar
  dejando el default de n8n sin saberlo, y el nodo falla.

Descartado a propósito del README del autor (no aplica a este proyecto):
"silent execution" (ejecutar sin comentar nada hasta el final — contradice
el modo profesor), el paso de "Deployment" vía API
(`n8n_create_workflow`/`n8n_update_partial_workflow`/`n8n_test_workflow` —
Claude no despliega, Dueño sí en la UI), `n8n_autofix_workflow` (modifica el
workflow, es escritura), y la atribución obligatoria de templates públicos
usados como base (proyecto interno, no se publica).

### Sintaxis de batch operations — referencia futura, no aplica hoy

Si algún día se habilita escritura sobre la instancia real, `n8n-mcp` espera
que `n8n_update_partial_workflow` reciba varias operaciones en una sola
llamada (batch) en vez de una llamada por cambio. La operación
`addConnection` requiere cuatro parámetros string separados: `source`,
`target`, `sourcePort`, `targetPort` (un error común es no separarlos bien).
Ver detalle en el README del repo si esto se retoma más adelante — hoy no
aplica porque la escritura está bloqueada por `DISABLED_TOOLS`.

### Skills de `n8n-skills` relevantes al proyecto

Repo hermano del mismo autor: https://github.com/czlonkowski/n8n-skills —
skills de Claude Code que enseñan a usar bien las herramientas de
`n8n-mcp`. El detalle completo de cada una vive en
`~/.claude/skills/<nombre>/SKILL.md`, acá solo el catálogo de cuáles
aplican y para qué:

- `n8n-mcp-tools-expert` — qué herramienta de `n8n-mcp` usar para cada
  tarea, formato correcto de `nodeType`, perfiles de validación.
- `n8n-workflow-patterns` — los 5 patrones arquitectónicos probados
  (webhook, API HTTP, base de datos, AI, tareas programadas).
- `n8n-node-configuration` — qué campos son obligatorios según la operación
  elegida de cada nodo.
- `n8n-validation-expert` — cómo interpretar errores/warnings de
  `validate_node`/`validate_workflow`, y cuáles son falsos positivos.
- `n8n-expression-syntax` — sintaxis correcta de `{{ }}`, incluyendo el
  gotcha de que los datos del webhook viven bajo `$json.body`.
- `n8n-code-javascript` / `n8n-code-python` — patrones correctos para los
  nodos Code (JS es la opción por defecto en el 95% de los casos).
- `n8n-error-handling` — cómo hacer que los fallos sean ruidosos y
  recuperables (salidas de error por nodo, `retryOnFail`, mapeo de
  respuestas 4xx/5xx). Relevante para este proyecto: reduce el riesgo de
  fallos silenciosos como los que causaron el burst de ejecuciones de hoy.
- `n8n-binary-data` — manejo de archivos/audio/imágenes (`$binary` vs
  `$json`). Relevante directo: la causa raíz del bug de `Descarga Audio`
  (URL hardcodeada en vez de usar el dato del item) es justo este tipo de
  error.
- `n8n-sub-workflows` — diseño de sub-workflows reutilizables. El proyecto
  ya usa el patrón de sub-agentes separados (ver "Examples of good work"
  arriba), esta skill lo refuerza.
- `n8n-ai-agents` — diseño correcto de nodos `@n8n/n8n-nodes-langchain.*`
  (el "Cerebro del agente" del proyecto es uno de estos).

Descartadas por ahora (no aplican al setup actual): `n8n-code-tool`
(solo si se usa el nodo Custom Code Tool, no es el caso hoy),
`n8n-multi-instance` (Dueño tiene una sola instancia de n8n),
`n8n-self-hosting` (es sobre desplegar/operar n8n en un servidor propio, no
sobre construir workflows).

## Esquemas de servicios externos

Referencia genérica de los formatos/tablas de cada servicio externo. No es
específico de un nodo — para eso ver `flows/<nombre-del-flujo>/nodes/` una vez
que el nodo esté implementado y documentado.

### WhatsApp (Evolution API)
- Webhook: recibe mensajes entrantes.
- Formato esperado:
  - `sender`: número.
  - `message.type`: texto/audio.
  - `message.text` / `message.audio`: contenido.

### Supabase
- Tablas:
  - `clientes`: numero, nombre, rol, documento (opcional).
  - `turnos`: cliente_id, fecha, hora, tratamiento, estado.
  - `tratamientos`: nombre, duracion, etc.

### Google Calendar
- Acción:
  - Crear evento: title, start, end, description.
- Integración:
  - OAuth2 con cuenta de la clínica.
- **No usar el nodo nativo `nodes-base.googleCalendar` (v1.3) para crear
  eventos** — bug confirmado (2026-07-29): devuelve 400 "Bad request -
  please check your parameters" siempre, con payload y credencial
  correctos (verificado con un HTTP Request idéntico que sí funciona). Usar
  `HTTP Request` con "Predefined Credential Type" → `Google Calendar OAuth2
  API` contra `https://www.googleapis.com/calendar/v3/calendars/{calendarId}/events`.
  Detalle completo y patrón de uso en `today's plan/latest.md`, sección del
  workflow `Calendario - Agendar turno`.

## Notes
- Single WhatsApp number routes to multiple dentists. Each dentist has their own Google Calendar, but they all share the same database (Supabase).
- When debugging parameter/data issues, always inspect the actual format and structure of the incoming data first, before applying a fix. A technically correct solution that doesn't match how the data is actually arriving is useless in practice.
- Flow state management: prefer a pickup/handoff style file. Don't define the exact format yet — leave this open until it's actually needed.
- **Critical**: the agent represents a business based in {{CIUDAD}}, Argentina. It must imitate the regional dialect and speech patterns of that area — not neutral/standard Spanish. This should be complemented with common phrases and expressions the clinic's own dentists use when talking to patients, if/when available.