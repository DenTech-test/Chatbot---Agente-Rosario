# Proceso de investigación — 2026-09-07

### 1. No adoptar el blueprint de Gemini — mantener estructura híbrida + markdown
Fuente:
- Copias reales de los prompts: `prompt de agentes/cerebro/prompt-cerebro.md`
  (v27, System Message tras el primer `---`, líneas 371-910),
  `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (v15, líneas
  302-784), `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`
  (v3, líneas 65-158) — se leyeron enteras para mapear qué de la propuesta de
  Gemini ya existe.
- Memoria `feedback_estructura_prompts_hibrida`: criterio validado con Dueño
  ("me cierra sí y me parece correcto, tomemos este approach") — contenido fijo
  una sola vez + pipelines numerados + índice corto + invariantes consolidadas;
  un system prompt de n8n/OpenAI se manda entero, no hay carga selectiva.
- Memoria `project_reestructuracion_prompt_cerebro` y
  `today's plan/reorganizacion-prompt-cerebro.md` (Decisión 1): la reorg v19 ya
  implementó esa estructura; la premisa de "mapa que evita leer todo" se discutió
  y descartó en esa sesión.
- Memoria `project_modelo_cerebro_terra_vs_sonnet`: modelo objetivo hoy es
  `gpt-5.6-terra`; Sonnet 5 es candidato de reserva → nota sobre XML vs markdown.

### 2. Enfoque "Moderado" (~15-25%), no conservador ni agresivo
Fuente:
- `.claude/plans/ya-est-puesto-el-shiny-candy.md` — plan padre "Optimización de
  consumo de tokens": define el enfoque "Moderado" y lista la palanca 4
  ("recortar / reescribir el contenido de los prompts") como diferida.
- Elección explícita de Dueño en esta sesión (respuesta a AskUserQuestion sobre
  profundidad del recorte: "Moderado").
- Lectura de los 3 prompts para dimensionar el margen real de cada nivel.

### 3. Recorte por consolidación y poda, nunca por resumen
Fuente:
- `today's plan/reorganizacion-prompt-cerebro.md` y
  `reorganizacion-prompt-asesor-dentista.md`: la reorg v19/v4 fue "reorganización
  pura, cero pérdida" — mismo estándar acá.
- Changelogs de `prompt-cerebro.md` (entradas v20, v21, v25) y
  `prompt-asesor-dentista.md` (v11, v12, v15) + memoria
  `project_plan_cambio_prompt_agente`: los guardrails de grounding se agregaron
  por bugs reales (ejecuciones n8n 4666/4670, 4675/4681, 6048/6051, 7615/7616,
  7637/7641) — no son texto de relleno.

### 4. Prefijo byte-estable — no romper el prompt caching de la palanca 3
Fuente:
- `.claude/plans/ya-est-puesto-el-shiny-candy.md` sección "Cambios por nodo" 3-4
  y changelogs v27 (Cerebro) / v13 (Asesor): el bloque `## Contexto de esta
  conversación` se movió al final justo para que el prefijo quede idéntico entre
  llamadas y OpenAI lo cachee a $0.20/M.
- Memoria `project_modelo_cerebro_terra_vs_sonnet`: tarifas `gpt-5.6-terra`
  $2/$12 por 1M, cacheado $0.20/M; el caching de OpenAI es automático server-side
  para prefijos estables.

### 5. Numeración de pipelines preservada
Fuente:
- Changelogs de los 3 prompts: referencian "pipeline 2 paso 3", "regla 4", etc.
  de forma cruzada entre entradas de distintas fechas.
- `today's plan/reorganizacion-prompt-cerebro.md` Decisión 5: la numeración 1-8
  ya se preservó a propósito en la reorg v19 por la misma razón.

### 6. Los 3 prompts, con alcance distinto en Renegociación
Fuente:
- Medición: `wc` sobre el System Message extraído (texto tras el primer `---`) de
  cada prompt — Renegociación = 94 líneas / 5.326 chars / 824 palabras, vs
  Cerebro 541/29.969/4.818 y Asesor 484/26.931/4.337.
- Lectura de `prompt-renegociacion-turno.md`: sigue en formato pre-v19 ("TONO:"
  en mayúsculas, "REGLAS: 1-7" en prosa), sin índice ni pipelines numerados.
- Dueño pidió explícitamente incluir los 3 ("ya fue a los 3 si").
- Memoria `feedback_estructura_prompts_hibrida` ("How to apply"): aplicar el
  criterio a cualquier otro prompt del proyecto.

### 7. Secuenciamiento de la pegada en n8n
Fuente:
- Changelog `prompt-asesor-dentista.md` v15 + `pickup/handoff/latest.md` entrada
  2026-09-07 (preview bugs) + `.claude/plans/y-yo-creo-que-zazzy-flamingo.md`
  (plan `agenda-dentista-y-preview-afectados`): v15 depende de la migración de
  columnas `dias_atencion` en `clientes` y del workflow nuevo "Consultar turnos
  afectados por bloqueo", ninguno construido todavía en n8n.
- Dueño confirmó que re-pega las palancas 1-3 de cualquier forma ("no importa.
  los pego de nuevo").
