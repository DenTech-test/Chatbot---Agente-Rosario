# Qué hace el sistema: lista para vender

> Tema 19 de `today's plan/ideas-de-reuniones.md`. Lo arma Dueño (con Claude)
> con lo que el sistema hace **de verdad** al 10/11 (corregida el 11/11 y el
> 14/11); el socio elige el orden y
> los argumentos. Sin jerga a propósito: es para hablar con clínicas.
>
> **Puesta al día del 10/11 (Claude):** se rehízo leyendo los planes y el estado
> de los workflows, **sin probar nada de nuevo**. Cambió respecto del 25/10:
> "Estoy demorado" y obra social dejaron de ser "en construcción", el portugués
> está en prueba con el socio, y turnos cada 30 minutos se pospuso.
>
> **Corrección del 11/11 (Claude):** un revisor comparó la lista contra n8n y
> la base. Se corrigió: el descuento solo del stock, el aviso de "se acaba" y
> la lista de compra pasaron de "Funciona hoy" a "se prende en la salida"
> (siguen apagados hasta entonces); "Estoy demorado" ya está publicado; obra
> social todavía necesita publicar y conectar una pieza; y los precios son
> fijo o "desde", con rango solo si cambian según el dentista.
>
> **Corrección del 14/11 (Claude):** un revisor comparó la lista con los
> planes y con n8n. Se corrigió: "otro dentista" al reagendar salió de
> "Funciona hoy" (hoy falla; se arregla con la parte B, en borrador); los
> recordatorios y recuperar pacientes ahora dicen de qué dependen (plantilla
> de WhatsApp aprobada por Meta, que sale con el integrador, y piezas apagadas
> hasta la salida); obra social y "con qué dentista" ya no dicen "falta
> definir" ni "falta confirmar"; y se anotó que la lista ya se le pasó al
> socio el 11/11. Por decisión de Dueño (14/11), el costo de los mensajes de
> recuperar pacientes va incluido en el abono.
>
> **Pasada al socio el 11/11. Revisión de Dueño (14/11):**
> 1. ⏳ **Pendiente:** que cada punto de "Funciona hoy" sea algo que viste
>    andar (Dueño lo lee más tarde).
> 2. ✅ Los ejemplos de recordatorios ("el día anterior y 2 horas antes") son
>    ejemplos: la clínica elige. Confirmado.
> 3. ✅ La sección "Construido, falta la prueba final" cierra: son cosas
>    hechas, pero que todavía no se probaron con mensajes reales.
> 4. ✅ "Entiende audios" y "no agenda un horario que ya pasó" quedan en
>    "Funciona hoy" (Dueño los venía probando y andaban). Igual se repiten en
>    la prueba general, como ya probados (`pruebas/orden-prueba-general.md`,
>    `### 0.3`).
>
> **Cómo se mantiene:** cuando un plan pasa a cerrado o se prende algo en la
> salida, se mueve su renglón de sección acá. La versión técnica (con estados
> por herramienta) sigue en `resultados esperados/Acciones esperadas del agente.md`.

## En una frase

Una secretaria por WhatsApp que atiende a los pacientes a cualquier hora,
maneja la agenda de cada dentista sin equivocarse de horario y además lleva
el stock del consultorio.

## Funciona hoy

### Con los pacientes

- **Saca, cambia y cancela turnos sola**, a cualquier hora. Antes de ofrecer
  un horario mira la agenda real en ese momento: nunca da un turno que ya
  está ocupado. Tampoco agenda ni cancela un horario que ya pasó.
- **Respeta el horario de cada dentista**: los días y horas que atiende cada
  uno, y los días que no viene.
- **Si el horario pedido no está, ofrece otro**: otra hora u otro día.
  (Ofrecer otro dentista al reagendar está en construcción: ver más abajo.)
- **Contesta las preguntas de siempre**: horario de la clínica, dirección,
  qué dentistas hay, qué tratamientos hacen, cuánto dura cada uno y cuánto
  sale (si la clínica carga los precios; da un precio fijo o un "desde…" con
  un solo precio, y solo si el precio cambia según el dentista, da el rango
  entre el más barato y el más caro).
- **Le recuerda al paciente cuándo es su turno** si pregunta ("¿cuándo tenía
  el turno?").
- **Entiende audios** y mensajes partidos en varios ("hola" / "quería un
  turno" / "para limpieza"): los junta y contesta una sola vez.
- **Habla como una persona**, no como un robot: tono argentino, informal, sin
  menús de opciones ni "presione 1".
- **Cuando la consulta es médica o no la puede resolver, se la pasa al
  dentista que corresponde.** Al dentista le llega el aviso, contesta desde la
  app en la misma charla, y cuando termina el bot retoma solo.

### Con los dentistas (por el mismo WhatsApp, por texto o audio)

- **Consultan su agenda hablando normal**: "¿cuántas limpiezas tengo
  mañana?", "¿cuándo vuelvo a ver a Martínez?".
- **Agendan, mueven o cancelan el turno de un paciente por nombre.** Al
  paciente le llega el aviso con la fecha nueva.
- **Bloquean días u horarios** ("el martes no atiendo", vacaciones, un
  imprevisto). El sistema busca los pacientes que tenían turno ahí, les
  escribe a cada uno sin que el dentista haga nada, les ofrece otro horario y
  los reagenda. Si el paciente no contesta, el turno se libera solo.
- **Todo queda en su Google Calendar**, al instante.
- **Stock del consultorio:**
  - preguntan cuánto queda de algo ("¿cuántos guantes hay?");
  - cargan una compra o un insumo nuevo con un mensaje;
  - cierran el día a mano, por el mismo chat, y el sistema descuenta lo que
    usa cada tratamiento (el descuento solo, sin que el dentista haga nada,
    se prende en la salida: ver la sección de abajo);
  - hay una planilla de Google siempre al día para mirarlo de un vistazo.

## Listo, se prende el día que arranca la clínica

Está construido y probado; queda apagado a propósito hasta la salida.

- **Recordatorios de turno al paciente**, en la cantidad y el horario que
  elija la clínica (por ejemplo, el día anterior y 2 horas antes). **Ojo:**
  WhatsApp solo deja escribirle primero a un paciente con una plantilla
  aprobada por Meta; esa plantilla se carga con el integrador de WhatsApp, que
  todavía no está elegido. Sin ella no sale ningún recordatorio fuera de las
  24 horas del último mensaje del paciente.
- **Stock en automático**: el sistema descuenta solo lo que usa cada
  tratamiento; al final del día le pregunta al dentista quién vino y si usó
  algo de más; después de cada turno puede preguntar al momento; cada tanto
  pide un recuento para corregir diferencias; **avisa cuando algo está por
  acabarse**; y **arma y manda la lista de compra** pensando en los turnos
  que vienen, para salir a comprar pocas veces y llevar todo junto. (Los
  avisos programados están en borrador y apagados hasta la salida; el aviso de
  "se acaba" es un interruptor de cada consultorio, que se prende al arrancar.)

## Construido, falta la prueba final

Está hecho. Falta correrlo con mensajes reales (esa prueba usa crédito de
OpenAI y se hace una sola vez, antes de la salida). Se puede mostrar como
"ya está", aclarando que se está terminando de probar.

- **"Estoy demorado"**: el dentista avisa que viene atrasado y el sistema le
  avisa a los pacientes que siguen. Solo se avisa a los turnos dentro de la
  demora; el calendario no se mueve. Ya está publicado y conectado al asistente
  de los dentistas; probado sin OpenAI. Falta solo la parte con el bot en la
  prueba general.
- **Obra social**: el bot la pregunta una sola vez, la guarda, y en cada turno
  nuevo la confirma ("¿seguís con OSDE?") en vez de volver a preguntarla. Si el
  paciente cambia de obra social, se actualiza. Los valores de la clínica ya
  están definidos en el plan; falta cargarlos en el sistema, **publicar la pieza que guarda la obra social del
  paciente** (está armada pero nunca se puso en marcha), **conectarla al
  asistente de los pacientes** al activar esta función y probar.
- **Recuperar pacientes perdidos**: el que canceló y no volvió, el que no
  vino, el que hace mucho que no viene, y el que preguntó pero nunca sacó
  turno. El bot les escribe para que vuelvan, con una promo si la clínica
  quiere, y la clínica recibe un resumen por mes. (El costo de estos mensajes
  va incluido en el abono.) **Depende de:** que se publiquen las versiones
  nuevas del Cerebro y del Asesor (hoy en borrador), de que los mensajes
  salgan con plantilla de WhatsApp (con el integrador, todavía sin elegir) y,
  para el paciente que no vino, de que se prendan los avisos de cierre del
  día. Hoy esas piezas están apagadas.
- **Aviso al dentista cuando un paciente cambia o cancela un turno cercano**
  (dentro de las próximas 24 horas), para que no se entere al llegar.

## En construcción: entra antes de la salida

- **Elegir con qué dentista se da el turno** (clínica familiar o comercial) y
  **pasar a un paciente a otro dentista de la clínica**. Ya publicado: elegir
  dentista al sacar el turno (3/11) y la parte A de "reagendar con otro
  dentista" (12/11). Falta la parte B: hoy el bot ofrece "las 17 con otro
  dentista" pero después contesta "ese horario ya no está disponible"; se
  arregla en la próxima versión del Cerebro, ya validada en borrador. Falta
  probarla con el bot en la prueba general y publicarla. Además, la clínica
  todavía no contestó la pregunta D14 del cuestionario (no traba).

## En prueba, sin fecha

- **Atender en portugués (Brasil)**: el bot contesta en portugués solo a los
  números que se marquen (hoy, el del socio) y en español a todos los demás.
  Construido y publicado; el socio lo está probando como paciente. **Falta que
  un dentista de Brasil confirme algunos términos** (por ejemplo, cómo se dice
  "obra social" allá). No es parte de la salida: se ofrece como "lo estamos
  probando", sin fecha.

## Pospuesto

- **Turnos cada 30 minutos** (hoy son cada 15): se decide con la clínica,
  porque con 30 minutos los tratamientos de 45 dejan huecos.

## Todavía no: no prometerlo

Son ideas anotadas, sin construir. Si una clínica pregunta, la respuesta es
"está en el plan", no "lo tenemos".

- Panel web con la agenda, las charlas, el stock y estadísticas.
- Resumen mensual del stock en PDF.
