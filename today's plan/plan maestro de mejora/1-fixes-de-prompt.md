# Plan maestro de mejora — 1. Fixes de prompt (sin tocar n8n)

## Contexto

`resultados esperados/Comportamiento esperado del bot.md` es la foto del
"debería ser" completo del bot (lado cliente, lado dentista, renegociación,
transversal). Cruzándolo contra los 3 prompts vivos (Cerebro v29, Asesor v16,
Renegociación v4) aparecieron gaps de dos tipos: los que se arreglan solo con
texto de prompt y los que necesitan trabajo en n8n (tools nuevas, workflows,
datos que todavía no existen).

El "plan maestro de mejora" (ver `_LEEME.md` de esta carpeta) separa esos gaps
en 3 documentos, que se trabajan de a uno. **Este es el documento 1**: los fixes
que se resuelven solo con texto de prompt. Quedan **en cola** acá — cada uno se
aplica a la copia `.md` recién cuando se trabaje el área a la que pertenece (ver
decisión 2), no en una tanda ahora.

Disparador concreto: Dueño probó "qué horario atienden los jueves y viernes" y
el bot pidió tratamiento/turno en vez de contestar el horario. **Ese caso
puntual ya está resuelto en el Cerebro v29** (`today's plan/faq-info-general-cerebro.md`),
pendiente de que Dueño lo pegue en n8n — no es parte de este plan, pero es la
precondición para que se note cualquier arreglo posterior.

## Alcance

*(clasifica como "Decisión / diseño": define la estructura del plan maestro y
qué entra en cada documento.)*

**Incluido en el documento 1:** 4 fixes de texto sobre las copias `.md`.

- **A — Asesor, pipeline 1 paso 3**: sumar el tratamiento a cada línea de la
  agenda propia (`- HH:MM - paciente - tratamiento`).
- **B — Cerebro**: pipeline nuevo "9. Consultar mis turnos" para la consulta
  suelta ("¿cuándo tengo turno?"), con la guarda "respuesta vacía ≠ error".
- **C — Renegociación, reglas 2 y 4**: negociación que propone alternativas
  concretas para acortar, no solo "preguntá el día y ofrecé slots".
- **D — Transversal (Cerebro "Tono" + Renegociación "Tono")**: encuadre suave
  "estás orientada a que el turno quede agendado", sin endurecer el mandato
  actual de "cuando tenga sentido, cerrá con una pregunta".

**Explícitamente fuera del documento 1:**

- Todo lo que necesita n8n → documento 2: obra social (comportamiento entero sin
  diseñar); contacto/renegociación al paciente cuando el dentista
  cancela/reagenda/agenda un turno individual; "el bot retoma el control" tras
  la derivación a Chatwoot; horario de atención por-dentista del lado paciente
  (`Calcular slots libres`); FAQ con respuestas pre-redactadas; renegociación
  que "cierra sí o sí" (timeout — ya tiene plan propio `renegociacion-vencida.md`).
- Definir la lista concreta de FAQ → documento 3.
- Pegar los prompts en n8n y el retest (lo hace Dueño).
- El caso "horario por día" del Cerebro (v29, ya resuelto en `faq-info-general-cerebro.md`).
- Renumerar pipelines existentes.

## Decisiones (con el porqué)

### 1. Carpeta contenedora, un documento por parte; el documento 1 es un solo archivo con sección por fix

`today's plan/plan maestro de mejora/` agrupa los 3 documentos hermanos. Dentro
del documento 1, los 4 fixes van como secciones de un mismo archivo, no un
archivo por fix.

**Por qué**: la carpeta evita que estos 3 planes se pierdan entre los archivos
sueltos de `today's plan/` y deja claro que son partes de una misma iniciativa.
Los 4 fixes son cambios chicos del mismo tipo (texto de prompt), se revisan
juntos acá aunque se apliquen por separado; tenerlos en un archivo por fix
infla la navegación sin ganancia.

### 2. Cada fix se aplica cuando se trabaje su área, no en una tanda conjunta

Los 4 fixes quedan **en cola** en este documento. Cada uno se escribe en la
copia `.md` del prompt recién cuando se ataque el problema / área a la que
pertenece (decisión de Dueño en el repaso del 2026-09-07):

| Fix | Se aplica junto con… | Versión resultante |
|---|---|---|
| A (Asesor, agenda + tratamiento) | ✅ APLICADO 2026-09-08 en `prompt-asesor-dentista.md` como quick fix suelto (a pedido de Dueño). Sin pegar en n8n — el pegado viaja con v11-v16, bloqueado por la infra de v15 | Asesor → v17 |
| B (Cerebro, pipeline "Consultar mis turnos") | ✅ APLICADO 2026-09-08 en `prompt-cerebro.md` (a pedido de Dueño). Sin pegar en n8n; se valida en el mismo retest que el arreglo del sub-workflow `Consultar mis turnos` (`today's plan/fix-fechas-dia-semana.md` paso 3 + "Cambio 2" del handoff) | Cerebro → v30 |
| C (Renegociación, reglas 2 y 4) | ✅ hecho con item K — Renegociación v5 (2026-09-08), sin pegar en n8n | Renegociación → v5 |
| D (Cerebro + Renegociación, "Tono") | ✅ Renegociación v5 (2026-09-08); ✅ Cerebro v30 (2026-09-08, frase de encuadre en `## Tono`) | dentro de v30 / v5 |

**Por qué**: Dueño no quiere tocar ninguna copia `.md` hasta estar trabajando
activamente esa área. Así el cambio se prueba en el mismo retest que el trabajo
de fondo, no queda una copia `.md` adelantada de n8n sin validar, y no se
acumula una "pegada de varios cambios sueltos" difícil de testear. Cuando se
aplique cada fix, se pega en n8n en la misma tanda que ya tiene pendiente ese
prompt (Cerebro v27+v28+v29 + palancas 1-3; Renegociación v4 + palancas; Asesor
v15+v16, bloqueado por infra).

**Actualización 2026-09-08:** Dueño pidió aplicar los fixes que quedaban (A, B,
D-Cerebro) a las copias `.md` en esta sesión, sin esperar a abrir el plan del
área de cada uno. Se hizo. El riesgo que evitaba esta decisión ("copia `.md`
adelantada de n8n sin validar") ya estaba materializado igual: las dos copias
arrastran varias versiones pendientes de pegar. El pegado y el retest siguen
yendo por prompt, en su tanda, como dice el párrafo de arriba.

### 3. Fix A: replicar el formato del pipeline 3, no inventar uno

La línea del pipeline 1 paso 3 pasa de `- HH:MM - nombre del paciente` a
`- HH:MM - nombre del paciente - tratamiento`, idéntico al preview del pipeline
3 (Asesor v15).

**Por qué**: `Comportamiento esperado` (lado dentista, punto 1) pide
explícitamente que junto al horario figure el nombre del paciente **y** el
tratamiento. "Consultar agenda propia" ya devuelve el nombre del tratamiento
(no hace falta tocar la tool), y el pipeline 3 ya usa ese formato exacto —
alinear los dos pipelines mantiene el prompt consistente.

### 4. Fix B: pipeline propio "9. Consultar mis turnos", numeración sin renumerar

Se agrega `### 9. Consultar mis turnos` después del pipeline 8, se suma su línea
al `## Índice` y se agrega el disparador en `### 0. Ruteo` ("¿cuándo tengo
turno?" / "¿qué turnos tengo?" → pipeline 9). Pasos: (1) llamar a "Consultar
mis turnos"; (2) si la respuesta viene vacía, decirlo natural — **no es un
error del sistema**; (3) si tiene turnos, contarlos en texto corrido (fecha,
hora, dentista), y si después quiere cambiar/cancelar alguno, seguir con el
pipeline 3 o 4.

**Por qué**: `Comportamiento esperado` (lado cliente, punto 6) lista "consultar
mis turnos" como comportamiento independiente. Hoy la tool existe y está
conectada al Cerebro, pero solo se usa **dentro** de cancelar/reagendar — una
consulta suelta no tiene ruteo. Se numera 9 (no se intercala como "3") porque
el changelog del prompt referencia "pipeline 2 paso 3", "pipeline 4", etc. en
decenas de entradas; renumerar rompe esa trazabilidad.

**Por eso B viaja con el arreglo del sub-workflow**: `Consultar mis turnos`
(`SuvpnwCy2yUryDpF`) todavía **no** calcula `dia_semana` ni tiene la guarda
anti-crash / el envelope explícito `{ sin_turnos, mensaje }` — pendiente en
`today's plan/fix-fechas-dia-semana.md` paso 3 + "Cambio 2" del handoff. Por eso
el paso 3 del pipeline 9 **no nombra el día de la semana** (solo
fecha/hora/dentista) y el paso 2 lleva la guarda de "respuesta vacía ≠ error"
del lado del prompt. La robustez plena (que el caso "sin turnos" nunca llegue
como error) necesita ese arreglo de sub-workflow, así que el fix B se aplica en
esa misma tanda (ver decisión 2).

### 5. Fix C: reforzar la dinámica de negociación, no reescribir las reglas

- **Regla 2**, rama "hora puntual no libre": agregar que el bot pida disculpas,
  avise que esa hora justo no está, y ofrezca en el **mismo mensaje** 2-3
  horarios concretos de `slots` (día y hora) — sin limitarse a "¿qué otro
  horario querés?".
- **Regla 4**: al rechazar opciones, el bot propone alternativas **concretas**
  él mismo (otro día de esa semana, otra franja), alternando entre pedirle una
  preferencia y tirarle opciones propias para cerrar rápido, sin presionar.

**Por qué**: `Comportamiento esperado` (renegociación, punto 2) pide una
negociación de negocio que alterne preferencia del paciente y propuesta propia
para **acortar** el ida y vuelta. El prompt actual ya ofrece slots cuando la
hora pedida no está, pero regla 4 es pasiva ("seguí ofreciendo alternativas")
y no dice que el bot debe proponer, no solo repreguntar. Es un refuerzo de dos
frases, no un rediseño.

### 6. Fix D: encuadre suave, sin endurecer el mandato de cierre

Cerebro "Tono" y Renegociación "Tono": agregar una frase de encuadre — "más
allá de hacer de secretaria, estás orientada a que el turno quede agendado" —
manteniendo el texto actual ("cuando tenga sentido, cerrá con una pregunta
corta…") y las guardas ya existentes de variar la fórmula y no sonar de manual
ni vendedora.

**Por qué**: `Comportamiento esperado` (transversal, punto 1) pide orientación
al cierre, pero endurecer a "siempre terminá con una pregunta" choca con las
reglas de tono que ya evitan el efecto "bot insistente". El encuadre da la
intención sin forzar cada mensaje (decisión de Dueño: opción "suave").

### 7. Sin `-proceso.md` para el documento 1

**Por qué**: el archivo hermano registra qué skill/MCP/archivo se consultó para
cada decisión. Acá la investigación fue leer los 3 prompts + la spec + la
plantilla de planes, todo in-repo y ya citado en cada "Por qué". No hay detalle
externo que separar. Los documentos 2 y 3 sí llevarán `-proceso.md` si su
investigación lo amerita.

## Próximos pasos

*(los pasos 1-3 ya están hechos. Los pasos 4-6 se disparan cuando se trabaje el
área de cada fix — ver la tabla de la decisión 2 —, no ahora.)*

1. ~~Crear `today's plan/plan maestro de mejora/` con `_LEEME.md`.~~ ✅
2. ~~Escribir este archivo (`1-fixes-de-prompt.md`).~~ ✅
3. ~~Agregar la fila de la carpeta al `## Mapa de carpetas` de `AGENTS.md`.~~ ✅
4. **Aplicar cada fix en la copia `.md`** con su entrada de changelog y la
   versión de la tabla de la decisión 2. **Estado: los 4 aplicados (2026-09-08).**
   - **A** — ✅ APLICADO 2026-09-08 en
     `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` → v17:
     pipeline 1 paso 3 pasa a `- HH:MM - nombre del paciente - tratamiento`
     (formato idéntico al preview del pipeline 3). Falta que Dueño lo pegue en
     n8n — viaja con v11-v16, bloqueado por la infra de v15
     (`today's plan/agenda-dentista-y-preview-afectados.md`).
   - **B + D(Cerebro)** — ✅ APLICADO 2026-09-08 en
     `prompt de agentes/cerebro/prompt-cerebro.md` → v30: pipeline nuevo
     `### 9. Consultar mis turnos` (paso 2 con la guarda "respuesta vacía ≠
     error del sistema"; paso 3 sin nombrar el día de la semana) + línea en
     `## Índice` + disparador en `### 0. Ruteo`; frase de encuadre de cierre en
     `## Tono` (la parte de D que toca el Cerebro). Falta que Dueño lo pegue en
     n8n (Testing) junto con v27+v28+v29 + palancas 1-3; el fix B se valida en
     el mismo retest que el arreglo del sub-workflow `Consultar mis turnos`
     (`today's plan/fix-fechas-dia-semana.md` paso 3 + "Cambio 2" del handoff).
   - **C + D** — ✅ APLICADO 2026-09-08 en
     `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`
     → v5: reglas 2 y 4 reforzadas + frase de encuadre en `## Tono` (la parte
     de D que toca este prompt). Falta que Dueño lo pegue en n8n (Testing)
     junto con v4 + palancas 1-3. La parte de D que toca el Cerebro sigue
     pendiente (viaja con B → v30). El paso 3 de `renegociacion-vencida.md`
     (aclarar el plazo de 72 h en la apertura) NO entró: diferido a
     `futuras mejoras/avisar-plazo-de-vencimiento-en-renegociacion.md`
     (Dentech no trabaja con seña).
5. **Checklist de paridad** por cada fix aplicado: ninguna regla/caso previo se
   pierde, el `## Índice` matchea las secciones, numeración de pipelines intacta.
6. Dueño lo pega en n8n (Testing) en la misma tanda pendiente de ese prompt y
   corre el caso de "Verificación" que corresponda.

## Verificación

*(a correr en Testing tras pegar, cruzando con `n8n_executions`)*

- **A** — como dentista, "qué tengo esta semana" → lista agrupada por día, cada
  turno con hora + nombre del paciente + tratamiento. Regresión: el preview del
  pipeline 3 (bloqueo) sigue con su formato.
- **B** — como paciente, "¿cuándo tengo turno?" (sin pedir agendar/cancelar) →
  el bot llama a "Consultar mis turnos" y devuelve la lista en texto corrido;
  paciente sin turnos → responde natural, nunca "error del sistema". Regresión:
  "quiero cancelar mi turno" / "quiero cambiar mi turno" siguen entrando a los
  pipelines 3 y 4 (que también llaman a "Consultar mis turnos" primero).
- **C** — en una renegociación, pedir una hora que no está libre → el bot se
  disculpa y ofrece 2-3 horarios concretos en el mismo mensaje; "ninguno me
  sirve" → propone alternativas concretas (otro día/franja), no repite "¿qué
  día te queda bien?".
- **D** — flujo de agendado en el Cerebro: las respuestas intermedias tienden a
  cerrar con una pregunta que empuja a agendar, sin repetir la misma fórmula ni
  sonar forzada; un cierre de conversación real sigue sin pregunta.
- **Regresión general** — `n8n_validate_workflow` sobre `5ap95dap1xBGUVTw`,
  `ATCmt3cnHKezcwZw`, `qaIjHARdOqVI2nIt` en verde; camino feliz de
  agendar/cancelar/reagendar intacto en Cerebro y Asesor; sin ejecuciones
  `status: error` nuevas.
