# Horario de atención configurable (en vez de hardcodeado) — HECHO (histórico)

> **Histórico (20/10).** Resuelto por el plan "Horario por dentista": el
> horario sale de la tabla `horarios_atencion`, una fila por franja y por
> dentista (`Archivo/Consultar disponibilidad/planes/2026-10-20.md`). Este
> archivo queda solo como antecedente.

Este archivo es solo referencia. No forma parte del plan activo (ver
`today's plan/latest.md`, flujo `Calendario`).

## Qué quedó pendiente

El Code "Calcular slots libres" del Trigger 1 (armado hoy, 2026-07-25)
define el horario de atención como una constante fija dentro del propio
código (`HORARIO_ATENCION`, objeto por día de semana, Lunes a Viernes
9:00–18:00, sábado/domingo cerrado) — decisión ya tomada y aprobada para
esta primera versión ("horario de atención hardcodeado por ahora", ver
`latest.md` sección 1).

Limitaciones de este approach que quedaron para más adelante:
- Es el **mismo horario para los 4 dentistas** — no contempla que un
  dentista atienda medio día o tenga días distintos a otro.
- Cualquier cambio (ej. la clínica extiende el horario, o cierra un feriado
  puntual) requiere editar el Code node en n8n, no algo que Dueño pueda
  tocar sin entrar al workflow.

## Próximo paso cuando se retome

1. Evaluar mover el horario de atención a una tabla en Supabase (ej.
   `horarios_atencion` con `dentista_id, dia_semana, hora_inicio,
   hora_fin`, o una versión más simple compartida entre todos si no hace
   falta por-dentista todavía).
2. Si se mueve a Supabase, agregar un Postgres previo al Code (mismo patrón
   que "Duración del tratamiento") que traiga el horario del
   `dentista_id` + día de semana de la `fecha` consultada, y que el Code
   lea ese resultado en vez de la constante `HORARIO_ATENCION`.
3. Contemplar feriados/excepciones puntuales (tabla aparte o columna) si en
   algún momento hace falta — no meterlo en el diseño hasta que sea un
   problema real.

## Actualización 2026-09-07 — el dato ya se está creando por otro plan

El plan `today's plan/agenda-dentista-y-preview-afectados.md` agrega, para
resolver un bug del pipeline 3 del Asesor Dentista, **columnas por dentista en
`clientes`**: `dias_atencion` (set de días de la semana), `hora_atencion_inicio`
y `hora_atencion_fin`. O sea, el punto 1 de arriba queda parcialmente resuelto
como efecto colateral — la config de agenda por dentista pasa a existir en la
base (en `clientes`, no en una tabla `horarios_atencion` aparte).

Lo que sigue pendiente para **este** archivo (el lado paciente / `Consultar
disponibilidad`, `O0HPAy2gzbT3uveh`, Code `Calcular slots libres`):
- Agregar un Postgres previo al Code que traiga `dias_atencion` /
  `hora_atencion_inicio` / `hora_atencion_fin` del `dentista_id` consultado, y
  que el Code use eso en vez de la constante `HORARIO_ATENCION` (y rechace
  fechas que caen en un día fuera de `dias_atencion`).
- Sigue sin cubrir feriados/excepciones puntuales (punto 3).

## Hallazgo 2026-09-10 — el bot no distingue "el dentista no está" de "sin huecos"

Detectado durante el retest de `plan maestro de mejora/ruteo-renegociacion-multiturno.md`
(escenario 5, ejecuciones 7783 / 7786 de `5ap95dap1xBGUVTw`). Como cliente pedí
turno con Dentista A (`dentista_id 9`) "para la semana que viene" — semana con
bloqueos de día completo en `bloqueos_agenda` (ids 42-45, 14-17/09). El bot:

- Ante "la semana que viene qué tenés?" (rango, sin día puntual) → **no llamó
  ninguna herramienta**; respondió de memoria "¿qué día te queda mejor?
  Atendemos martes, miércoles y jueves" (frase ungrounded).
- Ante "el miércoles" → llamó a `Consultar disponibilidad` para el 16/09 →
  `slots: []` (la query hace `UNION ALL` con `bloqueos_agenda`, y el bloqueo de
  día completo se solapa con todos los slots) → respondió *"no tengo horarios
  libres el miércoles 16"*.

**Causa:** un día tapado por `bloqueos_agenda` le llega al agente igual que un
día lleno de turnos — los dos son `slots: []`. La tool no devuelve ninguna
señal que distinga *"el dentista no atiende / está bloqueado"* de *"no hay
huecos"*. Y para un pedido por rango ("la semana que viene") no hay ninguna
consulta de bloqueos.

**Lo que haría falta (diseño, no ajuste):**
1. Que `Consultar disponibilidad` —o una tool nueva de bloqueos por rango—
   devuelva algo tipo `{ dentista_no_disponible: true, motivo, desde, hasta }`
   cuando el día/rango pedido está cubierto por `bloqueos_agenda`.
2. Regla en el prompt del Cerebro (pipeline de agendar): si la tool marca al
   dentista como no disponible, decirlo directo ("Dentista A esa semana no está") y
   ofrecer otro dentista o una fecha posterior, en vez de "no hay horarios" o
   preguntar qué día.

Se decidió (2026-09-10) anotarlo acá y **no** frenar el retest de ruteo. Cuando
se retome, va junto con el wire de `dias_atencion` de arriba — mismo Code node.


## Actualización 2026-10-12 — antes de la salida (plan a crear)

El cuestionario de la clínica pide el horario de cada dentista, con más de una
franja por día si corta al mediodía o cambia según el día (pregunta B4 de
`today's plan/cuestionario-clinica.md`). Por el principio de Dueño del 12/10
(la respuesta de la clínica solo cambia valores), esto tiene que estar hecho
**antes de la salida**. Hoy el horario está copiado en 5 lugares sin conexión
entre sí:
- el marcador `{{HORARIO}}` de los prompts;
- la constante del Code `Calcular slots libres`
  (`nodos/4-Compartidas/Consultar disponibilidad/05-calcular-slots-libres.md`);
- texto escrito a mano en `prompt-cerebro.md` (líneas ~681-684);
- texto escrito a mano en `prompt-asesor-dentista.md` (líneas ~668-671), y
  la regla 11 de Renegociación;
- las columnas `clientes.dias_atencion` y `hora_atencion_inicio/fin`, que
  guardan una sola franja por dentista (hoy, el horario de Dentista A copiado
  en los 4).

El plan tiene que dejar una sola fuente (la base, por dentista y con varias
franjas) y que los turnos libres del paciente la lean. Se crea en una
conversación aparte.

## Actualización 2026-10-05 — parte del panel central

Es un ejemplo del eslabón 4 del panel central: los datos de la clínica tienen que vivir en la base y no escritos dentro de un nodo, para que el alta por cuestionario y el panel funcionen. Ver `panel-central.md`, secciones 3 y 8.
