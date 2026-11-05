# Derivación a dentistas — referencia para diseño futuro

Este archivo es solo referencia. No forma parte del plan de trabajo actual
(que sigue siendo el punto 4 de `pickup/handoff/latest.md`). Documenta una
decisión ya tomada y una pieza todavía sin diseñar, para no perder el
contexto de la conversación del 2026-07-20.

## Mecanismo confirmado (2026-08-09)

Confirmado con Dueño como parte del plan maestro de
`today's plan/asesor-dentista.md`: mecanismo **mixto**, no uno de los 3
candidatos en solitario — etiqueta `necesita-dentista` en Chatwoot (para
filtrar/priorizar en el panel) **más** un aviso por canal externo (push/
email/WhatsApp interno, sin definir el canal exacto todavía), para no
depender de que alguien esté mirando el panel activamente. Construcción
**diferida**: primero se completa el `Asesor Dentista` (Fase 1 del plan
maestro), esto se retoma después, no bloquea nada de lo que sigue.

## Plan liviano (registrado 2026-08-07 — fila #7 de `Acciones esperadas del agente.md`)

Segunda función a atacar después de "Consultar agenda propia" (ver
`Archivo/Calendario/planes/` o `today's plan/latest.md` una vez que ese plan
se archive). El mecanismo ya está decidido (ver arriba); falta definir el
canal exacto del aviso externo antes de escribir el plan completo con
nodos/parámetros.

Cuando le toque el turno: elegir el canal del aviso externo, seguir el mismo
flujo de trabajo de "Construcción nueva" de `AGENTS.md` (investigar patrón
n8n, definir nodos/parámetros, escribir el plan completo en
`today's plan/latest.md` con la plantilla de
`guías de escritura/3. plans/readme-plans.md`).

## Decisión tomada: los dentistas responden desde Chatwoot

Cuando el bot derive una consulta a un dentista, la respuesta debe salir
desde **Chatwoot**, no desde el WhatsApp nativo del celular de la clínica.

**Por qué:** el flujo de silencio/reactivación del bot (`¿Es agente
humano?` → `Marcar humano activo` en `Recepción de mensajes`) depende de
poder identificar, vía webhook, que un humano respondió — mira
`sender.type` y `sender.id` del payload de Chatwoot. Eso solo es confiable
si la respuesta pasa por Chatwoot. Si el dentista contesta directo desde el
WhatsApp Business App del celular, se pierde esa señal y el bot no sabe
que debe quedarse callado ni cuándo retomar.

Esto además coincide con el patrón descrito en la síntesis de Santi
Ferretti (`resultados esperados/SANTI_FERRETI_SINTESIS.md`, líneas 17-18):
un panel de monitoreo donde el dueño/humano "toma el control" de una
conversación con un clic, responde manualmente, y al soltar el control el
agente retoma el chat de forma transparente para el cliente.

## Cómo dar acceso a un dentista en Chatwoot

1. `Settings → Agents → Add new Agent`.
2. Cargar email y nombre — Chatwoot manda invitación para que setee
   contraseña.
3. Rol: **`Agent`** (no `Administrator`) — puede ver y responder
   conversaciones asignadas, sin acceso a configuración/integraciones.
4. `Settings → Inboxes → [inbox de WhatsApp] → Collaborators` — agregarlo
   ahí también, o puede no ver las conversaciones de ese canal.
5. Dueño se mantiene como `Administrator` (ya lo es por haber creado la
   cuenta) — ve todo, incluidas las conversaciones que contesta el bot, sin
   pasos adicionales.

## Pendiente de diseñar: el mecanismo de derivación activa

Falta definir cómo el bot decide que una pregunta requiere un dentista, y
cómo se lo notifica. Candidatos discutidos (sin decisión aún):

- Asignar la conversación al agente humano en Chatwoot cuando el bot
  detecta que no puede responder con certeza.
- Etiqueta tipo `necesita-dentista` para filtrar/priorizar en el panel.
- Aviso fuera de Chatwoot (notificación push de la app, email, o mensaje
  aparte a un número interno), ya que no se puede asumir que el dentista
  esté mirando el panel todo el día.

## Pendiente de diseñar (2026-08-11): comportamiento de los dentistas frente a Chatwoot

Distinto del punto anterior (que es sobre cómo el *bot* decide derivar y
avisa) — esto es sobre qué ve y qué puede hacer un *dentista* una vez que
tiene acceso a Chatwoot como agente. Dueño todavía no lo definió. Preguntas
abiertas para cuando se retome:

- ¿Un dentista ve solo las conversaciones etiquetadas `necesita-dentista`
  de sus propios pacientes, o cualquier conversación derivada (de
  cualquier dentista)? Afecta si hace falta lógica para filtrar por
  `dentista_id` en el panel o alcanza con la etiqueta genérica actual.
  Ver el precedente ya descartado de "rol admin general"
  (`futuras mejoras/rol-admin-general.md`) — ese caso era sobre ver la
  *agenda* por WhatsApp, no sobre permisos dentro de Chatwoot, pero puede
  ser relevante como referencia de cómo Dueño pensó el tema de visibilidad
  entre dentistas.
- ¿Todos los dentistas comparten el mismo inbox de WhatsApp en Chatwoot, o
  hace falta separar por dentista de alguna forma?
- Una vez que un dentista toma una conversación derivada y responde, ¿el
  bot debe quedarse callado en esa conversación de la misma forma que ya
  hace hoy cuando Dueño responde manualmente (`¿Es agente humano?` →
  `Marcar humano activo`), o hace falta una variante de esa lógica
  específica para respuestas de dentista?

No bloquea nada del "Asesor Dentista" (Fase 1) — la fila #7 de
`Acciones esperadas del agente.md` sigue marcada como pendiente hasta que
esto se resuelva.

Regla general a respetar en el diseño (también de la síntesis de Santi
Ferretti): si el bot no tiene la información para responder con certeza,
deriva a un humano en vez de inventar una respuesta — no debe alucinar.

## Pendiente de diseñar (2026-08-11): elegir el dentista específico según especialidad

Distinto de los dos puntos anteriores (que son sobre *que* el bot derive y
*cómo* avisa) — esto es sobre *a quién* derivar. Hoy "Derivar a dentista"
(regla 4 de `prompt-cerebro.md`) es genérica: etiqueta la conversación con
`necesita-dentista` sin elegir un `dentista_id` puntual. Si los 4 dentistas
terminan teniendo especialidades distintas (detectado al armar
`today's plan/llenar-datos-consultorio.md`), una consulta clínica específica
(ej. ortodoncia) debería poder derivarse directo al dentista que corresponde,
no quedar genérica para que cualquiera la vea.

Requiere primero cargar la especialidad de cada dentista en algún lado (hoy
la tabla `clientes` no tiene esa columna) y después una regla en el prompt
que la use para elegir a quién avisar/asignar. No bloquea nada de lo que
sigue — mientras no esté, la derivación genérica actual sigue funcionando,
solo que sin ese nivel de precisión.

## Pendiente de diseñar (2026-10-28): avisar al sillón del dentista, no solo a él

Aclaración para el cuestionario, si Dueño quiere precisar el texto de la sección D
("Cómo funciona…"): el aviso de derivación lo manda el bot desde la línea de la
clínica, y el paciente nunca ve el número del dentista.

Surgió al revisar el texto de D en `today's plan/cuestionario-clinica.md`.
Hoy `Buscar dentistas a avisar` (flujo `Avisar derivación a dentista`) elige
así: el dentista del próximo turno confirmado del paciente; si no hay, el del
último turno que no fue error; si el paciente nunca tuvo turno, **todos** los
dentistas. No mira `consultorio_id`.

**Lo que se descartó:** filtrar por consultorio al paciente que nunca tuvo
turno. No se puede: el paciente escribe al único WhatsApp de la clínica y el
sistema no sabe a qué consultorio "fue" (`consultorio_id` está solo en los
dentistas). Para una clínica grande, ese caso ya lo cubre D2 (avisar a la
persona de recepción de A6, o a un dentista en particular).

**Lo que quedó como idea:** para el paciente **con** historial, avisar a su
dentista **y a los que comparten su sillón**. Ejemplo: el paciente es de
Dentista A, Dentista A no contesta, Dentista B (mismo sillón) no se entera. En una
clínica familiar alcanza con el dentista del paciente (o todos); en una
grande conviene su sillón, sin avisar a los de los otros sillones. El dato ya
existe, así que el cambio es chico: agregar a la consulta los dentistas con el
mismo `consultorio_id` que el elegido, y una opción nueva en D2.

**Por qué no se hace ahora:** con la clínica actual (pocos dentistas, se
conocen) avisar a todos funciona y no cambia nada (Dueño, 28/10). Decidirlo
junto con el modo familiar / comercial de `today's plan/asignar-dentista.md`
(M1), que responde a la misma pregunta de fondo: qué tan "de un dentista" es el
paciente. Reabrir cuando entre una clínica con varios sillones y varios
dentistas por sillón.
