# Palanca 4 — Recorte de contenido de los prompts (Cerebro + Asesor + Renegociación)

## Contexto

El plan padre de optimización de consumo de tokens (2026-09-07, hoy en
`.claude/plans/ya-est-puesto-el-shiny-candy.md` — está huérfano ahí, conviene
regularizarlo a `today's plan/` cuando se cierre esta tanda) definió el enfoque
**"Moderado"** con 3 palancas de infraestructura, ya aplicadas en las copias
`.md` (Cerebro v27, Asesor v13→hoy v15) y pendientes de que Dueño las pegue en
n8n:

1-2. `reasoningEffort: low` en los 2 `OpenAI Chat Model`.
3. Reorder: bloque `## Contexto de esta conversación` al final del System Message
   → habilita el prompt caching de OpenAI ($0.20/M vs $2/M en el prefijo fijo).
4. `contextWindowLength` 25 → 15 en los 2 `Postgres Chat Memory`.

Ese plan dejó **explícitamente afuera** una cuarta palanca: "recortar / reescribir
el contenido de los prompts, quedó para después". **Este plan es esa palanca 4.**

Se dispara ahora porque Dueño consultó a Gemini por una estructura nueva de
prompt. Esa propuesta no se adopta (ver Decisión 1): su blueprint es la estructura
híbrida actual re-etiquetada con tags XML, y parte de una premisa falsa ("el
modelo solo lee la sección que el mapa le manda") — un system prompt de n8n/OpenAI
se manda entero en cada llamada. El ahorro real sale de consolidar duplicados y
podar prosa, manteniendo la estructura híbrida ya validada.

**Baseline medido (2026-09-07, solo System Message, sin changelog):**

| Prompt | Líneas | Caracteres | Palabras | Tokens (o200k_base, estimado ±10%) |
|---|---|---|---|---|
| Cerebro | 541 | 29.969 | ~4.818 | ~7.500 |
| Asesor | 484 | 26.931 | ~4.337 | ~6.700 |
| Renegociación | 94 | 5.326 | ~824 | ~1.300 |

**Objetivo original:** −15-25% del System Message de cada agente, con cero
pérdida de reglas de negocio ni de guardrails de grounding.

**Resultado real (medido con `tiktoken` `o200k_base`, 2026-09-07):**

| Prompt | Baseline SM | Después | Δ |
|---|---|---|---|
| Cerebro (v27→v28) | ~7.688 tok | ~7.260 tok | **−5,6 %** (−428) |
| Asesor (v15→v16) | ~6.991 tok | ~6.843 tok | **−2,1 %** (−148) |
| Renegociación (v3→v4) | ~1.374 tok | ~1.312 tok | **−4,5 %** (−62) |

Muy por debajo del 15-25 %. Causa: la reorg v19/v4 ya había hecho la
consolidación pesada; lo que quedaba era casi todo regla con carga o guardrail
de grounding, poco podable sin riesgo. El recorte "Moderado" del remanente da
2-6 %, no 15-25 %.

**Gana además (no se ve en el conteo):** en el Cerebro, ~330 tokens de la
verificación de fechas se movieron del bloque variable (no cacheado, el más
caro por llamada) a "Resolución de fechas ambiguas" (prefijo cacheado a
$0.20/M); en Renegociación, todo el prefijo pasa a ser byte-estable. Eso mejora
el costo por llamada fría más de lo que sugiere el −4 % de conteo.

**Para llegar a 15 %+ haría falta "Agresivo"** (fuera de lo aprobado): reescribir
la tabla "Resolución de fechas ambiguas" (~1.600 tok entre los dos prompts,
casi idéntica, pero codifica el fix de la ejec. 4127), colapsar pasos verbosos
del pipeline 2 del Cerebro y el 3 del Asesor, cortar más ejemplos. Ceiling
realista ~12-18 % con retest más pesado. Decisión de Dueño si vale la pena, y
probablemente recién después de ver el consumo real post-palancas 1-3.

## Alcance

**Incluido:**
- Recorte del System Message de los 3 prompts conversacionales por consolidación
  de duplicados y poda de racional embebido: `prompt-cerebro.md` → v28,
  `prompt-asesor-dentista.md` → v16, `prompt-renegociacion-turno.md` → v4.
- En Renegociación, además: alineación liviana a la estructura híbrida (headers
  markdown) y mover el bloque variable al final (habilita el mismo prompt
  caching que ya tienen los otros dos).
- Medición de tokens antes/después.

**Explícitamente fuera de esta etapa:**
- Adoptar la estructura de Gemini (tags XML, "intent routing") — no aporta y
  tiene costo de rewrite (Decisión 1).
- Cambiar reglas de negocio o lógica de pipelines — es recorte, no rediseño.
- Las palancas 1-3 (reasoning, reorder, ventana de memoria) — son del plan padre,
  ya escritas en las copias `.md`, pendientes de pegar en n8n.
- Tocar workflows por MCP — sigue read-only; Dueño pega los prompts en n8n.
- Renumerar pipelines.

## Decisiones (con el porqué)

### 1. No adoptar el blueprint de Gemini — mantener estructura híbrida + markdown
El blueprint propuesto (`<role>` / `<core_directives>` / `<intent_routing>` /
`<action_protocols>` / `<tool_usage>` / `<error_handling>`) es, en lo esencial, la
estructura v19+ actual re-etiquetada con XML. Su sección 4 afirma que "el modelo
solo les prestará atención [a los bloques] si el mapa lo mandó para acá" — eso es
falso: el System Message se manda y se procesa entero en cada turno, no hay carga
selectiva. Además está escrito genérico y no calza con el sistema real (menciona
"DNI del paciente", que no se usa; un solo blueprint para 2 agentes distintos; no
cubre la cascada ni la renegociación).

**Por qué**: adoptarlo sería un rewrite completo de los 3 prompts para llegar a la
misma estructura que ya tienen, sin bajar un token. Markdown se mantiene sobre XML
porque para el modelo objetivo (GPT-5.6) no hay diferencia relevante y el cambio
de sintaxis tiene costo y riesgo. Revisable solo si algún día se migra a Sonnet 5.

### 2. Enfoque "Moderado" (~15-25%), no conservador ni agresivo
Consolidar duplicados exactos/casi-exactos, crispar la "Regla dura" a invariantes
numeradas, podar racional embebido en los pasos, y reducir el bloque `## Contexto`
final a un pointer.

**Por qué**: el conservador (~10-15%, solo bloques idénticos) deja sobre la mesa
la mitad del margen; el agresivo (~25-35%, reescribir Tono y colapsar pasos
verbosos) sube el riesgo de perder un matiz de un guardrail de grounding y obliga
a un retest más pesado. El moderado mantiene paridad 1:1 verificable a mano.

### 3. Recorte por consolidación y poda, nunca por resumen
Cada regla, caso y matiz de la versión previa tiene un destino explícito en la
nueva — se mueve o se referencia, no se comprime perdiendo cobertura.

**Por qué**: mismo método que la reorg v19 (que fue "reorganización pura, cero
pérdida"). Los guardrails de grounding de Cerebro (v20/v21/v25) y Asesor
(v11/v12/v15) se agregaron por bugs reales en producción; un resumen que borre un
"aunque te parezca obvio por el historial" reabre el bug.

### 4. Prefijo byte-estable — no romper el prompt caching de la palanca 3
Ninguna sección se reordena por encima del bloque `## Contexto de esta
conversación`. Los cambios son de contenido dentro de las secciones. El bloque
variable sigue último en los 3 prompts (en Renegociación hay que moverlo — hoy
está arriba de todo).

**Por qué**: la palanca 3 depende de que todo el prefijo anterior al bloque
variable quede idéntico byte a byte entre llamadas para que OpenAI lo cachee a
$0.20/M. Reordenar secciones arriba de ese bloque anularía el beneficio.

### 5. Numeración de pipelines preservada
Cerebro 1-8, Asesor 1-9, Renegociación reglas 1-7.

**Por qué**: el changelog de cada prompt referencia "pipeline 2 paso 3", "regla
4", etc. en decenas de entradas históricas — renumerar rompe esa trazabilidad sin
ninguna ganancia.

### 6. Los 3 prompts, con alcance distinto en Renegociación
Cerebro y Asesor: recorte pleno. Renegociación: alineación liviana + trim de
ejemplos + mover el bloque variable al final.

**Por qué**: Renegociación ya es chico (~1.300 tokens) y está en formato viejo
pre-v19 (prosa "TONO:" / "REGLAS: 1-7"). El margen de recorte real ahí es ~10-15%;
forzar una reestructuración completa a la estructura híbrida (con índice, etc.)
sería más trabajo que ahorro y podría inflarlo. Se lo alinea lo justo para
consistencia y para habilitar el mismo caching.

### 7. Secuenciamiento de la pegada en n8n
Cerebro v28 y Renegociación v4 se pegan junto con las palancas 1-3. Asesor v16
espera a que se construya la infraestructura de v15.

**Por qué**: Asesor v16 arrastra los cambios de v15 (pipeline 3 usa la tool
"Consultar turnos afectados por bloqueo" y las columnas `dias_atencion`), cuya
infra todavía no está en n8n (plan
`today's plan/agenda-dentista-y-preview-afectados.md`). Pegar el prompt antes que
esa infra deja el pipeline 3 llamando a una herramienta inexistente. Cerebro y
Renegociación no dependen de nada.

## Próximos pasos

1. **Renegociación → v4** (`prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`):
   headers markdown, comprimir los ejemplos de la regla 7 (de 4 a 2), mover
   "Quién te escribe / Mensaje actual" al final bajo un bloque `## Contexto de
   esta conversación`. Entrada de changelog v4.
2. **Cerebro → v28** (`prompt de agentes/cerebro/prompt-cerebro.md`):
   - C1: "Regla dura" a 3-4 invariantes numeradas compactas (~430 → ~200 pal.).
   - C2: pipelines 3 y 4, pasos 1-2 — dejar el texto completo en el 3, en el 4
     referenciar "igual que pipeline 3 pasos 1-2".
   - C3: bloque final `## Contexto` — reducir la re-explicación de fechas a un
     pointer a "Resolución de fechas ambiguas" + "Regla dura".
   - C4: sacar racional embebido de los pasos (justificaciones que no son
     instrucción).
   - C5: consolidar la sección "Tono" (la regla de informalidad ortográfica está
     3 veces), conservando los ejemplos concretos de expresiones.
   - Entrada de changelog v28.
3. **Asesor → v16** (`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`):
   - A1: pipelines 5 paso 6 y 6 paso 6 (verbatim) → bloque referenciado único.
   - A2: "respuesta vacía ≠ error" (×3) → sub-regla transversal en "Regla dura" +
     pointer en cada pipeline.
   - A3: "Regla dura" (6 párrafos, ~560 pal.) → invariantes numeradas (~300 pal.).
   - A4: pipelines 4 y 5, pasos 1-3 — mismo tratamiento que C2.
   - A5: pipeline 3 — trim de paso 1 (redundancia con la regla v15) y paso 4, sin
     tocar la lógica de días de atención.
   - A6: sacar racional embebido.
   - Entrada de changelog v16.
4. **Medir tokens** del System Message de los 3, antes/después. Registrar el %
   real acá y en el handoff. (Para número exacto: `pip install tiktoken` o el
   tokenizer de OpenAI.)
5. **Checklist de paridad 1:1** por prompt: tabla `regla/caso viejo → ubicación
   nueva`, revisada a mano. Cero reglas sin destino.
6. **Dueño pega en n8n** (Testing primero): Cerebro v28 + Renegociación v4 junto
   con las palancas 1-3; Asesor v16 cuando esté la infra de v15.
7. Con el retest OK en prod: notas de nodo `AI Agent` de los 3 flujos (si
   documentan el prompt) + `index/`; actualizar memoria
   `feedback_estructura_prompts_hibrida` / `project_reestructuracion_prompt_cerebro`
   con el paso de recorte; regularizar el plan padre a `today's plan/` y archivar
   ambos.

## Verificación

- **Paridad 1:1**: por cada prompt, checklist manual de que las 8/9/7 reglas
  nuevas cubren el contenido de las viejas sin resúmenes ni pérdida de matices
  (mismo método que `reorganizacion-prompt-cerebro.md`).
- **Diff estructural**: el `## Índice` sigue matcheando las secciones; el bloque
  variable sigue último; numeración de pipelines intacta.
- **Conteo de tokens** antes/después del System Message de cada prompt; registrar
  el % real. Objetivo 15-25% (Cerebro/Asesor), 10-15% (Renegociación).
- **Retest en Testing** (Dueño, tras pegar + palancas 1-3), cruzando con
  `n8n_executions`:
  - *Cerebro*: hora puntual pedida en un turno posterior a la consulta → re-llama
    "Consultar disponibilidad"; confirmar con "sí" → no da el turno por agendado
    sin llamar a "Agendar turno" con éxito; "el jueves 26" cuando el 26 no cae
    jueves → ofrece las dos fechas.
  - *Asesor*: dentista sin turnos → responde natural, nunca "error del sistema";
    "Jose" sin tilde → lo encuentra; bloqueo de rango → solo días de atención +
    preview correcto (regresión de v15).
  - *Renegociación*: forzar una renegociación activa → responder como paciente
    aceptando un slot → turno movido, `renegociaciones_activas` a `resuelta`,
    fechas de los mensajes coinciden con las reales.
  - *Regresión camino feliz*: agendar / cancelar / reagendar en Cerebro y Asesor.
- **Consumo**: dejar correr unos días y cruzar en la facturación de OpenAI el
  input cacheado vs. no-cacheado y el ratio frío/caliente (cierra también el
  pendiente de verificación de las palancas 1-3).
- **Sanidad**: `n8n_validate_workflow` sobre `5ap95dap1xBGUVTw`,
  `ATCmt3cnHKezcwZw`, `qaIjHARdOqVI2nIt`: 0 errores. Sin ejecuciones
  `status: error` nuevas tras la pegada.
