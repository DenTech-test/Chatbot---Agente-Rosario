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

**Nivel de acceso de este proyecto (desde 2026-10-02, tarde): `n8n-mcp` solo
lee, valida y prueba.** La escritura pasó al MCP propio de n8n
(`n8n-nativo`), que trabaja con borrador (ver abajo).
- **`n8n-mcp` se puede usar para:** leer workflows y ejecuciones, validar el
  workflow guardado (`n8n_validate_workflow`) y disparar pruebas sobre lo
  publicado (`n8n_test_workflow`).
- **Bloqueado en `.mcp.json`, `~/.claude.json` y `~/.codex/config.toml`:**
  crear, editar y reemplazar workflows, rollback de versiones, borrar
  workflows, credenciales, data tables, autofix, templates y borrar
  ejecuciones o versiones. Por qué: un cambio por `n8n-mcp` se publica al
  instante, sin borrador.

### MCP propio de n8n (`n8n-nativo`): escritura con borrador

- **Qué ve:** solo los workflows con "MCP access" activado en n8n
  (`availableInMCP`).
- **Flujo:** `update_workflow` o `create_workflow_from_code` editan el
  borrador → `execute_workflow` con `executionMode: "manual"` prueba el
  borrador → `publish_workflow` (con el `versionId` probado) lo pasa a
  producción. Lo publicado no cambia hasta ese último paso (probado el
  02/10).
- **Permisos:** Claude puede editar; publicar, ejecutar y restaurar piden
  permiso; archivar, despublicar, data tables y carpetas están bloqueados
  (`.claude/settings.local.json`). Codex solo lee, edita y valida
  (`enabled_tools` en `~/.codex/config.toml`); no publica ni ejecuta.
- **`setNodeParameter` no acepta rutas con números** (como
  `assignments.assignments.0.value`): usar `updateNodeParameters` con todos
  los parámetros del nodo y cambiar solo el valor pedido.
- **`validate_workflow` valida código SDK, no el workflow guardado.** Para
  validar lo que quedó en n8n, usar `n8n_validate_workflow` de `n8n-mcp`.
- **Antes de escribir:** respaldo en `respaldos-n8n/`.

Reglas completas: AGENTS.md, "Escribir en n8n" y "Ciclo de trabajo".

### Buenas prácticas de uso (adaptadas del README del autor)

- **Ejecución en paralelo**: cuando haya que consultar varios nodos o
  ejecuciones independientes entre sí, lanzar esas llamadas MCP en paralelo
  en vez de una por una.
- **Templates primero**: antes de diseñar un nodo/flujo desde cero, revisar
  si `search_templates`/`get_template` ya tiene algo parecido en la
  librería (2000+ plantillas) — complementa la investigación de buenas
  prácticas de la etapa 1 (Planificar) del "Ciclo de trabajo".
- **Validación en niveles**: `validate_node(mode:'minimal')` (chequeo rápido
  de campos requeridos) → `validate_node(mode:'full')` (validación completa)
  → `validate_workflow` (conexiones/expresiones del flujo completo). Este es
  el orden a seguir en la etapa 3 (Validar) del "Ciclo de trabajo".
- **Nunca confiar en los valores por defecto**: la causa #1 de fallos en
  runtime de n8n son parámetros que se dejaron en su default sin
  configurar explícitamente. Por eso el encargo para el
  constructor lleva un valor explícito para cada campo relevante: si no lo
  dice, el constructor (Codex o Claude) puede dejar el default de n8n y el
  nodo falla.
- **Leer liviano (ahorro de contexto, 2026-09-28)**: todo lo que devuelve el
  MCP queda en la conversación y se relee en cada respuesta siguiente.
  - `n8n_get_workflow`: primero `mode:'structure'` (nodos y conexiones, sin
    contenido) para ubicar lo que hace falta; después `mode:'filtered'` con
    `nodeNames` para traer completos solo esos nodos. `mode:'minimal'` si
    alcanza con nombre, estado y fecha. `full` solo al documentar un
    workflow o en una auditoría, donde hay que ver todo.
  - `n8n_executions`: `list` siempre con `workflowId`, `status` y un `limit`
    chico; `get` con `mode:'error'` si falló, `mode:'filtered'` con
    `nodeNames` para seguir un dato por nodos puntuales, y `full` solo si lo
    anterior no alcanza.
  - `n8n_list_workflows` con `limit` bajo, salvo cuando se comparan todos
    los `updatedAt` (cierre de auditoría).
  - Riesgo: no ver algo por no traer todo. Por eso siempre `structure`
    antes del detalle: ahí se ven todas las conexiones.

Descartado a propósito del README del autor (no aplica a este proyecto):
"silent execution" (ejecutar sin comentar nada hasta el final: el ciclo pide
avisarle a Dueño qué se tocó), `n8n_autofix_workflow` (aplica cambios sin
mostrarlos antes; sigue bloqueado), y la atribución obligatoria de templates
públicos usados como base (proyecto interno, no se publica).

### Sintaxis de batch operations

(Histórico: `n8n-mcp` ya no escribe desde el 2026-10-02.) `n8n-mcp` esperaba
que `n8n_update_partial_workflow` recibiera varias operaciones en una sola
llamada (batch) en vez de una llamada por cambio. La operación
`addConnection` requiere cuatro parámetros string separados: `source`,
`target`, `sourcePort`, `targetPort` (un error común es no separarlos bien).
Ver detalle en el README del repo y en la skill `n8n-mcp-tools-expert`.

### Skills de n8n

El catálogo de skills (las de `n8n-skills` y todas las demás) vive en
`skills.md`, en la raíz del proyecto.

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
