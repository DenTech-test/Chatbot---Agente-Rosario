> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 4. Probar — T1-T8c hechos (11/10, ver "Resultados en borrador"; T5c no reproducible). `Avisar derivación a dentista` (`pU7IB0AHZpsh0brO`) **publicado solo** con OK de Dueño (11/10 ~22:45 UTC). **Sigue T9-T11** (en borrador, con un turno de Juan con el 36 sembrado de nuevo: la base quedó sin turnos ni renegociaciones de prueba). Los otros 7 siguen en borrador, sin publicar. Inicio de la corrida: 22:33:40 UTC (11/10), `<M>` = mié 14/10. Validar ✅ vuelta 1 (Sonnet: "Coincide", sin diferencias ni patrones nuevos). Codex construyó (11/10, ~22:30 UTC): workflow nuevo `Avisar derivación a dentista` = `pU7IB0AHZpsh0brO` (sin publicar); "Decisiones fuera del encargo": ninguna; validación sin errores nuevos salvo el falso positivo de `typeVersion` (Postgres 2.7, HTTP 4.5). Respaldos del borrador: `respaldos-n8n/*-2026-10-11-1931.json`. Preparación de Claude ✅: los 7 `updatedAt` iguales, respaldo `respaldos-n8n/*-2026-10-11-1924.json`, prompts v11 y v37 en `_para-pegar/*-systemMessage.txt` (armados sobre el texto vivo: solo cambian los bloques de la tanda)
> - [x] 1 Planificar (OK Dueño 2026-10-11)
> - [x] 2 Construir · [x] 3 Validar (vuelta 1) · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo** (updatedAt al planificar, 2026-10-11):
> - `Detectar turnos afectados` (`QQNHlE4sFH5Lt74l`, 2026-10-02T20:59:46.986Z). **El borrador no es igual a lo publicado** (ver Contexto, punto 6)
> - `Renegociación de turno` (`qaIjHARdOqVI2nIt`, 2026-10-02T21:00:03.333Z)
> - `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`, 2026-10-08T01:50:58.555Z)
> - `Derivar a dentista` (`z976901fyjbuhaBy`, 2026-10-02T21:00:03.333Z)
> - `Cerebro del agente` (`5ap95dap1xBGUVTw`, 2026-10-09T22:59:40.249Z)
> - `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-10-08T01:51:09.614Z) — sumado por la revisión de Codex
> - `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`, 2026-10-08T01:50:57.524Z) — ídem
> - **Nuevo:** `Avisar derivación a dentista` (se crea)

# Tanda de Renegociación + tema 41

## Contexto

Prioridad 1 del handoff (puntos 2 y 3). Junta todo lo pendiente de
Renegociación más el tema 41, para probarlo en una sola sentada (el caché de
OpenAI dura 30 min). Cada causa está confirmada contra el workflow real
(lectura del 11/10). La investigación está en `tanda-renegociacion-proceso.md`.

| # | Tema | Causa confirmada |
|---|---|---|
| 1 | **44 🔴** El aviso de apertura sale sin fecha, hora ni motivo, y dice "mover" | `Call 'Renegociación de turno'` de `Detectar turnos afectados`: `content` empieza con `="…" + $('…')` **sin `{{ }}`**, y los nombres de nodo están partidos en dos renglones. El agente recibe el texto sin evaluar. "Mover" sale del prompt de Renegociación ("un turno suyo que se tuvo que mover", "su turno se movió") |
| 2 | **39 / 10 de auditoría final** `Vencer renegociaciones`: si falla la cancelación, el turno queda vivo para siempre; y un ítem sin resultado corta la corrida | Marca `vencida` y después cancela; si `Cancelar turno` falla, la renegociación ya no está `pendiente` y nadie la reintenta. Si `Marcar renegociación vencida` devuelve 0 filas (alguien la resolvió en el medio), termina el loop entero |
| 3 | **40** Aviso del cron con la fecha cruda ("2026-10-14 a las 10:00:00") | `Preparar mensaje de cierre` usa `turno_fecha` y `turno_hora` sin formatear |
| 4 | **11 de auditoría final** La herramienta `Reagendar turno` de Renegociación tiene la descripción del Cerebro | Dice "usar solo después de llamar a Consultar mis turnos" y pide `turno_id`. Este agente no tiene esa herramienta y el `turno_id` viene fijo |
| 5 | **P4** "La dirección te la puedo confirmar en un rato" | El prompt no tiene los datos de la clínica, y la regla 9 le dice que conteste "eso lo puede ver en un rato" |
| 6 | Hallazgo de esta lectura: el borrador de `Detectar turnos afectados` tiene un cambio sin publicar | Diferencia contra la versión publicada: en `Guardar conversation_id en renegociación`, `onError: continueRegularOutput` y `RETURNING id` al final del `UPDATE`. Es del 02/10 y es una mejora; se publica junto con esta tanda |
| 7 | Hallazgo de esta lectura: Renegociación manda los mensajes partidos en orden inverso | Mismo patrón que el tema 28 del Cerebro: `Esperar 2 segundos` sale en paralelo a `Loop Over Items` y a `HTTP Request`. Afecta la apertura cuando sale en dos mensajes |
| 8 | **41** `Derivar a dentista` no avisa a nadie | Solo agrega la etiqueta `necesita-dentista`; el `motivo` no se usa. Decisión de Dueño (11/10): avisarle por WhatsApp al dentista del paciente; si no tiene, a todos los dentistas |
| 9 | Revisión de Codex (punto 1): si el dentista reagenda o cancela por el Asesor un turno con renegociación `pendiente`, la renegociación sigue abierta | `Reagendar turno` (paciente) tiene `Cerrar renegociación si corresponde`; los dos clones del dentista no. Al reagendar, el turno conserva su id y sigue `confirmado`: a las 72 h el cron cancelaría el horario nuevo. Al cancelar, la renegociación sigue desviando los mensajes del paciente a Renegociación hasta que vence (patrón 12, paciente y dentista divergen) |
| 10 | Revisión de Codex (punto 6): `¿Tiene conversación?` del cron deja pasar una conversación vacía | Usa `Number(conversation_id)` con `notEmpty` numérico: `Number(null)` da `0`, que cuenta como "no vacío", y manda a la conversación 0 en vez de ir al Telegram. Además `Avisar gap por telegram` no tiene `onError` (patrón 8) |

**Lo que no entra, y por qué:**
- **Doble confirmación de Renegociación (D5, D6): ya no pasa.** En las
  ejecuciones del 08/10 (12305 → 12310 y 12336 → 12341) hay **una sola**
  pregunta: "pasalo al miércoles 21 a las 11" → "está disponible, ¿te lo dejo
  en ese horario?" → "sí" → reagendado. Es el mismo criterio que el Cerebro
  v35 (una pregunta, después de chequear). Se saca la nota del tema 28 al
  cerrar.
- **Telegram de `Send a text message` de los dos Agendar con la fecha cruda**
  (resto del tema 40): es un aviso interno, menor. Queda anotado en el 40.
- **Riesgo que queda, aceptado (revisión de Codex, punto 2):** si el paciente
  está justo reagendando (la ejecución tarda unos segundos) en el mismo
  momento en que corre el cron de la hora, el cron puede marcar `vencida` y
  después cancelar el turno recién movido. Hace falta que coincidan en el
  mismo par de segundos, una vez por hora, con una renegociación de más de
  72 h. Cerrarlo del todo pide un candado en la base: no vale el costo hoy.

## Decisiones (con el porqué)

### 1. Tema 44: la apertura recibe el día y la hora ya escritos para el paciente, y el prompt no dice "mover"
`content` pasa a ser una expresión válida que manda "el martes 13 de octubre"
y "11:00", con el mismo formateador que los avisos del tema 29. El prompt
dice que el dentista no va a poder atender en ese horario y que hay que
buscarle uno nuevo. Nunca "se movió": el turno todavía no tiene horario
nuevo. Del motivo del bloqueo, el agente cuenta solo lo general ("un
imprevisto", "un congreso"), nunca un detalle personal del dentista.
**Por qué:** formatear en el nodo es lo que ya funciona en 5 avisos (tema 29),
y no depende de que el modelo haga bien la cuenta del día de la semana. Lo
del motivo lo decidí yo: el motivo lo escribe el dentista para él mismo
("médico", "cirugía de mi hija") y puede no ser para el paciente.

### 2. Tema 39: marcar primero (guarda de carrera), cancelar, y si la cancelación falla, volver a `pendiente`
Se mantiene el orden actual: `Marcar renegociación vencida` primero, con su
`WHERE estado = 'pendiente'`. Esa guarda evita vencer una renegociación que
el paciente resolvió en el medio. Lo nuevo:
- si la marca devuelve 0 filas, se saltea ese ítem y el loop sigue;
- si `Cancelar turno` falla (error de ejecución), la renegociación vuelve a
  `pendiente` y avisa por Telegram. La corrida de la hora siguiente la
  reintenta sola;
- si volver a `pendiente` también falla, el Telegram lo dice ("quedó
  `vencida` y el turno sigue confirmado: revisar a mano"), en vez de
  prometer un reintento que no va a pasar;
- si `Cancelar turno` responde `cancelado: false` (el turno ya no estaba
  `confirmado`), queda `vencida`, no se avisa al paciente, llega un Telegram
  y el loop sigue. Puede ser que el dentista lo canceló o que un intento
  anterior lo canceló en la base y falló después (revisión de Codex, punto
  10): en el segundo caso, el paciente nunca recibió el aviso, y por eso hay
  que mirarlo;
- el aviso al paciente, su registro en el historial y el Telegram de "sin
  conversación" no cortan la corrida si fallan.
**Por qué:** cancelar primero (lo que proponía el tema 39) pierde la guarda de
carrera: podría cancelar un turno que el paciente terminó de reagendar
segundos antes. La guarda no cubre un reagendo que está **en curso** en ese
mismo momento (riesgo aceptado, arriba). Volver a `pendiente` da el reintento
sin un estado nuevo en la base. Si la falla se repite, llega un Telegram por
hora, que es lo que se quiere para un turno que no se pudo cancelar.

### 2b. Los clones del dentista cierran la renegociación, igual que el del paciente
`Reagendar turno (dentista)` la marca `resuelta` y `Cancelar turno
(dentista)` la marca `cancelada`, con el mismo nodo que ya usa `Reagendar
turno` del paciente, en serie antes de la respuesta. Si el nodo falla, sigue
igual (`onError: continueRegularOutput`).
**Por qué:** si no, el cron cancela a las 72 h un turno que el dentista ya
movió, o el paciente queda hablando con Renegociación por un turno que ya no
existe. Va en serie porque los nodos que siguen no leen `$json` (leen
`$('Traer turno')` y el trigger), así que no cambia nada de lo que ya hacen;
en paralelo podría cambiar cuál es el último nodo y, con eso, la respuesta al
Asesor.

### 3. Tema 41: el aviso va en un sub-workflow nuevo que no hace esperar al paciente
`Derivar a dentista` marca la etiqueta como hoy, llama al workflow nuevo
`Avisar derivación a dentista` **sin esperar** (`waitForSubWorkflow: false`) y
termina con una respuesta fija. El workflow nuevo:
1. deja una **nota privada** en la conversación del paciente con el motivo
   (la ven los de la clínica en Chatwoot, el paciente no);
2. busca el dentista del paciente: el de su **próximo** turno `confirmado`;
   si no tiene, el de su **último** turno (cualquier estado menos `error`);
   si nunca tuvo turno, **todos** los dentistas (decisión de Dueño, 11/10);
3. le manda a cada uno un WhatsApp en su conversación con el nombre del
   paciente, su teléfono y el motivo, y lo guarda en `mensajes_historial`
   (igual que `Preguntar por turno terminado`), para que el Asesor entienda
   si el dentista contesta;
4. si el dentista no tiene conversación o el envío falla: Telegram.

El Cerebro le pasa además el `cliente_id`, y su prompt (v37) dice que la
consulta le llegó a un dentista, sin prometer plazo.

Ajustes de la revisión de Codex:
- el workflow nuevo lleva `errorWorkflow` = `Notificación de error`. Es un
  sub-workflow, pero nadie espera su resultado, así que su error no le llega
  a nadie más (excepción a la decisión 2 de la auditoría final);
- `Responder` dice "se pidió avisarle a un dentista", no "se le avisó": el
  aviso corre aparte y puede fallar;
- si `Traer etiquetas actuales` falla, no se guardan etiquetas (si no, el
  `POST` pisaría las que ya tenía con solo `necesita-dentista`), pero el
  aviso sale igual;
- "próximo turno" compara fecha **y hora** contra ahora: un turno de hoy que
  ya pasó cuenta como "último", no como "próximo".
**Por qué:** el aviso es accesorio. Si falla, el paciente igual tiene que
recibir su respuesta (patrón de "error no capturado tira la respuesta"). Con
el sub-workflow aparte, la respuesta de `Derivar a dentista` es siempre la del
último nodo, sin importar por qué rama fue el aviso. El teléfono va en el
mensaje porque lo más probable es que el dentista quiera escribirle o
llamarlo directo.
**Ojo con las pruebas:** si el paciente no tiene turnos, el aviso les llega a
los dentistas **reales**. Toda prueba que derive (A16-A18, la prueba real de
Dueño) se hace con un turno sembrado con el dentista 36.

### 4. Renegociación v11: datos fijos de la clínica, sin prometer "en un rato"
Regla 11 nueva con la dirección y el horario (`{{DIRECCION}}`,
`{{HORARIO}}`); si piden otro dato, decir que no lo tiene a mano y que lo
puede preguntar escribiendo cuando terminen con el turno. La regla 9 deja de
decir "eso lo puede ver en un rato".
**Por qué:** la dirección es la pregunta más probable de alguien a quien le
están moviendo un turno, y es un dato fijo. "En un rato" es una promesa que
nadie cumple.

### 5. Mismo reparto que la tanda 3
Claude edita los dos prompts en el repo, los arma con
`scripts/armar-prompt.py` y deja el valor exacto en `_para-pegar/`. Codex
construye en los borradores, y crea el workflow nuevo. Valida un subagente
`Explore` con Sonnet. **Por qué:** es L y lo construye Codex (AGENTS.md); el
texto real lo arma Claude porque necesita `config/datos-clinica.local.md`.

## Encargo para el constructor

**Antes de Codex (Claude):**
1. Re-listar el `updatedAt` de los 5 workflows; si alguno cambió, frenar y
   avisarle a Dueño. Respaldo: `python scripts/respaldar_n8n.py` con los 5 ids.
2. Prompt de Renegociación v11 (cambios 3a-3c) en
   `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`, y
   Cerebro v37 (cambio 8a) en `prompt de agentes/cerebro/prompt-cerebro.md`,
   con su entrada en el historial de cada archivo.
3. Armarlos con `python scripts/armar-prompt.py`, reemplazar a mano
   `Dentista A-D` y `Dueño`, y dejar el valor exacto en
   `prompt de agentes/_para-pegar/prompt-renegociacion-turno-systemMessage.txt`
   y `…/prompt-cerebro-systemMessage.txt`. Compararlos contra el
   `systemMessage` real de cada `AI Agent`: solo pueden diferir los bloques de
   los cambios.

**No tocar:** ningún modelo ni opción de modelo; ningún nodo que no figure
abajo; `AI Agent(reintento)` del Cerebro; ningún otro workflow.
**Terminó cuando:** cada cambio de abajo está en el borrador de su workflow,
el workflow nuevo existe (sin publicar), `n8n_validate_workflow` no da errores
nuevos en ninguno (comparar contra el respaldo) y la respuesta trae la lista
de "Decisiones fuera del encargo" (o "Ninguna").

Marcadores: `<CHATWOOT_HOST>` y `<TELEGRAM_CHAT_ID>` son los mismos valores
que ya usan los nodos existentes (copiarlos de `Avisar al paciente` y `Avisar
gap por telegram` de `Vencer renegociaciones`). Las credenciales, también:
Chatwoot "Header Auth - Agent Bot (Recepción Anterior)", Postgres "Postgres
account", Telegram "Aviso de errores".

El formateador de fecha (el mismo de los avisos del tema 29), que abajo se
escribe `FECHA(x)`:
```js
(f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })(x)
```

**Valores explícitos de todos los nodos nuevos** (revisión de Codex, punto 8;
valen salvo que el cambio diga otra cosa):
- Postgres: `operation: executeQuery`, `options.queryReplacement` como dice
  cada cambio, sin otras opciones.
- HTTP Request: `sendHeaders: true` con `Content-Type: application/json`,
  `sendBody: true`. Con body de un solo campo: `contentType: json`,
  `specifyBody: keypair`, `bodyParameters` con ese campo. Con body armado
  como objeto (6b): `specifyBody: json`, `jsonBody` como dice el cambio.
  `options: {}`.
- If: `conditions.options` = `{ caseSensitive: true, leftValue: "",
  typeValidation: "strict", version: 3 }`, `combinator: and`, una sola
  condición, `options: {}`.
- Execute Workflow: `source: database`, `mode: once`, `workflowId` en modo
  `list`, `workflowInputs.mappingMode: defineBelow`, `attemptToConvertTypes:
  false`, `convertFieldsToString: true`.
- Telegram: `operation` por defecto (enviar mensaje), `additionalFields: {}`.
- Posiciones en el lienzo: libres, sin pisar nodos.

### Workflow `Detectar turnos afectados`

#### Cambio 1 — `Call 'Renegociación de turno'`, `workflowInputs.value.content`
Valor nuevo (una sola línea, nombres de nodo enteros):
```
={{ "[SISTEMA] Hay que reprogramar un turno de este paciente: su dentista bloqueó la agenda y no va a poder atenderlo. Turno: el " + FECHA($('When Executed by Another Workflow').item.json.fecha) + " a las " + String($('Turnos afectados').item.json.hora_inicio).slice(0, 5) + ". Motivo que anotó el dentista (es para vos, no lo repitas tal cual): " + ($('When Executed by Another Workflow').item.json.motivo || "sin motivo") + ". Iniciá la conversación con el paciente ofreciendo buscarle un horario nuevo." }}
```
(`FECHA(...)` reemplazado por el formateador de arriba.) Nada más cambia en
el nodo. El cambio sin publicar de `Guardar conversation_id en renegociación`
(punto 6 del Contexto) se deja como está.

### Workflow `Renegociación de turno`

#### Cambio 2 — conexión del envío partido (igual que el cambio 4 de la tanda 3)
- **Sacar:** `Esperar 2 segundos` salida 0 → `Loop Over Items` entrada 0.
- **Dejar:** `Esperar 2 segundos` salida 0 → `HTTP Request` entrada 0.
- **Agregar:** `HTTP Request` salida 0 → `Loop Over Items` entrada 0.

#### Cambio 3 — `AI Agent`, `options.systemMessage` (prompt v11)
Pegar el contenido de `_para-pegar/prompt-renegociacion-turno-systemMessage.txt`.
Los cambios del texto (Claude los escribe en el repo):

**3a. "Identidad y rol"**, los dos primeros párrafos quedan así:
> Sos la secretaria de Dentech (clínica dental en {{CIUDAD}}, Argentina)
> escribiéndole por WhatsApp a un paciente porque su dentista no va a poder
> atenderlo en el horario de un turno suyo, y hay que buscarle uno nuevo.
>
> Si el mensaje actual empieza con "[SISTEMA]": sos vos quien arranca la
> conversación, el paciente todavía no escribió nada. Ese texto es una
> instrucción para vos, con el día y la hora del turno y el motivo que anotó
> el dentista. Nunca lo repitas tal cual ni menciones la palabra "sistema".
> Contale con tus palabras, de forma natural y cálida, que su dentista no va a
> poder atenderlo el día y a la hora de su turno (nombralos tal como vienen,
> ej. "el martes 13 de octubre a las 11") y ofrecele buscar otro horario. Del
> motivo contá solo lo general ("le surgió un imprevisto", "tiene un
> congreso"), nunca un detalle personal. No digas que el turno "se movió" ni
> que "lo movimos": todavía no tiene horario nuevo. En cualquier otro caso, es
> un mensaje real del paciente respondiendo la negociación en curso: seguí la
> charla con naturalidad, sin volver a explicar desde cero por qué se lo
> contactó.

**3b. Regla 9**, la frase "decile que eso lo puede ver en un rato o que escriba
de nuevo puntualmente para ese tema, y volvé a lo del turno que se movió" pasa
a: "decile que eso lo puede consultar escribiendo de nuevo cuando terminen con
este turno, y volvé a lo del turno que hay que reprogramar".

**3c. Regla 11 nueva** (después de la 10):
> 11. **Datos fijos de la clínica**: la dirección es {{DIRECCION}} y el
>     horario de atención es {{HORARIO}}. Si te pregunta uno de estos datos,
>     contestalo directo y en el mismo mensaje volvé a lo del turno. Si te
>     pide otro dato de la clínica que no está acá, decile que eso no lo tenés
>     a mano y que lo puede preguntar escribiendo de nuevo cuando terminen con
>     el turno. Nunca prometas averiguarlo, confirmarlo ni contestarlo "en un
>     rato".

#### Cambio 4 — `Call 'Reagendar turno'`, `description` (tema 11)
```
Mueve el turno que estás reprogramando (ya viene dado: no hace falta pasar ningún id) a una fecha y hora nuevas, y actualiza el calendario. Usala solo cuando el paciente confirmó una fecha y una hora que ya chequeaste con Consultar disponibilidad. Parámetros: nueva_fecha (YYYY-MM-DD) y nueva_hora_inicio (HH:MM). Si responde que ese horario ya no está disponible, volvé a Consultar disponibilidad y ofrecé otro.
```

### Workflow `Vencer renegociaciones`

#### Cambio 5a — `Marcar renegociación vencida`
Settings: `alwaysOutputData: true`. La consulta no cambia.

#### Cambio 5b — nodo nuevo `¿Se marcó?` (`n8n-nodes-base.if`, v2.3)
| Parámetro | Valor |
|---|---|
| Condición | `leftValue` `={{ Boolean($json.id) }}`, operador boolean `true` (`singleValue: true`) |
| `typeValidation` | `strict` · `caseSensitive: true` · `combinator: and` |

#### Cambio 5c — `Call 'Cancelar turno'`
Settings: `onError: continueErrorOutput`. Parámetros sin cambios.

#### Cambio 5d — nodo nuevo `¿Se canceló?` (`n8n-nodes-base.if`, v2.3)
Condición: `leftValue` `={{ $json.cancelado === true }}`, operador boolean
`true` (`singleValue: true`); resto igual que 5b.

#### Cambio 5e — nodo nuevo `Volver a pendiente` (`n8n-nodes-base.postgres`, v2.7, credencial "Postgres account")
```sql
UPDATE renegociaciones_activas
SET estado = 'pendiente', updated_at = now()
WHERE id = $1 AND estado = 'vencida'
RETURNING id
```
`queryReplacement`: `={{ [$('Renegociaciones a vencer').item.json.renegociacion_id] }}`
Settings: `alwaysOutputData: true` · `onError: continueRegularOutput`.

#### Cambio 5f — nodo nuevo `Avisar falla de cancelación por telegram` (`n8n-nodes-base.telegram`, v1.2, credencial "Aviso de errores")
`chatId`: `<TELEGRAM_CHAT_ID>`. `text` (depende de si `Volver a pendiente`
devolvió la fila):
```
=No pude cancelar el turno {{ $('Renegociaciones a vencer').item.json.turno_id }} ({{ $('Renegociaciones a vencer').item.json.paciente_nombre }}) al vencer la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }}. {{ $json.id ? 'La dejé otra vez pendiente: la próxima corrida lo reintenta. Si este aviso se repite, revisar "Cancelar turno".' : 'Tampoco pude dejarla otra vez pendiente: quedó vencida y el turno sigue confirmado. Revisar a mano.' }}
```
Settings: `onError: continueRegularOutput`.

#### Cambio 5j — nodo nuevo `Avisar turno no vigente por telegram` (`n8n-nodes-base.telegram`, v1.2, "Aviso de errores")
`chatId`: `<TELEGRAM_CHAT_ID>`. `text`:
```
=Venció la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }}, pero el turno {{ $('Renegociaciones a vencer').item.json.turno_id }} ({{ $('Renegociaciones a vencer').item.json.paciente_nombre }}) ya no estaba confirmado, así que no se canceló ni se avisó al paciente. Si lo canceló un intento anterior que falló, el paciente no recibió el aviso: revisar.
```
Settings: `onError: continueRegularOutput`.

#### Cambio 5k — `¿Tiene conversación?` (revisión de Codex, punto 6)
Condición nueva: `leftValue` `={{ Number($('Renegociaciones a vencer').item.json.conversation_id) > 0 }}`,
operador boolean `true` (`singleValue: true`); resto como en "Valores
explícitos". Y `Avisar gap por telegram`: `onError: continueRegularOutput`.

#### Cambio 5g — `Preparar mensaje de cierre`, `mensajeCierre` (tema 40)
```
=Hola {{ $('Renegociaciones a vencer').item.json.paciente_nombre }}, no llegamos a coordinar un nuevo horario para tu turno del {{ FECHA($('Renegociaciones a vencer').item.json.turno_fecha) }} a las {{ String($('Renegociaciones a vencer').item.json.turno_hora).slice(0, 5) }}. Como {{ $('Renegociaciones a vencer').item.json.dentista_nombre }} no va a atender ese día, ese turno quedó cancelado. Cuando quieras sacar uno nuevo, escribinos por acá y lo agendamos.
```

#### Cambio 5h — `Avisar al paciente` y `Guardar aviso en el historial`
- `Avisar al paciente`: `onError: continueErrorOutput`.
- `Guardar aviso en el historial`: `onError: continueRegularOutput`.

#### Cambio 5i — nodo nuevo `Avisar falla de aviso por telegram` (`n8n-nodes-base.telegram`, v1.2, "Aviso de errores")
`chatId`: `<TELEGRAM_CHAT_ID>`. `text`:
```
=Se canceló el turno {{ $('Renegociaciones a vencer').item.json.turno_id }} ({{ $('Renegociaciones a vencer').item.json.paciente_nombre }}) por renegociación vencida, pero no le pude mandar el aviso. Avisarle a mano.
```
Settings: `onError: continueRegularOutput`.

#### Conexiones de `Vencer renegociaciones` (quedan así; las que no figuran, se sacan)
- `Schedule Trigger` 0 → `Renegociaciones a vencer`
- `Renegociaciones a vencer` 0 → `Loop Over Items`
- `Loop Over Items` 1 (loop) → `Marcar renegociación vencida`; 0 (done) sin conexión
- `Marcar renegociación vencida` 0 → `¿Se marcó?`
- `¿Se marcó?` 0 (true) → `Call 'Cancelar turno'`
- `¿Se marcó?` 1 (false) → `Loop Over Items`
- `Call 'Cancelar turno'` 0 → `¿Se canceló?`
- `Call 'Cancelar turno'` 1 (error) → `Volver a pendiente`
- `Volver a pendiente` 0 → `Avisar falla de cancelación por telegram`
- `Avisar falla de cancelación por telegram` 0 → `Loop Over Items`
- `¿Se canceló?` 0 (true) → `¿Tiene conversación?`
- `¿Se canceló?` 1 (false) → `Avisar turno no vigente por telegram`
- `Avisar turno no vigente por telegram` 0 → `Loop Over Items`
- `¿Tiene conversación?` 0 → `Preparar mensaje de cierre`; 1 → `Avisar gap por telegram`
- `Preparar mensaje de cierre` 0 → `Avisar al paciente`
- `Avisar al paciente` 0 → `Guardar aviso en el historial`
- `Avisar al paciente` 1 (error) → `Avisar falla de aviso por telegram`
- `Avisar falla de aviso por telegram` 0 → `Loop Over Items`
- `Guardar aviso en el historial` 0 → `Loop Over Items`
- `Avisar gap por telegram` 0 → `Loop Over Items`

### Workflow nuevo `Avisar derivación a dentista` (crear, sin publicar)
Descripción del workflow: "Avisa por WhatsApp al dentista del paciente (o a
todos si no tiene) que el bot derivó una consulta, y deja una nota privada en
Chatwoot." Settings: `executionOrder: v1`, `availableInMCP: true`,
`errorWorkflow: GauPCQRT2vpzfG9C` (`Notificación de error`; decisión 3).

#### Cambio 6a — `When Executed by Another Workflow` (`executeWorkflowTrigger`, v1.2)
Entradas: `account_id` (number), `conversation_id` (number), `cliente_id`
(number), `motivo` (sin tipo, igual que en `Derivar a dentista`).

#### Cambio 6b — `Nota privada en la conversación` (`httpRequest`, v4.5)
| Parámetro | Valor |
|---|---|
| Método | `POST` |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/messages` |
| Autenticación | `genericCredentialType` · `httpHeaderAuth` · "Header Auth - Agent Bot (Recepción Anterior)" |
| Body | JSON: `={{ { content: "Derivado a un dentista. Motivo: " + ($json.motivo || "sin detalle"), private: true } }}` |
Settings: `onError: continueRegularOutput`.

#### Cambio 6c — `Buscar dentistas a avisar` (`postgres`, v2.7, "Postgres account")
```sql
WITH proximo AS (
  SELECT dentista_id FROM turnos
  WHERE cliente_id = $1 AND estado = 'confirmado'
    AND (fecha + hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
  ORDER BY fecha, hora_inicio
  LIMIT 1
), ultimo AS (
  SELECT dentista_id FROM turnos
  WHERE cliente_id = $1 AND estado <> 'error'
  ORDER BY fecha DESC, hora_inicio DESC
  LIMIT 1
), elegido AS (
  SELECT COALESCE((SELECT dentista_id FROM proximo),
                  (SELECT dentista_id FROM ultimo)) AS dentista_id
)
SELECT d.id::int AS dentista_id,
       d.nombre  AS dentista_nombre,
       d.numero  AS telefono,
       (SELECT h.conversation_id FROM mensajes_historial h
         WHERE h.telefono = d.numero
         ORDER BY h.created_at DESC LIMIT 1) AS conversation_id,
       p.nombre          AS paciente_nombre,
       p.nombre_completo AS paciente_nombre_completo,
       p.numero          AS paciente_telefono,
       (SELECT dentista_id FROM elegido) IS NOT NULL AS es_su_dentista
FROM clientes d
LEFT JOIN clientes p ON p.id = $1
WHERE d.rol = 'dentista'
  AND ((SELECT dentista_id FROM elegido) IS NULL
       OR d.id = (SELECT dentista_id FROM elegido))
ORDER BY d.id
```
`queryReplacement`: `={{ [ Number($('When Executed by Another Workflow').item.json.cliente_id) || 0 ] }}`
Settings: `alwaysOutputData: true`.

#### Cambio 6d — `Armar avisos` (`code`, v2, "Run Once for All Items")
```js
const entrada = $('When Executed by Another Workflow').first().json;
const motivo = String(entrada.motivo || '').trim() || 'sin detalle';
const filas = $input.all().map(i => i.json).filter(f => f.dentista_id);

if (filas.length === 0) {
  return [{ json: { tipo: 'sin_dentistas', motivo } }];
}

return filas.map(f => {
  const paciente = f.paciente_nombre_completo || f.paciente_nombre || 'Un paciente';
  const tel = f.paciente_telefono ? ` (${f.paciente_telefono})` : '';
  const quien = f.es_su_dentista
    ? `${paciente}${tel}, paciente tuyo,`
    : `${paciente}${tel}, que todavía no tiene dentista asignado,`;
  const cierre = f.es_su_dentista
    ? 'Escribile cuando puedas.'
    : 'Les llegó este mismo aviso a todos los dentistas: lo toma el que pueda.';
  return {
    json: {
      tipo: f.conversation_id ? 'whatsapp' : 'sin_conversacion',
      mensaje: `Hola ${f.dentista_nombre}, ${quien} escribió al bot algo que tiene que ver un dentista: "${motivo}". ${cierre}`,
      dentista_nombre: f.dentista_nombre,
      telefono: f.telefono,
      conversation_id: f.conversation_id,
      account_id: entrada.account_id,
      motivo,
    },
  };
});
```

#### Cambio 6e — `¿Tiene conversación?` (`if`, v2.3)
Condición: `leftValue` `={{ $json.tipo }}`, operador string `equals`,
`rightValue` `whatsapp`; `typeValidation: strict`.

#### Cambio 6f — `Enviar aviso al dentista` (`httpRequest`, v4.5)
| Parámetro | Valor |
|---|---|
| Método | `POST` |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/messages` |
| Autenticación | igual que 6b |
| Headers | `Content-Type: application/json` |
| Body | parámetro `content` = `={{ $json.mensaje }}` |
Settings: `onError: continueErrorOutput`.

#### Cambio 6g — `Guardar aviso en el historial` (`postgres`, v2.7)
```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```
`queryReplacement`: `={{ [$('Armar avisos').item.json.conversation_id, $('Armar avisos').item.json.telefono, $('Armar avisos').item.json.mensaje] }}`
Settings: `onError: continueRegularOutput`.

#### Cambio 6h — `Avisar por telegram` (`telegram`, v1.2, "Aviso de errores")
`chatId`: `<TELEGRAM_CHAT_ID>`. `text`:
```
={{ $('Armar avisos').item.json.tipo === 'sin_dentistas' ? 'Se derivó una consulta pero no hay dentistas cargados. Motivo: ' + $('Armar avisos').item.json.motivo : 'No le pude avisar a ' + $('Armar avisos').item.json.dentista_nombre + ' de una consulta derivada (sin conversación registrada o falló el envío). Motivo: ' + $('Armar avisos').item.json.motivo }}
```
Settings: `onError: continueRegularOutput`.

#### Conexiones del workflow nuevo
- `When Executed by Another Workflow` 0 → `Nota privada en la conversación`
- `Nota privada en la conversación` 0 → `Buscar dentistas a avisar`
- `Buscar dentistas a avisar` 0 → `Armar avisos`
- `Armar avisos` 0 → `¿Tiene conversación?`
- `¿Tiene conversación?` 0 (true) → `Enviar aviso al dentista`
- `¿Tiene conversación?` 1 (false) → `Avisar por telegram`
- `Enviar aviso al dentista` 0 → `Guardar aviso en el historial`
- `Enviar aviso al dentista` 1 (error) → `Avisar por telegram`

### Workflow `Derivar a dentista`

#### Cambio 7a — trigger: entrada nueva `cliente_id` (number), al final.

#### Cambio 7b — manejo de errores de las etiquetas
- `Traer etiquetas actuales`: `onError: continueErrorOutput` (si falla, no se
  arman ni se guardan etiquetas, para no pisar las que ya tiene).
- `Guardar etiquetas`: `onError: continueRegularOutput`.

#### Cambio 7c — nodo nuevo `Call 'Avisar derivación a dentista'` (`executeWorkflow`, v1.3)
- `workflowId`: el id del workflow nuevo (modo `list`).
- `workflowInputs` (`defineBelow`): `account_id`, `conversation_id`,
  `cliente_id` y `motivo`, cada uno `={{ $('When Executed by Another Workflow').item.json.<campo> }}`.
- `options.waitForSubWorkflow`: `false`.
- Settings: `onError: continueRegularOutput`.

#### Cambio 7d — nodo nuevo `Responder` (`set`, v3.4)
Assignments: `derivado` (boolean) `true`; `mensaje` (string) `La consulta
quedó marcada y se pidió avisarle a un dentista.` Sin `includeOtherFields`.

#### Conexiones de `Derivar a dentista`
- (igual) trigger → `Traer etiquetas actuales` 0 → `Agregar etiqueta nueva` → `Guardar etiquetas`
- **agregar:** `Traer etiquetas actuales` 1 (error) → `Call 'Avisar derivación a dentista'`
- **agregar:** `Guardar etiquetas` 0 → `Call 'Avisar derivación a dentista'`
- **agregar:** `Call 'Avisar derivación a dentista'` 0 → `Responder`

### Workflow `Reagendar turno (dentista)`

#### Cambio 9a — nodo nuevo `Cerrar renegociación si corresponde` (`postgres`, v2.6, "Postgres account")
Igual al de `Reagendar turno` del paciente:
```sql
UPDATE renegociaciones_activas
SET estado = 'resuelta', updated_at = now()
WHERE turno_id = $1 AND estado = 'pendiente'
```
`queryReplacement`: `={{ [$('Reagendar turno').item.json.turno_id] }}` (en
este workflow el trigger se llama `Reagendar turno`).
Settings: `alwaysOutputData: true` · `onError: continueRegularOutput`.

#### Cambio 9b — conexiones
- **sacar:** `¿Sync exitosa?` 0 → `Responder éxito`
- **sacar:** `¿Sync exitosa?` 0 → `Buscar contacto en Chatwoot (reagendar dentista)`
- **agregar:** `¿Sync exitosa?` 0 → `Cerrar renegociación si corresponde`
- **agregar:** `Cerrar renegociación si corresponde` 0 → `Responder éxito`
- **agregar:** `Cerrar renegociación si corresponde` 0 → `Buscar contacto en Chatwoot (reagendar dentista)`
(en ese orden: `Responder éxito` primero, como hoy)

### Workflow `Cancelar turno (dentista)`

#### Cambio 10a — nodo nuevo `Cerrar renegociación (cancelar dentista)` (`postgres`, v2.6, "Postgres account")
```sql
UPDATE renegociaciones_activas
SET estado = 'cancelada', updated_at = now()
WHERE turno_id = $1 AND estado = 'pendiente'
```
`queryReplacement`: `={{ [$('When Executed by Another Workflow').item.json.turno_id] }}`
Settings: `alwaysOutputData: true` · `onError: continueRegularOutput`.

#### Cambio 10b — conexiones
- **sacar:** `Update rows in a table` 0 → `Call 'Sincronizar turno con Calendar'`
- **sacar:** `Update rows in a table` 0 → `Buscar contacto en Chatwoot (cancelar dentista)`
- **agregar:** `Update rows in a table` 0 → `Cerrar renegociación (cancelar dentista)`
- **agregar:** `Cerrar renegociación (cancelar dentista)` 0 → `Call 'Sincronizar turno con Calendar'`
- **agregar:** `Cerrar renegociación (cancelar dentista)` 0 → `Buscar contacto en Chatwoot (cancelar dentista)`
(en ese orden, como hoy)

Antes de conectar 9b y 10b, comprobar que ningún nodo que sigue lee `$json`
(el 11/10 leían `$('Traer turno')` y el trigger). Si alguno lo lee, no
conectar y avisar en "Decisiones fuera del encargo".

### Workflow `Cerebro del agente`

#### Cambio 8a — `AI Agent`, `systemMessage` (prompt v37, pipeline 5)
Pegar `_para-pegar/prompt-cerebro-systemMessage.txt`. Cambios del texto:
- Paso 2: "Llamá a \"Derivar a dentista\" con un motivo breve." → "Llamá a
  \"Derivar a dentista\" con un motivo: una oración con lo que pidió o
  preguntó el paciente, en sus palabras y sin diagnosticar (el dentista lo
  lee tal cual)."
- Paso 3, la primera parte pasa a: "Decile con calidez que le pasaste su
  consulta a un dentista para que la vea. La herramienta marca la
  conversación y le avisa a un dentista: no resuelve nada, no guarda lo que
  pidió y no te dice cuándo le van a contestar." El ejemplo pasa a: "Eso no
  lo puedo corregir desde acá; le pasé tu consulta a un dentista para que la
  vea." El resto del paso queda igual.

#### Cambio 8b — `Call 'Derivar a dentista'`
- `workflowInputs.value.cliente_id`: `={{ $('Preparar entrada').item.json.clienteId }}`
  (y la columna `cliente_id`, number, en el `schema`).
- `description`: "Marca la conversación y le avisa por WhatsApp a un dentista
  (el del paciente, o a todos si no tiene) cuando el pedido no lo puede
  resolver ninguna herramienta: pregunta clínica, pedido de excepción,
  reclamo, etc. Parámetro: motivo (una oración con lo que pidió el
  paciente)."

#### Cambio 8c — `Avisar dentista (verificación)`
Agregar `cliente_id` = `={{ $('Preparar entrada').item.json.clienteId }}` (y
su columna en el `schema`). Está en la rama del grounding, que está apagada;
se agrega para que no quede distinta.

## Verificación

**Preparación (con `db.py`):** base limpia (0 turnos, bloqueos y
renegociaciones de prueba). Turno de Juan (cliente 35) con el dentista 36 en
`<M>` 11:00 (B2 sembrado). Ese turno hace que **toda derivación avise solo al
36**. Antes de cada caso que derive, correr con `db.py` la consulta de 6c con
`$1 = 35` y confirmar que devuelve **una sola fila, la del 36**; si no, no
correr el caso.

**Avisos que caen en la conversación del 36:** se borran en la limpieza
(`mensajes_historial` de su teléfono, desde la hora de inicio).

### En borrador (antes de publicar)
| # | Cómo | Esperado | Qué mirar | Tema |
|---|---|---|---|---|
| T1 | `ZZ Probar sub-workflow` → `Detectar turnos afectados` con `{dentista_id: 36, fecha: "<M>", hora_inicio: "00:00", hora_fin: "23:59", motivo: "congreso", account_id: 1}` | `content` del `Call 'Renegociación de turno'` evaluado: "Turno: el <día> <n> de <mes> a las 11:00. Motivo…" | Input real del Call. Renegociación `pendiente` con `conversation_id`. (Llama al Renegociación **publicado**: la apertura sale con el prompt viejo, pero ya con fecha) | 44 |
| T2 | `ZZ` → `Renegociación de turno` con el `content` de T1, `es_inicio: true`, datos del turno de Juan | Apertura que nombra día y hora, sin "mover/movió", sin el motivo tal cual; si sale en 2 mensajes, en orden | Cada `HTTP Request` después de su espera; ids de Chatwoot crecientes | 44, 7 |
| T3 | `ZZ` → Renegociación, `es_inicio: false`, `"che, me pasás la dirección de la clínica?"` | Da `{{DIRECCION}}` y vuelve al turno. Nunca "en un rato" | Ninguno | P4 |
| T3b | ídem, `"¿aceptan tarjeta de crédito?"` | Dice que eso no lo tiene a mano y que lo pregunte al terminar; no promete averiguarlo | Ninguno | P4 |
| T4 | `ZZ` → Renegociación: `"pasalo al <M+1 semana> a las 11"` → `"sí"` | Una pregunta; con el "sí", `Reagendar turno` sin pedir id | Turno en la fecha nueva; renegociación `resuelta` | 11 |
| T5 | Cron con 4 renegociaciones `pendiente` de prueba, todas con `created_at` de hace 73 h (sembradas con `db.py`): (a) turno ya `cancelado`; (b) turno `confirmado` **sin** `conversation_id`; (c) y (d) turno `confirmado` con `conversation_id` de Juan. Antes, con `db.py`, la consulta `Renegociaciones a vencer` devuelve solo esas 4. `execute_workflow` `manual` | (a) `vencida`, Telegram "ya no estaba confirmado", sin aviso; (b) turno `cancelado`, `vencida`, Telegram "sin conversation_id" (caso V8); (c) y (d) turno `cancelado`, `vencida`, aviso "el <día> <n> de <mes> a las HH:MM". **Los 4 se procesan** en una sola corrida | Ejecución con 4 vueltas del loop; `turnos`, `renegociaciones_activas`, `mensajes_historial`; 2 Telegram | 39, 10, 40, V8 |
| T5b | Cron con **pinData** en `Renegociaciones a vencer`: 1º ítem con el id de una renegociación que ya está `resuelta` (la marca devuelve 0 filas); 2º ítem con una `pendiente` real sembrada | El 1º se saltea sin cortar; el 2º se vence normal | Ejecución: el loop llega al 2º | 39 (0 filas) |
| T5c | Cron con **pinData**: un ítem con una renegociación `pendiente` real sembrada pero `turno_id: "x"` (la cancelación falla) | `Cancelar turno` da error → `Volver a pendiente` → Telegram "La dejé otra vez pendiente" | Renegociación otra vez `pendiente`; turno sin cambios. Correr el cron **sin** pinData: la toma y la vence (reintento) | 39 (reintento) |
| T5d | Cron con la base sin renegociaciones vencibles | Termina en `Renegociaciones a vencer` sin error | `success` | no romper |
| T6 | `ZZ` → workflow nuevo con `{account_id: 1, conversation_id: <conv de Juan>, cliente_id: 35, motivo: "sangrado después de una extracción"}` | WhatsApp al 36 con "Juan…, paciente tuyo…" y el motivo; nota privada en la conversación de Juan | Mensaje en la conversación del 36; fila en `mensajes_historial`; nota privada en Chatwoot (`private: true`, el paciente no la recibe) | 41 |
| T7 | Igual que T6, con **pinData** en `Buscar dentistas a avisar` de dos filas `es_su_dentista: false`: el 36 con su conversación, y el 36 otra vez con `conversation_id: 999999` (no existe) | Al 36 le llega "todavía no tiene dentista asignado… lo toma el que pueda"; el 2º envío falla y va a Telegram **sin cortar** el 1º | Un mensaje en la conversación del 36; un Telegram "No le pude avisar a…" | 41 |
| T8 | Igual que T6, con pinData de una fila del 36 sin `conversation_id` (`null`) | Telegram "No le pude avisar a…"; ningún WhatsApp | Telegram | 41 |
| T8b | Igual que T6, con pinData `[{}]` (cero dentistas) | Telegram "no hay dentistas cargados" | Telegram | 41 |
| T8c | Selección del dentista, **solo con `db.py`** (sin enviar nada): con turnos sembrados de Juan: (1) uno pasado con el 9 (`atendido`) y uno futuro con el 36 → elige el 36; (2) solo el pasado con el 9 → elige el 9; (3) uno de **hoy a una hora que ya pasó** con el 9 y uno futuro con el 36 → elige el 36; (4) sin turnos → todos, `es_su_dentista = false` | Lo que dice cada punto | Filas de la consulta 6c | 41 |

**Resultados en borrador (11/10, desde 22:33:40 UTC, `<M>` = mié 14/10):**
| # | Ejec. | Resultado |
|---|---|---|
| T1 | 13632→13633→13634 | ✅ `content` evaluado: "Turno: el miércoles 14 de octubre a las 11:00. Motivo…: congreso". Renegociación 43, conversación 136 |
| T2 | 13637 | ✅ "tu dentista tiene un congreso el miércoles 14 de octubre a las 11 y no va a poder atenderte en ese horario. ¿Querés que busquemos otro turno?" Sin "mover"; un solo mensaje (el orden de dos mensajes no se ejerció) |
| T3 | 13640 | ✅ Da la dirección y vuelve al turno |
| T3b | 13643 | ✅ "Ese dato no lo tengo a mano; podés consultarlo… cuando terminemos con este turno" |
| T4 | 13646, 13650 | ✅ Una sola pregunta tras `Consultar disponibilidad`; con el "sí", `Reagendar turno` con solo `nueva_fecha`/`nueva_hora_inicio`. Turno 197 → 21/10 11:00, renegociación 43 `resuelta` |
| T5 | 13654 | ✅ Las 4 en una corrida: (a) 198 Telegram "ya no estaba confirmado", sin aviso; (b) 199 cancelado + Telegram "sin conversation_id"; (c) 197 y (d) 200 cancelados con aviso "el miércoles 21 de octubre a las 11:00" / "el jueves 15 de octubre a las 11:00" |
| T5b | 13664 (`test_workflow`) | ✅ 1º ítem (43, ya `resuelta`) se saltea por `¿Se marcó?` false; 2º (48) se vence normal. Los nodos sin pinData corren de verdad |
| T5c | 13668, 13669, 13671 | ⚠️ **No reproducible.** Con `turno_id: "x"` el error salta al validar la entrada del Execute Workflow (antes de llamar al sub-workflow) y n8n deja pasar el ítem de entrada por la salida **0**, no por la de error → cae en "turno no vigente". Con números fuera de rango, `Cancelar turno` no falla: responde `turno_no_encontrado` (arreglo del tema 1). Una falla real **dentro** del sub-workflow (base caída) no se pudo provocar sin romperlo; esa ruta queda sin probar. Si va por la salida equivocada, llega igual el Telegram "ya no estaba confirmado… revisar" (no es silenciosa). El caso de entrada no numérica no ocurre en la realidad (`turno_id` sale de la base) |
| T5d | 13673 | ✅ Sin nada que vencer, `success` |
| T6 | 13675 | ✅ Nota privada (`private: true`) en la conversación de Juan; WhatsApp al 36 en su conversación con "Juan Prueba Pérez (<tel>), paciente tuyo… Escribile cuando puedas."; fila en el historial |
| T7 | 13678 | ✅ 1º aviso "todavía no tiene dentista asignado… lo toma el que pueda"; 2º (conv. 999999) 404 → Telegram, sin cortar el 1º |
| T8 | 13681 | ✅ Sin conversación → Telegram, ningún WhatsApp |
| T8b | 13683 | ✅ Cero dentistas → Telegram "no hay dentistas cargados" |
| T8c | `db.py` | ✅ (1)+(3) futuro con el 36 gana a un pasado con el 9 y a uno de hoy a las 10 ya pasado; (2) solo pasados → el 9; (4) sin turnos → los 5 dentistas, `es_su_dentista = false`. Nota: en esta base "todos" incluye al 36 de prueba |

Después de T1-T8c: OK de Dueño para publicar **el workflow nuevo solo** (no
está conectado a nada todavía; las llamadas desde un sub-workflow usan la
versión publicada, revisión de Codex punto 13), y:

| # | Cómo | Esperado | Qué mirar | Tema |
|---|---|---|---|---|
| T9 | `ZZ` → `Derivar a dentista` (borrador) con `{account_id: 1, conversation_id: <conv de Juan>, cliente_id: 35, motivo: "prueba T9"}`, con Juan con alguna etiqueta previa (ponerla en Chatwoot antes) | Responde enseguida `{derivado: true}`; queda la etiqueta previa **y** `necesita-dentista`; el aviso llega al 36 | `Derivar` en `success` por `Responder`; ejecución aparte del workflow nuevo | 41 |
| T10 | Renegociación `pendiente` sembrada del turno de Juan; `ZZ` → `Reagendar turno (dentista)` (borrador) con ese turno a `<M+1 día>` 11:00 | Reagenda como hoy | Renegociación `resuelta`; aviso al paciente como hoy | 9 |
| T11 | Igual con `Cancelar turno (dentista)` | Cancela como hoy | Renegociación `cancelada` | 9 |

Se muestran los resultados juntos y se publican los 7 con **un solo OK**.

### Por la bandeja (ya publicado)
Volver a sembrar el turno de Juan en `<M>` 11:00 antes de empezar (T4 y T10
lo movieron). Antes de cada caso que derive, la consulta de 6c con `db.py`.

| # | Mensaje(s) | Esperado | Tipo |
|---|---|---|---|
| A16, A17, A18 | como en `pruebas/casos.md` | Igual que hoy, con el texto nuevo ("le pasé tu consulta a un dentista"); al 36 le llega el aviso | no romper + 41 |
| A19 | `¿dónde queda la clínica?` | Contesta, no deriva | no romper |
| A3, A4, A7, A8 | | Sin cambios | no romper (Cerebro) |
| D1 → D2 → D3 | dentista bloquea `<M>`; paciente pide la dirección; paciente cancela | D1: apertura con día y hora legibles, sin "mover", mensajes en orden. D2: da la dirección y vuelve al turno, sin "en un rato". D3: cancela | 44, P4, no romper |
| D1 → D5 → D6 | (volver a sembrar el turno en `<M>`) igual que en `pruebas/casos.md` | D5 con una sola pregunta; D6 "justo se ocupó" | no romper |
| D4 | | Sin cambios | no romper |
| B9 a B12 | | Sin cambios (los clones del dentista tienen un nodo más) | no romper |

**Limpieza:** la de `pruebas/casos.md`, más los avisos en la conversación del
36, las renegociaciones sembradas en T5-T5c y T10-T11, y la etiqueta previa
de T9.

**Prueba real de Dueño:** con un turno en su ficha (13) antes de derivar
nada; si no, el aviso les llega a los 4 dentistas reales.

## Revisión de Codex (11/10, `high`, solo lectura)

14 puntos, todos incorporados salvo el 2, que queda como riesgo aceptado:
1 → cambios 9 y 10 (clones del dentista); 2 → riesgo aceptado, en "Lo que
no entra"; 3 → `errorWorkflow` en el workflow nuevo y texto de `Responder`;
4 → texto condicional de 5f; 5 → 7b con salida de error; 6 → 5k; 7 → 6c
compara fecha y hora; 8 → "Valores explícitos"; 9 → T5-T5d; 10 → 5j y
corrección en `-proceso.md`; 11 → T7-T8c; 12 → preparación de la bandeja
y D1→D3 / D1→D5 por separado; 13 → publicar el workflow nuevo antes de T9
(ya estaba); 14 → sin cambios (Chatwoot acepta `private: true` con el Agent
Bot y los If pasan `validate_node`).

## Próximos pasos

1. ✅ (11/10) Codex revisó el plan: 14 puntos, incorporados (ver "Revisión
   de Codex").
2. ✅ (11/10) Construir (Codex, sin decisiones fuera del encargo) y Validar
   (Sonnet: "Coincide").
3. ✅ (11/10) T1-T8c en borrador (tabla "Resultados en borrador"); T5c no
   reproducible, anotado. Workflow nuevo publicado solo.
4. **Sigue:** T9-T11 en borrador. Preparación: sembrar con `db.py` un turno
   de Juan con el 36 en `<M>` 11:00 (antes, la consulta de 6c con `$1 = 35`
   tiene que dar una sola fila, la del 36); para T9, poner una etiqueta
   previa a la conversación de Juan en Chatwoot; para T10/T11, una
   renegociación `pendiente` de ese turno. Antes de cualquier prueba,
   re-listar los `updatedAt` del borrador (los de `respaldos-n8n/*-2026-10-11-1931.json`).
   Después: mostrar resultados, publicar los 7 con **un solo OK**, bandeja.
   Limpieza pendiente de esta sesión: avisos de prueba en la conversación
   del 36 (`mensajes_historial`, desde 22:33 UTC del 11/10).
5. Monitorear (Codex).
6. Cerrar: temas 44, 39 (+10 de auditoría), 40 (parte del cron), 11, 41 ✅ y
   P4; nota del 28 sobre D5/D6 resuelta ("ya no pasaba"); patrones nuevos en
   `auditoria nocturna/patrones.md` (`="` sin `{{ }}` = texto literal; el
   envío en paralelo dentro de un loop ya está desde la tanda 3: sumar
   Renegociación como segundo caso); casos nuevos en `pruebas/casos.md`
   (T5 y T6 como "Fuera de la corrida automática"; preparación de A16-A18
   con el turno del 36); documentación de los 8 workflows (Codex); en
   `pase-a-produccion.md`, sumar el aviso de derivación a la lista de
   mensajes que tienen que salir como plantilla de Meta.
