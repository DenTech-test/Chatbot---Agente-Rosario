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

## Alcance

**Incluido:**
- Saltear el `Wait` de 10 s cuando quien escribe tiene `rol = 'dentista'`.
- Prompt de Stock v12: el pipeline 2 (Ajustar stock) aplica directo cuando el
  caso es claro y avisa después.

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

### 1. El dentista no espera; el paciente sí

Se averigua el rol antes del `Wait`. Si es dentista, el mensaje va directo a
leer el buffer.

**Por qué**: el dentista manda avisos de un mensaje y necesita respuesta
rápida. La espera le cuesta 10 s en cada mensaje y casi nunca le junta nada:
con audios no sirve, y a lo sumo le ahorraría el caso "Hola" + consulta.

### 2. Saltear la espera, no acortarla

Para el dentista no hay espera, ni siquiera una de 3 s.

**Por qué**: 3 s solo juntan textos escritos muy rápido, cosa que con un
dentista pasa poco, y siguen sumando demora en cada mensaje. El costo de no
esperar (dos mensajes seguidos dan dos respuestas) se resuelve con la
decisión 3.

### 3. En ajustes claros se aplica directo y se avisa después

El pipeline 2 deja de preguntar "¿te resto…?" cuando el caso es claro. Aplica
y responde con el `mensaje` de la herramienta, más "si no era así, decime y
lo corrijo". Sigue preguntando antes cuando:
- el nombre coincide con más de un insumo (regla 11);
- falta la cantidad o es dudosa ("se me rompieron unos guantes");
- el cambio es raro: dejaría el stock en negativo, o el valor final queda muy
  lejos del actual. Ejemplo: "me quedan 2" con 80 en stock serían −78, y
  probablemente sea un audio mal transcrito. El umbral exacto se define al
  escribir la v12, con un ejemplo en números.

**Por qué**: sin espera, dos mensajes seguidos del dentista ("usé 2
anestesias" y, 4 s después, "y un par de guantes") corren en paralelo y
ninguno ve al otro. La memoria (Postgres Chat Memory) guarda el par
mensaje + respuesta recién cuando el agente termina. Si cada uno pregunta
"¿te resto…?", el "sí" posterior queda ambiguo: casi siempre aplica las dos,
pero el agente tiene que adivinarlo. Si cada ajuste claro se aplica solo, son
dos acciones independientes con dos avisos y no queda nada que adivinar.
Además, cada confirmación que se saca ahorra una vuelta completa de tokens.
Un ajuste mal hecho se corrige con otro ajuste, así que es reversible.

### 4. Número desconocido = paciente

Si el teléfono no está en `clientes` (paciente nuevo), se trata como paciente
y espera los 10 s.

**Por qué**: un dentista siempre está cargado en `clientes` con su rol. Ante
la duda, la opción segura es el comportamiento de hoy.

## Nodos, parámetros, credenciales y servicios definidos

Workflow **"Recepción anterior"** (`v0AU0ExcDt4flZK9`). Lo arma Dueño en la UI
de n8n; no se edita `flows/*.json`.

Recableado:
- Hoy: `Guardar en buffer` → `Wait` → `Leef buffer`
- Nuevo: `Guardar en buffer` → `Buscar rol` → `If: ¿es dentista?`
  - true → `Leef buffer` (saltea el `Wait`)
  - false → `Wait` → `Leef buffer`

**Antes de armar (paso 1 de Próximos pasos):** verificar contra n8n, en modo
liviano, dos cosas:
- **El formato del teléfono.** El Cerebro busca el rol con `telefono`, que
  sale de `Unir mensajes` (nodo 21). Si ese nodo normaliza el número (por
  ejemplo, le saca el "+"), `Buscar rol` tiene que hacer lo mismo con
  `Número de teléfono` de `Edit Fields`, o nunca va a encontrar al dentista.
- **Las referencias a `$json`.** `Leef buffer` usa
  `{{ $json.conversation_id }}`. Después del cambio, su entrada es la salida
  de `Buscar rol` o del `Wait`, que ya no traen `conversation_id`. Hay que
  cambiarlo a `{{ $('Edit Fields').item.json.conversation_id }}`. Revisar si
  algún otro nodo posterior usa `$json` de la misma forma.

### Nodo: Buscar rol (`n8n-nodes-base.postgres`, executeQuery)

Averigua si quien escribe es dentista, antes de decidir si espera. Es una
consulta a la base: no gasta tokens y tarda milisegundos.

**Ubicación en n8n:** Parameters

| Campo (caja en n8n) | Valor |
|---|---|
| Operation | Execute Query |
| Query | `SELECT rol FROM clientes WHERE numero = $1 LIMIT 1` |
| Query Parameters | `{{ $('Edit Fields').item.json['Número de teléfono'] }}` (con la normalización del nodo 21, si la hay) |
| Settings → Always Output Data | activado (número desconocido → `{}` → cae como paciente) |

**Credencial/servicio:** `Postgres account`
**Conecta a:** `If: ¿es dentista?`

### Nodo: If: ¿es dentista? (`n8n-nodes-base.if`)

Separa la rama sin espera (dentista) de la rama con espera (todos los demás).

| Campo (caja en n8n) | Valor |
|---|---|
| Condición | `{{ $json.rol }}` (String) **is equal to** `dentista` |

**Credencial/servicio:** ninguna
**Conecta a:** true → `Leef buffer`; false → `Wait`

`Verificar debounce` (nodo 11) no cambia. Sin espera, el mensaje del dentista
siempre es el primero del buffer (por el LPUSH de `Guardar en buffer`, que
**no** se toca), así que pasa la comparación y sigue.

### Prompt de Stock v12 (`prompt de agentes/stock/prompt-stock.md`)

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
2. Dueño arma los 2 nodos y el recableado en n8n. Claude explica los nodos
   juntos, sin JSON.
3. ✅ (03/10) Prompt de Stock v12 escrito, publicado y probado, junto con el
   tema 24 (`Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`). Casos 1, 2
   y 4 de la Verificación cubiertos ahí (el 3, dos insumos con el mismo
   nombre, no se pudo correr). **Queda de este plan solo la parte del
   `Wait`** (pasos 1, 2, 4 y 5, sin el prompt).
4. Pruebas (ver Verificación).
5. Documentación: notas nuevas en `nodos/1-Entrada/Recepción anterior/` para
   los 2 nodos, notas 08, 09 y 10 actualizadas,
   `index/1-Entrada/Recepción anterior.md`, `updatedAt` en
   `project status/node-list-sistema.md`, y el lado dentista de
   `resultados esperados/Comportamiento esperado del bot.md`. Después,
   handoff y commit.

## Verificación

Como dentista (las pruebas por bandeja de `scripts/probar.py` necesitan un
teléfono falso cargado en `clientes` con `rol = 'dentista'`):
1. "usé 2 anestesias" → contesta sin los 10 s de espera, aplica directo y avisa.
2. "se me rompieron unos guantes" (sin cantidad) → pregunta cuántos.
3. Nombre que coincide con 2 insumos → pregunta cuál.
4. "me quedan 2" de un insumo con 80 → pregunta antes de aplicar.
5. "usé 2 anestesias" y, a los ~4 s, "y un par de guantes" → dos avisos, y
   cada ajuste aplicado una sola vez (revisar los movimientos en Supabase).
6. Dos audios seguidos → dos respuestas correctas.
7. "agregá implantes, tengo 3" → sigue confirmando (pipeline 8 sin cambios).
   Borrar el insumo de prueba después.
8. De control, como paciente: 2 textos en 5 s → una sola respuesta (la
   espera sigue igual).
9. En `n8n_executions`: la rama del dentista no pasó por `Wait` y la del
   paciente sí.
