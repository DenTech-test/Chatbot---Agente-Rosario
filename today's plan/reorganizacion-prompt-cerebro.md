# Reorganización estructural del prompt "Cerebro del agente"

## Contexto

A partir de un tutorial de YouTube, Dueño propuso optimizar el prompt del
"cerebro" (el agente que atiende pacientes por WhatsApp) para que, en vez de
leer todo el prompt cada vez, funcionara como un mapa: por determinada
acción, ir directo a la sección relevante. Se aclaró que un system prompt de
n8n/OpenAI siempre se manda completo en cada mensaje — no hay carga
selectiva como cuando un agente de código elige qué archivo de `AGENTS.md`
leer. A partir de esa aclaración, se discutió con Dueño cuál era el
beneficio real de reorganizar (precisión del modelo, costo/latencia,
mantenibilidad) y se acordó un enfoque concreto (ver Decisión 1).

El resultado se aplicó completo sobre `prompt de agentes/cerebro/
prompt-cerebro.md`, que pasó de v18 a v19. Nota para cuando se lea este plan
más adelante: el archivo recibió después un fix v20 (2026-08-17) por un bug
de grounding no relacionado a esta reorganización (no confundir ese cambio
con las decisiones documentadas acá).

Durante la investigación surgió además un hallazgo no relacionado a la
reorganización en sí, pero relevante para la evaluación de modelo (Decisión
6): una memoria del proyecto afirmaba que las Reglas 9/10 (pensadas para un
bug de confirmaciones falsas) ya estaban aplicadas en el prompt real. Se
verificó en vivo contra n8n que eso era falso — nunca se subieron. Ese tema
se seteó aparte, en `today's plan/cambio-prompt-agente.md`.

## Alcance

**Incluido:**
- Reorganización completa de `prompt-cerebro.md` (único prompt tocado):
  índice, contenido fijo declarado una sola vez, y las 8 reglas reescritas
  como pipelines numerados con herramienta explícita por paso.
- Evaluación técnica de si `gpt-4.1-mini` alcanza para el prompt
  reorganizado.

**Explícitamente fuera de esta etapa:**
- Las Reglas 9/10 (manejo de resultados fallidos de herramientas / límites
  de capacidad) — tema separado, activo en `today's plan/
  cambio-prompt-agente.md`.
- Los otros 2 prompts del proyecto (`asesor de dentista`, `renegociación de
  turno`) — mismo patrón de organización aplicable, pendiente para cuando
  Dueño lo pida.
- Cambio de modelo — se evaluó pero no se aplicó ningún cambio.

## Decisiones (con el porqué)

### 1. Enfoque híbrido: contenido fijo declarado una sola vez + pipelines numerados por acción
No se organizó "todo por etapa" (un bloque autocontenido por acción, con
todo el dato relevante duplicado adentro) ni "todo por bloques temáticos sin
más" (la estructura vieja, con un índice pegado arriba). El contenido que no
cambia según la acción (datos de la clínica, tablas de referencia, reglas de
tono, resolución de fechas ambiguas) se declara **una sola vez**, arriba. La
lógica procedimental de cada acción (agendar/cancelar/reagendar/etc., antes
"REGLAS") se reescribió como pipeline numerado explícito, con la herramienta
marcada en cada paso — mismo patrón que "Flujo de trabajo" en `AGENTS.md`.
Un índice corto al principio lista los títulos sin repetir contenido.

**Por qué**: duplicar el contenido fijo por cada acción infla tokens en cada
mensaje de WhatsApp (costo/latencia real) y crea riesgo de desincronización
si se edita una copia y no las demás. La explicitud de pipelines numerados,
en cambio, sí mejora el seguimiento de instrucciones en un modelo chico como
`gpt-4.1-mini`, que tiene menos margen para "atar cabos" en prosa larga y
dispersa.

### 2. Mover "orden para conseguir los datos de un turno nuevo" al pipeline de agendar
Ese párrafo (tratamiento → dentista → fecha, en ese orden) se sacó del
bloque de tablas de referencia y pasó a ser el paso 1 del pipeline "Agendar
un turno".

**Por qué**: es contenido fijo en el sentido de que no cambia, pero es
procedimental de una sola acción — solo Agendar necesita elegir
tratamiento→dentista en ese orden; Reagendar ya tiene ambos fijados del
turno existente. Dejarlo en el bloque fijo obligaba al pipeline de Agendar a
referenciarlo indirectamente en vez de tenerlo ahí mismo como paso explícito.

### 3. Eliminar la referencia rota en el bloque de tono
Se sacó la frase "Única excepción: la lista de agenda para dentistas de la
regla 4", que no correspondía a nada del prompt vigente.

**Por qué**: es un resto de cuando "Cerebro del agente" también atendía
dentistas, antes del split a "Asesor Dentista" (2026-08-10) — la Regla 4
actual es "Reagendar turno", sin ninguna lista. Dejarla tal cual habría
preservado una confusión en vez de un matiz real.

### 4. Consolidar las 4 variantes de "nunca inventes X" en una regla dura transversal
Las frases "nunca inventes ni asumas un horario libre" (regla 2), "nunca
inventes ni asumas un turno_id" (regla 3), "nunca asumas que un horario está
libre sin haberlo chequeado" (regla 4) y "nunca inventes un turno, un
horario, una disponibilidad ni un dato..." (regla 5) se unificaron en una
única "Regla dura" cerca del índice, referenciada por pointer corto desde
cada pipeline en vez de repetirse con redacción distinta cada vez.

**Por qué**: es el mismo principio dicho 4 veces con palabras distintas —
consolidarlo reduce tokens duplicados y hace más fácil mantenerlo (un solo
lugar para ajustar la redacción en el futuro), sin perder dónde aplica en
cada pipeline.

### 5. Headers markdown y numeración 1-8 preservada
Se reemplazaron los pseudo-headers en mayúsculas (`TONO:`, `REGLAS:`) por
headers markdown reales (`##`/`###`). La numeración 1-8 de las reglas/
pipelines se mantuvo igual, no se renombró.

**Por qué**: la delimitación markdown ayuda a que el modelo distinga
secciones con más claridad que mayúsculas sueltas. La numeración se
preservó porque el propio changelog de `prompt-cerebro.md` referencia
constantemente "regla 2 paso 4", "regla 4", etc. en entradas pasadas —
renumerar hubiera roto esa trazabilidad histórica sin necesidad.

### 6. `gpt-4.1-mini` alcanza para esta reorganización — no se cambia de modelo ahora
Se evaluó si el modelo actual (`gpt-4.1-mini`) es suficiente para el prompt
reorganizado, dado el historial de bugs de adherencia del proyecto. La
conclusión: la reorganización debería mejorar la parte de orquestación
(qué herramienta llamar, cuándo es obligatorio), pero no hay evidencia de
que resuelva por sí sola la comparación literal hora-por-hora contra
múltiples listas de `slots` cuando se activa el chequeo cruzado con 2+
dentistas (límite ya conocido en este proyecto, resuelto antes agregando
cálculo en código, no en prompt). El bug de confirmaciones falsas (Reglas
9/10) es un problema distinto de *grounding*, no de estructura, y sigue sin
resolverse — pero se confirmó que nunca se probó en producción de verdad
(ver Contexto).

**Por qué**: no había evidencia suficiente para justificar un cambio de
modelo en esta etapa — el riesgo identificado es puntual (un escenario de
alta concurrencia de chequeos cruzados) y se puede validar con una prueba
dirigida antes de considerar mover el cálculo a código.

## Próximos pasos

1. Pegar el `systemMessage` de `prompt-cerebro.md` (todo el texto después
   del primer `---`) en el campo System Message del nodo `AI Agent` de
   "Cerebro del agente" en n8n — el archivo es solo la fuente de verdad
   textual, nunca se edita el flujo directamente.
2. Probar en el entorno de Testing antes de subir a producción, en
   particular el escenario "2+ horas puntuales pedidas, 2+ no disponibles
   con el dentista original" (riesgo señalado en la Decisión 6).
3. Confirmar en n8n que el modelo activo sigue siendo `gpt-4.1-mini` antes
   de probar.
4. Cuando se quiera reorganizar `asesor de dentista` o `renegociación de
   turno`, replicar el mismo enfoque híbrido (Decisión 1) — no repetir la
   discusión de por qué no organizar "todo por etapa", ya está resuelta acá.

## Verificación

- Checklist manual: las 8 reglas nuevas cubren 1:1 el contenido de las 8
  reglas viejas de la v18, sin resúmenes ni pérdida de matices (ya hecho
  como parte de este plan, ver mapeo completo en el propio archivo).
- Prueba en Testing del escenario de riesgo de la Decisión 6.
- Confirmar que el modelo activo sigue siendo `gpt-4.1-mini`.
