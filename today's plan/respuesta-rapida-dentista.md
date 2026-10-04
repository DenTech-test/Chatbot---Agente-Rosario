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

## Nodos, parámetros, credenciales y servicios definidos

Workflow **"Recepción anterior"** (`v0AU0ExcDt4flZK9`). Se edita en n8n por
`n8n-nativo`, en borrador; no se edita `flows/*.json`.

Recableado:
- Hoy: `Guardar en buffer` → `Wait` → `Leef buffer`
- Nuevo: `Guardar en buffer` → `Buscar rol` → `Wait` (6 o 10 s) →
  `Leef buffer`

No hace falta un `If`: el mismo `Wait` calcula su duración.

**Antes de armar (paso 1 de Próximos pasos):** verificar contra n8n, en modo
liviano, dos cosas:
- **El formato del teléfono.** El Cerebro busca el rol con `telefono`, que
  sale de `Unir mensajes` (nodo 21). Si ese nodo normaliza el número (por
  ejemplo, le saca el "+"), `Buscar rol` tiene que hacer lo mismo con
  `Número de teléfono` de `Edit Fields`, o nunca va a encontrar al dentista.
- **Las referencias a `$json`.** `Leef buffer` usa
  `{{ $json.conversation_id }}`. Después del cambio, su entrada es la salida
  del `Wait`, que trae lo de `Buscar rol` y no el `conversation_id`. Hay que
  cambiarlo a `{{ $('Edit Fields').item.json.conversation_id }}`. Revisar si
  algún otro nodo posterior usa `$json` de la misma forma.

### Nodo: Buscar rol (`n8n-nodes-base.postgres`, executeQuery)

Averigua si quien escribe es dentista, antes de decidir cuánto espera. Es una
consulta a la base: no gasta tokens y tarda milisegundos.

**Ubicación en n8n:** Parameters

| Campo (caja en n8n) | Valor |
|---|---|
| Operation | Execute Query |
| Query | `SELECT rol FROM clientes WHERE numero = $1 LIMIT 1` |
| Query Parameters | `{{ $('Edit Fields').item.json['Número de teléfono'] }}` (con la normalización del nodo 21, si la hay) |
| Settings → Always Output Data | activado (número desconocido → `{}` → espera 10 s) |

**Credencial/servicio:** `Postgres account`
**Conecta a:** `Wait`

### Nodo: Wait (existente, nodo 09) — solo cambia la duración

| Campo (caja en n8n) | Valor |
|---|---|
| Amount | `{{ $json.rol === 'dentista' ? 6 : 10 }}` |
| Unit | Seconds (sin cambio) |

**Credencial/servicio:** ninguna
**Conecta a:** `Leef buffer` (sin cambio)

`Verificar debounce` (nodo 11) no cambia, y el LPUSH de `Guardar en buffer`
**no** se toca. Con 6 s funciona igual que con 10: si llegó otro mensaje del
dentista dentro de la ventana, la ejecución del primero se corta y la del
último junta los dos.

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

1. Claude verifica en n8n (modo liviano) el formato del teléfono del nodo 21
   y las referencias `$json` de `Leef buffer` y los nodos siguientes. Ajusta
   esta sección si algo cambia.
2. Construir en borrador por `n8n-nativo`: 1 nodo nuevo (`Buscar rol`), la
   duración del `Wait` y el recableado. Cambia conexiones, así que es tamaño
   **M**: construye Codex según el ciclo (skill `ciclo`). Se prueba con
   `execute_workflow` `manual` (trigger Webhook, no hace falta
   `ZZ Probar sub-workflow`) y se publica con OK de Dueño.
3. ✅ (03/10) Prompt de Stock v12 escrito, publicado y probado, junto con el
   tema 24 (`Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`). Casos 1, 2
   y 4 de la Verificación cubiertos ahí (el 3, dos insumos con el mismo
   nombre, no se pudo correr).
4. Pruebas (ver Verificación). **Antes de las que escriben stock:** hace falta
   un dentista de prueba con consultorio. El 36 tiene `consultorio_id` null
   (devuelve 0 insumos). Asignarle uno con `db.py`, con OK de Dueño, o usar
   otro dentista que indique Dueño.
5. Documentación: nota nueva en `nodos/1-Entrada/Recepción anterior/` para
   `Buscar rol`, notas 08, 09 y 10 actualizadas,
   `index/1-Entrada/Recepción anterior.md`, `updatedAt` en
   `project status/node-list-sistema.md`, y el lado dentista de
   `resultados esperados/Comportamiento esperado del bot.md`. Después,
   handoff y commit.

## Verificación

Como dentista (las pruebas por bandeja de `scripts/probar.py` necesitan un
teléfono falso cargado en `clientes` con `rol = 'dentista'`). Los casos 1, 2 y
4 ya se cubrieron con el tema 24 (03/10); el 3 queda pendiente.
1. ✅ "usé 2 anestesias" → aplica directo y avisa.
2. ✅ "se me rompieron unos guantes" (sin cantidad) → pregunta cuántos.
3. Nombre que coincide con 2 insumos → pregunta cuál.
4. ✅ "me quedan 2" de un insumo con 80 → pregunta antes de aplicar.
5. "usé 2" y, a los ~3 s, "anestesias" → una sola respuesta (se juntaron
   dentro de los 6 s) y el ajuste aplicado una sola vez.
   5b. "usé 2 anestesias" y, a los ~9 s, "y un par de guantes" (franja ciega)
   → dos avisos, y cada ajuste aplicado una sola vez (revisar los movimientos
   en Supabase). Es el comportamiento aceptado.
6. Dos audios seguidos → dos respuestas correctas.
7. "agregá implantes, tengo 3" → sigue confirmando (pipeline 8 sin cambios).
   Borrar el insumo de prueba después.
8. De control, como paciente: 2 textos en 8 s → una sola respuesta (la
   espera sigue en 10 s).
9. En `n8n_executions`: el `Wait` del dentista esperó 6 s, el del paciente
   10 s y el de un número desconocido 10 s.
