# Qué hace el sistema: lista para vender

> Tema 19 de `today's plan/ideas-de-reuniones.md`. Lo arma Dueño (con Claude)
> con lo que el sistema hace **de verdad** al 25/10; el socio elige el orden y
> los argumentos. Sin jerga a propósito: es para hablar con clínicas.
>
> **Para revisar Dueño antes de pasárselo al socio:**
> 1. Que cada punto de "Funciona hoy" sea algo que viste andar. Lo armé desde
>    los planes cerrados y el mapa del sistema, no probándolo de nuevo.
> 2. Los ejemplos de recordatorios ("el día anterior y 2 horas antes") son
>    ejemplos: la clínica elige.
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
  está ocupado.
- **Respeta el horario de cada dentista**: los días y horas que atiende cada
  uno, y los días que no viene.
- **Si el horario pedido no está, ofrece otro**: otra hora, otro día u otro
  dentista que haga ese tratamiento a esa hora.
- **Contesta las preguntas de siempre**: horario de la clínica, dirección,
  qué dentistas hay, qué tratamientos hacen, cuánto dura cada uno y cuánto
  sale (si la clínica carga los precios; puede dar un precio fijo o un
  "desde… hasta…").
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
  - el sistema descuenta solo lo que usa cada tratamiento;
  - avisa cuando algo está por acabarse;
  - arma la lista de compra pensando en los turnos que vienen, para salir a
    comprar pocas veces y llevar todo junto;
  - hay una planilla de Google siempre al día para mirarlo de un vistazo.

## Listo, se prende el día que arranca la clínica

Está construido y probado; queda apagado a propósito hasta la salida.

- **Recordatorios de turno al paciente**, en la cantidad y el horario que
  elija la clínica (por ejemplo, el día anterior y 2 horas antes).
- **Stock en automático**: al final del día le pregunta al dentista quién vino
  y si usó algo de más; después de cada turno puede preguntar al momento; cada
  tanto pide un recuento para corregir diferencias; y manda la lista de compra
  sola.

## En la prueba final, antes de la salida

- **Recuperar pacientes perdidos**: el que canceló y no volvió, el que no
  vino, el que hace mucho que no viene, y el que preguntó pero nunca sacó
  turno. El bot les escribe para que vuelvan, con una promo si la clínica
  quiere, y la clínica recibe un resumen por mes. (Estos mensajes los cobra
  WhatsApp aparte; se le cobran a la clínica.)
- **Aviso al dentista cuando un paciente cambia o cancela un turno cercano**
  (dentro de las próximas 24 horas), para que no se entere al llegar.

## En construcción: entra antes de la salida

Decisión de Dueño (26/10): estas cuatro tienen que estar el día que arranca la
clínica. Todavía no están construidas (plan `today's plan/reunion-y-salida.md`,
parte 8).

- Guardar la obra social del paciente una sola vez.
- Turnos cada 30 minutos (si la clínica lo elige).
- "Estoy demorado": avisar a los pacientes que siguen.
- Derivar a un paciente a otro dentista de la clínica.

## Todavía no: no prometerlo

Son ideas anotadas, sin construir. Si una clínica pregunta, la respuesta es
"está en el plan", no "lo tenemos".

- Panel web con la agenda, las charlas, el stock y estadísticas.
- Atender en portugués.
- Resumen mensual del stock en PDF.
