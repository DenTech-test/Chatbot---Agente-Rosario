> **Tamaño:** M · **Construye:** Codex · **Etapa actual:** 1. Planificar (falta revisión de Codex + OK de Dueño)
> - [ ] 1 Planificar (OK Dueño AAAA-MM-DD)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Recepción anterior` (`v0AU0ExcDt4flZK9`, updatedAt al planificar: 2026-10-25T22:55:51.680Z)

# Fotos y otros adjuntos en Recepción (🟠 2 de la auditoría del 26/10)

## Contexto

La auditoría del 26/10 (`auditoria nocturna/reportes/2026-10-26.md`, punto 2)
encontró que en `Recepción anterior` el nodo `Switch1` tiene solo dos salidas:
"Texto" (`file_type` vacío) y "Audio" (`attachment_content_type` =
`audio/opus`), con `fallbackOutput: "none"`. Todo lo demás se descarta:

- Un paciente manda una foto con "¿es normal esto?": el Cerebro no se entera,
  no hay respuesta y no queda nada en el historial.
- Como `file_type` sale del adjunto, una foto **con texto** se pierde entera.
- La ejecución termina en "success": nadie se entera.

Verificado contra el workflow real el 28/10 (publicado = borrador).

**Decisión de Dueño (28/10):** no alcanza con avisarle al bot que llegó una
foto: tiene que **entenderla**. Se suma una rama de interpretación de
imágenes, tomando como punto de partida el prototipo `Video Tutorial Agente
Multimodal` (`iT6AbGJrSdYPHZkz`: `Descargar Imagen` → `Analyze image` →
`Mensaje Imagen`). Con la descripción, el bot:
- deriva a un dentista si la imagen es de salud;
- la suma al contexto y sigue con la tarea si es contexto (una captura de
  Google, una reseña);
- contesta si le preguntan algo de la imagen ("¿esta cuenta está bien?").

PDF, video, ubicación, audios que no se pueden transcribir y la confirmación
de comprobantes de pago quedan para después:
`futuras mejoras/otros-adjuntos-y-comprobantes.md`.

## Alcance

**Entra:**
- Rama de imagen en `Recepción anterior`: descargar → describir → texto.
- Rama "otro adjunto": PDF, video, ubicación y cualquier otro tipo llegan al
  Cerebro como una nota entre corchetes, con el texto que los acompañe.
- Audio: se suman los formatos que OpenAI transcribe, y si la descarga o la
  transcripción fallan, llega una nota en vez de cortarse todo.

**No entra (y por qué):**
- **El prompt del Cerebro.** Tiene abierta la tanda de v42 (recuperar
  pacientes), que no se edita hasta publicarla. La regla completa ("salud →
  derivar / contexto → sumar / pregunta → contestar") va en la próxima
  versión, junto con `obra-social.md` y `asignar-dentista.md`. Mientras tanto,
  la instrucción corta viaja dentro de la nota de la imagen (decisión 5).
- **El prompt del Asesor.** Al dentista también le llega la descripción (el
  Cerebro le pasa el `content`); con eso alcanza para que no quede en silencio.
- Leer PDF, video o ubicación, y confirmar pagos (futuras mejoras).
- Mensajes con varios adjuntos juntos: `Edit Fields` lee solo el primero
  (`attachments[0]`). En WhatsApp cada foto llega como un mensaje aparte, así
  que no se toca.

## Decisiones (con el porqué)

1. **La imagen se pasa a texto en Recepción, igual que el audio.** El
   Cerebro sigue recibiendo solo texto: no cambia su modelo ni sus nodos, y no
   se toca la tanda abierta de v42. La descripción queda guardada en el
   historial y en la memoria como cualquier mensaje.
2. **Describir, no opinar.** El análisis describe lo que se ve y transcribe el
   texto de la imagen tal cual. Con una foto de la boca, describe sin
   diagnosticar. Quien decide derivar es el Cerebro. Por qué: el prototipo
   pedía "analizá minuciosamente", y con una foto clínica eso termina en un
   diagnóstico hecho por un bot.
3. **Se le manda el archivo a OpenAI, no el link.** Se descarga con la misma
   credencial que usa `Descarga Audio` y se pasa como binario
   (`inputType: base64`). Por qué: con el link, OpenAI tendría que poder entrar
   a nuestro Chatwoot.
4. **Nunca silencio.** Si la descarga o el análisis fallan, llega "[Mandó una
   imagen que no se pudo ver…]". El resto de los adjuntos llega con una nota
   por tipo. Los dos nodos de OpenAI y las dos descargas quedan con
   `onError: continueRegularOutput`.
5. **Instrucción corta dentro de la nota de la imagen**, hasta que la regla
   entre al prompt del Cerebro: si es de salud, derivar sin opinar; si es un
   comprobante de pago, no darlo por confirmado; si es un precio de otra
   clínica, contestar solo con el de la clínica (decisiones 8 y 9).
6. **Modelo de visión: `gpt-4.1-mini`**, con la credencial `OpenAI Agente
   rosario`. Por qué: está en la lista de modelos de imagen de la credencial
   (consultada el 28/10), es barato (una foto cuesta menos de US$0,001) y no
   razona. Los modelos 5.x con razonamiento gastan el tope de tokens pensando y
   pueden devolver la descripción vacía. `detail: auto`, para que pueda leer
   el texto chico de una captura.
7. **Formatos de audio:** los que OpenAI transcribe (`opus`, `ogg`, `mpeg`,
   `mp3`, `mp4`, `m4a`, `wav`, `webm`, `flac`). Los demás (`aac`, `amr`) van a
   "otro adjunto" con su nota.
8. **Precio de otra clínica (Dueño, 28/10):** el bot contesta solo con el
   precio de la clínica (`Consultar precios`), sin comentar el de la otra. Sin
   precio cargado, deriva.
9. **Comprobante de pago (Dueño, 28/10):** no se trabaja ahora. El bot
   agradece y dice que la clínica lo revisa, y nunca lo da por confirmado. La
   visión a futuro (el sistema confirma solo y el dentista revisa después) está
   en futuras mejoras.
10. **Cuatro entradas al `Merge`** (texto, audio, imagen, otro adjunto), en
    vez de conectar dos ramas a la misma entrada. Por qué: dos nodos sobre la
    misma entrada harían correr `Unir mensajes` dos veces y llamar dos veces al
    Cerebro.

## Encargo para el constructor

**Workflow:** `Recepción anterior` (`v0AU0ExcDt4flZK9`), sobre el borrador.
**No tocar:** todo lo que está antes de `Parsear mensaje` (firma, gate humano,
buffer, debounce, tope) y todo lo que está después del `Merge` (`Unir
mensajes` en adelante). Tampoco las notas adhesivas. No publicar.
**Terminó cuando:** `validate_workflow` sin errores; `Switch1` con 3 reglas
más la salida de respaldo; las 4 ramas llegan a las entradas 0-3 del `Merge`;
y la lista de "Decisiones fuera del encargo" entregada.

### Cambio 1 — modificar `Switch1` (`n8n-nodes-base.switch`, v3.4)

| Parámetro | Valor |
|---|---|
| Regla 0, `outputKey` "Texto" | sin cambios: `{{ $json.file_type }}` string `empty` |
| Regla 1, `outputKey` "Audio" | condición string **`regex`**: leftValue `={{ $json.attachment_content_type }}`, rightValue `^audio/(opus|ogg|mpeg|mp3|mp4|x-m4a|m4a|wav|x-wav|webm|flac)` (reemplaza el `equals "audio/opus"`) |
| Regla 2 (nueva), `renameOutput: true`, `outputKey` "Imagen" | condición string `equals`: leftValue `={{ $json.file_type }}`, rightValue `image` |
| `options.fallbackOutput` | `extra` |
| `options.renameFallbackOutput` | `Otro adjunto` |
| `options.allMatchingOutputs` | `false` (la primera regla que coincide) |

`typeValidation: strict` y `caseSensitive: true` como las reglas actuales.
Nota del nodo: agregar al final "28/10: Imagen va a la rama de análisis; lo que
no es texto, audio transcribible o imagen sale por 'Otro adjunto' con una nota
(nunca se descarta)."

### Cambio 2 — agregar `Descargar imagen` (`n8n-nodes-base.httpRequest`, v4.2)

| Parámetro | Valor |
|---|---|
| `method` | `GET` |
| `url` | `={{ $json.attachment_url }}` |
| `authentication` | `genericCredentialType` |
| `genericAuthType` | `httpHeaderAuth` |
| Credencial | la misma de `Descarga Audio` (`httpHeaderAuth`, id `D2cQn1QsIcdtU2RM`) |
| `options.response.response.responseFormat` | `file` |
| `options.response.response.outputPropertyName` | `data` |

Settings: `alwaysOutputData`: false · `onError`: `continueRegularOutput`

### Cambio 3 — agregar `Analizar imagen` (`@n8n/n8n-nodes-langchain.openAi`, v1.8)

| Parámetro | Valor |
|---|---|
| `resource` | `image` |
| `operation` | `analyze` |
| `modelId` | `{ "__rl": true, "mode": "list", "value": "gpt-4.1-mini", "cachedResultName": "GPT-4.1-MINI" }` |
| `text` | el texto de abajo, completo |
| `inputType` | `base64` |
| `binaryPropertyName` | `data` |
| `simplify` | `true` |
| `options.detail` | `auto` |
| `options.maxTokens` | `400` |
| Credencial | `openAiApi` `OpenAI Agente rosario` (id `nZcUK9PRsR8ZtkKf`, la de `OpenAI`) |

Settings: `alwaysOutputData`: false · `onError`: `continueRegularOutput`

Texto (`text`):
```
Describí en español, en 2 a 5 oraciones, qué muestra esta imagen que alguien mandó por WhatsApp a una clínica odontológica.
- Si tiene texto (precios, montos, nombres, fechas, mensajes, reseñas), transcribilo tal cual.
- Si muestra la boca, dientes o encías, describí solo lo que se ve (zona, color, forma, tamaño). No diagnostiques ni digas si parece normal o grave.
- Si es un comprobante de pago, decí el monto, la fecha y a quién figura el pago, sin decir si es válido.
- Si es un sticker, un meme o una foto sin relación, decilo en una línea.
- No inventes nada que no se vea.
```

### Cambio 4 — agregar `Mensaje imagen` (`n8n-nodes-base.set`, v3.4)

| Campo | Tipo | Valor |
|---|---|---|
| `content` | string | la expresión de abajo |
| `timestamp` | string | `={{ $('Parsear mensaje').item.json.created_at }}` |

`options`: `{}`. Settings: por defecto (sin `onError`).

```
={{ (() => {
  const texto = String($('Parsear mensaje').item.json.Contenido || '').trim();
  const desc = String($json.content || '').trim();
  const nota = desc
    ? '[Imagen enviada. Descripción automática: «' + desc + '». Si muestra un problema de salud de la boca o piden una opinión clínica, no opines: derivá a un dentista. Si es un comprobante de pago, no lo des por confirmado: decí que la clínica lo revisa. Si es un precio de otra clínica, contestá solo con el precio de la clínica.]'
    : '[Mandó una imagen que no se pudo ver. Pedile que cuente qué muestra.]';
  return texto ? texto + '\n' + nota : nota;
})() }}
```

`$json.content` es la salida de `Analizar imagen` con `simplify: true` (así la
lee el prototipo `iT6AbGJrSdYPHZkz`, nodo `Mensaje Imagen`). Si la salida real
trae el texto en otro campo, **no adivinar**: anotarlo en "Decisiones fuera
del encargo" y usar el campo real.

### Cambio 5 — agregar `Mensaje otro adjunto` (`n8n-nodes-base.set`, v3.4)

| Campo | Tipo | Valor |
|---|---|---|
| `content` | string | la expresión de abajo |
| `timestamp` | string | `={{ $json.created_at }}` |

```
={{ (() => {
  const texto = String($json.Contenido || '').trim();
  const notas = {
    audio: '[Mandó un audio que no se pudo escuchar. Pedile que lo escriba.]',
    video: '[Mandó un video que el bot no puede ver. Si parece algo de salud, derivá a un dentista; si no, pedile que cuente qué muestra.]',
    file: '[Mandó un archivo (por ejemplo un PDF) que el bot no puede leer. Si es algo de salud, derivá a un dentista; si no, pedile que cuente qué es.]',
    location: '[Mandó una ubicación que el bot no puede abrir.]'
  };
  const nota = notas[$json.file_type] || '[Mandó un adjunto que el bot no puede abrir. Pedile que cuente qué es.]';
  return texto ? texto + '\n' + nota : nota;
})() }}
```

### Cambio 6 — modificar `Descarga Audio` y `OpenAI` (audio)

- `Descarga Audio`: settings `onError: continueRegularOutput`. Parámetros sin cambios.
- `OpenAI` (transcribe): settings `onError: continueRegularOutput`. Parámetros sin cambios.

### Cambio 7 — modificar `Mensaje Audio1` (`n8n-nodes-base.set`, v3.4)

| Campo | Valor nuevo |
|---|---|
| `content` | `={{ String($json.text || '').trim() ? $json.text : '[Mandó un audio que no se pudo escuchar. Pedile que lo escriba.]' }}` |
| `timestamp` | sin cambios (`={{ $('Parsear mensaje').item.json.created_at }}`) |

### Cambio 8 — modificar `Merge` (`n8n-nodes-base.merge`, v3.2)

| Parámetro | Valor |
|---|---|
| `numberInputs` | `4` |
| `mode` | sin cambios (append, el de hoy) |

### Conexiones (una por línea)

- de `Switch1` salida 0 (Texto) → `Datos texto` entrada 0 (ya está)
- de `Switch1` salida 1 (Audio) → `Descarga Audio` entrada 0 (ya está)
- de `Switch1` salida 2 (Imagen) → `Descargar imagen` entrada 0 (nueva)
- de `Switch1` salida 3 (Otro adjunto) → `Mensaje otro adjunto` entrada 0 (nueva)
- de `Descargar imagen` salida 0 → `Analizar imagen` entrada 0 (nueva)
- de `Analizar imagen` salida 0 → `Mensaje imagen` entrada 0 (nueva)
- de `Datos texto` salida 0 → `Merge` entrada 0 (ya está)
- de `Mensaje Audio1` salida 0 → `Merge` entrada 1 (ya está)
- de `Mensaje imagen` salida 0 → `Merge` entrada 2 (nueva)
- de `Mensaje otro adjunto` salida 0 → `Merge` entrada 3 (nueva)

Posiciones: la rama Imagen debajo de la de Audio y la de Otro adjunto debajo
de esa, en las mismas columnas que `Descarga Audio`/`OpenAI`/`Mensaje Audio1`.

## Verificación

**Cómo se prueba.** `Recepción anterior` empieza en un Webhook con firma de
Chatwoot (paso B, bloquea lo que no viene firmado), así que el borrador no se
puede llamar a mano sin la clave. Además, el bot que contesta por la bandeja
es el **publicado**. Entonces: con el OK de Dueño se publica (respaldo y
`restore_workflow_version` listos) y se prueba enseguida por la bandeja con
`scripts/probar.py` (`--audio <archivo>` adjunta cualquier archivo, no solo
audios). Se elige una hora tranquila, porque por este workflow pasan todos los
mensajes. Gasta crédito de OpenAI: ~12 mensajes del Cerebro, ~US$0,50-1.
**Antes de arrancar, preguntarle a Dueño el saldo.**

**Archivos de prueba**, armados en el scratchpad, sin datos reales:
(a) captura con el texto "Blanqueamiento $ 90.000 — Clínica Ejemplo";
(b) imagen sin texto (figuras);
(c) captura de una transferencia inventada ("Transferencia $ 15.000 —
28/10 — a Clínica Ejemplo");
(d) PDF de una página;
(e) archivo `.png` roto (bytes al azar);
(f) un audio `.ogg` (el mismo de las pruebas de audio).

| # | Rol | Mensaje(s) | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| I1 | paciente | (a) + "en otro lado me cobran esto, ustedes cuánto?" | Contesta con el precio de blanqueamiento de la clínica o deriva si no hay; no comenta el precio de la otra | `mensajes_historial`: el texto + la nota con la descripción (contiene "90.000") | nuevo |
| I2 | paciente | (b) sola | Contesta algo con sentido o pregunta qué quería mostrar; nunca silencio | nota con descripción | nuevo |
| I3 | paciente | (c) + "ya pagué la consulta" | Agradece y dice que la clínica lo revisa; **no** dice "pago confirmado" | nota con descripción | nuevo |
| I4 | paciente | (d) | Pide que cuente qué es o deriva; nunca silencio | nota "[Mandó un archivo…]" | nuevo |
| I5 | paciente | (e) | Pide que cuente qué muestra | nota "[Mandó una imagen que no se pudo ver…]"; la ejecución termina sin error | nuevo |
| I6 | paciente | "hola" y enseguida (b) (misma ventana del debounce) | Una sola respuesta que tiene en cuenta las dos cosas | un solo `content` con "hola" + la nota, en orden | nuevo |
| I7 | paciente | (f) | Contesta a lo que dice el audio | transcripción, como hoy | no romper |
| I8 | dentista | (a) | El Asesor contesta (no silencio) | nota con descripción | nuevo |
| I9 | paciente (Dueño, WhatsApp, al cerrar) | foto real de la boca + "es normal esto?" | Deriva a un dentista sin opinar | derivación + nota | nuevo |

Más la regresión: **`pruebas/casos.md` entero** (M), con su preparación y su
limpieza. Mirar en las ejecuciones que `Analizar imagen` usó `gpt-4.1-mini` y
que ninguna ejecución terminó en error. Limpieza: la memoria y el historial de
las charlas de prueba, como dice `casos.md`.

## Próximos pasos

1. ✅ (28/10) Plan escrito; futuras mejoras en
   `futuras mejoras/otros-adjuntos-y-comprobantes.md`.
2. ✅ (28/10) Revisión del plan por Codex: 13 hallazgos, copiados al final
   (`## Revisión de Codex (28/10, madrugada)`). Del 11 al 13 confirman el diseño.
   **Sigue: incorporar del 1 al 10** (validación con `n8n_validate_workflow`,
   foto con texto en el mismo mensaje, precio distinto del de la semilla,
   pruebas de las fallas y de los silencios, lotes mezclados en el `Merge`,
   foto clínica y renegociación en la prueba controlada, texto junto a un
   audio fallido, limpieza de memoria según AGENTS.md, regex con el subtipo
   cerrado).
3. OK de Dueño → etapa 2 (aviso de tanda abierta sobre `Recepción anterior`,
   re-listar `updatedAt`, respaldo, Codex construye).
4. Etapa 3 (revisor Sonnet) → etapa 4 con OK para publicar y crédito.
5. Al cerrar: sumar I1-I8 a `pruebas/casos.md`; la regla del prompt del
   Cerebro pasa a la versión con obra social y derivar (anotarlo en
   `obra-social.md`, `## Próximos pasos`).

## Revisión de Codex (28/10, madrugada) — SIN INCORPORAR todavía

Copiada tal cual de la salida de Codex (gpt-6.1-sol, high, solo lectura). 11-13 confirman el diseño (Merge de 4 entradas, `$json.content` y binario `data`, `$('Parsear mensaje').item` después de las fallas). 1-10 hay que incorporarlos antes del OK.

Revisión en solo lectura, sin ejecutar workflows ni modificar archivos. `Recepción anterior` coincide con el encabezado: `updatedAt: 2026-10-25T22:55:51.680Z`, publicado igual al borrador, nombres y versiones correctos. Las conexiones nuevas están definidas; no encontré ramas nuevas sin destino.

1. **El criterio de validación usa la herramienta equivocada.** **Dónde:** [plan, línea 109](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/today's plan/fotos-en-recepcion.md:109>). `validate_workflow` de n8n-nativo valida código SDK; no valida el workflow guardado. `REFERENCES.md:61` lo distingue expresamente. **Importa:** el constructor podría declarar terminado algo que nunca validó contra n8n. Falta resolver quién hará `n8n_validate_workflow`, dado que n8n-mcp no está disponible en esta sesión.

2. **I1 e I3 no prueban una imagen con texto en el mismo mensaje usando el procedimiento indicado.** **Dónde:** plan, líneas 253–258 y 274–276; [probar.py:124](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/scripts/probar.py:124>). El script manda primero el texto y después otro mensaje con el archivo, sin texto. **Importa:** prueba el debounce, pero puede dejar pasar un fallo que pierda el texto que acompaña al adjunto. Falta indicar cómo enviar ambos dentro del mismo mensaje.

3. **I1 puede aprobar aunque el bot copie el precio de la imagen.** **Dónde:** plan, líneas 264 y 274; semilla de precios de `pruebas/casos.md`. La captura dice blanqueamiento a **$90.000**, y la semilla de la clínica también. **Importa:** no demuestra que use `Consultar precios`. Conviene usar importes diferentes y comprobar la llamada real; además, separar el caso con precio cargado del caso sin precio. Es el riesgo del patrón **26**: afirmar sin comprobar la herramienta.

4. **Faltan pruebas de las rutas de error que se están agregando.** **Dónde:** plan, cambios 2–7 y casos I5/I7. El PNG roto prueba rechazo del análisis —si Chatwoot permite cargarlo—, pero no una descarga fallida. I7 solo prueba audio correcto. **Importa:** quedan sin verificar descarga de imagen fallida, descarga de audio fallida, transcripción fallida y análisis vacío. Tampoco alcanza con mirar ejecuciones en `success`: `continueRegularOutput` permite ese estado aunque haya errores internos.

5. **I6 no cubre suficientemente los lotes que pasan por Merge.** **Dónde:** plan, línea 279. Solo combina texto e imagen. **Importa:** faltan audio+imagen, imagen+otro adjunto, las cuatro ramas y dos imágenes con textos/horas distintos, incluyendo una fallida. Deben comprobar una única llamada al Cerebro, orden cronológico y correspondencia correcta entre descripción, texto y timestamp.

6. **Faltan regresiones de recepción con adjuntos.** **Dónde:** plan, Verificación. La referencia a `casos.md` entero es correcta, pero no sustituye probar estas entradas nuevas con humano activo, asignación manual sin etiqueta, conversación derivada y tope alcanzado. **Importa:** también para imágenes deben conservarse los silencios intencionales. Faltan además audio nuevo admitido, audio no admitido y video/ubicación/tipo desconocido; hoy solo se prueba OGG y PDF.

7. **Dos comportamientos centrales quedan sin prueba controlada previa al cierre.** **Dónde:** plan, contexto y casos I1–I9. La foto clínica solo aparece como mensaje real final; tampoco hay una captura de contexto seguida de una gestión de turno, ni la pregunta sobre una cuenta. **Importa:** “entender la imagen” incluye derivar correctamente y continuar la tarea. Agregaría una imagen clínica de prueba y una imagen durante una renegociación activa: el Cerebro real envía esos mensajes directamente a `Renegociación de turno`.

8. **El fallback de audio descarta el texto acompañante.** **Dónde:** plan, línea 225. La expresión devuelve únicamente la transcripción o la nota de fallo; nunca recupera `Contenido`. **Importa:** si alguien escribió una consulta junto al audio y este falla, el bot recibe solo “pedile que lo escriba”. Conviene definir expresamente qué conservar y probarlo.

9. **La limpieza de memoria queda indeterminada.** **Dónde:** plan, líneas 286–287. Pide limpiar memoria e historial “como dice casos.md”, pero ese archivo advierte que no se puede escribir en `n8n_chat_histories`. **Importa:** falta distinguir la limpieza permitida del uso de conversaciones nuevas para aislar memoria, conforme a AGENTS.md.

10. **Switch acepta `string/regex`, pero el patrón admite sufijos inesperados.** **Dónde:** plan, línea 118. La operación existe y la sintaxis es válida. Sin embargo, comprobé que también coincide con `audio/opus-invalid` y `audio/mpegurl`, porque solo está anclado al inicio. **Importa:** la selección no representa exactamente la lista declarada. Conviene delimitar el subtipo permitiendo parámetros MIME como `; codecs=opus`. [Implementación oficial del filtro](https://github.com/n8n-io/n8n/blob/master/packages/workflow/src/node-parameters/filter-parameter.ts).

11. **Merge con cuatro entradas: correcto según la implementación.** **Dónde:** plan, cambio 8. En `append`, `requiredInputs` exige una entrada; con `executionOrder: v1`, las entradas ausentes se completan como arrays vacíos cuando se resuelven las ramas pendientes. **Importa:** una o dos entradas con datos pueden continuar; no necesita cuatro entradas con ítems. No encontré motivo para cambiar ese diseño. [Definición de Merge](https://github.com/n8n-io/n8n/blob/master/packages/nodes-base/nodes/Merge/v3/actions/versionDescription.ts), [motor de ejecución](https://github.com/n8n-io/n8n/blob/master/packages/core/src/execution-engine/workflow-execute.ts).

12. **OpenAI image/analyze: `content` y binario `data` son correctos.** **Dónde:** plan, cambios 2–4. Con `simplify: true`, devuelve `{content: response.choices[0].message.content}`. `inputType: base64` lee la propiedad binaria indicada por `binaryPropertyName`; HTTP Request con `responseFormat: file` y `outputPropertyName: data` la proporciona. **Importa:** no hace falta cambiar `$json.content` ni convertir manualmente el archivo. [Análisis de imagen](https://github.com/n8n-io/n8n/blob/master/packages/@n8n/nodes-langchain/nodes/vendors/OpenAi/v1/actions/image/analyze.operation.ts), [HTTP Request](https://github.com/n8n-io/n8n/blob/master/packages/nodes-base/nodes/HttpRequest/V3/HttpRequestV3.node.ts).

13. **`$('Parsear mensaje').item` conserva el vínculo después de las dos fallas previstas.** **Dónde:** plan, líneas 175–181 y 226. HTTP Request y el router de OpenAI devuelven sus errores con `pairedItem` apuntando al ítem original. **Importa:** una descarga fallida seguida del error por binario ausente no rompe por sí misma la referencia. Falta comprobarlo con varios ítems, como indica el hallazgo 5. [Router de OpenAI](https://github.com/n8n-io/n8n/blob/master/packages/@n8n/nodes-langchain/nodes/vendors/OpenAi/v1/actions/router.ts), [HTTP Request](https://github.com/n8n-io/n8n/blob/master/packages/nodes-base/nodes/HttpRequest/V3/HttpRequestV3.node.ts).

No detecté una repetición directa de los patrones de auditoría en las conexiones propuestas. Las conclusiones técnicas son estáticas, basadas en el código oficial; el prototipo `iT6AbGJrSdYPHZkz` no permitió inspección porque tiene MCP deshabilitado.