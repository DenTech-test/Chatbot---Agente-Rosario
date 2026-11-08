# Portugués para el socio: el idioma lo decide quién escribe (antes: switch ES ⇄ PT-BR)

> **Estado (2026-11-07):** replanteado con Dueño (decisión 11). El switch global
> salió: el bot contesta en portugués solo a los números del socio y en español
> a todos los demás, con el mismo flujo. **No hay nada construido.** Escalón 2b
> ✅ (07/11, Codex + revisión de Claude): resultado en `### Resultado del 2b`;
> decisión 12 elegida (columna `clientes.idioma`) y decisión 16 de Dueño (los 8
> avisos directos activos también en pt-BR). **Próximo paso:** escalón 3 (Codex
> escribe los bloques; conviene tener antes las respuestas del socio).
> El nombre del archivo quedó de la versión anterior para no romper referencias.
>
> **Prioridad (Dueño, 07/11): importante, pero son PRUEBAS.** No traba la salida
> a producción ni va antes que ella. Se hace ahora para dejarlo probado y
> sacárselo de encima: después de la salida, Brasil es el mismo sistema con
> cambios dentro de n8n, que no afectan a producción.
>
> ⚠️ **Alerta pendiente:** obra social se pone como *convênio* en portugués, sin
> confirmar que exista lo mismo en Brasil (decisión 14). Lo confirma el socio
> (pregunta 1 de `## Preguntas para el socio`).

## Contexto

Dueño quiere empezar a vender el sistema en Brasil. El socio, que vive allá y
habla portugués, va a probar el bot en portugués. Dueño revisa lo técnico.

Esto es **solo para la prueba**. Si sale bien, el sistema de Brasil va a ser una
**instalación aparte, solo en portugués** (un n8n + un Supabase por clínica,
decisión 1 de `pase-a-produccion.md`). No hace falta un bot que cambie de idioma
y vuelva.

Mientras tanto, la misma instancia sigue con la clínica de {{CIUDAD}}. Por eso
el portugués va **por persona**: si escribe el socio, contesta en portugués; si
escribe cualquier otro, todo queda exactamente como hoy.

Alcance: el idioma en que habla el bot con el socio, como paciente y como
dentista. Quedan fuera los datos reales de una clínica brasileña, el número de
WhatsApp de Brasil y la infraestructura nueva: son la instalación de Brasil, no
esta prueba.

### Qué ya existía y en qué estado está

Existe `Mapa de proyecto/planes/cambiar-idioma-a-portugues.md` (2026-08-24,
~400 líneas): una investigación para clonar el sistema entero. Sigue sirviendo
en tres puntos:

- Las **preguntas para el socio** (sobre todo quién aporta frases reales y la
  decisión "vos" → "você").
- La advertencia de que **el afinado de grounding hay que volver a correrlo**
  en portugués: no se hereda del español.
- El punto de que el **tono regional necesita un hablante nativo**.

Lo que dice de WhatsApp (Evolution API vs. API oficial) quedó viejo: desde el
2026-09-26 la decisión es un integrador oficial (`integrador-whatsapp.md`). El
proveedor de Brasil se define recién con la instalación de Brasil.

Correcciones sobre ese doc y sobre la versión anterior de este plan:

| # | Decía | Realidad hoy |
|---|---|---|
| 1 | Clon completo en instancia nueva / switch global | **Idioma por número** en la instancia única (decisión 11). La instancia de Brasil viene después, aparte |
| 2 | 3 prompts | Son **4** (Cerebro, Asesor, Stock, Renegociación) |
| 3 | 9 workflows | Hoy hay **~26 activos**, y desde septiembre se sumaron recordatorios, recuperar pacientes y avisos de cambios de turno |
| 4 | Modelo `gpt-4.1-mini` / `gpt-5.6-terra` | Cerebro en prueba con **`gpt-6-luna`** desde el 27/10 (Terra de respaldo); Asesor y Stock en Terra |
| 5 | `HORARIO_ATENCION` hardcodeado | Resuelto (18/10): sale de `horarios_atencion`, por dentista |
| 6 | — | **El Cerebro tiene DOS nodos AI Agent** (`AI Agent` y `AI Agent(reintento)`) con el prompt duplicado. **2b:** siguen los dos, pero el del reintento tiene un prompt **viejo** (horario fijo, sin pipelines 0, 9, 10 y 11) y **nunca corre** (ver fila 7) |
| 7 | — | **`Verificar grounding`** (Code, Cerebro) usa regex en español. **2b:** `AI Agent` va directo a `Filtrar cierre`; el circuito grounding → reintento → fallback está conectado entre sí pero aislado: no se llega desde el agente principal. Queda fuera del portugués |
| 8 | — | **`Armar mensaje de fallback`** (Code, Cerebro) tiene 3 mensajes fijos en español |
| 9 | — | **El Asesor no calcula su `contextoTemporal`**: lo recibe del Cerebro. Cerebro y Renegociación lo calculan cada uno |
| 10 | `prompt-renegociacion-turno.md` sin cuerpo | **Ya tiene el cuerpo** (v13, 18/10). Falta confirmar en el 2b que es igual a n8n |
| 11 | — | **`Sanitizar formato`** (Cerebro y Renegociación) relaja tildes y borra `¿`/`¡`. **2b:** el mapa es por palabra española (`qué → que`, `acá → aca`) y **no** toca `quê` ni `você`. Igual se condiciona por idioma, para no aplicar reglas del español a un texto en portugués |
| 12 | — | `flows/` está vacía; varios workflows no tienen export. La lectura va contra n8n en vivo |
| 13 | Cerebro "sin tocar desde el 10/09" | Cerebro en **v44** (06/11), con **obra social** (concepto argentino; en Brasil, *convênio*) |
| 14 | "Claude no escribe en n8n" | Desde el 02/10 escribe por `n8n-nativo`, sobre el borrador, y publica con OK de Dueño. En Supabase, solo con `scripts/db.py` |

## Decisiones (con el porqué)

**1. Capa de idioma, no traducción completa.** La lógica (Regla dura,
Seguridad, pipelines, Límites) queda en español; se traduce solo lo que el
modelo **copia**: tono, ejemplos de frases, tabla de fechas y nombres de
tratamientos e insumos. *Por qué*: los modelos siguen instrucciones en un idioma
y responden en otro sin problema, pero imitan literalmente los ejemplos. Así no
se duplica el mantenimiento de los pipelines.

**2. ~~La perilla es una constante en el Code node de cada agente.~~**
Reemplazada por la decisión 11.

**3. ~~Los nombres de tratamientos se traducen en la base.~~** Reemplazada por
la decisión 11: las tablas `tratamientos` e `insumos` son compartidas con la
clínica argentina y no se pueden cambiar para una sola persona. Los nombres en
portugués van en los bloques de texto del agente (lista más abajo) y, si falta
alguno, el modelo lo traduce (decisión 9).

**4. ~~Entran los tres agentes.~~** Reemplazada por la decisión 6: entran los 4.

**5. El camino en español queda bit a bit igual a hoy.** Para cualquier número
que no sea del socio, las variables devuelven exactamente el texto actual.
*Por qué*: la instancia es la de la clínica de {{CIUDAD}}; el español no puede
tener ni un carácter distinto.

**6. Stock entra, pero solo la conversación.** El agente Stock
(`p3z8kXAtFMURi26C`) recibe su bloque en portugués (tono y ejemplos). Los
mensajes automáticos (`Enviar cierre de día`, `Enviar recuento`, pregunta por
turno terminado, `Generar listas de compra`) y la planilla quedan en español y
**apagados** durante la prueba. Los nombres de `insumos` ya **no** se cambian en
la base (decisión 11). *Por qué*: stock es lo que se mostró a los dentistas y
conviene que el socio pueda mostrarlo.

**7. La clínica sigue siendo {{NOMBRE_CLINICA}}, {{CIUDAD}}, pero habla
portugués con el socio.** No cambian ni la zona horaria ni la ciudad: solo el
idioma de los textos y el formato de fechas (`Intl` con `'pt-BR'` →
"quinta-feira"). En los bloques pt-BR el nombre queda "Consultórios
Odontológicos {{NOMBRE_CLINICA}}".

**8. ~~Una perilla por punto de entrada.~~** Reemplazada por la decisión 11. Lo
que sigue valiendo: el idioma se decide en el **Cerebro** (`Preparar entrada`) y
baja como input `idioma` al **Asesor** y desde ahí a **Stock**; **Renegociación**
lo decide por su cuenta, porque también la dispara `Detectar turnos afectados`
sin pasar por el Cerebro. Cada agente tiene sus propios bloques (el tono formal
del Asesor y de Stock no es el informal del Cerebro).

**9. No se tocan los mensajes que devuelven las herramientas.** El bloque
`salida` en pt-BR agrega: *"Os resultados das ferramentas chegam em espanhol:
traduza-os, nunca os copie."* Vale también para los nombres de tratamientos e
insumos que vengan de la base y para `unidad_consumo` (`par`, `unidad`, `ml`,
`uso`, `envase`). *Por qué*: editar los mensajes de cada herramienta son unos 10
workflows más. **Solo si** en las pruebas se cuela español en un caso concreto,
se toca ese workflow puntual, y siempre condicionado por idioma.

**10. Pruebas con dos personas y los dos roles.** (Dueño) Dueño revisa que todo
**funcione** (ejecuciones, errores, que las acciones se hagan de verdad). El
socio revisa que el **portugués** suene natural. Los dos prueban como paciente y
como dentista.
- El rol está atado a `clientes.numero`. Para que el socio sea dentista se le **presta el puesto** de Dentista A (`id = 9`, consultorio 1, con stock y Google Calendar): se guarda su `numero` original y después `UPDATE clientes SET numero = '<número del socio>' WHERE id = 9`. Para volver, se restaura. Lo corre Claude con `db.py` y OK de Dueño. Como el número sigue siendo el del socio, el idioma sigue en portugués también como dentista.
- En cada cambio de rol se **borra la memoria de chat de ese número** (`n8n_chat_histories` y `mensajes_historial`), para que un agente no herede la charla del otro. La query exacta se escribe en el escalón 5, después de verificar el formato de `session_id`. `n8n_chat_histories` se borra con el workflow `Limpieza manual - n8n_chat_histories` (el SQL Editor y `db.py` no pueden).
- Las correcciones del socio solo tocan los bloques `pt-BR`.

### Decisiones nuevas (2026-11-07, Dueño)

**11. El idioma lo decide quién escribe, con el mismo flujo.** Si escribe un
número del socio → `pt-BR`; cualquier otro → `es-AR`. La recepción, las
herramientas, la lógica y la base son las mismas; lo único que cambia son los
bloques de texto que el agente copia al contestar.
*Por qué por número y no un switch global*: es solo para la prueba. Con el
switch, mientras se probaba, cualquiera de la clínica de acá recibía portugués,
y había que acordarse de volver. Con el número, la clínica argentina no se
entera y el socio prueba cuando quiere. De paso se cae el problema de las dos
perillas que tenían que coincidir: si el socio, como dentista, bloquea un día,
los pacientes argentinos reciben la renegociación en español y él maneja su
agenda en portugués, sin tocar nada.
*Por qué no copias de los flujos* (lo otro que se evaluó): el Cerebro tiene
~600 líneas de prompt, duplicadas en dos nodos, y se sigue cambiando. Con un
Cerebro, Asesor, Stock y Renegociación en portugués al lado de los originales,
cada arreglo en español habría que copiarlo a mano; si no, el socio prueba un
bot viejo y reporta fallas ya resueltas.
*Para Brasil*: los bloques pt-BR que se escriban y corrija el socio se reusan
tal cual en la instalación de Brasil, con el idioma fijo en `pt-BR` para todos.
Con varias clínicas, el mismo dato pasa a ser una columna (p. ej.
`consultorios.idioma`), sin rehacer nada.

**12. Cómo se reconoce al socio: se decide en el 2b (técnico, lo decide
Claude).** Opciones: una lista de números en `Preparar entrada` (y en
Renegociación), una regla por prefijo (`+55` → portugués) o una columna en
`clientes`. Criterio: el que no sume una consulta a la base en el camino de cada
mensaje y no obligue a mantener la misma lista en dos lugares sin aviso. Si
queda en dos lugares, cada uno lleva una Sticky Note que nombra al otro. En
Renegociación, el idioma es **el del paciente que se renegocia** (su número),
no el del dentista que bloqueó.
**Elegida (Claude, 07/11, con los datos del 2b): una columna `clientes.idioma`**
(texto, `'es-AR'` por defecto, `'pt-BR'` solo en las filas del socio).
*Por qué*: el 2b encontró que el idioma no lo necesitan solo Cerebro y
Renegociación: hay ~18 workflows que mandan mensajes directos sin pasar por un
agente, y todos sacan el número del destinatario de `clientes`. Con la columna,
cada uno suma `idioma` a una consulta que ya hace; con una lista de números
habría que copiarla en cada uno. En el Cerebro se agrega a `Buscar cliente por
telefono` (y al `RETURNING` de `Crear cliente nuevo`): ninguna consulta nueva.
Renegociación la recibe como input desde sus dos llamadores (el Cerebro ya la
tiene; `Detectar turnos afectados` ya hace `JOIN clientes`), así que tampoco
suma una consulta. El prefijo `+55` se descartó: agarraría cualquier número de
Brasil, no solo al socio. Sirve tal cual para Brasil (`DEFAULT 'pt-BR'` en esa
instalación) y para varias clínicas.
*Costo*: es un cambio en la base (migración aditiva, con OK de Dueño, en el
escalón 4). Al prestarle al socio el puesto de Dentista A (decisión 10), la
fila 9 también pasa a `'pt-BR'`, y se restaura junto con el número.

**13. El portugués se carga en n8n recién después de la prueba general.** El
handoff dice que hasta la prueba general nadie edita el prompt del Cerebro ni
el del Asesor. El 2b y el escalón 3 no tocan n8n, así que pueden ir antes; el
escalón 4 espera, salvo OK explícito de Dueño.

**14. Obra social → *convênio*, con alerta. ⚠️** (Dueño, 07/11) En los bloques
pt-BR el término es *convênio*; la lógica queda igual. *Por qué con alerta*:
Dueño no sabe si en Brasil existe lo mismo que la obra social argentina, ni si
"convênio" es la palabra que usa el paciente. Lo confirma el socio (pregunta 1).
Si la respuesta cambia algo, se toca solo el bloque pt-BR.

**15. Codex hace todo lo que sea construcción y lectura larga.** (Dueño, 07/11)
*Por qué*: ahorrar el uso de Claude, que Dueño también usa en otros proyectos.
Reparto:
- **Codex**: el 2b (lee n8n por `n8n-nativo` y Supabase en solo lectura, y entrega la tabla), el escalón 3 (escribe los Code nodes con los bloques pt-BR), el 4 (carga en el borrador) y el 6 (documenta).
- **Claude**: arma cada encargo (`encargos.md` de la skill `ciclo`), revisa lo que entrega Codex chequeando que cite datos reales de n8n, decide la regla de la decisión 12, prueba con `probar.py` y pide los OK a Dueño.
- Codex sobre n8n, **de a uno** (dos a la vez dan error 429).

**16. Los 8 avisos directos activos también van en pt-BR.** (Dueño, 07/11)
El 2b encontró 8 workflows activos que mandan texto fijo en español sin pasar
por un agente (tabla en `### Resultado del 2b`). Cada uno suma `idioma` a la
consulta que ya hace a `clientes` (decisión 12) y arma el texto en los dos
idiomas; con `es-AR`, el texto queda igual al de hoy (decisión 5). Los apagados
quedan para la instalación de Brasil. *Por qué*: el socio no ve nada en español,
y esos textos se reusan tal cual en Brasil. Se descartaron "ninguno" (queda feo
para mostrar y en Brasil hay que hacerlos igual) y "solo los de la prueba".
Entran en los escalones 3 (Codex escribe los textos) y 4 (se cargan).

## Diseño

Cada agente tiene un Code node con los bloques de texto de los dos idiomas. Solo
el Cerebro y Renegociación deciden el idioma; el Asesor y Stock lo reciben por
el trigger.

```js
// Cerebro → Preparar entrada (Renegociación → Contexto temporal, con el número del paciente)
const idioma = esDelSocio(numero) ? 'pt-BR' : 'es-AR';   // regla exacta: decisión 12

const I18N = {
  'es-AR': {
    locale: 'es-AR',
    salida: '',                    // vacío: el prompt ya está en español
    tono: `…texto actual, sin tocar…`,
    fechas: `…tabla actual, sin tocar…`,
    ejemplos: `…texto actual, sin tocar…`,
    tratamientos: `…tabla actual, sin tocar…`,
  },
  'pt-BR': {
    locale: 'pt-BR',
    salida: 'Responda SEMPRE em português do Brasil… (decisión 9)',
    tono: `…`, fechas: `…`, ejemplos: `…`, tratamientos: `…`,
  },
};
const L = I18N[idioma];
```

`tz` y ciudad no van en los bloques: quedan los valores de hoy (decisión 7).
En el `systemMessage` (ya es expresión, arranca con `=`), las secciones que
dependen del idioma se reemplazan por la variable. El resto no se toca.

### Dónde va cada cosa

Corregida en el 2b (07/11), con los nombres de nodo reales. La de los avisos
directos depende de la decisión 16.

| Workflow | ID | Nodo | Qué se hace |
|---|---|---|---|
| Base | — | `clientes` | Columna `idioma` (decisión 12), migración aditiva con OK de Dueño |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Buscar cliente por telefono`, `Crear cliente nuevo` | Sumar `idioma` al `SELECT` y al `RETURNING` |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Preparar entrada` | Tomar `idioma` del cliente; bloques y `contextoTemporal` con el locale del idioma (zona y ciudad iguales) |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `AI Agent` | Variabilizar `Identidad y rol`, `Datos de la clínica`, `Tablas de referencia`, fechas (resolución y verificación), `Tono`, `Ejemplos de estilo`, frases copiables de los pipelines (precios, cierre, 11) y obra social → *convênio* |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `AI Agent(reintento)`, `Verificar grounding`, `Preparar reintento`, `Armar mensaje de fallback` | **No se tocan**: el circuito no se alcanza desde `AI Agent` (filas 6 y 7 de la tabla de correcciones) |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Edit Fields`, `Armar nota de seguimiento`, `Armar contexto de turno` | Notas internas: siguen en español (decisión 1); que el prompt pt-BR no las copie |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Call 'Asesor dentista'`, `Call 'Renegociación de turno'` | Pasar `idioma` |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Sanitizar formato` | Reglas del español solo con `es-AR`; las de Markdown, siempre |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | `When Executed by Another Workflow` | Input `idioma` (llega del llamador; sin consulta nueva) |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | `Contexto temporal`, `AI Agent` | Bloques y fecha por idioma; `Identidad y rol`, `Tono`, frases de `Reglas`, fechas, presentación del horario |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | `Sanitizar formato` | Igual que en el Cerebro |
| Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | `Turnos afectados`, `Call 'Renegociación de turno'` | Sumar `c.idioma` al `SELECT` y pasarlo. La semilla `[SISTEMA]` sigue en español (es interna), pero lleva la fecha con `'es-AR'`: el prompt pt-BR dice que la traduzca |
| Asesor dentista | `ATCmt3cnHKezcwZw` | `When Executed by Another Workflow`, `Edit Fields`, `Preparar Asesor` | Input `idioma` y que siga hasta el agente (`Preparar Asesor` ya existe) |
| Asesor dentista | `ATCmt3cnHKezcwZw` | `AI Agent` | `Identidad y rol`, `Tablas de referencia`, fechas, `Tono` (formal con "vos" → "você"), ejemplos de los pipelines |
| Asesor dentista | `ATCmt3cnHKezcwZw` | `Mensaje fijo`, `Mensaje fijo1` | "No te entendí bien…" por idioma |
| Asesor dentista | `ATCmt3cnHKezcwZw` | `Call 'Stock'`, `Call 'Stock'2` | Pasar `idioma` en **las dos** |
| Asesor dentista | `ATCmt3cnHKezcwZw` | `Clasificador` | Sin cambios; probarlo con mensajes en portugués |
| Stock | `p3z8kXAtFMURi26C` | `When Executed by Another Workflow` + Code nuevo + `AI Agent` | Input `idioma`; bloques propios: `Identidad y rol`, `Tono`, ejemplos de los pipelines, estados ("Comprar ya", "lleno"…). Conservar `DERIVAR_ASESOR` y `NO_RESPONDER` |
| Recepción anterior | `v0AU0ExcDt4flZK9` | `OpenAI` (transcribe) | Hoy sin idioma fijo. Probar así; si falla, `options.language` = `pt` solo para el socio (sumar `idioma` a `Buscar rol`) |
| Avisos directos (los 8 activos) | ver `### Resultado del 2b` | la consulta a `clientes` + el nodo "Armar…"/"Preparar mensaje…" | Sumar `idioma` a la consulta y el texto en los dos idiomas (decisión 16). Los nombres exactos de nodo están en el archivo de proceso |

### Nombres en portugués (para los bloques, no para la base)

Tratamientos: Limpezas · Restaurações · Clareamentos · Extrações · Extrações de
siso · Coroas e incrustações · Próteses · Tratamentos de canal · Placas de
bruxismo.

Insumos (consultorio 1; releídos en el 2b, 07/11: los mismos 8, más dos de
`[PRUEBA]` que no se traducen): Luvas de nitrilo · Máscaras ·
Campos descartáveis · Sugadores · Anestesia (tubete) · Agulhas odontológicas ·
Gel clareador · Hipoclorito de sódio.

## Escalones

| # | Qué es | Estado |
|---|---|---|
| 1 | Recuperar el prompt de Renegociación | ✅ |
| 2 | Auditoría de textos que quedan en español | ✅ (20/09) |
| 2b | Releer todo lo que cambió desde septiembre | ✅ (07/11) |
| 3 | Codex escribe los bloques pt-BR (4 agentes + 8 avisos directos). No toca n8n | ⬜ **sigue**; espera las respuestas del socio |
| 4 | Cargar en n8n sin el número del socio (español igual) + columna `clientes.idioma` | ⬜ espera la prueba general |
| 5 | Activar el número del socio y probar por WhatsApp (Dueño y el socio) | ⬜ |
| 6 | Documentar | ⬜ |

Se encadenan: cada uno deja el sistema en un estado probable y el siguiente
depende del anterior. Tamaño **L** (4 agentes): sigue el ciclo de trabajo
(skill `ciclo`).

**1 — Recuperar el prompt de Renegociación. ✅ en los hechos.**
`prompt-renegociacion-turno.md` ya tiene el cuerpo entero (v13, 18/10). Falta
solo comparar contra n8n, dentro del 2b.

**2 — Auditoría de textos que quedan en español. ✅ CERRADA (2026-09-20).**
Hecha sobre los archivos del repo **más los 6 workflows sin export, leídos vía
MCP contra n8n en vivo**:

| Workflow | Resultado |
|---|---|
| `Consultar agenda propia` `OiYh8KSPIoyxcnIX` | `Intl.DateTimeFormat('es-AR', {weekday:'long'})` → `dia_semana`. Mensaje propio: `'El dentista no tiene turnos confirmados a futuro.'` |
| `Consultar bloqueos propios` `939oGHOgnuYil45K` | Mensaje propio: `'El dentista no tiene bloqueos activos a futuro.'` |
| `Bloquear horario` `pysarHA4RAN2DVit` | `summary: "Bloqueado - <motivo>"` en Google Calendar. **Offset `-03:00` hardcodeado** |
| `Sincronizar turno con Calendar` `EiYAShjmkhLNSSpj` | **Offset `-03:00` hardcodeado en 4 lugares**. El `summary` sale de la base |
| `Buscar paciente por nombre` `Tg36zktXWXiLjkjT` | Limpio |
| `Guardar nombre completo` `2aHYnB21hGXWIoKQ` | Limpio |

**Sobre el `-03:00`**: no afecta esta prueba (la clínica sigue en {{CIUDAD}}).
Es deuda para la instalación de Brasil si la clínica está fuera de UTC-3.

**2b — Releer los 4 agentes. ✅ (07/11): resultado abajo, en `### Resultado del 2b`; la entrega completa de Codex está en `idioma-portugues-switch-proceso.md`, al final.**
**Codex** (decisión 15), con `n8n-nativo` y Supabase **en solo lectura**; Claude
arma el encargo y revisa la entrega. Todo cambió desde septiembre, así que se
relee todo lo que el portugués toca:
- **Prompts**: comparar el `systemMessage` real con su copia del repo (Cerebro v44, Asesor, Stock, Renegociación v13). Marcar las secciones que dependen del idioma: tono, ejemplos, fechas, tratamientos y lo nuevo (obra social, nombre del asistente, horario por dentista).
- **Nodos que arman texto o fechas**: Cerebro (`Preparar entrada`, `Sanitizar formato`, `Armar mensaje de fallback`, `Preparar reintento`, `Edit Fields`) y Renegociación (`Contexto temporal`, `Sanitizar formato`). Confirmar si siguen los dos AI Agent del Cerebro y si `Verificar grounding` sigue desconectado.
- **Triggers y llamadas**: trigger del Asesor y de Stock (por dónde entra `idioma`), `Call 'Asesor dentista'`, `Call 'Stock'`.
- **Para la decisión 12**: dónde está disponible el número del que escribe en `Preparar entrada`, y el del paciente en Renegociación. Si el nodo de Whisper acepta el idioma como expresión.
- **Flujos nuevos que escriben solos** (recordatorios, recuperar pacientes, avisos de cambios de turno): qué texto en español mandan y si le llegarían al socio. Hoy están apagados.
- **Base**: releer `tratamientos` e `insumos` (filas nuevas) y cómo quedó la obra social.
- **Entregable**: tabla "qué cambió desde el 20/09 y qué implica para el portugués" en este plan, la regla elegida en la decisión 12 y la tabla "Dónde va cada cosa" corregida.

### Resultado del 2b

Leyó Codex (`n8n-nativo`, solo lectura). Claude confirmó por MCP las
conexiones del Cerebro y la base. `updatedAt` leídos: Cerebro
`2026-11-01T18:34:04.617Z`, Renegociación `2026-10-18T19:24:55.129Z`, Asesor
`2026-10-27T00:00:21.354Z`, Stock `2026-11-03T23:16:12.001Z`, Recepción anterior
`2026-10-25T22:55:51.680Z`, Detectar turnos afectados `2026-10-31T23:49:54.595Z`.

**Prompts.** Los borradores de los 4 agentes coinciden con el repo (Cerebro v44,
Asesor v31, Stock v18, Renegociación v13). Cerebro y Asesor **publicados** son
los del 18/10: v44 y v31 esperan la prueba general (ya se sabía). El bloque pt-BR
se escribe sobre los borradores. Secciones por idioma y líneas del repo, en el
archivo de proceso, sección D.

**Qué cambió desde el 20/09 y qué implica para el portugués:**

| # | Qué | Dónde | Implica |
|---|---|---|---|
| 1 | El reintento tiene un prompt viejo y no se alcanza | Cerebro / `AI Agent(reintento)` y circuito de grounding | Fuera del portugués. Hallazgo aparte: código muerto con un prompt desfasado |
| 2 | Nombre del asistente en los 4 | `Identidad y rol` | Conservar `{{NOMBRE_ASISTENTE}}` y adaptar la frase |
| 3 | Horario por dentista desde la base | Cerebro, Asesor, Renegociación | Llega en español; la salida pt-BR lo traduce (decisión 9) |
| 4 | Obra social, seguimiento y asignación por notas variables | Cerebro / `Edit Fields`, `Armar contexto de turno`, `Armar nota de seguimiento` | Notas internas en español; *convênio* en el bloque pt-BR |
| 5 | Pipeline 11 (permiso y seguimiento) | Cerebro / prompt | Frases copiables a pasar a pt-BR |
| 6 | Pipelines 11-12 del Asesor (no escribirle, demora) | Asesor / prompt (solo borrador) | Ejemplos a pasar a pt-BR |
| 7 | Dos llamadas a Stock | Asesor / `Call 'Stock'`, `Call 'Stock'2` | `idioma` por las dos |
| 8 | Respuestas fijas fuera del prompt | Asesor / `Mensaje fijo`, `Mensaje fijo1` | Por idioma |
| 9 | Stock v18 (compra, recuento, estados) | Stock / prompt | Sin tabla de insumos ni de fechas: se traducen ejemplos y estados |
| 10 | La semilla de Renegociación cambió | Detectar turnos afectados | Ya no dice "Se bloqueó tu turno…"; trae fecha con `'es-AR'` |
| 11 | **~18 workflows mandan mensajes directos** sin pasar por un agente | ver abajo | La decisión 9 no los cubre: decisión 16 |
| 12 | `Sanitizar formato` no rompe `quê`/`você` | Cerebro y Renegociación | Se corrigió la fila 11 de la tabla de correcciones |

**Avisos directos que hoy están activos** (los apagados se ven en el archivo
de proceso). Todos toman el número de `clientes`, así que le llegarían al socio
si le toca:

| Le llegaría como | Workflow | Ejemplo del texto |
|---|---|---|
| Paciente | `Agendar turno (dentista)`, `Cancelar turno (dentista)`, `Reagendar turno (dentista)` | "\<dentista> te agendó un turno para el…" |
| Paciente | `Vencer renegociaciones` | "no llegamos a coordinar un nuevo horario…" |
| Dentista | `Avisar cambio al dentista` | "\<paciente> sacó turno con vos…" |
| Dentista | `Avisar derivación a dentista` | "Hola \<dentista>, \<paciente>… escribió al bot algo que tiene que ver un dentista…" |
| Dentista | `Avisar críticos`, `Registrar compra` | "Te aviso que se está por terminar…" |

Los apagados (recordatorios, recuperar pacientes, demora, cierre de día,
recuento, lista de compra, pregunta por turno terminado) siguen apagados
durante la prueba (decisión 6).

**Base (Claude, 07/11):** los 9 tratamientos y los 8 insumos del consultorio 1
son los mismos del 23/09. Obra social: `clientes.obra_social`,
`obra_social_numero`, `obra_social_confirmada_at`, `turnos.obra_social`,
`turnos.obra_social_numero` y `tratamientos.pide_obra_social`. Todavía no hay
ninguna columna de idioma.

**Transcripción:** el nodo `OpenAI` (audio, transcribe) no tiene idioma
fijado. Acepta `options.language` como expresión, con el código `pt` y no
`pt-BR`. No se probó en la instancia.

**Para otros planes (no es del portugués):**
- En el **borrador** del Cerebro, `Call 'Guardar obra social'` no está
  conectado a ningún agente (Claude, 07/11, por la estructura). Puede ser a
  propósito, porque `pide` está apagado. Confirmarlo en `obra-social.md` antes
  de la prueba general.
- El circuito de grounding con el reintento viejo es código que no corre:
  anotarlo en `hallazgos-documentacion.md`.

**3 — Escribir los bloques PT-BR.** Los escribe **Codex** (decisión 15); Claude
revisa. Se puede arrancar sin las respuestas del socio y ajustar después, pero
conviene tenerlas antes (sobre todo las preguntas 2 a 6). Tono, ejemplos, tabla de fechas, nombres de
tratamientos e insumos, mensajes de fallback, para los 4 agentes. El `salida`
lleva la instrucción de la decisión 9. La tabla de fechas **no se traduce
palabra por palabra**: "el jueves que viene", "este finde", "pasado mañana" se
rehacen con modismos brasileños ("quinta que vem", "fim de semana", "depois de
amanhã"). Asesor y Stock formales, Cerebro informal. Se entregan dentro del Code
node completo de cada agente. No toca n8n. Opcional: pasarle los textos al
socio antes del escalón 5.

**4 — Cargar en n8n sin números del socio.** Con la lista o la regla vacía, el
bot no debe cambiar en nada para nadie: valida el cableado sin arriesgar el
español. Por el ciclo (L): Codex construye en el borrador por `n8n-nativo`,
otro valida, se prueba con `scripts/probar.py` y se publica con OK de Dueño.
Orden sugerido: Cerebro (con el input `idioma` hacia el Asesor), Asesor, Stock,
Renegociación. **Espera a la prueba general** (decisión 13).

**5 — Activar el número del socio y probar.** Sumar su número a la regla,
préstamo del puesto de dentista (decisión 10) y probar por WhatsApp real, Dueño
y el socio.

**6 — Documentar.** Notas de nodo, `index`, `node-list`, y en este plan cómo
activar o sacar un número y cómo se reusan los bloques en la instalación de
Brasil.

## Cómo se ve cuando está terminado

- El socio escribe en portugués y el bot le contesta en portugués brasileño, como Consultórios Odontológicos {{NOMBRE_CLINICA}} ({{CIUDAD}}). Agenda, cancela y reagenda igual que hoy, con fechas como "quinta-feira, 26 de setembro às 10h" y tratamientos como "Limpeza".
- Al mismo tiempo, cualquier otro número recibe exactamente las mismas respuestas en español que hoy.
- Como dentista, el socio maneja su agenda (Asesor) y su stock (Stock) en portugués, con insumos como "Luvas de nitrilo".
- Un audio del socio en portugués se transcribe bien.
- Si el socio, como dentista, bloquea un día, los pacientes argentinos reciben la renegociación en español.
- Para apagarlo: sacar el número del socio de la regla y devolverle el número a Dentista A.

## Verificación

En el escalón 4 (sin números del socio), con `probar.py`:

- Agendar, cancelar y reagendar de punta a punta, y comparar las respuestas con las de hoy.
- Una fecha ambigua ("el jueves que viene", "el 26") y una contradictoria ("el jueves 26" cuando el 26 no es jueves): tiene que repreguntar.
- Cierre de conversación: `NO_RESPONDER` sigue filtrando.
- Un mensaje como dentista (contexto heredado al Asesor), una consulta de stock y un ajuste.

En el escalón 5 (socio activo), la misma batería, hecha por **Dueño** (revisa
que funcione) y el **socio** (revisa el portugués), cada uno como paciente y
como dentista. Claude revisa `n8n_executions` después de cada tanda. Además:

- Que **no se cuele español** en ninguna respuesta al socio, sobre todo en las frases de los ejemplos y en los resultados de herramientas ("ese horario ya no está disponible", el `mensaje` de Ajustar stock). Si se cuela, se anota el workflow y se toca solo ese (decisión 9).
- En el mismo rato, un contacto de prueba en español recibe todo en español.
- Un audio en portugués, para Whisper.
- Stock en portugués: consultar, ajustar ("usei 2 tubetes"), contar ("luvas 300") y agregar un insumo.
- Renegociación: con el socio como paciente, el mensaje que **inicia** el bot sale en portugués; con el socio como dentista que bloquea, los pacientes de prueba en español la reciben en español.
- Al cambiar de rol, el agente nuevo no arrastra la charla anterior.

## Rollback

- **Apagar la prueba**: sacar el número del socio de la regla (un cambio) y
  devolverle a Dentista A (`clientes.id = 9`) su `numero` original.
- **Si el escalón 4 cambia algo del español**: volver el workflow afectado al
  respaldo de `respaldos-n8n/` o a la versión publicada anterior.

## Restricciones

- **Escritura en n8n**: solo por `n8n-nativo`, sobre el borrador; se publica con
  OK de Dueño. **Supabase**: solo `scripts/db.py`; el MCP siempre en solo lectura.
- **No editar `flows/*.json`**: es referencia, no fuente de verdad.
- **Una sola instancia**, la de la clínica de {{CIUDAD}}: por eso el escalón 4
  existe y la decisión 5 no se negocia.
- **Hasta la prueba general**, nadie edita el prompt del Cerebro ni el del Asesor
  (decisión 13).
- Notas de nodo de Renegociación (2b, 07/11): ahora son `05-ai-agent-renegociacion.md`
  y `04-openai-chat-model-renegociacion.md`; la 04 está al día y la 05 solo
  nombra "v12" en "Configuración de IA" (es v13). Se corrige en el escalón 6.

## Preguntas de Dueño (respondidas 2026-11-07)

1. **Prioridad**: importante pero como pruebas; no va antes de la salida (ver el
   estado arriba).
2. **Obra social**: *convênio* con alerta (decisión 14).
3. **Quién construye**: Codex (decisión 15).
4. **Frases reales y "você"**: se le pregunta al socio (sección siguiente).

## Preguntas para el socio

Pendiente de Dueño: mandárselas al socio y pegar las respuestas acá abajo de
cada una. Estado 2026-11-08: mensaje de WhatsApp armado (sesión de hoy); lo manda
Dueño. Sin respuestas todavía. Alimentan el escalón 3 (los bloques pt-BR). Ejemplos en portugués
como punto de partida; que el socio corrija lo que no suene natural.

1. ⚠️ **Obra social**: ¿en Brasil existe algo parecido a la obra social (que
   cubre parte del tratamiento)? ¿Cómo lo dice un paciente: *convênio*, *plano
   odontológico*, *plano de saúde*? ¿Los consultorios piden el número de la
   *carteirinha*? ¿Es común atender *particular* (sin cobertura)?
2. **"Você" o "tu"**: con un paciente, por WhatsApp, ¿un consultorio usa
   *você*? ¿Cambia según la región? ¿Qué suena cercano pero no confianzudo?
3. **Con el dentista** (el bot le habla formal): ¿*o senhor / a senhora*,
   *Dr. / Dra.* o *você*?
4. **Pedir, cancelar y cambiar un turno**: ¿cómo lo escribe un paciente real?
   Por ejemplo *quero marcar uma consulta*, *agendar um horário*, *desmarcar*,
   *remarcar*. ¿Se dice "turno" o *consulta / horário*?
5. **Fechas**: ¿cómo se dice "el jueves que viene", "pasado mañana", "este
   finde", "a la mañana / a la tarde"? (Ej.: *quinta que vem*, *depois de
   amanhã*, *fim de semana*, *de manhã / à tarde*.) ¿La hora se escribe *10h*
   o *10:00*?
6. **Saludo y despedida**: ¿cómo arranca y cierra un consultorio una charla por
   WhatsApp? (Ej.: *Oi, tudo bem?*, *Olá*, *Até logo*, *Qualquer coisa, é só
   chamar*.) ¿Se usan emojis?
7. **Tratamientos**: ¿cómo los nombra un paciente? Limpieza (*limpeza /
   profilaxia*), arreglo (*restauração / obturação*), blanqueamiento
   (*clareamento*), extracción (*extração*), muela de juicio (*siso*),
   conducto (*canal*), corona, prótesis, placa de bruxismo.
8. **Insumos** (para el dentista): ¿cómo los nombra un dentista? Guantes
   (*luvas*), barbijos (*máscaras*), eyectores (*sugadores*), anestesia en
   carpule (*tubete*), agujas (*agulhas*), gel de blanqueamiento (*gel
   clareador*).
9. **Frases típicas**: 3 o 4 mensajes como los que mandaría un paciente real a
   un consultorio (tal cual, con abreviaturas: *vc*, *blz*, *td bem*), y 2 como
   los que mandaría un dentista para ver su agenda o avisar que no atiende un
   día.
