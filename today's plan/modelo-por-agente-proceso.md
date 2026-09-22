# Proceso de investigación — 2026-09-06

### 1. Cerebro del agente → GPT-5.6 Terra, reasoning effort medium
Fuente: n8n MCP `n8n_get_workflow` (mode `filtered`, nodo `OpenAI Chat Model`)
sobre `5ap95dap1xBGUVTw` → estado vivo `model.value: gpt-5.6-terra`,
`options.reasoningEffort: medium`, typeVersion 1.3, credencial
`zo6bVOy7danTBQuk`. Diagnóstico del bug: `n8n_executions` (action `get`) sobre
la ejecución `7553` del Cerebro + sub-ejecuciones `7554`/`7555` de
`O0HPAy2gzbT3uveh` ("Consultar disponibilidad"): `7555` con `fecha: 2026-09-14`,
nodo `Turnos ocupados del día` 0 filas, `Calcular slots libres` → `slots: []`.
Nodo `Calcular slots libres` leído con `n8n_get_workflow` `filtered`:
`HORARIO_ATENCION` hardcodeado a `getDay()` 2/3/4 (martes/miércoles/jueves).

### 2. Asesor Dentista → GPT-5.6 Terra, reasoning effort high
Fuente: `n8n_get_workflow` `filtered` sobre `ATCmt3cnHKezcwZw` → estado vivo
`model.value: gpt-4.1-mini`, `options: {}`, typeVersion 1.3. Historial del bug
de día de semana del 17/08 (turno de Gustavo) y carga de la cascada de "no
atiendo ese día": `pickup/handoff/latest.md` (handoffs 2026-08-17, 2026-09-03,
2026-09-05).

### 3. Renegociación de turno → GPT-5.6 Luna, reasoning effort medium
Fuente: `n8n_get_workflow` `filtered` sobre `qaIjHARdOqVI2nIt` → estado vivo
`model.value: gpt-4.1-mini`, `options: {}`, typeVersion 1.3. Precios GPT-5.6
Luna ($0.20 in / $1.20 out por 1M) y gpt-4.1-mini ($0.40 / $1.60 por 1M):
WebSearch — finout.io, pricepertoken.com, layer3labs.io, benchlm.ai.

### 4. Descartados GPT-5.4 y gpt-4.1 full
Fuente: WebSearch. GPT-5.4 $2.50 / $15 por 1M, Intelligence Index 53 (xhigh) vs
Terra 57 (max), lane agéntica 56.4 vs 60.8 (artificialanalysis.ai comparación
Terra vs 5.4, llm-stats.com). gpt-4.1 full $2 / $8, sin modo de razonamiento
(openrouter.ai, pricepertoken.com). gpt-4o ~$2.50 / $10 (pecollective.com).

### 5. Descartado Luna para Cerebro y Asesor Dentista
Fuente: WebSearch — Luna se degrada en cadenas de razonamiento de +2-3 pasos
(mindstudio.ai "What Is GPT-5.6? Sol/Terra/Luna explained", sitepoint.com
"GPT-5.6 Luna Terra Sol developer guide"). Artificial Analysis: Luna (max) 43
vs Terra (high) 41 en Intelligence Index — competitivo solo con effort máximo,
que n8n no expone.

### Cómo cambiar el modelo / reasoning effort en n8n
Fuente: n8n MCP `get_node` (mode `search_properties`, query "reasoning effort")
sobre `nodes-langchain.lmChatOpenAi` → propiedad `options.reasoningEffort`,
tipo `options`, valores `low`/`medium`/`high`, default `medium`, `showWhen`
`/model` regex `(^o1([-\d]+)?$)|(^o[3-9].*)|(^gpt-5.*)`. El campo `model` es
`resourceLocator` (`__rl: true`) con modos "From list" / "By ID".
