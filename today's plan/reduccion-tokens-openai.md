# Bajar el consumo de tokens de OpenAI: evaluación de la idea del enrutador

> Evaluación del 2026-09-24, aprobada por Dueño. **Nada aplicado.**
> **Desde el 2026-09-29 se retoma por `## Plan de aplicación (revisado en
> modo plan, 2026-09-29)`**, al final. Ese plan manda sobre las palancas y
> las secciones del 29/09 que están más arriba: corrige varias cosas de esas
> secciones, que se escribieron en modo auto.
> Cuando se arme el escalón 4, crear el hermano `reduccion-tokens-openai-proceso.md`.

## Relación con el plan anterior de tokens (2026-09-07)

`optimizacion-tokens-palanca-4.md` (y su plan padre, huérfano en
`.claude/plans/ya-est-puesto-el-shiny-candy.md`) ya había decidido:
`reasoningEffort: low` en Cerebro y Asesor, variables al final del prompt
(para el caching: US$0,20/M la parte repetida contra US$2/M la nueva), memoria
de 25 a 15 mensajes, y un recorte de prompts que rindió solo **2-6 %**.
Hoy en n8n: Asesor y Stock con `low` y memoria en 15 ✅. **El Cerebro sigue sin
`low`**: esa parte del plan anterior no llegó a n8n. Este plan no la repite,
la retoma (palanca 2).

## Contexto

Dueño vio **~US$2 en 2 días de pruebas** y teme que con una clínica real el
costo mensual de OpenAI se dispare. Su hipótesis: todo mensaje pasa por el
Cerebro (Terra + prompt enorme), incluso un "sí" o un "gracias", y un
enrutador barato adelante ahorraría mucho.

## Lo que muestra el sistema real (revisado hoy en n8n)

1. **El enrutador ya existe, y no gasta tokens.** El workflow "Cerebro del
   agente" es la puerta de entrada, pero antes de llamar a la IA hace 3
   chequeos por código: busca al cliente por teléfono → `If: ¿es dentista?` →
   `Buscar renegociación activa`. Un dentista **nunca** hace hablar a la IA
   del Cerebro: va directo al Asesor. La separación paciente/dentista que
   imaginaste está hecha y es gratis.
2. **El derroche real está del lado dentista → Stock.** Para llegar a Stock,
   el mensaje pasa primero por el Asesor (Terra, prompt de ~30 mil caracteres,
   ~8 mil tokens) **solo para que conteste la palabra `DERIVAR_STOCK`**, y
   después Stock (Terra, otro prompt grande) hace el trabajo de verdad. O sea:
   cada mensaje de stock paga **dos** agentes caros, y uno de los dos solo
   hace de cartero. Pasa en cada mensaje de la charla de stock, no solo en el
   primero.
3. **Tus $2 fueron casi todos eso.** El 22 y 23/09 hubo ~53 ejecuciones del
   Asesor y ~51 de Stock (prácticamente todas tus pruebas fueron de stock).
   Da ≈ **4 centavos de dólar por mensaje de dentista**, y cerca de la mitad
   es la llamada al Asesor que solo dice "DERIVAR_STOCK".
4. **El Cerebro tiene el razonamiento sin configurar.** Asesor y Stock tienen
   `reasoningEffort: low`; el `OpenAI Chat Model` del Cerebro tiene las
   opciones vacías (queda en el valor por defecto del modelo, que no es
   necesariamente "low"). El cambio v27 decía bajarlo a low: parece que no
   llegó a n8n. Importa porque el razonamiento se cobra como texto de salida
   (US$12 por millón, 6 veces más caro que la entrada).
5. **Los prompts ya están bien ordenados para el "descuento por repetición".**
   OpenAI cobra mucho menos la parte del prompt que se repite idéntica al
   principio (se llama *prompt caching*, lo aplica solo). En los 3 prompts las
   variables (nombre, fecha, mensaje) están al final, que es lo correcto.
   Falta **confirmar que el descuento se esté aplicando** (se ve en el panel
   de Usage de OpenAI como "cached input").

## Veredicto sobre el enrutador que propusiste

**Un enrutador con IA delante de todo: no conviene.** Motivos:

- La separación por *quién escribe* ya se hace gratis por código. Un
  clasificador con IA sumaría una llamada extra a **todos** los mensajes para
  decidir algo que hoy cuesta cero.
- Para pacientes, el ahorro sería filtrar los mensajes "de relleno". Pero un
  "sí" o un "dale" casi nunca es relleno: suele ser la confirmación de un
  turno. Ejemplo: el bot dice "¿Te agendo el jueves 26 a las 18?" y el
  paciente dice "sí". Si el clasificador lo toma como charla y no lo manda
  al Cerebro, **el turno no se agenda**. Para distinguirlo, el clasificador
  necesita leer la conversación… y ahí empieza a costar parecido a lo que
  querías ahorrar. El riesgo (turnos perdidos) es peor que el ahorro.
- Los mensajes que sí son relleno puro ("gracias", "👍", "chau") son pocos y
  se pueden atajar **sin IA** (ver palanca 5).

**Donde tu idea sí tiene razón: dentro del lado dentista.** Ahí el Asesor
está haciendo de enrutador con el modelo más caro. Reemplazar ese paso es la
palanca con mejor relación ahorro/riesgo (palanca 1).

## Palancas recomendadas, en orden

| # | Qué | Ahorro estimado | Riesgo |
|---|---|---|---|
| 0 | **Medir primero**: en OpenAI → Usage, ver tokens por modelo, cuánto es "cached input" y cuánto es salida/razonamiento | — (define todo lo demás) | Nulo |
| 1 | **Enrutador de stock sin el Asesor**: si el dentista está en medio de una charla de stock, ir directo a Stock (marca en la DB/Redis de "agente activo = stock" con vencimiento, ej. 30 min); si es tema nuevo, decidir con un clasificador chico (`gpt-5.6-luna`, prompt de ~20 líneas, solo contesta "stock" o "agenda") | ~40-50% de cada mensaje de stock | Medio: hay que cuidar el cambio de tema ("listo lo de guantes, ¿qué tengo mañana?") |
| 2 | **Poner `reasoningEffort: low` en el Cerebro** (lo que ya decía v27) | Grande si hoy está en medium; se ve en la palanca 0 | Bajo, pero re-probar fechas/grounding |
| 3 | **Stock con `gpt-5.6-luna`**: Stock es estructurado (las tools hacen el trabajo) y Renegociación ya usa luna | Fuerte en stock (luna es bastante más barato) | Medio: correr la batería de pruebas de stock |
| 4 | **Dieta de prompts**: cada vez que el agente usa una herramienta, se le reenvía el prompt entero (agendar un turno = 3-4 vueltas). El recorte "moderado" **ya se hizo el 07/09 y dio 2-6 %**; lo único que queda es el recorte "agresivo" (ver `optimizacion-tokens-palanca-4.md`) | 12-18 % como techo | Medio-alto: cada recorte puede reabrir un bug viejo |
| 5 | **Atajo sin IA para cierres puros**: si el mensaje es solo "gracias"/"chau"/emoji **y** el último mensaje del bot no terminó en pregunta, no llamar al Cerebro (no contestar o contestar fijo) | Chico | Bajo con esa doble condición |
| 6 | Bajar la memoria de 15 a ~10 mensajes (Cerebro/Asesor/Stock comparten la misma charla, y las listas largas de stock engordan la del Asesor) | Chico | Bajo-medio |
| 7 | **TOON en vez de JSON** (candidata del 2026-09-28, `toon-format/toon`, MIT): cuando una tool le devuelve al agente una lista de filas iguales (turnos, insumos, huecos libres), mandarla como tabla compacta (encabezado una vez + una fila por dato) en vez de JSON repetido. Se haría en el Code node que arma la respuesta de la tool | 30-60 % **de esa respuesta** según su benchmark; en el total, depende de cuánto pesan las listas (se ve en la palanca 0) | Medio: el modelo tiene que leer bien el formato nuevo; probar con la batería de stock antes de extenderlo |

A más largo plazo, el link de autogestión para elegir horario
(`evaluacion-arquitectura-2026-09-06.md`, capa 1) también ahorra: saca las
vueltas de "consultar disponibilidad" del agente.

## Palanca 0 — primera medición (2026-09-29)

Tokens por día que pasó Dueño (OpenAI Usage, todos los modelos juntos):

| Día | Input | Output | Output / total |
|---|---|---|---|
| 23/09 | 883.240 | 5.544 | 0,6 % |
| 26/09 | 221.064 | 1.504 | 0,7 % |
| 28/09 | 339.868 | 2.224 | 0,7 % |

**Qué dice:** el ~99 % de los tokens es **entrada**, o sea prompts y memoria
que se mandan en cada vuelta. La salida, con el razonamiento incluido, es
casi nada: aunque cueste 6 veces más por token, es ~4 % del costo. Por eso
la **palanca 2 (Cerebro en `low`) baja de prioridad**: sigue siendo un
dropdown sin riesgo, pero no es donde está la plata. Lo que importa es lo que
achica la entrada: la palanca 1 (Asesor de cartero, ~17 mil tokens de entrada
por mensaje de stock el 23/09), la 4 (prompt reenviado en cada vuelta de
herramienta), la 6 (memoria) y la 7 (TOON).

**Falta un número clave:** cuánto de esa entrada fue **cached** (a US$0,20/M)
y cuánto no (a US$2/M). Es una diferencia de 10 veces. Ejemplo con el 23/09:
todo sin descuento ≈ US$1,77; todo con descuento ≈ US$0,18. En producción
(~5.400 mensajes/mes, a ~20 mil tokens de entrada cada uno ≈ 108 M tokens)
da entre ~US$22 y ~US$216/mes según ese porcentaje.

**Descuento medido (OpenAI Usage → Prompt caching, 22 al 29/09):** hit rate
**40,9 %**. Se leyeron del caché 926 mil tokens y se escribieron 1,3 M; sin
caché, 717. Hay **0,69 lecturas por escritura**: la mayoría de los prompts
se guardan en el caché y vencen antes de que se vuelvan a usar. Precio
promedio ≈ 0,41 × US$0,20 + 0,59 × US$2 ≈ **US$1,26/M**, suponiendo que la
escritura se cobra como entrada normal; hay que confirmarlo en "Spend
categories". Para producción da **~US$135/mes** si el hit rate se queda en
41 %. Siguiente paso: ver la sección "Prompt cache diagnostics" del mismo
panel, que dice por qué falla el caché.

## Auditoría de "bombas de costo" (2026-09-29)

Pedido de Dueño a partir de dos reels: uno es una lista para que un agente
revise costos (llamadas repetidas, loops, límites por usuario, alertas de
gasto, proyección por cantidad de usuarios); el otro dice que "un LLM en un
loop con herramientas quema tokens: acotá las herramientas y controlá el
estado". Revisado en n8n y en la base, solo lectura.

**Lo que ya está bien:**
- **El bot no se contesta a sí mismo.** `Recepción anterior` filtra con
  `¿es incoming?`, así que los mensajes que manda el bot disparan el webhook
  pero cortan ahí en ~0,1 s.
- **Los loops de los agentes tienen tope.** Ninguno configura
  `maxIterations`, así que usan el valor por defecto del nodo (10 vueltas).
  El peor caso del Cerebro es 10 vueltas más 10 del reintento de grounding.
- **Los prompts están bien ordenados para el caché.** En el Cerebro, la
  parte fija va primero y las variables al final, y las herramientas no
  cambian. El 41 % de descuento se explica por el poco tráfico de las
  pruebas, no por un prompt que cambie al principio.
- **El cron `Resumir y purgar` es barato y tiene tope.** Corre una vez por
  día, solo con conversaciones de más de 90 días, con `gpt-4.1-mini`.
- **La memoria pesa poco.** En la sesión de un dentista, las filas de
  herramienta tienen ~1.000 caracteres en promedio (2.800 como máximo). Lo
  caro son los prompts (~8 mil tokens cada uno), no la memoria.

**Bombas encontradas:**

1. **No hay límite de mensajes por número (la más peligrosa).** Si del otro
   lado hay otro bot (por ejemplo, la respuesta automática de un negocio en
   WhatsApp Business), los dos se contestan sin parar. Cada vuelta es una
   llamada al Cerebro (~2-3 centavos). Con una vuelta cada ~30 s son ~2.900
   por día, o sea **~US$60-90 por día** hasta que alguien lo note. El
   debounce no lo frena, porque solo junta mensajes seguidos.
   Arreglo barato con el Redis que ya existe: un contador por teléfono que
   vence en 1 hora (`INCR` + `EXPIRE`). Si pasa de ~30 mensajes, no se llama
   al Cerebro y se marca el flag de humano, que ya existe, para que la
   clínica lo mire. Se cruza con `defensa-de-seguridad.md`, donde el rate
   limiting quedó "fuera de la primera etapa": por costo, esto va **antes
   de producción**.
2. **No hay tope de gasto en OpenAI.** No hay nada que corte si un bug se
   dispara. Arreglo, del lado de Dueño en el panel de OpenAI: un proyecto y
   una API key solo para este sistema, con presupuesto mensual y alertas.
   Como OpenAI cobra por adelantado, dejar la **recarga automática
   apagada** hace que el saldo funcione de tope real.
3. **El chequeo cruzado de disponibilidad es "un LLM en un loop"** (lo del
   segundo reel). El pipeline 2, paso 4, del prompt del Cerebro obliga a
   llamar a `Consultar disponibilidad` una vez por cada dentista cuando la
   hora pedida no está libre. Cada llamada es una vuelta más del agente, y
   en cada vuelta se reenvía el prompt entero. Arreglo: que la herramienta
   acepte "todos los dentistas que hacen este tratamiento" y devuelva todo
   en una sola llamada. Pasa de 3-4 vueltas a 1 y achica el prompt (se va
   la regla del paso 4). Es la versión concreta de la palanca 4.
4. **La memoria compartida entre el Asesor y Stock duplica cada mensaje de
   stock** (visto en `n8n_chat_histories`, sesión 7). Los dos usan
   `sessionKey = conversationId`, así que cada mensaje de stock deja 6
   filas: el mensaje del dentista y el `DERIVAR_STOCK` del Asesor, y otra
   vez el mismo mensaje, la llamada a la herramienta, el resultado y la
   respuesta de Stock. Cuesta pocos tokens, pero llena la ventana de 15 con
   ruido. Se arregla solo con la palanca 1: si el Asesor ya no hace de
   cartero, no escribe el `DERIVAR_STOCK`.

**Menores, sin acción por ahora:** `Traer historial de conversacion` del
Cerebro hace una query cuyo resultado no usa nadie (no gasta tokens). La
transcripción de audios no tiene tope de duración: es un costo chico por
minuto, a revisar si aparecen audios largos.

**Proyección por cantidad de clínicas** (con el hit rate de hoy, ~US$135
por clínica por mes solo de OpenAI; el VPS y Supabase son fijos):

| Clínicas | OpenAI por mes, hoy | Con palancas 1, 3 y bomba 3 (~−40 %) |
|---|---|---|
| 1 | ~US$135 | ~US$80 |
| 10 | ~US$1.350 | ~US$800 |
| 100 | ~US$13.500 | ~US$8.000 |

Con más clínicas en la misma cuenta, el hit rate debería subir, porque el
prompt fijo es el mismo para todas. El nombre de la clínica va arriba, así
que eso depende de moverlo al bloque variable cuando se haga el multi-clínica.

## Jev como clasificador (evaluado 2026-09-29)

**Qué es.** Jev (TypeSafe AI, salió el 15/09/2026) es un modelo que **no
escribe texto**: recibe un texto y una pregunta cerrada y devuelve una
probabilidad. Tiene 3 tipos de pregunta: `choice` (elegir entre opciones que
uno define), `score` (poner una nota en una escala) y `noul` (sí/no). Se usa
por OpenRouter (`typesafe/jev-latest`, `jev-1.13`) con una llamada HTTP.
Cuesta US$0,042 por millón de tokens de entrada y la salida es gratis, o sea
~50 veces menos que Terra solo en la entrada. Tarda ~170 ms.

**Límites que importan acá.**
- No lee una charla: recibe un solo texto. Para el caso "sí" (ver arriba)
  hay que armarle el texto con el último mensaje del bot + el del usuario.
- La documentación no dice nada de **español**. Hay que probarlo.
- Falla en fechas, cuentas y preguntas indirectas; TypeSafe dice que no se
  use como barrera de seguridad.
- Tiene dos semanas en el mercado, y OpenRouter sería un proveedor más.
- En n8n no hay nodo propio: va con un `HTTP Request`, no con el nodo de
  modelo de chat. Por eso no le afecta lo que descartó a OpenRouter para el
  Cerebro (que ese nodo no expone `reasoningEffort`).

**Veredicto.** Jev **no reemplaza al Cerebro**. El Cerebro no se dedica a
decidir a dónde va el mensaje: eso ya lo hace el código gratis
(paciente/dentista/renegociación). Lo que cuesta es que **escribe la
respuesta y usa herramientas en varias vueltas**, y cada vuelta reenvía el
prompt entero (palanca 4). Eso Jev no lo puede hacer. Poner a Jev delante
de todos los mensajes de pacientes tiene el mismo problema que el enrutador
del 24/09: una llamada más para decidir algo que hoy ya es gratis, y el
riesgo de que se pierda el "sí".

**Dónde sí entra:**
- **Palanca 1**: como el clasificador "stock o agenda" del dentista, en
  lugar de `gpt-5.6-luna`. Es exactamente el caso para el que existe Jev:
  una pregunta cerrada que se repite en cada mensaje. Es más barato y más
  rápido que luna, y la probabilidad sirve para decidir cuándo hay dudas:
  si no llega a ~0,8, se manda al Asesor como hoy.
- **Palanca 5**: `noul` "¿este mensaje es solo un cierre (gracias/chau) y
  no responde a una pregunta del bot?", con el último mensaje del bot en el
  texto. Sigue siendo un ahorro chico.

**Condición para usarlo.** Antes de armarlo, una prueba corta por HTTP con
~30 mensajes reales en español de dentistas: stock, agenda y cambios de
tema. Si acierta menos que luna, se usa luna y listo; el diseño de la
palanca 1 es el mismo con cualquiera de los dos. **No cambia el orden de
los próximos pasos**: lo primero sigue siendo la palanca 0 (medir).

Fuentes: [OpenRouter, Jev vs LLM-as-a-Judge](https://openrouter.ai/blog/tutorials/jev-vs-llm-as-a-judge/),
[Requesty, Jev explained](https://www.requesty.ai/blog/typesafe-jev-explained),
[Wikipedia](https://en.wikipedia.org/wiki/Jev_(AI_model)).

## Puntos débiles a tener en cuenta

- **El descuento por repetición dura pocos minutos.** En una clínica con poco
  tráfico, un mensaje aislado a las 15:40 no lo aprovecha. Por eso la palanca
  0 es primero: si el "cached" es bajo, recortar prompts (4) vale más.
- **Cada agente nuevo es una pieza más para mantener** (otro prompt, otra
  memoria, otra forma de romperse). La palanca 1 es chica a propósito.
- **Cambiar de modelo obliga a re-probar todo** lo que ese agente hace; no se
  cambia sin la batería de pruebas.
- **Proyección gruesa para una clínica** (a confirmar con la palanca 0):
  30 charlas de pacientes por día × 6 mensajes × 30 días ≈ 5.400 mensajes;
  a 2-3 centavos cada uno ≈ **US$110-160/mes** hoy. Con las palancas 1-3
  debería bajar a algo del orden de la mitad.

## Plan de aplicación (revisado en modo plan, 2026-09-29)

Aprobado por Dueño el 29/09. **Se aplica ya**, antes de seguir con otras
pruebas, para que las pruebas salgan más baratas. **Escalón 0 ✅ (29/09):**
tope de gasto de la organización en US$20/mes con alertas en 3, 11 y 20;
cobro de la escritura al caché verificado (ver el paso 2); credencial nueva
"OpenAI Agente rosario" puesta en los 6 nodos activos (verificado por API:
los 4 agentes, Whisper de `Recepción anterior` y `Generar resumen` de la
limpieza). OpenRouter ✅: key "Agente Rosario Open Router" con tope propio
de US$5 y **vencimiento el 28/03/2027** (OpenRouter no deja cambiarlo). Si
Jev pasa a producción, antes de esa fecha hay que crear una key nueva y
cambiarla en la credencial de n8n, o el clasificador deja de andar. **Escalón 1 ✅ (29/09, verificado por API):** `cerebro`, `asesor`,
`stock`, `renegociación` (con tilde, da igual: es un texto fijo). Medir el
hit rate al día siguiente de pruebas. **Escalón 2 ✅ (29/09):** armado con el
nodo extra `Recuperar mensajes` (ver el paso 2 del escalón). Prueba con tope 3:
el contador anduvo bien desde el primer mensaje, pero el 4.º y el 5.º pasaron
igual (ejecuciones 9775 y 9779: el IF dio "sí" con valor 4 y 5 contra 3, con
la versión con 3 ya publicada a las 17:36 UTC); el 6.º se frenó bien. Causa
no confirmada: lo más probable es que el cambio a 3 todavía no hubiera tomado
efecto en esas ejecuciones. El aviso por Telegram se probó aparte (con
`¿Recién pasó?` en 7) y llegó. Quedó publicado con 40 y 41 (verificado por
API). Durante la prueba hubo un 500 de OpenAI en el `Asesor dentista`
(ejecución 9772 → 9774, "The server had an error processing your
request"), puntual: los mensajes siguientes pasaron por el mismo Asesor sin
problema. **Escalón 3 ✅ (29/09): gana `gpt-5.6-luna` en `low`** (86/86;
Terra también 86/86, Mini 85/86, Jev 76/86). Detalle en
`banco-clasificador-casos.md`, `## Resultados`, y decisión 6 de
`modelo-por-agente.md`. OpenRouter/Jev queda sin uso en el sistema.
**Sigue el escalón 4** (en una conversación nueva).

**Regla de Dueño (29/09): primero el resultado, después el costo.** No se
baja de modelo a un agente si eso arriesga la calidad. Antecedente: luna como
Cerebro anduvo peor que `gpt-4.1-mini` (`modelo-por-agente.md`, decisión 5).

### Lo que la revisión corrigió de las secciones del 29/09 escritas en modo auto

| Qué decía | Qué es en realidad (verificado) | Consecuencia |
|---|---|---|
| ~17-20 mil tokens de entrada por mensaje | **~34 mil por mensaje de stock** (28/09: 339.868 tokens ÷ 10 mensajes; cada uno es 1 Asesor + 1 Stock con 1-2 vueltas de herramienta, ~8-9 mil tokens por vuelta) | Lo que manda es **cantidad de vueltas × tamaño del prompt**. Hay que atacar las vueltas |
| Palanca 2: poner el Cerebro en `low` | La salida es el 0,7 % de los tokens (~4 % del costo). Casi no ahorra y arriesga las fechas, que justo por eso se pasaron a Terra | **Se descarta.** El Cerebro no se toca |
| Palanca 3: Stock con luna | Choca con la regla de Dueño y con su prueba de luna | **Se descarta por ahora** |
| Jev para la palanca 1 | Contra luna ahorra centésimas de centavo; lo que importa es cuál acierta más | Se decide con **un banco de prueba de 4 candidatos**, no a ojo |
| Bomba 1: "~30 mensajes, marcar humano" | Decidido por Dueño: **40 respuestas por hora por conversación**; al pasarlo, el bot se calla y avisa por Telegram | Escalón 2 |
| Proyección por clínica (~US$135/mes) | Salió de suponer ~20 mil tokens por mensaje de paciente, un número sin medir | Hay que medir un mensaje de paciente real con el guion de la verificación |
| (no estaba) | El nodo `OpenAI Chat Model` (v1.3, con la Responses API prendida por defecto) tiene la opción **`promptCacheKey`**. Ayuda a que OpenAI mande los pedidos del mismo agente a la misma copia del caché, que hoy acierta el 41 % | Es la palanca más barata: escalón 1 |
| `maxIterations` "probablemente 10" | Confirmado: por defecto es 10 (`nodes-langchain.agent`, `options.maxIterations`) | No hay loops infinitos; no hace falta tocarlo |

### Decisiones

- **Clasificador stock/agenda:** se arma un banco con 4 candidatos elegidos
  por Dueño: `gpt-5.6-luna` (US$0,20/M), `gpt-5.4-mini` (US$0,75/M),
  `gpt-5.6-terra` en `low` (US$2/M, techo de calidad) y Jev por OpenRouter.
  Dueño carga créditos en OpenRouter (le sirven también para su Jarvis).
  **Criterio para elegir:** cero casos de agenda mandados a stock (es el error
  que daña), al menos 95 % de aciertos en total, y entre los que pasen, el
  más barato.
- **Tope por conversación:** 40 respuestas del bot por hora. Al pasarlo, el
  bot se calla hasta que venza la hora y llega **un solo** aviso por Telegram.
- **Se posponen, con motivo:** dieta agresiva de prompts (palanca 4: riesgo
  alto, techo de 12-18 %); atajo sin IA para "gracias" (palanca 5: el Cerebro
  ya contesta `NO_RESPONDER`, el ahorro es chico); memoria de 15 a 10
  (palanca 6: la memoria pesa ~1-2 mil tokens, no es el problema); TOON
  (palanca 7: cambia el formato que lee el Cerebro, riesgo contra ahorro chico).

### Escalones (encadenados, en modo profesor: Dueño arma en n8n)

Reglas de siempre: no se edita `flows/*.json`; Claude explica los nodos
agrupados y Dueño los arma a mano; los prompts se editan en el repo y se
pegan con `python scripts/armar-prompt.py`.

#### Escalón 0 — Freno de gasto en OpenAI y cuenta de OpenRouter (Dueño, en los paneles)
1. OpenAI: crear un proyecto solo para este sistema con su propia API key,
   ponerle presupuesto mensual y alertas, y **apagar la recarga automática**
   (el saldo prepago queda como tope real). Cambiar la credencial "OpenAi
   account" de n8n a la key nueva.
2. OpenAI → Usage → "Spend categories": confirmar si la escritura al caché se
   cobra como entrada normal (es un supuesto de las cuentas).
   **Resultado (29/09): el supuesto era falso.** La escritura al caché es una
   categoría aparte y cuesta **1,25 × la entrada** (Terra: US$2,50/M contra
   US$2/M; el caché leído, US$0,20/M). Semana del 22 al 29/09 en Terra:
   escritura US$3,35, caché leído US$0,185, entrada normal US$0,001, salida
   US$0,17. O sea, **~90 % del gasto de Terra es escritura al caché**, y casi
   todo lo que no sale del caché se cobra como escritura. Cuenta de control:
   0,925 M leídos ÷ (0,925 + 1,34 M escritos) = 41 %, igual al hit rate medido.
   Consecuencias: cada token que falla el caché cuesta 12,5 veces uno que
   acierta, así que el escalón 1 (`promptCacheKey`) pesa más de lo que se
   creía. Además, la escritura dura como mínimo 30 minutos: con pruebas
   espaciadas más que eso, el caché vence y se vuelve a escribir. Aparece
   también una categoría "cache writes - 12hr" (retención extendida, en
   US$0); queda anotada como palanca posible, sin evaluar.
3. OpenRouter: abrir la cuenta, cargar créditos (el mínimo alcanza), crear
   una API key y cargarla en n8n como credencial "Header Auth"
   (`Authorization: Bearer …`).

#### Escalón 1 — `promptCacheKey` fijo por agente (sin riesgo)
En el `OpenAI Chat Model` de cada agente → Options → Prompt Cache Key, un
texto fijo por agente: `cerebro`, `asesor`, `stock`, `renegociacion`. No
cambia nada de lo que contesta el bot.
Workflows: `Cerebro del agente` (5ap95dap1xBGUVTw), `Asesor dentista`
(ATCmt3cnHKezcwZw), `Stock` (p3z8kXAtFMURi26C), `Renegociación de turno`
(qaIjHARdOqVI2nIt).
Verificación: al día siguiente de pruebas, comparar el hit rate en OpenAI →
Prompt caching (hoy 40,9 %).

#### Escalón 2 — Tope de 40 respuestas por hora (`Recepción anterior`, v0AU0ExcDt4flZK9)
Va **después de `Borrar buffer`** (así el buffer se vacía igual) y **antes de
`Split Out`**. Cuenta una sola vez por respuesta, porque la ejecución que llega
ahí es la única que pasa el debounce.
1. Redis `Incrementar tope`: operación *increment*, key
   `{{conversation_id}}_tope_{{ $now.toFormat('yyyyMMddHH') }}` (el mismo
   patrón que `_humano` y `_buffer`, más la hora del reloj), con Expire y un
   TTL de 3600 s.
   **Por qué lleva la hora en la key:** el nodo de Redis vuelve a poner el
   vencimiento en cada incremento (verificado: `expire` va atado a `incr`).
   Con una key fija, un dentista que escribe al menos una vez por hora nunca
   la vería vencer y llegaría a 40 a lo largo del día. Con la hora en la key,
   el tope es "40 por hora de reloj" y se reinicia solo.
2. IF `¿Dentro del tope?`: valor ≤ 40 → `Recuperar mensajes` → `Split Out`.
   **Por qué hace falta `Recuperar mensajes` (visto al armarlo, 29/09):** el
   Redis *increment* no deja pasar el item que recibe; devuelve solo
   `{ "<key>": <número> }`, así que se pierde el `message` que `Split Out`
   parte. `Recuperar mensajes` es un Edit Fields con un solo campo `message`
   (Array) = `{{ $('Borrar buffer').item.json.message }}`. El valor del tope
   se lee con `{{ Object.values($json)[0] }}` porque el nombre del campo
   cambia con la conversación y la hora.
3. Rama falsa: IF `¿Recién pasó?` (valor == 41) → Telegram con la misma
   credencial y chat que `Notificación de error` ("Aviso de errores"),
   texto: número, `conversation_id` y "pasó 40 respuestas en 1 hora, el bot
   se calló hasta que venza". Si es mayor a 41, no hace nada.
Prueba: bajar el tope a 3, mandar 4 mensajes separados por más que el
debounce. Tiene que llegar 1 aviso y la 4.ª respuesta no tiene que salir.
Después volver a 40 y borrar la key de prueba.

#### Escalón 3 — Banco de prueba del clasificador (workflow nuevo de prueba, manual)
**Cambio del 29/09:** los casos salen de `mensajes_historial` (no de
`n8n_chat_histories`, que tiene ~15) y cada caso lleva "Turnos sin marcar:
sí/no", porque el Asesor decide el cierre del día con ese dato. Los 86
casos, las etiquetas y el porqué están en `banco-clasificador-casos.md`.
Consecuencia para el escalón 4: el clasificador tiene que recibir
`cierre_pendiente` además del último mensaje del bot.
1. Dataset: SQL sobre `n8n_chat_histories` (sesiones de dentistas). Por cada
   mensaje `human`: el último mensaje `ai` anterior (sin `[]` ni
   `DERIVAR_STOCK`) y la etiqueta **stock** si el `ai` siguiente es
   `DERIVAR_STOCK`, si no **agenda**. Dueño revisa las etiquetas.
2. Sumar ~10 casos difíciles a mano en un Code node: cambio de tema ("listo lo
   de guantes, ¿qué tengo mañana?"), "sí"/"dale" después de una pregunta de
   stock o de agenda, recuento con números sueltos, bloqueos.
3. Correr los 4 candidatos: 3 nodos `Text Classifier` (categorías stock y
   agenda, cada uno con su modelo) y un `HTTP Request` a Jev (`choice`, con
   `typesafe/jev-latest`). Entrada de cada caso: "Último mensaje del bot: … /
   Mensaje del dentista: …".
4. Code final: aciertos, errores agenda→stock, errores stock→agenda, costo
   estimado. Se elige con el criterio de arriba. Costo total del banco: menos
   de US$0,10.

#### Escalón 4 — El Asesor deja de hacer de cartero (`Asesor dentista`)
Hoy: `Edit Fields` → `AI Agent` (Terra, ~8 mil tokens) → `If: ¿deriva a
stock?` → `Call 'Stock'`.
Nuevo, dentro del mismo workflow (el Cerebro no se toca):
1. Postgres `Último mensaje del bot`: el último `ai` de `n8n_chat_histories`
   de la sesión, con el mismo filtro del banco.
2. El clasificador ganador → IF stock → **`Call 'Stock'` directo** (el nodo
   que ya existe).
3. **Red de seguridad**, por si un mensaje de agenda llega a Stock: el prompt
   de Stock suma la regla "si el mensaje no es de stock, respondé exactamente
   `DERIVAR_ASESOR`" (prompt v11 en el repo). Si Stock devuelve eso, pasa al
   `AI Agent` del Asesor. Si en ese camino el Asesor contesta
   `DERIVAR_STOCK`, no se vuelve a Stock: sale un mensaje fijo ("No te
   entendí bien, ¿me lo decís de otra forma?"). Como máximo son 3 llamadas,
   sin ping-pong.
4. IF agenda → `AI Agent` del Asesor como hoy (si contesta `DERIVAR_STOCK`,
   sigue yendo a Stock, como hoy).
5. Los caminos terminan en nodos que devuelven el campo `output`, que es lo
   que lee `Filtrar cierre1` en el Cerebro.
De paso se arregla la memoria duplicada (bomba 4): el Asesor deja de
escribir `DERIVAR_STOCK` en cada mensaje de stock.
Ahorro esperado: ~8 mil de ~34 mil tokens por mensaje de stock (~25 %).
Pruebas: 5 mensajes de stock (consultar, ajustar, agregar insumo, recuento),
3 de agenda, 3 cambios de tema y 1 mensaje de agenda forzado a Stock para
probar la red.

#### Escalón 5 — Disponibilidad de varios dentistas en una sola llamada (menos vueltas del Cerebro)
Hoy, si la hora pedida no está libre, el pipeline 2 paso 4 del Cerebro obliga
a llamar a `Consultar disponibilidad` una vez por cada dentista (3-4 vueltas,
~9 mil tokens cada una).
1. `Consultar disponibilidad` (O0HPAy2gzbT3uveh): input opcional nuevo
   `otros_dentistas_ids` como **texto** "10,11,12". Tiene que ser texto por el
   problema de `$fromAI` con listas vacías (memoria del paso 34 de stock).
   Si viene junto con `hora_deseada`, la query de ocupados trae también a esos
   dentistas (`dentista_id = ANY(...)`, con su columna) y `Calcular slots
   libres` devuelve además `hora_deseada_en_otros: [{dentista_id, disponible}]`.
   Sin ese input, la respuesta es igual a la de hoy, así que el Asesor, que
   usa la misma herramienta, no se entera.
2. `Call 'Consultar disponibilidad'` del Cerebro: sumar el `$fromAI` de
   `otros_dentistas_ids`.
3. Prompt del Cerebro (`prompt de agentes/cerebro/`): el paso 4 del pipeline 2
   y el paso 5 del pipeline 4 pasan a "una sola llamada con
   `otros_dentistas_ids` = los dentistas que hacen el tratamiento según la
   tabla de restricciones".
Pruebas: hora ocupada con un dentista y libre con otro, ocupada con todos,
tratamiento de conducto (solo 2 dentistas elegibles), y reagendar con hora
ocupada.

### Al cerrar cada escalón
- `today's plan/modelo-por-agente.md`: anotar el resultado del banco del
  clasificador (escalón 3).
- Documentación de nodos, `project status/node-list-sistema.md` e
  `index/_sistema.md`, según la regla "Documentación de workflows" de
  AGENTS.md.
- `pickup/handoff/latest.md`: marcar el escalón cerrado y cuál sigue.

## Verificación

- **Línea de base:** ~34 mil tokens de entrada por mensaje de stock (28/09) y
  41 % de caché.
- Después de los escalones 1 y 4, correr el mismo guion (10 mensajes de stock
  y 10 de paciente) en un día sin otras pruebas. Dividir los tokens del día en
  OpenAI Usage por la cantidad de ejecuciones del Asesor y Stock en n8n.
  **Meta: ≤ ~24 mil por mensaje de stock** y el hit rate de caché arriba del
  41 %. Con los 10 de paciente se mide por primera vez cuánto gasta un mensaje
  de paciente, y con eso se rehace la proyección por clínica.
- Que no se rompa nada de `resultados esperados/Comportamiento esperado del
  bot.md`, sobre todo el "sí" de los pacientes y el cambio de tema del
  dentista entre stock y agenda.
