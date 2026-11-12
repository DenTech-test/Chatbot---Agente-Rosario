> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** escalón 4 entero cerrado (4a y 4a-2 el 09/11; 4b el 10/11: publicado, probado, monitoreado y documentado). **Escalón 5 EN CURSO desde el 10/11 (como paciente):** `clientes.id = 7` (socio) en `pt-BR`, activado por `scripts/db.py` con OK de Dueño; el socio ya fue avisado y escribe al número de pruebas. **Hay que devolver la fila 7 a `es-AR` al terminar la prueba** (`## Rollback`). **Falta:** que el socio pruebe y Dueño avise; Claude analiza las ejecuciones de `Recepción anterior`; la prueba como dentista (cambiar `numero` de la fila 9) queda para después; y 6 (documentar lo que salga del 5); el plan se archiva al terminar el 5
> - [x] 1 Planificar (OK Dueño 2026-11-09) · columna `clientes.idioma` creada 09/11
> - [x] 2 Construir (Codex, 09/11 17:34-17:37 UTC; respaldos `*-2026-11-09-14*.json`; decisiones fuera del encargo: posición y metadatos de los 2 nodos nuevos) · [x] 3 Validar (vuelta 1: revisor Sonnet "Coincide"; `n8n_validate_workflow` solo con el falso positivo de `typeVersion`; 1 diferencia menor, hueco del generador: nombre de la clínica repetido en pt-BR, corregido en vuelta 2 y comprobado igual a los archivos) · [x] 4 Probar (inicio 17:44 UTC; OpenAI 18:08 UTC) · [x] 5 Monitorear (Codex, 09/11: 9 ✅, sin errores sueltos)
> - [ ] 6 Corregir (no hizo falta) · [x] 7 Cerrar y aprender del 4a (documentado por Codex junto con el 4a-2, 09/11; diff revisado por Claude, `check_datos.py` limpio). `Avisar cambio al dentista` y `Detectar turnos afectados` quedan 🟡 en `node-list-sistema.md`: les faltan notas de nodos anteriores a este trabajo
> **Workflows del encargo 4a** (updatedAt al planificar, 09/11): `Avisar a dentistas del consultorio` (`otYrSWpO3WHdnBSQ`, 2026-10-16T20:54:53.841Z) · `Avisar críticos` (`GQnLCLDo45VTzuBd`, 2026-10-13T15:56:53.889Z) · `Registrar compra` (`nYSR0XPXOvnZEz0b`, 2026-10-13T15:56:28.451Z) · `Avisar cambio al dentista` (`30sSU3xC2lEeiRWb`, 2026-10-21T23:50:43.610Z) · `Avisar derivación a dentista` (`pU7IB0AHZpsh0brO`, 2026-10-19T15:54:12.670Z) · `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`, 2026-10-16T20:55:07.627Z) · `Detectar turnos afectados` (`QQNHlE4sFH5Lt74l`, 2026-10-31T23:49:54.595Z) · `Renegociación de turno` (`qaIjHARdOqVI2nIt`, 2026-10-18T19:24:55.129Z) · `Stock` (`p3z8kXAtFMURi26C`, 2026-11-03T23:16:12.001Z)

# Portugués para el socio: el idioma lo decide quién escribe (antes: switch ES ⇄ PT-BR)

> **Estado (2026-11-07):** replanteado con Dueño (decisión 11). El switch global
> salió: el bot contesta en portugués solo a los números del socio y en español
> a todos los demás, con el mismo flujo. **No hay nada construido.** Escalón 2b
> ✅ (07/11, Codex + revisión de Claude): resultado en `### Resultado del 2b`;
> decisión 12 elegida (columna `clientes.idioma`) y decisión 16 de Dueño (los 8
> avisos directos activos también en pt-BR). **09/11:** llegaron las respuestas
> del socio (la 1, la 7, casi toda la 8 y la 9 siguen abiertas) y el escalón 3
> quedó ✅: textos en `idioma-portugues-bloques.md`, resultado en
> `### Resultado del escalón 3`. **Próximo paso:** escalón 4, que espera la
> prueba general (decisión 13).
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

**17. En el escalón 3 se escribe solo el portugués.** (Claude, 09/11) El texto
en español de cada Code node se saca del prompt vivo recién en el escalón 4, con
un script, no a mano. *Por qué*: los prompts del Cerebro y del Asesor pueden
cambiar en la prueba general, así que una copia del español hecha hoy quedaría
vieja; y copiarlo a mano arriesga cambiar un carácter (decisión 5). Reemplaza lo
que decía el escalón 3 de entregar los Code nodes completos.

**18. La prueba va entera en portugués.** (Dueño, 09/11) Todo lo que hoy le puede
llegar al socio sale en portugués: los 4 agentes y los 8 avisos activos, con
fechas, tratamientos, insumos y unidades (`### Resultado del escalón 3`, "Para
resolver en el escalón 4"). Lo apagado y la planilla de stock quedan como están
(decisión 6). *Por qué*: esos avisos ya se abren en el escalón 4, así que suma poco;
una fecha en español parecería un error y ensuciaría la prueba; y en Brasil hay que
hacerlo igual. Con `es-AR` el texto no cambia (decisión 5).
*Salió bien si*: el socio agenda, cancela y cambia consultas como paciente y como
dentista sin una palabra en español, y un contacto argentino sigue recibiendo todo
igual.

**19. Si la prueba sale bien, se abre el plan de Brasil, sin frenar a Argentina.**
(Dueño, 09/11) Primero sale Argentina; Brasil avanza en paralelo, en otra
instalación con los mismos flujos y el idioma como dato (decisión 11), para no
hacer cada arreglo dos veces. *Por qué no alcanza con esta prueba*: solo demuestra
que el bot funciona en portugués. Para vender allá falta, como mínimo: entender la
cobertura con un dentista de Brasil, número de WhatsApp e integrador, sacar el
`-03:00` fijo si la clínica está en otro huso, y revisar la LGPD (ley de datos
personales de Brasil; el bot maneja datos de salud).

**20. El escalón 4 va en dos tandas.** (Dueño, 09/11; ajusta la decisión 13) **4a,
ahora:** columna `clientes.idioma`, los 8 avisos, Stock y Renegociación, con todos
los números en `es-AR`. **4b, apenas termine la prueba general:** Cerebro y Asesor.
*Por qué*: Cerebro v44 y Asesor v31 esperan esa prueba; sumarles el portugués antes
impediría saber qué rompió algo si falla. El resto no tiene ese problema. *Contra*:
el socio recién puede probar después de la 4b, porque el idioma se decide en el
Cerebro.

**24. La 4b espera solo a una tanda corta, no a la prueba general entera.**
(Dueño, 09/11; ajusta la decisión 20) Se publicaron Cerebro v44 y Asesor v31 y
se corrió una tanda de 43 mensajes con los casos críticos (sacar, cancelar y
reagendar, del paciente y del dentista, dos veces), el Clasificador y la
renegociación: todo ✅ (`pruebas/casos.md`, `## Corridas`, 09/11). *Por qué*:
deja al socio probar antes, sin gastar la prueba general completa. *Riesgo*: si
después falla un caso de la prueba completa, hay que descartar primero el
portugués; se acota porque con `es-AR` el texto no cambia y el script lo
comprueba (decisión 5).

**21. Los avisos de stock eligen idioma por destinatario, en el envío.** (Claude,
09/11) `Avisar críticos` y `Registrar compra` arman un solo texto y
`Avisar a dentistas del consultorio` lo manda a todos. Con el socio en el puesto de
Dentista A, los demás dentistas son argentinos. Por eso viaja `texto` + `texto_pt`
y el envío elige con el `idioma` de cada dentista. Un llamador que no mande
`texto_pt` sigue igual. Suma un workflow a los 8 avisos.

**22. `Agendar`, `Cancelar` y `Reagendar turno (dentista)` van en una tanda 4a-2.**
(Claude, 09/11) Sus borradores tienen cambios del 🟠 4 sin probar y
`Archivo/Agendar turno/planes/2026-11-11-arreglos-auditoria-26-10.md` pide no editarlos hasta publicarlos. Hay un solo
borrador por workflow: publicar el portugués sacaría también esos cambios. Su encargo
se escribe cuando el 🟠 4 esté publicado, con el mismo nodo `Mensaje por idioma` de
`Vencer renegociaciones`.

**23. En los prompts de Stock y Renegociación se cambian secciones enteras y el resto
va por glosario.** (Claude, 09/11) Secciones enteras por variable: `Identidad y rol`
y `Tono` en los dos, más `Resolución de fechas ambiguas` en Renegociación. Las frases
sueltas de los pipelines (más de 100 en Stock) van en un bloque único antes de
`## Contexto de esta conversación`, que en `es-AR` queda vacío. *Por qué*: una variable
por frase sería reescribir 40 mil caracteres de un prompt que anda; así, el español no
cambia y el script lo comprueba. *Riesgo*: que el modelo imite un ejemplo en español;
la prueba mira justo eso (`## Verificación`), y si pasa se sube esa frase a variable.

**25. Cerebro y Asesor siguen el mismo patrón que la 23.** (Claude, 10/11) Secciones
enteras por variable: en el Cerebro, `Identidad y rol`, `Datos de la clínica`, `Tablas
de referencia`, `Resolución de fechas ambiguas` (con su `### Verificación de fechas`),
`Tono` y `Ejemplos de estilo`; en el Asesor, `Identidad y rol`, `Tablas de referencia`,
`Resolución de fechas ambiguas` y `Tono`. Las frases de los pipelines y la obra social
(→ *convênio*) van por glosario en la capa. En el Cerebro las variables se leen con
`$('Preparar entrada').item.json.L`, porque el agente recibe la entrada de `Edit Fields`
y el prompt ya toma todo de `Preparar entrada`. En el Asesor, `L` lo arma `Preparar
Asesor` (el nodo justo antes del agente). *Por qué*: es lo que ya anduvo en Stock y
Renegociación (decisión 23), y el script comprueba el español igual.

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
| 3 | Codex escribe los bloques pt-BR (4 agentes + 8 avisos directos). No toca n8n | ✅ (09/11); falta que un dentista de Brasil confirme términos |
| 4 | Cargar en n8n sin el número del socio (español igual) + columna `clientes.idioma` | ✅ 4a y 4a-2 (09/11), 4b (10/11) |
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
  ✅ **Resuelto (11/11): es a propósito.** `obra-social.md` lo dice en la
  decisión 6 (la tool no se conecta con obra social apagada), en el paso 4,
  punto 5 ("Queda sin conectar"), en "activar un perfil", paso 3 (se conecta
  a los dos agentes solo si el perfil queda en `informa` o `pide`) y en el
  encabezado de la ronda 1 ("tool desconectada"); n8n coincide. Se conecta al
  activar el perfil, en la prueba general.
- El circuito de grounding con el reintento viejo es código que no corre:
  anotarlo en `hallazgos-documentacion.md`.

**3 — Escribir los bloques PT-BR.** Los escribe **Codex** (decisión 15); Claude
revisa. Se puede arrancar sin las respuestas del socio y ajustar después, pero
conviene tenerlas antes (sobre todo las preguntas 2 a 6). Tono, ejemplos, tabla de fechas, nombres de
tratamientos e insumos, para los 4 agentes. El `salida`
lleva la instrucción de la decisión 9. La tabla de fechas **no se traduce
palabra por palabra**: "el jueves que viene", "este finde", "pasado mañana" se
rehacen con modismos brasileños ("quinta que vem", "fim de semana", "depois de
amanhã"). Asesor y Stock formales, Cerebro informal. Se entrega solo el portugués
(decisión 17). No toca n8n. Opcional: pasarle los textos al socio antes del
escalón 5.

### Encargo del escalón 3

Se lanza con la línea de `encargos.md` de la skill `ciclo`: esfuerzo `high`,
sandbox `workspace-write`, salida `codex-escalon3.md`. Claude revisa la entrega
(que cite datos reales, `check_datos.py`) antes de darla por buena.

```
Sos el redactor del escalón 3 del plan today's plan/idioma-portugues-switch.md.
Escribís los textos en portugués de Brasil que el bot va a usar con el socio.
Leé de ese plan: decisiones 1, 5, 7, 9, 14, 16 y 17; "### Nombres en portugués";
"### Resultado del 2b"; escalón 3; y "## Preguntas para el socio" con sus
respuestas. Del archivo idioma-portugues-switch-proceso.md leé la sección "D" y
"### Flujos que escriben sin que un agente traduzca la salida".

ÚNICO archivo que podés crear o cambiar: today's plan/idioma-portugues-bloques.md.
No edites nada más, no hagas commit. En n8n solo leés, por n8n-nativo: prohibido
update_workflow, create_workflow_from_code, publish_workflow y execute_workflow.

Fuentes:
- Prompts: las copias del repo en prompt de agentes/ (Cerebro v44, Asesor v31,
  Stock v18, Renegociación v13). Si el encabezado dice otra versión, frená y avisá.
- Avisos y mensajes fijos: leé el nodo real por n8n-nativo (borrador).

Qué escribir:
A. Cerebro (informal): Identidad y rol; Datos de la clínica (solo lo visible);
   Tablas de referencia; Resolución de fechas ambiguas; Verificación de fechas
   contra contextoTemporal; Tono; Ejemplos de estilo; frases copiables de los
   pipelines (precios, cierre, pipeline 11); obra social → convênio en los
   módulos de los pipelines 2, 6 y 10, sin alterar la lógica.
B. Asesor (formal de trabajo): Identidad y rol; Tablas de referencia; Resolución
   de fechas ambiguas; Tono; ejemplos de los pipelines; y los nodos Mensaje fijo
   y Mensaje fijo1 (workflow ATCmt3cnHKezcwZw).
C. Stock (formal de trabajo): Identidad y rol; Tono; ejemplos y frases de Regla
   dura, Consultar stock, Ajustar stock, Cierre de día, Recuento periódico,
   Agregar insumo y Confirmar compra; estados (Comprar ya, lleno, a la mitad,
   casi vacío, vacío).
D. Renegociación (informal, le habla al paciente): Identidad y rol; Tono; frases
   de Reglas; Resolución de fechas ambiguas.
E. Bloque salida de cada agente: "Responda SEMPRE em português do Brasil." más la
   instrucción de la decisión 9, literal.
F. Los 8 avisos directos activos, nodo por nodo, misma información y mismas
   variables que el original: Agendar turno (dentista) / Preparar mensaje de
   agendado; Cancelar turno (dentista) / Preparar mensaje de cancelación;
   Reagendar turno (dentista) / Preparar mensaje de reagendado; Vencer
   renegociaciones / Preparar mensaje de cierre; Avisar cambio al dentista /
   Armar aviso; Avisar derivación a dentista / Armar avisos; Avisar críticos /
   Armar aviso de críticos; Registrar compra / Preparar aviso al resto.

No se escribe: AI Agent(reintento), Verificar grounding, Preparar reintento,
Armar mensaje de fallback, notas internas, semilla [SISTEMA], reglas lógicas.

Estilo:
- Con pacientes: você, cercano, informal. Saludo "Oi, <nombre>, tudo certo?";
  despedidas "Até amanhã", "Até", "Qualquer coisa, é só chamar".
- Con dentistas: por su nombre + você, formal de trabajo, sin Dr./Dra. ni "o senhor".
- "turno" se dice "consulta"; marcar, desmarcar, trocar. Horas: às 10:00. Sin emojis.
- Fechas con modismos, no palabra por palabra: na próxima quinta-feira, depois
  de amanhã, neste fim de semana, de manhã, à tarde.
- Portugués con ortografía correcta. Las reglas de tildes relajadas y sin ¿/¡
  son del español: no las traslades.
- Conservá exactos: DERIVAR_ASESOR, NO_RESPONDER, nombres de herramientas,
  expresiones {{ ... }}, variables, ids y marcadores como {{NOMBRE_ASISTENTE}}.
  Nada de datos reales: usá los marcadores de AGENTS.md.

Formato del archivo: una sección por letra (A-F). Secciones enteras: nombre exacto
de la sección de origen y el texto pt-BR completo. Frases sueltas y avisos: tabla
| origen (texto español literal) | dónde está (pipeline o nodo) | pt-BR |.
Al final, "## A confirmar con un dentista de Brasil": cada uso de convênio y cada
nombre de tratamiento e insumo salvo luvas; y "## Frases inventadas": los ejemplos
que escribiste sin frase real del socio (la pregunta 9 no tuvo respuesta).

Terminaste cuando están todas las secciones de A a F y ninguna quedó resumida.
Tu respuesta final lista lo escrito por letra y termina con "## Decisiones fuera
del encargo" (o "Ninguna"). Si te falta algo, elegí lo más conservador y anotalo ahí.
Antes de empezar cada paso, escribí un mensaje corto que empiece con PROGRESO k/N
(k el paso que arrancás, N el total que estimaste).
```

### Resultado del escalón 3

Codex (09/11) escribió `today's plan/idioma-portugues-bloques.md`: secciones A-F
completas. Revisión de Claude: leídas las 859 líneas; 419 filas comparadas por
script, con las mismas variables y expresiones que el original (3 avisos del
script, todos filas de documentación, no traducciones); tablas de tratamientos
iguales a Cerebro y Asesor; `check_datos.py` limpio. Una corrección: se sacó una
nota de Codex que había quedado dentro del `Tono` del Cerebro.

**Lo que falta confirmar** está al final de ese archivo: términos para un dentista
de Brasil y frases sin validar (preguntas 1, 7, 8 y 9). Solo cambian textos.

**Para resolver en el escalón 4** (los avisos directos no pasan por un agente, así
que la decisión 9 no los cubre):
- Fechas de los 4 avisos Set (`Agendar`, `Cancelar`, `Reagendar`, `Vencer`): llevan
  `'es-AR'` fijo; usar `'pt-BR'` con el socio. De paso, revisar la frase: "no dia
  terça-feira 13 de outubro" suena forzado.
- Fechas de `Avisar cambio al dentista`: mismo cambio de locale; en pt-BR el
  prefijo `el ` queda vacío.
- Datos que salen de la base en español: `${t.tratamiento}` en `Avisar cambio al
  dentista`; `${x.insumo}`, `x.unidad` y `plural()` en `Avisar críticos`. Hace falta
  una tabla chica de nombres en esos Code nodes, con los de los bloques.
- Sacar el español del prompt vivo con un script (decisión 17).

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

## Encargo para el constructor — escalón 4a

**No tocar:** Cerebro, Asesor, `Agendar/Cancelar/Reagendar turno (dentista)`,
`Avisar al paciente`, el texto en español de ningún nodo, credenciales, `flows/*.json`.
**Regla de todo el encargo:** con `idioma` distinto de `pt-BR` (o vacío), la salida es
idéntica a la de hoy. Nunca publicar.
**Terminó cuando:** los 9 workflows validan sin errores nuevos y la prueba del
Cambio 8 (español idéntico) da igualdad exacta.

**Antes (Claude, no Codex):** correr la migración con OK de Dueño y volver a correr
`python scripts/armar-bloques-idioma.py` después de respaldar, para regenerar los
archivos de `prompt de agentes/_para-pegar/` de los Cambios 8 y 9. El script frena si
el `systemMessage` resuelto en `es-AR` no da igual al del respaldo. Corrida del 09/11:
da igual en los dos; `Contexto temporal` y `Sanitizar formato` dieron igual en español
con entradas de prueba, sin n8n, y `horario_atencion` se conserva.

```sql
ALTER TABLE public.clientes
  ADD COLUMN idioma text NOT NULL DEFAULT 'es-AR'
  CONSTRAINT clientes_idioma_check CHECK (idioma IN ('es-AR','pt-BR'));
```

### Cambio 1 — `Avisar a dentistas del consultorio`
- `When Executed by Another Workflow`: sumar input `texto_pt` (string).
- `Dentistas del consultorio` / `query`: después de `d.numero  AS telefono,` sumar la línea `d.idioma  AS idioma,`.
- `Enviar al dentista` / `bodyParameters` `content`: `={{ ($('Loop Over Items').item.json.idioma === 'pt-BR' && $('When Executed by Another Workflow').first().json.texto_pt) ? $('When Executed by Another Workflow').first().json.texto_pt : $('When Executed by Another Workflow').first().json.texto }}`
- `Guardar en el historial` / `options.queryReplacement`: el tercer valor pasa a ser esa misma condición.

### Cambio 2 — `Avisar críticos`
`Armar aviso de críticos` / `jsCode`: al principio, después de `plural`, sumar el bloque de abajo. En el `return` del `map`, junto a `texto`, sumar `texto_pt`. No tocar `lineas` ni `texto`.
`Call 'Avisar a dentistas del consultorio'`: sumar `texto_pt` = `={{ $json.texto_pt }}` en `workflowInputs.value` y en `schema` (mismo formato que `texto`).

```js
const INSUMOS_PT = {'Guantes de nitrilo':'Luvas de nitrilo','Barbijos':'Máscaras','Campos descartables':'Campos descartáveis','Eyectores':'Sugadores','Anestesia (carpule)':'Anestesia (tubete)','Agujas dentales':'Agulhas odontológicas','Gel de blanqueamiento':'Gel clareador','Hipoclorito de sodio':'Hipoclorito de sódio'};
const UNIDADES_PT = {unidad:['unidade','unidades'],par:['par','pares'],ml:['ml','ml'],uso:['uso','usos'],envase:['embalagem','embalagens']};
const unidadPt = (n, u) => { const p = UNIDADES_PT[u]; return p ? p[n === 1 ? 0 : 1] : u; };
const lineaPt = (x) => {
  const nombre = INSUMOS_PT[x.insumo] || x.insumo;
  if (x.stock <= 0) return `- ${nombre}: acabou`;
  const dura = x.dias === null || x.dias === undefined ? ''
    : x.dias <= 1 ? ' (dá até hoje ou amanhã)' : ` (dá para cerca de ${x.dias} dias)`;
  return `- ${nombre}: restam ${x.stock} ${unidadPt(x.stock, x.unidad)}${dura}`;
};
// en el return, junto a texto:
// texto_pt: 'Aviso que está acabando algo de que você precisa para atender:\n\n' + a.json.insumos.map(lineaPt).join('\n') + '\n\nÉ recomendável comprar antes do dia de compras. Se você já comprou, me informe a quantidade e eu acrescento ao estoque.'
```

### Cambio 3 — `Registrar compra`
`Preparar aviso al resto` / `jsCode`: en el `return` final, junto a `texto`, sumar lo de abajo. `Call 'Avisar a dentistas del consultorio'`: `texto_pt` como en el Cambio 2.

```js
texto_pt: `${r.dentista_nombre} já registrou a compra de ${(() => { const l = reg.map(x => x.proveedor === 'Sin proveedor' ? 'os itens sem fornecedor' : x.proveedor); return l.length > 1 ? l.slice(0, -1).join(', ') + ' e ' + l[l.length - 1] : l[0]; })()}. Você não precisa confirmar essa compra para mim.`
```

### Cambio 4 — `Avisar cambio al dentista`
- `Decidir aviso` / `query`: en el CTE `t`, después de `d.numero AS telefono_dentista,` sumar `d.idioma AS idioma_dentista,`.
- `Armar aviso` / `jsCode`: insertar esto justo antes de `let mensaje;`, sin cambiar nada más.

```js
if (t.idioma_dentista === 'pt-BR') {
  const TRAT = {'Limpiezas':'Limpezas','Restauraciones (arreglos)':'Restaurações','Blanqueamientos':'Clareamentos','Extracciones':'Extrações','Extracciones muela de juicio':'Extrações de siso','Coronas e incrustaciones':'Coroas e incrustações','Prótesis':'Próteses','Tratamientos de conducto':'Tratamentos de canal','Placas bruxismo':'Placas de bruxismo'};
  const diaPt = (f) => {
    if (f === $now.setZone(zona).toISODate()) return 'hoje';
    if (f === $now.setZone(zona).plus({ days: 1 }).toISODate()) return 'amanhã';
    return new Date(f + 'T12:00:00Z').toLocaleDateString('pt-BR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' });
  };
  const p = t.paciente ? t.paciente : 'Um paciente';
  const novo = `${diaPt(t.fecha)} às ${t.hora}`;
  const antigo = e.fecha_anterior ? `${diaPt(e.fecha_anterior)} às ${hora(e.hora_anterior)}` : '';
  const tratPt = t.tratamiento ? ` (${TRAT[t.tratamiento] || t.tratamiento})` : '';
  let msg;
  if (e.accion === 'agendo') msg = `${p} marcou uma consulta com você para ${novo}${tratPt}.`;
  else if (e.accion === 'movio') msg = reneg ? `Por causa do horário que você bloqueou: ${p} trocou a consulta para ${novo}.` : `${p} trocou o horário da consulta: era ${antigo}, agora é ${novo}.`;
  else if (e.origen === 'sistema') msg = `${p} não respondeu sobre o horário que você bloqueou, e a consulta de ${novo} foi desmarcada.`;
  else msg = reneg ? `Por causa do horário que você bloqueou: ${p} preferiu desmarcar a consulta de ${novo}.` : `${p} desmarcou a consulta de ${novo}${tratPt}.`;
  return { json: { telefono: t.telefono_dentista, mensaje: msg, origen: 'aviso_dentista_' + e.accion } };
}
```

### Cambio 5 — `Avisar derivación a dentista`
- `Buscar dentistas a avisar` / `query`: después de `d.numero  AS telefono,` sumar `d.idioma  AS idioma,`.
- `Armar avisos` / `jsCode`: insertar lo de abajo justo antes de `return {` del `map`, y cambiar sólo la propiedad a `mensaje: mensajeFinal,`, moviendo su plantilla actual, sin tocarla, a `mensajeEs`.

```js
const mensajeEs = `Hola ${f.dentista_nombre}, ${quien} escribió al bot algo que tiene que ver un dentista: "${motivo}". ${cierre}`;
const pPt = f.paciente_nombre_completo || f.paciente_nombre || 'Um paciente';
const quemPt = f.es_su_dentista ? `${pPt}, seu paciente,` : `${pPt}, que ainda não tem dentista definido,`;
const fimPt = f.es_su_dentista ? 'Responda pelo aplicativo do Chatwoot, na conversa com esse paciente.' : 'Todos os dentistas receberam este mesmo aviso. Quem assumir o atendimento deve responder pelo aplicativo do Chatwoot, na conversa com esse paciente.';
const mensajeFinal = f.idioma === 'pt-BR' ? `Olá, ${f.dentista_nombre}. ${quemPt} enviou ao bot uma mensagem sobre algo que precisa ser avaliado por um dentista: "${motivo === 'sin detalle' ? 'sem detalhes' : motivo}". ${fimPt}` : mensajeEs;
```

### Cambio 6 — `Vencer renegociaciones`
- `Renegociaciones a vencer` / `query`: después de `cli.numero       AS paciente_telefono,` sumar `cli.idioma       AS paciente_idioma,`.
- **Nodo nuevo** `Mensaje por idioma` (`n8n-nodes-base.set`, misma `typeVersion` que `Preparar mensaje de cierre`), `includeOtherFields: true`, una asignación string `mensajeCierre` con el valor de abajo.
- `Avisar al paciente` / `content`: `={{ $('Mensaje por idioma').item.json.mensajeCierre }}`.
- `Guardar aviso en el historial`: en `queryReplacement`, cambiar `$('Preparar mensaje de cierre')` por `$('Mensaje por idioma')`.
- Conexiones: **sacar** `Preparar mensaje de cierre` salida 0 → `Avisar al paciente`; sumar `Preparar mensaje de cierre` salida 0 → `Mensaje por idioma` entrada 0; sumar `Mensaje por idioma` salida 0 → `Avisar al paciente` entrada 0.

```
={{ $('Renegociaciones a vencer').item.json.paciente_idioma === 'pt-BR' ? 'Oi, ' + $('Renegociaciones a vencer').item.json.paciente_nombre + ', tudo certo? Não conseguimos combinar um novo horário para sua consulta de ' + new Date($('Renegociaciones a vencer').item.json.turno_fecha + 'T12:00:00Z').toLocaleDateString('pt-BR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' às ' + String($('Renegociaciones a vencer').item.json.turno_hora).slice(0, 5) + '. Como ' + $('Renegociaciones a vencer').item.json.dentista_nombre + ' não vai atender nesse dia, essa consulta foi desmarcada. Quando quiser marcar uma nova, é só chamar por aqui.' : $json.mensajeCierre }}
```

### Cambio 7 — `Detectar turnos afectados`
- `Turnos afectados` / `query`: después de `c.numero AS telefono, c.nombre AS nombre_paciente,` sumar `c.idioma AS idioma,`.
- `Call 'Renegociación de turno'`: sumar `idioma` = `={{ $('Turnos afectados').item.json.idioma }}` en `workflowInputs.value` y en `schema` (type string). La semilla `[SISTEMA]` no cambia.

### Cambio 8 — `Renegociación de turno`
- `When Executed by Another Workflow`: sumar input `idioma` (string, sin tipo como `content`).
- `Contexto temporal` / `jsCode`: reemplazar por `contexto-temporal.js` de `_para-pegar`. `idioma = trigger.idioma === 'pt-BR' ? 'pt-BR' : 'es-AR'`; agrega `idioma` y `L` al `json`; en `es-AR`, `contextoTemporal` es el texto de hoy; en `pt-BR`, `Hoje é <fecha pt-BR>, são <hora> (horário de {{CIUDAD}}, Argentina).`
- `AI Agent` / `/options/systemMessage`: reemplazar por `renegociacion-system.txt` de `_para-pegar` (arranca con `=`). Las secciones `Identidad y rol`, `Tono` y `Resolución de fechas ambiguas` pasan a `{{ $json.L.<clave> }}`, y `{{ $json.L.capa }}` va pegado antes de `## Contexto de esta conversación`.
- `Sanitizar formato` / `jsCode`: reemplazar por `sanitizar-formato.js` de `_para-pegar`.

**Prueba de igualdad (Claude, sin ejecutar):** con el `L.es-AR` generado, el `systemMessage` nuevo reemplazado da carácter por carácter el `systemMessage` del respaldo. Lo mismo en el Cambio 9.

### Cambio 9 — `Stock`
- `When Executed by Another Workflow`: sumar input `idioma` (string).
- **Nodo nuevo** `Preparar idioma` (`n8n-nodes-base.code`, v2, `runOnceForAllItems`), código `stock-preparar-idioma.js` de `_para-pegar`. Devuelve `[{ json: { ...$input.first().json, idioma, L } }]`, así `$json.dentista_id`, `$json.conversationId` y los demás siguen disponibles para memoria y herramientas.
- `AI Agent` / `/options/systemMessage`: reemplazar por `stock-system.txt` de `_para-pegar`. `Identidad y rol` y `Tono` por variable y `{{ $json.L.capa }}` antes de `## Contexto`.
- Conexiones: **sacar** `When Executed by Another Workflow` salida 0 → `AI Agent`; sumar `When Executed by Another Workflow` salida 0 → `Preparar idioma` entrada 0; sumar `Preparar idioma` salida 0 → `AI Agent` entrada 0.

### Casos de prueba del 4a

Sin crédito de OpenAI (avisos, con `n8n_test_workflow`/`ZZ Probar sub-workflow` y pinData, sin mensajes reales): cada caso se corre con `idioma` `es-AR` y `pt-BR`.

| # | Workflow | Entrada | Esperado | Tipo |
|---|---|---|---|---|
| 1 | Envío compartido | 2 dentistas, uno `pt-BR`, con `texto` y `texto_pt` | Cada uno recibe el suyo; el historial guarda ese mismo texto | nuevo |
| 2 | Envío compartido | Sin `texto_pt` | Los dos reciben `texto` | no romper |
| 3 | `Avisar críticos` | `Guantes de nitrilo`, 1 y 300 pares, y stock 0 | `es-AR` igual al de hoy; `pt-BR` con `Luvas de nitrilo`, `par`/`pares`, `acabou` | nuevo |
| 4 | `Registrar compra` | 1 proveedor, 2, y `Sin proveedor` | Texto en cada idioma; excluye al que cargó | nuevo |
| 5 | `Avisar cambio` | Las 6 ramas, con hoy, mañana y fecha lejana | `es-AR` igual; `pt-BR` con fecha `pt-BR` y tratamiento traducido | nuevo |
| 6 | `Avisar derivación` | Con y sin dentista asignado, motivo vacío | `es-AR` igual; `pt-BR` correcto; asignación igual | nuevo |
| 7 | `Vencer renegociaciones` | Una vencida en cada idioma; otra sin conversación | Mensaje e historial iguales entre sí; turno cancelado igual que hoy; sin conversación, igual que hoy | no romper |
| 8 | `Detectar turnos afectados` | Un bloqueo con un paciente `es-AR` y otro `pt-BR` | Cada vuelta manda el `idioma` de su paciente y conserva conversación, turno y tratamiento (pinData en `Call 'Renegociación de turno'`, sin correrla) | nuevo |
| 9 | `Avisar críticos`, `Registrar compra`, `Avisar cambio` | Sin insumos nuevos y cuando nadie recibe; compra repetida o sin listas; `avisar = false` | Mismo resultado que hoy: sin aviso, con reintento y sin sumar stock | no romper |
| 10 | Llamadores sin `idioma` | `Detectar`, Cerebro y Asesor sin mandarlo; `Generar lista de compra` sin `texto_pt` | Todo en español, sin error | no romper |

**Cómo se corren:** Claude con `n8n_test_workflow` y datos fijados en los nodos de consulta y de envío, para que no salgan mensajes reales. `Vencer renegociaciones` arranca por cron: fijar `Renegociaciones a vencer` y los envíos. Si se corre sin fijar, primero su consulta por `db.py` tiene que devolver solo renegociaciones sembradas (`pruebas/casos.md`, "Barrido"). Si hace falta un dentista o paciente en `pt-BR`, usar un contacto de prueba y volverlo a `es-AR` en la limpieza, siempre.

**Con crédito de OpenAI** (van a `pruebas/casos.md`, `## Prueba general pendiente`): la regresión entera que pide el ciclo en L (`casos.md` completo y los críticos 2-3 veces, con su limpieza), incluidos C10-C11, C16-C17 y D3/D5/D6; Stock y Renegociación con `idioma: 'pt-BR'` por `ZZ Probar sub-workflow`, sin español, conservando `NO_RESPONDER` y `DERIVAR_ASESOR`; y una respuesta posterior del paciente en una renegociación.

**Publicación, con OK de Dueño, después de los casos 1-10 y de la igualdad del español:** primero `Avisar a dentistas del consultorio` y `Renegociación de turno`, después sus llamadores y `Stock`. Así la prueba general corre sobre lo publicado; si algo falla, se vuelve con los respaldos.

### Resultado de la prueba sin crédito

09/11, 17:44-17:46 UTC, sin OpenAI y sin mandar mensajes. Se usaron datos fijados: los contactos 35 y 36 no tienen el prefijo de teléfono falso, así que no se probó ningún envío real.

| # | Cómo se comprobó | Resultado |
|---|---|---|
| 1, 2 | Expresión real de `Enviar al dentista`, evaluada fuera de n8n | ✅ cada idioma recibe el suyo; sin `texto_pt`, `texto` |
| 3 | Código viejo contra nuevo y `test_workflow` (ejec. 20527) | ✅ español igual; pt-BR con nombres y plurales |
| 4 | Código viejo contra nuevo | ✅ |
| 5 | Código viejo contra nuevo, todas las ramas, y `test_workflow` (ejec. 20526) | ✅ |
| 6 | Código viejo contra nuevo | ✅ |
| 7 | Solo la expresión de `Mensaje por idioma` | ✅ en la expresión; el cron completo no se corrió |
| 8 | Consulta con `EXPLAIN` y revisión del `Call` | ⚠️ falta ejecutarlo: llama a Renegociación, que usa OpenAI |
| 9 | Caminos vacíos de `Armar aviso de críticos`, `Preparar aviso al resto` y `Armar avisos` | ✅ esos; `avisar = false` y compra repetida no cambian de código, no se corrieron |
| 10 | `Preparar idioma`, `Contexto temporal` y el envío, sin `idioma` ni `texto_pt` | ✅ fuera de n8n |

120 comparaciones del español, viejo contra nuevo: todas iguales. Las 5 consultas modificadas pasan `EXPLAIN` en la base. Detalle menor del texto: "restam 1 par" (en español pasa lo mismo: "quedan 1 par").

**Sin probar todavía:** Stock y Renegociación ejecutándose de verdad con `{{ $json.L.* }}`: necesitan OpenAI.

**Publicados (09/11, OK de Dueño):** `Avisar a dentistas del consultorio` (`7fadd39a`), `Avisar críticos` (`b17ca4fb`), `Registrar compra` (`e1503157`), `Avisar cambio al dentista` (`ec6d67dd`), `Avisar derivación a dentista` (`5271e18d`) y `Vencer renegociaciones` (`3b76ac1f`). Respaldos anteriores en `respaldos-n8n/`. Con todos en `es-AR`, nadie recibe portugués todavía.

### Resultado de la prueba con OpenAI

09/11, 18:08-18:09 UTC, por `ZZ Probar sub-workflow` sobre los borradores. Conversaciones nuevas de la bandeja de pruebas (396 en español, 397 en portugués). 6 mensajes, 0 ejecuciones en error.

| Caso | Entrada | Ejecución | Resultado |
|---|---|---|---|
| Stock `es-AR`, consultar | `¿cuántos guantes quedan?` | 20530 | ✅ "Te quedan 324 pares de Guantes de nitrilo…" |
| Stock `pt-BR`, consultar | `Quantas luvas restam?` | 20532 | ✅ "Restam 324 pares de Luvas de nitrilo. É um material crítico." |
| Stock `pt-BR`, otro tema | `Quais consultas tenho amanhã?` | 20542 | ✅ `DERIVAR_ASESOR` sin traducir |
| Renegociación `es-AR`, apertura | Semilla `[SISTEMA]` | 20536 | ✅ Apertura en español |
| Renegociación `pt-BR`, apertura | Semilla `[SISTEMA]` | 20538 | ✅ Apertura en portugués, con "quinta-feira, dia 12 de novembro, às 11:00" |
| Renegociación, respuesta del paciente, en los 2 idiomas | "el viernes a la mañana" | 20546 / 20544 | ✅ Mismos horarios en los dos (8:30, 10:00, 11:30), cada uno en su idioma |

En la base: stock 324 y 79 sin cambios, sin movimientos ni turnos nuevos, 0 renegociaciones `pendiente`; el dentista 36 volvió a quedar sin consultorio. Corrección a la prueba sin crédito: los contactos 35 y 36 sí tienen teléfono falso (`+5490…`).

**Publicados (09/11, OK de Dueño):** `Renegociación de turno` (`0195bc19`) y `Stock` (`f2089d8c`), y después del caso 8, `Detectar turnos afectados` (`984476e3`).

**Caso 8 ✅ (19:06 UTC, ejec. 20555 y 20559).** Con datos reales de prueba y no fijados, porque con el `Call` fijado n8n no evalúa sus parámetros y un nodo fijado devuelve lo mismo en cada vuelta. Un turno sembrado del paciente de prueba y dos corridas de `Detectar` por `ZZ Probar sub-workflow`: con `clientes.idioma` en `es-AR`, apertura en español (conv. 398); en `pt-BR`, en portugués (conv. 399). No quedó probado un mismo bloqueo con un paciente en cada idioma: hay un solo paciente con teléfono falso. Limpieza hecha: paciente en `es-AR`, turno 369, su historial y las renegociaciones 82-83 borrados.

**Monitoreo (Codex, 09/11):** ✅ S1-S3, R1-R4, D1-D2 (ejec. 20531-20560). Errores sueltos: ninguno.

**Sigue:** documentar el 4a junto con el 4a-2, para hacer una sola pasada. La regresión entera queda en la prueba general.

**Sin las respuestas del socio se puede construir todo:** las preguntas 1, 7, 8 y 9 solo cambian textos de `idioma-portugues-bloques.md`. El 4a-2 espera publicar el 🟠 4. El 4b espera la prueba general (decisiones 13 y 20), no al socio. Después de la 4b, el escalón 5 se puede correr con los términos provisionales.

## Encargo para el constructor — escalón 4a-2

> **Estado:** tamaño L (3 workflows) · construye Codex · 🟠 4 publicado 09/11 (`updatedAt` y respaldos `*-2026-11-09-1626.json`). OK de Dueño 09/11 para seguir. Tanda abierta: no editar estos 3 en n8n hasta publicarlos.
> - [x] 1 Revisión del plan (Codex, 6 hallazgos, ver abajo) · [x] 2 Construir (Codex, 09/11 19:32 UTC; respaldos `*-2026-11-09-1633.json` después de construir; decisiones fuera del encargo: validó por SDK, porque `validate_workflow` de n8n-nativo no acepta ids) · [x] 3 Validar (revisor Sonnet: "Coincide"; `n8n_validate_workflow`: solo el falso positivo de `typeVersion`) · [x] 4 Probar (inicio 19:34 UTC) · [x] Publicar (OK de Dueño, 09/11 21:48 UTC; versiones activas `1df35715-1a30-4dc1-86bf-2c4855506673`, `49f5a56f-5cfd-44e9-a1d4-30987974fa5f`, `593334e9-65c7-473a-abd6-5d3a9007091d`) · [x] 5 Monitorear (Codex, 09/11: 9 ✅, sin errores sueltos) · [x] 7 Cerrar (documentado junto con el 4a, 09/11; sin fallas que convertir en patrón o caso)

**No tocar:** el texto en español de ningún nodo, `Avisar al paciente`, credenciales, `flows/*.json`, ni ningún otro workflow. Nunca publicar.
**Regla de todo el encargo:** con `idioma_paciente` distinto de `pt-BR` (o vacío), el aviso sale idéntico al de hoy. El idioma es el del **paciente**, no el del dentista.
**Terminó cuando:** los 3 workflows validan sin errores nuevos y cada conexión quedó como dice abajo.

Patrón: el mismo de `Vencer renegociaciones` (decisión 22). El nodo `Preparar mensaje de …` no se toca; un nodo nuevo `Mensaje por idioma` lo sigue y reemplaza `mensaje` solo en `pt-BR`. Los textos salen de `idioma-portugues-bloques.md`, sección F. La fecha va como "20 de novembro (sexta-feira)", porque "no dia sexta-feira" suena mal.

**Nodo nuevo en los 3 workflows:** `Mensaje por idioma` (`n8n-nodes-base.set`, `typeVersion` 3.5), `includeOtherFields: true`, `onError: continueRegularOutput` (igual que el `Preparar mensaje`: si falla, no se manda el aviso y el flujo sigue como hoy cuando falla ese nodo), una asignación string `mensaje` con la expresión de cada cambio. Posición: la del `Preparar mensaje` + 112 en x.

### Cambio A — `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`)
- `Traer datos de contacto` / `query`: después de `cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente,` sumar `cli.idioma AS idioma_paciente,`.
- Conexiones: **sacar** `Preparar mensaje de agendado` salida 0 → `Call 'Avisar al paciente'`; sumar `Preparar mensaje de agendado` salida 0 → `Mensaje por idioma` entrada 0; sumar `Mensaje por idioma` salida 0 → `Call 'Avisar al paciente'` entrada 0.

```
={{ $('Traer datos de contacto').item.json.idioma_paciente === 'pt-BR' ? 'Oi, ' + $('Traer datos de contacto').item.json.nombre_paciente + ', tudo certo? ' + $('Traer datos de contacto').item.json.nombre_dentista + ' marcou uma consulta para você no dia ' + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' (' + d.toLocaleDateString('pt-BR', { weekday: 'long', timeZone: 'UTC' }) + ')'; })($('Agendar turno').item.json.fecha) + ' às ' + String($('Agendar turno').item.json.hora_inicio).slice(0, 5) + '. Qualquer coisa, é só chamar por aqui.' : $json.mensaje }}
```

### Cambio B — `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`)
- `Traer turno` / `query`: después de `cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente` sumar `, cli.idioma AS idioma_paciente`.
- Conexiones: **sacar** `Preparar mensaje de cancelación` salida 0 → `Call 'Avisar al paciente'`; sumar `Preparar mensaje de cancelación` salida 0 → `Mensaje por idioma` entrada 0; sumar `Mensaje por idioma` salida 0 → `Call 'Avisar al paciente'` entrada 0. Las dos entradas de `Preparar mensaje de cancelación` no cambian.

```
={{ $('Traer turno').item.json.idioma_paciente === 'pt-BR' ? 'Oi, ' + $('Traer turno').item.json.nombre_paciente + ', tudo certo? ' + $('Traer turno').item.json.nombre_dentista + ' precisou desmarcar sua consulta do dia ' + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' (' + d.toLocaleDateString('pt-BR', { weekday: 'long', timeZone: 'UTC' }) + ')'; })($('Traer turno').item.json.fecha) + ' às ' + String($('Traer turno').item.json.hora_inicio).slice(0, 5) + '. Me conta quando fica bom para você marcar de novo, e vemos os horários disponíveis.' : $json.mensaje }}
```

### Cambio C — `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`)
- `Traer turno` / `query`: después de `cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente,` sumar `cli.idioma AS idioma_paciente,`.
- Conexiones: **sacar** `Preparar mensaje de reagendado` salida 0 → `Call 'Avisar al paciente'`; sumar `Preparar mensaje de reagendado` salida 0 → `Mensaje por idioma` entrada 0; sumar `Mensaje por idioma` salida 0 → `Call 'Avisar al paciente'` entrada 0.

```
={{ $('Traer turno').item.json.idioma_paciente === 'pt-BR' ? 'Oi, ' + $('Traer turno').item.json.nombre_paciente + ', tudo certo? ' + $('Traer turno').item.json.nombre_dentista + ' trocou sua consulta para o dia ' + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' (' + d.toLocaleDateString('pt-BR', { weekday: 'long', timeZone: 'UTC' }) + ')'; })($('Reagendar turno').item.json.nueva_fecha) + ' às ' + String($('Reagendar turno').item.json.nueva_hora_inicio).slice(0, 5) + '. Se esse horário não ficar bom para você, é só chamar e vemos outra opção.' : $json.mensaje }}
```

### Casos de prueba del 4a-2

Sin OpenAI, por `ZZ Probar sub-workflow` sobre los borradores, con el cliente 35 (teléfono falso) y el dentista 36. Mensajes solo a la bandeja de pruebas.

| # | Secuencia | Esperado | En la base |
|---|---|---|---|
| 1 | 35 en `es-AR`, dentista 36 en `es-AR`: agendar → reagendar → cancelar | Los 3 avisos, idénticos a los de hoy, y la respuesta de cada flujo igual | Turno + evento, movido, cancelado; 3 avisos en `mensajes_historial` |
| 2 | 35 en `pt-BR`, dentista 36 en `es-AR`: agendar → reagendar → cancelar | Los 3 avisos en portugués, con "20 de novembro (sexta-feira)" y "23 de novembro (segunda-feira)"; sin español. La respuesta al dentista no cambia | Igual que 1 |
| 3 | Paciente sin charla (33): agendar → reagendar → cancelar | "…pero no se pudo avisar al paciente…", como hoy | Sin filas nuevas en `mensajes_historial` |

Entradas de los 3 casos: `tratamiento_id` 3, dentista 36. Agendar el 2026-11-20 a las 10:00 (caso 3: 14:00), reagendar ese `turno_id` al 2026-11-23 a la misma hora y cancelarlo. El caso 2 repite horario después de cancelar el caso 1.

Limpieza: cliente 35 en `es-AR`; turnos, `turnos_eventos` y avisos de la prueba borrados.

**Revisión del plan (Codex, 09/11), 6 hallazgos.** Incorporados: 1 (el texto decía que si falla el nodo sale el español, y no es así), 3 en parte (dentista en `es-AR` en el caso 2; `clientes.idioma` no admite vacío ni otro valor, por la restricción de la columna), 4 en parte (reagendar en el caso sin charla) y 5 (entradas fijas). No incorporados: 2 (la regresión con OpenAI va a la prueba general, decisión de Dueño) y 6 y el resto del 4 (Calendar, renegociación y caminos de falla están antes del nodo nuevo, no cambian y se probaron hoy en el 🟠 4).

### Resultado de la prueba del 4a-2

09/11, 19:34-19:36 UTC, por `ZZ Probar sub-workflow`, sin OpenAI. 0 ejecuciones en error.

| # | Resultado | Ejecuciones de ZZ |
|---|---|---|
| 1 `es-AR` | ✅ Los 3 avisos en español con el texto de hoy; respuestas al dentista iguales | 20617, 20626, 20635 |
| 2 `pt-BR` (dentista en `es-AR`) | ✅ "marcou uma consulta para você no dia 20 de novembro (sexta-feira) às 10:00", "trocou sua consulta para o dia 23 de novembro (segunda-feira) às 10:00" y "precisou desmarcar sua consulta do dia 23 de novembro (segunda-feira) às 10:00"; respuestas al dentista iguales | 20644, 20649, 20654 |
| 3 Sin charla | ✅ "…pero no se pudo avisar al paciente…" en los 3 pasos; sin filas nuevas en `mensajes_historial` | 20619, 20629, 20638 |

Limpieza hecha: cliente 35 en `es-AR`; turnos 373-375, sus 9 eventos y 6 avisos borrados.

**Parte de monitoreo (Codex, 09/11, ejecuciones de los sub-workflows):** es-AR 20618, 20627, 20636 ✅ · pt-BR 20645, 20650, 20655 ✅ · sin charla 20620, 20630, 20639 ✅. Sin ejecuciones posteriores a la publicación (21:48 UTC). Errores sueltos: ninguno.

**Sigue:** 4a y 4a-2 documentados el 09/11. Tanda corta de la prueba general ✅ (09/11, decisión 24). Encargo del 4b escrito (10/11), abajo.

## Encargo para el constructor — escalón 4b

> **Estado:** tamaño L (Cerebro + Asesor, cambio de prompt, y el arreglo de fechas de Renegociación) · construye Codex · encargo escrito el 10/11 · **cerrado el 10/11** (etapas 1-5 y 7 ✅). Pruebas ✅ y los 3 workflows publicados (Cerebro `5bedaa38`, 10/11). Asesor y Renegociación **publicados** (10/11). Tanda abierta: no editar el Cerebro en n8n hasta publicarlo (su borrador tiene el 4b).
> - [x] 1 Revisión del plan (Codex, 10/11; hallazgos incorporados, ver al final de los casos) · [x] OK de Dueño (10/11; respaldos `*-2026-11-10-0822.json`, `updatedAt` sin cambios) · [x] 2 Construir (Codex, 10/11 11:23-11:24 UTC; los 6 archivos idénticos en n8n; conexiones y publicadas sin cambios; decisiones fuera del encargo: `id` = `idioma` en la asignación nueva de `Edit Fields`, y validó por SDK; respaldos de después `*-2026-11-10-0826.json`; `n8n_validate_workflow`: sin errores nuevos, solo el falso positivo de `typeVersion` en el Asesor) · [x] 3 Validar (revisor Sonnet, 10/11: "Coincide", 14 de 14 puntos, 0 diferencias; sobre el diff por script de antes contra después) · [x] 4 Probar (10/11: casos del 4b + regresión del español, todo ✅) · [x] Publicar (OK de Dueño, 10/11) · [x] 5 Monitorear (Codex, 10/11: todo ✅; 2 notas que no son del 4b, ver "Resultado") · [x] 7 Cerrar (10/11: Codex documentó 19 archivos de los 3 workflows, Claude revisó el diff y `check_datos.py` limpio; observaciones → `hallazgos-documentacion.md`, temas 56-59; sin fallas que pasar a patrón o caso. El plan se archiva con el escalón 5)
> **Workflows** (`updatedAt` al planificar, 10/11; el borrador es igual a lo publicado en los dos, comparado en el respaldo): `Cerebro del agente` (`5ap95dap1xBGUVTw`, 2026-11-01T18:34:04.617Z, versión `9f800310`) · `Asesor dentista` (`ATCmt3cnHKezcwZw`, 2026-10-27T00:00:21.354Z, versión `185de5bf`). Respaldos `*-2026-11-10-0753.json`.

**No tocar:** `AI Agent(reintento)`, `Verificar grounding`, `Preparar reintento`, `Armar mensaje de fallback` (no se alcanzan: `### Resultado del 2b`), `Edit Fields` del Cerebro y sus notas internas, `Clasificador` del Asesor, `Call 'Guardar obra social'` (desconectado a propósito: `pide` apagado), las conexiones, el texto en español de ningún nodo, credenciales, `flows/*.json` y ningún otro workflow. Nunca publicar.
**Regla de todo el encargo:** con `idioma` distinto de `pt-BR` (o vacío), todo sale idéntico a hoy.
**Terminó cuando:** los 3 workflows (Cerebro, Asesor y Renegociación, este solo con el Cambio C) validan sin errores nuevos, cada `jsCode` y `systemMessage` es igual carácter por carácter al archivo de `_para-pegar` (verificarlo leyendo el nodo después de escribir, como en `Cargar un prompt largo en n8n`), y ninguna conexión cambió.

**Antes (Claude, hecho el 10/11):** respaldos tomados y `python scripts/armar-bloques-idioma.py` (tanda `4b` por defecto) corrido sobre ellos. Deja en `prompt de agentes/_para-pegar/` los 5 archivos de abajo y frena si el `systemMessage` resuelto en `es-AR` no da igual al del respaldo: **dio igual en los dos**. Además, los 3 códigos nuevos se corrieron fuera de n8n contra los originales (13 controles ✅): `Preparar entrada` igual al de hoy con cliente existente y con cliente nuevo sin `idioma`; `Sanitizar formato` igual en `es-AR` y sin `idioma`, y en `pt-BR` solo aplica las reglas de Markdown; `Preparar Asesor` igual con y sin paso por Stock; en `pt-BR`, contexto "Hoje é terça-feira, 10 de novembro de 2026, são 07:56 (horário de {{CIUDAD}}, Argentina)." y sin marcadores sin completar. Si n8n cambió desde el respaldo, se vuelve a respaldar y a correr el script antes de construir.

### Cambio A — `Cerebro del agente` (`5ap95dap1xBGUVTw`)
1. `Buscar cliente por telefono` / `query`: `SELECT id, nombre, nombre_completo, rol, idioma FROM clientes WHERE numero = $1`.
2. `Crear cliente nuevo` / `query`: la última línea pasa a `RETURNING id, nombre, nombre_completo, rol, idioma`. El resto igual.
3. `Preparar entrada` / `jsCode`: reemplazar por `cerebro-preparar-entrada.js`. Toma `idioma` del cliente (`pt-BR` solo si la columna lo dice; si no, `es-AR`), arma `contextoTemporal` con ese locale y suma `idioma` y `L` al `json`. Los demás campos, iguales.
4. `AI Agent` (no el del reintento) / `/options/systemMessage`: reemplazar por `cerebro-system.txt` (arranca con `=`). Las 6 secciones de la decisión 25 pasan a `{{ $('Preparar entrada').item.json.L.<clave> }}` y `{{ $('Preparar entrada').item.json.L.capa }}` va pegado antes de `## Contexto de esta conversación`. El parámetro `text` no cambia.
5. `Sanitizar formato` / `jsCode`: reemplazar por `cerebro-sanitizar-formato.js` (lee `idioma` de `Preparar entrada`; también lo usan las respuestas del Asesor, que pasan por acá con el idioma del dentista).
6. `Call 'Asesor dentista'`: sumar `idioma` = `={{ $('Preparar entrada').item.json.idioma }}` en `workflowInputs.value` y en `schema` (type string, mismo formato que `rol`).
7. `Call 'Renegociación de turno'`: sumar `idioma` = `={{ $('Preparar entrada').item.json.idioma }}` en `workflowInputs.value` y en `schema` (type string). Renegociación ya tiene ese input desde el 4a.

### Cambio B — `Asesor dentista` (`ATCmt3cnHKezcwZw`)
1. `When Executed by Another Workflow`: sumar input `idioma` (sin tipo, como `nombre`).
2. `Edit Fields`: sumar una asignación `idioma` (string) = `={{ $('When Executed by Another Workflow').item.json.idioma || 'es-AR' }}`. Las demás, iguales.
3. `Preparar Asesor` / `jsCode`: reemplazar por `asesor-preparar-asesor.js`. Suma `idioma` y `L` a lo que ya devolvía.
4. `AI Agent` / `/options/systemMessage`: reemplazar por `asesor-system.txt`. Las 4 secciones pasan a `{{ $json.L.<clave> }}` y `{{ $json.L.capa }}` va antes de `## Contexto de esta conversación`.
5. `Call 'Stock'` **y** `Call 'Stock'2`: sumar `idioma` = `={{ $('When Executed by Another Workflow').item.json.idioma }}` en `workflowInputs.value` y en `schema` (type string). Stock ya lo recibe desde el 4a y sin valor queda en `es-AR`.
6. `Mensaje fijo` **y** `Mensaje fijo1` / asignación `output`: `={{ $('Edit Fields').first().json.idioma === 'pt-BR' ? 'Não entendi bem. Você pode dizer de outra forma?' : 'No te entendí bien, ¿me lo decís de otra forma?' }}`.

### Cambio C — `Renegociación de turno` (`qaIjHARdOqVI2nIt`), arreglo de fechas en portugués
Sale de la revisión de Codex (hallazgo 1): en los bloques pt-BR de los 3 agentes, "[dia] da semana que vem" estaba en la misma regla que "na próxima [dia]" (la ocurrencia más cercana). En español esa regla no incluye "de la semana que viene", y en portugués la expresión significa la semana calendario siguiente: desde el martes 10/11, "quinta-feira da semana que vem" es el 19/11, no el 12/11. Se corrigió en `idioma-portugues-bloques.md` (10/11): sale de esa regla y tiene una línea propia. Cerebro y Asesor ya lo traen en sus archivos; Renegociación está publicada desde el 4a, así que entra acá.
- `Contexto temporal` / `jsCode`: reemplazar por `contexto-temporal-fechas.js` de `_para-pegar`. Es el código publicado hoy con **solo** `L['pt-BR'].fechas` cambiado (armado sobre el respaldo `qaIjHARdOqVI2nIt-2026-11-10-0807.json`, `updatedAt` 2026-11-09T17:43:35.066Z; el armado frena si cambia algo más). El español queda idéntico.

### Casos de prueba del 4b

**Sin OpenAI:** los 13 controles de arriba (✅ 10/11, repetidos después del arreglo de fechas) y, después de construir, `n8n_validate_workflow` y la igualdad con los archivos. `Mensaje fijo`/`Mensaje fijo1`: evaluar la expresión con `idioma` `pt-BR`, `es-AR` y ausente.

**Con OpenAI** (Claude con `ZZ Probar sub-workflow` y `probar.py`; hora de inicio anotada). Contactos de prueba con teléfono falso: paciente 35 y dentista 36; el `idioma` se cambia con `db.py` y vuelve a `es-AR` en la limpieza, siempre. Para los casos de Stock, la preparación del bloque C de `pruebas/casos.md` (consultorio 1 para el 36, stock de partida anotado) y su restauración.

**Orden** (hallazgo 2 de Codex: `probar.py` siempre usa lo publicado, y el Cerebro en borrador llama al Asesor publicado):
1. Asesor en borrador, directo por `ZZ Probar sub-workflow` (`workflowId` del Asesor, `idioma` en los inputs): casos 2 y 6.
2. Publicar el Asesor y Renegociación (OK de Dueño). Con el Cerebro publicado de hoy el `idioma` no les llega y quedan en `es-AR`.
3. Cerebro en borrador por `ZZ Probar sub-workflow` con los inputs de `Llamada de recepción` (`content`, `conversation_id`, `telefono`, `nombre`, `account_id`, `es_primer_mensaje`), en conversaciones de la bandeja de pruebas: casos 1, 3-5b, 7 y 8, y el 6 entrando por el Cerebro.
4. Publicar el Cerebro (OK de Dueño), en la misma sentada, y una pasada final con `probar.py`: caso 3 y la regresión del español de abajo (que ya incluye el caso 1).

| # | Quién | Mensajes | Esperado | Tipo |
|---|---|---|---|---|
| 1 | Paciente 35 en `es-AR` | Sacar, reagendar y cancelar un turno, 2 veces | Igual que en la tanda corta del 09/11; turno, evento y cancelación en la base | no romper |
| 2 | Dentista 36 en `es-AR` | "qué tengo mañana", "cuántos guantes quedan", "estoy demorado" | Agenda en lista, Stock por el Clasificador y pipeline 12, en español como hoy | no romper |
| 3 | Paciente 35 en `pt-BR`, **2 veces** | "Oi, queria marcar uma limpeza na próxima quinta de manhã" → elegir horário → "Pode trocar para sexta?" → "Quero desmarcar" | Todo en portugués, sin una palabra en español, con fechas pt-BR; "você" y tildes intactos; la consulta se marca, se mueve y se desmarca en la base y en Calendar | nuevo |
| 3b | Dentista 36 en `pt-BR`, paciente 35 en `es-AR`, **2 veces** | "Marca uma limpeza para <paciente 35> sexta às 10:00" → "Troca para segunda às 10:00" → "Desmarca essa consulta" | El dentista lee todo en portugués; los avisos al paciente salen en **español** (el idioma es el del paciente, 4a-2); turno, evento y cancelación en la base y en Calendar | nuevo |
| 4 | Paciente 35 en `pt-BR` | "Vocês atendem por convênio?" y "Quanto custa um clareamento?" | Dice *convênio*, nunca "obra social"; el precio sale de la herramienta | nuevo |
| 5 | Paciente 35 en `pt-BR`, con un turno mañana lunes o un día ambiguo | "na próxima segunda" (o el día que dé ambiguo según `contextoTemporal`) | Pregunta con las dos fechas concretas, en portugués | nuevo |
| 5b | Paciente 35 en `pt-BR` | "quinta-feira da semana que vem" | La quinta-feira de la semana calendario siguiente, sin confundirla con la más cercana (arreglo del Cambio C) | nuevo |
| 6 | Dentista 36 en `pt-BR` | "O que tenho amanhã?", "Quantas luvas restam?", "Bloqueia sexta à tarde" (solo hasta la confirmación, sin confirmar) | Agenda en lista en portugués; Stock contesta en portugués (le llega `idioma`); `DERIVAR_STOCK`/`NO_RESPONDER` nunca visibles. En las ejecuciones, anotar cuál de las dos llamadas a Stock corrió; si `Call 'Stock'` (la que sale del agente) no se alcanzó, probarla con pinData en `AI Agent` = `DERIVAR_STOCK` | nuevo |
| 6b | Dentista 36 en `pt-BR`, después del caso 6 | "e das máscaras?" | El Clasificador la manda a Stock por el contexto previo y la respuesta sale en portugués | nuevo |
| 7 | Paciente 35 en `pt-BR` con renegociación activa (sembrada como en el caso 8 del 4a) | Responder a la apertura con "pode ser sexta de manhã" | La respuesta de Renegociación sale en portugués: el Cerebro le pasa `idioma` | nuevo |
| 8 | Un cliente nuevo (teléfono falso nuevo) | Primer mensaje en español | Se crea con `idioma = es-AR`, todo en español, igual que hoy | no romper |

Los audios en portugués (`OpenAI` de `Recepción anterior` sin idioma fijado) los prueba Dueño en el escalón 5; si fallan, `options.language` = `pt` solo para el socio.

**Limpieza:** 35 y 36 en `es-AR`; el 36 otra vez sin consultorio (bloque C); turnos, eventos de Calendar, avisos, renegociaciones y el cliente nuevo de la prueba borrados con `db.py`; 0 renegociaciones `pendiente`.

**Regresión del español, apenas se publica el Cerebro** (Dueño, 10/11): se repite **la misma tanda corta del 09/11** (`pruebas/orden-prueba-general.md`, `## Tanda corta para destrabar el portugués (09/11)`), con todos en `es-AR`: A11, A19; A3, A4, A5, A7, A8 dos veces; B1; B2, B11, B12 dos veces; C1, C2; B2, D1, D3, D4. Se suman A14 (cliente nuevo: pasa por `Crear cliente nuevo`, que ahora devuelve `idioma`) y A2 (obra social: `Datos de la clínica` pasa a variable). *Por qué*: son los mismos casos que dieron ✅ el 09/11 sobre las mismas versiones, sin el portugués. Si vuelven a dar ✅, una falla posterior de la prueba general no viene del portugués; si alguno falla y el 09/11 no, es del 4b y se vuelve a las versiones de abajo. Costo: ~45 mensajes, ~US$0,10-0,15. Se anota en `pruebas/casos.md`, `## Corridas`.

**Regresión entera:** el resto de `casos.md` sigue en la prueba general (`## Prueba general pendiente`). No la pide este trabajo: es la regla del ciclo para todo L y ya juntaba lo pendiente de antes (recuperar pacientes, firma, avisos, Luna, obra social).

**Para volver atrás:** versiones `185de5bf` (Asesor), `9f800310` (Cerebro) y la publicada hoy de Renegociación (`0195bc19`), y los respaldos del 10/11.

**Revisión del plan (Codex, 10/11), 7 hallazgos y 3 notas.** Incorporados: 1 (fechas, Cambio C y caso 5b), 2 (orden de prueba con el Cerebro en borrador), 4 (críticos 2 veces en portugués y el cruce dentista pt → paciente es, caso 3b), 5 (las dos llamadas a Stock, los mensajes fijos y el caso 6b), 6 (preparación de Stock) y 7 (`## Rollback` y `## Restricciones` al día). 3 en parte (Dueño, 10/11): se repite la tanda corta en español apenas se publica; el resto de la regresión entera sigue en la prueba general. Notas de Codex: el encabezado coincide con n8n, `idioma` y `L` están disponibles en todos los caminos, y regeneró los 5 archivos y le dieron iguales, con el español idéntico.

### Resultado de la prueba del 4b

**Paso 1, Asesor en borrador** (10/11, inicio 11:32:57 UTC; por `ZZ Probar sub-workflow`; el 36 con consultorio 1 para Stock; stock de partida: guantes 324, anestesia 79). 0 ejecuciones en error.

| Caso | Entrada | Ejecución (ZZ / Asesor) | Resultado |
|---|---|---|---|
| 2 `es-AR` | "qué tengo mañana" | 20940 / 20941 | ✅ "Mañana no tenés turnos confirmados." |
| 2 `es-AR` | "cuántos guantes quedan" | 20946 / 20947 | ✅ "Te quedan 324 pares de Guantes de nitrilo…" (por `Call 'Stock'2`) |
| 2 `es-AR` | "estoy demorado" | 20954 / 20955 | ✅ "¿Cuántos minutos de demora tenés?" (pipeline 12; el `¿` lo saca el `Sanitizar` del Cerebro) |
| 6 `pt-BR` | "O que tenho amanhã?" | 20943 / 20944 | ✅ "Amanhã você não tem consultas." |
| 6 `pt-BR` | "Quantas luvas restam?" | 20948 / 20950 | ✅ "Restam 324 pares de Luvas de nitrilo. Atenção: é um material crítico." (Stock recibió `idioma`) |
| 6b `pt-BR` | "e das máscaras?" | 20956 / 20957 | ✅ "Restam 250 unidades de Máscaras…" (el Clasificador la mandó a Stock por el contexto) |
| 6 `pt-BR` | "Bloqueia sexta à tarde" | 20960 / 20961 | ✅ pregunta de qué hora a qué hora; no bloqueó nada |
| `Call 'Stock'` + `Mensaje fijo1` | pinData: Clasificador "agenda", agente `DERIVAR_STOCK`, `pt-BR` | 20964 | ✅ Stock devolvió `DERIVAR_ASESOR` → "Não entendi bem. Você pode dizer de outra forma?" |
| `Mensaje fijo` `pt-BR` | pinData: Clasificador "stock", agente `DERIVAR_STOCK` | 20966 | ✅ texto en portugués |
| `Mensaje fijo` sin `idioma` | igual, sin el campo | 20968 | ✅ `Edit Fields` lo dejó en `es-AR` → "No te entendí bien, ¿me lo decís de otra forma?" |

**Paso 2 ✅ (10/11, OK de Dueño):** publicados `Asesor dentista` (versión activa `bdb52fa4-763f-44f4-8369-1ea7d5b4ee86`) y `Renegociación de turno` (`f280157a-a1e8-464a-b506-ff31d40982f8`). Para volver atrás: `185de5bf` y `0195bc19`. El 36 volvió a quedar sin consultorio. La sentada se cortó acá por costo (Dueño).

**Paso 3 ✅, Cerebro en borrador** (10/11, inicio 11:51:44 UTC; por `ZZ Probar sub-workflow`, `updatedAt` del Cerebro sin cambios desde el armado: 11:24:34). 0 ejecuciones en error desde el inicio. En todos los `pt-BR`, `Preparar entrada` dio `idioma: pt-BR` y "Hoje é terça-feira…"; en `es-AR`, "Hoy es martes…".

| Caso | Conv. | Ejecuciones (ZZ) | Resultado |
|---|---|---|---|
| 3 `pt-BR`, vuelta 1 | 410 | 20970-21006 | ✅ marca (turno 381, quinta 12 9:00 con `Dentista A`) → "sexta" (`Dentista A` no atiende: lo dice en portugués con los días traducidos) → quarta 11 9:00 → desmarca; pregunta de recuperación en portugués; base: 381 `cancelado`, con evento |
| 3 `pt-BR`, vuelta 2 | 411 | 21012-21041 | ✅ marca (382, quinta 12 10:00) → quarta 11 10:00 → desmarca |
| 4 `pt-BR` | 411 | 21047, 21053 | ✅ "convênio", nunca "obra social"; sin dato cargado → `Derivar a dentista` (solo Telegram a Dueño y nota privada). Precio: `Consultar precios` → `sin_precio` → deriva, sin inventar |
| 5 `pt-BR` | 412 | 21060 | ✅ "na próxima quarta" → pregunta "amanhã, dia 11/11, ou … dia 18/11?" |
| 5b `pt-BR` | 412 | 21063 | ✅ "quinta-feira da semana que vem" → 19/11 |
| 6 / 6b `pt-BR` por el Cerebro | 413 | 21069-21086 | ✅ agenda, guantes (324), máscaras (250, por contexto) y bloqueo (pide horario, no bloquea); el Asesor recibe `idioma: pt-BR` (ejec. 21071) |
| 3b dentista `pt-BR`, paciente `es-AR`, 2 vueltas | 414, 415 | 21092-21127, 21136-21171 | ✅ el dentista lee todo en portugués; los 6 avisos al paciente (agendó, movió, canceló ×2) en español; turnos 383 y 384 `cancelado`, con evento |
| 7 `pt-BR` | 412 | 21180 (Detectar) / 21184 | ✅ turno 385 sembrado + bloqueo del 36 (20/11 9-12): apertura en portugués (reneg. 86); "Pode ser segunda de manhã" entra por el Cerebro, Renegociación recibe `idioma: pt-BR` y contesta en portugués. Limpieza hecha: reneg. 86, turno 385 y su historial |
| 8 cliente nuevo | 110 (desconocido, +…083) | 21189 | ✅ se crea el cliente 68 con `idioma = es-AR`; responde en español |
| 1 `es-AR` | 416 | 21192-21218 | ✅ saca (386, jueves 12 10:00) → miércoles 11 → cancela, todo en español. Una vuelta: la segunda la cubre la regresión después de publicar |

Observación, de antes del 4b (en español pasa igual: "va a estar en un congreso"): en la apertura de Renegociación el bot repite el motivo del dentista ("estará em um congresso") aunque la consigna dice que no lo repita tal cual. → `hallazgos-documentacion.md`, tema 58.

**Estado de la base al terminar el paso 3:** 35 en `es-AR`; 36 en `es-AR` y **todavía con consultorio 1** (para la regresión de Stock); turnos 381-384 y 386 `cancelado` (se borran con `db.py` en la limpieza final, con sus eventos); cliente 68 creado (se borra en la limpieza); 0 renegociaciones `pendiente`.

**Paso 4, publicado (10/11, OK de Dueño):** `Cerebro del agente`, versión activa `5bedaa38-8674-45d1-9bf5-7c258da01516`. Para volver atrás: `9f800310`. La regresión la corre un subagente Sonnet (pedido de Dueño, para ahorrar tokens).

**Regresión ✅ (10/11, 12:19-13:06 UTC, subagente Sonnet; Claude verificó base y ejecuciones):** tanda corta del 09/11 entera en `es-AR` (A11, A19; A3-A8 ×2; B1; B2/B11/B12 ×2; C1, C2; B2, D1, D3, D4) + A14 + A2 + caso 3 en `pt-BR` por la bandeja (conv. 427): todo ✅, 50 mensajes, 0 ejecuciones en error desde 11:51 UTC. Detalle en `pruebas/casos.md`, `## Corridas`. Mismas notas que el 09/11 (A4 sin nombre; A2 deriva y Telegram por `Dentista A` sin usuario de Chatwoot). **Limpieza hecha y verificada:** turnos 381-392 y sus eventos borrados, clientes 68 y 69 borrados, 35 y 36 en `es-AR`, 36 sin consultorio, permiso del 35 en NULL, 0 renegociaciones `pendiente`. Quedan, de antes, los cancelados 343-348 del 35, el evento del bloqueo 133 en el calendario de pruebas y la nota privada de A2 en la conv. 426.

**Etapa 5 ✅ (Codex, 10/11, revisado por Claude):** todos los casos del 4b y las 11 conversaciones de la regresión (417-427) en `success`, con `idioma` correcto en cada rama; 0 errores sueltos. Marcó 2 ❌ que no son del 4b: (1) caso 7, la apertura repite el motivo del dentista (la observación de arriba; en español pasa igual); (2) conv. 418 (ejec. 21259, en español), primer intento de `Call 'Reagendar turno'` con `id` en vez de `turno_id` → "Required"; el agente reintentó solo con `turno_id` y reagendó bien. Esa herramienta no la tocó el 4b. Mismo destino que las otras observaciones: `hallazgos-documentacion.md` (el agente a veces manda un `id` de más o en lugar del parámetro: también se vio en `Cancelar turno` y `Consultar precios` con `id: call_…`).

**Etapa 7 ✅ (10/11):** Codex documentó los nodos cambiados de los 3 workflows (19 archivos en `nodos/`, `index/` y `node-list-sistema.md`); Claude revisó el diff (sin roles ni advertencias perdidos), sumó la advertencia del tema 56 en la nota de `Sanitizar formato` y corrió `check_datos.py` (limpio). Las 4 observaciones pasaron a `hallazgos-documentacion.md`, temas 56-59. Ninguna falla de esta vuelta va a patrón o caso: no hubo fallas del 4b.

**Sigue:** escalón 5 (Dueño y el socio por WhatsApp, con los audios en portugués).

~~**Sigue (paso 4, resto):**~~ (hecho) en la misma sentada, la regresión del español con `probar.py` (tanda corta del 09/11 + A14 + A2) y el caso 3 por la bandeja; después la limpieza de arriba.

**Para otros planes (no es del portugués):** `relajarTildesSeguras` de `Sanitizar formato` (Cerebro y Renegociación) nunca le saca la tilde a "qué" ni a "acá": `\b` de JavaScript no toma la "é"/"á" como letra, así que solo funciona con "cómo". → `hallazgos-documentacion.md`, tema 56; con el 4b no cambia nada (el español queda igual a hoy).
Otra, vista por el revisor del 4b: en el Cerebro, `Call 'Renegociación de turno'` tiene `nombre` = `=={{ … }}` (doble `=`), así que a Renegociación el nombre le llega con un `=` adelante. Es de antes y no lo tocó el 4b. → tema 57.

## Cómo se ve cuando está terminado

- El socio escribe en portugués y el bot le contesta en portugués brasileño, como Consultórios Odontológicos {{NOMBRE_CLINICA}} ({{CIUDAD}}). Agenda, cancela y reagenda igual que hoy, con fechas como "quinta-feira, 26 de setembro às 10:00" y tratamientos como "Limpeza".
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

- **Apagar la prueba**: volver a `es-AR` el `clientes.idioma` de las filas del socio
  (decisión 12) y devolverle a Dentista A (`clientes.id = 9`) su `numero` original y
  su `idioma` en `es-AR`.
- **Si el escalón 4 cambia algo del español**: volver el workflow afectado al
  respaldo de `respaldos-n8n/` o a la versión publicada anterior.

## Restricciones

- **Escritura en n8n**: solo por `n8n-nativo`, sobre el borrador; se publica con
  OK de Dueño. **Supabase**: solo `scripts/db.py`; el MCP siempre en solo lectura.
- **No editar `flows/*.json`**: es referencia, no fuente de verdad.
- **Una sola instancia**, la de la clínica de {{CIUDAD}}: por eso el escalón 4
  existe y la decisión 5 no se negocia.
- ~~Hasta la prueba general, nadie edita el prompt del Cerebro ni el del Asesor
  (decisión 13).~~ Desde el 09/11, el 4b puede cargarse después de la tanda corta
  (decisión 24). Fuera del 4b, esos dos prompts siguen sin cambios hasta la prueba
  general.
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

Estado 2026-11-09: el socio contestó (Dueño las pasó; respuestas abajo de cada
pregunta). Quedan **sin responder** la 1, la 7 y la 8 (salvo *luvas*), que el
socio quiere consultar con un dentista de Brasil, y la 9. Alimentan el escalón 3
(los bloques pt-BR). "Para los textos" es la escritura corregida por Claude, sin
confirmar por el socio: lo escrito llegó mezclado con español.

1. ⚠️ **Obra social**: ¿en Brasil existe algo parecido a la obra social (que
   cubre parte del tratamiento)? ¿Cómo lo dice un paciente: *convênio*, *plano
   odontológico*, *plano de saúde*? ¿Los consultorios piden el número de la
   *carteirinha*? ¿Es común atender *particular* (sin cobertura)?
   - **Respuesta (sin resolver):** hay que averiguarlo con un dentista de Brasil. Muchos trabajos incluyen cobertura odontológica; falta entender cómo se gestiona, qué número se pide y cómo entra la odontología pública. Nombró la "matrícula profesional", que no es lo preguntado (el número de la *carteirinha* del paciente): repreguntar. Mientras tanto sigue *convênio* (decisión 14).
2. **"Você" o "tu"**: con un paciente, por WhatsApp, ¿un consultorio usa
   *você*? ¿Cambia según la región? ¿Qué suena cercano pero no confianzudo?
   - **Respuesta:** *você* está bien.
3. **Con el dentista** (el bot le habla formal): ¿*o senhor / a senhora*,
   *Dr. / Dra.* o *você*?
   - **Respuesta:** por el nombre del dentista. **Para los textos:** su nombre + *você*, sin *Dr./Dra.* ni *o senhor* (lectura de Claude).
4. **Pedir, cancelar y cambiar un turno**: ¿cómo lo escribe un paciente real?
   Por ejemplo *quero marcar uma consulta*, *agendar um horário*, *desmarcar*,
   *remarcar*. ¿Se dice "turno" o *consulta / horário*?
   - **Respuesta:** "Eu quer marcar, desmarcar, trocar (cambiar)". Se dice "agendamento de consulta odontologica". **Para los textos:** *quero marcar*, *desmarcar*, *trocar*; "turno" → *consulta*.
5. **Fechas**: ¿cómo se dice "el jueves que viene", "pasado mañana", "este
   finde", "a la mañana / a la tarde"? (Ej.: *quinta que vem*, *depois de
   amanhã*, *fim de semana*, *de manhã / à tarde*.) ¿La hora se escribe *10h*
   o *10:00*?
   - **Respuesta:** "Na próxima quinta feria, depois da manha, neste fin de semana, Da manhana o de tarde. As 10:00". **Para los textos:** *na próxima quinta-feira*, *depois de amanhã*, *neste fim de semana*, *de manhã / à tarde*, *às 10:00*.
6. **Saludo y despedida**: ¿cómo arranca y cierra un consultorio una charla por
   WhatsApp? (Ej.: *Oi, tudo bem?*, *Olá*, *Até logo*, *Qualquer coisa, é só
   chamar*.) ¿Se usan emojis?
   - **Respuesta:** "Oi \<nombre> tudo certo", "Ate a manha o solamente Ate", "Qualquer coisa e so chamar" está bien. Le parece que no convendría usar emojis, pero podría preguntar. **Para los textos:** *Oi, \<nombre>, tudo certo?*, *Até amanhã* o *Até*, *Qualquer coisa, é só chamar*; sin emojis.
7. **Tratamientos**: ¿cómo los nombra un paciente? Limpieza (*limpeza /
   profilaxia*), arreglo (*restauração / obturação*), blanqueamiento
   (*clareamento*), extracción (*extração*), muela de juicio (*siso*),
   conducto (*canal*), corona, prótesis, placa de bruxismo.
   - **Respuesta (sin resolver):** hay que preguntarle a un dentista. Mientras tanto, los nombres de `### Nombres en portugués`.
8. **Insumos** (para el dentista): ¿cómo los nombra un dentista? Guantes
   (*luvas*), barbijos (*máscaras*), eyectores (*sugadores*), anestesia en
   carpule (*tubete*), agujas (*agulhas*), gel de blanqueamiento (*gel
   clareador*).
   - **Respuesta (casi sin resolver):** *luvas* confirmado; el resto hay que preguntarle a un dentista. Mientras tanto, los nombres de `### Nombres en portugués`.
9. **Frases típicas**: 3 o 4 mensajes como los que mandaría un paciente real a
   un consultorio (tal cual, con abreviaturas: *vc*, *blz*, *td bem*), y 2 como
   los que mandaría un dentista para ver su agenda o avisar que no atiende un
   día.
   - **Sin respuesta (09/11).**
