# Cambio de prompt: el agente sigue confirmando turnos que no se agendaron

## Contexto

El 15/08 se aplicó un fix de prompt (Reglas 9 y 10 en el system prompt del
nodo "AI Agent", workflow "Cerebro del agente") para que el agente nunca
confirme una acción que una herramienta reportó como fallida, y para que
nunca ofrezca canales de contacto inexistentes (SMS, llamada). Ese fix está
documentado en `today's plan/manejo-de-errores-en-el-agente.md` (plan
todavía no archivado).

El 16/08 el incidente se repitió: el sub-workflow "Agendar turno" volvió a
fallar en la sincronización con Google Calendar (turno 53), la tool le
devolvió al agente `{ disponible: false, mensaje: "Tuve un problema para
confirmar el turno en el calendario, no quedó agendado..." }` — contrato
correcto, confirmado con la ejecución real (`n8n_executions` id `4466`) — y
el agente, con las Reglas 9 y 10 ya presentes en el prompt, igual le
respondió al paciente "Quedó agendado el turno para limpieza con Dentista A el
martes 25 de agosto a las 10:00" (ejecución `4464` de "Cerebro del
agente").

Como contingencia ya acordada (Decisión 7 del plan de manejo de errores),
Dueño aplicó el cambio de modelo del nodo "OpenAI Chat Model" en "Cerebro
del agente", de `gpt-5-mini` a `gpt-4.1-mini`, **antes** de que se abriera
este plan. Falta confirmar si ese cambio de modelo por sí solo resuelve el
síntoma, o si además hace falta ajustar el prompt (reforzar la Regla 9,
agregar un ejemplo concreto de este caso, u otra intervención).

Este plan queda abierto para retomar esa discusión en una conversación
aparte, sin mezclarla con el debugging del "Bad Request" de Google Calendar
(causa raíz distinta, trackeada en `today's plan/latest.md`).

## Segundo síntoma relacionado: falso negativo de disponibilidad (2026-08-17)

Dueño reportó que el bot dijo que las 11 no estaba disponible con Dentista A
para blanqueamiento el 3/9, cuando en realidad sí lo estaba. Reconstruido
con las ejecuciones n8n `4666`/`4667`/`4670`: el agente había consultado
disponibilidad bien en un mensaje anterior (30 slots libres ese día,
incluida la 11:00), pero al resumírselo al paciente solo mencionó 4
horarios de ejemplo. Cuando el paciente pidió esa hora puntual en el
mensaje siguiente, el agente no volvió a llamar a la herramienta — contestó
basándose en que su propio resumen anterior no la nombraba. Mismo mecanismo
de fondo que el síntoma principal de este plan (el modelo confía en texto
propio en vez del resultado real de una herramienta), pero en dirección
contraria: acá niega algo que sí existe, en vez de confirmar algo que
falló.

**Decisión:** se aplicó un fix de prompt en `prompt de agentes/cerebro/
prompt-cerebro.md` (todavía no en n8n — pendiente que Dueño lo suba): se
reforzó la regla dura transversal aclarando que un mensaje propio anterior
nunca es fuente válida de un dato de herramienta, se agregó al pipeline 2
paso 3 la instrucción de volver a llamar "Consultar disponibilidad" si la
hora puntual se pide en un turno posterior al de la consulta, y se corrigió
la misma ambigüedad ("en la misma conversación" → "en este mismo turno") en
el pipeline 4 paso 4. Se decidió no esperar a resolver el síntoma original
de este plan para aplicar este fix — la causa y el cambio son acotados y no
chocan con nada de lo pendiente abajo.

## Tercer síntoma: confirmó un turno sin haber llamado a "Agendar turno" (2026-08-17)

Dueño confirmó un turno con "si" y el bot contestó "ya te dejo reservado el
turno con Dentista A el 3 de septiembre a las 11" — no se agendó ni en Supabase
ni en Google Calendar. Ejecución n8n `4681`: no hay ningún tool call a
"Agendar turno" en esa invocación — el agente no la llamó en absoluto. Es
una variante más grave del síntoma original de este plan (ahí la tool sí se
llamaba y devolvía `disponible: false`, acá directamente no se llamó).

**Decisión:** se aplicaron por fin las Reglas 9 y 10 (definidas el
2026-08-15/16 en `Archivo/cerebro del agente/planes/2026-08-16.md`, nunca
subidas al prompt real pese a que este mismo plan ya lo señalaba como
"punto de partida lógico"). Adaptadas a la estructura v19+: la ex Regla 9
se fusionó en la Regla dura transversal de `prompt-cerebro.md` (reforzada
para cubrir explícitamente "nunca la llamé" y no solo "ignoré su error"), y
se agregó un pointer específico en el paso 8 del pipeline 2 (Agendar
turno) — el punto exacto de este incidente. La ex Regla 10 (límites de
capacidad, no ofrecer SMS/llamada) pasó a ser una sección nueva. Se
verificó además que el paso 6 del plan original de las Reglas 9/10 (agregar
`cancelado: false` / `disponible: false` en los `Edit Fields` de rama
"turno no encontrado" de Cancelar/Reagendar turno) **ya estaba aplicado en
n8n** — no quedaba pendiente.

## Cuarto síntoma → se agrega una verificación por código (2026-08-17)

Ver el síntoma completo arriba ("Cuarto síntoma, con el fix v20/v21 ya en
producción"). Dueño pidió, en vez de seguir puliendo el prompt para este
mismo tipo de caso, agregar una **verificación por código** que corra
después del AI Agent y antes de mandar el mensaje: un chequeo automático
que detecte cuándo la respuesta afirma un dato de herramienta (disponible/
ocupado, agendado, cancelado, reagendado) sin que la herramienta
correspondiente se haya llamado en ese mismo turno. Esto no reemplaza el
prompt — es una red de seguridad para cuando el modelo no respeta la regla
dura, sin importar qué tan bien esté redactada.

### 1. Chequeo por código, no por otro LLM

El chequeo de grounding se hace con un nodo `Code` que verifica, por cada
herramienta sensible (`Consultar disponibilidad`, `Agendar turno`,
`Cancelar turno`, `Reagendar turno`), si esa herramienta se ejecutó en este
mismo turno (`$('Call \'X\'').all()`, con try/catch porque el nodo no
existe en el árbol de ejecución si no se llamó) cruzado con si el texto de
la respuesta contiene lenguaje que afirma ese tipo de dato (regex/keywords
sobre disponibilidad, confirmación de turno, cancelación, reagendamiento).

**Por qué**: es determinístico, gratis (no llama a ningún LLM) y ataca
exactamente el patrón de bug confirmado 4 veces — la herramienta
simplemente no se llamó. Una verificación más fina (cruzar fecha/hora/
dentista exactos de la afirmación contra el resultado real de la
herramienta) requeriría parsear lenguaje natural en español de forma
confiable, con mucho más riesgo de falsos positivos/negativos, para ganar
poco: en los 4 incidentes reales, el problema nunca fue "llamó a la
herramienta pero mintió sobre el resultado" — siempre fue "no la llamó en
absoluto".

### 2. Ante un fallo de grounding: un reintento interno, con corrección, antes de caer a un mensaje seguro

Dueño prefirió esto sobre bloquear directo: cuando el chequeo detecta que
la respuesta no está respaldada, antes de mandarle algo genérico al
paciente, se le da al agente una segunda chance en el mismo turno — se le
arma un mensaje con la respuesta que falló, el motivo, y la instrucción
explícita de volver a responder llamando primero a la herramienta
correspondiente. Si esa segunda respuesta pasa el chequeo, se manda tal
cual (el paciente nunca ve que hubo un error). Si vuelve a fallar, recién
ahí se cae a un mensaje neutro fijo + se etiqueta la conversación
`necesita-dentista` (reutilizando el workflow "Derivar a dentista" que ya
existe) para que un humano la revise. Nunca más de un reintento — evita un
loop y un costo de LLM sin techo.

**Por qué**: mejor experiencia para el paciente cuando el reintento
corrige solo (que va a ser la mayoría de los casos, dado que el modelo
suele tener las herramientas correctas disponibles, solo no las llamó la
primera vez), a cambio de algo de latencia y un llamado extra a OpenAI
únicamente en el turno donde falla — no en cada turno.

### 3. El reintento usa un nodo AI Agent separado, sin memoria conectada

En vez de volver a disparar el mismo nodo "AI Agent" (que tiene la memoria
Postgres conectada), el reintento corre en un nodo nuevo "AI Agent
(reintento)": mismo System Message, mismos 7 tool nodes y mismo modelo
(conexiones adicionales desde los nodos ya existentes), pero **sin**
conectar "Postgres Chat Memory".

**Por qué**: el nodo de memoria de LangChain guarda automáticamente el
turno humano/IA cada vez que el AI Agent corre, como parte de su propio
ciclo de ejecución — no hay forma de interceptar eso desde un nodo Code
después. Si el reintento usara el mismo AI Agent con la misma memoria
conectada, se guardarían dos intercambios humano/IA para un solo mensaje
real del paciente (el fallido y el reintento), ensuciando el historial de
LangChain (`n8n_chat_histories`) de forma silenciosa. Al no conectar
memoria en el nodo de reintento, y en cambio pasarle a mano el historial ya
disponible (el mismo que trae "Traer historial de conversación" desde
`mensajes_historial`, una tabla propia, no la de LangChain) como parte del
texto de entrada, se evita esa duplicación por completo.

**Limitación que queda pendiente, aceptada por ahora**: el primer intento
fallido igual queda guardado por el nodo de memoria del AI Agent principal
*antes* de que el chequeo de código pueda actuar — eso pasa siempre,
reintente o no. Con este diseño no se duplica ni empeora, pero tampoco se
limpia: ese turno fallido va a seguir estando en el contexto de LangChain
para futuros mensajes de esa conversación. No bloquea esta implementación
(la tabla `mensajes_historial` propia, que es la que arma el
`contextoTemporal`/historial visible del prompt, sí queda limpia siempre —
ver nodo "Execute a SQL query" abajo). Si más adelante se vuelve un
problema real, la corrección sería un `UPDATE` puntual sobre la fila más
reciente de `n8n_chat_histories` para esa `session_id`, pendiente de
diseñar cuando haga falta.

## Nodos, parámetros y conexiones — verificación de grounding

Todos estos nodos van en el workflow **"Cerebro del agente"** (`5ap95dap1xBGUVTw`).

### Nodo: Verificar grounding (`n8n-nodes-base.code`, v2)

Va después de "AI Agent" (y, en loop, también recibe la salida de
"AI Agent (reintento)"). Antes iba "AI Agent" → "Filtrar cierre" directo;
ahora "AI Agent" → "Verificar grounding" → (de ahí sigue el flujo).

**Código (campo JavaScript):**
```js
const output = $input.first().json.output || '';

if (output.trim() === 'NO_RESPONDER') {
  return [{ json: { output, grounded: true, motivo: null, esReintento: false } }];
}

const texto = output.toLowerCase();

function fueLlamada(nombreNodo) {
  try {
    const items = $(nombreNodo).all();
    return items && items.length > 0;
  } catch (e) {
    return false;
  }
}

const dentistas = ['manuel', 'valentina', 'maría emilia', 'maria emilia', 'alberto'];
const mencionaDentistaConHora =
  dentistas.some(d => texto.includes(d)) &&
  /\d{1,2}([:.]\d{2})?\s*(hs|horas)?/.test(texto);

const palabrasDisponibilidad = ['disponible', 'no hay', 'ocupad', 'libre', 'lugar', 'horario'];
const respondeSobreDisponibilidad =
  mencionaDentistaConHora && palabrasDisponibilidad.some(p => texto.includes(p));

const confirmaAgendamiento = /(qued[oó]|ya est[aá]) (agendad|reservad|confirmad)/.test(texto);
const confirmaCancelacion = /(qued[oó]|ya est[aá]|ya lo) cancel/.test(texto);
const confirmaReagendamiento = /(qued[oó]|ya est[aá]) (reagendad|cambiad)/.test(texto);

const checks = [
  { activa: respondeSobreDisponibilidad, tool: "Call 'Consultar disponibilidad'", motivo: 'menciona disponibilidad/ocupación de un dentista y horario sin haber llamado a Consultar disponibilidad en este turno' },
  { activa: confirmaAgendamiento, tool: "Call 'Agendar turno'", motivo: 'confirma que un turno quedó agendado sin haber llamado a Agendar turno en este turno' },
  { activa: confirmaCancelacion, tool: "Call 'Cancelar turno'", motivo: 'confirma que un turno quedó cancelado sin haber llamado a Cancelar turno en este turno' },
  { activa: confirmaReagendamiento, tool: "Call 'Reagendar turno'", motivo: 'confirma que un turno quedó reagendado sin haber llamado a Reagendar turno en este turno' },
];

const fallos = checks.filter(c => c.activa && !fueLlamada(c.tool));
const esReintento = fueLlamada('Preparar reintento');

return [{
  json: {
    output,
    grounded: fallos.length === 0,
    motivo: fallos.map(f => f.motivo).join(' | ') || null,
    esReintento,
  }
}];
```

**Conecta a:** "If: ¿grounded?"

### Nodo: If: ¿grounded? (`n8n-nodes-base.if`, v2.3)

**Condición:** `{{ $json.grounded }}` es `true` (boolean, mismo estilo que
"Cliente existe"/"If: ¿tiene renegociación activa?").

**Conecta a:** salida `true` → "Filtrar cierre" (nodo existente, se le
agrega esta conexión nueva). Salida `false` → "If: ¿ya reintentó?"

### Nodo: If: ¿ya reintentó? (`n8n-nodes-base.if`, v2.3)

**Condición:** `{{ $json.esReintento }}` es `true`.

**Conecta a:** salida `false` (primera vez que falla) → "Preparar
reintento". Salida `true` (el reintento también falló) → "Armar mensaje de
fallback".

### Nodo: Preparar reintento (`n8n-nodes-base.code`, v2)

**Código:**
```js
const chatInputOriginal = $('Preparar entrada').item.json.chatInput;
const respuestaFallida = $json.output;
const motivo = $json.motivo;

const historial = $('Traer historial de conversacion').all()
  .map(i => i.json)
  .reverse()
  .map(m => `${m.rol === 'user' ? 'Paciente' : 'Vos'}: ${m.contenido}`)
  .join('\n');

const textoParaReintento = `Historial reciente de la conversación:\n${historial}\n\nMensaje actual del paciente: "${chatInputOriginal}"\n\n[Corrección interna — esto no es un mensaje del paciente, no se lo menciones ni te disculpes por esto con él: tu respuesta anterior fue "${respuestaFallida}", pero ${motivo}. Volvé a responder desde cero, llamando primero a la herramienta correspondiente antes de afirmar cualquier dato de turno/disponibilidad.]`;

return [{ json: { textoParaReintento } }];
```

**Conecta a:** "AI Agent (reintento)"

### Nodo: AI Agent (reintento) (`@n8n/n8n-nodes-langchain.agent`, v3.1)

Copia del nodo "AI Agent" existente, con estas diferencias puntuales:

| Campo | Valor |
|---|---|
| `text` | `={{ $json.textoParaReintento }}` |
| `options.systemMessage` | Copiar tal cual el mismo texto del System Message del nodo "AI Agent" actual (Parameters → Options → System Message) — mismas reglas, mismas tablas, mismos pipelines. |
| Memoria (`ai_memory`) | **Sin conectar** — a propósito, ver Decisión 3 arriba. |

**Conexiones nuevas a agregar** (además de las que ya tienen hacia "AI
Agent", se agrega una conexión más desde cada uno de estos hacia el nodo
nuevo):
- Las 7 tool nodes: `Call 'Agendar turno'`, `Call 'Consultar mis turnos'`,
  `Call 'Cancelar turno'`, `Call 'Consultar disponibilidad'`,
  `Call 'Reagendar turno'`, `Call 'Derivar a dentista'`,
  `Call 'Guardar nombre completo'` → conexión `ai_tool` extra hacia
  "AI Agent (reintento)".
- `OpenAI Chat Model` → conexión `ai_languageModel` extra hacia
  "AI Agent (reintento)".

**Conecta a (salida `main`):** "Verificar grounding" (mismo nodo que recibe
la salida del "AI Agent" original — así el chequeo corre de nuevo sobre la
respuesta del reintento).

### Nodo: Armar mensaje de fallback (`n8n-nodes-base.code`, v2)

**Código:**
```js
const mensajesNeutros = [
  'Dejame confirmarte ese dato bien antes de decirte algo — ya lo reviso y te aviso.',
  'Che, necesito chequear eso con calma antes de confirmarte — en un rato te escribo.',
  'Prefiero confirmarte ese dato bien antes de decirte algo en firme, dejame revisarlo.',
];
const elegido = mensajesNeutros[Math.floor(Math.random() * mensajesNeutros.length)];

return [{ json: { output: elegido, motivoInterno: $json.motivo } }];
```

**Conecta a:** "Filtrar cierre" (misma conexión nueva que la salida `true`
del "If: ¿grounded?" — "Filtrar cierre" pasa a tener dos entradas) **y**
"Avisar a dentista (verificación)" (en paralelo).

### Nodo: Avisar a dentista (verificación) (`n8n-nodes-base.executeWorkflow`, v1.3)

Llama al workflow existente **"Derivar a dentista"**
(`z976901fyjbuhaBy`) — el mismo que ya usa el AI Agent como tool, acá
invocado directo como paso fijo del flujo (no como tool de IA).

**Parámetros (Workflow Inputs → defineBelow):**
| Campo | Valor |
|---|---|
| `account_id` | `={{ $('Edit Fields').item.json.accountId }}` |
| `conversation_id` | `={{ $('Edit Fields').item.json.conversationId }}` |
| `motivo` | `={{ 'Respuesta del agente sin respaldo de herramienta (verificado por código, tras reintento): ' + ($json.motivoInterno \|\| 'motivo no especificado') }}` |

**Conecta a:** nada después (nodo terminal, solo etiqueta la conversación).

## Rewiring de nodos existentes

- **"AI Agent"**: su conexión de salida `main` cambia de "Filtrar cierre" a
  "Verificar grounding".
- **"Filtrar cierre"**: pasa a tener dos entradas — la que ya tenía
  (ahora desde "If: ¿grounded?" salida `true`) y una nueva desde "Armar
  mensaje de fallback". Sin cambios en su condición ni en sus salidas.

## Próximos pasos
1. Dueño sube el texto actualizado de `prompt-cerebro.md` (v21) al campo
   System Message del nodo AI Agent en n8n y prueba en Testing los 4
   escenarios de `Archivo/cerebro del agente/planes/2026-08-16.md` sección
   Verificación, más el escenario de hora puntual pedida en un mensaje
   posterior a la consulta de disponibilidad (síntoma de v20).
2. Probar puntualmente el escenario nuevo: confirmar un turno con "sí" y
   verificar que el agente SIEMPRE llame a "Agendar turno" antes de decir
   que quedó reservado, incluso cuando ya consultó disponibilidad varios
   mensajes antes en la misma conversación.
3. Probar en producción con el modelo ya cambiado a `gpt-4.1-mini`:
   simular o esperar un fallo real de sincronización con Calendar y
   confirmar si el agente ahora sí respeta el resultado de la herramienta
   (síntoma original de este plan).
4. Construir en n8n (modo profesor) los 7 nodos nuevos y el rewiring de la
   sección "Nodos, parámetros y conexiones" de arriba, para el cuarto
   síntoma.
5. Probar en Testing puntualmente el caso real que disparó esto: pedir un
   horario nuevo con un dentista inmediatamente después de agendar otro
   ese mismo día (el caso de la ejecución `4717`), y confirmar que ahora
   (a) si el reintento corrige solo, el paciente recibe la respuesta
   correcta sin enterarse de que hubo un error, y (b) si falla dos veces,
   recibe el mensaje neutro y la conversación queda etiquetada
   `necesita-dentista`.
6. Verificar en n8n que los nodos que se ejecutan más de una vez en la
   misma corrida (loop "Verificar grounding" ← "AI Agent"/"AI Agent
   (reintento)") se comportan como se espera: que `$('Call \'X\'').all()`
   y `$('Preparar reintento').all()` referencian la ejecución más reciente
   de ese nodo dentro de la misma corrida, no una mezcla de ambas pasadas.
   Si el motor de n8n arma esto distinto a lo esperado, ajustar la lógica
   de "Verificar grounding" en consecuencia.
7. Si algún síntoma persiste pese a este fix y al cambio de modelo, retomar
   acá para decidir el siguiente ajuste.
8. Si todos los síntomas quedan resueltos tras probar, registrar el
   resultado acá y evaluar si corresponde archivar este plan.
