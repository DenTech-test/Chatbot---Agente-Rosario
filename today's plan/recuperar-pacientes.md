> **Tamaño:** L · **Construye:** Codex (workflows) + Claude (prompts y migración) · **Etapa actual:** 4. Probar, primera parte sin OpenAI (inicio 22/10 23:42 UTC)
> - [x] 1 Planificar (OK Dueño 2026-10-22: construir ya; publicar Cerebro/Asesor y probar por la bandeja después de cerrar 50/54 y con crédito)
> - [x] 2 Construir (22/10: migración por Claude con OK; Codex R1-R6 + K1-K4 + L1; prompts v42/v30 armados por Claude y pegados por Codex, verificados idénticos) · [x] 3 Validar (vuelta 2: K1 corregido por Claude, Sonnet "coincide") · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo** (re-listados por `n8n-nativo` el 2026-10-22 22:10 UTC):
> - Se cambian: `Cerebro del agente` (`5ap95dap1xBGUVTw`): 2026-10-18T19:29:03.895Z · `Asesor dentista` (`ATCmt3cnHKezcwZw`): 2026-10-18T19:24:54.858Z
> - Se reusan sin cambios: `Avisar al paciente` (`JZEfWBgoX5MWKhxJ`): 2026-10-16T20:54:54.199Z
> - Nuevos (creados por Codex el 22/10, borrador, sin publicar): R1 `Guardar preferencia de mensajes` (`CLRNR1iyKo13xoid`) · R2 `Recuperar pacientes` (`DdCOPZntETXlYZKo`, inactivo) · R3 `Cerrar casos de recuperación` (`7wzdjUffhkb8rF8s`) · R4 `Abrir casos de recuperación` (`Nc3pubwCvUd6QMhU`) · R5 `Enviar mensajes de recuperación` (`4tUhBAtLSV6TcMgl`) · R6 `Resumen mensual de recuperación` (`wyywC4mhBbYgFXdF`, inactivo); todos con updatedAt 2026-10-22T23:33Z
> - Después de construir: Cerebro 2026-10-22T23:37:18.024Z · Asesor 2026-10-22T23:37:32.334Z (respaldos de antes: `respaldos-n8n/<id>-2026-10-22-1955.json`)
> - Base: migración nueva (3 tablas + columnas en `clientes` y `tratamientos`)

# Recuperar pacientes y consultas perdidas (temas 4 y 20)

> Abierto 22/10, etapa 1 (Planificar), sin nada construido. Sale de
> `ideas-de-reuniones.md`, temas 4 y 20 (cubo 2). Tamaño estimado: L
> (cron nuevo, plantillas de Meta, permiso del paciente, cambios de prompt y
> de base). Decisión de Dueño (22/10): se construye **antes de la salida**,
> como demo de venta.

## Qué resuelve

Dos tipos de paciente que se pierden:

- **Tema 4, ya fue paciente:** canceló y no volvió a sacar turno, no vino, o
  hace mucho que no viene.
- **Tema 20, nunca sacó turno:** escribió, preguntó y no agendó.

El bot les escribe para que vuelvan, con una oferta fija si la clínica quiere.

## Lo que ya hay en el sistema

- `turnos.estado` ya acepta `ausente`. Lo escribe `Registrar cierre de día`
  (`fsXcGxrDrZO6IbQS`) con la lista `ausentes` que da el dentista al cierre
  del día (la función de stock que nombró Dueño: sirve tal cual).
  **Ojo:** si el dentista no contesta, el barrido de las 06:00 pasa todo a
  `atendido`; un ausente sin marcar se pierde. Y los crons del cierre siguen
  en borrador hasta el paso 46 de stock (`Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`): mientras
  no se prendan, nadie queda `ausente`.
- La base ya tiene pacientes "reales" (gente de la clínica, todavía sin
  mensajes; memoria `project_turnos_son_de_prueba`).
- Regla de Meta, la misma con integrador (Twilio): hasta 24 h después del
  último mensaje del paciente se le escribe un mensaje normal (tarifa
  "utilidad", ~US$0,012 en Argentina, `integrador-whatsapp.md`). Después,
  solo con una plantilla aprobada; la de marketing sale entre US$0,02 y 0,07
  según la fuente (a confirmar con Twilio). Twilio suma su recargo por
  mensaje, pero no cambia la regla.

## Decisiones de Dueño (22/10)

| # | Tema | Decisión |
|---|---|---|
| 1 | Casos del tema 4 | Los tres: canceló y no volvió, no vino, hace mucho que no viene |
| 2 | Cuándo se escribe | 2 días después de cancelar, 1 día después de faltar, 3 meses después del último turno |
| 4 | "No vino" | Lo marca el dentista, con el cierre de día que ya existe |
| 5 | Casos del tema 20 | Preguntó y no agendó, dejó la reserva por la mitad, dijo "lo pienso". Quien dijo "no, gracias" queda afuera |
| 6 | Ventana barata | Usar las 24 h para el tema 20, con un **horario de no escribir** (ej.: 00 a 06): si el aviso cae ahí, espera a que termine |
| 8 | Dejar de insistir | Solo cuando el paciente pide que no le escriban más |
| 9 | "No escribirle" | El dentista puede marcar a un paciente para que no se le escriba |
| 11 | Textos | Los escribe el sistema (plantillas armadas por nosotros) |
| 12 | Aviso del descuento | El bot le avisa al dentista y le dice al paciente que mencione el descuento al llegar |
| 13 | Oferta | Fija; el bot no negocia |
| 14 | Costo de plantillas | Incluido en el abono (Dueño, 14/11; antes decía "se cobra aparte a la clínica") |
| 15 | Informe de "pacientes recuperados" | Opcional, no es el argumento principal |
| 16 | Permiso | Se le pide permiso al paciente; solo se le escribe a quien dijo que sí |
| 18 | Con qué dentista | Con su dentista si tiene lugar; si no, el sistema ofrece otros horarios con ese o con otro y el paciente elige |
| 19 | Aviso a la clínica | Las dos cosas: en el momento y en el resumen del mes |
| 21 | Cuándo | Antes de la salida |
| 6b | Tema 20: cuándo | Entre 6 y 10 h después del último mensaje del paciente (parámetro, 8 por defecto). Horario de no escribir: 22 a 08. Con esos valores nunca se pasa de las 24 h: el peor caso es 10 h + 10 h de noche = 20 h |
| 7 | Intentos por caso | Canceló: día 2 y día 5. No vino: día 1 y día 3. Hace mucho: 3 meses, 3 meses y 2 semanas, 4 meses (los 3 meses cambian por tratamiento cuando la clínica conteste D10). Preguntó sin agendar: uno solo, dentro de las 24 h. Si no contesta, no se le escribe más |
| 17 | Tope | Arranque gradual (máx. 20 por día las primeras semanas; el resto sale en los días siguientes) + tope por mes en US$ que elige la clínica |
| 20b | Pacientes que ya están en la base | Opción a: solo se les escribe a los que acepten de ahora en adelante |
| 10 | A quién no se le escribe | Renegociación abierta; charla abierta con un dentista en Chatwoot; escribió en las últimas 48 h; marcado "no escribirle" por el dentista (= 9); pidió que no le escriban (= 8); no dio permiso (= 16). Un paciente en dos casos a la vez recibe una sola tanda |
| 10a | Tiene otro turno a futuro | **No se excluye:** se le escribe por el turno perdido y se le ofrece reprogramarlo o sumarlo a su próxima consulta, sin pisar el turno que sigue después (ej.: "Ricardo, cancelaste tu limpieza, ¿la reprogramamos o la sumamos a tu próxima consulta?") |
| 10a-1 | El turno a futuro es del **mismo** tratamiento que el perdido | No se le escribe: ya se recuperó solo. Lo de "sumarlo" se ofrece solo si el turno que viene es de otro tratamiento (22/10) |
| 10a-2 | Cómo se suma a la próxima consulta | (22/10) En este orden: 1) turno nuevo **pegado después** del que ya tiene (ej.: arreglo 10-11 → limpieza 11-12); 2) si está ocupado, **pegado antes** (9-10; agregado de Claude, Dueño puede sacarlo); 3) si los dos están ocupados, ofrecer **otro día**. Siempre dos turnos separados, como hoy (no se alarga el turno; la base no cambia). Si el turno es con otro dentista, el pegado va con quien tenga lugar en ese horario |
| 10e | Contestó "ahora no" | (22/10) El bot pregunta "¿te escribo más adelante?": si da fecha, esa; si no, 30 días |
| 4b | "Canceló" | (22/10) Solo cuenta si canceló el paciente; si canceló el dentista, se encarga la renegociación |
| — | Pruebas | Interruptor "solo paciente de prueba" (el 35) hasta la salida: ningún paciente de la base recibe nada antes |

## Preguntas abiertas

| # | Pregunta | Quién |
|---|---|---|
| 3 | Cada cuánto vuelve un paciente según el tratamiento (limpieza, controles…) | Dentistas: `cuestionario-clinica.md`, D10. Entra como valor en `tratamientos.meses_control`; sin dato, 3 meses |
| 12b | Qué promociones hacer, por tratamiento, y si vencen | Dentistas: `cuestionario-clinica.md`, D11. Entra como valor en `tratamientos.oferta_recuperacion` y `oferta_vence`; sin dato, sin promo |
| R-1 | ✅ **(22/10) Dueño eligió la b**: el diseño queda como está. Pregunta original: **Permiso y consultas sin turno (tema 20).** El paciente que preguntó y se fue nunca sacó turno, así que el bot nunca le pidió permiso (se pide al confirmar un turno, decisión D2). Si la regla 16 vale también para él, al tema 20 casi no le llega nadie. Ej.: Ana pregunta a las 10 cuánto sale una limpieza y no contesta más; a las 18 el sistema le escribiría "te escribo por lo que me consultaste sobre la limpieza, querés que te busque un turno?". **a)** No se le escribe: el permiso vale para todos (el tema 20 queda casi sin uso). **b)** Se le escribe una sola vez: es la misma charla que él empezó, dentro de las 24 h, y si contesta "no" o "no me escribas" no se le escribe más (**recomendación de Claude**: es lo que haría una secretaria; Meta lo permite sin plantilla dentro de las 24 h). El diseño de abajo está con la b; con la a cambian dos condiciones de SQL (anotadas) | Dueño |

## Lo que se decidió en el diseño (con el porqué)

Las decisiones de Dueño de arriba no se repiten acá. La investigación (tablas
reales, formato de teléfonos, por qué no se reusa cada cosa) está en
`recuperar-pacientes-proceso.md`.

### D1. Un "caso" por paciente, con sus intentos

Cada vez que un paciente entra en uno de los cuatro casos (canceló, faltó,
hace mucho que no viene, consultó sin sacar turno) se abre una fila en
`recuperacion_casos`. Cada mensaje que sale es una fila en
`recuperacion_envios`. **Por qué:** así se sabe en qué intento va cada uno, se
cuenta el tope por día y por mes, se arma el resumen del mes y no se manda
dos veces el mismo intento (`unique (caso_id, intento)`, la misma idea que
los recordatorios). Un índice único parcial deja **un solo caso abierto por
paciente** (decisión 10: una sola tanda).

Estados de un caso: `activa` (tiene intentos por mandar o esperando
respuesta) · `pausada` (dijo "ahora no") · `respondio` (contestó y no sacó
turno: no se insiste) · `recuperado` (sacó turno después del mensaje) ·
`sin_respuesta` (terminaron los intentos) · `cerrado` (pidió que no le
escriban, lo marcó el dentista, o volvió solo antes del primer mensaje) ·
`descartado` (consulta que no valía la pena, o que no se pudo mandar a tiempo).

### D2. El permiso se pide al confirmar un turno nuevo

Después de agendar con éxito, si el paciente todavía no contestó, el bot suma
en el mismo mensaje: "Una cosa más: te puedo escribir más adelante para
recordarte los controles o si sale alguna promo?". **Por qué:** es el momento
en que el paciente está contento y en la charla; preguntarlo en el primer
mensaje es raro. Si no contesta, se le vuelve a preguntar en el próximo turno
que saque (no hace falta guardar "ya le pregunté"). En cualquier momento,
"no me escriban más" lo apaga. Lo del tema 20, en la pregunta R-1.

### D3. Todo lo hace un solo workflow programado, en tres pasos

`Recuperar pacientes` corre cada 15 minutos y llama, en orden, a tres
sub-workflows: **cerrar** (quién ya volvió, quién contestó, a quién se le
vence algo), **abrir** (casos nuevos) y **enviar** (los mensajes que tocan).
**Por qué:** cada pieza se prueba sola con `ZZ Probar sub-workflow` y con una
hora inventada (`ahora`), sin esperar al reloj. Cerrar va primero para que un
paciente que ya sacó turno no reciba un mensaje en la misma corrida.

### D4. Nadie cambia los workflows de turnos: el cierre se deduce de la base

Que el paciente volvió se ve porque tiene un turno confirmado **después**
del primer mensaje y hasta 30 días después del último; si el caso es por un
turno cancelado o perdido, del mismo tratamiento (detalle en R3.2). Que contestó se ve en `mensajes_historial`.
**Por qué:** no hay que tocar Agendar, Reagendar ni Cancelar (los 6 workflows
que esperan a los temas 50 y 54), y funciona aunque el paciente saque el turno
hablando con el dentista. El aviso al dentista sale en la corrida siguiente
(como mucho, 15 minutos después).

### D5. Cuándo sale cada intento

- Tema 4: el día que toca (decisión 7) a la `hora_envio` de la clínica (10:00
  por defecto). El intento siguiente se calcula desde el día en que **salió**
  el anterior, con la misma distancia (canceló: 2 y 5 → 3 días después). Así,
  si un intento se atrasa (tope del día, 48 h, renegociación), los siguientes
  no se amontonan.
- Tema 20: `consulta_horas` (8) después del último mensaje del paciente; si
  cae en el horario de no escribir (22 a 08), sale a las 08. Si a las 23 h del
  último mensaje todavía no salió (tope, noche), se descarta: después de las
  24 h haría falta una plantilla paga, y ya no tiene sentido.
- Lo que espera (48 h, renegociación, charla con un dentista, noche, tope) no
  pierde el intento: queda para la corrida siguiente.

### D6. "Ahora no" retoma con un solo mensaje

Si el paciente dice "ahora no", el bot pregunta cuándo; el caso queda
`pausada` hasta esa fecha (o 30 días). Ese día sale **un** mensaje ("quedamos
en que te escribía por estos días…") y nada más. **Por qué:** retomar la
tanda entera sería insistir de más con alguien que ya avisó; Dueño decidió
"dejar de insistir solo si pide que no le escriban" (8), y un mensaje cumple.
Vale también para una consulta (tema 20): ese mensaje sale aunque hayan
pasado las 24 h y sin permiso previo, porque lo pidió él; con el integrador
va como plantilla (revisión de Codex, punto 4).

### D7. La oferta sale de la tabla de tratamientos y queda guardada en el caso

`tratamientos.oferta_recuperacion` (texto, ej. "10% de descuento en la
limpieza") y `oferta_vence` (fecha o vacío). El mensaje la suma si hay una
vigente para el tratamiento del turno perdido. La oferta que salió queda en el
caso: el bot la ve en su nota y el aviso al dentista la nombra. **Por qué:**
la clínica la carga con un `UPDATE` cuando conteste D11, sin tocar n8n
(memoria `feedback_clinica_elige_valores`).

### D8. El bot ve el caso en una nota, como con la renegociación

Antes del `AI Agent`, un nodo nuevo busca el caso abierto del paciente (con
mensaje en los últimos 7 días) y arma una "Nota interna" con el turno
perdido (con sus ids), el turno que ya tiene a futuro y la oferta. Igual que
`notaRenegociacionPendiente`. **Por qué:** el mensaje que salió ya queda en
la memoria del chat (lo guarda `Avisar al paciente`), pero sin los ids el
bot tendría que adivinar con qué dentista y tratamiento buscar horarios, y
la regla dura le prohíbe inventarlos.

### D9. Una sola herramienta para las preferencias, con quién la usa fijo

`Guardar preferencia de mensajes` sirve al Cerebro (`permiso_si`,
`permiso_no`, `ahora_no` con fecha) y al Asesor (`dentista_no_escribir`,
`dentista_si_escribir`). Quién llama va fijo en el nodo, no lo decide el
modelo: el paciente no puede usar las acciones del dentista.

### D10. Charla con un dentista = etiqueta `necesita-dentista` en Chatwoot

Antes de mandar, se miran todas las charlas del paciente en Chatwoot. Si
alguna tiene la etiqueta, o si Chatwoot no contesta, el mensaje espera a la
corrida siguiente. **Por qué:** es la marca que pone `Derivar a
dentista` y que saca `Devolver charla al bot`. No se mira el asignado: hay
charlas asignadas a Dueño de forma permanente.

### D11. Tope por día y por mes

Los topes se controlan en el momento de reservar cada mensaje (R5.8), no al
elegir la lista: así un paciente que espera no ocupa el lugar de otro.
`tope_diario` (20) cuenta mensajes reservados o enviados hoy. El tope por mes
suma un costo estimado por mensaje: `costo_plantilla_usd` (0,07, el más alto
de lo averiguado) para el tema 4 y `costo_ventana_usd` (0,012) para el tema
20; `tope_mensual_usd` en vacío = sin tope. Las consultas (tema 20) salen
primero porque se vencen. **Por qué estimado:** el costo real de Meta y
Twilio llega con la factura; para cortar a tiempo alcanza con una cuenta
conservadora.

### D12. Aviso al dentista y resumen del mes, al dentista del turno

Cuando un paciente vuelve, se le avisa al dentista del turno nuevo (con la
oferta, si hubo). El 1 de cada mes, a las 09:47, cada dentista recibe a
cuántos pacientes suyos se les escribió y cuántos volvieron, con los nombres.
**Por qué al dentista:** hoy no hay un rol "administración" (es la fase 2 del
plan maestro del Asesor); cuando exista, se suma como destinatario.

### D13. Interruptor doble, apagado hasta la salida

`recuperacion_ajustes.activo = false` y los dos programados se publican sin
activar (como los recordatorios y los crons de stock). Para probar:
`activo = true` con `solo_cliente_id = 35`, por `db.py`, y se vuelve a
apagar en la limpieza. En la salida: cargar D10/D11, sacar `solo_cliente_id`,
activar los dos programados.

### D14. Plantillas de Meta: fuera de este plan

Hoy todo sale como texto por Chatwoot con `Avisar al paciente`, igual que los
recordatorios. Con el integrador, los mensajes del tema 4 (fuera de las 24 h)
pasan a plantillas aprobadas: son 8 textos (abajo, en R5) y van con
`integrador-whatsapp.md`. El tema 20 sigue como texto común (dentro de las
24 h).

### D15. "Volvió solo" no se cuenta como recuperado

Si antes del primer mensaje el paciente ya sacó un turno del mismo
tratamiento (o, si hace mucho que no viene, cualquier turno), el caso se
cierra sin mandar nada y sin avisarle a nadie. **Por qué:** decisión 10a-1, y
el resumen del mes tiene que contar solo lo que logró el sistema.

### D16. Lo que se deja afuera a propósito

- Una cancelación dentro de una renegociación (el dentista bloqueó el día y
  el paciente prefirió cancelar) no abre caso: el paciente ya habló del tema.
- Casos de antes de `recuperacion_ajustes.desde` (el día que se instala): no
  se abren (decisión 20b). **Excepción, "hace mucho que no viene":** cuenta
  desde lo último entre el vencimiento y el día en que el paciente dio
  permiso. Así, alguien que vino hace un año y acepta hoy recibe el control,
  pero no por algo de antes de aceptar (Codex, punto 10).
- Si un paciente tiene varios antecedentes a la vez (faltó y canceló, por
  ejemplo), sale una sola tanda (faltó gana a canceló, que gana a "hace
  mucho") y los otros quedan absorbidos: no abren otra tanda después
  (Codex, punto 8).
- Tema 4 solo con permiso `si` (decisión 16). Tema 20: ver R-1.
- Una sola consulta (tema 20) por paciente cada 7 días, aunque escriba varias
  veces.

### D17. Si contesta cualquier cosa, no salen más mensajes automáticos

Cuando el paciente escribe después de un mensaje de seguimiento, el caso
pasa a `respondio` y no sale el intento siguiente, aunque haya escrito por
otra cosa. El bot tiene la nota (hasta 30 días) y le ofrece el turno una
vez, al final de lo que conteste (pipeline 11, paso 2b). **Por qué:** un
mensaje automático después de una charla con el bot queda robótico; y si
sacó turno, se cuenta igual (R3.2 incluye `respondio`). Codex (punto 9) lo
marcó como posible choque con la decisión 8; no lo es: la 8 habla de
cortar para siempre, y acá el paciente sigue pudiendo recibir una tanda
nueva por otro motivo más adelante.

### D18. Límite que se acepta: "no me escriban más" durante una renegociación

Con una renegociación abierta, los mensajes del paciente van al agente de
Renegociación, que no tiene la herramienta nueva: un "no me escriban más"
ahí no se guarda (Codex, punto 13). Se acepta: mientras dura la
renegociación no sale ningún mensaje de seguimiento (decisión 10), y
cuando termina, la charla vuelve al Cerebro. Sumar la herramienta a
Renegociación es otro agente y otro prompt; queda anotado para cuando se
toque ese agente.

## Alcance

Entra: la migración; los 6 workflows nuevos; los cambios en el Cerebro
(nodo de búsqueda, nota, herramienta, prompt v42) y en el Asesor (herramienta,
prompt v30); las pruebas; la publicación **sin activar** los programados.

No entra: plantillas de Meta (D14); activar los programados (salida);
prender los crons del cierre de día (paso 46 de stock: sin ellos nadie queda
`ausente`, así que "faltó" no se dispara solo hasta entonces); rol de
administración (D12).

## Encargo para el constructor

Va con marcadores; los valores reales están en `config/datos-clinica.local.md`.
**No tocar:** ningún workflow de turnos (Agendar, Reagendar, Cancelar, de
paciente o de dentista), `Avisar al paciente`, `Recepción anterior`, ni la
rama de renegociación del Cerebro. **Terminó cuando:** los 6 workflows nuevos
y los 2 cambiados pasan `validate_workflow` sin errores; R1 devuelve siempre
un ítem `{ ok, accion, mensaje }`; R2 y R6 quedan guardados sin activar.

Credenciales que se reusan: `Postgres account` (`BxgCJtUlvqAcshZQ`),
`Header Auth - Agente (chatwoot admin)` (`Go0HhtlskCjSC2sV`), `Aviso de
errores` (`MPve2V985WcfShFv`, Telegram, `chatId` = `<TELEGRAM_CHAT_ID>`),
`OpenAI Agente rosario` (`nZcUK9PRsR8ZtkKf`). Todos los workflows nuevos:
`executionOrder: v1`, `errorWorkflow` = `Notificación de error`
(`GauPCQRT2vpzfG9C`). Los Postgres nuevos que solo leen, o cuyo
`UPDATE` da lo mismo si se repite (R2.2, R3.3-R3.7, R4.2, R4.3, R4.7, R5.2,
R6.2, K1), van con `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries:
3000` (tema 49). **Sin reintento** (`retryOnFail: false`), porque repetirlos
cambia el resultado (patrón 36): R1.4, R3.2, R5.8 y R5.11. Todos los
Telegram: v1.2, `onError: continueRegularOutput`.

En cada sub-workflow, "ahora" es
`$('When Executed by Another Workflow').first().json.ahora || $now.toISO()`
(abajo, **`<AHORA>`**). Así las pruebas pasan una hora inventada. Lo que se
graba con fecha (envíos, `ultimo_envio_at`, `updated_at`) usa ese mismo
`<AHORA>`, no `now()`: en producción es lo mismo, y en las pruebas los topes
y la atribución cuentan con la hora inventada.

### Cambio 0 — Migración (la corre Dueño en el SQL Editor, como dice AGENTS.md; Claude la verifica en lectura)

```sql
begin;

alter table public.clientes
  add column seguimiento_permiso    text check (seguimiento_permiso in ('si', 'no')),
  add column seguimiento_permiso_at timestamptz,
  add column no_escribir_dentista   boolean not null default false;

alter table public.tratamientos
  add column meses_control       smallint check (meses_control between 1 and 36),
  add column oferta_recuperacion text,
  add column oferta_vence        date;

create table public.recuperacion_ajustes (
  id                    smallint primary key default 1 check (id = 1),
  activo                boolean not null default false,
  solo_cliente_id       bigint references public.clientes(id),
  desde                 timestamptz not null default now(),
  zona_horaria          text not null default 'America/Argentina/Buenos_Aires',
  silencio_desde        time not null default '22:00',
  silencio_hasta        time not null default '08:00',
  hora_envio            time not null default '10:00',
  consulta_horas        smallint not null default 8 check (consulta_horas between 6 and 10),
  cancelo_dias          smallint[] not null default '{2,5}',
  falto_dias            smallint[] not null default '{1,3}',
  inactivo_dias         smallint[] not null default '{0,14,30}',
  meses_control_defecto smallint not null default 3 check (meses_control_defecto between 1 and 36),
  dias_retomar          smallint not null default 30,
  dias_sin_respuesta    smallint not null default 14,
  tope_diario           smallint not null default 20,
  tope_mensual_usd      numeric(8,2),
  costo_plantilla_usd   numeric(6,4) not null default 0.07,
  costo_ventana_usd     numeric(6,4) not null default 0.012
);
insert into public.recuperacion_ajustes default values;

create table public.recuperacion_casos (
  id                   bigint generated by default as identity primary key,
  cliente_id           bigint not null references public.clientes(id) on delete cascade,
  tipo                 text not null check (tipo in ('cancelo', 'falto', 'inactivo', 'consulta')),
  turno_id             bigint references public.turnos(id) on delete set null,
  base_at              timestamptz not null,
  estado               text not null default 'activa' check (estado in
                         ('activa', 'pausada', 'respondio', 'recuperado', 'sin_respuesta', 'cerrado', 'descartado')),
  intento_siguiente    smallint not null default 1,
  proximo_envio_at     timestamptz,
  ultimo_envio_at      timestamptz,
  pausada_hasta        timestamptz,
  es_retomo            boolean not null default false,
  motivo_consulta      text,
  tratamiento_consulta text,
  oferta               text,
  motivo_cierre        text,
  turno_recuperado_id  bigint references public.turnos(id) on delete set null,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  unique (cliente_id, tipo, base_at)
);
create unique index recuperacion_un_caso_abierto
  on public.recuperacion_casos (cliente_id) where estado in ('activa', 'pausada');
create index recuperacion_casos_por_envio
  on public.recuperacion_casos (estado, proximo_envio_at);

create table public.recuperacion_envios (
  id              bigint generated by default as identity primary key,
  caso_id         bigint not null references public.recuperacion_casos(id) on delete cascade,
  intento         smallint not null,
  estado          text not null default 'reservado'
                  check (estado in ('reservado', 'enviado', 'fallido', 'sin_conversacion')),
  mensaje         text not null,
  oferta          text,
  costo_usd       numeric(6,4) not null default 0,
  conversation_id text,
  created_at      timestamptz not null default now(),
  unique (caso_id, intento)
);

alter table public.recuperacion_ajustes enable row level security;
alter table public.recuperacion_casos   enable row level security;
alter table public.recuperacion_envios  enable row level security;

grant select, insert, update, delete on public.recuperacion_ajustes,
  public.recuperacion_casos, public.recuperacion_envios to n8n_app;
grant usage, select on sequence public.recuperacion_casos_id_seq,
  public.recuperacion_envios_id_seq to n8n_app;

-- Pruebas (pruebas-automaticas.md): Claude cambia ajustes y escribe casos y envíos.
grant select, update on public.recuperacion_ajustes to claude_pruebas;
grant select, insert, update, delete on public.recuperacion_casos,
  public.recuperacion_envios to claude_pruebas;
grant usage, select on sequence public.recuperacion_casos_id_seq,
  public.recuperacion_envios_id_seq to claude_pruebas;
create policy claude_lee on public.recuperacion_ajustes for select
  to claude_pruebas using (true);
create policy claude_cambia on public.recuperacion_ajustes for update
  to claude_pruebas using (true) with check (true);
create policy claude_escribe on public.recuperacion_casos for all
  to claude_pruebas using (true) with check (true);
create policy claude_escribe on public.recuperacion_envios for all
  to claude_pruebas using (true) with check (true);

do $$
declare t text;
begin
  foreach t in array array['recuperacion_ajustes','recuperacion_casos','recuperacion_envios'] loop
    execute format('create trigger auditar_claude after insert or update or delete
      on public.%I for each row execute function public.auditar_claude()', t);
    execute format('create trigger tope_claude_update after update on public.%I
      referencing old table as filas for each statement
      execute function public.tope_claude()', t);
    execute format('create trigger tope_claude_delete after delete on public.%I
      referencing old table as filas for each statement
      execute function public.tope_claude()', t);
  end loop;
end $$;

commit;
```

✅ **(22/10, 22:55 UTC) Aplicada por Claude con `apply_migration`
(`recuperar_pacientes`), con OK explícito de Dueño (fuera de casa).**
Verificado: 3 tablas con RLS y 3 triggers cada una; ajustes con 1 fila y
`activo = false`; 3 columnas nuevas en `clientes` y 3 en `tratamientos`;
`n8n_app` tiene `bypassrls`. Prueba de `db.py`: insert en
`recuperacion_casos` → cambio 2324 → `deshacer 2324` → 0 filas.

Verificación (Claude): RLS prendido y 3 triggers en cada tabla nueva; 1 fila
en ajustes (`activo = false`); columnas nuevas en `clientes` (todas en
`NULL`/`false`) y `tratamientos`. Prueba de `db.py`: un `insert` en
`recuperacion_casos` aparece en `db.py auditoria` y `db.py deshacer` lo borra.
Antes de correrla, revisar con Codex si `n8n_app` necesita `grant update` en
las columnas nuevas de `clientes` (hoy ya escribe esa tabla).

✅ **12/11: hecho como `migraciones/0003-recuperar-pacientes-e-idioma.sql`**
(el número 0002 lo tomó obra social), en `config/esquema-base.sql` y en
`pruebas-automaticas.md` (los tres bloques). Falta registrarla en la base
actual (`manual-instalacion.md`, pieza 0.1). Texto original:
Al cerrar: **(25/10) sacarla como `migraciones/0002-recuperar-pacientes.sql`**
(registrada en `esquema_migraciones` de DEV y aplicada en la clínica de ensayo
con el método a mano de `actualizar-clinicas.md`; hallazgo de
`armar-dev-y-ensayo.md`, `#### Resultado del bloque 2`), `config/esquema-base.sql` (tablas, columnas, grants, cuenta de
tablas), `pruebas-automaticas.md` ("Instalación", "Desinstalar" y "Modo
producción", con el mismo criterio que los recordatorios: en producción
Claude solo escribe casos y envíos de pacientes de prueba, y no cambia los
ajustes).

### Cambio R1 — workflow nuevo `Guardar preferencia de mensajes` (sub-workflow, `4-Compartidas`)

**R1.1 `When Executed by Another Workflow`** (`executeWorkflowTrigger` v1.1,
`inputSource: workflowInputs`): `cliente_id` (number), `quien` (string:
`paciente` | `dentista`), `accion` (string), `fecha` (string, `AAAA-MM-DD` o
vacío).

**R1.2 `Validar pedido`** (Code v2, `runOnceForEachItem`):

```js
const e = $json;
const permitidas = {
  paciente: ['permiso_si', 'permiso_no', 'ahora_no'],
  dentista: ['dentista_no_escribir', 'dentista_si_escribir'],
};
const accion = String(e.accion || '').trim();
const quien = String(e.quien || '').trim();
const id = Number(e.cliente_id);
let fecha = String(e.fecha || '').trim();
if (!Number.isInteger(id) || id <= 0) {
  return { json: { valido: false, accion, mensaje: 'Falta el paciente: no se guardó nada.' } };
}
if (!(permitidas[quien] || []).includes(accion)) {
  return { json: { valido: false, accion, mensaje: `La acción "${accion}" no está permitida acá: no se guardó nada.` } };
}
if (accion === 'ahora_no' && fecha) {
  const zona = 'America/Argentina/Buenos_Aires';
  const hoy = $now.setZone(zona).toISODate();
  const tope = $now.setZone(zona).plus({ days: 365 }).toISODate();
  const ok = /^\d{4}-\d{2}-\d{2}$/.test(fecha) && DateTime.fromISO(fecha).isValid && fecha > hoy && fecha <= tope;
  if (!ok) {
    return { json: { valido: false, accion, mensaje: 'Esa fecha no sirve: tiene que ser un día que venga, dentro de un año, en formato AAAA-MM-DD. Pedile otra o mandá la acción sin fecha.' } };
  }
} else {
  fecha = '';
}
return { json: { valido: true, cliente_id: id, accion, fecha } };
```

**R1.3 `¿Válido?`** (If v2.2): boolean `={{ $json.valido === true }}` is
true → R1.4 · false → R1.6.

**R1.4 `Guardar preferencia`** (Postgres v2.6, executeQuery,
`alwaysOutputData: true`). Query Replacement
`={{ [$json.cliente_id, $json.accion, $json.fecha] }}`:

```sql
with aj as (select * from recuperacion_ajustes where id = 1),
cl as (
  update clientes set
    seguimiento_permiso = case $2 when 'permiso_si' then 'si' when 'permiso_no' then 'no'
                                  else seguimiento_permiso end,
    seguimiento_permiso_at = case when $2 in ('permiso_si', 'permiso_no') then now()
                                  else seguimiento_permiso_at end,
    no_escribir_dentista = case $2 when 'dentista_no_escribir' then true
                                   when 'dentista_si_escribir' then false
                                   else no_escribir_dentista end
  where id = $1 and rol = 'cliente'
  returning id
),
cerrar as (
  update recuperacion_casos c set estado = 'cerrado', motivo_cierre = $2, updated_at = now()
  where c.cliente_id = $1 and $2 in ('permiso_no', 'dentista_no_escribir')
    and c.estado in ('activa', 'pausada', 'respondio')
  returning c.id
),
pausar as (
  -- Un solo caso: el del último mensaje que salió. Si ya estaba pausado,
  -- cambia la fecha (el paciente puede correrla).
  update recuperacion_casos c set estado = 'pausada', updated_at = now(),
    pausada_hasta = ((coalesce(nullif($3, '')::date,
                               (now() at time zone aj.zona_horaria)::date + aj.dias_retomar)
                      + aj.hora_envio) at time zone aj.zona_horaria)
  from aj
  where $2 = 'ahora_no'
    and c.id = (select x.id from recuperacion_casos x
                where x.cliente_id = $1 and x.estado in ('activa', 'respondio', 'pausada')
                  and x.ultimo_envio_at is not null
                order by x.ultimo_envio_at desc limit 1)
  returning c.pausada_hasta, aj.zona_horaria
)
select (select count(*) from cl)::int as cliente_ok,
       (select count(*) from cerrar)::int as cerrados,
       (select count(*) from pausar)::int as pausados,
       (select to_char(p.pausada_hasta at time zone p.zona_horaria, 'DD/MM') from pausar p limit 1) as retomar_el;
```

**R1.5 `Respuesta`** (Code v2, `runOnceForEachItem`):

```js
const r = $json;
const v = $('Validar pedido').first().json;
if (!r.cliente_ok) {
  return { json: { ok: false, accion: v.accion, mensaje: 'No encontré a ese paciente: no se guardó nada.' } };
}
const textos = {
  permiso_si: 'Guardado: se le puede escribir más adelante.',
  permiso_no: 'Guardado: no se le escribe más.',
  dentista_no_escribir: 'Guardado: el sistema no le va a escribir a este paciente.',
  dentista_si_escribir: 'Guardado: el sistema le puede volver a escribir a este paciente.',
  ahora_no: r.pausados > 0
    ? `Guardado: se le vuelve a escribir el ${r.retomar_el}.`
    : 'No había ningún mensaje de seguimiento abierto: no hizo falta guardar nada.',
};
return { json: { ok: true, accion: v.accion, mensaje: textos[v.accion] } };
```

**R1.6 `Respuesta rechazada`** (Set v3.4, sin Include Other Fields): `ok`
(Boolean) `false` · `accion` (String) `={{ $json.accion }}` · `mensaje`
(String) `={{ $json.mensaje }}`.

Conexiones:
- `When Executed by Another Workflow` salida 0 → `Validar pedido` entrada 0
- `Validar pedido` salida 0 → `¿Válido?` entrada 0
- `¿Válido?` salida 0 (true) → `Guardar preferencia` entrada 0
- `¿Válido?` salida 1 (false) → `Respuesta rechazada` entrada 0
- `Guardar preferencia` salida 0 → `Respuesta` entrada 0

### Cambio R2 — workflow nuevo `Recuperar pacientes` (programado, `8-Programados`)

Settings: `timezone: America/Argentina/Buenos_Aires`. **Se guarda sin activar.**

**R2.1 `Schedule Trigger`** (v1.2): cada 15 minutos.

**R2.2 `Leer ajustes`** (Postgres v2.6):
`select activo from recuperacion_ajustes where id = 1`.

**R2.3 `¿Activo?`** (If v2.2): boolean `={{ $json.activo === true }}` is
true → R2.4 · false: sin destino.

**R2.4, R2.5, R2.6** `Call 'Cerrar casos de recuperación'`, `Call 'Abrir
casos de recuperación'`, `Call 'Enviar mensajes de recuperación'` (Execute
Workflow v1.2, por id, `waitForSubWorkflow: true`, input `ahora` =
`={{ $now.toISO() }}`). Settings: `executeOnce: true`, `alwaysOutputData:
true` (un sub-workflow que termina con 0 ítems, por ejemplo R3 sin
recuperados, no puede cortar la cadena: revisión de Codex, punto 1),
`onError: continueRegularOutput` (si uno falla, avisa su `errorWorkflow` y
siguen los otros).

Conexiones: `Schedule Trigger` → `Leer ajustes` → `¿Activo?` (salida 0) →
`Call 'Cerrar…'` → `Call 'Abrir…'` → `Call 'Enviar…'`, todas salida 0 →
entrada 0.

### Cambio R3 — workflow nuevo `Cerrar casos de recuperación` (sub-workflow)

**R3.1 `When Executed by Another Workflow`**: input `ahora` (string).

Los seis Postgres de abajo van en serie, cada uno con `executeOnce: true` y
`alwaysOutputData: true`, Query Replacement `={{ [<AHORA>] }}`. El orden
importa: primero se reconoce a quien volvió, después se cierra lo demás.

**R3.2 `Marcar recuperados`**:

Cuenta como regreso un turno que **se confirmó** (alta, o un turno viejo en
`error` que `Agendar turno` reactiva: regresión A15) entre el primer mensaje
y 30 días después del **último** (así entra el que vuelve después de un
"ahora no"). Si el caso es por un turno cancelado o perdido, tiene que ser
del mismo tratamiento (10a-1); si es "hace mucho" o una consulta, cualquiera.
Cada turno se le adjudica a un solo caso (el más reciente). Revisión de
Codex, puntos 5 y 6.

```sql
with aj as (select * from recuperacion_ajustes where id = 1),
envios as (
  select e.caso_id, min(e.created_at) as primer_envio, max(e.created_at) as ultimo_envio
  from recuperacion_envios e where e.estado = 'enviado' group by e.caso_id
),
cand as (
  select distinct on (x.turno_nuevo_id) x.caso_id, x.turno_nuevo_id
  from (
    select c.id as caso_id, c.ultimo_envio_at,
           (select t.id
            from turnos_eventos ev join turnos t on t.id = ev.turno_id
            where t.cliente_id = c.cliente_id and t.estado in ('confirmado', 'atendido')
              and (ev.tipo = 'creado' or (ev.tipo = 'cambio_estado' and ev.estado_nuevo = 'confirmado'))
              and ev.created_at >= en.primer_envio
              and ev.created_at <= en.ultimo_envio + interval '30 days'
              and (c.tipo in ('inactivo', 'consulta')
                   or t.tratamiento_id = (select tp.tratamiento_id from turnos tp where tp.id = c.turno_id))
              and not exists (select 1 from recuperacion_casos u where u.turno_recuperado_id = t.id)
            order by ev.created_at limit 1) as turno_nuevo_id
    from recuperacion_casos c
    join envios en on en.caso_id = c.id
    cross join aj
    where c.estado in ('activa', 'pausada', 'respondio', 'sin_respuesta')
      and (aj.solo_cliente_id is null or c.cliente_id = aj.solo_cliente_id)
  ) x
  where x.turno_nuevo_id is not null
  order by x.turno_nuevo_id, x.ultimo_envio_at desc nulls last
),
upd as (
  update recuperacion_casos c
  set estado = 'recuperado', turno_recuperado_id = cand.turno_nuevo_id,
      proximo_envio_at = null, updated_at = $1::timestamptz
  from cand
  where c.id = cand.caso_id
  returning c.id, c.tipo, c.oferta, c.cliente_id, c.turno_recuperado_id
)
select upd.id as caso_id, upd.tipo, upd.oferta,
       p.nombre as paciente, d.numero as telefono_dentista,
       to_char(t.fecha, 'YYYY-MM-DD') as fecha, to_char(t.hora_inicio, 'HH24:MI') as hora,
       tr.nombre as tratamiento
from upd
join turnos t on t.id = upd.turno_recuperado_id
join clientes p on p.id = upd.cliente_id
join clientes d on d.id = t.dentista_id
left join tratamientos tr on tr.id = t.tratamiento_id;
```

**R3.3 `Cerrar por no escribir`**:

```sql
update recuperacion_casos c
set estado = 'cerrado', motivo_cierre = 'no_escribir', proximo_envio_at = null, updated_at = $1::timestamptz
from clientes cl
where cl.id = c.cliente_id and c.estado in ('activa', 'pausada')
  and (cl.seguimiento_permiso = 'no' or cl.no_escribir_dentista)
returning c.id;
```

**R3.4 `Cerrar si volvió solo`** (D15):

```sql
update recuperacion_casos c
set estado = 'cerrado', motivo_cierre = 'volvio_solo', proximo_envio_at = null, updated_at = $1::timestamptz
from recuperacion_ajustes aj
where aj.id = 1 and c.estado in ('activa', 'pausada')
  and c.ultimo_envio_at is null
  and not exists (select 1 from recuperacion_envios e where e.caso_id = c.id and e.estado = 'enviado')
  and exists (
    select 1 from turnos f
    where f.cliente_id = c.cliente_id and f.estado = 'confirmado'
      and (f.fecha + f.hora_inicio) > ($1::timestamptz at time zone aj.zona_horaria)
      and (c.tipo in ('inactivo', 'consulta')
           or f.tratamiento_id = (select tp.tratamiento_id from turnos tp where tp.id = c.turno_id)))
returning c.id;
```

**R3.5 `Marcar los que contestaron`**:

```sql
update recuperacion_casos c
set estado = 'respondio', proximo_envio_at = null, updated_at = $1::timestamptz
from clientes cl
where cl.id = c.cliente_id and c.estado = 'activa' and c.ultimo_envio_at is not null
  and exists (select 1 from mensajes_historial m
              where m.telefono = cl.numero and m.rol = 'user'
                and m.created_at > c.ultimo_envio_at)
returning c.id;
```

**R3.6 `Reanudar pausados`** (D6). `ultimo_envio_at` vuelve a `NULL` para que
el "ahora no" que dijo antes no lo marque como que contestó. Vale también
para una consulta: el mensaje de retomar sale aunque hayan pasado las 24 h
(lo pidió él; va como plantilla, decisión D6):

```sql
update recuperacion_casos c
set estado = 'activa', es_retomo = true, proximo_envio_at = c.pausada_hasta,
    ultimo_envio_at = null, updated_at = $1::timestamptz
where c.estado = 'pausada' and c.pausada_hasta <= $1::timestamptz
returning c.id;
```

**R3.7 `Vencer casos`**:

```sql
update recuperacion_casos c
set estado = case when c.tipo = 'consulta' and c.ultimo_envio_at is null then 'descartado'
                  else 'sin_respuesta' end,
    motivo_cierre = case when c.tipo = 'consulta' and c.ultimo_envio_at is null then 'fuera_de_24h'
                         else 'sin_respuesta' end,
    proximo_envio_at = null, updated_at = $1::timestamptz
from recuperacion_ajustes aj
where aj.id = 1 and c.estado = 'activa'
  and (
    (c.tipo = 'consulta' and c.ultimo_envio_at is null and not c.es_retomo
       and $1::timestamptz >= c.base_at + interval '23 hours')
    or (c.proximo_envio_at is null
       and coalesce(c.ultimo_envio_at, c.updated_at) < $1::timestamptz - make_interval(days => aj.dias_sin_respuesta))
  )
returning c.id;
```

**R3.8 `Recuperados`** (Code v2, `runOnceForAllItems`):

```js
return $('Marcar recuperados').all()
  .filter(i => i.json.caso_id)
  .map(i => ({ json: i.json }));
```

**R3.9 `Armar aviso al dentista`** (Code v2, `runOnceForEachItem`):

```js
const r = $json;
const dias = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];
const [y, m, d] = String(r.fecha).split('-').map(Number);
const dia = `${dias[new Date(Date.UTC(y, m - 1, d)).getUTCDay()]} ${d}/${m}`;
const motivos = {
  cancelo: 'el turno que había cancelado',
  falto: 'el turno al que faltó',
  inactivo: 'un control (hacía meses que no venía)',
  consulta: 'lo que había consultado',
};
const paciente = r.paciente || 'Un paciente';
let mensaje = `${paciente} volvió a sacar turno con vos para el ${dia} a las ${r.hora}${r.tratamiento ? ` (${r.tratamiento})` : ''}, después de que le escribimos por ${motivos[r.tipo] || 'su turno'}.`;
if (r.oferta) mensaje += ` Le ofrecimos "${r.oferta}" y le pedí que te lo mencione cuando llegue.`;
return { json: { telefono: r.telefono_dentista, mensaje, origen: 'recuperacion_dentista' } };
```

**R3.10 `Call 'Avisar al paciente'`** (Execute Workflow v1.2,
`JZEfWBgoX5MWKhxJ`, `waitForSubWorkflow: true`, **modo "una vez por cada
ítem"**: hay un aviso por paciente recuperado y `Avisar al paciente` lee
`.first()`). Inputs `telefono` `={{ $json.telefono }}`, `mensaje`
`={{ $json.mensaje }}`, `origen` `={{ $json.origen }}`. Settings: `onError:
continueRegularOutput`.

Conexiones: R3.1 → R3.2 → R3.3 → R3.4 → R3.5 → R3.6 → R3.7 → R3.8 → R3.9 →
R3.10, todas salida 0 → entrada 0. Si R3.8 devuelve 0 ítems, la corrida
termina ahí.

### Cambio R4 — workflow nuevo `Abrir casos de recuperación` (sub-workflow)

**R4.1 `When Executed by Another Workflow`**: input `ahora` (string).

**R4.2 `Abrir casos de turnos`** (Postgres, `executeOnce: true`,
`alwaysOutputData: true`, Query Replacement `={{ [<AHORA>] }}`). Tema 4,
solo pacientes con permiso:

```sql
with a as (
  select $1::timestamptz as ts,
         ($1::timestamptz at time zone aj.zona_horaria) as loc,
         ($1::timestamptz at time zone aj.zona_horaria)::date as hoy,
         aj.*
  from recuperacion_ajustes aj where aj.id = 1
),
perm as (
  select cl.id from clientes cl cross join a
  where cl.rol = 'cliente' and cl.seguimiento_permiso = 'si' and not cl.no_escribir_dentista
    and (a.solo_cliente_id is null or cl.id = a.solo_cliente_id)
),
ultimo_atendido as (
  select distinct on (t.cliente_id) t.cliente_id, t.id,
         (t.fecha + make_interval(months => coalesce(tr.meses_control, a.meses_control_defecto)))::date as vence
  from turnos t cross join a
  left join tratamientos tr on tr.id = t.tratamiento_id
  where t.estado = 'atendido'
  order by t.cliente_id, t.fecha desc, t.hora_inicio desc
),
nuevos as (
  select t.cliente_id, 'cancelo'::text as tipo, t.id as turno_id, ev.created_at as base_at,
         ((((ev.created_at at time zone a.zona_horaria)::date + a.cancelo_dias[1]) + a.hora_envio)
            at time zone a.zona_horaria) as proximo
  from turnos_eventos ev
  join turnos t on t.id = ev.turno_id
  cross join a
  where ev.tipo = 'cambio_estado' and ev.estado_nuevo = 'cancelado' and ev.origen = 'paciente'
    and ev.created_at >= a.desde and ev.created_at <= a.ts
    and t.estado = 'cancelado'
    and not exists (select 1 from renegociaciones_activas r where r.turno_id = t.id)
  union all
  select t.cliente_id, 'falto', t.id,
         ((t.fecha + t.hora_inicio) at time zone a.zona_horaria),
         (((t.fecha + a.falto_dias[1]) + a.hora_envio) at time zone a.zona_horaria)
  from turnos t cross join a
  where t.estado = 'ausente' and t.fecha <= a.hoy
    and ((t.fecha + t.hora_inicio) at time zone a.zona_horaria) >= a.desde
  union all
  -- Excepción a `desde` (D16): cuenta desde lo último entre el vencimiento
  -- y el día en que dio permiso.
  select u.cliente_id, 'inactivo', u.id,
         ((u.base_dia + a.hora_envio) at time zone a.zona_horaria),
         (((u.base_dia + a.inactivo_dias[1]) + a.hora_envio) at time zone a.zona_horaria)
  from (select ua.*, greatest(ua.vence, (cl.seguimiento_permiso_at at time zone a2.zona_horaria)::date) as base_dia
        from ultimo_atendido ua join clientes cl on cl.id = ua.cliente_id cross join a a2) u
  cross join a
  where u.vence <= a.hoy
    and not exists (select 1 from turnos f where f.cliente_id = u.cliente_id
                    and f.estado = 'confirmado' and (f.fecha + f.hora_inicio) > a.loc)
)
insert into recuperacion_casos (cliente_id, tipo, turno_id, base_at, proximo_envio_at)
select n.cliente_id, n.tipo, n.turno_id, n.base_at, n.proximo
from nuevos n
join perm p on p.id = n.cliente_id
cross join a
where (n.tipo = 'inactivo' or not exists (
        select 1 from turnos f join turnos perdido on perdido.id = n.turno_id
        where f.cliente_id = n.cliente_id and f.estado = 'confirmado'
          and f.tratamiento_id = perdido.tratamiento_id
          and (f.fecha + f.hora_inicio) > a.loc))
  -- Absorbido: si ya hubo una tanda abierta después de este antecedente,
  -- ese episodio quedó cubierto y no se vuelve a escribir (Codex, punto 8).
  and not exists (select 1 from recuperacion_casos x
                  where x.cliente_id = n.cliente_id and x.created_at > n.base_at)
order by case n.tipo when 'falto' then 1 when 'cancelo' then 2 else 3 end, n.base_at desc
on conflict do nothing
returning id, cliente_id, tipo;
```

(`on conflict do nothing` sin columna cubre las dos reglas: el `unique` del
caso y el índice de "un caso abierto por paciente". El `order by` decide cuál
gana si un paciente tiene varios antecedentes a la vez: faltó, después
canceló, después hace mucho. Los que pierden quedan absorbidos por la regla
de arriba.)

**R4.3 `Consultas sin turno`** (Postgres, `executeOnce: true`,
`alwaysOutputData: false`: con 0 filas termina; Query Replacement
`={{ [<AHORA>] }}`). Tema 20. **Si Dueño elige la a en R-1:** sumar
`and cl.seguimiento_permiso = 'si'`.

```sql
with a as (select $1::timestamptz as ts, aj.* from recuperacion_ajustes aj where aj.id = 1),
ult as (
  select distinct on (m.telefono) m.telefono, m.conversation_id, m.created_at as ultimo_user
  from mensajes_historial m cross join a
  where m.rol = 'user' and m.created_at > a.ts - interval '24 hours' and m.created_at <= a.ts
  order by m.telefono, m.created_at desc
)
select cl.id as cliente_id, u.conversation_id, u.ultimo_user as base_at,
       (select string_agg(case x.rol when 'user' then 'Paciente: ' else 'Clínica: ' end || x.contenido,
                          E'\n' order by x.created_at)
        from (select h.rol, h.contenido, h.created_at from mensajes_historial h
              where h.conversation_id = u.conversation_id
                and h.created_at > u.ultimo_user - interval '24 hours' and h.created_at <= a.ts
              order by h.created_at desc limit 20) x) as charla
from ult u
join clientes cl on cl.numero = u.telefono and cl.rol = 'cliente'
cross join a
where (a.solo_cliente_id is null or cl.id = a.solo_cliente_id)
  and u.ultimo_user >= a.desde
  and u.ultimo_user + make_interval(hours => a.consulta_horas) <= a.ts
  and cl.seguimiento_permiso is distinct from 'no' and not cl.no_escribir_dentista
  and not exists (select 1 from turnos t where t.cliente_id = cl.id
                  and t.created_at > u.ultimo_user - interval '24 hours')
  and not exists (select 1 from recuperacion_casos c where c.cliente_id = cl.id
                  and (c.estado in ('activa', 'pausada')
                       or (c.tipo = 'consulta' and c.base_at = u.ultimo_user)
                       or (c.tipo = 'consulta' and c.estado <> 'descartado'
                           and c.base_at > a.ts - interval '7 days')))
  and not exists (select 1 from renegociaciones_activas r
                  where r.cliente_id = cl.id and r.estado = 'pendiente')
order by u.ultimo_user
limit 20;
```

**R4.4 `Loop Over Items`** (Split in Batches v3, batch 1).

**R4.5 `Clasificar consulta`** (`@n8n/n8n-nodes-langchain.informationExtractor`,
la versión que dé `get_node_types`). Texto: `={{ $json.charla }}`. Atributos:
`caso` (string, requerido) y `tratamiento` (string). System prompt:

```
Leés una charla de WhatsApp entre un paciente y una clínica dental (los
mensajes de "Clínica" son del asistente). El paciente dejó de escribir sin
sacar turno. Elegí en "caso" una sola opción:
- pregunto: preguntó algo (precio, tratamiento, horarios, si atienden algo) y no avanzó a sacar turno.
- reserva_a_medias: empezó a sacar un turno (eligió día, horario, dentista o tratamiento) y no lo terminó.
- lo_pienso: dijo que lo iba a pensar, que avisaba después o algo parecido.
- no_gracias: dijo que no le interesa, que no, gracias, que es caro o que ya se atiende en otro lado.
- otro: cualquier otra cosa (saludo sin consulta, pregunta sobre un turno que ya tiene, reclamo, la clínica le pasó la charla a un dentista, la charla terminó resuelta).
En "tratamiento" poné el tratamiento del que habló, en minúscula y como figura en la charla (ej. "limpieza"), o vacío si no nombró ninguno.
```

Sub-nodo `OpenAI Chat Model` (`lmChatOpenAi` v1.3): `gpt-5.6-luna`,
`reasoningEffort: low`, credencial `nZcUK9PRsR8ZtkKf` (lo mismo que el
`Clasificador` del Asesor). Settings **de `Clasificar consulta`** (no del
modelo): `onError: continueErrorOutput` → salida de error a `Loop Over Items`
(no se guarda nada; la corrida siguiente lo vuelve a intentar mientras siga
dentro de la ventana).

**R4.6 `Validar clasificación`** (Code v2, `runOnceForEachItem`):

```js
const c = $('Loop Over Items').item.json;
const salida = $json.output || {};
const casos = ['pregunto', 'reserva_a_medias', 'lo_pienso', 'no_gracias', 'otro'];
const caso = casos.includes(salida.caso) ? salida.caso : 'otro';
const tratamiento = String(salida.tratamiento || '').trim().toLowerCase().slice(0, 60);
return { json: { cliente_id: c.cliente_id, base_at: c.base_at, caso, tratamiento } };
```

**R4.7 `Guardar caso de consulta`** (Postgres, `alwaysOutputData: true`,
`onError: continueRegularOutput`). Query Replacement
`={{ [$json.cliente_id, $json.base_at, $json.caso, $json.tratamiento] }}`:

```sql
with p as (
  select $2::timestamptz + make_interval(hours => aj.consulta_horas) as t0, aj.*
  from recuperacion_ajustes aj where aj.id = 1
),
q as (
  select case
           when (case when p.silencio_desde > p.silencio_hasta
                      then (p.t0 at time zone p.zona_horaria)::time >= p.silencio_desde
                        or (p.t0 at time zone p.zona_horaria)::time <  p.silencio_hasta
                      else (p.t0 at time zone p.zona_horaria)::time >= p.silencio_desde
                       and (p.t0 at time zone p.zona_horaria)::time <  p.silencio_hasta end)
           then ((((p.t0 at time zone p.zona_horaria)::date
                   + case when (p.t0 at time zone p.zona_horaria)::time >= p.silencio_hasta then 1 else 0 end)
                  + p.silencio_hasta) at time zone p.zona_horaria)
           else p.t0
         end as proximo
  from p
)
insert into recuperacion_casos
  (cliente_id, tipo, base_at, proximo_envio_at, estado, motivo_consulta, tratamiento_consulta)
select $1, 'consulta', $2::timestamptz, q.proximo,
       case when $3 in ('pregunto', 'reserva_a_medias', 'lo_pienso')
             and q.proximo < $2::timestamptz + interval '23 hours'
            then 'activa' else 'descartado' end,
       $3, nullif($4, '')
from q
on conflict do nothing
returning id, estado;
```

Conexiones:
- `When Executed by Another Workflow` salida 0 → `Abrir casos de turnos` entrada 0
- `Abrir casos de turnos` salida 0 → `Consultas sin turno` entrada 0
- `Consultas sin turno` salida 0 → `Loop Over Items` entrada 0
- `Loop Over Items` salida 1 (loop) → `Clasificar consulta` entrada 0
- `Clasificar consulta` salida 0 → `Validar clasificación` entrada 0
- `Clasificar consulta` salida de error → `Loop Over Items` entrada 0
- `Validar clasificación` salida 0 → `Guardar caso de consulta` entrada 0
- `Guardar caso de consulta` salida 0 → `Loop Over Items` entrada 0
- `OpenAI Chat Model` `ai_languageModel` → `Clasificar consulta`
- `Loop Over Items` salida 0 (done): sin destino.

### Cambio R5 — workflow nuevo `Enviar mensajes de recuperación` (sub-workflow)

**R5.1 `When Executed by Another Workflow`**: input `ahora` (string).

**R5.2 `Mensajes que tocan`** (Postgres, `executeOnce: true`,
`alwaysOutputData: false`, Query Replacement `={{ [<AHORA>] }}`). Trae
**todo** lo que toca, ordenado; los topes se controlan al reservar (R5.8),
para que un paciente que espera (etiqueta de Chatwoot) no ocupe el lugar de
otro (Codex, punto 12). El mensaje de retomar (`es_retomo`) no tiene la
ventana de 24 h ni pide permiso previo: lo pidió el paciente (Codex, punto 4).

```sql
with a as (
  select $1::timestamptz as ts, ($1::timestamptz at time zone aj.zona_horaria) as loc, aj.*
  from recuperacion_ajustes aj where aj.id = 1
),
cand as (
  select c.id as caso_id, c.tipo, c.intento_siguiente, c.es_retomo, c.proximo_envio_at,
         c.motivo_consulta, c.tratamiento_consulta,
         cl.nombre, cl.numero as telefono,
         case when c.tipo = 'consulta' and not c.es_retomo then a.costo_ventana_usd
              else a.costo_plantilla_usd end as costo,
         lower(trp.nombre) as perdido_tratamiento, dp.nombre as perdido_dentista,
         to_char(tp.fecha, 'YYYY-MM-DD') as perdido_fecha,
         to_char(tf.fecha, 'YYYY-MM-DD') as futuro_fecha,
         (select tro.oferta_recuperacion from tratamientos tro
          where tro.id = coalesce(tp.tratamiento_id,
                  (select x.id from tratamientos x where lower(x.nombre) = lower(c.tratamiento_consulta) limit 1))
            and tro.oferta_recuperacion is not null
            and (tro.oferta_vence is null or tro.oferta_vence >= a.loc::date)) as oferta
  from recuperacion_casos c
  join clientes cl on cl.id = c.cliente_id
  cross join a
  left join turnos tp on tp.id = c.turno_id
  left join tratamientos trp on trp.id = tp.tratamiento_id
  left join clientes dp on dp.id = tp.dentista_id
  left join lateral (
    select t.fecha from turnos t
    where t.cliente_id = c.cliente_id and t.estado = 'confirmado'
      and (t.fecha + t.hora_inicio) > a.loc
      and t.tratamiento_id is distinct from tp.tratamiento_id
    order by t.fecha, t.hora_inicio limit 1) tf on true
  where a.activo
    and (a.solo_cliente_id is null or cl.id = a.solo_cliente_id)
    and c.estado = 'activa' and c.proximo_envio_at <= a.ts
    and not cl.no_escribir_dentista
    and cl.seguimiento_permiso is distinct from 'no'
    and (c.tipo = 'consulta' or c.es_retomo or cl.seguimiento_permiso = 'si')
    and (c.tipo <> 'consulta' or c.es_retomo or a.ts < c.base_at + interval '23 hours')
    and not exists (select 1 from renegociaciones_activas r
                    where r.cliente_id = cl.id and r.estado = 'pendiente')
    and ((c.tipo = 'consulta' and not c.es_retomo) or not exists (
          select 1 from mensajes_historial m
          where m.telefono = cl.numero and m.rol = 'user'
            and m.created_at > a.ts - interval '48 hours'))
    and not (case when a.silencio_desde > a.silencio_hasta
                  then a.loc::time >= a.silencio_desde or a.loc::time < a.silencio_hasta
                  else a.loc::time >= a.silencio_desde and a.loc::time < a.silencio_hasta end)
)
select cand.*
from cand
order by (cand.tipo = 'consulta' and not cand.es_retomo) desc, cand.proximo_envio_at, cand.caso_id
limit 100;
```

En las pruebas de límites se corre **este mismo texto** por MCP (lectura)
con `$1` reemplazado por una hora fija, sin mandar nada.

**R5.3 `Loop Over Items`** (Split in Batches v3, batch 1).

**R5.4 `Buscar contacto en Chatwoot`** (HTTP Request v4.5, GET), igual que el
nodo A2 de `Avisar al paciente`: URL
`=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ encodeURIComponent($json.telefono) }}`,
Header Auth `Go0HhtlskCjSC2sV`. Settings: `onError: continueRegularOutput`,
`alwaysOutputData: true`.

**R5.5 `Buscar conversaciones`** (HTTP Request v4.5, GET), igual que A3 de
`Avisar al paciente`: URL
`=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ ($json.payload || [])[0]?.id || 0 }}/conversations`,
Header Auth `Go0HhtlskCjSC2sV`. Settings: `onError: continueRegularOutput`,
`alwaysOutputData: true`. (Con contacto `0` Chatwoot devuelve error: lo
resuelve R5.6.)

**R5.6 `Decidir si espera`** (Code v2, `runOnceForEachItem`). Se miran
**todas** las charlas del contacto, no una sola, y si Chatwoot no contesta se
espera (Codex, punto 11):

```js
const contacto = $('Buscar contacto en Chatwoot').item.json;
const convs = $json;
const hayContacto = Array.isArray(contacto.payload) && contacto.payload.length > 0;
let esperar = false;
let motivo = '';
if (contacto.error) { esperar = true; motivo = 'chatwoot_contacto'; }
else if (hayContacto && convs.error) { esperar = true; motivo = 'chatwoot_conversaciones'; }
else if (hayContacto) {
  const lista = Array.isArray(convs.payload) ? convs.payload : [];
  if (lista.some(c => (c.labels || []).includes('necesita-dentista'))) {
    esperar = true; motivo = 'charla_con_dentista';
  }
}
// Sin contacto no espera: `Avisar al paciente` no va a encontrar charla y avisa por Telegram.
return { json: { esperar, motivo } };
```

**R5.6b `¿Espera?`** (If v2.2): boolean `={{ $json.esperar === true }}` is
true → `Loop Over Items` (queda para la corrida siguiente) · false → R5.7.

**R5.7 `Armar mensaje`** (Code v2, `runOnceForEachItem`). Los 8 textos del
tema 4 (cancelo 1-2, falto 1-2, inactivo 1-3, retomo) son los que después
van a plantilla de Meta (D14):

```js
const c = $('Loop Over Items').item.json;
const hola = c.nombre ? `Hola ${c.nombre}` : 'Hola';
const dias = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];
const fecha = (f) => {
  const [y, m, d] = String(f).split('-').map(Number);
  return `${dias[new Date(Date.UTC(y, m - 1, d)).getUTCDay()]} ${d}/${m}`;
};
const trat = c.perdido_tratamiento || c.tratamiento_consulta || '';
const de = trat ? ` de ${trat}` : '';
const con = c.perdido_dentista ? ` con ${c.perdido_dentista}` : '';
const sumar = (c.tipo === 'cancelo' || c.tipo === 'falto') && c.futuro_fecha
  ? `Si querés lo sumamos a tu turno del ${fecha(c.futuro_fecha)} o lo pasamos a otro día`
  : '';
const n = Number(c.intento_siguiente);
let m;
if (c.es_retomo) {
  m = `${hola}, quedamos en que te escribía por estos días${trat ? ` por lo de ${trat}` : ''}. Querés que te busque un turno?`;
} else if (c.tipo === 'cancelo') {
  m = n === 1
    ? `${hola}, vi que cancelaste tu turno${de}${con}. ${sumar || 'Querés que te busque otro horario?'}`
    : `${hola}, te escribo de nuevo por tu turno${de}. ${sumar || 'Si querés lo reprogramamos, decime qué día te queda cómodo'}`;
} else if (c.tipo === 'falto') {
  m = n === 1
    ? `${hola}, el ${fecha(c.perdido_fecha)} te esperábamos para tu turno${de}${con}. ${sumar || 'Querés que te busque otro?'}`
    : `${hola}, te escribo por el turno${de} que quedó pendiente. ${sumar || 'Si querés te busco un horario'}`;
} else if (c.tipo === 'inactivo') {
  m = n === 1 ? `${hola}, ya pasaron unos meses desde tu última visita${con}. Querés que te busque un turno para un control?`
    : n === 2 ? `${hola}, te escribo de nuevo por el control. Si querés te busco un horario que te quede cómodo`
    : `${hola}, última vez que te escribo por esto: si querés hacer el control decime y te busco un turno`;
} else {
  m = c.motivo_consulta === 'reserva_a_medias'
    ? `${hola}, quedó a medio camino tu turno${de}. Querés que lo terminemos de coordinar?`
    : c.motivo_consulta === 'lo_pienso'
      ? `${hola}, cómo va? Pudiste pensar${trat ? ` lo de ${trat}` : 'lo'}? Si querés te busco un turno`
      : `${hola}, te escribo por lo que me consultaste${trat ? ` sobre ${trat}` : ''}. Querés que te busque un turno?`;
}
const sep = /[?.]$/.test(m) ? ' ' : '. ';
const mensaje = c.oferta ? `${m}${sep}Si sacás turno ahora tenés ${c.oferta}` : m;
return { json: {
  caso_id: c.caso_id, intento: n, telefono: c.telefono, tipo: c.tipo,
  mensaje, costo: c.costo, oferta: c.oferta || '',
} };
```

**R5.8 `Reservar envío`** (Postgres, `retryOnFail: false`,
`alwaysOutputData: false`, `onError: continueErrorOutput` → salida 0: R5.9 ·
salida 1: R5.13). Siempre devuelve **una** fila (`id` vacío si no reservó),
así cada ítem vuelve una sola vez al loop (patrón 34). Controla los topes en
el momento de reservar (Codex, punto 12). Dos corridas a la vez solo pasan
si una tarda más de 15 minutos; en ese caso el tope se puede pasar por uno o
dos mensajes, nunca el mismo mensaje dos veces (`unique (caso_id, intento)`).
Se acepta: un candado de verdad necesita dos sentencias, y el nodo de n8n con
parámetros corre una sola. Query Replacement
`={{ [$json.caso_id, $json.intento, $json.mensaje, $json.costo, $json.oferta, <AHORA>] }}`:

```sql
with a as (
  select aj.*, ($6::timestamptz at time zone aj.zona_horaria) as loc
  from recuperacion_ajustes aj where aj.id = 1
),
uso as (
  select count(e.id) filter (where e.created_at >= (date_trunc('day', a.loc) at time zone a.zona_horaria)) as hoy,
         coalesce(sum(e.costo_usd) filter (where e.created_at >= (date_trunc('month', a.loc) at time zone a.zona_horaria)), 0) as mes
  from a left join recuperacion_envios e on e.estado in ('reservado', 'enviado')
),
ins as (
  insert into recuperacion_envios (caso_id, intento, mensaje, costo_usd, oferta, created_at)
  select c.id, c.intento_siguiente, $3, $4::numeric, nullif($5, ''), $6::timestamptz
  from recuperacion_casos c cross join a cross join uso
  where c.id = $1 and c.intento_siguiente = $2
    and c.estado = 'activa' and c.proximo_envio_at <= $6::timestamptz
    and uso.hoy < a.tope_diario
    and (a.tope_mensual_usd is null or uso.mes + $4::numeric <= a.tope_mensual_usd)
  on conflict do nothing
  returning id
)
select (select id from ins) as id;
```

**R5.9 `¿Se reservó?`** (If v2.2): boolean `={{ Boolean($json.id) }}` is
true → R5.10 · false → `Loop Over Items` (ya reservado, caso que cambió, o
tope lleno: el loop sigue y los demás tampoco entran).

**R5.10 `Call 'Avisar al paciente'`** (Execute Workflow v1.2,
`JZEfWBgoX5MWKhxJ`, `waitForSubWorkflow: true`). Inputs: `telefono`
`={{ $('Armar mensaje').item.json.telefono }}`, `mensaje`
`={{ $('Armar mensaje').item.json.mensaje }}`, `origen`
`={{ 'recuperacion_' + $('Armar mensaje').item.json.tipo }}`. Settings:
`onError: continueRegularOutput`.

**R5.11 `Marcar resultado`** (Postgres, `retryOnFail: false`,
`alwaysOutputData: false`, `onError: continueErrorOutput` → salida 0: `Loop
Over Items` · salida 1: R5.14). Siempre devuelve una fila. Solo avanza el
caso si el envío **pasa** de `reservado` a otro estado: repetido, no hace
nada (Codex, punto 2). La oferta del caso es la del **último mensaje que
salió** con oferta (Codex, punto 17). Query Replacement
`={{ [$('Reservar envío').item.json.id, $json.enviado === true ? 'enviado' : ($json.motivo === 'sin_conversacion' ? 'sin_conversacion' : 'fallido'), $json.conversation_id || '', <AHORA>] }}`.
Un envío que falla no se reintenta (igual que los recordatorios): el caso
pasa al intento siguiente.

```sql
with e as (
  update recuperacion_envios set estado = $2, conversation_id = nullif($3, '')
  where id = $1 and estado = 'reservado'
  returning caso_id, oferta
),
aj as (select * from recuperacion_ajustes where id = 1),
d as (
  select c.id,
         case c.tipo when 'cancelo' then aj.cancelo_dias
                     when 'falto'   then aj.falto_dias
                     else aj.inactivo_dias end as dias
  from recuperacion_casos c cross join aj
  where c.id = (select caso_id from e)
),
upd as (
  update recuperacion_casos c set
    intento_siguiente = c.intento_siguiente + 1,
    ultimo_envio_at = case when $2 = 'enviado' then $4::timestamptz else c.ultimo_envio_at end,
    oferta = case when $2 = 'enviado' then coalesce(e.oferta, c.oferta) else c.oferta end,
    es_retomo = false,
    proximo_envio_at = case
      when c.es_retomo or c.tipo = 'consulta' then null
      else (((($4::timestamptz at time zone aj.zona_horaria)::date
              + (d.dias[c.intento_siguiente + 1] - d.dias[c.intento_siguiente]))
             + aj.hora_envio) at time zone aj.zona_horaria)
    end,
    updated_at = $4::timestamptz
  from e, d, aj
  where c.id = e.caso_id and d.id = c.id
  returning c.id
)
select (select id from upd) as caso_id;
```

(Si no hay intento siguiente, `d.dias[...]` da `NULL` y `proximo_envio_at`
queda en `NULL`: R3.7 lo cierra a los `dias_sin_respuesta`.)

**R5.13 `Avisar falla al reservar por Telegram`**, texto
`=No pude reservar el mensaje de recuperación del caso {{ $('Loop Over Items').item.json.caso_id }}: no se mandó. Error: {{ $json.error?.message || $json.message || 'sin detalle' }}`
→ `Loop Over Items`.

**R5.14 `Avisar falla al marcar por Telegram`**, texto
`=El mensaje de recuperación del caso {{ $('Loop Over Items').item.json.caso_id }} (envío {{ $('Reservar envío').item.json.id }}) se procesó, pero no pude guardar el resultado: quedó como 'reservado' y el caso no avanzó. Revisar a mano.`
→ `Loop Over Items`.

Conexiones:
- `When Executed by Another Workflow` salida 0 → `Mensajes que tocan` entrada 0
- `Mensajes que tocan` salida 0 → `Loop Over Items` entrada 0
- `Loop Over Items` salida 1 (loop) → `Buscar contacto en Chatwoot` entrada 0
- `Buscar contacto en Chatwoot` salida 0 → `Buscar conversaciones` entrada 0
- `Buscar conversaciones` salida 0 → `Decidir si espera` entrada 0
- `Decidir si espera` salida 0 → `¿Espera?` entrada 0
- `¿Espera?` salida 0 (true) → `Loop Over Items` entrada 0
- `¿Espera?` salida 1 (false) → `Armar mensaje` entrada 0
- `Armar mensaje` salida 0 → `Reservar envío` entrada 0
- `Reservar envío` salida 0 → `¿Se reservó?` entrada 0
- `Reservar envío` salida 1 (error) → `Avisar falla al reservar por Telegram` entrada 0
- `¿Se reservó?` salida 0 (true) → `Call 'Avisar al paciente'` entrada 0
- `¿Se reservó?` salida 1 (false) → `Loop Over Items` entrada 0
- `Call 'Avisar al paciente'` salida 0 → `Marcar resultado` entrada 0
- `Marcar resultado` salida 0 → `Loop Over Items` entrada 0
- `Marcar resultado` salida 1 (error) → `Avisar falla al marcar por Telegram` entrada 0
- `Avisar falla al reservar por Telegram` salida 0 → `Loop Over Items` entrada 0
- `Avisar falla al marcar por Telegram` salida 0 → `Loop Over Items` entrada 0
- `Loop Over Items` salida 0 (done): sin destino.

### Cambio R6 — workflow nuevo `Resumen mensual de recuperación` (programado, `8-Programados`)

Settings: `timezone: America/Argentina/Buenos_Aires`. **Se guarda sin activar.**

**R6.1 `Schedule Trigger`** (v1.2): cron `47 9 1 * *` (día 1, 09:47).

**R6.1b `When Executed by Another Workflow`** (v1.1), input `ahora`
(string): segundo disparador, solo para probarlo con `ZZ Probar
sub-workflow` y una hora inventada (Codex, punto 20). Va a R6.2 igual que
el Schedule.

**R6.2 `Resumen por dentista`** (Postgres, `alwaysOutputData: false`, Query
Replacement
`={{ [($('When Executed by Another Workflow').isExecuted && $('When Executed by Another Workflow').first().json.ahora) || $now.toISO()] }}`).
Cuenta **pacientes distintos**, no casos, y respeta `solo_cliente_id`. Una
consulta que nunca sacó turno no tiene dentista: no entra en ningún
resumen (es de la clínica, no de un dentista; cuando haya rol de
administración, va ahí). Codex, punto 21:

```sql
with a as (
  select ($1::timestamptz at time zone aj.zona_horaria) as loc, aj.*
  from recuperacion_ajustes aj where aj.id = 1 and aj.activo
),
r as (
  select a.*, date_trunc('month', a.loc) - interval '1 month' as ini_loc,
         date_trunc('month', a.loc) as fin_loc
  from a
),
rr as (
  select r.*, (r.ini_loc at time zone r.zona_horaria) as ini,
         (r.fin_loc at time zone r.zona_horaria) as fin
  from r
),
escritos as (
  select distinct c.cliente_id, coalesce(tp.dentista_id, tn.dentista_id) as dentista_id
  from recuperacion_casos c
  join recuperacion_envios e on e.caso_id = c.id and e.estado = 'enviado'
  cross join rr
  left join turnos tp on tp.id = c.turno_id
  left join turnos tn on tn.id = c.turno_recuperado_id
  where e.created_at >= rr.ini and e.created_at < rr.fin
    and (rr.solo_cliente_id is null or c.cliente_id = rr.solo_cliente_id)
),
recuperados as (
  select distinct c.cliente_id, tn.dentista_id, p.nombre as paciente
  from recuperacion_casos c
  join turnos tn on tn.id = c.turno_recuperado_id
  join clientes p on p.id = c.cliente_id
  cross join rr
  where c.estado = 'recuperado' and c.updated_at >= rr.ini and c.updated_at < rr.fin
    and (rr.solo_cliente_id is null or c.cliente_id = rr.solo_cliente_id)
)
select d.numero as telefono, extract(month from rr.ini_loc)::int as mes,
       (select count(*) from escritos e where e.dentista_id = d.id)::int as escritos,
       (select count(*) from recuperados x where x.dentista_id = d.id)::int as volvieron,
       (select string_agg(x.paciente, ', ' order by x.paciente) from recuperados x where x.dentista_id = d.id) as nombres
from clientes d cross join rr
where d.rol = 'dentista'
  and (exists (select 1 from escritos e where e.dentista_id = d.id)
       or exists (select 1 from recuperados x where x.dentista_id = d.id));
```

**R6.3 `Armar resumen`** (Code v2, `runOnceForEachItem`):

```js
const r = $json;
const meses = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
const pac = (n) => `${n} paciente${n === 1 ? '' : 's'}`;
let mensaje = `Resumen de ${meses[r.mes - 1]}: le escribimos a ${pac(r.escritos)} tuyo${r.escritos === 1 ? '' : 's'} para que vuelvan`;
mensaje += r.volvieron > 0
  ? ` y ${r.volvieron} sacaron turno${r.nombres ? `: ${r.nombres}` : ''}.`
  : ', todavía ninguno sacó turno.';
return { json: { telefono: r.telefono, mensaje, origen: 'recuperacion_resumen' } };
```

**R6.4 `Call 'Avisar al paciente'`** (como R3.10, modo "una vez por cada ítem").

Conexiones: R6.1 → R6.2; R6.1b → R6.2; R6.2 → R6.3 → R6.4; todas salida
0 → entrada 0.

### Cambio K — `Cerebro del agente` (`5ap95dap1xBGUVTw`)

**K1. agregar `Buscar seguimiento`** (Postgres v2.6, executeQuery,
`alwaysOutputData: true`, `onError: continueRegularOutput`, reintento 3 / 3
s). Si falla, el bot contesta igual, sin la nota. Query Replacement
`={{ [$('Preparar entrada').item.json.clienteId] }}`:

```sql
select cl.seguimiento_permiso, cl.no_escribir_dentista,
       c.id as caso_id, c.tipo, c.oferta, c.tratamiento_consulta,
       tp.tratamiento_id as perdido_tratamiento_id, trp.nombre as perdido_tratamiento,
       tp.dentista_id as perdido_dentista_id, dp.nombre as perdido_dentista,
       to_char(tp.fecha, 'YYYY-MM-DD') as perdido_fecha,
       tf.id as futuro_turno_id, to_char(tf.fecha, 'YYYY-MM-DD') as futuro_fecha,
       to_char(tf.hora_inicio, 'HH24:MI') as futuro_hora,
       to_char(tf.hora_fin, 'HH24:MI') as futuro_hora_fin,
       tf.dentista_id as futuro_dentista_id, trf.nombre as futuro_tratamiento
from clientes cl
cross join (select coalesce((select zona_horaria from recuperacion_ajustes where id = 1),
                            'America/Argentina/Buenos_Aires') as zona) z
left join lateral (
  select * from recuperacion_casos c
  where c.cliente_id = cl.id and c.estado in ('activa', 'respondio')
    and c.ultimo_envio_at > now() - interval '30 days'
  order by c.ultimo_envio_at desc limit 1) c on true
left join turnos tp on tp.id = c.turno_id
left join tratamientos trp on trp.id = tp.tratamiento_id
left join clientes dp on dp.id = tp.dentista_id
left join lateral (
  select t.* from turnos t
  where t.cliente_id = cl.id and t.estado = 'confirmado'
    and (t.fecha + t.hora_inicio) > (now() at time zone z.zona)
  order by t.fecha, t.hora_inicio limit 1) tf on true
left join tratamientos trf on trf.id = tf.tratamiento_id
where cl.id = $1;
```

**K2. agregar `Armar nota de seguimiento`** (Code v2, **`runOnceForEachItem`**,
para no romper el `.item` que usa `Edit Fields`):

```js
const s = $json || {};
const partes = [];
if ('seguimiento_permiso' in s && s.seguimiento_permiso === null && s.no_escribir_dentista !== true) {
  partes.push('Nota interna (permiso): todavía no sabés si a este paciente se le puede escribir más adelante. Si en este mensaje le confirmás un turno nuevo (Agendar turno con éxito), seguí el pipeline 11, paso 1. Si no, no preguntes nada de esto.');
}
if (s.caso_id) {
  const motivos = {
    cancelo: 'canceló un turno', falto: 'faltó a un turno',
    inactivo: 'hace meses que no viene', consulta: 'consultó y no sacó turno',
  };
  let t = `Nota interna (seguimiento): le escribimos para que vuelva porque ${motivos[s.tipo] || 'no volvió'}.`;
  if (s.perdido_tratamiento_id) {
    t += ` Turno de referencia: ${s.perdido_tratamiento} (tratamiento_id ${s.perdido_tratamiento_id}) con ${s.perdido_dentista} (dentista_id ${s.perdido_dentista_id}), del ${s.perdido_fecha}.`;
  } else if (s.tratamiento_consulta) {
    t += ` Había preguntado por: ${s.tratamiento_consulta}.`;
  }
  if (s.futuro_turno_id && (s.tipo === 'cancelo' || s.tipo === 'falto')) {
    t += ` Ya tiene otro turno: ${s.futuro_fecha} de ${s.futuro_hora} a ${s.futuro_hora_fin}, ${s.futuro_tratamiento}, con dentista_id ${s.futuro_dentista_id}. Se le puede ofrecer sumar el turno perdido a ese día (pipeline 11, paso 3).`;
  }
  if (s.oferta) t += ` Promo ofrecida: ${s.oferta}.`;
  t += ' Si contesta a ese mensaje, seguí el pipeline 11.';
  partes.push(t);
}
return { json: { nota: partes.join('\n') } };
```

**K3. modificar `Edit Fields`**: agregar el assignment `notaSeguimiento`
(string) = `={{ $('Armar nota de seguimiento').item.json.nota || '' }}`. Los
4 que tiene quedan igual.

**K4. agregar `Call 'Guardar preferencia de mensajes'`** (toolWorkflow v2.2,
como `Call 'Guardar nombre completo'`). `workflowId` = R1. Description:
`Guarda lo que el paciente decide sobre los mensajes que le manda la clínica más adelante. accion: "permiso_si" (aceptó que le escriban), "permiso_no" (no quiere que le escriban, o pidió que no le escriban más), "ahora_no" (no puede ahora y quiere que le escriban más adelante). fecha: solo con "ahora_no", el día en que quiere que le escriban, en formato AAAA-MM-DD; vacío si no dio fecha. El cliente_id se completa solo.`
Inputs (`defineBelow`): `cliente_id` = `={{ $('Preparar entrada').item.json.clienteId }}`;
`quien` = `paciente`; `accion` = `={{ $fromAI('accion', ``, 'string') }}`;
`fecha` = `={{ $fromAI('fecha', ``, 'string') }}`.

**K5. `AI Agent`**: `systemMessage` → v42 (lo arma Claude; abajo).

Conexiones:
- **sacar**: `Traer horarios de atención` salida 0 → `Edit Fields`
- `Traer horarios de atención` salida 0 → `Buscar seguimiento` entrada 0
- `Buscar seguimiento` salida 0 → `Armar nota de seguimiento` entrada 0
- `Armar nota de seguimiento` salida 0 → `Edit Fields` entrada 0
- `Call 'Guardar preferencia de mensajes'` `ai_tool` → `AI Agent` y `AI Agent(reintento)`

### Cambio L — `Asesor dentista` (`ATCmt3cnHKezcwZw`)

**L1. agregar `Call 'Guardar preferencia de mensajes'`** (toolWorkflow v2.2,
`workflowId` = R1, el mismo que usa K4). Description: `Marca si el sistema le puede escribir o no a un paciente para que vuelva (cuando canceló, faltó o hace mucho que no viene). accion: "dentista_no_escribir" o "dentista_si_escribir". cliente_id: el id del paciente que devolvió "Buscar paciente por nombre".`
Inputs: `cliente_id` = `={{ $fromAI('cliente_id', ``, 'number') }}`; `quien` =
`dentista`; `accion` = `={{ $fromAI('accion', ``, 'string') }}`; `fecha` = vacío.
Conexión: `ai_tool` → `AI Agent`.

**L2. `AI Agent`**: `systemMessage` → v30 (lo arma Claude).

### Prompts (los arma Claude con `scripts/armar-prompt.py`, etapa 2)

**Cerebro v42** (`prompt de agentes/cerebro/prompt-cerebro.md`):
- "Contexto de esta conversación": sumar
  `{{ $('Edit Fields').item.json.notaSeguimiento }}` debajo de las dos
  notas de renegociación, y en el párrafo de abajo: "Si aparece una Nota
  interna de permiso o de seguimiento, seguí el pipeline 11".
- Pipeline 2, paso 8: "si la nota de permiso aparece, después del éxito
  seguí el pipeline 11, paso 1".
- Pipeline nuevo **11. Mensajes de la clínica para que vuelva**:
  1. **Permiso** (solo con la nota de permiso, en el mismo mensaje que
     confirma el turno): "Una cosa más: te puedo escribir más adelante para
     recordarte los controles o si sale alguna promo?". Sí →
     `permiso_si`; no → `permiso_no`; contestá corto ("dale, anotado"). Si
     no contesta eso, no insistas.
  2. **Quiere volver** (con la nota de seguimiento): pipeline 2. Si la nota
     trae `tratamiento_id` y `dentista_id`, usalos y no los preguntes de
     nuevo (si quiere otro tratamiento o dentista, lo que diga él). Si no los
     trae (una consulta: solo el nombre del tratamiento, o nada), sacalos
     de "Tablas de referencia" o preguntalos, como en el pipeline 2. Si no
     dijo día, preguntale qué día le queda bien. Sin lugar con ese dentista,
     el chequeo cruzado del pipeline 2 ofrece otros (decisión 18). Codex,
     punto 14.
  2b. **Escribe por otra cosa** (con la nota, pero pregunta otra cosa):
     contestá eso primero y, al final, ofrecé una sola vez lo del turno
     ("y lo de tu limpieza, te busco un horario?"). Si no lo retoma, no
     insistas: el sistema ya no le manda más mensajes automáticos (D17).
  3. **Sumar al turno que ya tiene** (solo si la nota lo dice y el
     paciente lo elige): Consultar disponibilidad ese día con el
     tratamiento perdido, `dentista_id` del turno que ya tiene y la hora en
     que termina (pegado después). Si no hay, a la hora en que empieza menos
     lo que dura el tratamiento (pegado antes). Para cada una, el chequeo
     cruzado con los otros dentistas que hacen ese tratamiento, a esa hora.
     Si nada, ofrecé otro día (pipeline 2). Siempre es un turno nuevo y
     aparte (Agendar turno), nunca cambiar el que tiene.
  4. **Promo**: si la nota trae una y saca turno, en la confirmación sumá
     "acordate de mencionar la promo cuando llegues".
  5. **"Ahora no" / "más adelante"**: preguntá "dale, te escribo más
     adelante? decime cuándo te queda mejor". Con fecha (resuelta con
     "Resolución de fechas ambiguas"): `ahora_no` con `fecha`. Sin fecha o
     "cuando sea": `ahora_no` sin fecha. Confirmá con lo que devuelve la
     herramienta.
  6. **"No me escriban más"**, con o sin nota, en cualquier momento:
     `permiso_no` y "listo, no te escribo más. Si necesitás algo me
     escribís". Nunca lo derives.
- Índice: sumar el pipeline 11.

**Asesor v30** (`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`):
pipeline nuevo **11. No escribirle a un paciente**: "no le escribas más a X"
→ Buscar paciente por nombre → confirmar cuál si hay más de uno →
`dentista_no_escribir`. "Volvé a escribirle a X" → `dentista_si_escribir`.
**El `cliente_id` sale de "Buscar paciente por nombre" llamada en el mismo
mensaje en que se guarda** (si confirmó en otro mensaje, volver a buscar):
la memoria del chat no guarda todas las herramientas (patrón 37, Codex,
punto 15). Contestar con el `mensaje` de la herramienta. Índice actualizado.

## Verificación

### Preparación (Claude con `db.py`, dentro del tope de 20 filas)

- `recuperacion_ajustes`: `activo = true`, `solo_cliente_id = 35`.
- Cliente 35: `seguimiento_permiso = 'si'`.
- Turnos del 35 con el dentista 36, armados por `db.py` según cada caso
  (`modificado_por = 'paciente'` para que el evento salga con `origen =
  'paciente'`). Los mensajes de "consulta" se generan por la bandeja
  (`probar.py`, rol paciente) o se insertan en `mensajes_historial` con
  `db.py` (`claude_pruebas` tiene `INSERT`, confirmado por Codex).
- **Cada caso arranca de la preparación base y su limpieza la devuelve**
  (Codex, punto 19): G6 deja el permiso en `no` y B1 lo necesita en `si`;
  B1 deja un caso abierto que frena B4; E12 apaga el interruptor que E13
  necesita. Antes de cada caso: permiso del 35 en `si`, sin casos abiertos
  del 35, `activo = true`.
- `tratamientos.meses_control` y `oferta_*` (B5, P6): `claude_pruebas` no
  escribe esa tabla. **Los carga Dueño** en el SQL Editor antes del caso y
  los devuelve a `NULL` al terminar (Claude le pasa el SQL exacto).
- La hora inventada (`ahora`) solo sirve hacia adelante: lo que la base
  graba con `now()` (turnos, eventos) queda con la hora real. Los casos que
  dependen de esas fechas (C1, C3) preparan las filas con `db.py` y usan un
  `ahora` posterior.
- Las pruebas sin OpenAI (R1, R3, R4.2, R5, R6) usan `ZZ Probar
  sub-workflow` con `ahora` inventado. R4.5 (clasificador) y el Cerebro
  necesitan crédito.

### Casos (en este orden)

| # | Pieza | Qué se hace | Resultado esperado | Tipo |
|---|---|---|---|---|
| G1 | R1 | `paciente`, `permiso_si`, cliente 35 | `ok: true`; `clientes.seguimiento_permiso = 'si'` | nuevo |
| G2 | R1 | `paciente`, `dentista_no_escribir` | `ok: false`, nada cambia | nuevo |
| G3 | R1 | `ahora_no` con fecha `<+40 días>` sobre un caso `activa` con envío | caso `pausada`, `pausada_hasta` = esa fecha 10:00 | nuevo |
| G4 | R1 | `ahora_no` sin fecha | `pausada_hasta` = hoy + 30, 10:00 | nuevo |
| G5 | R1 | `ahora_no` con `2020-01-01` y con `mañana-x` | `ok: false`, mensaje de fecha, nada cambia | nuevo |
| G6 | R1 | `permiso_no` | permiso `no`; casos abiertos `cerrado` | nuevo |
| G7 | R1 | `dentista`, `dentista_no_escribir` y después `dentista_si_escribir` | la marca va a `true` y vuelve a `false` | nuevo |
| B1 | R4 | turno del 35 cancelado por el paciente | caso `cancelo`, próximo = día +2 a las 10:00 | nuevo |
| B2 | R4 | turno del 35 cancelado por el dentista | sin caso | nuevo |
| B3 | R4 | cancelado, pero ya tiene otro a futuro del mismo tratamiento | sin caso (10a-1) | nuevo |
| B4 | R4 | turno del 35 en `ausente` | caso `falto`, próximo = día +1 a las 10:00 | nuevo |
| B5 | R4 | último turno `atendido` hace 3 meses y 1 día, sin turnos a futuro | caso `inactivo`; con `meses_control = 6` en ese tratamiento, sin caso | nuevo |
| B6 | R4 | 35 con permiso en `NULL` | sin caso del tema 4 | nuevo |
| B7 | R4 | correr dos veces seguidas | no se duplica nada | nuevo |
| B8 | R4 (crédito) | 35 pregunta por la bandeja el precio de una limpieza y no sigue; `ahora` = +8 h 15 min | caso `consulta`, `pregunto`, `limpieza`, `activa` | nuevo |
| B9 | R4 (crédito) | 35 dice "no, gracias, es caro" | caso `descartado` | nuevo |
| C1 | R3 | caso con envío `enviado` + turno nuevo del 35 creado después | `recuperado` y aviso al 36 (con la promo, si hubo) | nuevo |
| C2 | R3 | caso `activa` sin envío + turno a futuro del mismo tratamiento | `cerrado`, `volvio_solo`, sin aviso | nuevo |
| C3 | R3 | mensaje del 35 después del envío | `respondio`, sin próximo | nuevo |
| C4 | R3 | caso `pausada` con fecha pasada | `activa`, `es_retomo`, próximo = esa fecha | nuevo |
| C5 | R3 | último envío hace 15 días, sin próximo | `sin_respuesta` | nuevo |
| C6 | R3 | consulta sin mandar, `ahora` = base + 23 h | `descartado`, `fuera_de_24h` | nuevo |
| E1 | R5 | caso `cancelo` que toca, `ahora` = 10:05 | el mensaje llega a la charla del 35; envío `enviado`; próximo = +3 días 10:00; el mensaje queda en la memoria del chat | nuevo |
| E2 | R5 (solo SQL) | mismo caso con `ahora` = 23:00 | 0 filas (noche) | nuevo |
| E3 | R5 (solo SQL) | `tope_diario = 1`, una consulta y un `cancelo` que tocan | sale solo la consulta | nuevo |
| E4 | R5 (solo SQL) | `tope_mensual_usd` = lo ya gastado | 0 filas | nuevo |
| E5 | R5 (solo SQL) | `cancelo` con un mensaje del 35 hace 10 h | 0 filas (48 h); a las 49 h, 1 fila | nuevo |
| E6 | R5 (solo SQL) | renegociación `pendiente` del 35 | 0 filas | nuevo |
| E7 | R5 | la charla del 35 con la etiqueta `necesita-dentista` (la pone Dueño o `probar.py`) | no sale; sin la etiqueta, sale | nuevo |
| E8 | R5 | correr dos veces | un solo envío | nuevo |
| E9 | R5 (solo SQL) | caso de otro paciente con `solo_cliente_id = 35` | no aparece | nuevo |
| E10 | R5 | `cancelo` con otro turno a futuro de otro tratamiento | el texto dice "lo sumamos a tu turno del …" | nuevo |
| E11 | R5 | `es_retomo` | texto "quedamos en que te escribía…"; después, sin próximo | nuevo |
| E12 | R2 | `activo = false`, correr a mano | no llama a ningún sub-workflow | nuevo |
| E13 | R6 | correr con `ahora` en el mes siguiente | resumen al 36 con 1 escrito y 1 que volvió | nuevo |
| P1 | Cerebro (crédito) | 35 con permiso `NULL` saca un turno | pregunta el permiso en la confirmación; "dale" → `si` | nuevo |
| P2 | Cerebro (crédito) | 35 contesta a E1 "sí, buscame algo" | ofrece horarios con el 36 y ese tratamiento sin preguntar cuál; agenda; R3 → `recuperado` | nuevo |
| P3 | Cerebro (crédito) | 35 contesta "ahora no, en diciembre" | `ahora_no` con 1/12 → `pausada` | nuevo |
| P4 | Cerebro (crédito) | 35: "no me escriban más" | `permiso_no`, casos cerrados, sin derivar | nuevo |
| P5 | Cerebro (crédito) | E10 y "sumalo" (otro turno de 10 a 11) | ofrece 11:00; con 11 ocupado, 9:00 (si dura 60 min); con los dos ocupados, otro día | nuevo |
| P6 | Cerebro (crédito) | caso con promo y saca turno | la confirmación le recuerda mencionar la promo; aviso al dentista la nombra | nuevo |
| P7 | Cerebro (crédito) | 35 con permiso `si` saca un turno | no pregunta el permiso | nuevo |
| D1 | Asesor (crédito) | 36: "no le escribas más a <paciente de prueba>" | busca, confirma, `dentista_no_escribir`; D1b: "volvé a escribirle" | nuevo |
| X1 | R2 | corrida sin recuperados ni consultas, con un `cancelo` que toca | igual llega a Enviar y sale el mensaje (Codex 1) | nuevo |
| X2 | R5 | dos casos que tocan; el primero falla al reservar (forzado) | Telegram del primero, el segundo sale, cada uno vuelve una sola vez al loop (Codex 3) | nuevo |
| X3 | R5 | correr `Marcar resultado` dos veces sobre el mismo envío | el caso avanza una sola vez (Codex 2) | nuevo |
| X4 | R3+R5 | consulta → "ahora no, el <día>" → `ahora` = ese día 10:05 | sale el mensaje de retomar aunque pasaron las 24 h; después, sin próximo (Codex 4) | nuevo |
| X5 | R3 | caso `cancelo` de limpieza; el 35 saca un turno de otro tratamiento | no cuenta como recuperado; si saca limpieza, sí (Codex 6) | nuevo |
| X6 | R3 | dos casos `respondio` del 35 y un solo turno nuevo | lo recupera uno solo; un aviso al dentista (Codex 6) | nuevo |
| X7 | R3 | turno del 35 en `error` reactivado a `confirmado` después del mensaje | cuenta como recuperado (Codex 5) | nuevo |
| X8 | R1 | `ahora_no` dos veces con fechas distintas | queda la segunda fecha, un solo caso pausado (Codex 7) | nuevo |
| X9 | R4 | el 35 con un `ausente` y un `cancelado` a la vez | abre `falto`; después de cerrarlo, `cancelo` no se abre (Codex 8) | nuevo |
| X10 | R4 | `inactivo` vencido hace un año, permiso dado hoy | caso con base = hoy (Codex 10) | nuevo |
| X11 | R5 | etiqueta `necesita-dentista` en una charla **vieja** del 35; y Chatwoot sin contestar (URL mala en el borrador) | en los dos casos espera (Codex 11) | nuevo |
| X12 | R5 | `tope_diario = 1`: el primero espera por etiqueta, el segundo no | sale el segundo (Codex 12) | nuevo |
| X13 | R6 | dos casos del mismo paciente en el mes | cuenta 1 paciente (Codex 21) | nuevo |
| X14 | Asesor (crédito) | 36 busca un paciente, consulta la agenda y recién después dice "sí, a ese" | vuelve a buscar y guarda el id correcto (Codex 15) | nuevo |
| X15 | Cerebro (crédito) | caso con mensaje de hace 20 días; el 35 contesta "dale" | la nota sigue (30 días) y ofrece horarios con los ids (Codex 16) | nuevo |
| X16 | Cerebro (crédito) | consulta sin tratamiento; el 35 contesta "sí" | pregunta tratamiento y día antes de buscar (Codex 14) | nuevo |
| — | todos | `pruebas/casos.md` entero (se tocan el Cerebro y el Asesor), críticos 2-3 veces | como siempre | no romper |

### Limpieza (siempre, aunque algo falle)

`recuperacion_ajustes` vuelve a `activo = false` y `solo_cliente_id = NULL`;
se borran los casos y envíos de prueba; cliente 35 vuelve a permiso `NULL`;
turnos de prueba según `pruebas/casos.md`, `## Limpieza`; etiqueta de E7
sacada; `tratamientos.meses_control`/`oferta_*` de prueba en `NULL`. Las
filas de prueba de `n8n_chat_histories` las borra Dueño (memoria
`project_borrar_n8n_chat_histories`).

## Próximos pasos

1. ✅ (22/10) Todas las decisiones de Dueño (las últimas: 10a-1, 10a-2, 10e
   y 4b). D10 y D11 son de los dentistas y no frenan (se arranca con 3 meses
   y sin promo).
2. ✅ (22/10) Diseño completo escrito (este archivo y `-proceso.md`).
3. ✅ (22/10) R-1: Dueño eligió la b (una sola vez, sin permiso previo,
   dentro de las 24 h). Las condiciones de R4.3 y R5.2 quedan como están.
4. ✅ (22/10) **Revisión del plan por Codex**: 22 hallazgos, todos
   incorporados o respondidos (tabla de abajo).
5. ✅ (22/10) OK de Dueño y etapa 2: migración, R1-R6 y K/L en borrador,
   prompts v42/v30. ✅ Etapa 3 (Sonnet: coincide).
5b. Etapa 4 (Probar): ✅ (23/10) todos los casos sin OpenAI y su limpieza
   (`## Resultado de las pruebas sin OpenAI`). **Sigue, con crédito y en la
   misma sentada que los temas 50/54:** preparar la base de nuevo
   (`### Preparación`), B8, B9, P1-P7, D1, X14-X16 y `casos.md` entero;
   después la `### Limpieza`, el OK para publicar y las etapas 5-7 (en la 7,
   borrar `ZZ Chatwoot API`).
   ⚠️ (27/10) El borrador del Cerebro también trae `gpt-6-luna` en vez de
   `gpt-5.6-terra` (decisión de Dueño, `banco-modelos-baratos.md`, paso 7):
   al publicar v42 sale Luna. Si un caso falla en la prueba, repetirlo con
   `gpt-6.1-terra` para saber si es el prompt o el modelo.
6. Cuidado con el orden: los 6 workflows de los avisos de cambios de turno
   esperan a los temas 50 y 54. Este plan no toca esos workflows, pero el
   Cerebro sí. Si los temas 50/54 todavía están en Probar cuando se
   construya, publicar este Cerebro después de cerrarlos, para no mezclar
   dos cambios en la misma prueba de la bandeja.

## Construcción (22/10, Codex)

R1-R6 creados en borrador (R2 y R6 inactivos), K1-K4 y L1 sobre el
borrador del Cerebro y del Asesor; prompts v42/v30 armados por Claude
(`armar-prompt.py` + reemplazo de "Dentista A-D" y "Dueño", comprobado antes
que la versión anterior armada igual a lo vivo) y pegados por Codex,
verificados idénticos a los archivos. `validate_workflow`: sin errores
propios; en R5 y en nodos viejos del Asesor, el falso positivo de
`typeVersion` (el nodo HTTP 4.5 es el mismo de `Avisar al paciente`).

## Resultado de las pruebas (22/10, 23:42-23:49 UTC, a medias)

Primera sentada sin OpenAI, por `ZZ Probar sub-workflow`. **Se cortó porque
se terminó el uso de la sesión de Claude**, no por un error. No se anotó en
el momento: esto se rearmó el 23/10 con la auditoría de `db.py` y las
ejecuciones de n8n (18230-18279).

**Corridos:**
- **G (R1):** 8 corridas, todas `success` (18230-18241 y 18258-18261).
- **B1-B3 (R4):** B1 abrió el caso 2 (`cancelo`, turno 308). B2 (309,
  canceló el dentista) y B3 (310, con otra limpieza a futuro, turno 292)
  sin caso.
- **E (R5):** 4 corridas (18248-18265). Salieron dos mensajes a la charla 355
  del 35: el del turno cancelado con "lo sumamos a tu turno del miércoles
  28/10" (E1/E10) y el de retomar, "quedamos en que te escribía…" (E11).
- **C3 (R3):** mensaje del 35 en `mensajes_historial` (4522) después del
  envío.
- **C1 + X5 (R3, 18268):** con el turno 311 (otro tratamiento) y el 312
  (arreglo), el caso 2 quedó `recuperado` con `turno_recuperado_id = 312`:
  el de otro tratamiento no contó. Aviso al 36 por `Avisar al paciente`
  (18270).
- **E13 (R6):** dos corridas `success` (18272 y 18276), cada una con aviso
  (18274 y 18278). El texto del resumen no se revisó.

**Error encontrado y corregido:** la 1ª corrida de R4 (18242/18243) falló con
`The 'Clasificar consulta' node has issues: Parameter "Description" is
required`. El Information Extractor exige `description` en cada atributo y
el encargo no la daba. Claude la agregó (versión `502d44ab`, 23:44:45 UTC,
"Clasificar consulta: descripción de los atributos"); confirmado el 23/10
leyendo el nodo. Las corridas de R4 de después, en `success`.

**Cambio de la ronda 1 que no se anotó en el momento** (versión
`415d48f8`, 22/10 23:46 UTC, "Decidir si espera: mirar la charla más
reciente"): `Decidir si espera` (R5.6) ya no mira **todas** las charlas del
contacto, solo la de actividad más reciente, que es la misma donde escribe
`Avisar al paciente`. Motivo: una etiqueta `necesita-dentista` olvidada en una
charla vieja frenaba los mensajes para siempre (el contacto de prueba tiene 10
así: 343-351 y 301). Por WhatsApp hay una sola charla abierta por contacto, así
que la charla con un dentista en curso es siempre la más reciente. Cambia lo
esperado en X11: una etiqueta en una charla vieja **no** frena.

## Resultado de las pruebas sin OpenAI (23/10, 21:12-21:40 UTC, completas)

Segunda sentada, por `ZZ Probar sub-workflow` y con `db.py`. **Todos los casos
sin OpenAI en verde.** Tres repeticiones fueron por la preparación, no por el
sistema, y en las tres el sistema hizo lo correcto:
- C4: el envío quedó antes del turno 291 del mismo tratamiento, así que lo
  marcó recuperado.
- X6: el turno 315 de C2 se creó 7 s después del primer envío, así que hubo
  dos turnos nuevos y cada caso se quedó con uno.
- X1: el turno 315 es del mismo tratamiento a futuro, así que lo cerró como
  "volvió solo".

| Caso | Resultado |
|---|---|
| B4 | turno 313 `ausente` → caso `falto`, próximo 24/10 10:00 ✅ |
| B5 | `ahora` = 22/01/2027 sobre el `atendido` 291 (21/10) → `inactivo`, base 21/01 ✅. Con 6 meses, sin caso ✅. Se probó con `meses_control_defecto = 6` porque `claude_pruebas` no escribe `tratamientos`. La variante por tratamiento (`tratamientos.meses_control`) es el mismo `coalesce` y queda para cuando Dueño cargue el valor (opcional) |
| B6 | permiso `NULL` → sin caso ✅ |
| B7 | dos corridas seguidas → un solo caso ✅ |
| X9 | `ausente` 313 + `cancelado` 314 a la vez → abre `falto`. Cerrado ese, `cancelo` no se abre ✅ |
| X10 | control vencido hace un año, permiso del día inventado → base = ese día 10:00 ✅ |
| C2 | sin envío + turno a futuro del mismo tratamiento → `cerrado`, `volvio_solo`, sin aviso ✅ |
| C4 | pausado con fecha pasada → `activa`, `es_retomo`, próximo = esa fecha, `ultimo_envio_at` en NULL ✅ |
| C5 | último envío hace 15 días → `sin_respuesta` ✅ |
| C6 | consulta sin mandar, base + 23 h → `descartado`, `fuera_de_24h` ✅ |
| X6 | dos `respondio` y un turno nuevo (316) → se lo lleva solo el del envío más reciente y sale un aviso ("Juan volvió a sacar turno con vos para el miércoles 18/11 a las 10:00 (Prótesis)…") ✅ |
| X7 | turno 317 creado en `error` antes del envío y pasado a `confirmado` después → recuperado ✅ |
| X8 | `ahora_no` el 30/11 y después el 15/12 → un solo caso `pausada` hasta el 15/12 ✅ |
| E2 | consulta R5.2 a las 23:00 → 0 filas; a las 10:05, 1 ✅ |
| E3 | tope diario 1: reserva la consulta y el `cancelo` da `id` vacío ✅. El tope está en `Reservar envío`, no en R5.2: se probó con la consulta del nodo |
| E4 | tope del mes = lo gastado (US$0,14) → `id` vacío ✅ (mismo criterio que E3) |
| E5 | mensaje del 35 hace 10 h → 0 filas; a las 49 h → 1 ✅ |
| E6 | renegociación `pendiente` del 35 → 0 filas ✅ |
| E7 | etiqueta en la charla 355 → espera (`charla_con_dentista`); sin la etiqueta sale "…Si querés lo sumamos a tu turno del miércoles 28/10…" y el próximo queda +3 días 10:00 ✅ |
| E8 | segunda corrida con la misma hora → un solo envío ✅ |
| E9 | caso del 36 con `solo_cliente_id = 35` → no aparece; sin el filtro, sí (y la consulta va primera) ✅ |
| E12 | interruptor apagado → R2 se frena en `¿Activo?` ✅ |
| E13 | texto revisado: "Resumen de octubre: le escribimos a 1 paciente tuyo para que vuelva y 1 sacó turno: Juan." ✅ |
| X1 | R2 a mano con la hora real, sin recuperados ni consultas → llega a Enviar y sale "Hola Juan, el viernes 23/10 te esperábamos para tu turno de extracciones…" ✅ |
| X2 | falla forzada al reservar el caso 18 (división por cero en el borrador, revertida y comparada) → Telegram, sale el 16, el loop corre 3 veces ✅ |
| X3 | `Marcar resultado` dos veces → la 2ª devuelve vacío y el caso avanza una vez ✅ |
| X4 | consulta → `ahora_no` 20/11 → R3 la reanuda → a las 10:05 sale "quedamos en que te escribía por estos días por lo de limpieza…" como plantilla (US$0,07); después, sin próximo ✅ |
| X11 | etiquetas en charlas viejas → no frena (regla nueva, arriba). Chatwoot con dirección mala → espera (`chatwoot_contacto`); dirección devuelta y comparada ✅ |
| X12 | tope 1: la consulta del 36 espera por etiqueta en la 340, sale el intento 2 del 35 ✅ |
| X13 | muchos casos del 35 en octubre → cuenta 1 paciente ✅ |

Herramienta nueva para las etiquetas: `ZZ Chatwoot API` (`Rx7W5fGHHtpDZn53`,
sin publicar, credencial `Go0HhtlskCjSC2sV`). Recibe `{method, ruta, datos}`.
Se borra en la etapa 7 junto con la otra `ZZ`.

**Limpieza hecha (23/10):** ajustes `activo = false`, `solo_cliente_id =
NULL`; 12 casos y 10 envíos borrados; 35 con permiso `NULL`; mensaje 4522
borrado; turnos 308-317 borrados (quedan sus filas en `turnos_eventos`, como en
las limpiezas anteriores); renegociación 70 de E6 borrada; etiquetas de 355 y
340 sacadas. Del 35 solo queda confirmado el turno 292 (de los temas 50/54).
Memoria del chat: Claude borró por `Limpieza manual - n8n_chat_histories`
(ejec. 18441) las 16 filas que dejaron los envíos (7175-7190, charlas 355 y
340) y las 4 viejas de `zz-prueba-e1b`. Quedan en la 340 las 7169-7174, de las
pruebas de avisos del 21/10.

**Falta, con crédito:** B8, B9, P1-P7, D1, X14-X16 y `casos.md` entero, en la
misma sentada que los temas 50/54 (`## Próximos pasos`, punto 6). Antes,
volver a preparar la base (`### Preparación`).

## Decisiones fuera del encargo

- Posiciones de los nodos nuevos en el lienzo — el encargo no las daba.
- Modo `once` en las llamadas de R2 y `each` en R5.10 — el encargo no lo
  decía para esas dos (sí para R3.10 y R6.4).

## Medición

| Diferencia | Gravedad | Origen | Cómo se encontró |
|---|---|---|---|
| `Buscar seguimiento` (K1) sin `alwaysOutputData`, `onError` ni reintento | grave (un fallo ahí deja al paciente sin respuesta) | error de lectura (el encargo lo decía) | Validar vuelta 1 (Sonnet). Corregido por Claude con `setNodeSettings` (23:42 UTC) |
| Ids de la nota (K1) sin `::int` | menor (van como texto dentro de la nota) | — | Validar vuelta 1; sin cambio |
| `Clasificar consulta` (R4) sin `description` en los atributos | grave (R4 no corría) | hueco del encargo | Probar, 1ª corrida de R4 (18243). Corregido por Claude (23:44 UTC) |
| `Decidir si espera` (R5.6) miraba todas las charlas: una etiqueta vieja frenaba para siempre | media (al paciente no le llegaban más mensajes) | hueco del diseño (Codex, punto 11) | Probar, 1ª corrida de R5 (18249). Corregido por Claude (22/10 23:46 UTC, versión `415d48f8`); anotado recién el 23/10 |

## Revisión de Codex (2026-10-22) — INCORPORADA

Codex (`gpt-6.1-sol`, `high`, solo lectura) confirmó que los `updatedAt`, los
nombres y las conexiones del encabezado coinciden con n8n; que `n8n_app` ya
puede escribir las columnas nuevas de `clientes`; que `claude_pruebas` puede
insertar en `mensajes_historial`; que `on conflict do nothing` sin columna
cubre los dos índices; y que el Code antes de `Edit Fields`, en modo "cada
ítem", no rompe el `.item`.

| # | Hallazgo | Qué se hizo |
|---|---|---|
| 1 | R2 se corta si un sub-workflow termina con 0 ítems | `alwaysOutputData` en las 3 llamadas de R2; caso X1 |
| 2 | Reintentos en escrituras que no se pueden repetir (patrón 36) | Sin reintento en R1.4, R3.2, R5.8 y R5.11; R5.11 solo avanza si el envío estaba `reservado`; caso X3 |
| 3 | `alwaysOutputData` + salida de error = doble vuelta al loop (patrón 34) | R5.8 y R5.11 devuelven siempre una fila y van sin `alwaysOutputData`; caso X2 |
| 4 | Una consulta pausada nunca recibía el mensaje de retomar | El retomar no tiene ventana de 24 h ni pide permiso (D6, R3.7, R5.2); caso X4 |
| 5 | Recuperación con pausas largas o turnos `error` reactivados | R3.2 mira el evento de confirmación y 30 días desde el **último** mensaje; caso X7 |
| 6 | Turno de otro tratamiento cuenta; un turno recupera varios casos | Mismo tratamiento para cancelo/faltó; un turno, un caso; casos X5 y X6 |
| 7 | `ahora_no` podía chocar con el índice o no cambiar la fecha | Un solo caso (el del último mensaje), incluye el ya pausado; caso X8 |
| 8 | Antecedentes descartados abrían otra tanda después | Prioridad faltó > canceló > hace mucho, y regla de "absorbido" (D16); caso X9 |
| 9 | Cualquier respuesta corta los intentos | Se mantiene a propósito y se explica (D17); el bot ofrece el turno una vez (pipeline 11, 2b) |
| 10 | "Hace mucho" no respetaba `desde` | Cuenta desde lo último entre el vencimiento y el permiso (D16); caso X10 |
| 11 | Se miraba otra charla, y si Chatwoot fallaba se mandaba igual | Se miran todas las charlas del contacto y, si falla, se espera (R5.4-R5.6b); caso X11 |
| 12 | Tope aplicado antes de la etiqueta; corridas a la vez | El tope se controla al reservar (R5.8); concurrencia aceptada (solo con corridas de más de 15 min); caso X12 |
| 13 | "No me escriban más" no llega durante una renegociación | Límite aceptado y anotado (D18) |
| 14 | Faltaban datos en la nota para una consulta | Pipeline 11 paso 2: si faltan, los busca o pregunta; caso X16 |
| 15 | Ids del Asesor perdidos en la memoria (patrón 37) | Volver a buscar en el mismo mensaje; caso X14 |
| 16 | La nota duraba 7 días y la recuperación 30 | Nota de 30 días (K1); caso X15 |
| 17 | La oferta guardada podía no ser la que recibió | Solo se guarda la de un mensaje enviado; vale la última (R5.11) |
| 18 | `onError` del clasificador mal ubicado; L1 sin `workflowId` | Corregidos (R4.5, L1) |
| 19 | El orden de las pruebas no cerraba; `tratamientos` sin permiso | Preparación por caso; `tratamientos` los carga Dueño |
| 20 | R6 no se podía probar con hora inventada | Segundo disparador `When Executed by Another Workflow`; fechas grabadas con `<AHORA>` |
| 21 | El resumen contaba casos, no pacientes; sin `solo_cliente_id` | Pacientes distintos y filtro de prueba en R3.2 y R6; consultas sin turno no van a ningún dentista (explicado) |
| 22 | La migración la corría Claude, contra AGENTS.md | La corre Dueño; Claude verifica |
