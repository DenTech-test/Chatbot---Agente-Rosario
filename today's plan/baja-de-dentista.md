> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 1. Planificar — borrador escrito el 18/11 (Opus, sesión delegada), con la revisión de Codex de las decisiones ya incorporada (8 hallazgos, solo archivos); **esperando las respuestas de Dueño** a `## Preguntas para Dueño`. El encargo nodo por nodo se escribe después de esas respuestas (cambia según la pregunta 1 y 2).
> - [ ] 1 Planificar (falta: respuestas de Dueño, encargo, revisión de Codex del encargo, OK)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Depende de:** `dentistas-desde-la-base.md` (tema 11 a) **construido y publicado entero**, tanda 2 incluida (el Cerebro lee los dentistas de la base). Sin eso, cada baja sigue siendo además un cambio de prompt.
> **Workflows que toca (updatedAt leído el 18/11; se vuelven a leer al escribir el encargo):** `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`, 2026-11-15T05:40:02.581Z, borrador con la tanda 1 de (a) sin publicar) · `Agendar turno` (`mzjO31ZGj9opz0d4`, 2026-11-15T05:40:08.947Z, ídem) · `Reagendar turno` (`ffX2QZ5G98mx0J4U`, 2026-11-12T03:14:01.346Z) · `Enviar recordatorios de turnos` (`I8WHgH3sbXWp5EE8`, 2026-10-16T20:54:59.222Z) · `Barrido de turnos sin confirmar` (`E4G8z2LvH7jl2XnI`, 2026-11-01T01:38:43.175Z) · `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, 2026-11-09T19:32:33.724Z) · `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-11-09T19:32:34.996Z) · `Avisar derivación a dentista` (`pU7IB0AHZpsh0brO`, **2026-11-19T02:35:54.379Z: cambió hoy, otra sesión lo está tocando**) · workflow nuevo `Procesar bajas de dentistas` · según la pregunta 2: `Renegociación de turno` (`qaIjHARdOqVI2nIt`, 2026-11-10T11:23:49.222Z) y su prompt, más el ruteo del Cerebro · `Cerebro del agente` (`5ap95dap1xBGUVTw`, solo texto de ejemplos, ver decisión 10).
> **Base:** migración nueva (el número libre al construir; hoy la 0005 de historias clínicas está escrita y sin aplicar): tabla `bajas_dentistas` + valor `ex_dentista` en `clientes.rol`.

# La baja de un dentista (tema 11 b)

## Contexto

Tema 11 de `ideas-de-reuniones.md`. La parte (a), "Dentistas desde la base",
ya tiene plan con OK (`dentistas-desde-la-base.md`): sumar un dentista pasa a
ser cargar filas. Este plan es lo contrario: qué pasa cuando un dentista
**deja la clínica**. Hoy no hay nada diseñado (`manual-instalacion.md`,
`### 3.2 Se va un dentista`, dice "sin diseñar").

Ejemplo para todo el plan: Dentista B avisa el 1/12 que su último día es el
19/12. Tiene 30 turnos confirmados después del 19/12.

**Qué pasa hoy si no se hace nada** (leído en n8n y la base el 18/11):

| Pieza | Qué pasa hoy | Riesgo |
|---|---|---|
| Acceso por WhatsApp | El Cerebro manda al Asesor a todo número con `rol = 'dentista'` (`If es dentista`) | Ya fuera de la clínica, sigue viendo y cambiando su agenda, y buscando pacientes por nombre |
| Turnos futuros | Siguen a su nombre | Los pacientes llegan y no está |
| Turnos nuevos | Los pacientes pueden sacar turno con él después del 19/12 mientras sus horarios estén cargados | Más turnos para mover |
| Renegociación | El prompt dice "nunca ofrezcas cambiar de dentista" (`prompt-renegociacion-turno.md`) | Bloquear su agenda no sirve: la renegociación solo puede ofrecer otra fecha **con él** |
| Avisos de cambios | `Avisar cambio al dentista` busca al dentista del turno **sin mirar el rol** | Al mover sus turnos le llegan avisos por WhatsApp |
| Derivaciones | `Avisar derivación a dentista` elige "el dentista del paciente" (próximo turno o el último) y filtra `rol = 'dentista'` | Si sigue como dentista, la consulta le llega a él; si se le cambia el rol, la consulta no le llega a nadie (0 filas) |
| Stock | Las preguntas de insumos van a los dentistas de cada consultorio (`rol = 'dentista'` + `consultorio_id`) | Siguen llegándole; si era el único de su consultorio, al sacarlo no le llegan a nadie |
| Recordatorios | `Enviar recordatorios de turnos` elige por el turno, sin mirar el rol | Un turno suyo sin resolver se le recuerda al paciente |
| Precios | `Consultar precios` no mira rol ni visibilidad | Su precio propio sigue entrando en el rango que se le dice al paciente |
| Chatwoot | Es agente de la cuenta | Puede leer todas las charlas de la clínica |
| Google Calendar | Su calendario está compartido con su mail personal | Sigue viendo nombres de pacientes |
| Prompt | Los ejemplos de estilo nombran a "Dentista A" y "Dentista B" (lo dejó anotado el plan a) | Si se va A, el bot puede usar su nombre de ejemplo |

Lo que **ya está resuelto** y se aprovecha:
- `Reagendar turno` ya sabe pasar un turno a **otro dentista** (nodos
  `¿Cambia de dentista?` → `Call 'Agendar turno'` → `Call 'Cancelar turno'`):
  crea el turno nuevo, cancela el viejo, mueve el evento de Calendar y, si
  algo sale a medias, avisa por Telegram. Verificado en n8n el 18/11.
- `Avisar al paciente` manda un WhatsApp y lo guarda en el historial y la
  memoria del Cerebro: si el paciente contesta, el Cerebro sabe de qué se
  habla.
- "El dentista de siempre" (`asignar-dentista.md`, decisión 1) ya ignora a
  los dentistas con `mostrar_a_pacientes = false`.
- Con (a), el Cerebro, `Consultar disponibilidad` y `Agendar turno` solo
  ofrecen dentistas visibles.
- La fila del dentista **no se borra** nunca: la nombran turnos, historial,
  stock y (con el plan de historias clínicas) los registros clínicos.

## Alcance

**Incluido:**
- Base: tabla `bajas_dentistas` (la "orden de baja": quién y su último día) y
  el valor `ex_dentista` para `clientes.rol`.
- Freno de fechas: después del último día no se le dan turnos nuevos
  (`Consultar disponibilidad`, `Agendar turno`, `Reagendar turno`, `Agendar
  turno (dentista)`, `Reagendar turno (dentista)`).
- Que pasar un turno a otro dentista a la misma hora no choque contra el
  propio turno viejo (decisión 6, a confirmar).
- Recordatorios y barrido de stock de los turnos que quedan (decisión 9b).
- Workflow nuevo `Procesar bajas de dentistas` (programado, una vez por día):
  resuelve sus turnos futuros y, el día después del último, le corta el
  acceso.
- Arreglo de `Avisar derivación a dentista` para que nunca elija a un
  dentista que se fue.
- Según la pregunta 2: modo "baja" de la renegociación (puede ofrecer otros
  dentistas).
- Ejemplos del prompt sin nombres de dentistas.
- Al cerrar: `manual-instalacion.md` 3.2 reescrito, `guia-instalacion-cliente.md`
  ("avísennos si se va un dentista"), `pruebas/casos.md`, permisos de
  `claude_pruebas` en la tabla nueva.

**Explícitamente fuera:**
- Que la baja la cargue la clínica desde el bot o el panel web: se deja la
  tabla lista; hoy la carga el técnico con `db.py`. Va con el rol de
  administrador (plan maestro del Asesor, fase 2) o el panel.
- Licencias o vacaciones: eso ya es `bloqueos_agenda` + renegociación. La
  baja es definitiva.
- Que el bot conteste "el Dr. X ya no atiende acá" cuando un paciente lo
  pide por nombre: con (a) simplemente no figura y el bot ofrece a los que
  están. Queda como mejora si aparece en la práctica.
- Borrar datos del dentista (turnos, historial, movimientos de stock,
  historias clínicas): se guardan siempre.
- Que vuelva a la clínica: se hace a mano (rol a `dentista`, horarios, ver
  3.1 del manual).

## Decisiones (con el porqué)

### 1. La baja es una fila en una tabla nueva, `bajas_dentistas`

```
bajas_dentistas
  id            bigint identity primary key
  dentista_id   bigint not null references clientes(id)
  ultimo_dia    date not null          -- último día que atiende (ese día atiende)
  estado        text not null default 'programada'
                check (estado in ('programada','turnos_resueltos','cerrada','anulada'))
  texto_aviso   text                   -- motivo para el paciente; vacío = texto por defecto
  resumen       jsonb                  -- qué hizo el proceso con cada turno
  created_at, turnos_resueltos_at, cerrada_at  timestamptz
  unique: un solo registro no anulado por dentista
```

**Por qué:** la clínica suele saberlo con semanas de anticipación y el
dentista sigue atendiendo hasta su último día. Con una fecha guardada, el
sistema hace cada cosa en su momento sin que nadie tenga que acordarse
(frenar turnos nuevos desde ya, mover los turnos, cortar el acceso al día
siguiente). Una tabla y no una columna en `clientes` porque guarda también
el estado y el resumen de lo hecho, y deja el registro de cada baja. Si el
dentista se arrepiente antes de que corra el proceso, `estado = 'anulada'` y
no pasa nada.

### 2. Cortar el acceso es cambiar el rol a `ex_dentista`

El día después de `ultimo_dia`, el proceso hace en `clientes`:
`rol = 'ex_dentista'`, `mostrar_a_pacientes = false`, `aviso_cambios_horas = 0`,
`chatwoot_agent_id = null`; borra sus filas de `horarios_atencion` y de
`precios_tratamientos`, y pone `activa = false` en sus filas de
`obras_sociales` (las que tienen su `dentista_id`).

El corte **no espera** a que se hayan resuelto los turnos: corre para toda
baja no anulada con `ultimo_dia` ya pasado, aunque el paso de los turnos haya
fallado (revisión de Codex, 18/11). El acceso de alguien que ya no está en la
clínica no puede depender de que otra cosa haya salido bien.

**Por qué:** casi todo el sistema elige a los dentistas con `rol =
'dentista'` (Cerebro → Asesor, espera corta de Recepción, las 6 consultas de
stock, derivaciones, la lista de dentistas de (a)). Un valor nuevo los saca a
todos de una vez, sin tocar esos workflows. Se descartaron:
- **Pasarlo a `cliente`:** aparecería en `Buscar paciente por nombre` del
  Asesor y en las listas de recuperar pacientes, mezclado con pacientes.
- **Una columna "activo" y filtrar en cada consulta:** son más de 15
  consultas en una decena de workflows; una que se olvide deja un agujero.
- Horarios, precios propios y obras sociales propias son configuración (se
  vuelven a cargar si vuelve). Los precios se borran porque `Consultar
  precios` no mira el rol ni la visibilidad: sus filas seguirían entrando en
  el rango "desde/hasta" que el bot le dice al paciente.
- `aviso_cambios_horas = 0` corta los avisos de `Avisar cambio al dentista`,
  que no mira el rol.

Si después escribe al bot, el Cerebro lo atiende como a cualquier paciente
(el `If es dentista` solo mira `dentista`). Es lo razonable: puede ser
paciente. No hace falta construir nada para eso.

### 3. Desde que se carga la baja, no se dan turnos nuevos después del último día

`Consultar disponibilidad` no devuelve horarios de ese dentista para fechas
posteriores a `ultimo_dia` (tampoco en `slots_en_otros` ni
`hora_deseada_en_otros`, cuando él es "otro dentista"); `Agendar turno`,
`Reagendar turno` (el camino sin cambio de dentista, que valida por su cuenta
en `Revalidar slot libre`), `Agendar turno (dentista)` y `Reagendar turno
(dentista)` rechazan una fecha posterior con un motivo nuevo
(`dentista_no_atiende_esa_fecha`), sin tocar el turno ni Calendar.

**Por qué:** si no, mientras el proceso mueve los 30 turnos, entran turnos
nuevos que habría que volver a mover. Va en las herramientas y no en el
prompt, como el resto de las reglas de sí o no contra la base (la regla de la
casa, patrón de obra social y de (a)). `Consultar disponibilidad` la usan el
Cerebro, el Asesor y la Renegociación, así que los tres quedan cubiertos con
un solo cambio. Las de agendar se frenan también porque el Asesor del propio
dentista agenda sin pasar por la consulta.

### 4. Un workflow programado hace el trabajo, una vez por día

`Procesar bajas de dentistas` (programado a la mañana, zona horaria de la
clínica en Settings, como los demás crons):
1. **Bajas no anuladas con `ultimo_dia` ya pasado y sin cerrar:** corta el
   acceso (decisión 2). Va primero: si la baja se cargó tarde, así el
   dentista ya tiene `aviso_cambios_horas = 0` cuando se cancelan sus turnos
   y no le llegan avisos.
2. **Bajas `programada`:** resuelve los turnos confirmados posteriores a
   `ultimo_dia` (cómo, según la pregunta 1). Cada turno se procesa por
   separado: si uno falla, se anota en `resumen` y se sigue con el próximo.
   Pasa a `turnos_resueltos` solo si ninguno quedó con falla; si no, sigue
   `programada` y al día siguiente se reintentan **solo** los que fallaron
   (un turno ya pasado no se vuelve a pasar, un aviso ya mandado no se
   repite).
3. Una baja con el corte hecho y los turnos resueltos pasa a `cerrada`.
4. **Al final, un Telegram al técnico** con el resumen: cuántos turnos se
   pasaron, cuántos quedaron en conversación, cuáles tienen problema, y la
   lista de lo que es a mano (decisión 8).

Si la baja se carga el mismo día o tarde (se fue de golpe), los pasos 1 y 2
corren en la misma pasada.

**Por qué:** el técnico solo carga una fila; el resto es automático
(autonomía con revisión). Un cron diario en vez de dispararlo al cargar la
fila porque hoy la fila se carga con `db.py` y no hay quién dispare nada;
además así se reintenta solo al día siguiente si algo falló. Los mensajes a
los pacientes salen **espaciados** (una espera entre uno y otro), porque 30
mensajes iniciados por el bot de golpe es justo lo que puede hacer que
WhatsApp marque el número.

### 5. Qué turno se mueve y cuál no

Entran los turnos `confirmado` del dentista con fecha posterior a
`ultimo_dia`. Se saltean (y van al resumen) los que tienen una renegociación
`pendiente`: hay una charla abierta con ese paciente y no se le cruza otra.

**Por qué:** el día del `ultimo_dia` todavía atiende. Los turnos con
renegociación abierta son pocos y meterse en esa charla puede confundir al
paciente; mejor que los mire una persona.

### 6. A qué dentista se pasa un turno

Un candidato tiene que: estar visible (`mostrar_a_pacientes`), hacer el
tratamiento (`dentistas_tratamientos`, de a), tomar la obra social del turno
si la clínica las separa por dentista, y tener libre **el mismo día y la misma
hora**. Si hay varios, el que tiene menos turnos ese día; si empatan, el de
`id` más bajo.

**Por qué:** mismo día y hora es lo único que se puede decidir sin preguntarle
al paciente. "Menos turnos ese día" reparte la carga entre los que quedan. Las
tres primeras condiciones ya las chequea `Agendar turno` (por donde pasa
`Reagendar turno`), así que si el proceso elige mal, la herramienta lo frena
en vez de dar un turno equivocado. Un candidato que tiene su propia baja con
`ultimo_dia` anterior a la fecha del turno no cuenta (lo frena la decisión 3).

**Hueco a confirmar en n8n antes del encargo (revisión de Codex):**
`Revalidar slot libre` de `Agendar turno` cuenta los turnos confirmados de
los compañeros del consultorio y no excluye el turno que se está pasando.
Como `Reagendar turno` crea el nuevo **antes** de cancelar el viejo, pasar un
turno a otro dentista del mismo consultorio a la misma hora puede chocar
contra el propio turno viejo. Si se confirma, `Reagendar turno` le pasa a
`Agendar turno` el id del turno viejo para que no lo cuente (y solo ese: los
demás turnos superpuestos siguen frenando). Es también un bug de hoy, para
cualquier "reagendar con otro dentista a la misma hora".

### 7. El aviso al paciente usa un texto con valores de la clínica

Lo manda `Avisar al paciente`, en el idioma del paciente (`clientes.idioma`).
El motivo sale de `texto_aviso` y, si está vacío, del texto por defecto: "ya
no va a atender en la clínica desde el <día siguiente al último>". Ejemplo
(pasado): "Hola Ana, te escribo de {{NOMBRE_CLINICA}}. Dentista B ya no va a
atender en la clínica desde el 20/12. Tu turno del martes 6/1 a las 10 sigue
igual, ahora con Dentista C. Si preferís otro día o cancelarlo, respondeme
por acá."

**Por qué:** cómo se cuenta una salida es decisión de la clínica (puede no
querer decir nada más, o puede ser un tema delicado si el dentista se lleva
pacientes). Queda como valor que la clínica elige, con un defecto neutro y
honesto. Nunca dice a dónde se va el dentista. El paciente que contesta cae
en el Cerebro, que ya sabe reagendar o cancelar, y ve el aviso en su memoria.

### 8. Lo que queda a mano, en la lista del técnico

El Telegram del cierre (decisión 4, paso 3) recuerda:
- sacarlo como agente de la cuenta de Chatwoot y reasignar sus charlas;
- dejar de compartir su calendario de Google con su mail (el calendario se
  conserva: tiene el historial);
- si era el único dentista de su consultorio (`consultorio_id`), que la
  clínica diga a quién le llegan las preguntas de stock;
- marcar la letra como "se fue" en `config/datos-clinica.local.md` (la letra
  no se reusa, ya lo dice 3.1).

**Por qué:** Chatwoot y Google no tienen hoy conexión de escritura desde el
sistema para esto, y son pocas acciones, una vez por baja. El stock es dato
de la clínica. Que el aviso salga solo evita que se olviden: Chatwoot es el
más importante, porque ahí se leen todas las charlas.

### 9. `Avisar derivación a dentista`: nunca elegir a uno que se fue

Si "el dentista del paciente" (próximo turno o el último) ya no es `dentista`
o no está visible, la consulta se avisa como si el paciente no tuviera
dentista: a todos los dentistas activos.

**Por qué:** hoy, con el rol cambiado, la consulta no le llegaría a nadie (la
consulta elige al dentista y después filtra por rol, y queda vacía). Es el
mismo criterio de "el dentista de siempre" de `asignar-dentista.md`, así las
dos definiciones siguen siendo una. **Ojo:** el workflow cambió el 19/11
(otra sesión). El encargo se escribe sobre lo que haya en ese momento.

### 9b. Recordatorios y cierre de stock de los turnos que quedan

- `Enviar recordatorios de turnos` elige por `turnos.dentista_id` sin mirar
  el rol ni la baja. Si un turno posterior al último día queda sin resolver
  (salteado, o en la lista de la clínica), le llegaría al paciente un
  recordatorio con alguien que ya no atiende. Cambio: no recordar turnos de
  un dentista con baja si la fecha es posterior a `ultimo_dia`; esos turnos
  van en el Telegram de cada día hasta que se resuelvan.
- `Barrido de turnos sin confirmar` y los demás crons de stock eligen
  dentistas con `rol = 'dentista'`. Si al cortar el acceso quedan turnos de
  sus últimos días sin cerrar, ya no se descuentan los insumos. Cambio: el
  barrido automático (el que cierra sin preguntar) también toma los turnos
  de un `ex_dentista` hasta su `ultimo_dia`, sin mandarle mensajes. Se
  confirma contra el workflow real al escribir el encargo.

**Por qué:** son las dos piezas que siguen mirando turnos viejos del dentista
después del corte (revisión de Codex, 18/11). Sin esto, el paciente recibe un
aviso equivocado o el stock queda corrido.

### 10. Los ejemplos del prompt sin nombres de dentistas

Los ejemplos de estilo del Cerebro (la `capa` pt-BR y algunos pasos del
`systemMessage`) que dicen "Dentista A" o "Dentista B" pasan a decir "la
dentista" / "el dentista" sin nombre.

**Por qué:** `armar-prompt.py` cambia "Dentista A" por el nombre real de la
ficha. Si A se va, el prompt seguiría usando su nombre como ejemplo, y el
modelo a veces copia los ejemplos. Sin nombre no hay nada que mantener en
cada baja. Es un cambio de prompt chico; ver la pregunta 4 para cuándo se
hace.

### 11. Tamaño L

Toca la base (tabla nueva y un valor nuevo del rol), un workflow nuevo y al
menos 5 existentes. Construye Codex en tandas, por escalones que se
encadenan: base → frenos y derivación → workflow nuevo → (si va) modo baja de
la renegociación → ejemplos del prompt.

**Por qué:** cada escalón usa lo del anterior (el freno necesita la tabla; el
proceso necesita el freno para que no entren turnos nuevos mientras mueve).

## Preguntas para Dueño

### Pregunta 1 — Qué hacer con los turnos que tiene después de su último día

**El problema:** Dentista B tiene 30 turnos después del 19/12. Alguien tiene
que avisarle a esos 30 pacientes y darles otro turno.

| Opción | Qué pasa | En números (30 turnos) |
|---|---|---|
| **a) Pasar y avisar** | El sistema pasa cada turno a otro dentista **mismo día y hora** si alguno puede, y le avisa al paciente que sigue igual con otro dentista (puede responder si prefiere otro día o cancelar). Los que no se pueden pasar van a la pregunta 2 | Si 18 se pueden pasar, 18 pacientes no tienen que hacer nada; quedan 12 |
| b) Preguntar primero | Nada se mueve solo: a los 30 se les escribe ofreciendo otro dentista u otro día; el que no contesta en 72 h pierde el turno (como la renegociación de hoy) | Si 1 de cada 5 no contesta, 6 pacientes quedan sin turno |
| c) A mano | El sistema manda la lista de los 30 a la clínica y la recepción llama | Una tarde de llamadas; nada que construir en este punto |

**Recomendación: a).** Es lo que menos le cuesta al paciente y a la clínica,
y respeta al paciente porque le deja la puerta abierta para cambiar. b) es más
prolija pero hace perder turnos a los que no leen; c) contradice la idea de
que el sistema resuelva solo, aunque es lo más barato.

### Pregunta 2 — Los turnos que no se pueden pasar a la misma hora (solo si la 1 es a)

**El problema:** los 12 que quedan son, por ejemplo, conductos que solo hace
otro dentista y ese día no atiende, o horarios donde nadie está libre.
Necesitan otro día, y eso solo lo puede elegir el paciente.

| Opción | Qué pasa | Costo |
|---|---|---|
| **a) Renegociación en modo baja** | El bot le escribe a cada uno (como la renegociación de hoy) pero puede ofrecerle otros dentistas y otras fechas; si en 72 h no contesta, se cancela y se le avisa | Más que un cambio de prompt: hoy la Renegociación consulta disponibilidad **solo** con el dentista del turno y reagenda sin poder cambiarlo, y el Cerebro tiene que pasarle el modo en cada respuesta (columna nueva en `renegociaciones_activas`). Además tiene que consultar con `cliente_id` para que corra el freno por tratamiento de (a). Son 3 workflows + prompt, con pruebas con crédito de OpenAI |
| b) Lista a la clínica | El Telegram del resumen trae esos 12 con teléfono, y la recepción los llama | Nada que construir; 12 llamadas por baja |
| c) Cancelar y avisar | Se cancelan y el mensaje invita a escribir para sacar otro turno | Lo más simple; el paciente que no escribe se pierde sin que nadie lo note |

**Recomendación: b) para la primera baja, a) después.** a) cierra el
circuito sin depender de que alguien llame, pero cuesta casi tanto como el
resto del plan junto (3 workflows más y pruebas con crédito). Con una sola
clínica y bajas que pasan una o dos veces al año, 12 llamadas son poco; si en
la práctica salen muchas más, o con varias clínicas, a) se suma después sin
rehacer nada (el proceso ya deja esos turnos separados en `resumen`). Si
Dueño prefiere que el sistema resuelva todo desde el día uno, a).

### Pregunta 3 — Quién carga la baja, por ahora

**El problema:** alguien tiene que escribir "Dentista B, último día 19/12" en
la tabla.

- **a) El técnico, con `db.py`, cuando la clínica avisa** (recomendada): no
  hay que construir nada más y es una fila por baja, pocas veces al año.
- b) La clínica, desde el Asesor (un dentista administrador escribe "B se va
  el 19/12"): necesita el rol de administrador, que todavía no existe (fase 2
  del plan maestro del Asesor).

**Recomendación: a) ahora**, b) cuando exista el rol de administrador o el
panel.

### Pregunta 4 — Cuándo se hace el cambio de los ejemplos del prompt (decisión 10)

**El problema:** el texto a tocar está en el mismo lugar que la v47 del plan
(a), que todavía no se construyó (espera a la prueba general).

- **a) Sumarlo a la v47 de (a)** (recomendada): una sola prueba con crédito
  y una sola publicación del Cerebro en vez de dos. Agrega 3-4 reemplazos de
  texto al encargo de (a).
- b) Dejarlo para este plan: (a) queda como está, y el Cerebro se prueba y
  publica otra vez cuando se construya la baja.

## Próximos pasos

1. Dueño contesta las preguntas 1-4.
2. Claude escribe el encargo con esas respuestas, releyendo cada workflow en
   n8n (sobre todo `Avisar derivación a dentista`, que cambió el 19/11, y los
   dos de (a) cuando estén publicados).
3. Codex revisa el plan y el encargo (solo lectura); se incorpora lo que
   encuentre.
4. OK de Dueño → etapa 2, **después** de que (a) esté publicado entero.

Escalones de la construcción (se encadenan sin pausa una vez aprobados):

| Escalón | Qué | Quién |
|---|---|---|
| 0 | Migración (tabla + valor del rol) y permisos de `claude_pruebas` en la tabla nueva | Claude, con OK de Dueño (`apply_migration`) |
| 1 | Frenos de fecha en las 5 herramientas, turno viejo excluido al pasar (si se confirma), arreglo de la derivación, recordatorios y barrido de stock | Codex |
| 2 | Workflow `Procesar bajas de dentistas` (apagado hasta probarlo) | Codex |
| 3 | Modo baja de la renegociación (si la pregunta 2 es a) | Codex (prompt con `armar-prompt.py`) |
| 4 | Ejemplos del prompt sin nombres (si la pregunta 4 es b) | Codex |

**Mientras tanto, si un dentista se va antes de que esto exista** (plan de
emergencia, para el manual 3.2): `aviso_cambios_horas = 0` y borrar sus
horarios (así no entran turnos nuevos); pasar cada turno futuro con
`Reagendar turno` a otro dentista por `ZZ Probar sub-workflow` y avisar con
`Avisar al paciente`; el día después, aplicar solo el escalón 0 (la
migración, que es corta y no depende de nada) y hacer a mano el corte de la
decisión 2 con `db.py`, más los pasos a mano de la decisión 8. Lo único que
queda sin cubrir es la derivación (decisión 9): hasta el escalón 1, una
consulta de un paciente suyo no le llega a nadie por WhatsApp y hay que
mirarla en Chatwoot. Se prueba recién cuando haga falta.

## Verificación

Casos nuevos (con el dentista de prueba 36 y contactos de prueba de
`probar.py`; nada real). Hora de inicio en UTC al empezar.

| # | Preparación | Qué se hace | Resultado esperado | Qué queda en la base |
|---|---|---|---|---|
| B1 | Baja de 36 con `ultimo_dia` = mañana | `Consultar disponibilidad` para 36, mañana y pasado | Mañana: horarios normales. Pasado: sin horarios de 36 | Nada |
| B2 | Ídem | `Agendar turno` con 36 pasado mañana | `disponible: false`, motivo `dentista_no_atiende_esa_fecha` | Ningún turno nuevo |
| B3 | Ídem | `Agendar turno (dentista)` como 36, pasado mañana | Rechazo con el mismo motivo | Ídem |
| B4 | 3 turnos de 36 después del último día: uno que otro dentista puede tomar a esa hora, uno que nadie puede tomar, uno con renegociación `pendiente` | Correr `Procesar bajas de dentistas` (prueba con `test_workflow`, mensajes solo a contactos de prueba) | 1.º pasado a otro dentista y aviso al paciente; 2.º según la pregunta 2; 3.º salteado. Telegram con el resumen | 1.º: turno nuevo con el otro dentista, viejo `cancelado`, `modificado_por` completo, evento movido de calendario, aviso en `mensajes_historial`. Baja en `turnos_resueltos` con `resumen` |
| B5 | B4 terminado, `ultimo_dia` ya pasado | Correr el proceso otra vez | Corte de acceso y Telegram con la lista a mano | 36: `rol = 'ex_dentista'`, `mostrar_a_pacientes = false`, `aviso_cambios_horas = 0`, sin `horarios_atencion`. Baja `cerrada` |
| B6 | B5 | Desde el número de prueba de 36: "qué turnos tengo mañana" | Lo atiende el Cerebro como paciente, no el Asesor | Sin cambios en turnos |
| B7 | Paciente de prueba cuyo último turno era con 36 | Pide hablar con su dentista (derivación) | La consulta les llega a todos los dentistas activos | Nota privada en Chatwoot |
| B8 | Baja `anulada` antes del proceso | Correr el proceso | No hace nada | Sin cambios |
| B9 | B5 | Correr los crons de stock con `test_workflow` (pinData) | 36 no aparece en "Dentistas a revisar"; el barrido automático sí cierra un turno suyo del último día que quedó sin cerrar, sin mandarle mensaje | Movimientos de stock del turno de prueba |
| B10 | Baja de 36 con `ultimo_dia` = mañana; turno de 36 pasado mañana | `Reagendar turno` (mismo dentista) a otra hora de pasado mañana | Rechazo `dentista_no_atiende_esa_fecha` | Turno y evento de Calendar sin cambios |
| B11 | Turno de 36 y otro dentista del **mismo consultorio** libre a esa hora | Pasarlo con `Reagendar turno` a la misma hora | Pasa (no choca contra el turno viejo); con un tercer turno superpuesto real, sí rechaza | Un turno nuevo, el viejo `cancelado` |
| B12 | B4 con el aviso al paciente forzado a fallar en el 1.º turno | Correr el proceso, arreglar, correr otra vez | 1.ª corrida: el 1.º queda con falla en `resumen` y el 2.º se procesa igual; baja sigue `programada`. 2.ª: solo se reintenta el aviso, el turno no se vuelve a pasar | Un solo turno nuevo; un solo aviso |
| B13 | Candidato con su propia baja anterior a la fecha del turno | Correr el proceso | No se elige a ese candidato | Nada con él |
| B14 | Turno de 36 posterior a la baja que quedó sin resolver | Correr `Enviar recordatorios de turnos` (prueba con pinData) | No sale recordatorio para ese turno; figura en el Telegram | Nada |
| B15 | Baja cargada con `ultimo_dia` = ayer (se fue de golpe) | Correr el proceso | Primero el corte, después los turnos: a 36 no le llega ningún aviso de cambio | Como B4 + B5 |
| B16 | 36 con un precio propio cargado | Después de B5, "cuánto sale una limpieza" como paciente | El rango no incluye su precio | Sin filas de 36 en `precios_tratamientos` |

**Lo que no se puede romper:** `pruebas/casos.md` **entero** (es L);
sacar, cancelar y reagendar turno 2-3 veces cada uno; reagendar con otro
dentista (el proceso lo usa); bloqueo de agenda + renegociación de hoy (no
debe ofrecer otro dentista fuera del modo baja); "el dentista de siempre"
(`asignar-dentista.md`); freno por tratamiento de (a).

**Limpieza:** con `db.py`, turnos y eventos de prueba, renegociaciones de
prueba, la fila de `bajas_dentistas` y volver 36 a `rol = 'dentista'`,
`aviso_cambios_horas`, `chatwoot_agent_id`, sus horarios, precios y obras
sociales como estaban (anotarlos antes de B5).

## De dónde salen los datos de este plan

Sin archivo `-proceso.md` aparte: es corto. Leído el 18/11 en solo lectura:
restricciones y claves foráneas de `clientes` en Supabase (todas sin borrado
en cascada salvo `horarios_atencion`, `dentistas_tratamientos` y
`recuperacion_casos`; `rol` solo admite `cliente` y `dentista`); estructura
de `Reagendar turno` en n8n; notas de `nodos/` de `Avisar derivación a
dentista` (nodo 03), `Avisar cambio al dentista` (nodo 01), `Avisar al
paciente`, Recepción y Cerebro; prompt de la Renegociación (v13);
`asignar-dentista.md` decisión 1; `manual-instalacion.md` 3.1 y 3.2;
`dentistas-desde-la-base.md`.
