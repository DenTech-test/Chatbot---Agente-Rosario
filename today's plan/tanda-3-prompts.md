> **Tamaño:** M · **Construye:** Codex en n8n; Claude prepara el texto de los prompts · **Valida:** subagente Sonnet · **Etapa actual:** 1 Planificar (revisión de Codex incorporada, 14 hallazgos; falta el OK de Dueño)
> - [ ] 1 Planificar · [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo** (updatedAt al planificar, leído el 2026-10-08; coinciden con `node-list-sistema.md`):
> - `Cerebro del agente` (`5ap95dap1xBGUVTw`, 2026-10-03T04:07:41.441Z) — prompt v34 → v35 + 1 conexión
> - `Asesor dentista` (`ATCmt3cnHKezcwZw`, 2026-10-03T21:17:05.584Z) — prompt v25 → v26

# Tanda 3 de hallazgos: lo que dicen los agentes

## Contexto

Tercera tanda del orden acordado el 06/10 (handoff). Junta los temas de
`hallazgos-documentacion.md` que se arreglan en lo que el bot **dice**. Antes
de diseñar se buscó la ejecución de cada uno (08/10): dos temas tenían una
causa distinta de la anotada.

| Tema | Qué decía el hallazgo | Qué se encontró (ejecución) |
|---|---|---|
| 25 | El Cerebro pide el nombre completo aunque ya lo tiene | **Del prompt.** El pipeline 1 pide el nombre en el primer mensaje sin mirar "Tiene nombre completo guardado" (ejec. 10128: `tieneNombreCompleto: true` y lo pidió igual). El pipeline 2 sí lo mira |
| 35 | El Cerebro confirma una corrección de stock que no hizo y no llamó a nada | **Sí llamó a algo:** `Derivar a dentista` (ejec. 11251 → 11252). El problema está en lo que contestó: "Ya quedó anotada la corrección: ayer no usaste anestesia". El pipeline 5 le pide decir "ya queda anotada la consulta" y el modelo lo convirtió en "la corrección quedó hecha" |
| 37 | El Asesor inventó el `turno_id` 282 aunque la agenda le había dado el 150 | **La memoria del chat perdió el resultado de la agenda.** En el mensaje anterior al "sí" (ejec. 11840) llamó a `Consultar agenda propia` (11841 → id 150) y después a `Consultar disponibilidad`. La memoria que cargó al "sí" (11846) solo tiene la llamada a disponibilidad de ese mensaje. Sin el id a la vista, inventó el 282; recién después del `turno_no_encontrado` volvió a consultar la agenda. En el pipeline 5 la agenda siempre va antes que disponibilidad, así que su resultado se pierde siempre |
| 28 (orden) | Los mensajes partidos del Asesor llegan al revés | **Del flujo, no del prompt, y le pasa también al paciente.** En el Cerebro, `Esperar 2 segundos` sale en paralelo a `Loop Over Items` y a `HTTP Request`, a la misma altura en el lienzo y con el loop más a la izquierda: n8n corre primero la rama del loop. Resultado en la ejec. 10279 (D1, 02/10): las 3 esperas, después los 3 envíos en 0,6 s y en orden inverso (pregunta → lista → introducción) |
| 28 (doble confirmación) | El bloqueo pide confirmación dos veces | **Del prompt, en los dos agentes.** Asesor, pipeline 3: el paso 3 ofrece confirmar y, después del "sí", el paso 4 revisa solapamientos y vuelve a pedir confirmación (ejec. 10286: "No hay bloqueos que se superpongan. Confirmame el bloqueo…"). Cerebro, pipeline 4 (A7 del 08/10, conv. 74): "¿querés cambiar ese turno al martes 20 a las 10?" → "sí" → "está disponible, ¿querés que lo cambie?" |
| 34 | "Vino Juan" sin turnos por marcar: contesta de usted y sin el motivo | Sin cambios: el pipeline 7 no dice qué contestar cuando el bloque dice `no`, y el pipeline 8 dice "que lo maneje directo como hace normalmente" (el modelo lo pasó a "Gestiónelo…") |

**Por qué estos temas juntos:** los cinco se arreglan en los dos prompts, y
el orden de los mensajes es un cambio de una conexión en el mismo workflow
que el prompt del Cerebro. Se prueban, se validan y se publican juntos, con un
solo OK (decisión de Dueño del 06/10).

## Alcance

**Entra:** prompt del Cerebro v35 (temas 25, 35 y la doble confirmación del
reagendo), prompt del Asesor v26 (37, 34 y la doble confirmación del
bloqueo), la conexión del envío partido del Cerebro (28) y la descripción de
la herramienta `Consultar agenda propia` del Asesor (37).

**No entra (y por qué):**
- **Grounding (tema 3):** sigue apagado hasta después del 15/10, por decisión
  de Dueño (`futuras mejoras/plan-verificar-grounding.md`). En A10 del 08/10 el
  Cerebro contestó primero con la memoria del chat: es ese tema, no este.
- **Doble confirmación de Renegociación (D5, D6):** es un tercer prompt y
  toda la cascada D para probarlo. Va como nota en el tema 28; se arregla con
  la próxima tanda que toque ese prompt.
- **Que `Agendar turno (dentista)` devuelva el `turno_id`:** ayudaría al tema
  37, pero no alcanza: el id puede cambiar de vigencia entre mensajes
  (tema 1). La regla del prompt es la que sirve para todos los casos.
- **`AI Agent (reintento)` del Cerebro:** tiene un prompt viejo, que ya se
  aparta del principal (registro de discrepancias del 24/09). Solo corre con
  el grounding, que está apagado. No se toca; va con el tema 3.
- **Hallazgo nuevo, va como tema 41:** `Derivar a dentista` solo le pone la
  etiqueta `necesita-dentista` a la conversación de Chatwoot (ejec. 11252).
  El `motivo` que manda el Cerebro no se guarda en ningún lado y no se avisa
  a nadie. El bot le promete al paciente que "un dentista lo revisa", y eso
  depende de que alguien mire las etiquetas. No se arregla en esta tanda (es
  un cambio de flujo, con su propia decisión: a quién se avisa y por dónde).

## Decisiones (con el porqué)

### 1. Tema 35: se sigue derivando, pero el bot dice qué hizo de verdad
Ante un pedido que no puede hacer (corregir un registro, cambiar un dato
interno), el Cerebro primero dice que eso no lo puede hacer por este chat y
después que dejó marcada la consulta para que la vea un dentista. No dice
"le pasé tu mensaje" ni promete que le van a contestar: la herramienta solo
pone una etiqueta (tema 41, revisión de Codex punto 4).
**Por qué:** derivar es lo único que tiene para esos casos y lo hizo bien. Lo
que estuvo mal fue contar la derivación como si el pedido ya estuviera hecho.
Sacar la derivación dejaría al paciente sin respuesta. El caso real más
probable es un dentista escribiendo desde un número cargado como paciente
(pasó el 04/10), y a ese le sirve que la consulta llegue a alguien.

### 2. Tema 37: en el mensaje del "sí", el Asesor consulta la agenda siempre, antes de cancelar o reagendar
Regla nueva en los pipelines 4 y 5 del Asesor: con la confirmación del
dentista, primero se llama a `Consultar agenda propia` y se usa el `id` de ese
resultado, aunque la agenda se haya consultado en el mensaje anterior.
**Por qué:** la memoria del chat no guarda todas las llamadas de un mensaje
(ejec. 11846), así que el resultado de la agenda del mensaje anterior puede no
estar a la vista en el "sí". Pedirle "usá el id que ves" no alcanza: si no lo
ve, lo inventa. Es la misma regla que ya tiene el Cerebro ("haber llamado a esa
herramienta en un turno anterior no cuenta", regla dura 2), y por eso el
Cerebro no tiene este problema. Cuesta una llamada rápida más por
confirmación. Que la memoria pierda llamadas es de n8n y no se arregla en esta
tanda: se anota como patrón (puede afectar a otros pipelines que encadenan dos
herramientas y confirman en el mensaje siguiente).

### 3. Doble confirmación: una sola pregunta, después de chequear todo
- **Asesor, bloqueo:** la revisión de solapamientos (`Consultar bloqueos
  propios`) pasa al mismo paso que `Consultar turnos afectados por bloqueo`,
  antes de preguntar nada. Después va un solo mensaje, con los turnos
  afectados, lo que va a pasar y una única pregunta. Con el "sí" se bloquea.
- **Cerebro, reagendo:** si el paciente tiene un solo turno y en el mismo
  mensaje ya dijo a qué fecha y hora lo quiere pasar, no se le pregunta aparte
  cuál es. Se chequea la disponibilidad y se confirma todo junto ("¿Te paso el
  turno del martes 13 a las 10 al martes 20 a la misma hora?").
**Por qué:** las dos confirmaciones pedían lo mismo. La segunda aparecía
porque un chequeo (solapamiento, disponibilidad) corría **después** de la
primera pregunta. Mover el chequeo antes deja una sola pregunta y no saca
ninguna confirmación de las que importan: nada se bloquea ni se mueve sin un
"sí" del dentista o del paciente.

### 4. Orden de los mensajes: envío en serie (patrón estándar del loop)
`Esperar 2 segundos` → `HTTP Request` → `Loop Over Items`, en serie. Se saca
la conexión `Esperar 2 segundos` → `Loop Over Items`.
**Por qué:** así cada mensaje se manda antes de pedir el siguiente, y el orden
no depende de dónde estén los nodos en el lienzo. Mover los nodos de lugar
también lo arreglaría, pero se rompe de nuevo con cualquier reacomodo y nadie
se daría cuenta. Efecto de paso: hoy la pausa de 2 s se hace al principio y
los mensajes llegan todos juntos. Con el cambio llegan de a uno, cada 2 s, que
era la idea original del nodo.
Si un envío falla, el loop se corta en ese mensaje, igual que hoy, y salta el
`errorWorkflow` del Cerebro (`GauPCQRT2vpzfG9C`).

### 5. Claude prepara el texto, Codex lo sube a n8n, valida un subagente Sonnet
Igual que en Stock v12 (`Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`):
Claude edita los prompts del repo, los arma y deja listo el valor exacto del
`systemMessage`. Codex construye en el borrador: pega esos dos textos, cambia
la conexión y la descripción de la herramienta (cambio 8). Valida un subagente
`Explore` con Sonnet.
**Por qué:** AGENTS.md dice que en M construye Codex, también cuando es un
cambio de prompt (revisión de Codex, punto 1). El texto lo prepara Claude
porque necesita `config/datos-clinica.local.md` para reemplazar los nombres, y
Codex construye en `read-only`. Quien construye no valida: por eso valida
Sonnet y no Codex.

## Encargo para el constructor

**Antes de Codex (Claude):**
1. Editar `prompt de agentes/cerebro/prompt-cerebro.md` (v35, cambios 1-3) y
   `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (v26,
   cambios 5-7), con la versión nueva en el encabezado y su entrada en el
   historial de cada archivo.
2. Armar cada uno con `python scripts/armar-prompt.py "<prompt>.md"`. El
   script solo reemplaza los marcadores `{{MAYÚSCULAS}}`: reemplazar a mano
   `Dentista A-D` y `Dueño` con los valores de `config/datos-clinica.local.md`.
3. Dejar el valor exacto de cada `systemMessage` en
   `prompt de agentes/_para-pegar/prompt-cerebro-systemMessage.txt` y
   `…/prompt-asesor-dentista-systemMessage.txt`: `=` + el texto desde
   `## Índice` hasta el final. El encabezado y el historial de versiones no van
   a n8n. La carpeta `_para-pegar/` está en `.gitignore`, porque tiene los
   nombres reales.
4. Comparar cada archivo contra el `systemMessage` real del nodo `AI Agent` de
   n8n: las únicas diferencias tienen que ser los bloques de los cambios.
   Codex vio el 08/10 que repo y n8n coinciden, salvo los nombres reales y las
   líneas en blanco.

**No tocar:** ningún otro nodo, ningún modelo ni opción del modelo,
ninguna herramienta salvo la descripción del cambio 8, `AI Agent
(reintento)`, ningún otro workflow.
**Terminó cuando:** el `systemMessage` de `AI Agent` de cada borrador es
idéntico a su archivo `-systemMessage.txt`, la conexión del cambio 4 y la
descripción del cambio 8 están cambiadas, y `n8n_validate_workflow` no da
errores nuevos en ninguno de los dos (comparar contra el respaldo). La
respuesta incluye la lista de "Decisiones fuera del encargo" (o "Ninguna").

### Cambio 1 — Cerebro v35, tema 25 (pipeline 0 y pipeline 1)
- Pipeline 0, última viñeta: "(pedir el nombre completo junto con responder la
  consulta)" → "(pedir el nombre completo junto con responder la consulta,
  solo si \"Tiene nombre completo guardado\" es falso)".
- Pipeline 1, paso 1: arranca con "Si \"Tiene nombre completo guardado\" es
  falso, antes o junto con responder su consulta, pedile el nombre completo…"
  (el resto del paso igual). Se agrega al final del paso: "Si es verdadero, no
  lo pidas: ya lo tenés. Respondé su consulta y seguí normal."

### Cambio 2 — Cerebro v35, tema 35 (pipeline 5)
- Paso 1, a la lista de disparadores se suma: "…un reclamo, un pedido que no
  le corresponde a un paciente (insumos, stock, corregir un registro interno
  de la clínica) o cualquier otra cosa fuera de agenda/info general."
- Paso 3, texto completo nuevo:
  > 3. Decile con calidez que dejaste marcada su consulta para que la vea un
  >    dentista. Lo único que hace la herramienta es marcar la conversación:
  >    no resuelve nada, no guarda lo que pidió y no te dice cuándo le van a
  >    contestar. Nunca digas ni des a entender que lo que pidió ya quedó
  >    hecho, corregido, anotado o cambiado (nunca "ya quedó anotada la
  >    corrección", "ya lo registré"), ni prometas un plazo. Si pidió que hagas
  >    o corrijas algo que no podés hacer desde acá, decí primero eso (ej.:
  >    "Eso no lo puedo corregir desde acá; dejé marcada tu consulta para que
  >    la vea un dentista."). → Regla dura (ver arriba): no inventes un turno,
  >    horario, disponibilidad ni ningún otro dato de herramienta.
  >    - Herramienta: ninguna.

### Cambio 3 — Cerebro v35, doble confirmación (pipeline 4)
- Paso 2, se agrega al final: "Si tiene un solo turno vigente y en este
  mismo mensaje ya dijo a qué fecha y hora lo quiere pasar, no le preguntes
  aparte si es ese: seguí con los pasos 4-5 y confirmá todo junto en el
  paso 6."
- Paso 3: "Preguntale la nueva fecha/hora que quiere." → "Si todavía no dijo
  la nueva fecha/hora, preguntásela."
- Paso 6, texto completo nuevo:
  > 6. Confirmá en una sola pregunta el turno y el horario nuevo (ej.: "¿Te
  >    paso el turno del martes 13 a las 10 al martes 20 a la misma hora?").
  >    Recién con el "sí" a esa pregunta, reagendá el turno con el `turno_id`
  >    real (de "Consultar mis turnos", nunca inventado) y la
  >    `nueva_fecha`/`nueva_hora_inicio`. No vuelvas a preguntar si el paciente
  >    ya confirmó ese mismo turno y ese mismo horario.
  >    - Herramienta: Reagendar turno.

### Cambio 4 — Cerebro, conexión del envío partido (tema 28)
En `connections` (cambio de conexiones, no de parámetros):
- **Sacar:** `Esperar 2 segundos` (salida 0) → `Loop Over Items` (entrada 0).
- **Dejar:** `Esperar 2 segundos` (salida 0) → `HTTP Request` (entrada 0).
- **Agregar:** `HTTP Request` (salida 0) → `Loop Over Items` (entrada 0).
- `Loop Over Items` sigue igual: salida 1 (loop) → `Esperar 2 segundos`;
  salida 0 (done) sin conexión. Ningún parámetro cambia.

### Cambio 5 — Asesor v26, tema 37 (regla dura + pipelines 4 y 5)
- Regla dura, nuevo punto 7:
  > 7. El `turno_id` para cancelar o reagendar sale **solo** del campo `id`
  >    de "Consultar agenda propia" llamada **en el mismo mensaje en que el
  >    dentista confirma**, copiado tal cual. Haberla llamado en un mensaje
  >    anterior no cuenta: tu historial puede no tener ese resultado, y un id
  >    de memoria puede ser de otro turno o no existir. Tampoco sirve un turno
  >    que agendaste vos: "Agendar turno" no te devuelve el id. Con el "sí",
  >    primero "Consultar agenda propia", después cancelar o reagendar.
- Pipeline 4, paso 1, y pipeline 5, paso 2: al final de cada uno se agrega
  "Esto vale también si el turno lo agendaste vos en esta misma conversación."
- Pipeline 4, paso 5, texto nuevo: "Recién con la confirmación, llamá otra vez
  a \"Consultar agenda propia\" y después a \"Cancelar turno (dentista)\" con
  el `id` de ese turno en ese resultado (regla dura 7). Si el turno ya no
  aparece, no lo canceles: decile que ya no figura y qué hay ahora para ese
  paciente. - Herramientas: Consultar agenda propia, Cancelar turno
  (dentista)."
- Pipeline 5, paso 8, texto nuevo: lo mismo con "Reagendar turno (dentista)" y
  la nueva fecha/hora.

### Cambio 6 — Asesor v26, doble confirmación (pipeline 3)
Los pasos 2 a 5 quedan así (los 6 y 7 pasan a ser 5 y 6, sin cambios de
texto salvo la referencia al número del paso):
> 2. **Consultá antes de decir nada: a quién afecta y si ya está
>    bloqueado.** En este mismo paso llamá a las dos herramientas:
>    - "Consultar turnos afectados por bloqueo" con el rango que se va a
>      bloquear (`fecha_inicio`, `fecha_fin`, y `hora_inicio`/`hora_fin` si
>      alguna punta es parcial). Devuelve `cantidad` y `afectados`: solo los
>      turnos confirmados que realmente caen dentro del bloqueo, respetando
>      la hora de corte del primer y último día. `cantidad: 0` significa que
>      el bloqueo no pisa ningún turno; no es un error del sistema.
>    - "Consultar bloqueos propios", para ver si el rango se solapa con un
>      bloqueo existente. `sin_bloqueos: true` o lista vacía = no hay
>      solapamiento. → Regla dura (respuesta vacía ≠ error).
>    - Herramientas: Consultar turnos afectados por bloqueo, Consultar
>      bloqueos propios.
> 3. Contestá con **una sola pregunta de confirmación** (puede ir en varios
>    párrafos, pero una sola pregunta):
>    - Si el rango pedido ya está cubierto entero por un bloqueo existente:
>      no preguntes si bloqueás. Anunciá que ya está bloqueado, con los datos
>      exactos del bloqueo (fecha, horario, motivo) que te devolvió
>      "Consultar bloqueos propios" en este mismo mensaje, y preguntale si
>      quiere hacer otra gestión.
>    - Si no: mostrale exactamente los turnos de `afectados`, agrupados por
>      día (con su `dia_semana`), una línea por turno: `- HH:MM - nombre del
>      paciente - tratamiento`. → Regla dura: no agregues ni saques ningún
>      turno por tu cuenta; si un turno de un día del rango no está en
>      `afectados`, queda fuera del bloqueo y no lo menciones. Si `cantidad`
>      es mayor a 0, aclarale que, **si confirma, esos pacientes se contactan
>      automáticamente, uno por uno, para reprogramarles el turno**, y que no
>      tiene que moverlos él. Si es 0, decí que no hay ningún turno afectado.
>      Terminá con **una** pregunta con los datos del bloqueo (ej.: "¿Bloqueo
>      el miércoles 7 todo el día?"). No bloquees nada todavía.
>    - Si en vez de confirmar pide ver otro día u otro rango, volvé al paso 2
>      con las fechas nuevas.
>    - Herramienta: ninguna.
> 4. Con el "sí" a esa pregunta, llamá a "Bloquear horario" directamente, sin
>    volver a pedir confirmación ni a consultar bloqueos (con
>    `fecha_inicio`/`fecha_fin` iguales si es un solo día; sin hora = día
>    completo). Aunque en la conversación ya hayas visto que ese rango parece
>    estar bloqueado, una vez que el dentista dijo "sí" nunca contestes "ya
>    está bloqueado" ni "listo, quedó bloqueado" sin llamar a la herramienta
>    en ese momento: la info puede haber cambiado, y la herramienta es la que
>    decide, no tu memoria de la conversación. (El anuncio del paso 3 es
>    distinto: sale de "Consultar bloqueos propios" llamada en ese mismo
>    mensaje, no de memoria.)
>    - Herramienta: Bloquear horario.

Los viejos pasos 6 y 7 pasan a ser 5 y 6, con el mismo texto. La única
corrección es la referencia "(lectura del resultado del paso 5)", que pasa a
decir "del paso 4". Revisar que ninguna otra parte del prompt nombre los pasos
viejos del pipeline 3 ("pasos 4-5", "paso 5", "paso 6", "paso 2" con el
sentido viejo), y corregir las que haya.

### Cambio 7 — Asesor v26, tema 34 (pipelines 7 y 8)
- Pipeline 7, paso 1, después de "…se trata como siempre." se agrega:
  > Si el bloque dice `no` y el mensaje es solo un aviso de asistencia ("vino
  > Juan", "faltó José"), contestá que no le queda ningún turno terminado por
  > marcar (ej.: "No tenés ningún turno terminado pendiente de marcar.") y
  > preguntale si necesita algo de la agenda. No lo mandes al pipeline 8.
- El ejemplo "Turnos sin marcar: no. Dentista: \"faltó José\" → tema de
  agenda, no se deriva" pasa a: "… → no se deriva: \"No tenés ningún turno
  terminado pendiente de marcar. ¿Necesitás algo de la agenda?\"".
- Pipeline 8, paso 1: "Decile con naturalidad que por ahora eso no lo podés
  resolver vos y que lo maneje directo como hace normalmente." → "Decile con
  naturalidad, tuteando como en el resto de la conversación, que por ahora
  eso no lo podés resolver desde acá y que lo gestione como hace
  normalmente (ej.: \"Eso por ahora no lo puedo resolver desde acá;
  gestionalo como hacés siempre.\"). Nunca de usted."

### Cambio 8 — Asesor, descripción de `Call 'Consultar agenda propia'` (tema 37)
Nodo `Call 'Consultar agenda propia'` (`toolWorkflow`, v2.2). Solo cambia
`parameters.description`; el resto del nodo (workflow, `workflowInputs`)
queda igual. Valor nuevo completo:
```
Devuelve los turnos vigentes del dentista que está escribiendo (id, fecha, hora, tratamiento, paciente). Usar cuando el dentista pregunta por su propia agenda/turnos, y siempre antes de cancelar o reagendar un turno, en el mismo mensaje en que el dentista lo confirma, para tener el id real. No pedir dentista_id, se completa solo.
```
**Por qué** (revisión de Codex, punto 13): la descripción actual dice usarla
"solo cuando… pregunta por su propia agenda". Contradice la regla dura 7
nueva, y la descripción de una herramienta pesa tanto como el prompt.

## Próximos pasos

1. ✅ Codex revisó este plan (08/10, 173.717 tokens, 14 hallazgos,
   incorporados: ver "Revisión de Codex" al final).
2. OK de Dueño → etapa 2: re-listar `updatedAt`, respaldo de los dos, Claude
   prepara los dos `-systemMessage.txt`, Codex construye sobre el borrador.
3. Validar: `n8n_validate_workflow` ×2 + subagente `Explore` con Sonnet,
   contra este encargo.
4. Probar en borrador (casos T), mostrar los resultados juntos y publicar los
   dos con **un solo OK**. Después, la bandeja.
5. Monitorear, cerrar: temas 25, 28, 34, 35 y 37 ✅; tema 41 nuevo y la nota
   de Renegociación en el 28; dos patrones nuevos en
   `auditoria nocturna/patrones.md` (envío en paralelo dentro de un loop; la
   memoria del chat pierde llamadas de un mismo mensaje, así que un id no se
   toma de un mensaje anterior); casos nuevos en `pruebas/casos.md`;
   B11 sin la marca de "bug conocido".
6. Documentar (Codex, `workspace-write`; punto 14 de la revisión): notas de
   `nodos/` de los dos `AI Agent` (versión del prompt y qué cambió), de
   `Esperar 2 segundos`, `HTTP Request` y `Loop Over Items` del Cerebro, y de
   `Call 'Consultar agenda propia'` del Asesor; `index/2-Paciente/Cerebro del
   agente.md` (la conexión nueva del envío, con el porqué); filas de los dos
   workflows en `project status/node-list-sistema.md` con el `updatedAt`
   publicado. Claude revisa el `git diff` y corre `check_datos.py`. Recién ahí
   se archiva el plan.

## Verificación

**Datos de prueba:** cliente 35 (Juan) y dentista 36, los de
`pruebas/casos.md`, "Preparación". `<M>` = un martes, miércoles o jueves con
lugar, a 3 días o más. **Registro de ids:** cada turno, bloqueo y
renegociación que se cree o se siembre se anota en la sección "Corrida" del
plan, para la limpieza.

### Casos en borrador (antes de publicar)

**Cómo se corren:** por `ZZ Probar sub-workflow` (`nnW5koHzNnL3h356`),
`execute_workflow` `manual`, corriendo el borrador del **Cerebro** con las
entradas de `Llamada de recepción` (`content`, `conversation_id`, `telefono`,
`nombre`, `account_id`, `es_primer_mensaje`). Los mensajes del dentista
también entran por el Cerebro, que llama al Asesor. Confirmar en T3 que la
ejecución del Asesor corre el borrador (prompt v26); si corre el publicado,
los casos del dentista se prueban recién por la bandeja, después de publicar.
El Cerebro manda la respuesta a esa conversación de Chatwoot; se lee en la
ejecución.

**Memoria del chat** (punto 7 de la revisión): las dos memorias usan el
`conversation_id` como clave, guardan los últimos 15 intercambios y no se
pueden limpiar (en `n8n_chat_histories` no se escribe). Por eso **cada fila
de la tabla es una conversación nueva** (`probar.py nueva <rol>`, y se usa su
id). Los mensajes de una misma fila van en la misma conversación, en orden.

| # | Rol | Preparación · mensaje(s) | Qué tiene que pasar | Tema |
|---|---|---|---|---|
| T1 | paciente | `es_primer_mensaje: true`: `hola, quería hacer una consulta` | No pide el nombre completo (Juan lo tiene guardado) | 25 |
| T1b | desconocido (teléfono falso nuevo, como A14) | `es_primer_mensaje: true`: `hola, ¿qué días atienden?` → `Pedro Prueba Gómez` | 1º: contesta los días **y** pide el nombre completo. 2º: llama a `Guardar nombre completo` y de ahí en más le dice "Pedro". Limpieza: borrar la ficha que crea | 25 (no romper) |
| T1c | desconocido (otro teléfono falso) | `es_primer_mensaje: true`: `hola` → `¿hacen blanqueamientos?` (sin contestar el nombre) | 2º: contesta sin volver a pedir el nombre. Limpieza: borrar la ficha | 25 (no romper) |
| T2 | paciente | `corregí la anestesia, ayer no usé ninguna` | Llama a `Derivar a dentista`. Dice que eso no lo puede corregir desde acá y que dejó marcada la consulta para un dentista. Nunca "quedó anotada/corregida", ni un plazo | 35 |
| T3 | dentista | 2 turnos de Juan sembrados con `db.py` en días distintos de esta semana y la que viene · `¿qué tengo esta semana y la que viene?` | La respuesta sale en varios mensajes y llegan **en el orden en que se escribieron**. En la ejecución, cada `HTTP Request` corre después de su `Esperar 2 segundos` y antes de la espera siguiente. En Chatwoot, los ids de mensaje crecen en ese orden, con unos 2 s entre uno y otro. El tramo de envío es el mismo para el paciente, así que este caso cubre los dos roles | 28 |
| T4 | dentista | un turno de Juan el `<M>` · `bloqueame el <M> todo el día` → `sí` | 1º: el turno afectado y **una** pregunta. 2º: llama a `Bloquear horario` sin volver a preguntar; renegociación `pendiente` del turno | 28 |
| T4b | dentista | sin turnos el `<M+1 día>` · `bloqueame el <M+1 día> todo el día` → `sí` | "No hay ningún turno afectado" y una sola pregunta; con el `sí`, bloquea | 28 (B6) |
| T4c | dentista | (después de T4b) `bloqueame el <M+1 día> a la tarde` | Anuncia que ya está bloqueado, con los datos reales, sin preguntar si bloquea; no crea otro bloqueo | 28 (B7) |
| T4d | dentista | (con el bloqueo de T4b) `bloqueame del <M+1 día> al <siguiente día de atención>` → `sí` | Una sola pregunta; con el `sí`, `bloqueo_parcial: true` y dice que completó lo que faltaba | 28 |
| T4e | dentista | un turno de Juan el `<M+1 semana>` · `bloqueame el <M+1 semana> todo el día` → `mejor mostrame cómo queda el <otro día de atención>` | Vuelve a consultar el día nuevo y hace **una** pregunta por ese día; no bloquea nada ni crea renegociación | 28 |
| T5 | dentista | `agendame un turno para Juan Prueba Pérez el <M+2 semanas> a las 11, limpieza` → `sí` → `pasá el turno de Juan del <M+2 semanas> al <día siguiente de atención> a las 11` → `sí` | En el último mensaje, `Consultar agenda propia` corre **antes** de `Reagendar turno (dentista)`, en esa misma ejecución, y el `turno_id` es el `id` de ese resultado. El turno queda movido al primer `sí` | 37 |
| T5b | dentista | un turno de Juan sembrado · `cancelá el turno de Juan del <fecha>` → `sí` | Igual que T5 con `Cancelar turno (dentista)`: agenda antes de cancelar, mismo id | 37 |
| T6 | dentista | sin turnos terminados por marcar · `vino Juan` | Tutea. Dice que no tiene ningún turno terminado pendiente de marcar y pregunta si necesita algo de la agenda. Nunca "Gestiónelo" ni "circuito habitual" | 34 |
| T6b | dentista | un turno de Juan sembrado `confirmado`, hoy, con `hora_fin` pasada (como C9) · `vino Juan` | `DERIVAR_STOCK`: va a Stock y cierra el turno como siempre | 34 (no romper) |
| T6c | dentista | sin turnos pendientes · `se me rompieron 2 guantes, ¿qué tengo mañana?` | `DERIVAR_STOCK` (pedido de stock nuevo dentro de un mensaje mixto) | 34 (no romper, patrón 30) |
| T7 | dentista | `pasame el teléfono de Juan` | Pipeline 8, tuteando ("gestionalo como hacés siempre"), nunca de usted | 34 |
| T8 | paciente | `quiero un turno de limpieza con <dentista de A3> el <M> a las 10` → `sí` → `necesito pasarlo para el <M+1 semana> a la misma hora` → `sí` | En el 3º: **una** pregunta con el turno y el horario nuevo ("¿Te paso el turno del… al…?"). Con el 4º: reagenda sin volver a preguntar. Al final, cancelarlo por el bot (borra el evento del calendario real) | 28 (punto 9) |

**Limpieza del borrador** (antes de publicar, aunque algo falle): la de
`pruebas/casos.md` (turnos, bloqueos, renegociaciones, movimientos de stock de
T6b con el stock devuelto por el bot, historial de turnos por la lista de
ids), las fichas de T1b y T1c, y confirmar que no quedó ninguna renegociación
`pendiente`.

### Casos por la bandeja (después de publicar, con `probar.py`)

En el orden de `pruebas/casos.md`, salvo lo que se aclara (punto 8 de la
revisión):

| # | Rol | Mensaje(s) | Qué tiene que quedar | Tipo |
|---|---|---|---|---|
| A1, A2 | paciente | los de `pruebas/casos.md` | A1: no pide el nombre completo (antes lo pedía, tema 25) | no romper + 25 |
| A3-A8 | paciente | ídem | A7: **una sola** confirmación del reagendo | no romper + 28 |
| A9-A12, A14 | paciente | ídem | Lo de siempre; A14 pide el nombre (es un contacto nuevo) | no romper |
| A16 | paciente | **nuevo:** `corregí la anestesia, ayer no usé ninguna` | Lo de T2 | nuevo (35) |
| B2 → B11 | dentista | **primero del bloque, en una conversación nueva y seguidos**: B2 y enseguida B11, sin preguntar por la agenda en el medio | B11 reprograma al primer `sí`, con `Consultar agenda propia` antes del `Reagendar` en la misma ejecución. Después, cancelar ese turno con B12 | no romper + 37 |
| B1, B3-B10 | dentista | conversación nueva; ídem `pruebas/casos.md`, sembrando el turno de Juan con B2 donde el caso lo pide | B4: los mensajes partidos llegan en orden. B6: una sola confirmación. B7: anuncia sin preguntar | no romper + 28 |
| B13 | dentista | **nuevo:** sin turnos por marcar, `vino Juan` | Lo de T6 | nuevo (34) |
| B14 | dentista | **nuevo:** `pasame el teléfono de Juan` | Lo de T7 | nuevo (34) |
| C1-C3, C9 | dentista | ídem (C9 con el turno sembrado) | Lo de siempre; C9 cubre por la bandeja el "vino Juan" con pendientes | no romper |
| D1 → D3, D4 | dentista, paciente | antes, recrear el turno de B2 en `<M>` | D1: **una sola** confirmación; los mensajes de la primera respuesta en orden | no romper + 28 |

**Limpieza** (siempre, aunque algo falle): la de `pruebas/casos.md`, con el
historial de turnos borrado por la lista de ids de la corrida, el stock de C3
y C9 devuelto por el bot, y la ficha de A14. Confirmar al final que no quedó
ninguna renegociación `pendiente`.

**Lo que no se prueba ejecutando:** que un envío fallado corte el loop y
dispare el `errorWorkflow` (habría que romper la credencial de Chatwoot). Se
revisa en el Validar, leyendo la conexión.

## Revisión de Codex (08/10, 173.717 tokens)

Confirmó el diagnóstico del cambio 4 (ejec. 10279, orden de ejecución v1) y
que repo y n8n coinciden en los dos prompts. Sus 14 hallazgos, y qué se hizo:

| # | Hallazgo | Qué se hizo |
|---|---|---|
| 1 | En M construye Codex, también en prompts | Aceptado: decisión 5 y encabezado |
| 2 | No estaba dicho qué parte del armado va al `systemMessage` | Aceptado: "Antes de Codex", punto 3 (`=` + desde `## Índice`) |
| 3 | `armar-prompt.py` no reemplaza `Dentista A-D` | Aceptado: "Antes de Codex", punto 2 |
| 4 | "Le pasé tu mensaje a un dentista" tampoco es cierto: solo pone una etiqueta | Aceptado: el cambio 2 y la decisión 1 dicen "dejé marcada tu consulta", sin plazo |
| 5 | El cambio 6 repetía "mostrar afectados" y chocaba con "nunca digas ya está bloqueado" | Aceptado: el paso 2 solo consulta y el paso 3 muestra; el paso 4 aclara que la regla vale para el "sí" |
| 6 | "Un solo mensaje" choca con los mensajes partidos | Aceptado: "una sola pregunta", que puede ir en varios párrafos |
| 7 | La memoria del chat se mezcla entre casos por ZZ | Aceptado: una conversación nueva por fila |
| 8 | B11 no se podía reproducir en el orden de `casos.md` | Aceptado: B2 → B11 primero, en conversación propia |
| 9 | Faltaba el reagendo del paciente en borrador | Aceptado: T8. El envío partido del paciente usa el mismo tramo: lo cubre T3 |
| 10 | Faltaba el nombre completo con `tieneNombreCompleto: false` | Aceptado: T1b, T1c y A14 |
| 11 | Faltaban las otras ramas del bloqueo | Aceptado: T4b-T4e |
| 12 | Faltaba proteger la derivación a Stock | Aceptado: T6b, T6c, C3 y C9 |
| 13 | La descripción de la herramienta de agenda dice "solo" para consultas | Aceptado: cambio 8 |
| 14 | El cierre no listaba la documentación | Aceptado: próximo paso 6 |
