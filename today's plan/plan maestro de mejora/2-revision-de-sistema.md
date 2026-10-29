# Plan maestro de mejora — 2. Revisión de sistema (lo que necesita n8n)

> **Estado al 29/10:** casi todo este registro quedó superado. G, H, K, I y el
> bloqueo con cascada ya están hechos (temas 52, 41 y 39, plan "Horario por
> dentista" y `Calcular tramos sin cubrir` en n8n); F ya avisa al paciente; E
> está en `obra-social.md`; J sigue sin plan. Detalle y fuentes:
> `today's plan/triage-pendientes-2026-10-29.md`. Se conserva como historia.

## Contexto

Segundo documento del plan maestro de mejora (ver `_LEEME.md`). El documento 1
cubrió los gaps que se arreglan solo con texto de prompt. Este cubre los que
**necesitan trabajo en n8n**: tools nuevas, cambios de workflow, migraciones de
Supabase, o datos que todavía no existen.

Este documento **no** es la revisión en sí — es el **registro** de items a
revisar. Cada item se abre después como su propio plan (`today's plan/<nombre>.md`
+ `-proceso.md` si aplica), siguiendo la plantilla de
`guías de escritura/3. plans/readme-plans.md` y el "Flujo de trabajo" de
`AGENTS.md`. Se trabaja **de a uno**: se cierra y confirma un item antes de
abrir el siguiente.

**Método de revisión por item** (cuando se abra su plan, no antes): cruzar el
comportamiento esperado de `resultados esperados/Comportamiento esperado del bot.md`
contra el estado real en n8n con el MCP en **modo lectura** (`n8n_get_workflow`,
`n8n_executions`, `get_node`), más Supabase para el estado de tablas. Recién con
eso claro, diseñar el cambio en modo profesor (Dueño ejecuta en n8n).

## Alcance

*(clasifica como "Decisión / diseño": define qué se va a revisar y en qué orden.)*

**Incluido:** el registro de los 8 items de sistema, cada uno con qué es el gap,
qué partes del sistema toca, si ya hay plan o trabajo parcial, y una estimación
gruesa de tamaño/prioridad.

**Fuera de este documento:**
- Ejecutar los cambios (cada uno va en su plan).
- Los fixes de prompt puro → documento 1.
- Definir la lista concreta de FAQ → documento 3 (el item **J** depende de eso).
- La lectura profunda de workflows por MCP → se hace al abrir cada plan.

## Registro de items

| # | Item | Estado hoy | ¿Plan? | Tamaño / nota |
|---|---|---|---|---|
| E | Obra social del paciente | No existe nada | Nuevo | Mediano — greenfield + decisiones de producto |
| F | Dentista cancela/reagenda un turno individual → contactar al paciente / renegociar | Sin cablear (la cascada solo la dispara "Bloquear horario") | Nuevo | Mediano — el motor de renegociación ya existe; falta cablearlo |
| G | Dentista agenda por nombre → avisar al paciente | Sin implementar | Nuevo | Chico — solo notificación |
| H | Derivación a Chatwoot: "el bot retoma el control" tras el dentista humano | Solo etiqueta `necesita-dentista`; el retorno no está claro | Parcial (`futuras mejoras/derivacion-a-dentistas.md`) | Mediano — depende de revisar el flujo de recepción por MCP |
| I | Horario de atención por-dentista, lado paciente (`Calcular slots libres`) | Hardcodeado, mismo para los 4 | Existente (`futuras mejoras/horario-de-atencion-configurable.md`) | Chico una vez que aterrice la migración de `agenda-dentista-y-preview-afectados.md` |
| J | FAQ con respuestas pre-redactadas | No existe; pipeline 6 razona cada respuesta | Nuevo, **bloqueado por documento 3** | Chico-Mediano según el mecanismo elegido |
| K | Renegociación que "cierra sí o sí" | Sin timeout ni escalación | Existente y aprobado (`today's plan/renegociacion-vencida.md`) | Mediano — migración + build. **Decidido**: se acepta el vencimiento (ver item K) |
| — | Bloqueo de horario + cascada a afectados | En curso | Existentes (`agenda-dentista-y-preview-afectados.md` + `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`) | ya en marcha con sus planes |

**Orden de ataque: sin definir.** Dueño prioriza cuál plan separado se abre
primero cuando estén cerrados los 3 documentos.

---

### E. Obra social del paciente

**Comportamiento esperado** (lado cliente, punto 5): el bot debería preguntarle
al paciente con qué obra social está asociado y registrar ese dato.

**Estado hoy:** nada. No está en `prompt-cerebro.md`, no hay tool, no figura en
`resultados esperados/Acciones esperadas del agente.md`.

**Qué toca / qué decidir en su plan:**
- Dónde vive el dato — lo más probable, columna `obra_social` en `clientes`
  (migración Supabase).
- Cómo se registra — tool nueva "Guardar obra social" o extender una existente;
  o capturarlo pasivo y escribirlo en un nodo.
- **Cuándo lo pregunta el bot** — ¿primer contacto? ¿al agendar? ¿pregunta única
  como el nombre completo (pipeline 1), que no insiste si el paciente sigue de
  largo? ¿bloquea el turno o es opcional?
- Si el dato se le muestra al dentista en la agenda (cruza con el item A del
  documento 1 y con "Consultar agenda propia").
- Variable nueva tipo `tieneObraSocial` traída por `Preparar entrada` /
  `Buscar cliente por telefono`.

**Notas:** decisión de producto — conviene cerrarla con Dueño (y quizá con los
dentistas: ¿la piden siempre? ¿para qué la usan?). Parte podría ir al documento
3.

---

### F. Dentista cancela/reagenda un turno individual → contactar al paciente

**Comportamiento esperado** (lado dentista, punto 2; renegociación, punto 1): al
cancelar o mover el turno de un paciente, el sistema debería comunicarse con el
paciente. Cancelado por el dentista → escribirle para coordinar otro horario
(renegociación desde cero). Reagendado por el dentista → si el horario nuevo no
le sirve al paciente, renegociarlo.

**Estado hoy:** los pipelines 4 (cancelar) y 5 (reagendar) del Asesor llaman a
`Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`) / `Reagendar turno (dentista)`
(`lY33QUWMDnhzyZMX`) y terminan. **Ninguno contacta al paciente.**
*(Actualización 29/10: desde entonces los dos llaman a `Avisar al paciente`,
según la auditoría del 26/10 y el tema 52; lo de abrir una renegociación desde
cero no se verificó.)* La cascada de
renegociación (`Renegociación de turno` `qaIjHARdOqVI2nIt`, ya probada en prod)
tiene un único disparador: la tool `Bloquear horario` (causa raíz confirmada en
el handoff del 2026-09-03).

**Qué toca / qué decidir en su plan:**
- Cablear `Cancelar turno (dentista)` para que, además de cancelar, encole una
  renegociación (insert en `renegociaciones_activas` + disparar
  `Renegociación de turno`), reutilizando el patrón de `Detectar turnos
  afectados` (`QQNHlE4sFH5Lt74l`).
- Caso "cancelado": renegociación desde cero — el mensaje `[SISTEMA]` de apertura
  ya lleva el motivo; verificar que el prompt de Renegociación lo encuadre bien
  ("se canceló" vs "se movió").
- Caso "reagendado por el dentista": más complejo — hay que **notificar al
  paciente el horario nuevo y darle la chance de rechazarlo**; solo si rechaza
  arranca la renegociación. Puede quedar como fase 2 del item.
- Prompt del Asesor (pipelines 4 y 5): avisarle al dentista que el paciente va a
  ser contactado, sin listar ni ofrecer moverlo a mano (mismo criterio que el
  pipeline 3).
- Cruza con `today's plan/fix-enrutamiento-renegociacion.md` (toca el ruteo de
  renegociación en el Cerebro).

**Notas:** el ítem más valioso — es el corazón de "que ese paciente no se
pierda". El motor ya está construido; es sobre todo cableado.

---

### G. Dentista agenda por nombre → avisar al paciente

**Comportamiento esperado** (lado dentista, punto 3): una vez agendado, el
sistema debería avisarle al paciente que su turno quedó agendado por parte del
dentista ("Dentista A te agendó un turno para tal día").

**Estado hoy:** el pipeline 6 del Asesor hace la búsqueda y desambiguación bien,
llama a "Agendar turno" y termina. Sin aviso al paciente. La tool "Agendar
turno" no manda WhatsApp al paciente (en el camino normal el paciente ya está en
la conversación; en el camino del Asesor, no).

**Qué toca / qué decidir en su plan:**
- Tras el `Agendar turno` exitoso desde el camino del Asesor, mandar un WhatsApp
  al `numero` del paciente (`clientes.numero`) con un mensaje de aviso.
- Nodo/sub-workflow "Avisar al paciente" o extensión de "Agendar turno" con una
  rama condicional según el origen (dentista vs paciente) para no duplicar
  avisos.
- Fila en `mensajes_historial`.
- Prompt del Asesor (pipeline 6): decirle al dentista que se le avisa al
  paciente.

**Notas:** chico, es solo notificación. Verificar que los `numero` de paciente
en Supabase estén completos (los que faltan hoy son los de dentistas, no
pacientes).

---

### H. Derivación a Chatwoot: "el bot retoma el control"

**Comportamiento esperado** (lado cliente, punto 3): el dentista humano entra a
la conversación, la resuelve, y después el bot vuelve a tomar el control y sigue
con normalidad.

**Estado hoy:** `Derivar a dentista` (`z976901fyjbuhaBy`) solo etiqueta
`necesita-dentista` en Chatwoot ("derivación mínima real",
`Acciones esperadas` #7 ⬜, pendiente de que Dueño confirme si esa versión
mínima cierra el alcance). Existe un mecanismo de flag `_humano` en Redis que
"recepción de mensajes" ya usa para el camino inverso (pausar/reanudar el bot),
pero no está claro si `Derivar a dentista` lo setea ni cómo se limpia cuando el
dentista termina.

**Qué toca / qué decidir en su plan:**
- Revisar el flujo de recepción (`Recepción de mensajes` / `Recepción anterior`
  — 32 nodos, sin documentar según `project status/inventario-flujos-2026-09-06.md`):
  ¿hay un gate que frena al bot mientras la conversación está en `necesita-dentista`
  / asignada a un humano? ¿cómo se libera?
- `Derivar a dentista`: setear el flag / assignee al derivar.
- Retorno: webhook de Chatwoot "conversation resolved" (o quitar la etiqueta) →
  limpiar el flag `_humano` → el bot vuelve a responder.
- Decidir si además se necesita el aviso por canal externo al dentista (la fila
  #7 lo describía originalmente) o si la etiqueta alcanza.

**Notas:** el item más dependiente de "revisar el sistema" — no se puede diseñar
sin leer primero el flujo de recepción por MCP. Cruza con la incógnita del
transporte de WhatsApp (`evaluacion-arquitectura-2026-09-06.md`).

---

### I. Horario de atención por-dentista, lado paciente

**Comportamiento esperado** (implícito en lado cliente, punto 2 y punto 4): el
horario que se responde y con el que se calculan los slots libres debería ser el
real de cada dentista.

**Estado hoy:** `Calcular slots libres` en `Consultar disponibilidad`
(`O0HPAy2gzbT3uveh`) usa una constante `HORARIO_ATENCION` hardcodeada, igual para
los 4 dentistas. Las columnas por-dentista (`dias_atencion`,
`hora_atencion_inicio`, `hora_atencion_fin`) se están agregando a `clientes` por
`today's plan/agenda-dentista-y-preview-afectados.md`, pero solo se cablean al
**Asesor** (lado dentista).

**Plan existente:** `futuras mejoras/horario-de-atencion-configurable.md` — ya
tiene el próximo paso escrito: nodo Postgres antes del Code que traiga esas
columnas del `dentista_id` consultado, y que el Code las use en vez de la
constante (y rechace fechas fuera de `dias_atencion`). Pendiente aparte:
feriados/excepciones.

**Qué toca:** `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`), las columnas
nuevas de `clientes`, y la "Datos de la clínica" / pipeline 6 paso 2 del Cerebro
(hoy hardcodea "martes/miércoles/jueves 8:30–19:30" — decidir si pasa a
por-dentista o queda genérico).

**Notas:** depende de que aterrice primero la migración de
`agenda-dentista-y-preview-afectados.md`. Una vez ahí, es chico.

---

### J. FAQ con respuestas pre-redactadas

**Comportamiento esperado** (lado cliente, punto 2): debería existir una
recopilación de preguntas frecuentes con su respuesta ya redactada, para que el
bot conteste directo (respuesta rápida) en vez de razonar cada respuesta desde
cero.

**Estado hoy:** el pipeline 6 responde razonando desde "Datos de la clínica".
`faq-info-general-cerebro.md` resolvió el **ruteo** (info general vs pedido de
turno), no un banco de FAQ.

**Qué toca / qué decidir en su plan:**
- **Bloqueado por el documento 3**: primero hay que tener la lista concreta de
  preguntas (Dueño la cierra con los dentistas).
- Mecanismo: ¿bloque de FAQ dentro del prompt? ¿tabla `faq` en Supabase + tool
  de lectura? ¿nodo de match por keywords antes del `AI Agent` (respuesta
  instantánea sin gastar el modelo)?
- Dónde se engancha — Cerebro o flujo de recepción.

**Notas:** el mecanismo se decide después de tener la lista. Si la lista es
corta y estable, puede terminar siendo casi pura prompt.

---

### K. Renegociación que "cierra sí o sí"

**Comportamiento esperado** (renegociación, punto 2): el objetivo es que la
renegociación cierre sí o sí con un turno nuevo agendado — no debería quedar
abierta ni sin resolución.

**Estado hoy:** sin timeout ni escalación. La regla 4 del prompt de Renegociación
dice "priorizá no perderlo", nada más.

**Plan existente y aprobado:** `today's plan/renegociacion-vencida.md`
(2026-09-05, nada implementado aún) — cron cada hora que vence renegociaciones
abandonadas a las 72h fijas desde `created_at`, marca `vencida`, cancela el turno
y avisa al paciente; el paciente vuelve al circuito normal.

**Decidido (repaso del 2026-09-07):** se acepta el vencimiento.
`renegociacion-vencida.md` se ejecuta tal cual — la renegociación "cierra de una
forma u otra": resuelta, o vencida a las 72h con aviso al paciente, que vuelve
al circuito normal. No se agrega escalación a humano antes de vencer. En
consecuencia hay que **suavizar el texto** de
`resultados esperados/Comportamiento esperado del bot.md` (Renegociación, punto
2): "cierre sí o sí" → "cierra resuelta, o se vence con aviso al paciente y
vuelve al circuito normal".

**Qué toca:** migración Supabase (`estado='vencida'` + `conversation_id`),
workflow nuevo "Vencer renegociaciones", nodo en `Detectar turnos afectados`
(`QQNHlE4sFH5Lt74l`), prompt de apertura de Renegociación, y la Parte B
coordinada con `fix-enrutamiento-renegociacion.md`.

---

## Orden de ataque

**Sin definir.** Dueño prioriza cuál item se abre primero como plan separado
cuando estén cerrados los 3 documentos. Referencia rápida de cada uno:

- **F** — máximo valor de negocio (no perder al paciente); el motor de
  renegociación ya está construido, es sobre todo cableado.
- **I** — se monta sobre la migración de `agenda-dentista-y-preview-afectados.md`
  que ya está en marcha; chico una vez que aterrice.
- **H** — importante para la promesa de "secretaria"; necesita primero leer el
  flujo de recepción por MCP.
- **G** — chico, solo notificación.
- **E** — greenfield + decisiones de producto (parte va al documento 3).
- **J** — bloqueado por el documento 3 (la lista de FAQ).
- **K** — `renegociacion-vencida.md` ya aprobado; ejecutar + suavizar la spec.

## Próximos pasos

1. Dueño confirma este documento 2 (o reordena / recorta items).
2. Escribir el **documento 3** (`3-info-necesaria-del-dueno.md`).
3. Suavizar Renegociación punto 2 en
   `resultados esperados/Comportamiento esperado del bot.md` (decisión del item K).
4. Con los 3 documentos cerrados, Dueño prioriza y se abre el primer plan
   separado siguiendo el "Flujo de trabajo" de `AGENTS.md`.

## Verificación

*(de este documento, no de los cambios)*

- Cada comportamiento de `resultados esperados/Comportamiento esperado del bot.md`
  que quedó marcado 🟡/❌ en el análisis de cobertura (conversación del
  2026-09-07) está representado acá como item de sistema, o resuelto en el
  documento 1, o ya tiene plan en marcha.
- Ningún item duplica un plan existente sin referenciarlo.
