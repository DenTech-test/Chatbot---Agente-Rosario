# Proceso de investigación — 2026-09-28

### 1. Dónde vive este plan
Fuente: AGENTS.md, secciones "Pickup/Handoff" y fila de `pickup/handoff/latest.md`
en el "Mapa de carpetas". Elegido por Dueño (AskUserQuestion).

### 2. Instalación en el proyecto
Fuente: elegido por Dueño (AskUserQuestion). `.claude/` del repo hoy solo tiene
`project-context.json` y `settings.local.json`.

### 3. Catálogo aparte: `skills.md`
Fuente: elegido por Dueño. `REFERENCES.md`, sección
`### Skills de \`n8n-skills\` relevantes al proyecto`, es el catálogo que se mueve.

### 4. Qué Council: Council of High Intelligence
Fuente: WebSearch + WebFetch + API de GitHub (estrellas y última actividad al
2026-09-28):
- https://github.com/0xNyk/council-of-high-intelligence — 4529 ⭐, MIT, push
  2026-09-28. `install.sh` con flags `--codex`, `--gemini`, `--opencode`;
  personas en `agents/`, protocolo en `SKILL.md`, ruteo en `configs/`. Detecta
  CLIs `codex`/`gemini`/`ollama`; con uno solo, reparte todos los asientos.
- https://github.com/aiwithremy/claude-skills-llm-council — 2274 ⭐, sin
  licencia, push 2026-04-26. `SKILL.md` leído completo con curl: 5 asesores
  en paralelo + 5 revisores anónimos + presidente. Sin red, sin scripts, sin
  secretos. Escanea `CLAUDE.md` y `memory/`; transcript opcional en `active/`.
  Contradicción menor: dice "no HTML" y al final "the visual report matters".
- https://github.com/karpathy/llm-council — FastAPI + React, OpenRouter
  (`OPENROUTER_API_KEY`), "99% vibe coded", sin mantenimiento.
- https://github.com/nyldn/claude-octopus — 4108 ⭐, MIT, plugin de
  marketplace, 54 comandos / 63 skills / 31 personas, hooks en
  `hooks/hooks.json`, guarda en `~/.claude-octopus/`.
- https://github.com/gcpdev/llm-council-skill — 454 ⭐, MIT, push 2026-01-08,
  `query_llms.py` + `.env` con keys de OpenAI y Gemini.
- Otros vistos y descartados por pocas estrellas: AltimateAI/claude-consensus
  (33), yogirk/agent-council (90), DantesPeak85/the-council (3),
  OSideMedia/model-council (0), munimx/claude-council-skill (0).
Codex: Dueño confirmó que lo usa con suscripción de ChatGPT.

### 5. Auditoría antes de instalar cualquier skill
Fuente: pedido explícito de Dueño ("revisá que no tengan script malicioso o
prompt malicioso"). Datos sensibles: `config/datos-clinica.local.md`,
`.claude/settings.local.json` (env de Supabase).

### 6. Cuándo se usa el Council
Fuente: AGENTS.md, "Flujo de trabajo: construir una feature nueva", paso 3
("Cuándo decidir sola vs. cuándo preguntarle a Dueño"); triggers del
`SKILL.md` de aiwithremy como referencia de frases.
