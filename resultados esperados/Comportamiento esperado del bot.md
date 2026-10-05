# Comportamiento esperado del bot

## Qué es este archivo

Recorrido **paso a paso** de todo lo que el bot debería hacer / debería ser
capaz de hacer, separado en **lado del cliente (paciente)**, **lado del
dentista** y **renegociación de turnos (tercer cerebro)**, más una sección
**transversal** que aplica a todo el bot. Es la definición del "debería ser"
completo — no un registro de progreso.

## Para qué sirve

Cuando probamos una acción puntual (ej. "no atiendo ese día"), es fácil que
se rompa sin querer un comportamiento que ya andaba, o que asumamos que un
caso que hoy no estamos tocando sigue cumpliéndose. Este archivo es el
**checklist de regresión**: la lista completa de comportamientos esperados
contra la que se contrasta antes y después de cada prueba.

## Cómo se usa

- **Antes de probar una acción**: mirar qué comportamientos de esta lista
  NO deberían verse afectados por el cambio, para tenerlos presentes.
- **Después de probar**: verificar que todos esos comportamientos siguen
  cumpliéndose, no solo el que se estaba probando.
- **Al diseñar una feature nueva**: chequear que no contradiga nada de lo
  que ya está listado como esperado.

## Convención

- Todo se escribe en modo **"debería"**, en presente, como especificación.
- **Nada de estados** (sin ✅ / ⬜ / ❌, sin "ya hecho", sin "falta").
  Primero queremos la foto completa de lo que el bot tiene que ser; recién
  después, en un paso aparte, se cruza contra la realidad para ver qué
  falta.
- Paso a paso: cada comportamiento se describe como una secuencia de lo que
  el usuario dice / hace y lo que el bot responde / ejecuta.

## Relación con otros archivos

- **`Acciones esperadas del agente.md`** (misma carpeta): es el **inventario
  de tools/acciones del cerebro** con su estado ✅/⬜. Este archivo es
  distinto y complementario: describe el **comportamiento end-to-end por
  rol**, no qué tool existe. Se enlazan pero no se pisan.
- **`resultados esperados/` (capturas, reglas de conversación, síntesis)**:
  material de apoyo sobre *cómo* debería sonar el bot; este archivo es el
  *qué* debería hacer.

---

# Lado del cliente (paciente)

## 1. Punto de entrada

- El cliente escribe por WhatsApp. Un mismo mensaje inicial puede
  corresponder a cualquiera de estos casos:
  - Pregunta puntual sobre la clínica.
  - Necesidad de asistencia de un dentista.
  - Pedido de gestión de turno (agendar / cancelar / reagendar).
- El bot debería identificar de cuál de esos casos se trata y encaminar la
  conversación en consecuencia.
- En general, el bot debería funcionar como una **secretaria**: tiene los
  datos de la clínica, responde preguntas y además agenda turnos.
- Si el paciente manda varios mensajes seguidos (con menos de ~10 s entre
  uno y otro), el bot los junta y contesta **una sola vez**, a todos juntos.

## 2. Responder preguntas frecuentes (FAQ)

- El bot debería responder las preguntas frecuentes sobre la clínica con la
  información que tiene cargada (datos de la clínica, etc.).
- Debería existir una **recopilación de preguntas frecuentes con su
  respuesta ya redactada**, para que el bot conteste directo (respuesta
  rápida) en vez de razonar cada respuesta desde cero cada vez.

## 3. Derivar a un dentista vía Chatwoot

- El bot debería identificar cuándo una consulta necesita que la responda un
  dentista humano (tema clínico/odontológico específico que el bot no puede
  resolver).
- En ese caso, el bot debería llamar a un dentista a través del canal de
  **Chatwoot**.
- El dentista, cuando tenga tiempo, entra a la conversación, la resuelve, y
  después el bot vuelve a tomar el control y sigue funcionando con
  normalidad.

## 4. Gestión de turnos (agendar / cancelar / reagendar)

- El cliente debería poder agendar su propio turno hablando con el sistema,
  en lenguaje natural.
- El bot debería entender **fechas ambiguas** y expresiones en **idioma
  criollo / coloquial** (ej. "el jueves que viene", "pasado mañana", "el
  finde") y resolverlas a una fecha y hora concretas.
- El bot debería poder:
  - Agendar un turno nuevo.
  - Cancelar un turno existente.
  - Reagendar un turno existente (cambiar fecha/hora).

## 5. Obra social

- El bot debería preguntarle al paciente con qué obra social está asociado.
- El paciente contesta y el bot registra ese dato.

## 6. Consultar mis turnos

- El bot debería poder devolverle a la persona la lista de sus propios
  turnos cuando lo pide (ej. "¿cuándo tengo turno?"), vía la función
  "consultar mis turnos".

## 7. Nombre del paciente

- La primera vez, el bot debería pedir el **nombre completo** del paciente y
  guardarlo.
- De ahí en adelante, debería dirigirse a la persona por el **nombre común**
  (solo el primer nombre), no por el nombre completo.

## 8. Memoria de la conversación

- El bot debería mantener cierta memoria del chat: recordar el contexto de
  lo hablado antes dentro de la conversación.

## 9. Sincronización con Google Calendar

- Todo cambio sobre turnos (agendar / cancelar / reagendar) debería
  reflejarse también en **Google Calendar**, manteniéndolo sincronizado con
  la base.

---

# Lado del dentista

Al dentista el bot le contesta más rápido que al paciente: espera ~6 s (no
10) por si manda otro mensaje. Mensajes con menos de ~6 s entre uno y otro
se contestan juntos, una sola vez. Si un segundo mensaje llega mientras el
bot todavía piensa el primero, cada uno tiene su respuesta, y un fragmento
que no se entiende solo ("y un par de guantes") se pregunta: nunca pisa el
stock.

## 1. Consultar su agenda (turnos futuros)

- El dentista debería poder preguntar por los turnos que tiene en el futuro
  cercano y el bot le devuelve la lista.
- **Formato de la respuesta**: agrupada por fecha. La fecha va como
  encabezado y debajo van los turnos de ese día (para una misma fecha suele
  haber varios turnos).
- Al lado del **horario** de cada turno debería figurar el **nombre del
  paciente** y el **tratamiento** que hay que hacer.

## 2. Mover o cancelar el turno de un paciente

- El dentista debería poder **reagendar** (mover) el turno de un paciente
  que él elija.
- El dentista debería poder **cancelar** el turno de un paciente que él
  elija.
- En ambos casos, el sistema debería **comunicarse con el paciente** para
  avisarle y, cuando corresponda, iniciar la **renegociación de turno**
  (ver punto 5):
  - **Reagendado por el dentista**: si el dentista mueve el turno de un
    paciente a un horario nuevo y ese horario no le sirve al paciente, el
    sistema debería poder renegociarlo con el paciente.
  - **Cancelado por el dentista**: al cancelar, el sistema debería
    escribirle al paciente para coordinar otro horario, de modo que ese
    paciente no se pierda.

## 3. Agendar un turno para un paciente, por nombre

- El dentista debería poder pedir que se agende un turno para un paciente
  indicándolo por su nombre (ej. "soy Dentista A, agendá un turno para Dueño
  para tal día").
- El sistema debería buscar en la base de datos e **identificar al
  paciente**:
  - Si hay un solo paciente con ese nombre, agenda directamente.
  - Si hay **varios** con ese nombre, el sistema debería pedir el **nombre
    completo** para determinar a cuál se refiere el dentista.
- Una vez agendado, el sistema debería **avisarle al paciente** que su turno
  quedó agendado por parte del dentista (ej. "Dentista A te agendó un turno para
  tal día").

## 4. Bloquear horario

- El dentista debería poder avisarle al sistema que no va a estar disponible
  en un rango de fechas/horas (ej. "la semana que viene no voy a poder
  venir").
- **Paso 1** — El sistema debería **bloquear el calendario** de ese dentista
  en ese rango, para que nadie se pueda agendar en los horarios en que no va
  a estar.
- **Paso 2** — Si ya había pacientes con turnos dentro del rango bloqueado,
  el sistema debería **contactar a cada uno** para iniciar la renegociación
  de turno y avisarles (ej. "Dentista A no va a poder venir el día de tu
  consulta, ¿para cuándo lo reagendamos?"), de modo que esos pacientes no se
  pierdan.

## 5. Renegociación de turno

- Se dispara desde el punto 2 (dentista mueve/cancela un turno) y desde el
  punto 4 (bloqueo de horario que pisa turnos existentes).
- Es un **cerebro aparte** — ver la sección "Renegociación de turnos (tercer
  cerebro)" más abajo para el detalle del comportamiento.

---

# Renegociación de turnos (tercer cerebro)

## 1. Cuándo se dispara

- Cuando el dentista cancela el turno de un paciente (lado dentista, punto 2).
- Cuando el dentista reagenda el turno de un paciente y el horario nuevo no
  le sirve al paciente (lado dentista, punto 2).
- Cuando el dentista bloquea un horario y quedan turnos de pacientes dentro
  de ese rango (lado dentista, punto 4).

## 2. Cómo debería negociar

- El sistema le escribe al paciente explicando el motivo (ej. "Dentista A tuvo
  que cancelar tu consulta, ¿para cuándo podés reagendar?").
- El paciente ofrece un horario que le sirve.
- El sistema evalúa ese horario contra la disponibilidad real:
  - Si está disponible → lo agenda y lo confirma ("ese horario está libre,
    te lo agendo").
  - Si no está disponible → **no** se limita a volver a preguntar "¿qué otro
    horario?". Debería disculparse, avisar que ese no está, y **ofrecer él
    mismo una o más alternativas concretas** ("ese no está disponible; te
    puedo ofrecer tal día a tal hora, o tal otro, ¿alguno te sirve?").
- La dinámica es la de un negocio que negocia horarios: alterna entre pedir
  la preferencia del paciente y proponer opciones propias, para **acortar**
  la conversación en vez de repetir "¿qué horario te sirve?" una y otra vez.
- La renegociación nunca debería quedar abierta indefinidamente. Cierra de una
  de dos formas: **resuelta** (turno nuevo agendado), o **vencida** — si el
  paciente no responde ni acepta ninguna opción en 72 h, el sistema le avisa que
  el turno quedó cancelado y el paciente vuelve al circuito normal de atención.
  El objetivo sigue siendo resolverla con un turno nuevo; el vencimiento es la
  red de contención para que no quede colgada.

---

# Transversal a todo el bot

## 1. Cierre de clientes

- En lo posible, **cada respuesta del bot debería terminar con una pregunta**
  que guíe hacia el cierre (agendar, confirmar o reprogramar el turno).
- Más allá de funcionar como secretaria, el bot debería estar orientado a
  **cerrar turnos**: atraer y retener al paciente lo más posible.
- El tono no debe ser el de alguien que quiere venderle algo a la persona,
  sino el de una secretaria que ayuda y va llevando la conversación hacia
  que el turno quede agendado.
