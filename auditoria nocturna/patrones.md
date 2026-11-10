# Auditoría nocturna — patrones de falla y decisiones intencionales

Lista de control para los lectores de la auditoría nocturna
(`instrucciones.md`). Sale de las fallas reales encontradas al documentar el
sistema (temas 1–22 de `today's plan/hallazgos-documentacion.md` y
`hallazgos-auditoria-final.md`).

**También la usa la etapa 3 (Validar) del "Ciclo de trabajo"** (AGENTS.md):
el revisor revisa cada workflow tocado contra esta lista antes de probarlo. Es
la única lista de errores típicos del proyecto; no se arma otra.

**Mantenimiento**: cuando se arregla un hallazgo de un patrón nuevo, sumar el
patrón acá. Lo mismo en la etapa 7 (Cerrar y aprender): toda falla que se
pueda ver leyendo el workflow termina como patrón nuevo. Cuando se toma una decisión que a un auditor externo le parecería
un bug, sumarla a "Decisiones intencionales".

## Patrones de falla

### Respuestas que no llegan
1. **Consulta sin `alwaysOutputData` seguida de If/Code.** Con 0 filas, n8n
   corta la rama: el sub-workflow no devuelve nada, el agente recibe "The
   workflow did not return a response" y le dice al paciente "error del
   sistema". Ya pasó más de 4 veces. El arreglo estándar es
   `alwaysOutputData: true`, un If que pregunte si vino un dato real y una
   respuesta explícita (`{ ok: false, motivo: ... }`). 6ª vez (03/10, tema 1):
   `Traer turno` de Cancelar/Reagendar (paciente y dentista); pasa cuando el
   turno deja de estar vigente entre que el bot lo muestra y el "sí". Ojo: la
   rama "no encontrado" ya existía y nunca recibía datos. Al revisar, mirar si
   hay una rama falsa armada detrás de un If que nunca recibe ítems.
2. **`alwaysOutputData` con 0 filas manda `{}`.** Un Code que hace
   `new Date($json.campo)` sin guarda tira "Invalid time value".
3. **Salida de un If o Switch sin nada conectado** en un sub-workflow que
   llama un agente: mismo efecto que el 1.
4. **Cadena de aviso o historial sin `onError: continueRegularOutput`.** Si
   falla un aviso (Telegram, Chatwoot, historial) que corre en paralelo a la
   respuesta de éxito, el sub-workflow entero falla y el bot dice "no se pudo"
   aunque el turno sí se agendó o canceló.
5. **Tool-workflow cuya última salida no es la respuesta que el agente
   espera** (ej. termina en un nodo de aviso en vez de en el resultado).
   Variante (temas 50/54, 20/10): con una salida que se abre en **ramas
   paralelas**, n8n (`executionOrder: v1`) corre primero la de más arriba en
   el lienzo y devuelve lo de la última que corrió. Mover un nodo de lugar
   cambia lo que recibe el agente; tres workflows andaban "de casualidad" por
   la posición. Arreglo estándar: todo en serie, con el `Responder…` como
   último nodo de cada camino (y la cadena de aviso con `onError`, patrón 4).
   Al revisar: buscar una salida con dos o más conexiones en un tool-workflow.

### Crons y corridas en lote
6. **Un ítem con 0 resultados corta la corrida entera**: las filas
   siguientes del lote no se procesan y, si el estado ya cambió, no se
   reintentan nunca.
7. **Cron sin `settings.errorWorkflow`** apuntando a "Notificación de error"
   (`GauPCQRT2vpzfG9C`): si falla de noche, nadie se entera.
8. **Nodo sin `onError` dentro de un loop por dentista**: un fallo con uno
   corta a todos los demás.
9. **If que corre por ítem** donde se esperaba una vez por lote (ej. un aviso
   repetido por cada insumo).
34. **Nodo con `alwaysOutputData` y salida de error dentro de un loop**: si
   falla, el ítem sale por las dos salidas (el error y un ítem vacío por la
   normal). Si las dos vuelven al `Loop Over Items`, el loop recibe una vuelta
   de más por cada falla. Hoy no repite ni saltea ítems, pero los avisos
   llegan cruzados, y si la rama normal hace algo con el ítem vacío, lo hace
   también en las fallas. Visto en `Enviar recordatorios de turnos`
   (`Reservar aviso`, ejec. 14634, 16/10). Revisar qué hace la rama normal
   con `{}`.

### Referencias y copias
10. **`$('Nombre de nodo')` que nombra un nodo inexistente en ese workflow**
    (típico al copiar un workflow o renombrar un nodo: `Loop Over Items` vs.
    `Loop Over Items1`).
11. **Descripción de una tool copiada de otro agente**: le pide usar
    herramientas que ese agente no tiene.
12. **Clones paciente/dentista que divergen**: una guarda, un filtro o un
    cruce presente en uno y ausente en el otro.
13. **Cadena armada pero desconectada** (código muerto que parece activo).
14. **Prompt o parámetro distinto de lo que dicen los planes o las notas**
    (`reasoningEffort`, versión del prompt, pipelines).
32. **Campo que empieza con `="` sin `{{ }}`**: n8n no lo evalúa y lo manda
    como texto literal, con los `$('…')` adentro. Si además el nombre de un
    nodo quedó partido en dos renglones, la referencia no existe. Visto en
    `content` de `Call 'Renegociación de turno'` (`Detectar turnos
    afectados`): el paciente recibía el aviso sin fecha ni hora (tema 44,
    arreglado el 11/10 en la tanda de Renegociación). Al revisar, buscar
    `="` en parámetros de texto y confirmar que cada uno sea `={{ … }}`.
33. **Envío de mensajes partidos con la espera en paralelo dentro de un
    loop**: `Esperar N segundos` sale a la vez hacia `Loop Over Items` y hacia
    `HTTP Request`, así que los mensajes llegan en cualquier orden. La espera
    tiene que ir en serie (`HTTP Request` → espera → `Loop Over Items`). Visto
    en el Cerebro (tema 28, tanda 3, 09/10) y en Renegociación (tanda de
    Renegociación, 11/10).
42. **Falso positivo: Code "una vez para todos" que devuelve 1 ítem antes de
    un `$('Loop…').item`.** Parece que pierde el enlace con el loop, pero n8n
    lo enlaza solo si todas sus entradas vienen del mismo ítem. Antes de
    reportarlo, mirar si las entradas pueden venir de ítems distintos y, si
    hay una ejecución, su `pairedItem`. Visto en `Agrupar insumos`, antes de
    `Enviar recuento` (🟠 7 de la auditoría del 26/10; ejec. 18183: 10
    insumos, `pairedItem: {item: 0}`, y los nodos siguientes corrieron bien).
43. **Falso positivo: hallazgo sacado de una foto vieja del workflow.** Antes
    de dar por bueno un hallazgo, comparar el `updatedAt` de la foto con el
    del workflow en n8n y, si cambió, releer el nodo. Visto en `Avisar demora
    a pacientes` (🟠 1 de la auditoría del 26/10): el `''::time` ya estaba
    arreglado en el borrador cuando se reportó.

### Fechas y horarios
15. **SQL sin `AT TIME ZONE`.** n8n corre en hora de Nueva York y Supabase en
    UTC; la clínica está en hora de Argentina. Toda comparación con "ahora" o
    "hoy" tiene que pasar explícitamente a hora de la clínica.
16. **Superposición de turnos comparando solo `hora_inicio = X`**: no ve un
    turno que se pisa sin empezar a la misma hora.
17. **Día de la semana calculado con la zona equivocada** (`getDay()` del
    servidor en vez de la hora de la clínica).
27. **Fecha u hora de la base metida cruda en un texto para una persona**
    (`{{ $('Traer turno').item.json.fecha }}`). Una columna `date` llega como
    objeto `Date` a medianoche UTC: en un texto sale "Tue Oct 06 2026 00:00:00
    GMT+0000…", y `.slice()` sobre ella da error. Una `time` sale "11:00:00".
    Formato estándar: `toLocaleDateString('es-AR', { weekday: 'long', day:
    'numeric', month: 'long', timeZone: 'UTC' })` (sin convertir a hora de
    Argentina, que daría el día anterior) y la hora con `.slice(0, 5)`. Visto
    en los avisos del dentista (arreglado el 03/10,
    `Archivo/asesor dentista/planes/2026-10-03-fecha-en-avisos.md`).
40. **Cancelar (o cambiar) un turno sin mirar si ya pasó.** Si `Traer turno`
    solo pide `estado = 'confirmado'`, el paciente puede cancelar un turno de
    hoy cuya hora ya pasó: queda fuera del cierre del día y del stock, y se
    borra su evento de Calendar. Arreglo estándar: calcular en el `SELECT` si
    la hora del turno es posterior a "ahora" en hora de la clínica (patrón 15)
    y cortar con un mensaje antes del `UPDATE`, como hace Reagendar. **Ojo con
    quién más llama al workflow:** el sistema (`Vencer renegociaciones`, con
    `origen = 'sistema'`) y un turno con renegociación `pendiente` sí tienen
    que poder cancelar un turno ya pasado, porque es el registro verdadero de
    un turno afectado por un bloqueo. Al revisar un workflow que cancela o
    mueve turnos: buscar la condición de "turno futuro" y ver quiénes lo
    llaman. Visto en `Cancelar turno` (🟡 12 de la auditoría del 26/10,
    arreglado el 31/10, tanda 1 del triage).

### Datos y multi-clínica
18. **Falta filtro por `consultorio_id`**, o falta el cruce por consultorio
    compartido (dos dentistas, un sillón) al revalidar un horario.
19. **Escritura en `turnos` sin completar `modificado_por`** (lo exige el
    historial de turnos).
20. **Dos escrituras relacionadas en nodos separados, sin transacción**: si
    falla la segunda, quedan datos inconsistentes.
21. **Borrar antes de consultar** (ej. `Clear sheet` y después `SELECT`): si
    la consulta falla, queda vacío.
22. **Datos fijos que impiden sumar otra clínica**: IDs de planilla,
    calendario, consultorio o zona horaria escritos a mano.
23. **Números sin `::int` / `::float8` en el `SELECT`**: el agente recibe
    texto.
28. **`If` con `typeValidation: strict` sobre un ID de la base.** Las columnas
    `bigint` llegan de Postgres como texto (`"36"`), pero en una prueba manual
    o si otra consulta las devuelve como número, el `If` tira "Wrong type:
    '36' is a number but was expecting a string" y corta el flujo. Arreglo
    estándar: `looseTypeValidation: true` ("Convert types where required").
    Visto en `If: ¿turno existe?` de `Reagendar turno (dentista)` (tema 33,
    arreglado el 03/10). 2ª vez (08/10, tanda 2, Ronda 1): `¿existe turno
    error previo?` de los dos Agendar preguntaba "`$json.id` no vacío" con el
    operador de tipo **booleano**; con un turno `error` previo llegaba
    `"154"` y tiraba "is a string but was expecting a boolean" (sin turno
    previo llega `{}` y pasaba, por eso nunca se vio). Se arregló con operador
    `string` `notEmpty` sobre `{{ $json.id ? String($json.id) : '' }}`. Al
    revisar, mirar también que el **tipo del operador** coincida con el dato,
    no solo la validación estricta.
29. **Función `SECURITY DEFINER` en `public` con `EXECUTE` para `PUBLIC`,
    `anon` o `authenticated`**: se puede llamar por la API de Supabase sin
    login. Arreglo estándar: `revoke … from anon, authenticated, public` y
    `grant` explícito a los roles que escriben (`n8n_app`, `claude_pruebas`).
    En las de trigger, no cambiar a `SECURITY INVOKER`. Se ve con
    `get_advisors` (lints 0028/0029). Tema 31, arreglado el 03/10.
24. **Datos personales que se le devuelven al agente sin necesidad**
    (teléfono, email).
36. **Nodo Postgres sin reintento.** La red entre el VPS de n8n y el pooler
    de Supabase tiene microcortes de pocos segundos (`ECONNRESET`, "socket
    disconnected before secure TLS connection"): sin reintento, el primer
    corte tira la ejecución, y en un mensaje de paciente el mensaje se pierde
    sin aviso. Arreglo estándar: `retryOnFail: true`, `maxTries: 3`,
    `waitBetweenTries: 3000`, **sin** `connectionTimeout` (con 10 s no
    conectaba). Va en lecturas, historial y `UPDATE`/`DELETE` que dejan un
    valor fijo. **No** va en los `INSERT` de registros de negocio, en lo que
    suma o resta stock, ni en un `UPDATE` con guarda de estado cuyo
    `RETURNING` decide la rama siguiente (si la base guardó y se perdió la
    respuesta, el reintento devuelve 0 filas). Tampoco en `Postgres Chat
    Memory`: n8n no reintenta sub-nodos. Al revisar un nodo Postgres nuevo,
    mirar que lleve el reintento o que caiga en una de esas excepciones.
    Tema 49 (16/10, `Archivo/base de datos/planes/2026-10-19-reintentos-postgres.md`).

### Agentes
25. **`$fromAI` con tipo `json` para listas**: rechaza `[]`. La forma correcta
    es pedir string y hacer `JSON.parse(... || '[]')` en el nodo.
26. **El agente puede afirmar una acción sin haber llamado a la tool** (no hay
    verificación posterior).
30. **Pipeline de prompt que corta sin plan B cuando una herramienta da 0.**
    Un paso que dice "si `cantidad` es 0, decile X y no llames a nada más"
    tira lo que el mensaje pedía además (un uso de insumo, un dato a
    guardar) si el disparador del pipeline cubre más de un tipo de pedido. Al
    revisar un prompt, mirar cada "si da 0 / vacío → no sigas" y preguntar
    qué pasa con cada disparador de ese pipeline. Visto en Stock v11,
    pipeline 3 ("hoy usé 2 anestesias" sin turnos pendientes se perdía;
    tema 24, arreglado el 03/10 con la v12,
    `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`).
31. **Sub-agente que razona con "hoy" o "ayer" sin recibir la fecha.** Si el
    prompt habla de días relativos ("los turnos de hoy", "si no nombra día, el
    de hoy") y el trigger del sub-workflow no tiene un input
    `contextoTemporal` (o el `Call` que lo llama no se lo pasa), el modelo no
    sabe qué día es y mezcla todo: en Stock v12, con turnos pendientes de
    otros días, preguntaba "¿en cuál de estos turnos?" y los mostraba todos.
    Al revisar: cada agente con fechas relativas en el prompt tiene que tener
    `contextoTemporal` en el trigger, en **todos** los `Call` que lo llaman
    (patrón 12) y en el bloque de contexto del prompt. Tema 24, ronda 1
    (03/10).
35. **Herramienta que lista algo sin los ids que pide la herramienta
    siguiente.** Si el pipeline es "listar → elegir → actuar" (consultar
    turnos → consultar disponibilidad → reagendar), la consulta tiene que
    devolver **todos** los ids que la acción siguiente marca como requeridos,
    no solo los nombres. Si no, el agente los saca de la memoria del chat,
    que solo los tiene cuando la cosa se creó en esa misma conversación (y
    la memoria pierde llamadas: patrón del tema 37), y cuando no los
    encuentra deriva o falla. Al revisar: por cada `$fromAI` requerido de
    una herramienta, buscar qué herramienta anterior lo devuelve, con
    `::int` (patrón 23). Visto en `Consultar mis turnos` (sin `dentista_id`
    ni `tratamiento_id`): el paciente no podía mover un turno que cargó el
    dentista (tema 48, arreglado el 16/10, `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md`).

37. **La memoria del chat pierde llamadas de un mismo mensaje.**
    `Postgres Chat Memory` guarda solo la última herramienta de cada
    mensaje: si el agente consultó la agenda y después llamó a otra, la
    consulta no queda. Un id que el prompt deja tomar "de un mensaje
    anterior" puede no estar, y el agente lo inventa. Al revisar un
    prompt: todo id para una acción sale de una herramienta llamada en el
    mismo mensaje del "sí". Visto en el Asesor (tema 37, `turno_id`
    inventado; arreglado en la tanda 3, 09/10, `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`).

38. **Nodo nuevo justo antes de un `AI Agent` cambia el `$json` de sus
    nodos colgados.** La memoria y las herramientas colgadas del agente
    leen `$json` del item que **entra al agente**. Si se mete un nodo entre
    el que armaba ese item y el agente, `$json` pasa a ser la salida del nodo
    nuevo y las claves desaparecen: `Postgres Chat Memory` falla con "Key
    parameter is empty" y las herramientas reciben vacíos. Al revisar un
    encargo que mete un nodo antes de un agente: buscar `$json.` en el
    agente **y en cada nodo colgado**. El nodo nuevo va antes del que arma el
    item (si ese lee todo por nombre, `$('Nodo')`), o se lee por nombre.
    Visto en el Cerebro con `Traer horarios de atención` (horario por
    dentista, Ronda 1, 18/10, `Archivo/Consultar disponibilidad/planes/2026-10-20.md`).

39. **Un `Call` con `continueRegularOutput` seguido de una respuesta que
    afirma el éxito.** Si el sub-workflow falla, el item que sale lleva
    `error` y todo lo que sigue corre igual: el bot dice "listo" sobre algo
    que quedó a medias (bloqueo guardado sin avisar a los pacientes; turno
    agendado sin avisar al paciente). Al revisar un `Call` o un nodo
    `onError: continueRegularOutput` que alimenta la respuesta: buscar quién
    mira `error` o `enviado`. Arreglo estándar: un Code `runOnceForAllItems`
    que resuma (`fallo`, `fallidos`, `total`), un If sobre ese único item
    (así un tramo fallido no repite el aviso por cada tramo), Telegram al
    administrador y un campo `mensaje_para_el_dentista` en la respuesta.
    El texto no afirma lo que no sabe ("no puedo confirmar que todos hayan
    sido avisados"), porque el loop del sub-workflow puede haber avisado a
    algunos antes de fallar. Visto en `Bloquear horario` (tema 45) y
    `Agendar turno (dentista)` (tema 52), 26/10,
    `Archivo/asesor dentista/planes/2026-10-26-lote-hallazgos-45-52-53.md`.

41. **Wrapper que llama a un sub-workflow y no lee su resultado.** El
    sub-workflow contesta bien (`cancelado: false`, `ok: false`, con
    `motivo`), pero el wrapper sigue igual: cierra su propio estado y le
    devuelve al agente un éxito fijo (`cancelado: true`). El bot confirma
    algo que no pasó y la base queda mintiendo. Distinto del 39: acá el
    sub-workflow no falla, contesta "no". Arreglo estándar: un If sobre el
    campo de éxito justo después del `Call`; en la rama falsa, devolver el
    `motivo` y el `mensaje` tal como vinieron, sin tocar el estado propio.
    Al revisar un `Call` dentro de un tool-workflow: buscar quién lee el
    campo de éxito antes de escribir o responder. Visto en
    `Cancelar turno (renegociación)` (🟡 18 de la auditoría del 26/10,
    arreglado el 31/10, tanda 1 del triage).

## Decisiones intencionales (no son bugs)

- **El buffer de Redis usa `LPUSH`** a propósito: es parte del debounce. Los
  mensajes se ordenan por timestamp al unirlos.
- **n8n en hora de Nueva York y Supabase en UTC**, a propósito: se resuelve
  con `AT TIME ZONE` en cada consulta, no cambiando la zona del servidor.
  Algunos workflows tienen su propia zona en `settings.timezone`; está bien.
- **`consultorio_id = 1` fijo en las llamadas a `Sincronizar pantalla de
  stock`** mientras haya un solo consultorio (ya anotado para multi-clínica).
- **Los crons de Stock están apagados** hasta que se activen en el paso 46 del
  plan de stock. Que estén inactivos no es un hallazgo; lo que tengan roto sí,
  si no está ya en los archivos de hallazgos.
- **Los turnos de la base son de prueba**, aunque tengan nombres que parecen
  reales.
- **"Notificación de error" solo va en lo que arranca solo** (crons y la
  entrada de mensajes), no en los sub-workflows: el error de un sub-workflow
  ya le llega al que lo llamó.
- **La verificación de grounding del Cerebro está desconectada**: ya es
  conocido (tema 3), con decisión pendiente del dueño.
- **El agente Stock devuelve `NO_RESPONDER`** al Asesor en algunos casos; el
  filtro de cierre lo ataja.
- **`Revalidar slot libre` mira los bloqueos de agenda solo en los flujos del
  paciente** (`Agendar turno` y `Reagendar turno`), no en los dos del dentista
  (decidido con el dueño el 04/10, tema 22). No es el patrón 12: el dentista
  puede agendar dentro de su propio bloqueo a propósito. La parte de turnos
  (superposición + cruce por consultorio) sí es igual en los cuatro, y la
  comparación de hora exacta (`hora_inicio = …`) se conserva como red a
  propósito, aunque la superposición ya la cubra.
