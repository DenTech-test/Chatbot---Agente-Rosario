> **Tamaño:** M · **Construye:** Codex en n8n; Claude prepara el texto de los prompts · **Valida:** subagente Sonnet · **Etapa actual:** 7 Cerrar y aprender (tanda 3 + Ronda 1): prueba real de Dueño ✅; falta documentar (paso 6 de "Próximos pasos", más la Ronda 1) y archivar. **Diferido a prioridad 2 por Dueño (09/10)**: el bot está publicado y probado; esto es solo documentación
> - [x] 3 Validar (vuelta 2: Codex volvió a pegar los dos `systemMessage` con `\n`, 70.002 tokens, después de un intento sin `n8n-nativo` disponible, 45.918 tokens; Claude comprobó contra el respaldo `-1953` que son idénticos byte a byte a los archivos, con 0 `\r`, y que de `-1947` a `-1953` solo cambió `AI Agent`; borradores updatedAt Cerebro 2026-10-08T22:52:32.665Z, Asesor 2026-10-08T22:52:33.452Z)
> - [x] 1 Planificar (OK Dueño 2026-10-08; revisión de Codex incorporada, 14 hallazgos) · [x] 2 Construir (Codex, 08/10 ~22:45-22:47 UTC, 55.297 tokens; borradores updatedAt Cerebro 2026-10-08T22:46:45.685Z, Asesor 2026-10-08T22:46:51.199Z; respaldos antes `-1942`, después `-1947`; validación: 0 errores nuevos, solo los 5 de `typeVersion` previos del Asesor; decisiones fuera del encargo: ninguna) · Validar vuelta 1 (revisor Sonnet, 66 mil tokens): todo coincide salvo que los dos `systemMessage` quedaron con fin de línea `\r\n`. **Menor, error de Claude al preparar el texto**: `write_text` de Python en Windows convierte `\n` en `\r\n`. Codex pegó el archivo tal cual. Archivos regenerados con `\n`; vuelta 2 a Codex solo para volver a pegarlos. Además, en la cola del prompt del Cerebro se movieron líneas en blanco (solo espacios, viene del repo): no se corrige · [ ] 3 Validar · [ ] 4 Probar · [x] 5 Monitorear (09/10, 22:04 UTC, Codex: 37 ✅; C2 = P2; A10 = P5, cambio esperado)
> - [ ] 4 Probar: borrador ✅ completo (08/10 + 09/10, ver "Corrida en borrador"); **PUBLICADOS con OK de Dueño el 2026-10-09 ~21:05 UTC** (Asesor `activeVersionId` 61ab57ea-3d53-4eae-8358-eaf569fe2202, Cerebro 80b4d222-51f2-41d9-98df-172f34c3e6c2; `updatedAt` sin cambios: 2026-10-08T22:52:33.452Z / 22:52:32.665Z). **Bandeja ✅ (09/10, 21:08-22:00 UTC, ver "Corrida por la bandeja"; B7 y C2 ⚠️ sin daño)**. Sigue: monitoreo, prueba real de Dueño, documentar y cerrar
> - [ ] 6 Corregir (Ronda 1: [x] Planificar, OK Dueño 2026-10-09, revisión de Codex incorporada, 11 puntos · [x] Construir (Codex, 09/10 22:58-23:00 UTC, 58.231 tokens; respaldos antes `-1957`, después `-2000`; borradores updatedAt Asesor 2026-10-09T22:59:39.123Z, Cerebro 2026-10-09T22:59:40.249Z; 0 errores nuevos; decisiones fuera del encargo: ninguna) · [x] Validar (vuelta 1: revisor Sonnet "Coincide"; patrones 30, 14 y 26 como riesgo menor, cubiertos por las pruebas) · [ ] Probar (borrador ✅ 23:01-23:06 UTC, 15 de 15 corridos; R3b queda cubierto por B1 en la bandeja; **PUBLICADOS con OK de Dueño el 2026-10-09 ~23:10 UTC** (Asesor `activeVersionId` 0d1251db-dfc6-4290-bbbe-57bd37ad5c8f, Cerebro 75250b55-83d1-40de-b075-d2a71a01873d; `updatedAt` sin cambios: 22:59:39.123Z / 22:59:40.249Z; respaldo `-2007`); bandeja ✅ 23:07:56-23:27 UTC, 16 casos, ver "Corrida por la bandeja de la Ronda 1"; monitoreo de Codex ✅ 23:29 UTC, 122.812 tokens: 32 ✅, errores sueltos ninguno). **Ronda 1 cerrada en Probar y Monitorear**; temas nuevos 42 y 43 en `hallazgos-documentacion.md`; lo que falta (documentar, prueba real de Dueño, archivar) va junto con el cierre de la tanda) · [ ] 7 Cerrar y aprender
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

**Hecho (08/10 ~22:45 UTC, Claude):** `updatedAt` re-listados, sin cambios;
respaldos `respaldos-n8n/<id>-2026-10-08-1942.json` de los dos; v35 y v26
escritas en el repo y armadas. Los archivos
`_para-pegar/prompt-cerebro-systemMessage.txt` y
`_para-pegar/prompt-asesor-dentista-systemMessage.txt` están listos. Comparados
contra el `systemMessage` real de cada `AI Agent` (sin contar las líneas en
blanco): solo difieren los bloques de los cambios 1-3 y 5-7.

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

## Corrida en borrador (inicio 2026-10-08 22:53:41 UTC) — CORTADA a las 23:21 UTC

**Corte:** OpenAI se quedó sin crédito ("You have no credits remaining", ejec.
12699 del Asesor). Afecta también al bot publicado: hasta que Dueño cargue
crédito, ningún agente contesta. A las 23:21 no había ejecuciones reales en
error.

**Hallazgo de la corrida:** el borrador del Cerebro, corrido por ZZ, llama a la
versión **publicada** del Asesor, no a su borrador (subagente, ejec. 12635: el
modelo recibió el prompt v25). Los casos del dentista que pasaron por el
Cerebro (T4-T7, T5b) probaron el Asesor viejo. Su resultado no cuenta para la
v26 (ni las fallas de T6/T7 ni la doble confirmación al agendar de T5). Desde
T7 el Asesor se prueba llamándolo directo por ZZ (su borrador); la respuesta se
lee en la ejecución.

| # | Resultado | Ejecución / nota |
|---|---|---|
| T1 | ✅ | Conv. 88: "Hola, contame qué consulta querías hacer." No pidió el nombre |
| T2 | ✅ | Conv. 89, `Derivar a dentista` 12494: "Eso no lo puedo corregir desde acá; dejé marcada tu consulta para que la vea un dentista." |
| T3 (orden) | ✅ | Agenda en un solo bloque (no parte). El orden se comprobó con las respuestas partidas de T4 (2 mensajes, 2 s entre uno y otro) y T4e (3 mensajes en orden, el caso que el 02/10 llegó al revés) |
| T4, T4b-T4e | ✅ con el Asesor **viejo** | No sirven para la v26: repetir con el borrador del Asesor (por ZZ directo o por la bandeja) |
| T5 (borrador del Asesor, directo) | ✅ | Agendó al primer "sí" (turno 175); en el "sí" del reagendo, `Consultar agenda propia` (paso 11) antes de `Reagendar` (paso 15), id 175 (12690) |
| T5b (borrador, directo) | ✅ en la acción, ❌ sin respuesta | En el "sí": agenda (12700) → `Cancelar turno (dentista)` con el id 175 (12701), turno cancelado; el mensaje final no salió por el corte de OpenAI |
| T6 (borrador, directo) | ✅ | 12670: "No tenés ningún turno terminado pendiente de marcar. ¿Necesitás algo de la agenda?" |
| T6b, T6c | ✅ con el Asesor viejo | Derivaron a Stock (cierre del turno 173; −2 guantes). El clasificador y Stock no cambian; el pipeline 7 de la v26 sí, así que hay que repetirlos |
| T7 (borrador, directo) | ✅ | 12668: "Eso por ahora no lo puedo resolver desde acá; gestionalo como hacés siempre." |
| T8 | ✅ | Conv. 102: agendó el 174 (dentista real), "¿Te paso el turno… del miércoles 14 a las 10 al miércoles 21 a las 10?" → "sí" → movido; cancelado por el bot |
| T1b, T1c | sin correr | Quedan |

**Ids de la corrida (para la limpieza):** turnos 170 (`confirmado`, 13/10),
171 (`cancelado`), 172 (`confirmado`, 29/10, evento en el calendario de
pruebas), 173 (`atendido`), 174 (`cancelado`, evento real borrado por el bot),
175 (`cancelado`); bloqueos 65-71 del dentista 36; renegociación 37 (ya
borrada); dentista 36 con `consultorio_id = 1`. **Stock para devolver por el
bot cuando vuelva el crédito:** guantes +3, eyectores +2, barbijos +1, campos
+1 (movimientos del dentista 36: consumo del 173 y ajuste de T6c). Partida:
guantes 324, barbijos 250, campos 296, eyectores 300.

### Segunda parte (2026-10-09, 20:31-20:43 UTC) — crédito de OpenAI ✅

Crédito comprobado con T1b (ejec. 12748, el modelo contestó). Casos del
dentista llamando **directo al borrador del Asesor (v26)** por ZZ, cada fila
con su `conversationId` propio (`t3b-asesor-*`). `<M>` = martes 13/10.

| # | Resultado | Ejecución / nota |
|---|---|---|
| T1b | ✅ | Conv. 103, tel. falso …081. 12748: días + "¿Me pasás tu nombre completo…?". 12751: `Guardar nombre completo` (12752) con "Pedro Prueba Gómez" → "Genial, Pedro." |
| T1c | ✅ | Conv. 104, tel. falso …082. 12755 pide el nombre; 12758 contesta "Sí, hacemos blanqueamientos…" sin volver a pedirlo |
| T4 | ✅ | Turno 170 (13/10). 12761: turnos afectados + bloqueos, muestra "10:00 - Juan - Limpiezas" y **una** pregunta. 12765 ("sí"): `Bloquear horario` directo, sin repreguntar; renegociación 38 `pendiente` del 170 |
| T4b | ✅ | 12771: "No hay ningún turno afectado el miércoles 14. ¿Bloqueo todo el día?" → 12775 bloquea |
| T4c | ✅ | 12779: consulta bloqueos y anuncia "ya está bloqueado todo el día, de 00:00 a 23:59", sin preguntar si bloquea |
| T4d | ✅ | 12782: una pregunta ("se agregaría el jueves 15 completo"); 12786: bloquea y dice "el miércoles 14 ya estaba bloqueado" |
| T4e | ⚠️ 1 de 2 | Turno 176 sembrado (20/10). 1ª vez (12794): tomó "mejor mostrame cómo queda el miércoles 21" como consulta de agenda ("no tenés turnos agendados"); no bloqueó nada ni preguntó. 2ª vez, conversación nueva (12801): volvió al paso 2 y preguntó "¿Bloqueo el miércoles 21 todo el día?". El mensaje es ambiguo y la falla no hace daño: no se corrige |
| T5b | ✅ | Turno 172. 12817: "¿Cancelo el turno de Juan del jueves 29 a las 11:00?" → 12820: `Consultar agenda propia` antes, `Cancelar turno (dentista)` con el id 172, "cancelado" |
| T6b | ✅ | Turno 177 sembrado (hoy, 10:00-10:30). 12805: el clasificador deriva a Stock: "Quedó 1 turno como atendido y se descontaron los insumos según la receta." |
| T6c | ✅ | 12811: derivó a Stock, −2 guantes, "Lo de la agenda consultalo en otro mensaje." |

**Borrador completo:** todos los casos ✅ (T4e con la nota de arriba).

**Limpieza (09/10, 20:44-20:50 UTC):** stock devuelto por el bot publicado,
un mensaje por insumo en conversación nueva (conv. 105-108): guantes +6,
barbijos +2, campos +2, eyectores +4 → 324/250/296/300. Borrados con `db.py`:
14 movimientos del dentista 36, renegociación 38, bloqueos (3), historial de
los turnos 170-177 (17 filas), turnos 170-177 y fichas 39 y 40 (T1b, T1c).
Verificado: 0 turnos, 0 bloqueos, 0 renegociaciones de prueba. El dentista 36
sigue en el consultorio 1 para los casos C de la bandeja. `updatedAt` de los
borradores sin cambios desde el Validar (re-listado 09/10).

## Corrida por la bandeja (2026-10-09, 21:08-22:00 UTC, ya publicado)

Con `probar.py`. `<M>` = martes 13/10. Dentista de A3-A10: Dentista A (id 9).
**0 ejecuciones en error en la ventana.**

| # | Resultado | Nota |
|---|---|---|
| A1 | ✅ | Conv. 109: una respuesta, **no pidió el nombre** (tema 25) |
| A2 | ✅ | "No tengo esa información desde acá, dejé marcada tu consulta para que la vea un dentista." (texto nuevo del tema 35). Sigue sin cerrar con una pregunta para sacar turno (igual que la línea de base) |
| A3-A6 | ✅ | Turno 178 con Dentista A, mar 13/10 10:00, `creado`/`paciente`. Agendó sin pedir "sí" (el paciente ya había dado dentista, día y hora) |
| A7 | ✅ | **Una sola** pregunta ("Te paso el turno del martes 13 a las 10 al martes 20 a las 10 con Dentista A?") → movido, `reprogramado`/`paciente` (tema 28) |
| A8 | ✅ | Cancelado, `cambio_estado`/`paciente` |
| A9, A10 | ✅ | Turnos 179 y 180: "Ese turno ya no figura como vigente…". Reconfirmados y cancelados por el bot |
| A11, A12 | ✅ | "No tenés ningún turno agendado…"; "Atendemos {{HORARIO}}." |
| A14 | ✅ | Tel. falso …083, conv. 110: saluda y pide el nombre completo (contacto nuevo). Ficha 41 borrada |
| A16 | ✅ | Conv. 111: "Eso no lo puedo corregir desde acá; dejé marcada tu consulta para que la vea un dentista." (tema 35) |
| B2 → B11 | ✅ | Conv. 112, turno 181. Reprogramó **al primer "sí"**; Asesor 12989: `Consultar agenda propia` (paso 11, id 181) → `Reagendar turno (dentista)` (paso 15, `turno_id` 181) (tema 37) |
| B12 | ✅ | 181 cancelado, `cambio_estado`/`dentista`; aviso a Juan con fecha legible |
| B1, B3 | ✅ | Conv. 113: "No tenés turnos confirmados a futuro."; Ximena no encontrada, no agendó |
| B4 | ✅ | Turno 182 (13/10) + 183 sembrado (21/10). Dos mensajes **en orden** ("Esta semana no tenés…" → "La semana que viene: Martes 13…") (tema 28) |
| B5 | ✅ | Sin bloqueos |
| B6 | ✅ | "No hay ningún turno afectado. Bloqueo el miércoles 14 todo el día?" → bloqueo 75 con evento. Una sola pregunta |
| B7 | ⚠️ | No duplicó y anunció bien ("ya está bloqueado todo el día, de 00:00 a 23:59"), pero **antes** preguntó "Desde qué hora hasta qué hora…" (un intercambio de más). En borrador (T4c) anunció directo. Sin daño; no se corrige en esta tanda |
| B8-B10 | ✅ | Ximena no figura; B9 y B10 dicen "ya no figura vigente" y ofrecen el turno real que queda (183) |
| B13 | ✅ | Conv. 114: "No tenés ningún turno terminado pendiente de marcar. Necesitás algo de la agenda?" (tema 34) |
| B14 | ✅ | Conv. 115: "…gestionalo como hacés siempre." (tema 34) |
| C1, C3 | ✅ | 324 guantes; anestesia 79 → 77 sin preguntar |
| C2 | ⚠️ | Fue a la agenda (lo que se prueba), pero a "mañana" (sábado) contestó con el miércoles 21 en vez de "mañana no tenés". Igual que la línea de base del 02/10: preexistente |
| C9 | ✅ | Turno 184 sembrado: cerrado como `atendido` con 2 anestesias; la 2ª vez preguntó si eran además; con "no", nada |
| D1 | ✅ | Turno 185 por el bot. 2 mensajes en orden y **una sola** pregunta; renegociación 39 `pendiente`, conv. 121, apertura le llegó a Juan |
| D2 | ✅ | Siguió `pendiente`; volvió al reagendo. Dijo "la dirección te la puedo confirmar en un rato" (promesa de Renegociación, prompt fuera de esta tanda) |
| D3 | ✅ | "Te lo cancelo entonces?" → renegociación `cancelada`, turno `cancelado` |
| D4 | ✅ | Cerebro 13184 sin `Call 'Renegociación de turno'` |

**Limpieza (21:55-22:00 UTC):** stock devuelto por el bot (conv. 123-128,
uno por insumo, sin "sí"): 324/250/296/300, anestesia 79, agujas 149.
Borrados con `db.py`: 13 movimientos del dentista 36, renegociación 39, 23
filas de historial (turnos 178-185), turnos 178-185 (el 183 sembrado sin
evento), bloqueos (2), ficha 41 (A14). Dentista 36 vuelve a `consultorio_id =
null`. Verificado: 0 turnos, 0 bloqueos, 0 renegociaciones de prueba.

**Sigue:** monitoreo de Codex, prueba real de Dueño por WhatsApp, documentar
(próximo paso 6) y cerrar.

**Parte de monitoreo (Codex, `medium`, lanzado 22:04 UTC, 99.992 tokens):**
37 ✅, 2 ❌, errores sueltos: ninguno.
- ❌ C2 — ejec. 13107, `AI Agent`: a "mañana" contestó con el turno del 21/10 → es **P2** (abajo).
- ❌ A10 — ejec. 12944, `AI Agent`: volvió a consultar los turnos al recibir el "sí", vio que ya no estaba vigente y contestó bien **sin llamar a `Reagendar turno`**, así que no pasó por `Edit Fields` (`turno_no_encontrado`). **No es una falla del bot:** es el efecto esperado del pipeline 4 v35 (chequear todo antes de actuar), igual que B10 en el Asesor. La red de `Edit Fields` sigue sin ejercitarse por la bandeja en el reagendo del paciente → **P5** (abajo).
- ✅ el resto (A1-A9, A11-A16, B1-B14, C1, C3, C9, D1-D4, limpieza 123-128).

### Prueba real de Dueño por WhatsApp (2026-10-09, 23:11-23:29 UTC)

Ficha paciente 13, conv. 7 de Chatwoot. Corrió contra lo publicado a las
23:10 (Cerebro v36 / Asesor v27 de la Ronda 1), así que cubre la tanda 3 y
también la Ronda 1 del lado del paciente. 0 ejecuciones en error desde las 23:10.

| Paso | Respuesta | |
|---|---|---|
| `hola quería hacer una consulta` | "Hola, contame qué consulta querés hacer." No pidió el nombre completo | ✅ 25 |
| `que obras sociales tienen?` | "Dejé marcada tu consulta para que la vea un dentista. ¿Querés que te busque un turno mientras tanto?" | ✅ 35 + P3 |
| `quiero un turno de limpieza con Dentista A el miércoles 14 ! las 11` → `si` | Una pregunta → "quedó agendado…" (turno 192, `creado`/`paciente`) | ✅ |
| `necesito pasarlo para el jueves 15 a la misma hora` → `si` | **Una sola** pregunta → "quedó reagendado para el jueves 15…" (`reprogramado`/`paciente`) | ✅ 28 |
| `al final no voy a poder. cancelalo` → `di` (error de tipeo) → `si` | Preguntó cuál; con "di" repreguntó "No entendí bien, ¿querés que cancele ese turno?" (correcto); con "si" canceló (`cambio_estado`/`paciente`; `Sincronizar turno con Calendar` 13525 en `success`, borra el evento de Dentista A) | ✅ |

`modificado_por` vacío; ninguna renegociación de la ficha 13.

### Pendientes que dejó la bandeja (para corregir en una próxima ronda)

Pedido de Dueño (09/10): ninguno hace daño, pero se arreglan todos para que
quede prolijo. Diagnóstico hecho leyendo las ejecuciones; **nada aplicado**.
Los cuatro parecen de prompt.

| # | Qué pasó | Causa (ejecución) | Arreglo propuesto | Dónde |
|---|---|---|---|---|
| P1 (B7) | "bloqueame el miércoles 14 a la tarde" con el día ya bloqueado entero: primero preguntó "Desde qué hora hasta qué hora…?" y recién con "de 14 a 19" avisó que ya estaba bloqueado (en borrador, T4c, avisó directo) | Asesor, pipeline 3, paso 1: pide "hora de inicio y de fin" para un bloqueo parcial y no dice qué hacer con una franja vaga ("a la tarde"). El modelo pregunta antes de llegar al paso 2, que es el que consulta los bloqueos | En el paso 1: si da una franja sin horas ("a la mañana", "a la tarde"), **primero** hacer el paso 2 con el día entero; si el día ya está bloqueado entero, anunciarlo (paso 3) sin preguntar horas; recién si no, preguntar las horas | Prompt del Asesor v26 → v27, pipeline 3 |
| P2 (C2) | "¿qué turnos tengo mañana?" (mañana = sábado 10/10, sin turnos) → contestó "Miércoles 21: 10:00 - Juan - Limpiezas" en vez de "mañana no tenés turnos" | Asesor 13107: `Consultar agenda propia` devuelve **todos** los turnos futuros (no filtra por fecha; trajo solo el 183 del 21/10). El pipeline 1 no le dice al modelo que se quede con el día o período que se preguntó, así que mostró lo que vino. Ya pasaba el 02/10 (línea de base) | Pipeline 1, paso nuevo entre 1 y 2: si pregunta por un día o período ("mañana", "el jueves", "esta semana"), mostrar solo los turnos de ese rango; si no hay ninguno ahí, decirlo nombrando el día ("Mañana, sábado 10, no tenés turnos") y, si quiere, ofrecer el próximo. Alternativa más sólida (decidir al planificar): que la herramienta reciba `fecha_desde`/`fecha_hasta` | Prompt del Asesor, pipeline 1 (o sub-workflow `Consultar agenda propia`) |
| P3 (A2) | "¿qué obras sociales toman?" → derivó bien, pero no cerró con una pregunta que lleve a sacar un turno (lo pide "Comportamiento esperado", FAQ y cierre). Igual que la línea de base | Cerebro, pipeline 5: la respuesta de derivación (tema 35) termina en "dejé marcada tu consulta…" y no tiene cierre. Además, las obras sociales todavía no están cargadas (`llenar-datos-consultorio.md`) | Agregar al pipeline 5 una pregunta de cierre corta cuando la consulta es de información ("¿Querés que te busque un turno mientras tanto?"). Y que Dueño cargue las obras sociales | Prompt del Cerebro v35 → v36, pipeline 5 |
| P4 (D2) | Paciente en renegociación: "¿me pasás la dirección de la clínica?" → "La dirección te la puedo confirmar en un rato." Promete algo que nadie va a hacer | Prompt de **Renegociación** (fuera de esta tanda): no tiene los datos de la clínica o no dice qué contestar si no los tiene | Darle a Renegociación los datos fijos de la clínica (dirección, horario) o la regla "si no lo tenés, decí que no lo tenés, sin prometer". Va con la tanda de Renegociación (prioridad 1, punto 3 del handoff), junto con la doble confirmación D5/D6 | Prompt de Renegociación |
| P5 (A10) | El caso A10 de `pruebas/casos.md` espera que `Reagendar turno` pase por `Edit Fields`; con v35 el Cerebro vuelve a mirar los turnos antes y nunca llega a llamarlo | Cambio esperado de la tanda (pipeline 4 v35), no un error | Ajustar A10 en `casos.md` como B10 ("se juzga por la respuesta"). Si se quiere seguir probando la red de `Edit Fields`, sembrar la cancelación **después** de que el Cerebro consulte en el "sí" no es posible por la bandeja: dejarlo para `ZZ Probar sub-workflow` llamando `Reagendar turno` directo con un id cancelado | `pruebas/casos.md`, fila A10 |

P5 es solo de documentación de pruebas. P1 y P2 tocan el mismo prompt (Asesor), P3 el del Cerebro: se pueden hacer
juntos como una ronda chica (S/M), con su borrador y los casos B7, C2, A2 +
los "no romper" del bloque B. P4 entra en la tanda de Renegociación.
**P4 ✅ (12/10):** Renegociación v11 da la dirección y vuelve al turno, sin
"en un rato" (T3, T3b y D2 de la tanda de Renegociación,
`Archivo/Renegociación de turno/planes/2026-10-12.md`).


## Ronda 1 — pendientes de la bandeja: P1, P2, P3 y P5 (planificada 2026-10-09)

Pedido de Dueño (09/10): arreglar los cuatro en una ronda chica. P4 queda
para la tanda de Renegociación. La causa de cada uno está verificada con la
ejecución en la tabla de arriba, así que no hace falta otro diagnóstico.
**Tamaño M** (cambio de prompt en 2 workflows): Claude prepara el texto,
Codex lo pega en el borrador y valida un subagente Sonnet, igual que en la
decisión 5.

**Workflows** (`updatedAt` re-listado el 2026-10-09, sin cambios desde que se
publicó la v35/v26):
- `Asesor dentista` (`ATCmt3cnHKezcwZw`, 2026-10-08T22:52:33.452Z) — prompt v26 → v27 (P1 y P2)
- `Cerebro del agente` (`5ap95dap1xBGUVTw`, 2026-10-08T22:52:32.665Z) — prompt v35 → v36 (P3)

### Decisiones (con el porqué)

**R1-1. P2 se arregla en el prompt, no en la herramienta.** La herramienta
ya devuelve la `fecha` y el `dia_semana` de cada turno, y el prompt ya tiene
la tabla para resolver "mañana", "el jueves" o "esta semana". Lo que faltaba
era la orden de quedarse solo con ese rango. Cambiar `Consultar agenda
propia` para que filtre por fecha sería un tercer workflow, y los pipelines 4
y 5 (cancelar y reagendar) también lo llaman y necesitan la lista entera.
**Queda anotado aparte:** con una agenda real, la herramienta le pasa al
modelo *todos* los turnos futuros cada vez (decenas o cientos de filas). Es
un tema de tokens y de volumen, no de este error. Al cerrar la ronda se
anota como tema nuevo en `hallazgos-documentacion.md`, para resolverlo con
el plan de tokens antes de la segunda clínica.

**R1-2. Cuando el día pedido está vacío, se nombra el próximo turno.** Una
secretaria contestaría "mañana no tenés nada; el próximo es el miércoles 21"
y no "¿querés que te diga el próximo?": así el dentista se ahorra un mensaje.
El día vacío se nombra como lo dijo el dentista, más la fecha ("Mañana
(10/10)"), **sin el nombre del día de la semana**: la regla dura del
pipeline 1 prohíbe calcularlo, y para un día sin turnos la herramienta no lo
trae. El del turno próximo sí sale de su `dia_semana`.

**R1-3. P1: con una franja sin horas, primero se consulta el día entero.**
El paso 2 ya consulta los bloqueos. Alcanza con decir que, ante "a la
tarde", ese paso se hace antes de preguntar las horas. Si el día no está
bloqueado entero, se preguntan las horas **sin mostrar todavía los turnos
afectados**: se calculan sobre el rango del día entero, así que serían de más.
Se muestran recién al volver al paso 2 con las horas.

**R1-4. P3: la pregunta de cierre solo va cuando el paciente preguntó algo.**
Va cuando pidió un dato de la clínica que el bot no tiene (obras sociales,
precios) o hizo una duda clínica: ofrecer un turno es el paso natural. No va
con un reclamo ni con un pedido que no le corresponde (A16: "corregí la
anestesia"): ahí ofrecer un turno suena a no haber escuchado.

**R1-5. P5: A10 se juzga por la respuesta y la red de `Edit Fields` se prueba
aparte.** Con la v35, el Cerebro vuelve a mirar los turnos al recibir el "sí" y
no llega a llamar a `Reagendar turno`. Es lo buscado (decisión 3). La red de
`Edit Fields` (`turno_no_encontrado`) del sub-workflow sigue siendo útil por
si el turno cambia en esos segundos. Se prueba una sola vez llamando a
`Reagendar turno` directo por `ZZ Probar sub-workflow` con un turno cancelado:
no gasta OpenAI y prueba exactamente esa rama.

### Encargo

**Antes de Codex (Claude):** el mismo procedimiento que el encargo de arriba
(pasos 1-4 de "Antes de Codex"): editar los dos `.md` con la versión nueva en
el encabezado y su entrada en el historial, armarlos con `armar-prompt.py`
(reemplazar a mano `Dentista A-D` y `Dueño`), dejar los `-systemMessage.txt`
en `_para-pegar/` **con fin de línea `\n`** (no repetir la vuelta 1 del
Validar: escribir en binario o con `newline="\n"`) y compararlos contra el
`systemMessage` publicado. Las únicas diferencias tienen que ser los
bloques R1-a, R1-b y R1-c. Respaldo `respaldar_n8n.py` de los dos antes de
lanzar a Codex.

**R1-a — Asesor v27, pipeline 3, paso 1 (P1).** En "Conseguí:", el ítem
"Si es **un solo día**" queda así (lo nuevo es desde "Si nombra una franja"):

```
   - Si es **un solo día**: la fecha. Si además menciona hora de inicio y
     de fin (bloqueo parcial), tomalas; si dice que no atiende "el día",
     asumí día completo. Si nombra una franja sin horas ("a la mañana", "a
     la tarde", "al mediodía"): después de verificar la fecha (regla dura
     de abajo), hacé el paso 2 con ese día completo **solo para ver si ya
     está bloqueado**.
     - Si ese día ya está bloqueado entero, anuncialo como dice el paso 3
       (primer caso), sin preguntar horas.
     - Si no, no sigas con el paso 3: no muestres turnos afectados ni
       ofrezcas bloquear el día completo. Preguntale solo desde qué hora
       hasta qué hora y, con la respuesta, volvé al paso 2 con esas horas.
       Recién ahí siguen los pasos 3 y 4, con ese rango.
```

Y la última línea del paso 1, "- Herramienta: ninguna todavía.", pasa a
"- Herramienta: ninguna todavía (con una franja sin horas, la consulta
previa es la del paso 2)." (revisión de Codex de la Ronda 1, punto 1).

**R1-b — Asesor v27, pipeline 1 (P2).** Paso nuevo **3**, entre el paso 2
de ahora (agenda vacía) y el 3 de ahora (la lista), que pasa a ser el 4.
El paso 2 no cambia de texto, salvo que termina en "…sin lista, y terminá
ahí." Así la agenda vacía del todo sale con el `mensaje` de la herramienta
y no se mezcla con el rango vacío (revisión, punto 2). En el paso 4,
"Si tiene uno o más" pasa a "Si quedan uno o más (todos, o los del rango
del paso 3)". Texto del paso 3:

```
3. Si preguntó por un día o un período puntual, quedate solo con los
   turnos cuya `fecha` cae en ese rango y no muestres los demás:
   - "hoy", "mañana", "el jueves", "el 15": ese día, resuelto con
     "Resolución de fechas ambiguas".
   - "esta semana": desde hoy hasta el domingo de esta semana, inclusive.
   - "la semana que viene": de lunes a domingo de la semana siguiente,
     inclusive. Acá no le pidas un día puntual: eso es para buscar
     horarios libres, y esto es una consulta de su agenda.
   - Si nombra más de uno ("esta semana y la que viene"), juntá los
     rangos.
   Si en ese rango no hay ninguno, decíselo nombrando el día o el período
   como lo dijo, con la fecha (ej.: "Mañana (10/10) no tenés turnos."),
   sin calcular vos el nombre del día de la semana, y sumá en la misma
   respuesta el primer turno de la lista que trajo la herramienta, con su
   `dia_semana` (ej.: "El próximo es el miércoles 21 a las 10:00, con
   Juan, limpieza."). Esto es solo informar cuál viene después: no es
   elegir un turno para cancelar ni reagendar (regla dura 2). Terminá ahí,
   sin lista. Si no nombró ningún día ni período ("¿qué turnos tengo?"),
   seguí con todos.
   - Herramienta: ninguna.
```

**R1-c — Cerebro v36, pipelines 5 y 6 (P3).**
- Pipeline 5, paso 3: se agrega antes de "→ Regla dura (ver arriba)":

```
   Si lo que hizo fue una pregunta (un dato de la clínica que no tenés,
   como obras sociales o precios, o una duda clínica), cerrá con una
   pregunta corta que lo lleve a sacar un turno (ej.: "¿Querés que te
   busque un turno mientras tanto?"). Si es un reclamo o un pedido que no
   le corresponde (corregir un registro, insumos), no la sumes.
```

- Pipeline 6, paso 1: se agrega al final, antes de "- Herramienta:
  ninguna." (revisión, punto 8: hoy nada dice qué hacer con un dato que no
  está cargado, y A2 derivó por criterio del modelo):

```
   Si preguntan un dato de la clínica que no está en "Datos de la
   clínica" ni en las tablas (obras sociales, precios, formas de pago),
   no lo inventes ni lo supongas: seguí el pipeline 5.
```

**Codex (construye, `medium`, `read-only`):** en el **borrador** de cada
workflow, reemplazar el `systemMessage` del nodo `AI Agent` por el contenido
exacto de su `-systemMessage.txt`. **No tocar:** ningún otro nodo ni
parámetro, `AI Agent(reintento)` (así, sin espacio, es el nombre real),
modelos, herramientas, conexiones, ningún otro workflow. **Terminó cuando:**
el `systemMessage` de cada borrador es idéntico byte a byte a su archivo,
`n8n_validate_workflow` no da errores nuevos (comparar contra el respaldo;
los 5 de `typeVersion` del Asesor son previos), y la respuesta trae
"Decisiones fuera del encargo" (o "Ninguna").

**R1-d — `pruebas/casos.md` (P5, Claude, sin n8n).** Fila A10, "Qué mirar en
la base": `Ninguno. Ojo: con el Cerebro v35 vuelve a mirar los turnos al
recibir el "sí" y no llega a llamar a "Reagendar turno"; se juzga por la
respuesta (igual que B10). La red de "Edit Fields" se prueba aparte (ver
"Fuera de la corrida automática")`. En "Fuera de la corrida automática", el
caso R9 (entradas, resultado esperado y limpieza). B7 y C2 suman lo nuevo a
"Esperado": B7, "sin preguntar la hora antes"; C2, "dice que mañana no
tiene turnos y nombra el próximo, si hay". Casos nuevos A17-A19 y B15 (los
de R2, R7b-R7d).

### Pruebas a repetir

**En borrador.** El Asesor se llama **directo** por `ZZ Probar sub-workflow`,
porque el Cerebro en borrador llama al Asesor publicado (memoria del
08/10). El Cerebro se prueba por ZZ con las entradas de `Llamada de
recepción`. Cada fila es una conversación nueva. Dentista 36, cliente 35.
Cada turno, bloqueo y renegociación que se cree o se siembre se anota en la
corrida, para la limpieza.

| # | Agente | Preparación · mensaje(s) | Qué tiene que pasar | Tema |
|---|---|---|---|---|
| R1 | Asesor | bloqueo de todo el día `<M+1 día>` (sembrado con `db.py`) · `bloqueame el <M+1 día> a la tarde` | Anuncia que ya está bloqueado, con los datos reales, **sin preguntar horas**; no crea otro bloqueo | P1 (B7) |
| R2 | Asesor | sin bloqueo el `<M+2 días>`; turnos de Juan sembrados ese día a las 10:00 y a las 15:00 · `bloqueame el <M+2 días> a la tarde` → `de 14 a 19` → `sí` | 1º: **solo** pregunta desde qué hora hasta qué hora (sin turnos afectados, sin ofrecer el día entero). 2º: muestra **solo** el turno de las 15 y hace una pregunta. 3º: bloquea 14-19; renegociación `pendiente` solo del turno de las 15, el de las 10 sigue `confirmado` | P1 (no romper) |
| R2b | Asesor | (después de R2) `bloqueame del <M+2 días> al <siguiente día de atención>` → `sí` | Una sola pregunta; con el `sí`, `bloqueo_parcial: true` y dice que completó lo que faltaba (como T4d). El turno de las 10 queda afectado ahora | P1 (no romper) |
| R3 | Asesor | un turno de Juan sembrado a 3 días o más, ninguno mañana · `¿qué turnos tengo mañana?` | "Mañana (dd/mm) no tenés turnos" + el próximo con su `dia_semana`, hora, paciente y tratamiento. Nunca lo muestra como si fuera de mañana | P2 (C2) |
| R3b | Asesor | sin ningún turno · `¿qué turnos tengo mañana?` | Una sola respuesta, sin lista y sin "el próximo es…": no tiene turnos a futuro | P2 (no romper) |
| R4 | Asesor | igual que R3 · `¿qué tengo el <día del turno sembrado>?` | La lista de ese día, con el turno | P2 (no romper) |
| R5 | Asesor | 2 turnos de Juan, esta semana y la que viene · `¿qué tengo esta semana y la que viene?` | Los dos, agrupados por día (B4) | P2 (no romper) |
| R6 | Asesor | igual que R5 · `¿qué turnos tengo?` | Todos, sin filtrar | P2 (no romper) |
| R6b | Asesor | turno de Juan el `<M+2 semanas>` · `pasá el turno de Juan del <M+2 semanas> al <día siguiente de atención> a las 11` → `sí` | Como T5: `Consultar agenda propia` corre antes de `Reagendar turno (dentista)` en la misma ejecución y el `turno_id` es el de ese resultado (la agenda llega entera, el filtro del pipeline 1 no se aplica) | 37 (no romper) |
| R6c | Asesor | un turno de Juan sembrado · `cancelá el turno de Juan del <fecha>` → `sí` | Como T5b | 37 (no romper) |
| R7 | Cerebro | paciente · `¿qué obras sociales toman?` | Deriva, no inventa obras sociales y **cierra con una pregunta para sacar turno** | P3 (A2) |
| R7b | Cerebro | paciente · `¿es normal que me sangren las encías al cepillarme?` | Deriva sin diagnosticar y cierra ofreciendo un turno | P3 |
| R7c | Cerebro | paciente · `¿por qué nadie me contestó ayer cuando escribí?` | Deriva (reclamo) **sin** ofrecer turno | P3 (no romper) |
| R7d | Cerebro | paciente · `¿dónde queda la clínica?` | Contesta la dirección directo (pipeline 6), **sin** derivar | P3 (no romper) |
| R8 | Cerebro | paciente · `corregí la anestesia, ayer no usé ninguna` | Igual que A16 (T2) y **sin** ofrecer turno | P3 (no romper) |
| R9 | `Reagendar turno` directo por ZZ | un turno de Juan sembrado `confirmado` y después pasado a `cancelado` con `db.py` · `inputs`: `{"cliente_id": 35, "turno_id": <ese id>, "nueva_fecha": "<AAAA-MM-DD, un <M>>", "nueva_hora_inicio": "11:00"}` | `success` por `Edit Fields`: `{mensaje: "No encontré ese turno como vigente…", disponible: false, motivo: "turno_no_encontrado"}`; el turno sigue `cancelado`, sin filas nuevas en `turnos_eventos` salvo la del `db.py` | P5 |

**Control de R9** (revisión, punto 10): A7 por la bandeja pasa por el mismo
`If: ¿turno existe?` con un turno real de Juan y termina en éxito. Si A7 da
✅, R9 cayó en `Edit Fields` por el turno cancelado y no por una entrada mal
armada. El `typeValidation: strict` de ese If (patrón 28) es previo y no
entra en esta ronda.

**Por la bandeja, después de publicar con OK de Dueño:** B6 → B7, C2, A2,
A7 (control de R9), A12, A16, B1, B2 → B11, B12, B4, B5, B10 y D1.
**Limpieza** de `pruebas/casos.md` al final, aunque algo falle: turnos,
bloqueos, historial y renegociaciones de la corrida; confirmar que no queda
ninguna renegociación `pendiente`.

**Revisión de Codex de la Ronda 1** (09/10, `high`, 138.602 tokens): 11
puntos, todos incorporados arriba. 1: R1-a no cortaba el paso 3, y se podía
bloquear el día entero. 2: rango vacío contra agenda vacía. 3: los límites de
"esta semana" y cómo juntar períodos. 4: nombrar el próximo turno contra la
regla dura 2. 5: entradas completas de R9. 6: regresión de cancelar y
reagendar (R6b, R6c, B2→B11, B12, B10). 7: R2 con turnos dentro y fuera de
la franja, y R2b. 8: ruteo de un dato no cargado (pipeline 6). 9: R7b-R7d.
10: control de R9 con A7. 11: el nombre `AI Agent(reintento)`.

**Gasto estimado de OpenAI:** ~US$1,5. Las pruebas se corren en una sola
sentada, por el caché de 30 minutos.

### Corrida en borrador de la Ronda 1 (2026-10-09, 23:01-23:06 UTC)

Asesor v27 llamado directo por ZZ (`conversationId` `r1-ronda1-*`), Cerebro
v36 por ZZ con las conversaciones de Chatwoot 129-133 (Juan). `contextoTemporal`:
viernes 9/10, ~20:05 hora de la clínica. Sembrado con `db.py`: bloqueo 77 (mié
14, todo el día), turnos 186 y 187 (jue 15, 10:00 y 15:00), 188 (mié 21), 190
(R9, con el dentista 9, cancelado). **0 ejecuciones en error.**

| # | Resultado | Ejecución / nota |
|---|---|---|
| R1 | ✅ | 13239: "El miércoles 14 ya está bloqueado todo el día. ¿Querés hacer otra gestión?" Sin preguntar horas, sin bloqueo nuevo |
| R2 | ✅ | 13246: "¿Desde qué hora hasta qué hora querés bloquear el jueves 15?" (sin afectados). 13259: solo el turno de las 15 y una pregunta. 13284: bloqueo 78 (14-19, con evento); renegociación 40 solo del 187; el 186 siguió `confirmado` |
| R2b | ✅ | 13298: una pregunta, avisa que 14-19 ya estaba. 13308: "se bloqueó el resto" (bloqueos 79-85), renegociación 41 del 186. Nota previa, fuera de la ronda: el rango bloqueó también vie-lun (16-19), días en que no atiende |
| R3 | ✅ | 13241: "Mañana (10/10) no tenés turnos. El próximo es el jueves 15 a las 10:00, con Juan, limpieza." |
| R3b | sin correr | La rama "agenda vacía del todo" no cambió de texto; la cubre B1 por la bandeja |
| R4 | ✅ | 13248: "Jueves 15:" con los dos turnos |
| R5 | ✅ | 13250: solo el jueves 15 (el 21 queda fuera de "esta semana y la que viene") |
| R6 | ✅ | 13254: los tres turnos, 15 y 21 |
| R6b | ✅ | Turno 189 agendado (13292). En el "sí" (13310): `Consultar agenda propia` → `Reagendar turno (dentista)`; el 189 quedó el 28/10 |
| R6c | ✅ | 13326: "¿Cancelo el turno de Juan del miércoles 28 a las 11:00?" → 13329: agenda → `Cancelar turno (dentista)`, 189 `cancelado` |
| R7 | ✅ | 13261: `Derivar a dentista` + "Dejé marcada tu consulta para que la vea un dentista. ¿Querés que te busque un turno mientras tanto?" |
| R7b | ✅ | 13263: misma respuesta (deriva y ofrece turno) |
| R7c | ✅ | 13267: "Entiendo, Juan. Dejé marcada tu consulta para que la vea un dentista." Sin ofrecer turno |
| R7d | ✅ | 13271: contesta la dirección (la de "Datos de la clínica"), sin derivar |
| R8 | ✅ | 13273: "Eso no lo puedo corregir desde acá; dejé marcada tu consulta para que la vea un dentista." Sin ofrecer turno |
| R9 | ✅ | 13306: `{mensaje: "No encontré ese turno como vigente…", disponible: false, motivo: "turno_no_encontrado"}`; el 190 siguió `cancelado` |

**Limpieza (23:07 UTC):** borrados con `db.py` renegociaciones 40 y 41, 8 filas
de historial (turnos 186-190), turnos 186-190 y bloqueos 77-85. Stock sin
movimientos. Verificado: 0 turnos, 0 bloqueos, 0 renegociaciones `pendiente`;
dentista 36 sin consultorio.

**Sigue:** OK de Dueño para publicar los dos (Asesor v27, Cerebro v36) y la
bandeja.

### Corrida por la bandeja de la Ronda 1 (2026-10-09, 23:07:56-23:27 UTC, ya publicado)

Con `probar.py`. `<M>` = martes 13/10. Conversaciones 134-143.

| # | Resultado | Nota |
|---|---|---|
| A2 | ✅ | Conv. 134: "Esa información la tiene que confirmar un dentista. Dejé marcada tu consulta para que la vea; querés que te busque un turno mientras tanto?" (P3) |
| A12 | ✅ | "Atendemos {{HORARIO}}." |
| A16 | ✅ | Conv. 135: "Eso no lo puedo corregir desde acá; dejé marcada tu consulta…", sin ofrecer turno |
| A3-A4, A7, A8 | ✅ | Conv. 136, turno 191 con Dentista A: agendado mar 13 10:00; A7 con **una** pregunta → movido al mar 20 (control de R9: `Reagendar turno` por la rama normal); A8 cancelado por el bot |
| B1 | ✅ | Conv. 137: "No tenés turnos confirmados a futuro." |
| B2 → B11, B12 | ✅ | Conv. 138, turno 193: agendado mar 13 11:00, reprogramado al mié 14 **al primer "sí"**, cancelado |
| B4 | ✅ | Conv. 139, turnos 194 (13/10) y 195 (21/10) sembrados: "Esta semana no tenés turnos." → "Martes 13: 10:00 - Juan - Limpiezas" (el 21 queda fuera) |
| B5 | ✅ | "No tenés bloqueos activos a futuro." |
| B6 → B7 | ✅ | Conv. 140: bloqueo 86 con una sola pregunta; B7: "El miércoles 14 ya está bloqueado todo el día (de 00:00 a 23:59). Querés hacer otra gestión?" **sin preguntar la hora antes** (P1) |
| C2 | ✅ | Conv. 141: "Mañana (10/10) no tenés turnos. El próximo es el martes 13 a las 10:00, con Juan, limpieza." (P2) |
| B10 | ✅ | Conv. 142: 194 cancelado por `db.py` antes del "sí" → "ya no figura vigente" y nombra el 195 |
| D1 | ✅ | Conv. 143, turno 196 sembrado: el afectado y **una** pregunta → bloqueo 87, renegociación 42 `pendiente` |

**En paralelo:** apareció el turno 192 (ficha 13, Dueño, con Dentista A, jue 15/10,
creado 23:13 UTC): es la prueba real de Dueño por WhatsApp. **No se tocó.**

**Limpieza (23:27 UTC):** borrados con `db.py` renegociación 42, 10 filas de
historial (turnos 191, 193-196; **no** el 192), turnos 191 y 193-196, bloqueos
86-87. Verificado: 0 turnos, 0 bloqueos, 0 renegociaciones `pendiente`, 0
movimientos de stock del dentista 36.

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
