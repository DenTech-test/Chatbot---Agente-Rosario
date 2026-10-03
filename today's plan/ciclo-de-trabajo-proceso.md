# Proceso de investigación — 2026-10-02

### 1. Las 7 etapas
Fuente: pedido de Dueño (Planificar, Construir, Validar, Probar, Monitorear,
Corregir, Repetir) cruzado con `futuras mejoras/ciclo-automatico-de-trabajo.md`
(archivado), que ya tenía 6 etapas. "Repetir" se cambió por "Cerrar y
aprender" con el OK de Dueño.

### 2. Cerrar y aprender: toda falla deja una marca
Fuente: memoria `project_patron_subworkflow_sin_respuesta` (la misma falla 4
veces) y `auditoria nocturna/patrones.md` (su regla de mantenimiento: "cuando
se arregla un hallazgo de un patrón nuevo, sumar el patrón acá").

### 3. Una sola lista de errores
Fuente: `auditoria nocturna/patrones.md` (26 patrones, temas 1-22 de
`hallazgos-documentacion.md` y `hallazgos-auditoria-final.md`). Ya cubría
todos los patrones de memoria que el borrador del plan iba a poner en un
archivo nuevo (`alwaysOutputData`, `onError`, `AT TIME ZONE`,
`modificado_por`, `$fromAI` json, LPUSH del buffer como decisión
intencional). Regla de memoria `feedback_ampliar_archivo_existente`.

### 4. Tamaños de trabajo
Fuente: propuesta en la conversación del 2026-10-02, aprobada por Dueño sin
cambios.

### 5. Por dónde entra cada trabajo
Fuente: flujo de debugging de AGENTS.md (pasos 1-5).

### 6. Quién hace cada etapa y con qué
Fuente: `skills.md` (catálogo y cuándo se usa cada skill); lista de skills
disponibles en la sesión (`n8n-mcp-skills:*`, `codex:*`, `council`);
`.mcp.json` (tools habilitadas desde el 2026-10-02); `scripts/probar.py` y
`scripts/db.py` (`today's plan/pruebas-automaticas.md`). Modelos: Opus 5.5
para la sesión principal, Sonnet 5.5 para subagentes (campo `model` del
Agent). Modos de lectura de ejecuciones del MCP: `mode: 'error'` y
`'filtered'` (`n8n_executions`).

### 7. Medición del piloto de Codex constructor
Fuente: idea de Dueño (auditar lo construido contra el plan) más la
separación hueco del encargo / error de lectura propuesta en la
conversación. Preferencia de memoria `feedback_resultado_antes_que_costo`.
`ccusage` se usa sin instalar (etapa A de `skills-del-proyecto.md`).

### 8. Monitoreo de producción
Fuente: respuesta de Dueño (opción b, "incluilo y nos olvidamos").
Workflow `Notificación de error` (avisos por Telegram, ya existe).

### 9. Herramientas evaluadas que no entran
Fuente: `today's plan/banco-clasificador-casos.md` (Jev 76/86, fallos con
confianza 0,9-1,0 en #7, #12, #14, #21); `reduccion-tokens-openai.md`,
`## Jev como clasificador (evaluado 2026-09-29)` y `## Evaluación de Gentle
AI (2026-10-01)`; ciclo archivado, sección "Skills, plugins y conexiones"
(claudex-loop, claude-review-loop).

### 10. El plan lleva su estado arriba
Fuente: memoria `feedback_handoff_apunta_al_plan` y pedido de Dueño de
"evitar decisiones mixtas según contexto/día".

### 11. Los prompts los sube Claude
Fuente: respuesta de Dueño ("subilos vos"). `scripts/armar-prompt.py`
(AGENTS.md, "Datos de la clínica").
