> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 1. Planificar — decisiones con respuestas de Dueño (18/11) y encargo nodo por nodo escritos el 19/11 (Opus, sesión delegada). Codex revisó el encargo en solo lectura de archivos (9 hallazgos, todos incorporados). Falta solo el OK de Dueño al plan entero.
> - [ ] 1 Planificar (respuestas de Dueño a las 4 preguntas: 18/11 ✅; revisión de Codex del encargo: 19/11 ✅; falta OK)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Depende de:** `dentistas-desde-la-base.md` (tema 11 a) **construido y publicado entero**, tanda 2 incluida (el Cerebro lee los dentistas de la base; la v47 también saca los nombres de los ejemplos, decisión 10). Esta tanda se construye sobre el borrador que deje (a): no se arranca hasta que (a) esté publicado.
> **Workflows del encargo (updatedAt leído el 19/11; se re-listan antes de construir):** `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`, 2026-11-15T05:40:02.581Z, borrador con la tanda 1 de (a) sin publicar) · `Agendar turno` (`mzjO31ZGj9opz0d4`, 2026-11-15T05:40:08.947Z, ídem) · `Reagendar turno` (`ffX2QZ5G98mx0J4U`, 2026-11-12T03:14:01.346Z) · `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, 2026-11-09T19:32:33.724Z) · `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-11-09T19:32:34.996Z) · `Enviar recordatorios de turnos` (`I8WHgH3sbXWp5EE8`, 2026-10-16T20:54:59.222Z, apagado) · `Barrido de turnos sin confirmar` (`E4G8z2LvH7jl2XnI`, 2026-11-01T01:38:43.175Z, apagado) · workflow nuevo `Procesar bajas de dentistas`. **No se toca** `Avisar derivación a dentista` (`pU7IB0AHZpsh0brO`): el cambio del 19/11 (otra sesión) ya hace lo de la decisión 9.
> **Base:** migración `migraciones/0006-bajas-dentistas.sql` (si la 0005 de historias clínicas cambia de número, esta toma el siguiente libre): tabla `bajas_dentistas` + valor `ex_dentista` en `clientes.rol`.

# La baja de un dentista (tema 11 b)

## Contexto

Tema 11 de `ideas-de-reuniones.md`. La parte (a), "Dentistas desde la base",
ya tiene plan con OK (`dentistas-desde-la-base.md`): sumar un dentista pasa a
ser cargar filas. Este plan es lo contrario: qué pasa cuando un dentista
**deja la clínica**. Hoy no hay nada diseñado (`manual-instalacion.md`,
`### 3.2 Se va un dentista`).

Ejemplo para todo el plan: Dentista B avisa el 1/12 que su último día es el
19/12. Tiene 30 turnos confirmados después del 19/12.

**Qué pasa hoy si no se hace nada** (leído en n8n y la base el 18-19/11):

| Pieza | Qué pasa hoy | Riesgo |
|---|---|---|
| Acceso por WhatsApp | El Cerebro manda al Asesor a todo número con `rol = 'dentista'` (`If es dentista`) | Ya fuera de la clínica, sigue viendo y cambiando su agenda, y buscando pacientes por nombre |
| Turnos futuros | Siguen a su nombre | Los pacientes llegan y no está |
| Turnos nuevos | Los pacientes pueden sacar turno con él después del 19/12 mientras sus horarios estén cargados | Más turnos para mover |
| Renegociación | El prompt dice "nunca ofrezcas cambiar de dentista" | Bloquear su agenda no sirve: solo puede ofrecer otra fecha **con él** |
| Avisos de cambios | `Avisar cambio al dentista` busca al dentista del turno sin mirar el rol | Al mover sus turnos le pueden llegar avisos por WhatsApp |
| Recordatorios | `Enviar recordatorios de turnos` elige por el turno, sin mirar el rol | Un turno suyo sin resolver se le recuerda al paciente |
| Precios | `Consultar precios` no mira rol ni visibilidad | Su precio propio sigue entrando en el rango que se le dice al paciente |
| Stock | Las preguntas de insumos van a los dentistas de cada consultorio (`rol = 'dentista'` + `consultorio_id`) | Siguen llegándole; si era el único de su consultorio, al sacarlo no le llegan a nadie |
| Chatwoot | Es agente de la cuenta | Puede leer todas las charlas de la clínica |
| Google Calendar | Su calendario está compartido con su mail personal | Sigue viendo nombres de pacientes |
| Prompt | Los ejemplos de estilo nombran a "Dentista A" y "Dentista B" | Si se va A, el bot puede usar su nombre de ejemplo |

Lo que **ya está resuelto** y se aprovecha:
- `Reagendar turno` ya sabe pasar un turno a **otro dentista**
  (`¿Cambia de dentista?` → `Call 'Agendar turno'` → `Call 'Cancelar
  turno'`): crea el turno nuevo, cancela el viejo, mueve el evento de Calendar
  y, si algo sale a medias, avisa por Telegram.
- `Consultar disponibilidad` con `hora_deseada` y `otros_dentistas_ids`
  devuelve quién más está libre a esa hora, ya filtrado por obra social y
  (con a) por tratamiento, y con `excluir_turno_id` no cuenta el turno que se
  está moviendo.
- `Avisar al paciente` manda un WhatsApp y lo guarda en el historial y la
  memoria del Cerebro: si el paciente contesta, el Cerebro sabe de qué se
  habla. Si falla, avisa por Telegram solo.
- "El dentista de siempre" (`asignar-dentista.md`, decisión 1) ignora a los
  dentistas con `mostrar_a_pacientes = false`, y desde el 19/11 `Avisar
  derivación a dentista` también (decisión 9).
- La fila del dentista **no se borra** nunca: la nombran turnos, historial,
  stock y (con el plan de historias clínicas) los registros clínicos.

## Alcance

**Incluido:**
- Base: tabla `bajas_dentistas` (la "orden de baja": quién y su último día) y
  el valor `ex_dentista` para `clientes.rol`.
- Freno de fechas: después del último día no se le dan turnos nuevos
  (`Consultar disponibilidad`, `Agendar turno`, `Reagendar turno`, `Agendar
  turno (dentista)`, `Reagendar turno (dentista)`).
- Que pasar un turno a otro dentista del mismo consultorio a la misma hora no
  choque contra el propio turno viejo (decisión 6; confirmado en n8n el 19/11).
- Workflow nuevo `Procesar bajas de dentistas` (todas las mañanas): corta el
  acceso el día después del último, pasa los turnos que se pueden pasar y
  manda por Telegram la lista de los que hay que llamar.
- Recordatorios y barrido de stock de los turnos que quedan (decisión 9b).
- Ejemplos del prompt sin nombres de dentistas: **dentro de la v47 de (a)**
  (decisión 10).
- Al cerrar: `manual-instalacion.md` 3.2 reescrito, `guia-instalacion-cliente.md`
  ("avísennos si se va un dentista"), `config/esquema-base.sql`,
  `pruebas/casos.md`, permisos de `claude_pruebas` en la tabla nueva.

**Explícitamente fuera:**
- **Renegociación en "modo baja"** (que el bot les escriba a los que no se
  pudieron pasar y les ofrezca otros dentistas): Dueño, 18/11, queda para más
  adelante. Hoy esos turnos van a una lista para que la clínica llame. El
  proceso ya los deja separados en `resumen`, así que se suma sin rehacer
  nada.
- Que la baja la cargue la clínica desde el bot o el panel: hoy la carga el
  técnico con `db.py` (Dueño, 18/11). La tabla queda lista para el rol de
  administrador (plan maestro del Asesor, fase 2) o el panel.
- Licencias o vacaciones: eso ya es `bloqueos_agenda` + renegociación.
- Que el bot conteste "el Dr. X ya no atiende acá" cuando un paciente lo pide
  por nombre: con (a) simplemente no figura y el bot ofrece a los que están.
- Borrar datos del dentista (turnos, historial, stock, historias clínicas).
- Que vuelva a la clínica: se hace a mano (ver "Si vuelve", en Próximos
  pasos).
- `Avisar derivación a dentista`: ya resuelto (decisión 9).

## Decisiones (con el porqué)

### 1. La baja es una fila en una tabla nueva, `bajas_dentistas`

Columnas: `dentista_id`, `ultimo_dia` (ese día todavía atiende), `estado`
(`programada` → `turnos_resueltos` → `cerrada`; o `anulada`), `texto_aviso`
(el motivo que se le cuenta al paciente; vacío = texto por defecto),
`resumen` (lo que hizo cada corrida) y las fechas `created_at`, `corte_at`,
`turnos_resueltos_at`, `cerrada_at`. Una sola baja no anulada por dentista.
El SQL está en el encargo, cambio 0.

**Por qué:** la clínica suele saberlo con semanas de anticipación y el
dentista sigue atendiendo hasta su último día. Con la fecha guardada, el
sistema hace cada cosa en su momento sin que nadie tenga que acordarse. Una
tabla y no una columna en `clientes` porque guarda también el estado y lo
hecho. Si el dentista se arrepiente antes de su último día, `estado =
'anulada'` y el freno deja de actuar.

### 2. Cortar el acceso es cambiar el rol a `ex_dentista`

El día después de `ultimo_dia`, el proceso hace en `clientes`: `rol =
'ex_dentista'`, `mostrar_a_pacientes = false`, `aviso_cambios_horas = 0`,
`chatwoot_agent_id = null`; borra sus filas de `horarios_atencion` y de
`precios_tratamientos`. `consultorio_id` queda (lo usa el barrido de stock,
decisión 9b). Sus filas de `obras_sociales` **no se tocan**: la lista de
quién toma cada obra social ya lo deja afuera (pide `rol = 'dentista'` y
visible), y apagarlas podría hacer que una obra social que solo tomaba él
deje de reconocerse y se pierda el filtro al elegir su reemplazo (revisión
de Codex del encargo, 19/11).

El corte **no espera** a que se hayan resuelto los turnos: corre para toda
baja no anulada con `ultimo_dia` ya pasado. El acceso de alguien que ya no
está en la clínica no puede depender de que otra cosa haya salido bien.

**Por qué:** casi todo el sistema elige a los dentistas con `rol =
'dentista'` (Cerebro → Asesor, espera corta de Recepción, las consultas de
stock, derivaciones, la lista de dentistas de a). Un valor nuevo los saca a
todos de una vez, sin tocar esos workflows. Se descartaron:
- **Pasarlo a `cliente`:** aparecería en `Buscar paciente por nombre` del
  Asesor y en recuperar pacientes, mezclado con pacientes.
- **Una columna "activo" y filtrar en cada consulta:** más de 15 consultas en
  una decena de workflows; una que se olvide deja un agujero.
- Horarios y precios propios son configuración (se vuelven a cargar si
  vuelve). Los precios se borran porque `Consultar precios` no mira el rol:
  seguirían entrando en el rango "desde/hasta".
- `aviso_cambios_horas = 0` corta los avisos de `Avisar cambio al dentista`,
  que no mira el rol.

Si después escribe al bot, el Cerebro lo atiende como a cualquier paciente
(el `If es dentista` solo mira `dentista`). Puede ser paciente; no hace falta
construir nada.

### 3. Desde que se carga la baja, no se dan turnos nuevos después del último día

`Consultar disponibilidad` no devuelve horarios de ese dentista para fechas
posteriores a `ultimo_dia` (tampoco cuando él es "otro dentista" en
`slots_en_otros` u `hora_deseada_en_otros`), y en ese caso agrega
`no_atiende_desde`. `Agendar turno`, `Reagendar turno`, `Agendar turno
(dentista)` y `Reagendar turno (dentista)` rechazan una fecha posterior con un
motivo nuevo, `dentista_no_atiende_esa_fecha`, sin tocar el turno ni Calendar.

**Por qué:** si no, mientras se mueven los 30 turnos entran turnos nuevos que
habría que volver a mover. Va en las herramientas y no en el prompt, como el
resto de las reglas de sí o no contra la base. `Consultar disponibilidad` la
usan el Cerebro, el Asesor y la Renegociación: los tres quedan cubiertos con
un solo cambio. Las de agendar se frenan también porque el Asesor del propio
dentista agenda sin pasar por la consulta. No hace falta cambiar ningún
prompt: el campo `mensaje` del rechazo le dice al modelo qué hacer, y en la
consulta los días quedan vacíos como "sin horario cargado", que el Cerebro ya
sabe manejar ofreciendo otro dentista.

### 4. Un workflow programado hace el trabajo, todas las mañanas (07:00)

`Procesar bajas de dentistas`, en este orden:
1. **Corte de acceso** de las bajas no anuladas con `ultimo_dia` ya pasado y
   sin `corte_at` (decisión 2). Va primero: si la baja se cargó tarde, el
   dentista ya tiene `aviso_cambios_horas = 0` cuando se cancelan sus turnos
   y no le llegan avisos.
2. **Turnos** de las bajas `programada`: los confirmados y futuros posteriores
   a `ultimo_dia`, hasta 40 por corrida (decisiones 5 a 7), primero los que
   nunca se intentaron y después los intentados hace más tiempo (así 40 que
   no se pueden pasar no tapan al 41). Cada turno por separado: si uno falla,
   se anota y se sigue con el siguiente.
3. **Estados:** una baja sin turnos pendientes pasa a `turnos_resueltos` (o a
   `cerrada` si ya tiene el corte). Con turnos pendientes sigue `programada`:
   al día siguiente se vuelven a intentar (por si se liberó un horario) y
   siguen en la lista de la clínica hasta que alguien los resuelva.
4. **Telegram al técnico** solo si pasó algo: cortes con la lista de lo que
   es a mano (decisión 8), turnos pasados, turnos para llamar y avisos que no
   salieron.

**Por qué:** el técnico solo carga una fila; el resto es automático. Un cron
diario porque hoy la fila se carga con `db.py` y no hay quién dispare nada, y
así se reintenta solo. Los mensajes a pacientes salen con 20 segundos entre
uno y otro y hasta 40 por día: 30 mensajes iniciados por el bot de golpe es
justo lo que puede hacer que WhatsApp marque el número. Volver a intentar los
pendientes cada día no repite nada: un turno ya pasado deja de estar a nombre
del dentista viejo, y a los que no se pasan no se les manda mensaje. Los dos
nodos que escriben el estado (`Cortar acceso vencido` y `Actualizar
estados`) **no reintentan** (patrón 36): si la base contestara tarde después
de guardar, un reintento perdería el aviso del corte o duplicaría el
resumen; si fallan, avisa `Notificación de error`.

### 5. Qué turnos se procesan

Los `confirmado` del dentista con fecha posterior a `ultimo_dia` y que
todavía no pasaron. Los que tienen una renegociación `pendiente` no se tocan:
van a la lista para llamar.

**Por qué:** el `ultimo_dia` todavía atiende. Con una charla abierta con ese
paciente, cruzarle otra lo confunde; mejor que lo mire una persona.

### 6. A qué dentista se pasa un turno (Dueño, 18/11: "pasar y avisar")

El proceso le pregunta a `Consultar disponibilidad` quién está libre **el
mismo día y la misma hora** entre los demás dentistas visibles, con el
paciente y el turno (así se filtran obra social y tratamiento, no se cuenta
el propio turno, y no entra nadie con su propia baja para esa fecha). Si hay
varios, el que tiene menos turnos ese día; si empatan, el de `id` más bajo.
Después lo pasa con `Reagendar turno` (`nuevo_dentista_id`).

**Por qué:** mismo día y hora es lo único que se puede decidir sin preguntarle
al paciente. Reusar la consulta y el reagendar de siempre evita una segunda
versión de las mismas reglas que con el tiempo diverja. "Menos turnos ese
día" reparte la carga.

**Hueco confirmado en n8n (19/11, revisión de Codex):** `Revalidar slot
libre` de `Agendar turno` cuenta los turnos confirmados de todo el
consultorio y no excluye el turno que se está pasando. Como `Reagendar turno`
crea el nuevo **antes** de cancelar el viejo, pasar un turno a otro dentista
del mismo consultorio a la misma hora choca contra el propio turno viejo.
Arreglo: `Agendar turno` recibe `excluir_turno_id` y `Reagendar turno` le
pasa el id del turno viejo; solo ese deja de contar. Arregla también el
"reagendar con otro dentista a la misma hora" que el Cerebro ya usa hoy.

### 7. El aviso al paciente usa un texto con valores de la clínica

Lo manda `Avisar al paciente`, en el idioma del paciente (`clientes.idioma`).
El motivo sale de `texto_aviso`; si está vacío, "<dentista> ya no va a
atender en la clínica desde el <día siguiente al último>". Ejemplo: "Hola Ana,
te escribo de {{NOMBRE_CLINICA}}. Dentista B ya no va a atender en la clínica
desde el sábado 20/12. Tu turno del martes 6/1 a las 10:00 sigue igual, ahora
con Dentista C. Si preferís otro día o cancelarlo, respondeme por acá."

**Por qué:** cómo se cuenta una salida es decisión de la clínica (puede ser
delicado si el dentista se lleva pacientes). Queda como valor que la clínica
elige, con un defecto neutro y honesto, que nunca dice a dónde se va. El
paciente que contesta cae en el Cerebro, que ya sabe reagendar o cancelar y
ve el aviso en su memoria. Sin "¿"/"¡", como el resto del bot.

### 8. Lo que no se pudo pasar y lo que es a mano van en el Telegram (Dueño, 18/11)

- **Turnos para llamar** (sin nadie libre a esa hora, rechazados, con
  renegociación abierta o con error): paciente, teléfono, fecha, hora y
  motivo. El técnico se los pasa a la clínica, que llama. Se repiten cada día
  mientras sigan a nombre del dentista que se fue.
- **Turnos pasados cuyo aviso no salió**: también para llamar.
- **Al cortar el acceso**: sacarlo como agente de Chatwoot y reasignar sus
  charlas; dejar de compartir su calendario de Google (se conserva por el
  historial); si era el único dentista de su consultorio, preguntarle a la
  clínica a quién le llegan las preguntas de stock; marcar la letra como "se
  fue" en `config/datos-clinica.local.md`.

**Por qué:** con una clínica y una o dos bajas por año, unas pocas llamadas
cuestan menos que el modo baja de la renegociación (3 workflows más y pruebas
con crédito). Chatwoot y Google no tienen hoy conexión de escritura desde el
sistema para esto. Que el aviso salga solo evita que se olviden: Chatwoot es
lo más importante, porque ahí se leen todas las charlas.

### 9. `Avisar derivación a dentista`: ya resuelto el 19/11

La consulta `Buscar dentistas a avisar` publicada el 19/11 (otra sesión) ya
elige "el dentista del paciente" solo si es `rol = 'dentista'` y visible; si
no, avisa a todos los dentistas. Con el rol `ex_dentista`, una consulta de un
paciente suyo les llega a todos. No se toca; se prueba (B7).

### 9b. Recordatorios y cierre de stock de los turnos que quedan

- `Enviar recordatorios de turnos`: no recordar turnos de un dentista con
  baja si la fecha es posterior a su `ultimo_dia`. Esos turnos ya están en la
  lista para llamar; recordarle al paciente un turno con alguien que no va a
  estar sería un aviso equivocado.
- `Barrido de turnos sin confirmar` (el que cierra los turnos sin preguntar y
  descuenta insumos): también toma a un `ex_dentista` durante los 7 días
  posteriores a su `ultimo_dia`, **salvo** que tenga algún turno confirmado
  posterior a su `ultimo_dia` cuya fecha ya pasó (uno que nadie resolvió).
  `Registrar cierre de día` cierra todos los confirmados recientes del
  dentista: sin esa salvedad, daría por atendido un turno que nunca ocurrió
  y descontaría insumos (revisión de Codex del encargo, 19/11). Ese caso
  raro queda para cerrar a mano. `Registrar cierre de día` busca por
  `dentista_id` sin mirar el rol y no le manda mensajes.

**Por qué:** son las dos piezas que siguen mirando turnos del dentista
después del corte (revisión de Codex, 18/11). Sin esto, el paciente recibe un
recordatorio equivocado o el stock queda corrido.

### 10. Los ejemplos del prompt sin nombres de dentistas (Dueño, 18/11: en la v47 de a)

Los ejemplos del `systemMessage` del Cerebro que dicen "Dentista A" o
"Dentista B" pasan a decir `[dentista]` y `[otro dentista]`, y la nota de
"Tono" deja de nombrarlos (esa nota vive en `Preparar entrada`,
`I18N[...].tono`, que se interpola en el prompt). Lo mismo en los ejemplos
de la `capa` pt-BR de `Preparar entrada`. El detalle está en `dentistas-desde-la-base.md`, cambio
10d.

**Por qué:** `armar-prompt.py` cambia "Dentista A" por el nombre real de la
ficha. Si A se va, el prompt seguiría usando su nombre como ejemplo, y el
modelo a veces copia los ejemplos. Va en la v47 de (a) para que haya una sola
prueba con crédito y una sola publicación del Cerebro.

### 11. Tamaño L

Toca la base, crea un workflow y cambia 7. Construye Codex en una tanda, por
escalones que se encadenan: base → frenos → workflow nuevo.

**Por qué:** cada escalón usa lo del anterior (el freno necesita la tabla; el
proceso necesita el freno y el `excluir_turno_id`).

## Decisiones de Dueño (18/11)

Las preguntas se escribieron el 18/11 con opciones y ejemplo en números;
Dueño contestó el mismo día:

1. **Turnos posteriores al último día:** a) pasarlos a otro dentista mismo
   día y hora y avisar al paciente → decisiones 6 y 7.
2. **Los que no se pueden pasar a la misma hora:** b) lista a la clínica para
   que llame; el modo baja de la renegociación queda para más adelante →
   decisión 8.
3. **Quién carga la baja:** el técnico, con `db.py` → Próximos pasos.
4. **Ejemplos del prompt:** dentro de la v47 del plan (a) → decisión 10.

## Encargo para el constructor

**Orden de la tanda:** 0 (base: la aplica Claude con OK de Dueño) → 1-5
(frenos) → 6 (`Reagendar turno`) → 7-8 (crons apagados) → 9 (workflow nuevo).
Codex construye 1-9 en el borrador por `n8n-nativo`; no publica ni ejecuta.
**Antes:** (a) publicado entero; Claude re-lista los `updatedAt` contra el
encabezado y respalda con `python scripts/respaldar_n8n.py O0HPAy2gzbT3uveh
mzjO31ZGj9opz0d4 ffX2QZ5G98mx0J4U 2LPXRyLlHfLdU4lH lY33QUWMDnhzyZMX
I8WHgH3sbXWp5EE8 E4G8z2LvH7jl2XnI`.

**No tocar:** ningún nodo que no se nombre abajo; credenciales; `Avisar
derivación a dentista`; los nodos que agregó (a) (`Quién hace el
tratamiento`, `¿Hace el tratamiento?`, `¿Lo hace?`, `Responder no hace ese
tratamiento`) salvo lo que dice el cambio 2; los llamadores de `Agendar
turno` que no sean `Reagendar turno` (el input nuevo les queda vacío).

**Reemplazos dentro de una consulta o un Code:** se ubican por el tramo
citado; antes de escribir, confirmar que aparece **una sola vez**. Si aparece
cero o más de una, frenar y anotarlo. El resto del texto no cambia (ni
saltos de línea: la consulta de recordatorios tiene `\r\n`, se respetan).

**Terminó cuando:** cada cambio coincide con este encargo, releído con
`get_workflow_details` después de escribir, y Codex entrega "Decisiones fuera
del encargo" (o "Ninguna"). Claude corre `n8n_validate_workflow` sobre los 8:
sin errores nuevos.

**Valores reales** (Codex los lee de `config/datos-clinica.local.md`; en el
repo van como marcador): `{{NOMBRE_CLINICA}}` en el cambio 9 (`Armar
aviso`) y `<TELEGRAM_CHAT_ID>` en el cambio 9 (`Avisar al técnico`), el mismo
chat que usa `Avisar fallas del barrido por telegram`.

### Cambio 0 — Base: `migraciones/0006-bajas-dentistas.sql` (Claude)

Formato de `migraciones/README.md` (hash por variable de sesión
`migraciones.hash_0006`, registro en `esquema_migraciones` como en 0004). Se
aplica con `apply_migration` y OK de Dueño. Cuerpo:

```sql
-- tipo: agrega
-- Baja de un dentista (today's plan/baja-de-dentista.md, tema 11 b).
-- Requiere migraciones.hash_0006 en la misma sesión; ver README.md.

begin;

-- Valor nuevo del rol: el dentista que se fue. Todo lo que elige dentistas
-- con rol = 'dentista' lo deja afuera sin más cambios (decisión 2).
alter table public.clientes drop constraint if exists clientes_rol_check;
alter table public.clientes add constraint clientes_rol_check
    check (rol in ('cliente', 'dentista', 'ex_dentista'));

-- La orden de baja (decisión 1).
create table if not exists public.bajas_dentistas (
    id                   bigint generated by default as identity primary key,
    dentista_id          bigint not null references public.clientes(id),
    ultimo_dia           date not null,
    estado               text not null default 'programada'
                         check (estado in ('programada', 'turnos_resueltos', 'cerrada', 'anulada')),
    texto_aviso          text,
    resumen              jsonb not null default '[]'::jsonb,
    created_at           timestamptz not null default now(),
    corte_at             timestamptz,
    turnos_resueltos_at  timestamptz,
    cerrada_at           timestamptz
);
-- Una sola baja vigente por dentista. Si vuelve y se vuelve a ir, la vieja
-- pasa a 'anulada' (ver "Si vuelve").
create unique index if not exists bajas_dentistas_una_vigente
    on public.bajas_dentistas (dentista_id) where estado <> 'anulada';

alter table public.bajas_dentistas enable row level security;
grant select, update on public.bajas_dentistas to n8n_app;

-- Registro de la migración: mismo bloque que 0004, con numero = 6,
-- nombre '0006-bajas-dentistas.sql' y migraciones.hash_0006.

commit;
```

Junto con la migración:
- `config/esquema-base.sql`: lo mismo y su hash.
- `today's plan/pruebas-automaticas.md`, instalación de `claude_pruebas`:
  `bajas_dentistas` recibe **lo mismo que `horarios_atencion`** (grant
  select; grant insert, update, delete; política RLS abierta; disparador de
  auditoría; disparador del tope de 20 filas; restricción del modo
  producción). Se aplica también en la base actual (Claude, `apply_migration`
  con OK). Prueba: `db.py` inserta una baja de prueba y `db.py deshacer`.
- Antes de aplicar: `select rol, count(*) from clientes group by 1` (solo
  `cliente` y `dentista`, si no el `add constraint` falla).

### Cambio 1 — `Consultar disponibilidad`: `Horario de atención` (`n8n-nodes-base.postgres`, v2.6)

En `query`, reemplazar el final

```sql
       EXTRACT(ISODOW FROM $2::date)::int AS dia_pedido
FROM horarios_atencion h
```

por

```sql
       EXTRACT(ISODOW FROM $2::date)::int AS dia_pedido,
       (SELECT coalesce(json_object_agg(b.dentista_id, (b.ultimo_dia + 1)::text), '{}'::json)
          FROM bajas_dentistas b
         WHERE b.estado <> 'anulada'
           AND b.dentista_id IN (SELECT id FROM dentistas)) AS no_atiende_desde
FROM horarios_atencion h
```

`queryReplacement` y el resto de los parámetros no cambian.

### Cambio 2 — `Consultar disponibilidad`: `Calcular slots libres` (`n8n-nodes-base.code`, v2)

Cuatro reemplazos en `jsCode`:

**2a.** Inmediatamente después de la línea `const horaDeseada =
entradaNodo.hora_deseada || null;`, agregar el bloque de abajo, y **borrar**
la línea original `const horarioNodo = $('Horario de atención').first().json;`
que está más abajo (queda una sola declaración; va arriba porque
`otrosCompatibles`, cambio 2c, se declara antes que las franjas):

```js
const horarioNodo = $('Horario de atención').first().json;
// Baja de un dentista (tema 11 b): desde no_atiende_desde no se le dan turnos.
const noAtiendeDesde = typeof horarioNodo.no_atiende_desde === 'string'
  ? JSON.parse(horarioNodo.no_atiende_desde || '{}')
  : (horarioNodo.no_atiende_desde || {});
const fueraDeServicio = id => noAtiendeDesde[id] != null
  && String(fecha).slice(0, 10) >= String(noAtiendeDesde[id]).slice(0, 10);
```

**2b.** En `function franjasDe(id) {`, primera línea del cuerpo: agregar
`if (fueraDeServicio(id)) return [];` antes de `const ordenadas = …`. Y en
`function diasQueAtiende(id) {`, primera línea: `if (fueraDeServicio(id))
return [];`.

**2c.** Reemplazar

```js
const otrosCompatibles = otrosIds.filter(id =>
  (!filtra || aceptan.has(id)) && (!filtraTrat || hacen.has(id)));
```

por

```js
const otrosCompatibles = otrosIds.filter(id =>
  (!filtra || aceptan.has(id)) && (!filtraTrat || hacen.has(id)) && !fueraDeServicio(id));
```

**2d.** Antes de la línea final `return [{ json: respuesta }];`, agregar:

```js
if (fueraDeServicio(dentistaId)) {
  respuesta.no_atiende_desde = noAtiendeDesde[dentistaId];
}
```

Resultado para el dentista con baja y una fecha posterior: `slots: []`,
`atiende_ese_dia: false`, `dias_que_atiende: []`, `no_atiende_desde`. Si es
"otro dentista", no aparece en `slots_en_otros` ni en
`hora_deseada_en_otros`. Nada más cambia.

### Cambios 3, 4 y 5 — Freno en las cuatro de agendar (mismo patrón)

En cada workflow, tres cosas: (i) una columna más en `Revalidar slot libre`;
(ii) un If nuevo entre `Revalidar slot libre` y el If que ya existe; (iii) un
Set nuevo de rechazo.

**(i) `Revalidar slot libre`** (`n8n-nodes-base.postgres`, v2.6), en
`query`: reemplazar el final `AS ocupado` (la última aparición, al final de
la consulta) por

```sql
AS ocupado,
EXISTS (
  SELECT 1 FROM bajas_dentistas b
  WHERE b.dentista_id = $1
    AND b.estado <> 'anulada'
    AND $2::date > b.ultimo_dia
) AS fuera_de_servicio
```

En los cuatro, `$1` es el dentista y `$2` la fecha (verificado el 19/11).

**(ii) If nuevo `¿Atiende esa fecha?`** (`n8n-nodes-base.if`, v2.3):
condición booleana "is true" sobre `={{ $json.fuera_de_servicio === true }}`
(`typeValidation: strict`, `caseSensitive: true`, combinator `and`).
Salida 0 (verdadero) → Set de rechazo; salida 1 (falso) → el If que ya
existía.

**(iii) Set nuevo** (`n8n-nodes-base.set`, v3.4, `mode: manual`,
`includeOtherFields: false`), tres campos: `disponible` (boolean) `false`;
`motivo` (string) `dentista_no_atiende_esa_fecha`; `mensaje` (string), según
el workflow (abajo).

| Cambio | Workflow | If existente (destino de la salida 1) | Nombre del Set | `mensaje` |
|---|---|---|---|---|
| 3 | `Agendar turno` | `¿Slot libre?` | `Responder no atiende esa fecha` | `Ese dentista ya no atiende en la clínica en esa fecha. No se agendó nada. Ofrecé otro dentista de la Tabla de dentistas o una fecha anterior; no le digas que reintente más tarde.` |
| 4a | `Agendar turno (dentista)` | `¿Slot libre?` | `Responder no atiende esa fecha` | `Desde esa fecha ya no atendés en la clínica (tu baja está cargada). No se agendó nada.` |
| 4b | `Reagendar turno (dentista)` | `If: ¿Slot libre?` | `Responder no atiende esa fecha` | `Desde esa fecha ya no atendés en la clínica (tu baja está cargada). No se movió nada.` |
| 5 | `Reagendar turno` | `If: ¿Slot libre?` | `Responder no atiende esa fecha` | `Ese dentista ya no atiende en la clínica en esa fecha. No se movió nada. Ofrecé otro dentista de la Tabla de dentistas o una fecha anterior; no le digas que reintente más tarde.` |

**Conexiones (cada workflow):**
- borrar `Revalidar slot libre` → (el If existente), salida 0 → entrada 0;
- `Revalidar slot libre` → `¿Atiende esa fecha?` (salida 0 → entrada 0);
- `¿Atiende esa fecha?` salida 0 → `Responder no atiende esa fecha` (entrada 0);
- `¿Atiende esa fecha?` salida 1 → (el If existente) (entrada 0).

**Además, solo en `Agendar turno` (cambio 3b): `excluir_turno_id`.**
- Trigger `Agendar turno` (`executeWorkflowTrigger`, v1.2): agregar a
  `workflowInputs.values` `{ name: "excluir_turno_id", type: "number" }`, al
  final.
- `Revalidar slot libre`: en el primer `EXISTS` (el de `turnos t`),
  reemplazar
  ```sql
  WHERE t.fecha = $2::date
    AND t.estado = 'confirmado'
  ```
  por
  ```sql
  WHERE t.fecha = $2::date
    AND t.estado = 'confirmado'
    AND ($5::bigint IS NULL OR t.id <> $5::bigint)
  ```
  y `options.queryReplacement` por
  `={{ [$('Agendar turno').item.json.dentista_id, $('Agendar turno').item.json.fecha, $('Agendar turno').item.json.hora_inicio, $('Agendar turno').item.json.tratamiento_id, $('Agendar turno').item.json.excluir_turno_id ?? null] }}`.

### Cambio 6 — `Reagendar turno`: `Call 'Agendar turno'` (`n8n-nodes-base.executeWorkflow`, v1.3)

En `workflowInputs.value`, agregar
`"excluir_turno_id": "={{ Number($('Reagendar turno').item.json.turno_id) }}"`,
y en `workflowInputs.schema` la entrada `{ id: "excluir_turno_id",
displayName: "excluir_turno_id", required: false, defaultMatch: false,
display: true, canBeUsedToMatch: true, type: "number", removed: false }`.
Nada más de ese nodo cambia (`onError: continueErrorOutput` queda).

### Cambio 7 — `Enviar recordatorios de turnos`: `Avisos que tocan` (`n8n-nodes-base.postgres`, v2.7)

En `query`, reemplazar

```sql
    and not exists (select 1 from renegociaciones_activas r
                    where r.turno_id = t.id and r.estado = 'pendiente')
```

por (con los mismos `\r\n` del resto del texto)

```sql
    and not exists (select 1 from renegociaciones_activas r
                    where r.turno_id = t.id and r.estado = 'pendiente')
    and not exists (select 1 from bajas_dentistas b
                    where b.dentista_id = t.dentista_id
                      and b.estado <> 'anulada'
                      and t.fecha > b.ultimo_dia)
```

El workflow sigue apagado.

### Cambio 8 — `Barrido de turnos sin confirmar`: `Dentistas a revisar` (`n8n-nodes-base.postgres`, v2.7)

`query` completa:

```sql
SELECT d.id::int AS dentista_id
FROM clientes d
JOIN consultorios c ON c.id = d.consultorio_id
WHERE c.hora_cierre_dia IS NOT NULL
  AND (d.rol = 'dentista'
       OR (d.rol = 'ex_dentista'
           AND EXISTS (SELECT 1 FROM bajas_dentistas b
                       WHERE b.dentista_id = d.id
                         AND b.estado <> 'anulada'
                         AND b.ultimo_dia >= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - 7
                         AND NOT EXISTS (SELECT 1 FROM turnos t
                                         WHERE t.dentista_id = d.id
                                           AND t.estado = 'confirmado'
                                           AND t.fecha > b.ultimo_dia
                                           AND t.fecha < (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date))))
ORDER BY d.id
```

El workflow sigue apagado.

### Cambio 9 — Workflow nuevo `Procesar bajas de dentistas`

Se crea con `create_workflow_from_code`, **inactivo**. Settings:
`executionOrder: v1`, `timezone: America/Argentina/Buenos_Aires`,
`errorWorkflow: GauPCQRT2vpzfG9C` (`Notificación de error`), `callerPolicy:
workflowsFromSameOwner`, `availableInMCP: true`. Postgres: credencial
`Postgres account` (`BxgCJtUlvqAcshZQ`). Telegram: credencial `Aviso de
errores` (`MPve2V985WcfShFv`). Los Postgres de **lectura** (`Turnos a
pasar`, `Carga del día`) con `retryOnFail: true`, `maxTries: 3`,
`waitBetweenTries: 3000`; los de **escritura** (`Cortar acceso vencido`,
`Actualizar estados`) con `retryOnFail: false` (decisión 4). Todos con
`onError` por defecto (si la base falla, corta y avisa `Notificación de
error`).

**9.1 `Cada mañana`** (`n8n-nodes-base.scheduleTrigger`, v1.4): `rule.interval
= [{ triggerAtHour: 7 }]`.

**9.2 `Cortar acceso vencido`** (`n8n-nodes-base.postgres`, v2.7,
`executeQuery`, `alwaysOutputData: true`, `retryOnFail: false`, sin
`queryReplacement`):

```sql
WITH hoy AS (
  SELECT (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date AS d
), vencidas AS (
  SELECT b.id, b.dentista_id
  FROM bajas_dentistas b, hoy
  WHERE b.estado IN ('programada', 'turnos_resueltos')
    AND b.corte_at IS NULL
    AND b.ultimo_dia < hoy.d
), c AS (
  UPDATE clientes
     SET rol = 'ex_dentista', mostrar_a_pacientes = false,
         aviso_cambios_horas = 0, chatwoot_agent_id = NULL
   WHERE id IN (SELECT dentista_id FROM vencidas)
  RETURNING id, nombre, consultorio_id
), h AS (
  DELETE FROM horarios_atencion WHERE dentista_id IN (SELECT dentista_id FROM vencidas) RETURNING id
), p AS (
  DELETE FROM precios_tratamientos WHERE dentista_id IN (SELECT dentista_id FROM vencidas) RETURNING id
), b AS (
  UPDATE bajas_dentistas
     SET corte_at = now(),
         estado = CASE WHEN estado = 'turnos_resueltos' THEN 'cerrada' ELSE estado END,
         cerrada_at = CASE WHEN estado = 'turnos_resueltos' THEN now() ELSE cerrada_at END
   WHERE id IN (SELECT id FROM vencidas)
  RETURNING id, dentista_id
)
SELECT b.id::int AS baja_id, b.dentista_id::int AS dentista_id, c.nombre,
       (c.consultorio_id IS NOT NULL
        AND NOT EXISTS (SELECT 1 FROM clientes x
                        WHERE x.consultorio_id = c.consultorio_id
                          AND x.rol = 'dentista'
                          AND x.id NOT IN (SELECT dentista_id FROM vencidas))) AS era_unico_del_consultorio,
       (SELECT count(*) FROM h)::int AS horarios_borrados,
       (SELECT count(*) FROM p)::int AS precios_borrados
FROM b JOIN c ON c.id = b.dentista_id
ORDER BY b.id
```

(El `SELECT` final ve los datos de antes del `UPDATE`: por eso se excluye a
todos los de `vencidas`, también si se van dos del mismo consultorio el
mismo día.)

**9.3 `Turnos a pasar`** (`n8n-nodes-base.postgres`, v2.7, `executeQuery`,
`alwaysOutputData: true`, `executeOnce: true` (recibe una fila por cada
corte), sin `queryReplacement`):

```sql
WITH activos AS (
  SELECT id, nombre FROM clientes WHERE rol = 'dentista' AND mostrar_a_pacientes = true
)
SELECT t.id::int AS turno_id, t.cliente_id::int AS cliente_id,
       t.tratamiento_id::int AS tratamiento_id,
       t.fecha::text AS fecha, to_char(t.hora_inicio, 'HH24:MI') AS hora,
       coalesce(t.obra_social, '') AS obra_social,
       b.id::int AS baja_id, b.dentista_id::int AS dentista_viejo_id,
       (b.ultimo_dia + 1)::text AS desde, coalesce(b.texto_aviso, '') AS texto_aviso,
       d.nombre AS dentista_viejo_nombre,
       p.nombre AS paciente_nombre, p.numero AS telefono, p.idioma,
       EXISTS (SELECT 1 FROM renegociaciones_activas r
               WHERE r.turno_id = t.id AND r.estado = 'pendiente') AS en_renegociacion,
       (SELECT string_agg(a.id::text, ',' ORDER BY a.id) FROM activos a
         WHERE a.id <> b.dentista_id) AS otros_ids,
       (SELECT coalesce(jsonb_object_agg(a.id::text, a.nombre), '{}'::jsonb) FROM activos a) AS nombres,
       (SELECT max((c.value->>'corrida')::timestamptz)
          FROM jsonb_array_elements(b.resumen) c,
               jsonb_array_elements(coalesce(c.value->'resultados', '[]'::jsonb)) r
         WHERE (r.value->>'turno_id')::bigint = t.id) AS ultimo_intento
FROM bajas_dentistas b
JOIN turnos t ON t.dentista_id = b.dentista_id
             AND t.estado = 'confirmado'
             AND t.fecha > b.ultimo_dia
             AND (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
JOIN clientes d ON d.id = b.dentista_id
JOIN clientes p ON p.id = t.cliente_id
WHERE b.estado = 'programada'
ORDER BY ultimo_intento NULLS FIRST, t.fecha, t.hora_inicio
LIMIT 40
```

(`ultimo_intento` sale del `resumen` de la baja: primero los nunca
intentados, después los intentados hace más tiempo.)

**9.4 `¿Hay turnos?`** (`n8n-nodes-base.if`, v2.3): booleana "is true"
sobre `={{ !!$json.turno_id }}`. Salida 0 → `Loop Over Items`; salida 1 →
`Actualizar estados`.

**9.5 `Loop Over Items`** (`n8n-nodes-base.splitInBatches`, v3, `batchSize`
1). Salida 0 ("done") → `Armar resumen`; salida 1 ("loop") → `¿Se puede
pasar?`.

**9.6 `¿Se puede pasar?`** (`n8n-nodes-base.if`, v2.3): booleana "is true"
sobre `={{ $json.en_renegociacion !== true && String($json.otros_ids ?? '') !== '' }}`.
Salida 0 → `Call 'Consultar disponibilidad'`; salida 1 → `Resultado sin
pasar`.

**9.7 `Call 'Consultar disponibilidad'`** (`n8n-nodes-base.executeWorkflow`,
v1.3): `source: database`, `workflowId` `O0HPAy2gzbT3uveh` (modo `id`),
`mode: once`, `options.waitForSubWorkflow: true`, `onError:
continueErrorOutput`. `workflowInputs` `defineBelow`, con el `schema` de los
inputs del trigger de `Consultar disponibilidad` (8 campos) y estos valores:
`dentista_id` `={{ $json.dentista_viejo_id }}`; `tratamiento_id` `={{
$json.tratamiento_id }}`; `fecha` `={{ $json.fecha }}`; `hora_deseada` `={{
$json.hora }}`; `excluir_turno_id` `={{ $json.turno_id }}`;
`otros_dentistas_ids` `={{ $json.otros_ids }}`; `cliente_id` `={{
String($json.cliente_id) }}`; `como_particular` `={{ $json.obra_social ===
'particular' ? 'true' : '' }}`. Salida 0 → `Carga del día`; salida 1
(error) → `Resultado error`.

**9.7b `Carga del día`** (`n8n-nodes-base.postgres`, v2.7, `executeQuery`,
`executeOnce: true`, `options.queryReplacement` `={{ [$('Loop Over
Items').first().json.fecha] }}`). Se consulta en cada vuelta para que los
turnos ya pasados en esta misma corrida cuenten en el reparto:

```sql
SELECT coalesce(jsonb_object_agg(x.dentista_id::text, x.n), '{}'::jsonb) AS turnos_ese_dia
FROM (SELECT dentista_id, count(*) AS n
      FROM turnos
      WHERE fecha = $1::date AND estado = 'confirmado'
      GROUP BY dentista_id) x
```

Salida → `Elegir candidato`.

**9.8 `Elegir candidato`** (`n8n-nodes-base.code`, v2, `runOnceForAllItems`):

```js
const t = $('Loop Over Items').first().json;
const r = $('Call \'Consultar disponibilidad\'').first().json || {};
const carga = $input.first().json.turnos_ese_dia;
const cuenta = typeof carga === 'string' ? JSON.parse(carga || '{}') : (carga || {});
const libres = (Array.isArray(r.hora_deseada_en_otros) ? r.hora_deseada_en_otros : [])
  .filter(o => o.disponible === true)
  .map(o => Number(o.dentista_id));
// Menos turnos ese día primero; si empatan, id más bajo (decisión 6).
libres.sort((a, b) => (Number(cuenta[a] ?? 0) - Number(cuenta[b] ?? 0)) || (a - b));
return [{ json: { ...t, candidato_id: libres.length ? libres[0] : null } }];
```

Salida → `¿Hay candidato?`.

**9.9 `¿Hay candidato?`** (`n8n-nodes-base.if`, v2.3): booleana "is true"
sobre `={{ $json.candidato_id !== null && $json.candidato_id !== undefined }}`.
Salida 0 → `Call 'Reagendar turno'`; salida 1 → `Resultado sin pasar`.

**9.10 `Call 'Reagendar turno'`** (`n8n-nodes-base.executeWorkflow`, v1.3):
`source: database`, `workflowId` `ffX2QZ5G98mx0J4U` (modo `id`), `mode:
once`, `waitForSubWorkflow: true`, `onError: continueErrorOutput`. Inputs
`defineBelow` con el `schema` del trigger de `Reagendar turno` (5 campos):
`cliente_id` `={{ $json.cliente_id }}`; `turno_id` `={{ $json.turno_id }}`;
`nueva_fecha` `={{ $json.fecha }}`; `nueva_hora_inicio` `={{ $json.hora }}`;
`nuevo_dentista_id` `={{ String($json.candidato_id) }}`. Salida 0 → `¿Se
pasó?`; salida 1 (error) → `Resultado error`.

**9.11 `¿Se pasó?`** (`n8n-nodes-base.if`, v2.3): booleana "is true" sobre
`={{ $json.disponible === true }}`. Salida 0 → `Armar aviso`; salida 1 →
`Resultado sin pasar`.

**9.12 `Armar aviso`** (`n8n-nodes-base.code`, v2, `runOnceForAllItems`).
`{{NOMBRE_CLINICA}}` se escribe en el nodo con el valor real:

```js
const t = $('Elegir candidato').first().json;
const nombres = typeof t.nombres === 'string' ? JSON.parse(t.nombres || '{}') : (t.nombres || {});
const nuevo = nombres[String(t.candidato_id)] || '';
const pt = t.idioma === 'pt-BR';
const fechaTxt = iso => {
  const d = new Date(String(iso).slice(0, 10) + 'T12:00:00Z');
  return d.toLocaleDateString(pt ? 'pt-BR' : 'es-AR',
    { weekday: 'long', day: 'numeric', month: 'numeric', timeZone: 'UTC' }).replace(',', '');
};
const hola = t.paciente_nombre ? (pt ? `Oi ${t.paciente_nombre}` : `Hola ${t.paciente_nombre}`) : (pt ? 'Oi' : 'Hola');
const motivo = String(t.texto_aviso || '').trim()
  || (pt
    ? `${t.dentista_viejo_nombre} não vai mais atender na clínica a partir de ${fechaTxt(t.desde)}`
    : `${t.dentista_viejo_nombre} ya no va a atender en la clínica desde el ${fechaTxt(t.desde)}`);
const mensaje = pt
  ? `${hola}, aqui é da {{NOMBRE_CLINICA}}. ${motivo}. Sua consulta de ${fechaTxt(t.fecha)} às ${t.hora} continua igual, agora com ${nuevo}. Se preferir outro dia ou cancelar, me responde por aqui.`
  : `${hola}, te escribo de {{NOMBRE_CLINICA}}. ${motivo}. Tu turno del ${fechaTxt(t.fecha)} a las ${t.hora} sigue igual, ahora con ${nuevo}. Si preferís otro día o cancelarlo, respondeme por acá.`;
return [{ json: { telefono: t.telefono, mensaje } }];
```

Salida → `Call 'Avisar al paciente'`.

**9.13 `Call 'Avisar al paciente'`** (`n8n-nodes-base.executeWorkflow`, v1.3):
`source: database`, `workflowId` `JZEfWBgoX5MWKhxJ` (modo `id`), `mode:
once`, `waitForSubWorkflow: true`, `onError: continueRegularOutput` (el
sub-workflow ya avisa por Telegram sus propias fallas). Inputs `defineBelow`:
`telefono` `={{ $json.telefono }}`; `mensaje` `={{ $json.mensaje }}`;
`origen` `baja de dentista`. Salida → `Esperar entre mensajes`.

**9.14 `Esperar entre mensajes`** (`n8n-nodes-base.wait`, v1.1): `amount`
20, `unit: seconds`. Salida → `Resultado pasado`.

**9.15 `Resultado pasado`** (`n8n-nodes-base.set`, v3.4, `mode: manual`,
`includeOtherFields: false`):
- `baja_id` (number) `={{ $('Elegir candidato').first().json.baja_id }}`
- `turno_id` (number) `={{ $('Elegir candidato').first().json.turno_id }}`
- `paciente` (string) `={{ $('Elegir candidato').first().json.paciente_nombre ?? '' }}`
- `telefono` (string) `={{ $('Elegir candidato').first().json.telefono }}`
- `fecha` (string) `={{ $('Elegir candidato').first().json.fecha }}`
- `hora` (string) `={{ $('Elegir candidato').first().json.hora }}`
- `resultado` (string) `pasado`
- `a_dentista_id` (number) `={{ $('Elegir candidato').first().json.candidato_id }}`
- `turno_nuevo_id` (number) `={{ $('Call \'Reagendar turno\'').first().json.turno_id ?? null }}`
- `aviso` (string) `={{ $('Call \'Avisar al paciente\'').first().json.motivo ?? 'error' }}`
- `detalle` (string) `={{ $('Call \'Reagendar turno\'').first().json.aviso ?? '' }}` (trae `quedaron_dos_turnos` si el viejo no se pudo cancelar)

Salida → `Loop Over Items` (entrada 0).

**9.16 `Resultado sin pasar`** (Set, igual configuración):
- `baja_id`, `turno_id`, `paciente`, `telefono`, `fecha`, `hora`: igual que
  9.15 pero desde `$('Loop Over Items').first().json` (mismos nombres de
  campo de `Turnos a pasar`: `baja_id`, `turno_id`, `paciente_nombre`,
  `telefono`, `fecha`, `hora`)
- `resultado` (string) `sin_pasar`
- `detalle` (string) `={{ $('Loop Over Items').first().json.en_renegociacion ? 'renegociación abierta' : ($json.motivo ? 'rechazado: ' + $json.motivo : 'nadie libre a esa hora') }}`

Salida → `Loop Over Items` (entrada 0).

**9.17 `Resultado error`** (Set, igual configuración): los mismos 6 campos
desde `$('Loop Over Items').first().json`; `resultado` (string) `error`;
`detalle` (string) `={{ String($json.error?.message ?? $json.error ?? 'error sin detalle') }}`.
Salida → `Loop Over Items` (entrada 0).

**9.18 `Armar resumen`** (`n8n-nodes-base.code`, v2, `runOnceForAllItems`):

```js
const filas = $input.all().map(i => i.json);
const por_baja = {};
for (const f of filas) (por_baja[f.baja_id] ??= []).push(f);
return [{ json: { por_baja, filas } }];
```

Salida → `Actualizar estados`.

**9.19 `Actualizar estados`** (`n8n-nodes-base.postgres`, v2.7,
`executeQuery`, `alwaysOutputData: true`, `executeOnce: true`,
`retryOnFail: false`,
`options.queryReplacement` `={{ [ JSON.stringify($json.por_baja ?? {}) ] }}`):

```sql
WITH pend AS (
  SELECT b.id,
         count(t.id) FILTER (
           WHERE (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
         ) AS quedan
  FROM bajas_dentistas b
  LEFT JOIN turnos t ON t.dentista_id = b.dentista_id
                    AND t.estado = 'confirmado'
                    AND t.fecha > b.ultimo_dia
  WHERE b.estado = 'programada'
  GROUP BY b.id
)
UPDATE bajas_dentistas b
   SET estado = CASE WHEN pend.quedan > 0 THEN 'programada'
                     WHEN b.corte_at IS NOT NULL THEN 'cerrada'
                     ELSE 'turnos_resueltos' END,
       turnos_resueltos_at = CASE WHEN pend.quedan = 0 THEN now() ELSE NULL END,
       cerrada_at = CASE WHEN pend.quedan = 0 AND b.corte_at IS NOT NULL THEN now() ELSE NULL END,
       resumen = b.resumen || jsonb_build_array(jsonb_build_object(
                   'corrida', now(),
                   'resultados', coalesce(($1::jsonb) -> b.id::text, '[]'::jsonb),
                   'quedan', pend.quedan))
  FROM pend
 WHERE pend.id = b.id
RETURNING b.id::int AS baja_id, b.estado, pend.quedan::int AS quedan
```

Salida → `Armar aviso al técnico`.

**9.20 `Armar aviso al técnico`** (`n8n-nodes-base.code`, v2,
`runOnceForAllItems`):

```js
let cortes = [];
try { cortes = $('Cortar acceso vencido').all().map(i => i.json).filter(j => j.baja_id); } catch (e) {}
let filas = [];
try { filas = $('Armar resumen').first().json.filas || []; } catch (e) {} // no corre si no había turnos
const estados = $input.all().map(i => i.json).filter(j => j.baja_id);
const quedan = estados.reduce((s, e) => s + Number(e.quedan || 0), 0);
if (!cortes.length && !filas.length && !quedan) return [];

const lineas = ['Bajas de dentistas'];
for (const c of cortes) {
  lineas.push(`Acceso cortado: ${c.nombre} (id ${c.dentista_id}). A mano: sacarlo de Chatwoot y reasignar sus charlas; dejar de compartir su calendario de Google; marcar la letra como "se fue" en la ficha.`
    + (c.era_unico_del_consultorio ? ' Era el único dentista de su consultorio: preguntarle a la clínica a quién le llegan las preguntas de stock.' : ''));
}
const linea = f => `- ${f.paciente || 'sin nombre'} ${f.telefono}: ${f.fecha} ${f.hora} (${f.detalle || f.resultado})`;
const pasados = filas.filter(f => f.resultado === 'pasado');
if (pasados.length) lineas.push(`Turnos pasados a otro dentista y avisados: ${pasados.filter(f => ['ok', 'ok_sin_memoria'].includes(f.aviso)).length} de ${pasados.length}.`);
const sinAviso = pasados.filter(f => !['ok', 'ok_sin_memoria'].includes(f.aviso));
const dosTurnos = pasados.filter(f => f.detalle === 'quedaron_dos_turnos');
const llamar = filas.filter(f => f.resultado !== 'pasado');
if (llamar.length) lineas.push('Para que la clínica llame (el turno sigue con el dentista que se va):\n' + llamar.map(linea).join('\n'));
if (sinAviso.length) lineas.push('Pasados pero el aviso no salió, llamar:\n' + sinAviso.map(linea).join('\n'));
if (dosTurnos.length) lineas.push('Quedaron dos turnos (el viejo no se canceló), revisar:\n' + dosTurnos.map(linea).join('\n'));
if (quedan > llamar.length) lineas.push(`Quedan ${quedan} turnos pendientes en total; se siguen procesando mañana.`);
// Telegram corta a 4096 caracteres: se parte en varios mensajes, sin perder líneas.
const partes = [];
let actual = '';
for (const l of lineas.join('\n\n').split('\n')) {
  if (actual && (actual.length + l.length + 1) > 3900) { partes.push(actual); actual = ''; }
  actual += (actual ? '\n' : '') + l;
}
if (actual) partes.push(actual);
return partes.map(texto => ({ json: { texto } }));
```

Salida → `Avisar al técnico`.

**9.21 `Avisar al técnico`** (`n8n-nodes-base.telegram`, v1.2, `resource:
message`, `operation: sendMessage`): `chatId` `<TELEGRAM_CHAT_ID>`; `text`
`={{ $json.texto }}`; `additionalFields: {}`; `onError` por defecto (si
Telegram falla, la ejecución queda en error y avisa `Notificación de error`:
la lista no se pierde en silencio). Sin salida.

**Conexiones del workflow nuevo (una por línea, todas `main`):**
- `Cada mañana` 0 → `Cortar acceso vencido` 0
- `Cortar acceso vencido` 0 → `Turnos a pasar` 0
- `Turnos a pasar` 0 → `¿Hay turnos?` 0
- `¿Hay turnos?` 0 → `Loop Over Items` 0
- `¿Hay turnos?` 1 → `Actualizar estados` 0
- `Loop Over Items` 0 → `Armar resumen` 0
- `Loop Over Items` 1 → `¿Se puede pasar?` 0
- `¿Se puede pasar?` 0 → `Call 'Consultar disponibilidad'` 0
- `¿Se puede pasar?` 1 → `Resultado sin pasar` 0
- `Call 'Consultar disponibilidad'` 0 → `Carga del día` 0
- `Carga del día` 0 → `Elegir candidato` 0
- `Call 'Consultar disponibilidad'` 1 → `Resultado error` 0
- `Elegir candidato` 0 → `¿Hay candidato?` 0
- `¿Hay candidato?` 0 → `Call 'Reagendar turno'` 0
- `¿Hay candidato?` 1 → `Resultado sin pasar` 0
- `Call 'Reagendar turno'` 0 → `¿Se pasó?` 0
- `Call 'Reagendar turno'` 1 → `Resultado error` 0
- `¿Se pasó?` 0 → `Armar aviso` 0
- `¿Se pasó?` 1 → `Resultado sin pasar` 0
- `Armar aviso` 0 → `Call 'Avisar al paciente'` 0
- `Call 'Avisar al paciente'` 0 → `Esperar entre mensajes` 0
- `Esperar entre mensajes` 0 → `Resultado pasado` 0
- `Resultado pasado` 0 → `Loop Over Items` 0
- `Resultado sin pasar` 0 → `Loop Over Items` 0
- `Resultado error` 0 → `Loop Over Items` 0
- `Armar resumen` 0 → `Actualizar estados` 0
- `Actualizar estados` 0 → `Armar aviso al técnico` 0
- `Armar aviso al técnico` 0 → `Avisar al técnico` 0

Con 0 turnos, `¿Hay turnos?` va directo a `Actualizar estados`: igual se
marcan las bajas sin turnos y sale el Telegram del corte, si hubo.

## Próximos pasos

1. ✅ (18/11) Dueño contestó las 4 preguntas.
2. ✅ (19/11) Codex revisó el encargo en solo lectura de archivos: 9
   hallazgos incorporados (barrido sin cerrar turnos que no ocurrieron,
   obras sociales sin apagar, `executeOnce`, rotación de los 40,
   escrituras sin reintento, Telegram partido, carga del día por vuelta,
   dos bajas del mismo consultorio, nota de "Tono" en `Preparar entrada`).
3. OK de Dueño al plan entero.
4. Etapa 2 **después** de que (a) esté publicado entero (tanda 2 incluida).

Escalones de la construcción (se encadenan sin pausa una vez aprobados):

| Escalón | Qué | Quién |
|---|---|---|
| 0 | Migración 0006 y permisos de `claude_pruebas` | Claude, con OK de Dueño (`apply_migration`) |
| 1 | Cambios 1-6: freno de fechas en la consulta y las cuatro de agendar, `excluir_turno_id` | Codex |
| 2 | Cambios 7-8: recordatorios y barrido (siguen apagados) | Codex |
| 3 | Cambio 9: workflow nuevo, inactivo | Codex |

**Cargar una baja (técnico, cuando la clínica avisa):**

```sql
insert into bajas_dentistas (dentista_id, ultimo_dia, texto_aviso)
values (<id del dentista>, '<AAAA-MM-DD>', null);  -- null = texto por defecto
```

con `python scripts/db.py sql "…" --motivo "baja de <Dentista X>"`. Para
anularla: `update bajas_dentistas set estado = 'anulada' where id = <n>`.

**Si vuelve:** `rol = 'dentista'`, sus horarios y precios (3.1 del manual), y la baja vieja a `estado = 'anulada'` (si no, el freno
sigue actuando sobre las fechas posteriores a su `ultimo_dia`).

**Mientras tanto, si un dentista se va antes de que esto exista** (plan de
emergencia, para el manual 3.2): `aviso_cambios_horas = 0` y borrar sus
horarios (así no entran turnos nuevos); pasar cada turno futuro con
`Reagendar turno` a otro dentista por `ZZ Probar sub-workflow` y avisar con
`Avisar al paciente`; el día después, aplicar solo el cambio 0 (no depende de
nada) y hacer a mano el corte de la decisión 2 con `db.py`, más los pasos a
mano de la decisión 8. Ojo con el hueco de la decisión 6: sin el cambio 3b,
pasar un turno a otro dentista del mismo consultorio a la misma hora falla.

## Verificación

Casos nuevos (con el dentista de prueba 36 y contactos de prueba de
`probar.py`; nada real). Hora de inicio en UTC al empezar. Antes de B5,
anotar los valores de 36 (`aviso_cambios_horas`, `chatwoot_agent_id`,
horarios, precios) para la limpieza.

| # | Preparación | Qué se hace | Resultado esperado | Qué queda en la base |
|---|---|---|---|---|
| B1 | Baja de 36 con `ultimo_dia` = mañana | `Consultar disponibilidad` para 36, mañana y pasado | Mañana: horarios normales. Pasado: `slots: []`, `dias_que_atiende: []`, `no_atiende_desde` | Nada |
| B1b | Ídem | `Consultar disponibilidad` de otro dentista con 36 en `otros_dentistas_ids`, pasado mañana | 36 no figura en `slots_en_otros` / `hora_deseada_en_otros` | Nada |
| B2 | Ídem | `Agendar turno` con 36 pasado mañana | `disponible: false`, `motivo: dentista_no_atiende_esa_fecha` | Ningún turno nuevo |
| B3 | Ídem | `Agendar turno (dentista)` como 36, pasado mañana | Rechazo con el mismo motivo | Ídem |
| B10 | Ídem + turno de 36 pasado mañana | `Reagendar turno` y `Reagendar turno (dentista)` (mismo dentista) a otra hora de ese día | Rechazo `dentista_no_atiende_esa_fecha` | Turno y evento de Calendar sin cambios |
| B11 | Turno de un dentista y otro dentista del **mismo consultorio** libre a esa hora | `Reagendar turno` a la misma hora con `nuevo_dentista_id` | Pasa (no choca contra el turno viejo); con un tercer turno superpuesto real del consultorio, rechaza | Un turno nuevo, el viejo `cancelado` |
| B4 | Baja de 36; 3 turnos suyos después del último día: uno que otro dentista puede tomar a esa hora, uno que nadie puede tomar, uno con renegociación `pendiente` | Correr `Procesar bajas de dentistas` (`execute_workflow` manual; mensajes solo a contactos de prueba) | 1.º pasado al dentista libre con menos turnos ese día y aviso al paciente; 2.º y 3.º en "Para que la clínica llame". Telegram con todo | 1.º: turno nuevo, viejo `cancelado`, `modificado_por` completo, evento movido, aviso en `mensajes_historial`. Baja `programada` (quedan 2), `resumen` con la corrida |
| B5 | B4 terminado, `ultimo_dia` ya pasado | Correr el proceso otra vez | Corte de acceso y lista de lo que es a mano; el 2.º y 3.º vuelven a la lista; el 1.º no se toca | 36: `rol = 'ex_dentista'`, `mostrar_a_pacientes = false`, `aviso_cambios_horas = 0`, sin horarios ni precios; sus filas de `obras_sociales` intactas. `corte_at` puesto |
| B5b | B5; cancelar a mano (db.py) el 2.º y 3.º | Correr el proceso | Baja `cerrada` | `cerrada_at` y `turnos_resueltos_at` puestos |
| B6 | B5 | Desde el número de prueba de 36: "qué turnos tengo mañana" | Lo atiende el Cerebro como paciente, no el Asesor | Sin cambios en turnos |
| B7 | Paciente de prueba cuyo último turno era con 36 | Pide hablar con su dentista (derivación) | La consulta les llega a todos los dentistas activos | Nota privada en Chatwoot |
| B8 | Baja `anulada` antes del último día | Correr el proceso y `Consultar disponibilidad` pasado el último día | El proceso no hace nada; la consulta da horarios normales | Sin cambios |
| B9 | B5, con un turno de 36 del último día sin cerrar | Correr `Barrido de turnos sin confirmar` y `Enviar recuento` con `test_workflow` (pinData) | El barrido cierra el turno de 36 y descuenta; 36 no aparece en "Dentistas a revisar" de los crons que mandan mensajes | Movimientos de stock del turno de prueba |
| B12 | Como B4, con el envío del aviso forzado a fallar (teléfono de prueba sin conversación en Chatwoot) | Correr el proceso | El turno se pasa igual; figura en "Pasados pero el aviso no salió"; el turno siguiente se procesa igual | Un solo turno nuevo |
| B13 | Candidato con su propia baja anterior a la fecha del turno | Correr el proceso | No se elige a ese candidato | Nada con él |
| B14 | Turno de 36 posterior a la baja, sin resolver | Correr `Enviar recordatorios de turnos` (pinData) | No sale recordatorio para ese turno | Nada |
| B15 | Baja cargada con `ultimo_dia` = ayer (se fue de golpe) | Correr el proceso | Primero el corte, después los turnos: a 36 no le llega ningún aviso de cambio | Como B4 + B5 |
| B17 | B5 con un turno de 36 posterior al último día, sin resolver, cuya fecha ya pasó | Correr el barrido (pinData) | El barrido **no** toma a 36 (no da por atendido un turno que no ocurrió) | Sin movimientos de stock de 36 |
| B18 | Obra social cargada solo para 36 (`obras_sociales.dentista_id` = 36), paciente con esa obra social y turno de 36 posterior a la baja; otro dentista libre que no la toma | Correr el proceso después del corte | El turno no se pasa a quien no toma la obra social: va a la lista para llamar | Sin turno nuevo |
| B19 | Dos bajas con `ultimo_dia` = ayer, del mismo consultorio | Correr el proceso | Dos cortes, una sola pasada de turnos; ambos con "era el único de su consultorio" si no queda otro | Sin turnos duplicados |
| B20 | 41 turnos de 36 posteriores a la baja; los 40 primeros sin nadie libre, el 41.º con alguien libre | Correr el proceso dos veces (dos días simulados) | 1.ª: 40 a la lista. 2.ª: el 41.º se intenta primero y se pasa | El 41.º pasado |
| B21 | 3 turnos de 36 el mismo día y hora distinta, dos candidatos libres con la misma carga | Correr el proceso | Se reparten (el segundo turno va al otro candidato, porque `Carga del día` ya cuenta el primero) | Turnos nuevos repartidos |
| B22 | Resumen largo (más de 4.000 caracteres) | Correr `Armar aviso al técnico` con pinData | Varios mensajes de Telegram, ninguna línea perdida | Nada |
| B16 | 36 con un precio propio | Después de B5, "cuánto sale una limpieza" como paciente | El rango no incluye su precio | Sin filas de 36 en `precios_tratamientos` |

**Lo que no se puede romper:** `pruebas/casos.md` **entero** (es L);
sacar, cancelar y reagendar turno 2-3 veces cada uno; reagendar con otro
dentista desde el Cerebro (usa el `excluir_turno_id` nuevo); bloqueo de
agenda + renegociación de hoy; "el dentista de siempre"; freno por
tratamiento y por obra social; `Consultar disponibilidad` desde el Asesor
(sin `cliente_id`).

**Limpieza:** con `db.py`, turnos y eventos de prueba, renegociaciones de
prueba, las filas de `bajas_dentistas` de prueba, y 36 como estaba (rol
`dentista` y los valores anotados).

## De dónde salen los datos de este plan

Sin archivo `-proceso.md` aparte: es corto. Leído el 18-19/11 en solo
lectura: restricciones y claves foráneas de `clientes` en Supabase (`rol`
solo admite `cliente` y `dentista`); en n8n, `Consultar disponibilidad`
completo, `Revalidar slot libre` y triggers de `Agendar turno`, `Reagendar
turno`, `Agendar turno (dentista)` y `Reagendar turno (dentista)`, respuestas
de `Reagendar turno` y `Avisar al paciente`, `Buscar dentistas a avisar`
(cambiado el 19/11), `Avisos que tocan` y `Barrido de turnos sin confirmar`
completo; notas de `nodos/` de `Avisar cambio al dentista` (nodo 01) y
`Registrar cierre de día`; prompts del Cerebro y la Renegociación;
`asignar-dentista.md` decisión 1; `manual-instalacion.md` 3.1 y 3.2;
`dentistas-desde-la-base.md`. Revisión de Codex de las decisiones (18/11,
solo archivos): 8 hallazgos, todos incorporados.
