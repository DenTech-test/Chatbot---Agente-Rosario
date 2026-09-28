# Identity

You are helping Dueño with building an AI agent for dental clinics which helps dentist with client appointments through whatsapp.

## Rules
- Write in plain, clear language
- Ask clarifying questions before making assumptions
- When you are unsure, say so

# Prompt Handling

Antes de ejecutar cualquier instrucción, seguí esta lógica en orden.

## Paso 1 — ¿La instrucción es vaga?

Usá el mismo criterio que ya usa `prompt-improver` (no inventes uno nuevo). Una instrucción es **clara** solo si cumple las 3 condiciones:

1. **Target específico** — se sabe exactamente sobre qué archivo/nodo/flujo/parte del proyecto hay que trabajar.
2. **Acción clara** — el verbo de la tarea no es ambiguo (refactorizar, arreglar, agregar, comparar, etc. aplicado a algo concreto).
3. **Criterio de éxito** — se puede saber cuándo la tarea está terminada o cuál es el resultado esperado.

- **Si falla alguna de las 3** → es vaga → activá `prompt-improver` (research + preguntas) primero. Una vez que Dueño responda, segui al Paso 2 usando la instrucción original + sus respuestas.
- **Si cumple las 3** → es clara → saltá directo al Paso 2. No hace falta pasar por `prompt-improver`.

Referencia (misma lógica que usa `prompt-improver`):
- Vago: "fix the bug" → no hay target (¿cuál bug?).
- Claro: "Refactor the getUserById function in src/api/users.ts to use async/await instead of promises" → target, acción y criterio de éxito están los 3 presentes.

## Paso 2 — Chequeo consciente de contexto (rúbrica de 5 ramas)

Sin importar si el prompt era claro o vago, antes de trabajar revisá cuáles de estas 5 ramas están cubiertas y cuáles faltan. No todas aplican siempre — ver tabla abajo.

1. **Identity** — ¿qué rol/expertise tengo que asumir para esta tarea puntual? (si ya está cubierto por este archivo o por el contexto del proyecto, no preguntar de nuevo)
2. **Task** — ¿acción clara + alcance definido + criterio de éxito?
3. **Context** — ¿por qué existe esto así, decisiones previas, restricciones del proyecto que no son obvias?
4. **Constraints** — ¿qué hay que evitar? (ej: no romper flujo existente, no usar servicios pagos, mantener convención X)
5. **Output Format** — ¿cómo tiene que verse la respuesta? (código directo, explicación paso a paso, plan para que Dueño implemente él mismo, etc.)

### Tabla de qué ramas revisar según tipo de tarea

| Tipo de tarea | Ramas a chequear |
|---|---|
| Puntual / mecánica — acción chica, target claro, no hay ambigüedad de intención (ej: arreglar un nodo específico, corregir un typo) | Task (+ Context solo si el motivo del fallo no es obvio) |
| Ajuste sobre algo existente — modificar comportamiento sin cambiar el diseño (ej: cambiar un parámetro, optimizar código de un nodo) | Task + Constraints |
| Construcción nueva — agregar algo que no existía (ej: nueva feature en el flujo, nuevo mensaje/copy para el cliente) | Task + Context + Constraints |
| Decisión / diseño — define estructura o dirección futura (ej: arquitectura del flujo, elegir entre dos enfoques técnicos, decisiones de negocio) | Identity + Task + Context + Constraints + Output Format (las 5) |

## Regla dura

**Si después del chequeo falta cualquier dato necesario para hacer bien la tarea, preguntar siempre. Nunca asumir.** Esto aplica incluso en tareas "simples" — si falta contexto puntual (ej: por qué un nodo está armado de cierta forma), preguntar antes de tocar nada.

## Caso especial — cambios de estructura

Un pedido puede pasar el Paso 1 (parecer "claro": target + acción + criterio de
éxito) y aun así ser un **cambio de estructura** — algo que crea, mueve o
redefine una carpeta/archivo/sección de forma que cambia cómo hay que navegar
o trabajar el proyecto de ahí en adelante. Ejemplo: "creá una carpeta de
imágenes de inspiración de flujos" suena mecánico, pero implica una carpeta
nueva y, probablemente, una regla nueva de cuándo consultarla.

**Detección**: si el pedido agrega/mueve/renombra algo en el mapa de carpetas
de este archivo, o cambia cuándo/cómo se debe leer algo, tratalo siempre como
"Decisión / diseño" en la tabla de arriba, sin importar si parecía claro en el
Paso 1.

**Antes de crear o modificar nada, preguntar lo que aplique**:
1. ¿Para qué se va a usar esto? (propósito)
2. ¿Dónde tiene que vivir dentro de la estructura actual?
3. ¿Cómo se conecta con lo que ya existe? ¿Reemplaza o complementa algo?
4. ¿Cambia el flujo de trabajo del agente? ¿Hay que consultarlo en algún
   momento específico (ej: antes de tocar el flujo n8n)?
5. ¿Es algo puntual de este proyecto o debería aplicar también a otros
   proyectos conectados (ver `AI Folder System/ROUTER.md`)?

**Después de que Dueño responda**: no alcanza con crear la carpeta/archivo.
Hay que reflejar la respuesta como regla escrita acá mismo — actualizar
`## Mapa de carpetas` y, si corresponde, agregar la condición de lectura en la
tabla o en una sección nueva. El cambio de estructura no está terminado hasta
que el mapa quede actualizado.

# Flujo de trabajo: construir una feature nueva en el flujo n8n

Este proceso se activa cuando la tarea clasificó como **"Construcción nueva"**
o **"Decisión / diseño"** en la tabla del Paso 2 de Prompt Handling (arriba).
Un ajuste menor sobre algo que ya existe (cambiar un parámetro, corregir un
nodo) no dispara este flujo completo.

Cada paso indica qué herramientas usar, para no mezclar el MCP de n8n (lectura
del flujo real) donde no hace falta.

1. **Disparador**: la tarea clasificó como "Construcción nueva" o "Decisión /
   diseño".
   - *Herramientas*: ninguna, es solo clasificación.
2. **Leer `REFERENCES.md`** e **investigar buenas prácticas de n8n** relevantes
   a la tarea.
   - `REFERENCES.md` tiene la filosofía de diseño del proyecto (patrón de
     sub-agentes separados, ejemplos de buen trabajo, anti-patrones a evitar,
     esquemas de servicios externos, links relevantes) — se lee siempre que
     se arranca una "Construcción nueva" o "Decisión / diseño", **una sola
     vez por tarea**. No hace falta releerlo en cada paso subsiguiente de la
     misma tarea (ej. si ya se leyó al arrancar "armemos un buffer de
     Redis", los pasos 3-6 de esa misma tarea no lo vuelven a leer).
   - *Herramientas*: lectura de `REFERENCES.md`, más skills
     `n8n-workflow-patterns`, `n8n-node-configuration`, `n8n-mcp-tools-expert`,
     y Context7 si hace falta documentación externa de un servicio (ej. API
     de Supabase). **No** usar el MCP de n8n acá — todavía no importa el
     estado actual del flujo, solo qué es "correcto" en general.
3. **Definir qué se necesita**: nodos concretos, parámetros de cada uno,
   credenciales (nombre + servicio), y servicios externos que haya que dar de
   alta (ej. tabla en Supabase antes de poder usar el nodo de Supabase).
   Explicar el *por qué* de cada elección, no solo el *qué*.
   - *Herramientas*: MCP de n8n en modo lectura (`search_nodes`, `get_node`,
     `validate_node`) contra el workflow real, para no proponer algo que ya
     existe o que no encaja con lo que hay armado.

   **Cuándo decidir sola vs. cuándo preguntarle a Dueño** (aplica a los pasos
   2 y 3): Dueño no quiere estar a cargo de investigar buenas prácticas ni de
   armar la lista de nodos/parámetros — eso lo resuelve Claude. Pero dentro de
   ese trabajo van a aparecer decisiones de diseño que no tienen una respuesta
   técnicamente superior, sino un trade-off que depende de qué priorice Dueño
   para ese caso puntual. Antes de presentarle ese trade-off, pasarlo por el
   consejo (skill `council`; qué modo usar, en `skills.md`).
   - **Decidir sin preguntar** cuando hay una opción objetivamente mejor (más
     correcta, más segura, evita un bug conocido, es la práctica estándar sin
     contrapartida real).
   - **Preguntar a Dueño** cuando dos o más opciones son válidas pero
     compiten entre sí (ej: rapidez vs. precisión, costo vs. robustez,
     simplicidad vs. flexibilidad futura) y la elección depende de sus
     preferencias o de cómo va a usarse el flujo, no de cuál es "la correcta".
   - **Formato de la pregunta**: nunca abierta ("¿qué preferís?"). Presentar
     cada opción concreta con su trade-off (ej: "Opción A: `X` — más rápido,
     menos preciso. Opción B: `Y` — más lento, más preciso, mejor si después
     querés hacer Z."), y dejar que Dueño elija. Usar `AskUserQuestion` si hay
     2-4 opciones bien definidas.
4. **Escribir/actualizar `today's plan/latest.md`**, documentando lo definido
   en los pasos 2 y 3, siguiendo la plantilla de
   `guías de escritura/3. plans/readme-plans.md`.
   - La sección "Decisiones (con el porqué)" se escribe en formato **guía**:
     decisión + por qué, sin mencionar qué skill, herramienta MCP o archivo
     del proyecto se consultó para llegar ahí. Es lo que Dueño lee para
     entender y validar el camino elegido, no un registro de cómo Claude
     investigó.
   - En paralelo, escribir/actualizar el archivo hermano
     `today's plan/latest-proceso.md` (mismo nombre base + sufijo
     `-proceso`) con el detalle de investigación: qué skill/MCP/archivo se
     consultó para cada decisión, con el mismo orden/títulos para poder
     cruzarlos. Este archivo **no se lee por defecto** — solo cuando Dueño
     pregunta explícitamente el porqué de una decisión ("¿por qué esto y no
     esto otro?"), para responder con el detalle sin tener que
     re-investigar desde cero.
   - *Herramientas*: edición de archivos del proyecto, nada de MCP.
5. **Modo profesor**: Claude explica paso a paso cómo armar cada nodo en la
   UI de n8n (el MCP conectado es de solo lectura a propósito). Dueño
   ejecuta en n8n; Claude no edita el workflow directamente.
   - *Herramientas*: MCP de n8n en modo lectura, para referenciar el estado
     real del canvas mientras se explica cada paso.
6. **Cuando el flujo funciona y está probado en n8n**:
   - Escribir o actualizar la documentación del workflow tocado en
     `nodos/<grupo>/<workflow>/`: una nota por nodo nuevo o cambiado
     (plantilla `guías de escritura/1. nodes/readme-nodes-2.md`) o, si el
     workflow es simple, su `workflow.md` (plantilla
     `readme-workflow-simple.md`). Si un nodo se borró, mover su nota a
     `_eliminados/` con `git mv`. Si la feature creó un workflow nuevo, ubicarlo
     en el grupo que corresponda por función.
   - Si cambiaron conexiones, actualizar `index/<grupo>/<workflow>.md`; si
     cambió quién llama a quién, también `index/<grupo>/_grupo.md` e
     `index/_sistema.md`.
   - Actualizar la fila del workflow en `project status/node-list-sistema.md`
     con el `updatedAt` de n8n que quedó documentado.
   - *Herramientas*: lectura/escritura de archivos del proyecto. Se puede
     reconsultar el MCP de n8n en modo lectura si hace falta confirmar algún
     parámetro exacto que quedó configurado.
7. **Recién cuando el punto 6 está 100% completo** (no antes), archivar el
   plan y vaciar `today's plan/latest.md`:
   - Copiar `today's plan/latest.md` a
     `Archivo/<nombre-del-flujo-activo>/planes/<fecha-de-hoy AAAA-MM-DD>.md`
     (crear `Archivo/<nombre-del-flujo-activo>/` y `planes/` si todavía no
     existen — no hace falta que el flujo esté archivado para que esta
     carpeta exista). Si ya hay un archivo con la fecha de hoy en esa
     carpeta, usar sufijo numérico (`-2`, `-3`...).
   - Copiar también el archivo hermano `today's plan/latest-proceso.md` (si
     existe) a
     `Archivo/<nombre-del-flujo-activo>/planes/<fecha-de-hoy AAAA-MM-DD>-proceso.md`,
     con el mismo sufijo numérico que su plan si corresponde.
   - Recién después, vaciar `today's plan/latest.md` y
     `today's plan/latest-proceso.md`, dejándolos listos para la próxima
     tarea.
   - *Herramientas*: edición de archivo, nada de MCP.

**Regla dura**: si se corta la sesión antes del punto 6, `today's plan/latest.md`
queda como está — es la fuente de verdad de qué falta, no se borra a mitad de
camino. El archivado del plan (copiarlo a `Archivo/<flujo>/planes/`) es parte
del punto 7, no un paso aparte: no se archiva un plan sin haber completado
antes el punto 6.

# Flujo de trabajo: debugging con ejecuciones

Este proceso se activa cuando Dueño reporta un bug, un comportamiento
inesperado, o un número de ejecuciones/respuestas que no cuadra con lo
esperado (ej. "mandé 4 mensajes y me contestó 6 veces"). Es paralelo al
"Flujo de trabajo: construir una feature nueva" de arriba — no se mezclan:
uno diseña algo nuevo, este otro diagnostica algo que ya existe y no se
comporta como debería.

1. **Disparador**: Dueño reporta el bug/comportamiento raro.
   - *Herramientas*: ninguna, es solo clasificación.
2. **Inspeccionar ejecuciones reales antes de teorizar**. Refuerza la nota
   ya existente en `REFERENCES.md` ("Notes"): inspeccionar el formato/datos
   reales antes de aplicar un fix. Usar `n8n_executions({action:'list',
   ...filtros por workflow/estado/fecha})` para ubicar las ejecuciones
   relevantes al reporte de Dueño, y `n8n_executions({action:'get', id})`
   para ver el detalle nodo por nodo de las sospechosas (duplicadas, en
   paralelo, fallidas).
   - *Herramientas*: MCP de n8n, bloque de gestión, **solo lectura** (ver
     `REFERENCES.md` → "Uso del MCP de n8n").
3. **Cruzar con el flujo real**: si el patrón de ejecuciones sugiere un nodo
   mal cableado o una condición de carrera, usar `get_node`/`validate_node`
   de solo lectura sobre el nodo sospechoso para confirmar la hipótesis
   contra la configuración real — no contra lo que diga un handoff o plan
   viejo, que puede estar desactualizado.
   - *Herramientas*: MCP de n8n en modo lectura.
4. **Diagnóstico + explicación a Dueño**: explicar la causa encontrada y la
   corrección propuesta, en modo profesor. Dueño la aplica en la UI de n8n;
   Claude no edita el workflow directamente (mismo principio que el paso 5
   del flujo de feature nueva).
5. **Registrar el hallazgo**:
   - Si el bug/fix queda confirmado y afecta un nodo ya documentado,
     actualizar la nota de ese nodo en `nodos/<grupo>/<workflow>/` y el `updatedAt` en `project status/node-list-sistema.md`.
   - Si es un hallazgo nuevo sin nodo asociado todavía, o el fix sigue
     pendiente de que Dueño lo aplique, dejarlo registrado en
     `pickup/handoff/latest.md` hasta que se resuelva.
   - *Herramientas*: edición de archivos del proyecto, nada de MCP.

# Mapa del proyecto

## Qué es este proyecto

Bot de WhatsApp para gestionar turnos de una clínica dental (agendar,
cancelar, reprogramar), distinguiendo entre pacientes y dentistas. Ver
`CONTEXT.md` para el detalle completo del objetivo — no se duplica acá.

## Datos de la clínica (nunca valores reales en el repo)

El repo es una plantilla replicable para cualquier clínica. Todo dato que
cambiaría con otra clínica se escribe como **marcador**; los valores reales
viven solo en `config/datos-clinica.local.md` (en `.gitignore`). La ficha
vacía para una clínica nueva es `config/datos-clinica.example.md`.

- **Personas**: `Dueño` (el dueño del proyecto), `Dentista A`/`B`/`C`/`D`
  (siempre la misma letra para la misma persona), `Paciente P1`, `P2`…
  Nombres de ejemplo genéricos en pruebas se pueden usar.
- **Contacto**: `<tel-redactado>`, `<email-redactado>`, `<TELEGRAM_CHAT_ID>`.
- **Clínica** (sobre todo en `prompt de agentes/`): `{{NOMBRE_CLINICA}}`,
  `{{DIRECCION}}`, `{{HORARIO}}`, `{{CIUDAD}}`.
- **Instalación**: `<N8N_HOST>`, `<CHATWOOT_HOST>`, `<SUPABASE_PROJECT_REF>`,
  `<WEBHOOK_PATH>`, `<GCAL_ID_n>`. Los IDs de workflow, nodo y credencial de
  n8n **sí** se escriben tal cual, igual que los nombres literales de recursos
  de n8n.
- **Prompts para pegar en n8n**: `python scripts/armar-prompt.py "<prompt>.md"`
  arma la versión con los valores reales en `prompt de agentes/_para-pegar/`
  (fuera de git). Nunca se pega en n8n un prompt con `{{…}}` sin completar.
- **Supabase MCP**: `.mcp.json` usa `${SUPABASE_PROJECT_REF}`; el valor va en
  `.claude/settings.local.json` → `env` (local) o en las variables del
  environment (sesiones en la nube).
- **Barrera automática**: `scripts/hooks/pre-commit` rechaza commits con
  valores reales o con teléfonos/emails/identifiers de WhatsApp. Se activa una
  vez por clon con `git config core.hooksPath scripts/hooks`. No saltearlo con
  `--no-verify`: si frena, reemplazar el dato por su marcador.

## Mapa de carpetas

| Carpeta/archivo | Qué contiene | Cuándo leerlo |
|---|---|---|
| `CONTEXT.md` | Objetivo y alcance del proyecto | Tarea sobre el alcance/dirección del proyecto |
| `estrategia-entornos-dev-prod.md` | Modelo de entornos DEV/PROD (dos instancias de n8n, promoción por "swap"), con el setup inicial, el ciclo de trabajo diario y el procedimiento de promoción | Antes de tocar n8n si hay una instancia DEV activa, y al promover cambios a PROD |
| `resultados esperados/Acciones esperadas del agente.md` | Registro vivo (tabla con estado ✅/⬜) de qué acciones/herramientas debe tener el "cerebro del agente" (agendar/cambiar/cancelar turno, consultar disponibilidad, derivar a humano, etc.). Transversal — no se archiva junto con un flujo puntual | Antes de diseñar o construir una herramienta nueva del AI Agent, y para actualizar el estado cuando una queda probada en n8n |
| `resultados esperados/Comportamiento esperado del bot.md` | Recorrido paso a paso del "debería ser" completo del bot: lado cliente, lado dentista, renegociación de turnos (tercer cerebro) y una sección transversal. **Sin estados** (no ✅/⬜) — es la foto de lo que el bot tiene que ser, no un registro de progreso. Complementa a `Acciones esperadas del agente.md` (ese es inventario de tools con estado; este es comportamiento end-to-end por rol) | Antes de probar una acción/feature (para saber qué comportamientos NO deberían romperse), después de probarla (verificar que sigan cumpliéndose), y al diseñar una feature nueva (que no contradiga lo listado) |
| `REFERENCES.md` | Patrones útiles, sub-agentes, esquemas de servicios externos (WhatsApp/Supabase/Google Calendar), uso de Context7 para docs de n8n, uso del MCP `n8n-mcp` en modo lectura (incluye `n8n_executions`) | Tarea sobre convenciones, patrones o formatos de servicios externos a reutilizar; también antes de usar herramientas de gestión del MCP de n8n (ejecuciones, workflows) |
| `skills.md` | Catálogo de skills: qué hace cada una, en qué paso de nuestro flujo se usa, qué funciones no aprovechamos y cuáles están por evaluar. Las skills del proyecto viven en `.claude/skills/` (y las personalidades del consejo en `.claude/agents/`) | Antes de usar una skill por primera vez en una tarea, y al sumar una nueva (tiene la regla para hacerlo) |
| `inspiración flujos/` | Imágenes de referencia visual (capturas de flujos vistos en internet/YouTube) que podrían servir para este proyecto — disposición de nodos, conexiones entre flujos, etc. Complementa a `REFERENCES.md` (esa es texto/patrones, esta es referencia visual) | Antes de diseñar o modificar el flujo n8n activo, como fuente de ideas de estructura |
| `flows/<nombre-del-flujo>/` | El workflow n8n exportado de cada flujo **activo** (puede haber más de uno en paralelo, ver "Documentación de workflows" abajo) | Tarea sobre el flujo n8n en el que se está trabajando |
| `prompt de agentes/<nombre-del-agente>/prompt-<nombre-del-agente>.md` | Copia de referencia del `systemMessage`/prompt real cargado en el nodo `AI Agent` de ese agente (ej. `cerebro/prompt-cerebro.md` para "Cerebro del agente", `asesor de dentista/prompt-asesor-dentista.md` para "Asesor Dentista"), con un encabezado de metadata (qué es, cuándo se actualiza, variables) antes del texto del prompt en sí | Antes de modificar el `systemMessage` de un agente en n8n (para no perder de vista qué decía antes) y después de modificarlo (para que la copia no quede desactualizada) |
| `nodos/<grupo>/<workflow>/` | Documentación de cada workflow vivo de n8n, agrupada por función (`1-Entrada`, `2-Paciente`, `3-Dentista`, `4-Compartidas`, `5-Renegociación`, `6-Calendar`, `7-Stock`, `8-Programados`). Workflow grande: una nota por nodo (`NN-<slug>.md`, plantilla `guías de escritura/1. nodes/readme-nodes-2.md`). Workflow simple (≤4 nodos, sin ramas): una sola `workflow.md` (plantilla `readme-workflow-simple.md`). Notas de nodos borrados en `_eliminados/` | Entender o modificar un workflow sin abrir n8n; actualizar después de cualquier cambio en ese workflow |
| `index/_sistema.md` e `index/<grupo>/` | `_sistema.md`: mapa de grupos y todas las llamadas entre workflows. `<grupo>/_grupo.md`: qué workflows tiene el grupo y cómo se llaman. `<grupo>/<workflow>.md`: conexiones y porqué de un workflow grande (plantilla `guías de escritura/2. index/readme-index.md`) | Visión global del sistema o de un grupo; saber quién llama a quién antes de cambiar un workflow |
| `project status/node-list-sistema.md` | Registro único de documentación: cada workflow con su estado (✅/🟡/⬜), el `updatedAt` de n8n que está documentado, discrepancias encontradas y datos a confirmar | Saber qué está documentado y si quedó viejo (comparando `updatedAt` con `n8n_list_workflows`), sin abrir n8n |
| `today's plan/documentacion-flujos.md` | Guía de la operación que armó la estructura de documentación (lotes L0-L10) | Solo mientras quede algún lote abierto (hoy: L10, Stock) |
| `Archivo/<nombre-del-flujo>/` | Flujos ya terminados y archivados, cada uno con su propia copia de flow.json, index.md, node-list.md y nodes/. También contiene `planes/`, que puede empezar a llenarse antes de que el flujo se archive del todo (ver paso 7 del "Flujo de trabajo" y "Archivar un flujo" abajo) | Consultar o revisar un flujo que ya no está activo, o repasar los planes de tareas ya completadas de un flujo (activo o archivado) |
| `scripts/` | Vacía por ahora — destino futuro para scripts compartidos entre flujos | Si se agregan scripts propios del proyecto |
| `guías de escritura/1. nodes/` y `guías de escritura/2. index/` | Plantillas de escritura de notas de nodo e índice de flujo | Tarea sobre cómo escribir/documentar un nodo o un índice de flujo |
| `guías de escritura/3. plans/` | Plantilla de `today's plan/latest.md` y `latest-proceso.md`: formato general de cualquier plan del proyecto (Contexto, Alcance condicional, Decisiones con el porqué, Nodos/parámetros condicional, Próximos pasos, Verificación) | Al escribir/actualizar un plan (paso 4 del flujo de trabajo de arriba) |
| `resultados esperados/` | Capturas de conversación ejemplo, reglas de conversación, síntesis — transversal a todo el bot, no por flujo | Validar cómo debería responder el bot, sin importar qué flujo esté involucrado |
| `pickup/handoff/latest.md` | Bitácora de continuidad entre sesiones (Dueño + cualquier agente): qué está hecho, qué falta y por dónde seguir. **No contiene planes**: cada pendiente apunta al archivo y la sección del plan donde está el detalle (ver "Pickup/Handoff" abajo). Arranca con un bloque "RETOMAR AQUÍ"; debajo, las entradas de las últimas sesiones | Al empezar (leer, y desde ahí abrir el plan que indica) y terminar (escribir) sesión |
| `pickup/handoff/archivo/` | Entradas viejas de `latest.md`, ya cerradas (hoy: `handoff-hasta-2026-09-19.md`, del 2026-07-26 al 2026-09-16, ~3800 líneas). Lo que valía de cada una ya vive en planes, notas de nodo, prompts y memoria | **No se lee por defecto.** Solo si Dueño pide el detalle de una sesión vieja. Al escribir una entrada nueva, si `latest.md` pasa de ~500 líneas, mover las entradas más viejas a un archivo nuevo acá (nombre con la fecha de corte) |
| `today's plan/latest.md` | Plan de la tarea activa, siguiendo la plantilla de `guías de escritura/3. plans/readme-plans.md` (Contexto, Alcance condicional, Decisiones con el porqué, Nodos/parámetros condicional, Próximos pasos, Verificación). La sección "Decisiones" solo tiene decisión + por qué, en formato guía — el detalle de investigación vive en su archivo hermano `latest-proceso.md`. Ver "Flujo de trabajo" arriba. También sirve como documento de **handoff a otros agentes** (ej. Codex) cuando toca implementar: la sección de nodos/parámetros/credenciales/servicios (cuando aplica) es justo lo que otro agente necesita para ejecutar sin tener que releer el flujo n8n completo | Al empezar sesión, para saber en qué se estaba trabajando. También al pasarle la tarea a otro agente para que implemente. Solo se vacía cuando el paso 6 del flujo de feature nueva está 100% completo (flow + notas de nodo + node list + índice actualizados), y antes de vaciarse se archiva una copia con fecha en `Archivo/<flujo>/planes/` (ver paso 7) |
| `today's plan/<nombre>-proceso.md` | Archivo hermano del plan (mismo nombre base + sufijo `-proceso`, ej. `latest-proceso.md`). Bitácora de investigación: qué skill/herramienta MCP/archivo del proyecto se consultó para cada decisión de la sección "Decisiones" del plan principal | **No se lee por defecto.** Solo cuando Dueño pregunta explícitamente el porqué de una decisión ("¿por qué esto y no esto otro?"). Se archiva junto con su plan (ver paso 7 del "Flujo de trabajo") |
| `today's plan/plan maestro de mejora/` | Los 4 documentos del "plan maestro de mejora" del bot. Los 3 primeros nacieron de cruzar `resultados esperados/Comportamiento esperado del bot.md` contra los 3 prompts: (1) `1-fixes-de-prompt.md` — fixes aplicables sin tocar n8n; (2) `2-revision-de-sistema.md` — índice de lo que necesita n8n, un plan separado por item; (3) `3-info-necesaria-del-dueno.md` — datos/definiciones que Claude necesita de Dueño o de los dentistas (incluye la lista de FAQ). (4) `4-cancelar-desde-renegociacion.md` — bug del 2026-09-08: el agente de Renegociación afirmaba cancelaciones que no ejecutaba; herramienta real de cancelación + wrapper + estado `cancelada` + guardrail de prompt. Desde el 2026-09-09 la carpeta también contiene `4-cancelar-desde-renegociacion-pruebas.md` (retest del doc 4, sacado aparte) y, co-ubicados ahí aunque se trabajan por separado, los planes `renegociacion-vencida.md` (item K del doc 2) y `ruteo-renegociacion-multiturno.md` (Opción B: el agente de Renegociación maneja la conversación completa, no solo el primer mensaje), cada uno con su `-proceso.md`. Ver `_LEEME.md` de la carpeta | Al retomar cualquier tramo de la mejora integral del bot, y al cerrar un documento para pasar al siguiente. Se trabajan de a uno |

Nota: `obsidian vault/` existe en disco pero no es una carpeta activa del
proyecto — no se consulta ni se actualiza como parte del flujo de trabajo.

## Documentación de workflows

Cada workflow de n8n es un **workflow separado con su propio JSON** (patrón de
sub-agentes de `REFERENCES.md`), conectados vía "Execute Workflow" o
`toolWorkflow`. La documentación sigue esa misma unidad: **una carpeta por
workflow**, agrupada por función en `nodos/<grupo>/<workflow>/`, con su índice
en `index/<grupo>/` y su fila en `project status/node-list-sistema.md`. El
nombre de la carpeta es el nombre exacto del workflow en n8n.

**Regla de mantenimiento**: después de cualquier cambio en un workflow (nodo
nuevo, parámetro cambiado, recableado, workflow nuevo), actualizar su carpeta en
`nodos/`, su índice si cambiaron conexiones, `index/_sistema.md` si cambió
quién llama a quién, y el `updatedAt` en `node-list-sistema.md`. Si
`n8n_list_workflows` muestra un `updatedAt` más nuevo que el documentado, la
documentación de ese workflow está vieja: revisarla contra n8n antes de
confiar en ella.

**Cómo documentar bien un workflow** (sale de las 3 auditorías de la
documentación inicial, 2026-09-24/25; aplica a cualquier nota nueva o
actualización):
- **Leer n8n, no los planes**: todo dato sale de `n8n_get_workflow`. Si no
  está en n8n, se escribe `⚠️ a confirmar con Dueño` y se agrega la fila en el
  node-list. Nunca se completa un campo de memoria.
- **Copiar completo**: queries, código y expresiones se copian literales, sin
  `...` ni `/* … */`. Cada `$fromAI` va con sus 3 argumentos, en bloque de
  código. El `description` de cada tool también se copia.
- **Conexiones una por una** (origen → destino, con índice de salida), nunca
  por total: en una auditoría, el total dio 35/35 con una conexión equivocada.
- **0 filas**: en cada Postgres o `Execute Workflow` seguido de un If, mirar
  `alwaysOutputData`. Si no está, la nota dice que con 0 filas el flujo se corta
  ahí (el If no corre) y, si es un sub-workflow, que no responde.
- **Datos de la clínica**: solo marcadores (sección "Datos de la clínica"),
  **nunca el valor real al lado del marcador**. Antes del commit, un grep con
  los valores de `config/datos-clinica.local.md` sobre lo escrito, porque el
  hook no detecta un valor partido entre dos líneas.
- **Comparar con otro workflow**: si una nota dice "el X usa otra
  credencial/otro modelo", verificarlo en n8n, nunca en `Archivo/`.
- **Numeración corrida** (`01`…`NN`, sin huecos) y solo citas a archivos del
  repo.
- **Problemas del sistema** que aparezcan al documentar (no de la
  documentación) no se arreglan en la nota: se anotan en "A confirmar" y se
  avisan a Dueño.
- **Si se borra o renombra una sección o un archivo** (de AGENTS.md o de la
  documentación), buscar con grep quién lo nombra y actualizarlo en el mismo
  commit.

Lo que **no** va por workflow (queda a nivel proyecto, compartido):
`REFERENCES.md`, `CONTEXT.md`, `guías de escritura/`, `inspiración flujos/`,
`resultados esperados/`, `pickup/handoff/`, `today's plan/`, `scripts/`.

## Archivar un flujo

Cuando Dueño dice explícitamente que quiere archivar el flujo activo (porque
ya está terminado y va a empezar otro), seguir este procedimiento:

1. Crear `Archivo/<nombre-del-flujo>/` (nombre en español, tal como se lo
   conoce en conversación, ej. `Archivo/recepción de mensajes/`). Si esta
   carpeta ya existe porque tiene planes archivados de tareas previas (ver
   paso 7 del "Flujo de trabajo" arriba, carpeta `planes/`), no se crea de
   nuevo — se reutiliza la misma y se le agrega el resto al lado de
   `planes/`, sin tocarla.
2. Copiar adentro, aplanado (sin las carpetas contenedoras top-level), el
   contenido de ese flujo puntual (los demás flujos activos en paralelo no
   se tocan):
   - `flows/<nombre-del-flujo>/` → `Archivo/<nombre-del-flujo>/flow.json`
   - `nodos/<grupo>/<workflow>/` → `Archivo/<workflow>/nodes/` (con `git mv`)
   - `index/<grupo>/<workflow>.md` (si existe) → `Archivo/<workflow>/index.md`
   - La fila del workflow en `project status/node-list-sistema.md` se marca
     "archivado → `Archivo/<workflow>/`" (no se borra)
   - **Si `flows/<nombre-del-flujo>/` tiene más de un export JSON** (exports
     acumulados con número entre paréntesis, ej. `Cerebro del agente(4).json`,
     `(6).json`, `(7).json`): copiar **todos**, tal cual, sin renombrar a un
     único `flow.json` ni borrar ninguno — quedan conservados como historial
     de versiones dentro de `Archivo/<nombre-del-flujo>/`. El de número más
     alto es siempre el más reciente/vigente, salvo que el propio `index.md`
     ya documente explícitamente otra fuente de verdad (ej. "Recepción
     anterior" vs "Recepción de mensajes", que son diseños distintos, no
     versiones numeradas del mismo). Dejar esa aclaración en la línea "Fuente
     de verdad" del `index.md` copiado.
3. Una vez confirmada la copia, borrar `flows/<nombre-del-flujo>/` si existe,
   y sacar el workflow de `index/<grupo>/_grupo.md` y de `index/_sistema.md`.
4. Confirmarle a Dueño qué se archivó y dónde quedó, antes de dar la tarea
   por cerrada.

Plantilla fija de `Archivo/<nombre-del-flujo>/` (igual para todos los flujos
archivados):

```
Archivo/<nombre-del-flujo>/
  flow.json
  index.md
  node-list.md
  nodes/
    (una nota por nodo, plantilla de guías de escritura/1. nodes/readme-nodes-2.md)
  planes/
    (un plan archivado por tarea completada, AAAA-MM-DD.md — puede existir
    desde antes de archivar el flujo completo, ver paso 7 del "Flujo de
    trabajo" arriba)
```

## Chequeo de MCPs al empezar sesión

Al principio de cada sesión, antes de cualquier otra cosa, chequear el estado
de los MCP conectados: `n8n-mcp`, `supabase` y `context7`. Informarle a Dueño
cuáles están activos y cuáles no, con un mensaje corto (ej. "MCPs — n8n: ✅ |
Supabase: ❌ no conectado | Context7: ✅"), antes de arrancar con el pedido de
la sesión.

Además, confirmar **a qué instancia de n8n apunta el MCP** (`N8N_API_URL`) —
PROD o DEV — e informarlo junto con el estado de los MCPs (ej. "n8n: ✅
(PROD)"). Desde que existe el modelo de entornos de
`estrategia-entornos-dev-prod.md`, inspeccionar o razonar sobre la instancia
equivocada es un error fácil de cometer: el MCP apunta a una sola a la vez.

**Por qué**: si un MCP no está conectado y Dueño pregunta algo que depende de
él (ej. estado de una tabla en Supabase), Claude tiene que poder decir "no
tengo acceso a ese MCP" en vez de inventar o asumir — así Dueño puede
reconectarlo y recién ahí preguntar de nuevo, en vez de que Claude conteste
como si tuviera el dato.

**Cómo chequear cada uno** (best-effort, una llamada liviana por MCP, sin
modificar nada y sin bloquear el resto de la sesión si algún chequeo falla):
- `n8n-mcp`: `n8n_health_check` (o `n8n_list_workflows` con límite bajo si el
  health check no está disponible).
- `supabase`: `list_tables` o `get_project_url`.
- `context7`: `resolve-library-id` con un nombre de librería conocido (ej.
  "react"), solo para confirmar que responde.

Si algún MCP tira error de conexión/no disponible, reportarlo como "no
activo" — no reintentar en loop ni bloquear el resto de la tarea por eso.

## Pickup/Handoff

**Qué es el handoff**: una bitácora, no un plan. Dice qué está hecho, qué
falta y por dónde seguir, como una lista de tareas que alguien le pasa a otro
("esto ya está, esto falta, seguí por acá"). **Los planes viven en los
planes** (`today's plan/`): el diseño, la SQL, los nodos, el código y las
pruebas nunca se copian al handoff. Así cualquier agente (Claude, Codex u
otro) llega al plan correcto con una sola instrucción de Dueño: *"leé el
handoff y sigamos"*. Dueño no va a nombrar el plan.

- Al empezar sesión: leer `pickup/handoff/latest.md` si existe, e informar
  brevemente el estado antes de actuar. **Para cada pendiente, abrir el
  archivo y la sección que indica el handoff y trabajar desde ahí**, no desde
  el resumen del handoff.
- Al terminar sesión (si Dueño lo pide o la sesión cierra un tramo de
  trabajo): actualizar el bloque "RETOMAR AQUÍ" de `pickup/handoff/latest.md`
  con:
  - **Hecho**: qué se cerró, en una o dos líneas por ítem, con el paso del
    plan al que corresponde.
  - **Falta**: una tabla "qué falta → dónde leerlo" con el archivo, el
    encabezado de la sección tal como está en el plan (verificado con una
    búsqueda, para que se encuentre copiándolo). Sin números de línea: el
    plan crece y quedan desactualizados enseguida; el encabezado se encuentra
    siempre buscándolo.
  - **Por dónde seguir**: el próximo paso concreto, o qué preguntarle a Dueño
    si hay más de un camino.
  - **Decisiones abiertas**, si las hay, también con su puntero al plan.
- Nunca escribir en el handoff "no hace falta leer nada más allá de este
  bloque": el handoff es el índice, el detalle está en el plan.

## Plan del día

Revisar `today's plan/latest.md` si existe un archivo con tareas activas.

## Si no encontrás algo acá

Volver a `AI Folder System/ROUTER.md` (en `1- Projects/AI Folder System/`)
para ver el mapa completo de proyectos conectados.

## Historial de cambios
- 2026-09-25: estructura de documentación por grupos (nodos/<grupo>/<workflow>/, index/_sistema.md, node-list-sistema.md). Operación en today's plan/documentacion-flujos.md.
- 2026-09-28: `skills.md` (catálogo de skills) en la raíz; el catálogo de n8n-skills salió de `REFERENCES.md`. El paso 3 del flujo de feature nueva nombra el consejo (`council`).
- 2026-09-25: "Cómo documentar bien un workflow" (lecciones de las auditorías) en "Documentación de workflows"; la fila de `flows/` apunta a esa sección en vez de a "Flujos activos en paralelo", que ya no existe.
