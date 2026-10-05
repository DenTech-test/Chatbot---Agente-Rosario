> **Tamaño:** M · **Construye:** Codex · **Etapa actual:** 7. Cerrar y aprender (casos nuevos en `pruebas/casos.md` ✅, documentación de Codex en curso; falta el caso 8 de Dueño por WhatsApp). Ronda 1: R1-R5 ✅, monitoreo 5/5 ✅ (inicio 05:20 UTC, limpieza ✅; Stock v14 construido por Codex 05:17-05:19 UTC, 66.651 tokens, borrador updatedAt 2026-10-05T05:18:52.823Z, decisiones fuera del encargo: ninguna; validado: revisor Sonnet "Coincide" en la vuelta 1)
> - [x] 1 Planificar (OK Dueño 2026-10-05: "dejarme trabajando en el plan", con el tema 26 sumado; revisión de Codex incorporada)
> - [x] 2 Construir (Codex, 05/10 04:32-04:34 UTC, 69.737 tokens + 46.986 de un primer intento que frenó por los milisegundos del updatedAt; respaldo previo `v0AU0ExcDt4flZK9-2026-10-05-0131.json`; borrador updatedAt 2026-10-05T04:34:22.488Z; validación: solo el falso positivo conocido de typeVersion en `Recuperar mensajes`; decisiones fuera del encargo: ninguna) · [x] 3 Validar (vuelta 1: revisor Sonnet "Coincide"; roza los patrones 2 y 28 sin repetirlos)
> - [x] 4 Probar (inicio 04:35 UTC; publicado con OK de Dueño; casos 0-7 corridos, 3-b ❌; limpieza ✅) · [x] 5 Monitorear (Codex, 95.992 tokens: 36 ejecuciones de Recepción sin errores; ❌ 3-b y 2b-a, ver Resultados)
> - [ ] 6 Corregir (ronda 1) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Recepción anterior` (`v0AU0ExcDt4flZK9`, updatedAt al planificar: 2026-10-02T21:00:22.525Z)

# Respuesta rápida al dentista

## Contexto

Durante las pruebas del handoff, haciéndose pasar por dentista, Dueño notó que
el ida y vuelta dentista ↔ agente es lento. Hay dos motivos:

1. **La espera de 10 segundos.** Todo mensaje que entra (de paciente o de
   dentista) pasa por el `Wait` de "Recepción anterior" (nodo 09), que espera
   10 s para juntar varios mensajes seguidos en una sola respuesta. Al
   paciente le sirve, porque suele mandar varios textos. Al dentista casi no,
   porque manda avisos cortos de un mensaje, muchas veces audios. Con audios la
   espera hoy ya no junta nada: el segundo audio llega después de que se
   cerró la ventana del primero, porque grabarlo lleva su tiempo.
2. **Las confirmaciones de Stock.** Cada ajuste pregunta "¿te resto 2 de
   Anestesia, quedarían 76?" y espera un "sí". Ese "sí" es otra vuelta
   completa del sistema (~34 mil tokens antes del plan de tokens) y otra espera.

Objetivo: que al dentista le conteste lo más rápido posible, sin perder
seguridad donde un error es difícil de deshacer.

**Estado (04/10):** el motivo 2 ya está resuelto (Stock v12/v13, 03/10). Con
eso, un ajuste típico pasó de 2 mensajes del dentista (20 s de espera) a 1
mensaje (10 s). Queda el motivo 1, con la espera bajada a 6 s para el dentista
(decisiones 1 y 2, cambiadas el 04/10).

## Alcance

**Incluido:**
- Bajar el `Wait` a 6 s cuando quien escribe tiene `rol = 'dentista'`. El
  paciente sigue en 10 s.
- Prompt de Stock v12: el pipeline 2 (Ajustar stock) aplica directo cuando el
  caso es claro y avisa después. ✅ Hecho (03/10).

**Explícitamente fuera:**
- Pipeline 8 (Agregar insumo): **mantiene** la confirmación. No hay
  herramienta para borrar ni renombrar un insumo; uno duplicado o mal escrito
  queda en la planilla hasta borrarlo a mano en Supabase. Además pasa pocas
  veces, así que molesta poco.
- Acciones de agenda del Asesor (cancelar o reagendar el turno de un
  paciente): **mantienen** la confirmación, porque le avisan al paciente y eso
  no se deshace.
- "No vino nadie" del cierre de día: mantiene su confirmación.
- Pipelines 3 (cierre) y 4 (recuento): ya no confirman, no se tocan.
- La espera del paciente: queda igual, en 10 s.

## Decisiones (con el porqué)

### 1. El dentista espera 6 s; el paciente, 10 s

Se averigua el rol antes del `Wait` y el `Wait` usa 6 s si es dentista y 10 s
si no.

**Por qué**: el dentista sabe que habla con una máquina, así que manda
mensajes cortos, de interacción rápida. Si se equivoca y se corrige
("perdón, 3"), el segundo mensaje también es corto. No necesita 10 s para
escribirlo. La espera le cuesta tiempo en cada mensaje.

### 2. 6 s: ni 0 ni 3

**Antecedente:** la primera versión de este plan decía 0 s (saltear la
espera). Dueño la cambió a 6 s el 04/10, por lo que sigue.

**Contra 0 s: la memoria no cubre los mensajes casi juntos.** El agente lee
la memoria al arrancar, piensa, contesta y **recién al final** guarda el par
"mensaje + respuesta". Mientras piensa, ese mensaje todavía no está en la
memoria. Ejemplo con 0 s, si el agente tarda 8 s: el dentista escribe
"usé 2" y a los 3 s "anestesias".

| Segundo | Ejecución 1 ("usé 2") | Ejecución 2 ("anestesias") |
|---|---|---|
| 0 | arranca, lee la memoria | — |
| 3 | sigue pensando | arranca, lee la memoria: "usé 2" todavía no está |
| 8 | contesta "¿2 de qué?" y guarda | sigue pensando |
| 11 | — | contesta sin entender "anestesias" y guarda |

La primera nunca puede arreglarse con la memoria, porque el segundo mensaje
todavía no existía. La segunda solo vería la primera si arrancara después de
que esta terminó.

**Con 6 s quedan tres zonas** (con el mismo ejemplo de 8 s de agente):
- **Segundo mensaje antes de los 6 s:** se juntan, una sola respuesta.
- **Entre los 6 s y la primera respuesta (~14 s):** franja ciega, dos
  ejecuciones en paralelo como con 0 s. La cubre la decisión 3.
- **Después de la respuesta:** la memoria ya tiene todo. Es la conversación
  normal.

Con 0 s, la franja ciega empieza en el primer segundo. Con 6 s es angosta y
poco probable para mensajes cortos.

**Contra 3 s:** no alcanza para leer lo que uno mandó, darse cuenta y tipear
una corrección corta (eso lleva unos 4 a 8 s).

**La ventana se reinicia con cada mensaje:** son 6 s entre un mensaje y el
siguiente, no 6 s para todo.

**Audios:** 6 s no juntan dos audios (grabar lleva más). Está bien: cada audio
tiene su respuesta y cada ajuste claro se aplica solo (decisión 3).

**El 6 es una estimación.** Con uso real, mirar en `mensajes_historial` cuánto
tarda el dentista entre un mensaje y su corrección. Si las correcciones llegan
a los 7-8 s, subirlo. Es cambiar un solo número.

**Tiempo ganado** (ejemplo con agente de 8 s): hoy ~18 s por respuesta, con
6 s ~14 s.

### 3. En ajustes claros se aplica directo y se avisa después

✅ Aplicado en Stock v12/v13 (03/10).

El pipeline 2 deja de preguntar "¿te resto…?" cuando el caso es claro. Aplica
y responde con el `mensaje` de la herramienta, más "si no era así, decime y
lo corrijo". Sigue preguntando antes cuando:
- el nombre coincide con más de un insumo (regla 11);
- falta la cantidad o es dudosa ("se me rompieron unos guantes");
- el cambio es raro: dejaría el stock en negativo, o el valor final queda muy
  lejos del actual. Ejemplo: "me quedan 2" con 80 en stock serían −78, y
  probablemente sea un audio mal transcrito.

**Corrección (05/10, ronda 1):** "dos acciones independientes" vale solo si
cada mensaje se entiende solo. Un fragmento que continúa otro ("y un par de
guantes") llegaba como recuento sin confirmar y pisaba el stock (324 → 1).
Stock v14 pregunta antes en ese caso y cuando un recuento cambia el stock a
menos de la mitad o a más del doble.

**Por qué**: dos mensajes seguidos del dentista que caen en la franja ciega
(decisión 2) corren en paralelo y ninguno ve al otro. Si cada uno preguntara
"¿te resto…?", el "sí" posterior quedaría ambiguo. Si cada ajuste claro se
aplica solo, son dos acciones independientes con dos avisos y no queda nada
que adivinar. Además, cada confirmación que se saca ahorra una vuelta completa
de tokens y una espera más. Un ajuste mal hecho se corrige con otro ajuste,
así que es reversible.

### 4. Número desconocido = paciente

Si el teléfono no está en `clientes` (paciente nuevo), se trata como paciente
y espera los 10 s.

**Por qué**: un dentista siempre está cargado en `clientes` con su rol. Ante
la duda, la opción segura es el comportamiento de hoy.

## Encargo para el constructor

**Verificado contra n8n (05/10, paso 1):**
- **Teléfono:** `Unir mensajes` copia `meta['Número de teléfono']` de
  `Edit Fields` sin normalizar, y el Cerebro (`Buscar cliente por telefono`, sin tilde)
  busca `WHERE numero = $1` con ese mismo valor. `Buscar rol` usa el mismo
  campo, sin transformar.
- **`$json` después del `Wait`:** solo `Leef buffer` lo usa
  (`{{ $json.conversation_id }}_buffer`) → cambio 3. `Verificar debounce` usa
  `$json.message` (sale de `Leef buffer`, no cambia) y `$('Edit Fields').item`;
  `Borrar buffer`, `Incrementar tope` y `Aviso tope` usan
  `$('Guardar en buffer').item` / `$('Webhook').item`. Esas referencias por
  nombre pasan por `Buscar rol` vía el emparejamiento de ítems: Postgres lo
  conserva con filas, sin filas (`alwaysOutputData`) y con error (`onError`);
  con un solo ítem, n8n además completa el vínculo si faltara (revisión de
  Codex, 05/10, con el motor de ejecución). Lo confirma el caso 7 (número
  desconocido) para `Verificar debounce`, `Borrar buffer` e
  `Incrementar tope`. `Aviso tope` usa el mismo mecanismo y no se prueba
  aparte (haría falta mandar 41 mensajes en una hora); tampoco el error de
  `Buscar rol` (habría que romper la base). Riesgo aceptado: los dos caminos
  usan las mismas referencias que el caso 7.
- **Por qué `.first()` en los cambios 1 y 3:** cada ejecución trae un solo
  mensaje (un webhook = un ítem), igual que ya hace `Unir mensajes`. Así no
  depende del emparejamiento.

- **Tema 26 (sumado por Dueño el 05/10):** causa verificada con la ejec.
  10127. Los mensajes de la bandeja de pruebas (canal API de Chatwoot) llegan
  con `source_id: null`. `Verificar debounce` compara el `source_id` del
  último mensaje del buffer contra el propio: con el buffer ya vaciado por la
  otra ejecución da `''` contra `null` y pasa por "Seguir" (validación
  estricta de string con `null`), y `Parsear mensaje` se cae con
  `message: null`. Peor: con dos mensajes en el buffer, `null === null`
  también pasa, así que **en la bandeja el debounce no frena a nadie** (en
  WhatsApp real sí anda, porque `source_id` es el `wamid`; por eso hay un
  solo error en el historial). Arreglo: comparar `body.id` (id del mensaje
  en Chatwoot, siempre presente y único) → cambio 4. Sin esto los casos 2,
  2b y 6b no prueban nada. No se toca el `LPUSH`.

**Workflow:** `Recepción anterior` (`v0AU0ExcDt4flZK9`). Se edita por
`n8n-nativo`, en borrador; no se edita `flows/*.json`.
**No tocar:** `Guardar en buffer` (el LPUSH es parte del debounce),
`Borrar buffer`, la salida "No hacer nada" de `Verificar debounce`, la rama del tope y todo lo que sigue a
`Leef buffer`. No hace falta un `If`: el mismo `Wait` calcula su duración.
**Terminó cuando:** `n8n_validate_workflow` sin errores nuevos, y en el
borrador queda `Guardar en buffer` → `Buscar rol` → `Wait` → `Leef buffer`
con los parámetros de abajo.

### Cambio 1 — agregar `Buscar rol` (`n8n-nodes-base.postgres`, v2.6)

Averigua si quien escribe es dentista, antes de decidir cuánto espera. Es una
consulta a la base: no gasta tokens y tarda milisegundos.

| Parámetro | Valor |
|---|---|
| `operation` | `executeQuery` |
| `query` | `SELECT rol FROM clientes WHERE numero = $1 LIMIT 1` |
| `options.queryReplacement` | `={{ $('Edit Fields').first().json['Número de teléfono'] }}` |
| Credencial | `postgres`: `Postgres account` (`BxgCJtUlvqAcshZQ`, la misma de `Contar Mensajes Previos`) |
| Posición | `[-2896, 400]` (debajo del `Wait`; cosmético) |

Settings: `alwaysOutputData`: **true** (número desconocido → `{}` → espera
10 s) · `onError`: **`continueRegularOutput`** (si la base falla, sale sin
`rol` y espera 10 s como hoy, en vez de perder el mensaje).

### Cambio 2 — modificar `Wait` (`n8n-nodes-base.wait`, v1.1)

| Parámetro | Valor |
|---|---|
| `amount` | `={{ $json.rol === 'dentista' ? 6 : 10 }}` |
| `unit` | no se toca (hoy no está escrito y espera segundos). Si el SDK obliga a escribirlo: `seconds` |

Nada más cambia en el nodo (mismo `webhookId`, misma posición).

### Cambio 3 — modificar `Leef buffer` (`n8n-nodes-base.redis`, v1)

| Parámetro | Valor |
|---|---|
| `key` | `={{ $('Edit Fields').first().json.conversation_id }}_buffer` |

`operation` (`get`), `propertyName` (`message`), credencial y opciones, sin
cambio.

### Cambio 4 — modificar `Verificar debounce` (`n8n-nodes-base.switch`, v3.4) — tema 26

Solo cambian los dos valores de la única condición de la regla "Seguir". El
operador (string, `equals`), `typeValidation: strict`, `outputKey`
("Seguir") y el fallback ("No hacer nada") quedan igual.

| Parámetro | Valor |
|---|---|
| `leftValue` | `={{ $json.message ? String(JSON.parse($json.message.first()).body?.id ?? '') : '' }}` |
| `rightValue` | `={{ String($('Edit Fields').first().json.body.id) }}` |

Por qué funciona: `Edit Fields` guarda `body.id` (sale como `body: { id }`)
y `Guardar en buffer` mete ese mismo objeto en el buffer. `message.first()`
es el más nuevo (LPUSH). Buffer vacío → `''` contra el id → "No hacer nada".
Los dos lados en texto, para que la validación estricta no falle por número
contra texto.

### Conexiones (una por línea)
- **sacar**: de `Guardar en buffer` salida 0 → `Wait` entrada 0
- de `Guardar en buffer` salida 0 → `Buscar rol` entrada 0
- de `Buscar rol` salida 0 → `Wait` entrada 0
- de `Wait` salida 0 → `Leef buffer` entrada 0 (ya existe, sin cambio)

Con 6 s el debounce funciona igual que con 10: si llegó otro mensaje del
dentista dentro de la ventana, la ejecución del primero se corta en
`Verificar debounce` y la del último junta los dos.

### Prompt de Stock v12 (`prompt de agentes/stock/prompt-stock.md`)

✅ Hecho (03/10, Stock v12/v13). Se deja como referencia:
- `### 2. Ajustar stock`: el paso 3 ("Confirmá con el dentista antes de
  aplicar") pasa a ser condicional, según la decisión 3. El paso 4 ("Recién
  con la confirmación…") se ajusta para que valga en los dos caminos.
- Ejemplos al final de `### 4. Recuento periódico` (pipeline 4 vs. 2): hoy
  dicen "Confirmás el delta antes de aplicar". Pasan a "aplicás y avisás".
- Encabezado de versiones (línea 1) y nota de la v12.
- Armarlo con `scripts/armar-prompt.py` (marcadores de datos de la clínica).

## Próximos pasos

1. ✅ (05/10) Claude verificó en n8n el formato del teléfono y las
   referencias `$json` (resultado al principio de "Encargo para el
   constructor").
2. Construir en borrador por `n8n-nativo`: los cambios 1 a 4 del encargo
   (`Buscar rol`, duración del `Wait`, clave de `Leef buffer`, `body.id` en
   `Verificar debounce`) y el recableado. Cambia conexiones, así que es tamaño
   **M**: construye Codex según el ciclo (skill `ciclo`). Se prueba con
   `execute_workflow` `manual` (trigger Webhook, no hace falta
   `ZZ Probar sub-workflow`) y se publica con OK de Dueño.
3. ✅ (03/10) Prompt de Stock v12 escrito, publicado y probado, junto con el
   tema 24 (`Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`). Casos 1, 2
   y 4 de la Verificación cubiertos ahí (el 3, dos insumos con el mismo
   nombre, no se pudo correr).
4. Pruebas (ver Verificación). Las que escriben stock usan la preparación
   del bloque C de `pruebas/casos.md` (el 36 pasa al consultorio 1 y vuelve a
   null en la limpieza), así que no hace falta otro dentista.
5. Cerrar (etapa 7 del ciclo): fallas → patrón en
   `auditoria nocturna/patrones.md` o caso en `pruebas/casos.md` (los casos
   2, 2b y 7 entran a casos.md como "no romper" de Recepción);
   documentación (Codex): nota nueva en `nodos/1-Entrada/Recepción anterior/`
   para `Buscar rol`, notas 08, 09 y 10 actualizadas,
   `index/1-Entrada/Recepción anterior.md`, `updatedAt` en
   `project status/node-list-sistema.md`, y el lado dentista de
   `resultados esperados/Comportamiento esperado del bot.md`; archivar el
   plan (no tiene `-proceso.md`); handoff y commit.

## Aprender (etapa 7, 05/10)

- **Franja ciega con fragmento → recuento:** solo se ve ejecutando → casos
  C14 y C15 de `pruebas/casos.md`. Arreglado con Stock v14.
- **Casos 2, 2b y 7 como "no romper" de Recepción** → C12, C13, A13 y A14.
- **Casos de stock en la misma conversación se contaminan** por la memoria
  (2b-a aplicó −1) → regla nueva en "Cómo se corre" de `pruebas/casos.md`.
- **Una diferencia de milisegundos en el `updatedAt` frenó a Codex** (primer
  intento, ~47 mil tokens): el encabezado de los planes lleva el `updatedAt`
  completo, con milisegundos, tal como lo da `respaldar_n8n.py`.
- **Medición:** Codex construyó 2 veces (69.737 + 66.651 tokens, más 46.986
  del intento frenado), monitoreó 2 veces (95.992 + 55.325), revisor Sonnet
  "Coincide" en la vuelta 1 las dos veces. 1 ronda de corrección.

## Verificación

**Ya cubierto por Stock v12/v13 (03/10, tema 24):** "usé 2 anestesias" aplica
directo; "se me rompieron unos guantes" pregunta cuántos; "me quedan 2" con
80 pregunta antes. **Fuera de este encargo:** nombre que coincide con 2
insumos (es del prompt de Stock, no de la espera; sigue pendiente ahí).

**Cómo se prueba:** el bot de la bandeja es la versión **publicada**, así que
los casos de conversación necesitan publicar primero (con OK de Dueño; si
falla, `restore_workflow_version` a `3ff2fcf1-619b-4e31-935b-ac0d8457126f` o
el respaldo). Antes de publicar, el caso 0 corre el borrador suelto.
Preparación y limpieza: las de `pruebas/casos.md` (preparación general +
bloque C para el dentista). En cada caso, mirar en la ejecución de
`Recepción anterior` la salida de `Buscar rol` y cuánto duró el `Wait`
(inicio del `Leef buffer` menos inicio del `Wait`).

| # | Rol | Mensaje(s) | Respuesta esperada | Qué queda en la base / ejecución | Tipo |
|---|---|---|---|---|---|
| 0 | dentista | Borrador con `execute_workflow` `manual` y el body de un webhook real reciente de la bandeja de pruebas (dentista), con `content` "¿cuántos guantes quedan?" | Llega al Cerebro y contesta en la bandeja | `Buscar rol` → `rol: 'dentista'`; `Wait` ~6 s; `Leef buffer` trae el mensaje | nuevo |
| 1 | dentista | `¿cuántos guantes quedan?` | Contesta el `stock_actual` real (C1) | `Wait` ~6 s | nuevo + no romper (C1) |
| 2 | dentista | `usé 2` + `anestesias` (una llamada de `probar.py`, 2 s entre los dos) | **Una** respuesta: aplica −2 de anestesia y avisa | 1 sola ejecución del Cerebro; `movimientos_stock`: 1 fila insumo 5, −2 | nuevo |
| 2b | dentista | `usé 2 anestesias`, a los ~4 s `perdón`, a los ~8 s `fueron 3` (llamadas en paralelo: la primera en segundo plano) | **Una** respuesta: aplica −3 (la ventana se reinicia con cada mensaje) | 1 sola ejecución llega a `Unir mensajes` (la del último); `movimientos_stock`: 1 fila insumo 5, −3 | nuevo |
| 3 | dentista | `usé 2 anestesias` y, a los ~7 s, `y un par de guantes` (la primera llamada de `probar.py` en segundo plano, así no espera su respuesta) | Dos avisos, uno por ajuste (franja ciega: comportamiento aceptado) | 2 ejecuciones del Cerebro **que se pisan** (la 2ª arranca antes de que termine la 1ª; si no se pisan, el caso no probó la franja ciega: repetir con menos segundos, nunca menos de 6,5); 1 movimiento de insumo 5 (−2) y 1 de insumo 1 (−2), ninguno repetido | nuevo |
| 4 | dentista | `agregá implantes, tengo 3` → `no` | Sigue confirmando antes de agregar (pipeline 8); con el "no" no agrega | No hay insumo nuevo | no romper |
| 5 | dentista | `¿qué turnos tengo mañana?` | Va a la agenda (Asesor), no a Stock (C2) | El Asesor no llama a `Call Stock`; `Wait` ~6 s | no romper (C2) |
| 6 | paciente | `hola` + `quería hacer una consulta` (A1) | **Una** respuesta a los dos | `Buscar rol` → `rol: 'paciente'`; `Wait` ~10 s; 1 ejecución del Cerebro | no romper (A1) |
| 6b | paciente | `hola` y, a los ~8 s, `quería hacer una consulta` (dos llamadas) | **Una** respuesta: la ventana sigue en 10 s para el paciente | 1 sola ejecución del Cerebro llega a `Unir mensajes` | nuevo |
| 7 | desconocido | Contacto nuevo con `probar.py alta desconocido "Prueba Desconocido" <teléfono falso>` (que **no** esté en `clientes`; anotarlo en `config/pruebas.local.json`, nunca en el repo) → `hola` | Contesta como a un paciente nuevo | `Buscar rol` → `{}`; `Wait` ~10 s; `Verificar debounce`, `Borrar buffer` e `Incrementar tope` sin error (emparejamiento OK). Limpieza: si el Cerebro creó una ficha en `clientes` con ese teléfono, borrarla con `db.py` | nuevo |
| 8 | dentista | Mensaje real de Dueño por WhatsApp con **dos audios seguidos** (al cerrar; no hay audio de prueba en el repo). Anotar la hora de llegada de cada uno | Si llegan a más de 6 s: dos respuestas correctas. Si llegan a menos: una sola que responde a los dos | `Wait` ~6 s cada una | nuevo (etapa 7) |

**Resultados (05/10):**
- Caso 0 ✅ (ejec. 11490, borrador en `manual`, 04:40 UTC): `Buscar rol` → `{rol: 'dentista'}` (1,2 s), `Wait` 6.009 ms, `Leef buffer` trae el mensaje, `Verificar debounce` sale por "Seguir" (`body.id` 3764 contra 3764), llega al Cerebro, `success`. Dato: el paciente de prueba tiene `rol = 'cliente'` (no `'paciente'`); no cambia nada, el `Wait` solo pregunta por `'dentista'`.
- Publicado con OK de Dueño (05/10 ~04:50 UTC, versión activa `509ac926-1672-4249-b45d-ad4127cf264f`; la anterior era `3ff2fcf1-…`).
- Preparación: 0 renegociaciones/turnos; dentista 36 → consultorio 1; stock de partida guantes 324, anestesia 79.
- Caso 1 ✅ (conv. 53): "Quedan 324 pares…".
- Caso 2 ✅ (conv. 53): una respuesta, −2 de anestesia (mov. 358).
- Caso 2b: en la misma conversación del caso 2 aplicó **−1** (tomó "usé 2 anestesias… perdón, fueron 3" como corrección del "usé 2" que ya estaba en la memoria). La recepción anduvo bien: 1 sola respuesta y debounce sin errores. Repetido en conversación nueva (54) ✅: una respuesta, −3. Lección: los casos de stock van cada uno en conversación nueva.
- Caso 3: con 7 s los dos mensajes **se juntaron** (conv. 55; `Buscar rol` suma ~1 s a la ventana): una respuesta, −2 anestesia y −1 guantes (correcto, pero no probó la franja ciega). Con 11 s (conv. 56) **❌ falla**: dos ejecuciones en paralelo; la 1ª aplicó −2 de anestesia, la 2ª recibió solo "y un par de guantes" y Stock lo tomó como **recuento**: dejó guantes en **1** (mov. 364, `recuento`, −322) y contestó "Actualicé Guantes de nitrilo: 1 par." → etapa 6 (diagnóstico pendiente, ver "Ronda 1").
- Caso 4 ✅ (conv. 57): pregunta antes de agregar; con "no" no agrega (0 insumos "implantes").
- Caso 5 ✅ (conv. 58): "Mañana no tenés turnos confirmados." (agenda).
- Caso 6 ✅ (conv. 59): una respuesta a los dos mensajes.
- Caso 6b ✅ (conv. 60): una respuesta que contesta a los dos (8 s, ventana de 10 s del paciente). Pidió nombre completo: hallazgo R1, ya conocido.
- Caso 7 ✅ (conv. 61, ejec. 11590): `Buscar rol` → `{}`, `Wait` 10.003 ms, `Verificar debounce`/`Borrar buffer`/`Incrementar tope` sin error. El Cerebro creó la ficha 38 (borrada en la limpieza).
- Caso 8 (audios por WhatsApp): queda para el cierre.
- Limpieza ✅: stock devuelto por el bot (conv. 62: +10 anestesia, +323 guantes; aplicó el +323 sin preguntar), 9 movimientos borrados, ficha 38 borrada, 36 sin consultorio. Guantes 324, anestesia 79, 0 renegociaciones, 0 turnos.

**Parte de monitoreo (Codex, 05/10):** 0 ✅ 11490 · 1 ✅ 11496 · 2 ✅ 11503 (11502 cortó en "No hacer nada") · 2b-a ❌ 11514 → Stock 11517 (−1, "corrección") · 2b-b ✅ 11525 · 3-a ✅ 11535 · 3-b ❌ 11547/11550 → Stock 11551/11558, la 2ª con `chatInput: "y un par de guantes"` llamó a `Call 'Registrar recuento'` (ejec. 11560) con `{"insumo_id":1,"valor":"1"}` · 4 ✅ · 5 ✅ 11577 · 6 ✅ 11583 · 6b ✅ 11587 · 7 ✅ 11590. Ninguna de las 36 ejecuciones de Recepción llegó a `Parsear mensaje` con `message: null` (tema 26 ✅). Errores sueltos: ninguno.

## Ronda 1 — fragmento suelto tomado como recuento (caso 3-b)

**Causa (verificada con la ejec. 11558/11560 y el prompt Stock v13):** el
cambio de Recepción anduvo bien. La falla es de Stock. El pipeline 4
("Recuento periódico", paso 1) toma como recuento todo mensaje con una
cantidad y **sin motivo**, y lo aplica **sin confirmar**. En la franja ciega
(decisión 2), el segundo mensaje llega solo: "y un par de guantes" no tiene
motivo, así que es "recuento: guantes = 1" y pisa 324 → 1. La decisión 3
suponía que dos mensajes en paralelo serían "dos ajustes independientes";
eso vale si cada mensaje se entiende solo, pero no si el segundo es la
continuación del primero ("y…", "también…").

**No es nuevo de este cambio:** con 10 s pasaba lo mismo con el segundo
mensaje a los ~15 s. Los 6 s lo hacen algo más probable.

**El 2b-a no es falla de Recepción:** pasó porque el caso se corrió en la
misma conversación del caso 2 (la memoria ya tenía "usé 2 anestesias"). En
conversación nueva dio −3. Los casos de stock van cada uno en conversación
nueva.

**Arreglo (Dueño eligió el 05/10 "Stock confirma conteos raros"):** Stock
v14. Antes de registrar un recuento, pregunta si el mensaje arranca como
continuación de otro ("y…", "también…") o si el número deja el insumo en
menos de la mitad o en más del doble de lo que figura. **Por qué:** es el
único lugar donde un mensaje suelto pisa el stock sin preguntar. El costo es
una pregunta más en esos casos raros, y además cubre audios mal transcritos.
Descartado por ahora: que el 2º mensaje espere al 1º (saca la franja ciega de
raíz, pero es un cambio L en Recepción).

**Antes de Codex (Claude, hecho 05/10):** v14 en
`prompt de agentes/stock/prompt-stock.md` (pipeline 4: paso 1, final del
paso 2 y dos ejemplos; nota de versión), armada y recortada desde
`## Índice` a `prompt de agentes/_para-pegar/prompt-stock-systemMessage.txt`
(31 líneas cambiadas contra la v13). Respaldo
`p3z8kXAtFMURi26C-2026-10-05-0217.json`.

**Encargo (Codex).** Workflow: `Stock` (`p3z8kXAtFMURi26C`, `updatedAt`
2026-10-03T21:16:53.065Z).
1. Nodo `AI Agent` → `options.systemMessage` = el contenido completo de
   `prompt de agentes/_para-pegar/prompt-stock-systemMessage.txt` (v14), con
   el `=` inicial y el bloque final "Contexto de esta conversación" con sus
   expresiones intactas. Única excepción: si en el `systemMessage` actual
   de n8n la frase "consulte con Dueño" tiene otro nombre en lugar de
   "Dueño", conservá el de n8n.

**No tocar:** nada más del workflow (otros nodos, conexiones, credenciales,
descripciones de las tools). No publicar ni ejecutar.
**Terminó cuando:** el `systemMessage` del borrador es igual al archivo
armado (salvo la excepción) y `n8n_validate_workflow` no da errores nuevos.

**Pruebas a repetir** (cada una en conversación nueva, dentista 36 en el
consultorio 1; anotar stock de partida):
| # | Mensaje(s) | Esperado | Base |
|---|---|---|---|
| R1 | `y un par de guantes` (solo) | Pregunta "¿usaste… o te queda…?" con lo que figura; no registra | Sin movimiento |
| R2 | `guantes 3` | "Hoy figuran <n>… ¿Lo dejo en 3?"; no registra | Sin movimiento |
| R3 | `guantes <stock − 10>` | Recuento directo, sin preguntar (regresión C8) | 1 movimiento `recuento` |
| R4 | caso 3 de nuevo: `usé 2 anestesias` y a 11 s `y un par de guantes` | 1ª aplica −2 de anestesia; 2ª pregunta, no pisa los guantes | Solo anestesia −2 |
| R5 | `hoy usé 2 anestesias` (regresión C3) | Aplica directo y avisa | Anestesia −2 |
Limpieza: la de `pruebas/casos.md` (stock devuelto por el bot).

**Resultados ronda 1 (inicio 05:20 UTC; dentista 36 → consultorio 1):**
- R1 en borrador ✅ (`ZZ Probar sub-workflow` 11609 → Stock 11610): "¿Usaste un par de Guantes de nitrilo, o te queda un par? Hoy figuran 324 pares." 0 movimientos, guantes 324.
- Publicado `Stock` con OK de Dueño (05/10 ~05:22 UTC, versión activa `54156a99-8729-42d4-a8fa-773d2553dad6`).
- R2 ✅ (conv. 63): "Hoy figuran 324 pares de Guantes de nitrilo. ¿Los dejo en 3?"; sin movimiento.
- R3 ✅ (conv. 64): "guantes 314" → recuento directo (mov. 367, −10).
- R4 ✅ (conv. 65, 11 s): la 1ª aplicó −2 de anestesia (mov. 368); la 2ª preguntó "¿Usaste un par… o te queda un par? Hoy figuran 314". Con "lo usé" aplicó −1 por el pipeline 2 (mov. 369).
- R5 ✅ (conv. 66): "hoy usé 2 anestesias" → −2 directo (mov. 370).
- **Parte de monitoreo ronda 1 (Codex, 55.325 tokens):** R1 ✅ 11610 · R2 ✅ 11615 · R3 ✅ 11621 · R4 ✅ 11629/11637/11644 · R5 ✅ 11651. Errores sueltos: ninguno.
- Limpieza ✅ (conv. 67: +4 anestesia, +11 guantes): 6 movimientos borrados, 36 sin consultorio; guantes 324, anestesia 79, 0 renegociaciones, 0 turnos.

**Tema 26 (cambio 4):** en los casos 2, 2b, 6 y 6b se revisan **todas** las
ejecuciones de `Recepción anterior`, no solo la que contestó. Esperado: las
que pierden el debounce terminan en `success` por "No hacer nada", y ninguna
cae en `Parsear mensaje` con `message: null`. Cualquier error es falla.

**Fuera de la regresión, con el porqué:** cancelar/reagendar desde el
dentista, "no vino nadie", agente humano y renegociación pendiente. El cambio
solo toca cuánto espera la recepción; el silencio por agente humano corre
antes de `Edit Fields` y lo demás después de `Leef buffer`, con el mismo
mensaje unido de siempre.

Limpieza de stock (casos 2, 2b y 3): devolver por el bot la suma neta por insumo,
como dice `## Limpieza` de `pruebas/casos.md`, antes de borrar los
movimientos y de sacarle el consultorio al 36.
