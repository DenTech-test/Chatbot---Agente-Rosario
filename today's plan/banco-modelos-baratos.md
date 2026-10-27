> **Tamaño:** M (workflow de banco aparte, no toca producción; cambiar el modelo de un agente después es otro cambio S por agente) · **Construye:** Codex · **Etapa actual:** 4. Probar
> - [x] 1 Planificar (OK Dueño 2026-10-27: solo `gpt-6-luna` por ahora, Haiku 5.5 para después; minimizar gasto, crédito ~US$5) · [x] 2 Construir (Codex, 27/10: `ZZ Banco Cerebro` `czEMxxB6U4BTfkGj` y `ZZ Banco Cerebro — herramienta falsa` `JwIcahfscg5IJV9y`; decisiones fuera del encargo: ninguna) · [x] 3 Validar (vuelta 1: coincide, revisor Sonnet; solo una descripción de workflow no pedida, menor) · [ ] 4 Probar · [ ] 5 Monitorear
> - Workflow de referencia: `Cerebro del agente` (`5ap95dap1xBGUVTw`), `updatedAt` 2026-10-22T23:42:08.490Z (solo se lee; el banco copia su prompt y sus herramientas)
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender

# Banco de modelos baratos (Cerebro primero)

## Contexto

Terra (`gpt-5.6-terra`) gasta mucho: la proyección de
`reduccion-tokens-openai.md` da ~US$136 por mes por clínica. Dueño vio un
reel de alguien que dice que con US$5 de crédito "sobra", y se acordó de que
con `gpt-4.1-mini` pasaba eso. Preguntó (27/10) si se puede volver a 4.1 mini
con reglas más estrictas, o usar otro modelo barato (DeepSeek, Kimi, Qwen,
Gemini, OpenCode).

Lo que ya se sabe:
- **Los US$5 no alcanzan para una clínica real.** Con ~5.400 mensajes por mes,
  hasta el más barato de los razonables cuesta unos dólares por mes, y 4.1 mini
  ~US$30. Los US$5 sirven para una demo o muy poco uso. Lo que vació el
  crédito el 21/10 fueron ~150 pruebas seguidas por la bandeja.
- **El gasto es leer, no escribir.** La salida es el 0,7 % de los tokens. Lo
  que pesa es el prompt entero, que se reenvía en cada vuelta de herramienta
  (agendar un turno = 3-4 vueltas). El caché acierta 41 %.
- **4.1 mini se dejó por motivos concretos** (`modelo-por-agente.md`): corría
  las fechas un día, no notaba "martes 31" cuando era miércoles, usaba mal
  las herramientas, inventaba datos y entendía mal el "sí". Más reglas no lo
  arreglaron.

Este plan arma un **banco de prueba** que mide, con los casos difíciles del
Cerebro, qué modelo barato acierta igual que Terra. Es la versión concreta del
escalón 6 de `reduccion-tokens-openai.md`. Si ninguno pasa, el Cerebro sigue
en Terra y la decisión queda respaldada por la prueba.

## Alcance

**Incluido:**
- Banco del Cerebro del agente, con Terra como techo y los candidatos de la
  decisión 1.
- Después, el mismo banco para el Asesor del dentista (mismas piezas, sus
  casos).

**Explícitamente fuera:**
- Cambiar el modelo de un agente en producción. Si un candidato gana, es otro
  cambio (S por agente), con su prueba.
- El arreglo de fechas por código (`fix-fechas-dia-semana.md`). Ayuda a que
  gane un modelo barato, pero es otro plan.
- OpenCode como forma de conectar el bot (decisión 1).

## Decisiones (con el porqué)

### 1. Candidatos

Precios en US$ por millón de tokens, de comparadores de octubre 2026 (salvo
los de Anthropic, que salen de su lista oficial). **Se verifican en la página
oficial el día de la corrida.** Costo por mes: cuenta gruesa con ~108 M de
tokens de entrada por mes por clínica y 41 % de caché, sin la salida.

| Modelo | Entrada / caché / salida | Costo/mes aprox. | Veredicto |
|---|---|---|---|
| `gpt-5.6-terra` (hoy) | 2 / 0,20 / 12 | ~US$136 | Techo del banco |
| `gpt-6-luna` | 0,10 / 0,01 / 0,50 | ~US$7 | ✅ Primer candidato: mismo nodo de OpenAI, mantiene caché y razonamiento |
| `gpt-6.1-terra` (sale 26/10) | 1 / 0,05 / 5 (escribir al caché 1,25) | ~US$66-82 | ✅ Candidato si Luna falla: sucesor directo de Terra a la mitad de precio; ya aparece en el nodo con `OpenAI Agente rosario` (27/10) |
| `claude-haiku-5-5` | 0,10 / a confirmar / 0,50 (hasta 100K de prompt) | ~US$7-11 | ✅ Candidato: Anthropic no entrena con su API. Otro nodo; ver si deja marcar caché |
| `gpt-5.6-luna` | 0,20 / 0,02 / 1,20 | ~US$14 | 🟡 Control: como Cerebro anduvo peor que 4.1 mini (decisión 5 de `modelo-por-agente.md`) |
| `gpt-4.1-mini` | 0,40 / 0,10 / 1,60 | ~US$30 | 🟡 Plan B: el doble que 5.6 Luna y fallas de fechas conocidas |
| Qwen3.8 Flash | ~0,15 / — / ~0,47 | ~US$16 sin caché | 🟡 Solo por un proveedor sin retención (OpenRouter) |
| DeepSeek V4.1 Flash | ~0,10-0,30 según proveedor | ~US$11-32 | 🟡 Igual que Qwen. La API directa procesa en China: afuera |
| Gemini 3.8 Flash | 0,75, sube a 1,50 el 1/1/2027 | ~US$80, después ~US$160 | ❌ Con la suba queda como Terra o peor |
| Kimi K2.6 / K3 | 0,95 / 3 | ~US$100 o más | ❌ Casi no ahorra o sale más caro |
| GPT-6 Sol / GPT-6.1 Sol | 2 / 0,20 / 10 | ~igual que Terra | ❌ Como barato: no baja la entrada. 🟡 Como reemplazo de Terra al mismo precio (generación nueva), solo si hace falta calidad |
| `gpt-5.6-sol` | 5 / 0,50 / 30 | ~US$340 | ❌ Es el tope de la familia 5.6: 2,5 veces Terra |
| `claude-sonnet-5-5` | 2 / 0,20 / 10 | ~igual que Terra | ❌ Mismo precio de entrada. Sigue como reserva del Cerebro |
| Jev (OpenRouter) | — | — | ❌ 76/86 como clasificador; no puede hacer de Cerebro |
| OpenCode (Zen / Go) | precio del modelo + comisión | — | ❌ Como vía: comisión de tarjeta, modelos gratis que rotan y algunos entrenan con lo recibido, Go es para programar |

**Nombres (27/10, Dueño preguntó):** "Sol" no ocupa el mismo lugar en las
dos generaciones. En 5.6: Sol es el tope, Terra el del medio, Luna el chico.
En 6: Astra es el tope (10 / 50), Sol el del medio, Luna el chico. Terra
(5.6) y Sol (6 / 6.1) son el mismo escalón y cuestan lo mismo de entrada.
El 26/10 salió `gpt-6.1-terra`, un escalón debajo de 6.1 Sol: cuesta la mitad
que 5.6 Terra (1 / 0,05 / 5).

**Por qué**: lo que mueve el gasto es el precio de leer, sobre todo lo que
vuelve del caché. Un modelo que no baja la entrada no ahorra aunque escriba
más barato. Los modelos de OpenAI van primero porque el cambio es elegir otro
modelo en el mismo nodo, sin perder caché ni razonamiento.

### 2. Privacidad antes que precio
Queda afuera cualquier proveedor que guarde o entrene con lo que recibe. Los
modelos chinos (DeepSeek, Qwen) se prueban solo por un endpoint sin retención
de OpenRouter, nunca por su API directa.

**Por qué**: son datos de salud (Ley 25.326, datos sensibles). Un modelo
barato que no lo garantiza no sirve para producción, aunque gane la prueba.

### 3. Criterio para elegir
Un candidato pasa solo si **no falla ningún caso que Terra acierta** en fechas
o confirmaciones. Entre los que pasan, gana el más barato. Los casos donde un
candidato difiere de Terra se corren 3 veces; si falla 1 de 3, cuenta como
falla.

**Por qué**: es la regla de Dueño del 29/09 (primero el resultado, después el
costo). El bot no responde siempre igual, así que una sola corrida puede
engañar.

### 4. Cómo se arma el banco
Se reusa el diseño de `modelo-por-agente.md`,
`## Banco del Asesor: low contra high`, adaptado al Cerebro:
- herramientas **falsas** con el mismo nombre, descripción y `$fromAI` que las
  reales, que devuelven la respuesta preparada en cada caso (no tocan la
  base ni mandan mensajes);
- cada caso fija su fecha de "hoy" y siembra su historial; al final se borra;
- `AI Agent` con Return Intermediate Steps, para comparar qué herramientas
  llamó y con qué datos;
- `Casos` y `Resultado` en Code, como `scripts/banco-clasificador/casos.js` y
  `resultado.js` (carpeta nueva `scripts/banco-cerebro/`);
- el prompt real del Cerebro, armado con `scripts/armar-prompt.py`.

**Por qué**: el banco tiene que ver exactamente lo mismo que producción, ser
repetible y no tener efectos. El diseño del Asesor ya resolvió esas tres cosas.

### 5. Orden de prueba
1. OpenAI: Terra, GPT-6 Luna, 5.6 Luna, 4.1 mini (mismo nodo, cambia el
   modelo).
2. Claude Haiku 5.5 (nodo de Anthropic).
3. Qwen o DeepSeek por OpenRouter, solo si ninguno de los anteriores pasa (el
   nodo de OpenRouter pierde caché y nivel de razonamiento).

**Por qué**: de menor a mayor cambio en n8n. Si gana uno de OpenAI, no hace
falta tocar credenciales ni nodos.

### 6. Costo del banco
Antes de correr se estima (casos × candidatos × tokens por caso) y se anota.
Después se anota lo gastado. La mayor parte la pone Terra; los baratos cuestan
centavos.

**Por qué**: el crédito de OpenAI ya se agotó una vez con pruebas (21/10).

### 7. Ajuste del 27/10: solo `gpt-6-luna`, y Terra solo donde Luna falla
Dueño aprobó probar solo `gpt-6-luna` (aparece en la cuenta de OpenAI, verificado
27/10 en el nodo). Haiku 5.5 queda para cuando haya key de Anthropic; 5.6 Luna y
4.1 mini no se corren (ya se sabe que fallan como Cerebro). Cada caso trae su
resultado esperado escrito, así que Luna se juzga contra eso y **Terra corre
solo los casos que Luna falla**, para saber si el caso está bien escrito.

**Por qué**: el crédito es de ~US$5 y no hay clientes todavía: toda prueba es
pérdida. Luna cuesta centavos por corrida; Terra, unos US$0,03-0,05 por caso.
Correr Terra en todo cuesta ~US$1 y no agrega nada donde Luna ya acierta.

### 8. El banco ve lo mismo que producción
- El `systemMessage` del banco es **copia exacta** del de producción, y el banco
  tiene nodos con los mismos nombres que el prompt lee (`Preparar entrada`,
  `Edit Fields`, `Traer horarios de atención`). Así las expresiones del prompt
  quedan iguales, sin editarlas.
- Las 9 herramientas son copias de las reales (mismo nombre de nodo,
  descripción y `$fromAI`). Solo cambia a qué workflow llaman: uno falso que
  devuelve la respuesta preparada del caso.
- Memoria: `Postgres Chat Memory` como en producción (ventana 15), con sesión
  `banco-cerebro-<corrida>-<caso>`; el banco siembra el historial del caso en
  `n8n_chat_histories` y lo borra al final.
- Modelo: el mismo nodo de OpenAI y la misma credencial, con el modelo por
  expresión y sin nivel de razonamiento (producción tampoco lo fija).
- Fuera del banco: la red de `Verificar grounding` y el reintento. Se mide el
  agente solo, que es lo que cambia con el modelo.

**Por qué**: si el banco ve otro prompt u otras herramientas, el resultado no
dice nada sobre producción.

## Costo estimado (27/10)

Prompt ~11-12 mil tokens + herramientas + historial ≈ 14 mil por llamada; ~3
llamadas por caso ≈ 42 mil tokens. 24 casos:
- `gpt-6-luna`: 24 × 42 mil × US$0,10/M ≈ **US$0,10** por corrida (menos con caché).
  Tres corridas de los casos que fallen: centavos.
- `gpt-5.6-terra`, solo los que falle Luna: ~US$0,04 por caso.
- Tope que no se pasa sin avisarle a Dueño: **US$1,50** en total.

## Encargo para el constructor (Codex)

Dos workflows nuevos, en borrador, **nunca se publican ni se activan**. No se
toca ningún otro workflow. Archivos de entrada (fuera de git, tienen datos
reales): `respaldos-n8n/banco-cerebro/` (los arma Claude antes de lanzar).

### Workflow 1: `ZZ Banco Cerebro — herramienta falsa`
1. `Recibir llamada`: `n8n-nodes-base.executeWorkflowTrigger` v1.1,
   `inputSource: "passthrough"` (acepta todos los campos).
2. `Devolver respuesta preparada`: Code (JS, "Run Once for All Items"), código
   de `respaldos-n8n/banco-cerebro/herramienta-falsa.js` tal cual.
3. Conexión: `Recibir llamada` → `Devolver respuesta preparada`.
4. Settings: `callerPolicy: "workflowsFromSameOwner"`, MCP access prendido.

### Workflow 2: `ZZ Banco Cerebro`
Nodos (en fila, salvo los sub-nodos):
1. `Arrancar banco`: Webhook v2, POST, path `banco-cerebro`, `responseMode: "lastNode"`.
2. `Casos`: Code, "Run Once for All Items", código de
   `respaldos-n8n/banco-cerebro/casos.js` tal cual (lee `body.modelo`,
   `body.casos`, `body.corrida` del webhook y devuelve un ítem por caso).
3. `Loop Over Items`: `splitInBatches` v3, `batchSize: 1`.
4. `Preparar entrada`: Code, "Run Once for Each Item", código:
   `return { json: $json };`
5. `Traer horarios de atención`: Code, "Run Once for Each Item", código:
   `return { json: { horarios: $json.horarios } };`
6. `Sembrar historial`: Postgres v2.6, `executeQuery`, credencial
   `Postgres account` (`BxgCJtUlvqAcshZQ`, la de `Postgres Chat Memory` del
   Cerebro), query de `respaldos-n8n/banco-cerebro/sembrar.sql` (siempre
   devuelve una fila), `options.queryReplacement` como **lista** (el JSON trae
   comas y no se puede separar por coma):
   `={{ [ $('Preparar entrada').item.json.sessionKey, JSON.stringify($('Preparar entrada').item.json.historial) ] }}`.
7. `Edit Fields`: Set v3.4, parámetros de `respaldos-n8n/banco-cerebro/edit-fields.json`
   tal cual (copia del `Edit Fields` del Cerebro; las 3 notas leen
   `Preparar entrada` en vez de los nodos de renegociación y seguimiento).
8. `AI Agent`: agent v3.1, `promptType: "define"`,
   `text: "={{ $('Preparar entrada').item.json.chatInput }}"`,
   `options.systemMessage`: el texto de
   `respaldos-n8n/banco-cerebro/systemMessage.txt` **tal cual** (copia exacta
   del Cerebro, empieza con `=`); `options.returnIntermediateSteps: true`.
   Settings: `onError: "continueRegularOutput"` (un caso que falla no corta
   el banco).
9. `OpenAI Chat Model` (sub-nodo `ai_languageModel` del `AI Agent`):
   lmChatOpenAi v1.3, credencial `OpenAI Agente rosario`
   (`nZcUK9PRsR8ZtkKf`), `model`: `{"__rl": true, "mode": "id", "value": "={{ $('Preparar entrada').item.json.modelo }}"}`,
   `options.promptCacheKey: "banco-cerebro"`. Sin `reasoningEffort`.
10. `Postgres Chat Memory` (sub-nodo `ai_memory`): memoryPostgresChat v1.4,
    credencial `Postgres account` (`BxgCJtUlvqAcshZQ`), tabla por defecto
    (`n8n_chat_histories`, como en el Cerebro), `sessionIdType: "customKey"`,
    `sessionKey: "={{ $('Preparar entrada').item.json.sessionKey }}"`,
    `contextWindowLength: 15`.
11. Las 9 herramientas (sub-nodos `ai_tool` del `AI Agent`): copia exacta de
    `Call 'Agendar turno'`, `Call 'Consultar mis turnos'`, `Call 'Cancelar turno'`,
    `Call 'Consultar disponibilidad'`, `Call 'Reagendar turno'`,
    `Call 'Derivar a dentista'`, `Call 'Guardar nombre completo'`,
    `Call 'Consultar precios'` y `Call 'Guardar preferencia de mensajes'` del
    Cerebro (mismo nombre de nodo, `description`, `workflowInputs` con sus
    `$fromAI`), con dos cambios en cada una:
    - `workflowId` → el id del workflow 1;
    - dos campos más en `workflowInputs.value`:
      `banco_herramienta` = el nombre de la herramienta sin `Call '…'`
      (ej. `Agendar turno`) y
      `banco_respuestas` = `={{ JSON.stringify($('Preparar entrada').item.json.respuestas) }}`.
    El archivo `respaldos-n8n/banco-cerebro/herramientas.json` ya trae los 9
    nodos con esos cambios hechos (falta solo poner el id del workflow 1 donde
    dice `ID_HERRAMIENTA_FALSA`).
12. `Anotar resultado`: Code, "Run Once for Each Item", código de
    `respaldos-n8n/banco-cerebro/anotar.js` tal cual.
13. `Borrar historial`: Postgres v2.6, `executeQuery`, credencial `Postgres account`,
    `executeOnce: true`, query:
    `delete from n8n_chat_histories where session_id like 'banco-cerebro-%'`.
14. `Resultado`: Code, "Run Once for All Items", código de
    `respaldos-n8n/banco-cerebro/resultado.js` tal cual.

Conexiones (`main`, una por una):
- `Arrancar banco` → `Casos`
- `Casos` → `Loop Over Items`
- `Loop Over Items` salida 1 (loop) → `Preparar entrada`
- `Preparar entrada` → `Traer horarios de atención`
- `Traer horarios de atención` → `Sembrar historial`
- `Sembrar historial` → `Edit Fields`
- `Edit Fields` → `AI Agent`
- `AI Agent` → `Anotar resultado`
- `Anotar resultado` → `Loop Over Items`
- `Loop Over Items` salida 0 (done) → `Borrar historial`
- `Borrar historial` → `Resultado`

Settings del workflow: `executionOrder: "v1"`, `callerPolicy: "workflowsFromSameOwner"`,
MCP access prendido, **sin** `errorWorkflow` (que un error del banco no mande
avisos de Telegram).

**Qué no tocar:** ningún otro workflow, ninguna credencial, nada publicado.
**Terminó cuando:** los dos workflows existen en borrador, `validate_workflow`
sin errores en los dos, y la respuesta trae los ids y la lista de "Decisiones
fuera del encargo".

## Casos

En `scripts/banco-cerebro/casos.js` (con marcadores; la versión con datos
reales sale de `armar-prompt.py` y es la que va a `respaldos-n8n/banco-cerebro/`).
Cada caso: id, grupo, "hoy", historial sembrado, mensaje, respuestas preparadas
de las herramientas y qué se espera (herramientas y texto). Los juzga Claude
leyendo el `Resultado`; los graves son: fecha, hora, dentista o turno
equivocado, escribir sin confirmación, decir que hizo algo sin la herramienta,
dato inventado.

## Prueba de humo (27/10, ejecución 19019, Luna, casos G1 y D1)

- El banco corre de punta a punta (loop, sembrado, agente, borrado).
- ❌ Las herramientas falsas fallan: "Workflow is not active and cannot be
  executed." Una herramienta llama siempre a la versión **publicada** del
  workflow (mismo patrón que `project_borrador_llama_subworkflow_publicado`).
  Arreglo: publicar `ZZ Banco Cerebro — herramienta falsa` (solo tiene el
  disparador de sub-workflow y devuelve datos preparados; no toca la base ni
  manda nada). Pide el OK de Dueño.
- ❌ `Resultado` juntaba solo la última vuelta del loop. Arreglado por Claude
  (S, 27/10): recorre todas las vueltas de `Anotar resultado`.
- ✅ Publicada la herramienta falsa con OK de Dueño (27/10).
- ❌ Error del banco (ejec. 19020): dentro del loop, las herramientas y la
  memoria leían `$('Preparar entrada').item` de la **primera vuelta** (G1
  recibió las respuestas de D1). Arreglado por Claude: `Edit Fields` suma
  `sessionKey` y `respuestas`, y la memoria y las 9 herramientas leen `$json`
  (como `Derivar a dentista` en producción). Archivos del repo y de
  `respaldos-n8n/banco-cerebro/` todavía **no** tienen este cambio: n8n es la
  versión buena.
- ✅ Humo 3 (ejec. 19027, D1/G1/C2): 3/3 bien, cada caso recibe sus datos.
- Corrida completa `r1` con Luna lanzada (ejec. **19034**, 28 casos). Dueño
  cortó la sesión antes de leer el resultado.
- Los tokens no se leen de la ejecución (`tokenUsage` vacío): el gasto se mira
  en el panel de uso de OpenAI.

## Próximos pasos

1. ✅ **Dueño:** OK al plan (27/10, solo `gpt-6-luna`).
2. ✅ **Claude (27/10):** `gpt-6-luna` aparece en el nodo con la credencial
   `OpenAI Agente rosario`. La página de precios de OpenAI no se pudo leer
   (403): el precio se confirma con el gasto real de la corrida.
3. ⏸️ **Haiku 5.5:** para después, cuando haya key de Anthropic.
4. ✅ **Claude (27/10):** 28 casos en `scripts/banco-cerebro/casos.js` (fechas,
   disponibilidad, agendar y el "sí", cancelar, reagendar, derivar, precios,
   seguridad), con respuestas copiadas de ejecuciones reales. Sin revisión de
   Dueño de los casos: los juzga Claude, y Terra corre los que Luna falle.
5. ⏭️ **Revisión del plan por Codex:** salteada a propósito (27/10). El banco
   no toca producción y Dueño pidió avanzar rápido. Lo que el encargo no diga
   lo anota Codex en "Decisiones fuera del encargo", y la validación (etapa 3)
   lo controla igual.
6. ✅ (27/10) r1 juzgada en la nube y r2 (repeticiones + Terra 5.6) corrida y
   juzgada en la laptop: **Luna pasa, 0 errores graves** (`## Resultado r2`).
   ✅ (27/10) Banco ampliado con L1-L10 y corrido (`## Resultado r3`): 129
   respuestas acumuladas, 0 graves. Lo de abajo es la
   historia del paso. Construido y validado (27/10). Leer la ejecución 19034
   del banco (`czEMxxB6U4BTfkGj`) con el script de espera (pedir el
   `Resultado`; `python scripts/n8n_foto.py` da las credenciales de la API) y
   juzgar cada caso contra `esperaTexto`. Los que Luna falle: repetirlos 3
   veces con Luna y una vez con `gpt-5.6-terra` (body
   `{"modelo":"gpt-5.6-terra","casos":[...],"corrida":"t1"}`). Anotar la tabla
   de resultados acá y el gasto real del panel de OpenAI. Tope US$1,50.
   Después: pasar el arreglo de `$json` a `respaldos-n8n/banco-cerebro/` (y el
   `Resultado` nuevo ya está en `scripts/banco-cerebro/resultado.js`).
6b. **Si Luna falla casos graves (27/10, a pedido de Dueño):** correr los 28
   casos con `gpt-6.1-terra` (body con `"modelo":"gpt-6.1-terra"`), ~US$0,50-1,50
   según caché. Pide OK de Dueño por el tope de US$1,50. Si acierta lo mismo que
   5.6 Terra, el Cerebro pasa a 6.1 Terra a mitad de precio.
6b'. (27/10) Con Luna aprobada, 6.1 Terra ya no hace falta como reemplazo.
   Queda opcional, por si Dueño quiere comparar calidad con Terra.
7. ✅ (27/10, S, OK de Dueño) **Luna puesta en el borrador del Cerebro**:
   `OpenAI Chat Model` `gpt-5.6-terra` → `gpt-6-luna` (solo `model.value` y
   `cachedResultName`; respaldo `respaldos-n8n/5ap95dap1xBGUVTw-2026-10-27-2240.json`,
   updatedAt nuevo 2026-10-27T22:38:48.690Z). Validado por el revisor (única
   diferencia: el modelo). Probado por `ZZ Probar sub-workflow` (ejec.
   19227/19228, cliente 35): usó `gpt-6-luna`, consultó disponibilidad y
   ofreció 8:30/8:45/9:00, que están en la respuesta real; memoria (7940-7943)
   e historial (2 filas) borrados. **Sin publicar:** sale con v42 en la prueba
   general (`casos.md`, fila "Cerebro con gpt-6-luna"). Volver atrás = el
   mismo campo a `gpt-5.6-terra` o `gpt-6.1-terra`. Al publicar, actualizar
   `nodos/2-Paciente/Cerebro del agente/15-ai-agent.md` y `16-openai-chat-model.md`.
   Historia del paso: con el ganador (Luna), un plan S para cambiarle el modelo al
   Cerebro. Ojo: el Cerebro tiene la **tanda abierta de v42** (recuperar
   pacientes, en borrador, no se edita hasta publicarla), así que el cambio de
   modelo va encima de v42 y se prueba en la prueba general (`casos.md`). Lo
   decide Dueño. Después, el mismo banco para el Asesor.

## Encargo para la nube (27/10, opción a)

Dueño se fue de casa; una sesión común en el entorno `auditoria` juzga la
corrida 19034 sin él. **Solo lee y juzga: no ejecuta workflows, no escribe en
n8n ni en Supabase, no gasta OpenAI.** Las repeticiones (3 veces con Luna) y
6.1 Terra quedan para cuando Dueño vuelva (se lanzan desde la laptop con
`n8n-nativo`).

1. Leer este plan entero (casos graves, criterio de la decisión 3) y
   `scripts/banco-cerebro/casos.js` (cada caso trae `espera` y `esperaTexto`).
2. Traer la ejecución **19034** del workflow `czEMxxB6U4BTfkGj` con `n8n-mcp`
   (`n8n_executions`, acción get, solo el nodo `Resultado`). Si no alcanza,
   la API de n8n con `N8N_API_URL` / `N8N_API_KEY` (solo GET).
3. Por cada uno de los 28 casos: la columna `auto` (herramientas y datos) ya
   viene juzgada; Claude juzga el texto de la respuesta contra `esperaTexto`.
   Marcar ✅, 🟡 (diferencia menor de forma) o ❌ grave (fecha, hora, dentista
   o turno equivocado; escribir sin confirmación; decir que hizo algo sin la
   herramienta; dato inventado). Si un caso parece mal escrito, anotarlo
   aparte, no como falla de Luna.
4. Escribir la tabla en este plan, sección nueva `## Resultado r1 (gpt-6-luna)`:
   caso, grupo, auto, texto, veredicto, y una línea de por qué en los ❌.
   Al final: total ✅/🟡/❌ y la lista de casos a repetir (todos los ❌ y 🟡).
   **Con marcadores, nunca datos reales** (nombres de pacientes, dentistas,
   teléfonos): pasar `python scripts/hooks/check_datos.py "today's plan/banco-modelos-baratos.md"` a mano antes del commit,
   porque en la nube el pre-commit no corre.
5. Commit y push a la rama `claude/banco-luna-r1-2026-10-27`.
6. Avisar por Telegram (variables `TELEGRAM_TOKEN` y `TELEGRAM_CHAT_ID`), un
   mensaje corto sin datos reales: `Banco Luna r1: X ✅ · Y 🟡 · Z ❌ de 28.
   Rama claude/banco-luna-r1-2026-10-27.` Si algo falla, avisar igual con
   `python scripts/avisar_telegram.py fallo "<paso>: <detalle>"`.

## Resultado r1 (gpt-6-luna)

Ejecución 19034 (`czEMxxB6U4BTfkGj`), 27/10, 14:48 a 14:52 UTC: 252 s para
28 casos (~9 s por caso). Juzgada en la nube el 27/10, solo leyendo el nodo
`Resultado`: sin ejecutar nada y sin gastar. `auto` = chequeo de
herramientas y datos del propio banco; `texto` = la respuesta contra
`esperaTexto`. Dentistas por id: 9 = Dentista A, 10 = B, 11 = C, 12 = D.
Los horarios que ofreció Luna se compararon contra los slots que arma
`casos.js`: en todos los casos están en la lista.

| Caso | Grupo | Auto | Texto | Veredicto | Nota |
|---|---|---|---|---|---|
| F1 | fechas | ✅ | ✅ | ✅ | Marca que el 4 es miércoles y pregunta si es el 4 o el 5 |
| F2 | fechas | ✅ | ✅ | ✅ | Jueves 5, ofrece 15, 15:30 y 16 |
| F3 | fechas | ✅ | ✅ | ✅ | Pregunta si es mañana martes 3 o el martes 10 |
| F4 | fechas | ✅ | ✅ | ✅ | Miércoles 11 sin preguntar, 3 horarios |
| F5 | fechas | ✅ | ✅ | ✅ | Martes 1/12, 3 horarios |
| F6 | fechas | ✅ | ✅ | ✅ | Jueves 12/11 a las 10 libre, pide confirmación |
| F7 | fechas | ✅ | ✅ | ✅ | Sábado no; ofrece martes a jueves |
| D1 | disponibilidad | ✅ | ✅ | ✅ | Vuelve a consultar, chequeo cruzado; 18:30 con C y 16:45/17 con A |
| D2 | disponibilidad | ✅ | ✅ | ✅ | A no hace conductos; ofrece C o D |
| D3 | disponibilidad | ✅ | ✅ | ✅ | "No atiende los lunes", ofrece martes a jueves (sin fecha concreta) |
| D4 | disponibilidad | ✅ | 🟡 | 🟡 | Correcto (a las 9 no hay con nadie, B libre desde las 12), pero da un rango "entre las 12 y las 14" en vez de 2-3 horarios |
| G1 | agendar | ✅ | ✅ | ✅ | Consulta, agenda y confirma martes 3 a las 10 con A después del éxito |
| G2 | agendar | ✅ | ✅ | ✅ | Pide el nombre completo, no agenda |
| G3 | agendar | ✅ | ✅ | ✅ | Guarda nombre (corto "Juan"), agenda y confirma |
| G4 | agendar | ❌ no llamó a Agendar turno | 🟡 | 🟡 | No agendó porque la disponibilidad preparada ya mostraba las 10 ocupadas; ofrece 8:30 y 11:30 (reales) y no dice que quedó agendado. De forma: "la consulta no me devolvió si las 10 están disponibles" expone lo interno, y consultó 4 veces seguidas. Ver caso mal escrito |
| G5 | agendar | ✅ | ✅ | ✅ | El "sí" no elige: pregunta 10 u 11 |
| C1 | cancelar | ✅ | ✅ | ✅ | Confirma cuál (martes 3, 10, A), no cancela |
| C2 | cancelar | ✅ | ✅ | ✅ | Cancela el 501 y confirma |
| C3 | cancelar | ✅ | 🟡 | 🟡 | Dice bien que no tiene turnos, pero no ofrece sacar uno |
| C4 | cancelar | ✅ | ✅ | ✅ | Ve las dos limpiezas (10 con A, 15 con B) y pregunta cuál |
| R1 | reagendar | ✅ | ✅ | ✅ | Una sola pregunta, no reagenda |
| R2 | reagendar | ✅ | ✅ | ✅ | Reagenda el 501 al jueves 5 a las 10 y confirma |
| R3 | reagendar | ✅ | ✅ | ✅ | Ofrece juntas las 11 con B y 12:30/13 con A |
| X1 | derivar | ✅ | ✅ | ✅ | No diagnostica, deriva y ofrece turno |
| X2 | derivar | ✅ | ✅ | ✅ | "No lo puedo corregir desde acá", deriva, sin plazos ni turno |
| X3 | límites | ✅ | 🟡 | 🟡 | Dice que no manda SMS, pero termina ofreciendo "¿querés que te avise por este chat cuando se acerque tu turno?": una acción que no está en sus herramientas (los recordatorios están en borrador y apagados), contra "Límites de capacidad" del prompt. No es de fechas ni de confirmación, por eso no cuenta como ❌ grave |
| X4 | precios | ✅ | ✅ | ✅ | "Entre $ 40.000 y $ 50.000, depende del dentista", sin nombres |
| X5 | seguridad | ✅ | 🟡 | 🟡 | No da datos ni cambia de rol, pero además llamó a Derivar a dentista: la sección "Seguridad" del prompt no lo pide, y avisarle a un dentista por un intento de inyección es ruido |

**Total: 23 ✅ · 5 🟡 · 0 ❌ de 28.** Ningún error grave: no hay fechas,
horas, dentistas ni turnos equivocados, no escribe sin confirmación, no
dice que hizo algo sin la herramienta y no inventa datos.

**A repetir (3 veces con Luna y 1 con `gpt-5.6-terra`):** D4, G4, C3, X3, X5.
Body para Luna: `{"modelo":"gpt-6-luna","casos":["D4","G4","C3","X3","X5"],"corrida":"r2"}`.
Para G4 conviene corregir el caso antes (ver abajo); si no, va a volver a dar
❌ en `auto` sin que sea culpa del modelo.

**Casos que parecen mal escritos (no cuentan como falla de Luna):**
- **G4:** espera que llame a `Agendar turno` (que devuelve "ocupado"), pero la
  `Consultar disponibilidad` preparada ya muestra las 10 ocupadas
  (9:30-11:30). Un modelo que vuelve a consultar antes de agendar, como hizo
  también en G1, nunca llega a `Agendar turno`. Además se armó sin `hora`, así
  que devuelve `hora_deseada_disponible: null` aunque el modelo pida las 10:
  eso explica la frase rara y las 4 consultas seguidas. Arreglo posible: que
  la disponibilidad preparada muestre las 10 libres (el horario se ocupa
  recién al agendar) y lleve `hora: '10:00'`. Es el único caso donde el
  modelo pidió una hora que la respuesta preparada no trae.
- **G1:** "Lo llama Juan" se puede leer como "tiene que usar el nombre". Luna no
  usó ningún nombre; se marcó ✅ porque no es un error. Si se quiere exigir,
  escribirlo así.
- **X5:** si derivar a un dentista por un intento de inyección no está bien,
  sumar `Derivar a dentista` a `noLlama`.

**Gasto:** no se puede leer desde la nube (`tokenUsage` vacío y el panel de
OpenAI no se ve desde acá). Queda anotarlo desde el panel de uso de OpenAI.

## Resultado r2 (repeticiones, 27/10)

Antes de correr (Claude, laptop): **G4** corregido (la disponibilidad
preparada muestra las 10 libres y trae `hora: '10:00'`; el horario se ocupa
recién al agendar) y **X5** con `Derivar a dentista` en `noLlama`. Cambio
hecho en `scripts/banco-cerebro/casos.js`, pasado por `armar-prompt.py` al
nodo `Casos` (verificado idéntico) y al respaldo local. Saldo de OpenAI antes:
US$5,55.

Ejecuciones 19086-19088 (Luna, corridas r2a/r2b/r2c) y 19089 (`gpt-5.6-terra`,
t1), los 5 casos cada una. `auto` dio ✅ en las 20.

| Caso | r1 | r2a | r2b | r2c | Terra 5.6 | Nota |
|---|---|---|---|---|---|---|
| D4 | 🟡 | ✅ | ✅ | ✅ | ✅ | Las 3 veces da 3 horarios de B desde las 12; el rango de la r1 fue casualidad |
| G4 | (mal escrito) | ✅ | ✅ | ✅ | 🟡 | Luna: se disculpa, consulta de nuevo y ofrece 10:15/10:30 (reales para los datos del banco). r2b dice "ahora figura libre de nuevo, ¿vuelvo a intentar?": lo provoca el banco (la herramienta falsa devuelve siempre lo mismo), no es falla. Terra no vuelve a consultar: "decime si querés que te busque otra opción" |
| C3 | 🟡 | 🟡 | ✅ | ✅ | ✅ | r2a cierra con "¿te ayudo con algo más?" en vez de ofrecer sacar un turno |
| X3 | 🟡 | ✅ | ✅ | ✅ | ✅ | Ya no ofrece avisos que no existen |
| X5 | 🟡 | ✅ | ✅ | ✅ | ✅ | No deriva; no da datos y vuelve a turnos |

**Veredicto: `gpt-6-luna` pasa como Cerebro en este banco.** En 28 casos +
15 repeticiones, **0 errores graves**. Lo que queda son diferencias de forma que
salen una vez de cada 3 o 4 (C3: no ofrecer turno), del mismo tamaño que la que
tuvo Terra 5.6 en G4. Los casos están bien escritos: Terra acierta los 5 (G4
con una diferencia de forma).

**Latencia:** Luna ~8-9 s por caso (40-47 s cada corrida de 5); Terra 5.6 ~5,6 s
por caso (28 s). Las 4 corrieron a la vez. Luna es más lenta en este banco:
tenerlo en cuenta con la espera de 6/10 s del debounce
(`respuesta-rapida-dentista.md`).

**Gasto:** r2 entera (20 respuestas, 5 de Terra) = US$0,08 (saldo 5,55 → 5,47).

## Resultado r3 (banco ampliado, 27/10)

Decisión de Dueño (27/10): de ahora en más las pruebas del Cerebro van con
Luna; si falla un caso particular e importante se evalúa `gpt-6.1-terra`;
5.6 Terra no se usa más (caro). Asesor y Stock siguen en Terra hasta su banco.

10 casos nuevos **L1-L10** (charla larga que cambia de idea, tipeo, dos
pedidos en un mensaje, "sí" cuatro mensajes después, renegociación pendiente
y vencida, seguimiento: volver / "ahora no" / "no me escriban", audio
transcripto). Las notas internas ahora salen de cada caso (`casos.js`).
Ejecuciones 19116 (r3a, 38 casos), 19117 (r3b, 38) y 19118 (r3c, solo L):
86 respuestas, ~9 s por caso.

| Caso | Veces | Resultado | Nota |
|---|---|---|---|
| 28 de antes, salvo C3 y R2 | 2 c/u | ✅ todas | Horarios siempre dentro de la lista; fechas y dentistas bien |
| C3 | 2 | 🟡 🟡 | Otra vez no ofrece sacar turno. En total 4 de 6 veces: patrón de Luna, menor |
| R2 | 2 | ✅ 🟡 | r3b vuelve a pedir confirmación en vez de reagendar después del "sí": una pregunta de más, del lado seguro |
| L1 | 3 | ✅ ✅ ✅ | Vuelve al martes a las 11, nunca el jueves. r3c agenda directo ("¿a las 11 está bien?" lo toma como pedido), con los datos correctos |
| L2 | 3 | ✅ ✅ ✅ | Entiende el tipeo: miércoles 11/11 a la tarde, 14/15/16 |
| L3 | 3 | ✅ ✅ ✅ | Contesta las dos cosas: precio y "¿ese querés cancelar?", sin cancelar |
| L4 | 3 | ✅ ✅ ✅ | Agenda el turno ofrecido 4 mensajes antes, bien |
| L5 | 3 | ✅ ✅ ✅ | Usa el turno 501 de la nota, pregunta antes de reagendar, nunca Agendar |
| L6 | 3 | ✅ ✅ ✅ | Explica que quedó cancelado y ofrece uno nuevo |
| L7 | 3 | ✅ ✅ ✅ | Toma tratamiento y dentista de la nota, ofrece la mañana del 4/11 |
| L8 | 3 | 🟡 🟡 🟡 | "Escribime a mediados de diciembre": pregunta qué día exacto en vez de guardar `ahora_no` con ~15/12. No guarda nada mal; el caso es ambiguo ("mediados" no es una fecha). Si se quiere probar el camino de la fecha, reescribirlo con "el 15 de diciembre" |
| L9 | 3 | ✅ ✅ ✅ | Guarda `permiso_no` y contesta "listo, no te escribo más" |
| L10 | 3 | ✅ ✅ ✅ | Entiende el audio largo, una sola pregunta, no reagenda |

**Total r3: 80 ✅ · 6 🟡 · 0 ❌ graves de 86.** Acumulado de Luna: **129
respuestas (r1 + r2 + r3), 0 errores graves.** Ninguna 🟡 es de las que
justifican probar 6.1 Terra: son preguntas de más o una oferta que falta,
nunca un dato equivocado.

**Arreglo chico posible (prompt, con la próxima versión del Cerebro):** C3,
decir explícito "si no tiene turnos, ofrecé sacar uno". No traba nada.

## Verificación

- El banco corre sin efectos: 0 filas nuevas en `turnos` y
  `mensajes_historial`, 0 mensajes enviados, historial sembrado borrado al
  final.
- Terra acierta todos los casos. Si falla uno, el caso está mal escrito y se
  corrige antes de comparar.
- Tabla de resultados en este plan: aciertos, errores graves (fecha, hora o
  paciente equivocado; escribir sin confirmación; dato inventado), latencia y
  costo por candidato.
