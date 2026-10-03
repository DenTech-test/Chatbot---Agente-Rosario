# Ciclo de trabajo automático — bitácora de investigación

Archivo hermano de `ciclo-automatico-de-trabajo.md`. **No se lee por
defecto**: solo cuando Dueño pregunta el porqué de algo de la guía. Mismo
orden de secciones que la guía. Relevado el 2026-09-25.

## Estado de partida (verificado en la máquina de Dueño)

- `.mcp.json` → `n8n-mcp` con `DISABLED_TOOLS`:
  `n8n_create_workflow, n8n_update_full_workflow, n8n_update_partial_workflow,
  n8n_delete_workflow, n8n_autofix_workflow, n8n_deploy_template,
  n8n_test_workflow, n8n_manage_credentials, n8n_manage_datatable`, y
  `DISABLED_TOOL_OPERATIONS`: `n8n_workflow_versions:delete,rollback,prune;
  n8n_executions:delete`. Supabase MCP con `--read-only`.
- `n8n_health_check` (diagnostic): n8n-mcp **2.65.1**, última **2.89.0**;
  API conectada a `<N8N_HOST>`; la versión de la instancia n8n vino como
  "unknown". La memoria de entornos DEV/PROD anota la imagen
  `n8nio/n8n:2.29.10` al 2026-09-03 → hay que reconfirmarla (ver
  "Evaluaciones").
- Codex CLI instalado: `codex-cli 0.125.0`. `~/.codex/config.toml` **sin
  ningún `mcp_servers`**.
- Plugins de Claude activos (settings globales): `codex@openai-codex`,
  `prompt-improver`, `context7`. En el proyecto: `n8n-mcp-skills`.
- En caché, sin activar: `context-mode` 1.0.103 y `skill-codex` 1.3.0.
- Monitoreo existente: `8-Programados/Notificación de error` (errorWorkflow
  que avisa por Telegram), documentado en `index/8-Programados/`.

## Construcción — plugin oficial de Codex

Leído en `~/.claude/plugins/cache/openai-codex/codex/1.0.4/`:
- `agents/codex-rescue.md`: subagente Sonnet que es un "reenviador". Hace una
  sola llamada a `node codex-companion.mjs task ...`; por defecto con `--write`,
  y soporta `--resume-last`, `--background`, `--effort` y `--model`. No
  inspecciona el repo por su cuenta.
- `skills/codex-cli-runtime/SKILL.md`: contrato de esas llamadas.
- `skills/gpt-5-4-prompting/SKILL.md`: los encargos a Codex van como
  "operador", en bloques XML (`<task>`, `<structured_output_contract>`,
  `<completeness_contract>`, `<verification_loop>`, `<action_safety>`,
  `<grounding_rules>`). Una tarea por corrida; `--resume-last` manda solo el
  delta. Base de la "plantilla de encargo" de la skill `ciclo-n8n`.
- `commands/review.md` y `adversarial-review.md`: revisan **cambios de git
  locales**, no workflows de n8n. Para revisar un plan (`today's plan/*.md`)
  sirven porque el plan es un archivo del repo. Para revisar el workflow
  construido hay que usar `task` en solo lectura, con el MCP.
- `prompts/stop-review-gate.md`: control al final de cada turno de Claude,
  que devuelve `ALLOW`/`BLOCK` (decisión 3 de la guía).
- `skill-codex` 1.3.0 (otro plugin, en caché): usa `codex exec` directo con
  `--sandbox read-only|workspace-write|danger-full-access`. Queda como
  alternativa si el plugin oficial no alcanza; no hace falta.

## Construcción — n8n-mcp en Codex

- `czlonkowski/n8n-mcp` → `docs/CODEX_SETUP.md`: bloque
  `[mcp_servers.n8n]` en `~/.codex/config.toml`, con `command`, `args` y
  `env` (`MCP_MODE=stdio`, `LOG_LEVEL=error`, `DISABLE_CONSOLE_OUTPUT=true`,
  `N8N_API_URL`, `N8N_API_KEY`). El doc no menciona `DISABLED_TOOLS`, pero es
  una variable del servidor, así que se replica en el mismo `env`. Usar el
  binario global (`n8n-mcp`), no `npx`: memoria `project_n8n_mcp_fix`
  (con `npx` el arranque lento dejaba afuera las tools de gestión).
- Skills de n8n para Codex: discusión #514 del repo, "Install n8n-mcp and
  skills to OpenAI Codex".
- Pendiente de comprobar en E1/E3: si `codex exec` en segundo plano pide
  aprobación para las llamadas MCP.

## Construcción y barandas — capacidades de n8n-mcp (README)

- `n8n_update_partial_workflow`: operaciones de diff (`updateNode`,
  `addConnection` con `source`/`target`/`sourcePort`/`targetPort` separados
  y `branch` opcional para If, `removeConnection`, `cleanStaleConnections`,
  `moveToFolder`). **No tiene modo "probar sin aplicar"** documentado.
- `n8n_workflow_versions`: `source:'local'` = snapshots que toma n8n-mcp
  antes de cada cambio; `source:'native'` = historial de n8n (requiere
  `N8N_MCP_ACCESS_TOKEN`). Tiene rollback y comparación → de ahí salen
  "siempre hay vuelta atrás" y habilitar `rollback`.
- `n8n_autofix_workflow`: aplica sin vista previa → sigue bloqueado.
- Advertencia textual del README: "NEVER edit your production workflows
  directly with AI!" → baranda "hoy única instancia, mañana solo DEV".

## Pruebas — disparar piezas sueltas

- `n8n_test_workflow`: `method:'auto'` dispara por webhook, form o chat.
  `method:'prepare'|'pinned'|'direct'` sirve para workflows **sin** trigger
  HTTP (nuestras tools con Execute Workflow Trigger). Requiere
  `N8N_MCP_ACCESS_TOKEN` y el ajuste "Available in MCP" del workflow. Los 4
  modos ejecutan de verdad; solo `prepare` es de lectura.
- MCP a nivel instancia de n8n (Settings → Instance-level MCP → token): un
  workflow solo se puede leer completo, ejecutar o modificar si está marcado
  "Available in MCP". Distingue `execute_workflow` (devuelve un id) de
  `test_workflow` (timeout de 5 min).
- Riesgo del webhook sintético a `Recepción anterior`: el flujo responde por
  Chatwoot → WhatsApp real del contacto del payload. Solo con el contacto
  de prueba de Dueño (decisión 2 de la guía).

## Pruebas — evaluaciones de n8n

- Light evaluations: disponibles para community registrado y todos los
  planes pagos. Corren un dataset por el workflow y escriben las salidas
  para compararlas.
- Metric-based: Pro/Enterprise; community registrado y Starter, **solo en
  1 workflow**. Alternativa documentada: calcular las métricas dentro del
  workflow con light.
- `n8n_evaluations` del MCP: listar corridas y métricas requiere n8n ≥ 2.30;
  dispararlas y cancelarlas, ≥ 2.32 → por eso E1 confirma la versión de la
  instancia.

## Skills y plugins de terceros evaluados

- **claudex-loop**: cuatro fases (reconocimiento, requisitos, revisión del
  plan por el otro proveedor, construcción con inspección cruzada). Topes:
  5 rondas, 2 intentos de arreglo, 2 inspecciones. La aprobación queda
  atada a un hash del plan. Se instala copiando carpetas de skills; requiere
  las dos CLI y Python 3.10+. El fork revisado (`buschbrian`) dice "forked
  from chaseai-yt/claudex-loop", tiene 0 estrellas y la búsqueda devolvió
  ~8 repos con descripción idéntica → señal de copias. Se toma solo la idea.
- **Artículo smartscope (2026), "tres niveles" de loop Claude×Codex**:
  1) SKILL.md manual con máx. 5 rondas (costo bajo-medio; recomendado para
     arrancar);
  2) plugin con Stop Hook (`claude-review-loop`): por defecto usa
     `--dangerously-bypass-approvals-and-sandbox`, puede dispararse en
     momentos a medio terminar y caer en recursión sin guarda;
  3) pipeline multi-modelo (costo alto; excesivo para una persona).
  → Justifica empezar con una skill propia (nivel 1).
- **context-mode**: su `CLAUDE.md` exige `ctx_execute`/`ctx_batch_execute`
  para todo dato grande y un estilo "terse like caveman" → choca con la
  forma de explicar que pide Dueño (memorias de preguntas sin jerga y de
  dar el porqué).
- Guías generales de subagentes y tokens (firecrawl, hidekazu-konishi,
  buildtolaunch): delegar lecturas pesadas a subagentes para que no carguen
  el contexto principal; cargar skills solo cuando hacen falta. Base de la
  tabla "Quién gasta qué".

## Fuentes

- n8n-mcp README — https://github.com/czlonkowski/n8n-mcp/blob/main/README.md
- n8n-mcp Codex setup — https://github.com/czlonkowski/n8n-mcp/blob/main/docs/CODEX_SETUP.md
- n8n-mcp + skills en Codex — https://github.com/czlonkowski/n8n-mcp/discussions/514
- n8n light evaluations — https://docs.n8n.io/advanced-ai/evaluations/light-evaluations/
- n8n metric-based evaluations — https://docs.n8n.io/advanced-ai/evaluations/metric-based-evaluations/
- n8n instance-level MCP — https://docs.n8n.io/connect/connect-to-n8n-mcp-server
- Loop Claude×Codex, tres niveles — https://smartscope.blog/en/blog/claude-code-codex-review-loop-automation-2026/
- claudex-loop (original) — https://github.com/chaseai-yt/claudex-loop
- Subagentes y orquestación — https://hidekazu-konishi.com/entry/claude_code_subagents_and_orchestration_guide.html
- Optimización de tokens — https://buildtolaunch.substack.com/p/claude-code-token-optimization
