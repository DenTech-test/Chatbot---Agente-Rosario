> **Tamaño:** M · **Construye:** Codex · **Etapa actual:** CERRADO (10/11, Opus + Codex): 5 ✅, L5 corrido ✅, 7 ✅. Sigue en borrador y apagado hasta el paso 46 de stock
> - [x] 1 Planificar (OK Dueño 2026-10-28)
> - [x] 2 Construir (Codex, 28/10; respaldo `Ih33GYNAknuIGfEu-2026-10-28-1331.json`; updatedAt nuevo 2026-10-28T16:32:54.652Z; decisiones fuera del encargo: ninguna) · [x] 3 Validar (vuelta 1: revisor Sonnet "Coincide"; `n8n_validate_workflow` solo falsos positivos de typeVersion; patrones 39 y 22 ya aceptados en las decisiones 6 y 7) · [x] 4 Probar (29/10, Sonnet; ejecuciones 19293, 19296, 19300, 19301, 19307, 19311; sin OpenAI) · [x] 5 Monitorear (10/11, Codex `medium`; todo ✅)
> - [ ] 6 Corregir (no hizo falta) · [x] 7 Cerrar y aprender (10/11: sin fallas, nada para `patrones.md` ni casos nuevos; Codex documentó 13 notas, el índice y la fila de `node-list-sistema.md`; Claude revisó el diff y restauró `{{NOMBRE_ASISTENTE}}` y `<TELEGRAM_CHAT_ID>` en 3 notas, que había sacado por un error del encargo; `check_datos.py` ✅)
> **Workflows del encargo:** `Generar lista de compra` (`Ih33GYNAknuIGfEu`, borrador y apagado, updatedAt al planificar: 2026-10-22T03:21:44.675Z)
> **Se leen pero no se tocan:** `Generar lista de compras` (`01UuCF3kex78L22W`, publicado, 2026-10-02T20:59:44.271Z) y `Avisar a dentistas del consultorio` (`otYrSWpO3WHdnBSQ`, publicado, 2026-10-16T20:54:53.841Z)

# 🟠 6 de la auditoría del 26/10: la lista de compra se marca como enviada antes de mandarse

## El problema, en simple

Todos los días a las 09:00, el cron `Generar lista de compra` le manda a cada
consultorio que compra mañana su lista. Para no mandarla dos veces, anota en
`consultorios.lista_enviada_para` la fecha de compra. Hoy la anota **primero**,
antes de armar la lista y mandarla. Si después algo falla, la lista queda como
mandada y no sale nunca más:

- si falla el armado con un consultorio, se corta la corrida de todos (el
  `Call` del generador no tiene `onError`), y los demás ya quedaron marcados;
- si falla el envío (Chatwoot caído, ningún dentista con charla), nadie lo
  mira: el `Call` del envío tiene `continueRegularOutput`;
- el recordatorio del día después de la compra hace lo mismo: graba
  `recordada_at` antes de mandarse;
- y aunque no estuviera marcada, no hay segunda pasada: el cron corre una sola
  vez por día, y al otro día ya es el día de compras (busca "mañana").

Ejemplo: el consultorio compra el jueves. El miércoles a las 09:00 Chatwoot
está caído. Hoy, la lista queda marcada, a Dueño le llega un Telegram por
cada dentista, y para mandarla tiene que entrar al SQL Editor, poner la
columna en NULL y correr el cron a mano. Con el arreglo, la marca no se pone,
el cron vuelve a probar a las 13 y a las 17, y Dueño recibe un Telegram que
le dice que se reintenta sola.

Detalle de la auditoría: `auditoria nocturna/reportes/2026-10-26.md`, hallazgo 6.
Va antes de la salida (`reunion-y-salida.md`, "Antes de la salida, lo armamos
nosotros"). No apura: el cron está apagado hasta el paso 46 de stock.

## Decisiones

1. **La marca va después del envío, y solo si le llegó a alguien.** `Avisar a
   dentistas del consultorio` ya devuelve `{ ok, dentistas, enviados }`. Si
   `enviados > 0`, se marca. Con uno alcanza, porque el mensaje mismo dice
   "con que me avise uno alcanza".
   **Por qué:** es el arreglo que sugiere la auditoría y deja la marca diciendo
   la verdad.

1b. **Si `Armar mensaje de lista` no encuentra el consultorio de un resultado,
   corta la corrida con un error** (en vez de descartarlo callada, como hoy).
   Salta `Notificación de error`, no se marca nada y la pasada siguiente lo
   reintenta. Codex confirmó que el enlace por ítem no se pierde (revisión,
   hallazgo 10), así que solo pasaría por un error del sistema.

2. **Dos pasadas de reintento por día, a las 13 y a las 17, solo para la
   lista.** Un Schedule Trigger nuevo que entra directo a `Consultorios que
   compran mañana`, sin pasar por el recordatorio ni por `Avisar críticos`.
   **Por qué:** sin una segunda pasada, no marcar no alcanza: al otro día el
   cron ya no la busca. Cambia la decisión 6 y la 13 del plan de los pasos
   42/43 (`Archivo/Stock/planes/2026-10-15-lista-y-criticos.md`), que dejaban
   el reintento a mano. Con la regla de que el sistema resuelve solo
   (memoria "Autonomía con revisión") y con varias clínicas, pedirle a Dueño
   un `UPDATE` en el SQL Editor no sirve. El reintento es seguro:
   `Generar lista de compras` vence las listas `pendiente` del consultorio
   antes de crear las nuevas (leído en n8n el 28/10), así que no quedan listas
   duplicadas, y la marca evita mandarla dos veces. `Avisar críticos` queda
   afuera porque tiene su propio reintento y correrlo más seguido cambiaría
   cuándo avisa. 13 y 17 son horarios de atención; la de las 17 todavía deja
   tiempo para comprar al otro día.

3. **El recordatorio también marca después, pero se reintenta al otro día a
   las 09:00**, con la misma pasada de siempre. No va a las 13 y 17: es un
   empujón, no algo con fecha. Sigue siendo "un solo recordatorio" (decisión 6
   del plan viejo): lo que no se repite es el que llegó.

4. **El generador con `onError: continueErrorOutput`** y un Telegram por la
   salida de error. Así un consultorio que falla no corta a los demás, no
   queda marcado y entra en la pasada siguiente.

5. **Se suma el 🟡 16 del mismo reporte:** `Armar mensaje de lista` empareja
   cada resultado con su consultorio por posición (`cons[i]`). Con la salida
   de error nueva, la posición deja de servir: si falla el primero, el segundo
   resultado quedaría con el id del primero. Pasa a `itemMatching(i)`, que
   sigue el enlace de cada ítem.
   **Por qué ahora:** el cambio 4 lo vuelve necesario, no opcional.

6. **Cuándo puede salir dos veces, y por qué se acepta** (revisión de Codex,
   hallazgos 1-3). Se prefiere una lista repetida a una perdida. Puede
   repetirse en tres casos, todos raros:
   - **falla la marca después de un envío bueno.** `Marcar lista enviada`
     reintenta 3 veces. Corre una vez por consultorio, cada uno por su cuenta
     (`queryBatching: independently`), así que si falla uno los demás quedan
     marcados. Si igual falla, la corrida da error, salta `Notificación de
     error` (el `errorWorkflow` ya está puesto) y a las 13 se repite la lista
     de ese consultorio. Todas las marcas se ponen después de todos los
     envíos (el `Call` en `mode: each` procesa todo antes de pasar al
     siguiente nodo): si la base se cae justo ahí, pueden ser varios;
   - **`Avisar a dentistas…` se rompe a mitad de camino**, después de
     mandárselo a uno: no devuelve `enviados`, el If va a false y a las 13
     le llega de nuevo a quien ya lo tenía. Es raro, porque adentro cada
     envío ya tiene su `onError`. Es el patrón 39 (no tener confirmación no
     quiere decir que no llegó);
   - **dos corridas a la vez** (una a mano encima de una programada): las dos
     eligen el mismo consultorio antes de que alguna marque. Que el generador
     vence las listas viejas no lo evita. Las pasadas programadas están a 4
     horas: en la prueba, nunca correr a mano mientras corre otra.

7. **Telegram:** misma credencial y mismo `chatId` que `Avisar falla de envío`
   de `Avisar a dentistas del consultorio`, con el mismo prefijo entre
   corchetes al principio del texto. El dato fijo de un solo `chatId` es el
   🟠 8 / tema 51 (multi-clínica) y no se toca acá.

8. **Fuera:** `Avisar a dentistas del consultorio` y `Generar lista de
   compras` no cambian (están publicados y los usan otros flujos). `Avisar
   críticos` no cambia.

## Encargo para el constructor

**Workflow:** `Generar lista de compra` (`Ih33GYNAknuIGfEu`). Todo sobre el
**borrador**, con `n8n-nativo` `update_workflow`. No publicar (publicarlo
prende el cron, eso es el paso 46) ni ejecutar. No tocar credenciales. En
`setWorkflowSettings`, no tocar nada (ya tiene `errorWorkflow`).
**No tocar:** `Schedule Trigger`, `Avanzar fechas de compra`, `Call 'Avisar
críticos'`.
**Terminó cuando:** los cambios 1 a 13 están hechos y la lista de
"Decisiones fuera del encargo" está escrita (vacía si no hubo). La validación
por id la corre Claude en la etapa 3 con `n8n_validate_workflow` de n8n-mcp,
que Codex no tiene (el de `typeVersion 2.7` de Postgres es un falso positivo
conocido).

Los Telegram nuevos: `n8n-nodes-base.telegram` v1.2, `resource: "message"`,
`operation: "sendMessage"`, credencial y `chatId` iguales a `Avisar falla de
envío` de `Avisar a dentistas del consultorio` (`otYrSWpO3WHdnBSQ`),
`additionalFields: { appendAttribution: false }`, `onError:
continueRegularOutput`. Cada texto empieza con el mismo prefijo entre
corchetes que usa ese nodo (`[<ASISTENTE>]` abajo).

Los Postgres nuevos: `n8n-nodes-base.postgres` v2.7, `operation:
executeQuery`, la misma credencial que `Consultorios que compran mañana`,
`options.queryBatching: "independently"`.

Los If nuevos: `n8n-nodes-base.if` v2.3, `looseTypeValidation: true`,
`conditions.options`: `{ caseSensitive: true, leftValue: "", typeValidation:
"loose", version: 3 }`, `combinator: "and"`, una sola condición.

### Cambio 1 — modificar `Consultorios que compran mañana` (Postgres)

Deja de marcar: solo elige. `executeOnce: true` queda. Settings nuevos (ahora
es una lectura, patrón 36): `retryOnFail: true`, `maxTries: 3`,
`waitBetweenTries: 3000`.

```sql
SELECT id::int AS consultorio_id
FROM consultorios
WHERE proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
  AND dias_entre_compras IS NOT NULL
  AND avisos_stock_activos
  AND lista_enviada_para IS DISTINCT FROM proxima_compra
ORDER BY id
```

### Cambio 2 — modificar `Call 'Generar lista de compras'`

Settings: `onError: continueErrorOutput`. Nada más.

### Cambio 3 — agregar `Avisar falla de lista por telegram` (Telegram)

```
=[<ASISTENTE>] No pude armar la lista de compra del consultorio {{ $('Consultorios que compran mañana').item.json.consultorio_id }}: falló el generador.
Qué hacer: nada si pasa una vez (se vuelve a intentar sola a las 13 y a las 17). Si se repite, revisá la base. Es tema tuyo, no de la clínica.
```

### Cambio 4 — modificar `Armar mensaje de lista` (Code)

Solo cambia cómo se busca el consultorio (🟡 16). El resto del código queda
igual. Reemplazar:

```js
const cons = $('Consultorios que compran mañana').all();
return $input.all().map((it, i) => {
  const consultorio_id = cons[i] ? cons[i].json.consultorio_id : 0;
```

por:

```js
return $input.all().map((it, i) => {
  const origen = $('Consultorios que compran mañana').itemMatching(i);
  const consultorio_id = origen && origen.json.consultorio_id;
  if (!consultorio_id) throw new Error(`Armar mensaje de lista: no encontré el consultorio del resultado ${i}`);
```

(La línea siguiente, `if (!r || !consultorio_id) return null;`, queda igual:
el `!consultorio_id` ya no se cumple nunca, y un `resultado` vacío se sigue
descartando como hoy.)

### Cambio 5 — agregar `¿Le llegó la lista a alguien?` (If v2.3)

Loose, como dice arriba: si el envío falló entero, `enviados` no viene y va a
false sin error (confirmado por Codex, hallazgo 11). Condición: leftValue
`={{ $json.enviados }}`, rightValue `0`, operator `{ type: "number",
operation: "gt" }`.

### Cambio 6 — agregar `Marcar lista enviada` (Postgres)

Settings: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`. Sin
`onError` (decisión 6).

```sql
UPDATE consultorios
SET lista_enviada_para = proxima_compra
WHERE id = $1
  AND proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
```

`options.queryReplacement`: `={{ [$('Armar mensaje de lista').item.json.consultorio_id] }}`

### Cambio 7 — agregar `Avisar lista sin entregar por telegram` (Telegram)

```
=[<ASISTENTE>] La lista de compra del consultorio {{ $('Armar mensaje de lista').item.json.consultorio_id }} no le llegó a ningún dentista (arriba tenés el aviso de cada uno).
Qué hacer: se vuelve a intentar sola a las 13 y a las 17. Si a las 17 tampoco salió, revisá Chatwoot o que los dentistas tengan charla con el asistente.
```

### Cambio 8 — agregar `Reintento de la lista` (Schedule Trigger v1.4)

`rule.interval`: `[{ "field": "days", "daysInterval": 1, "triggerAtHour": 13, "triggerAtMinute": 0 }, { "field": "days", "daysInterval": 1, "triggerAtHour": 17, "triggerAtMinute": 0 }]`.
La zona horaria es la del workflow (Buenos Aires, ya está en settings).

### Cambio 9 — modificar `Listas para recordar` (Postgres)

Deja de marcar: solo elige, y devuelve los ids. `alwaysOutputData: true` y
`executeOnce: true` quedan. Settings nuevos: `retryOnFail: true`, `maxTries:
3`, `waitBetweenTries: 3000`.

```sql
SELECT l.consultorio_id::int AS consultorio_id,
       string_agg(l.id::text, ',' ORDER BY l.id) AS lista_ids,
       string_agg(COALESCE(p.nombre, 'lo que no tiene proveedor'), ', ' ORDER BY p.nombre) AS proveedores
FROM listas_compra l
JOIN consultorios c ON c.id = l.consultorio_id
LEFT JOIN proveedores p ON p.id = l.proveedor_id
WHERE c.avisos_stock_activos
  AND l.estado = 'pendiente'
  AND l.motivo = 'programada'
  AND l.recordada_at IS NULL
  AND l.created_at <= now() - interval '47 hours'
GROUP BY l.consultorio_id
```

### Cambio 10 — modificar `Armar recordatorio` (Code)

Suma `lista_ids` al ítem. Código completo:

```js
const items = $input.all().filter(i => i.json.consultorio_id);
return items.map(i => ({ json: {
  consultorio_id: i.json.consultorio_id,
  lista_ids: i.json.lista_ids,
  texto: `Pudieron hacer la compra de ${i.json.proveedores}? Si ya compraron, avisame "compré todo" y lo que haya cambiado, así lo sumo al stock.`
} }));
```

### Cambio 11 — agregar `¿Llegó el recordatorio?` (If v2.3)

Igual que el cambio 5: leftValue `={{ $json.enviados }}`, rightValue `0`,
operator `{ type: "number", operation: "gt" }`.

### Cambio 12 — agregar `Marcar recordatorio enviado` (Postgres)

Settings: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`.

```sql
UPDATE listas_compra
SET recordada_at = now()
WHERE id = ANY(string_to_array($1, ',')::int[])
  AND recordada_at IS NULL
```

`options.queryReplacement`: `={{ [$('Armar recordatorio').item.json.lista_ids] }}`

### Cambio 13 — agregar `Avisar recordatorio sin entregar por telegram` (Telegram)

```
=[<ASISTENTE>] El recordatorio de compra del consultorio {{ $('Armar recordatorio').item.json.consultorio_id }} no le llegó a ningún dentista (arriba tenés el aviso de cada uno).
Qué hacer: nada, se vuelve a intentar mañana a las 9. Si se repite, revisá Chatwoot o que los dentistas tengan charla con el asistente.
```

### Conexiones (una por línea)

- de `Call 'Generar lista de compras'` salida 1 (error) → `Avisar falla de lista por telegram` entrada 0
- de `Call 'Avisar a dentistas del consultorio'` salida 0 → `¿Le llegó la lista a alguien?` entrada 0
- de `¿Le llegó la lista a alguien?` salida 0 (true) → `Marcar lista enviada` entrada 0
- de `¿Le llegó la lista a alguien?` salida 1 (false) → `Avisar lista sin entregar por telegram` entrada 0
- de `Reintento de la lista` salida 0 → `Consultorios que compran mañana` entrada 0
- de `Call 'Avisar a dentistas del consultorio'1` salida 0 → `¿Llegó el recordatorio?` entrada 0
- de `¿Llegó el recordatorio?` salida 0 (true) → `Marcar recordatorio enviado` entrada 0
- de `¿Llegó el recordatorio?` salida 1 (false) → `Avisar recordatorio sin entregar por telegram` entrada 0
- el resto queda igual (`Call 'Generar lista de compras'` salida 0 → `Armar mensaje de lista` sigue).

Posiciones: los nodos nuevos a la derecha de su rama, sin pisar a los que
están; `Reintento de la lista` arriba de `Avanzar fechas de compra`.

## Verificación

### Qué se puede preparar y con qué

- `db.py` escribe `clientes`, `turnos`, `movimientos_stock` y
  `mensajes_historial`; **no** `consultorios`, `insumos` ni `listas_compra`.
  Lo de esas tres lo corre Dueño en el SQL Editor (bloques de abajo), o
  Claude con `apply_migration` si Dueño da el OK explícito.
- El consultorio de prueba es `<CP>` (2 insumos, un solo dentista, `<D2>`,
  sin charla). Hoy está con todo en NULL y `avisos_stock_activos = false`
  (leído el 28/10).
- El borrador se corre a mano con `execute_workflow` (`triggerNodeName`). La
  rama de la lista se prueba por **`Reintento de la lista`**, que no pasa por
  `Avisar críticos` ni por el recordatorio. Solo el caso del recordatorio usa
  `Schedule Trigger`.
- Ninguno usa OpenAI. Si Dueño contesta los mensajes de prueba, el bot no
  responde hasta que haya crédito.

### Preparación

1. Claude anota los valores de antes de `<CP>` **y del consultorio 1**
   (`consultorios`: `proxima_compra`, `dias_entre_compras`,
   `avisos_stock_activos`, `lista_enviada_para`; y los `stock_actual` de los
   insumos de `<CP>`), y la cantidad de listas de cada uno (lectura).
2. `db.py`: el 36 pasa a `consultorio_id = <CP>`. Así le llega la lista a
   Dueño y a `<D2>` le toca el Telegram "sin conversación".
3. Dueño, SQL Editor (reinicio, se repite cuando un caso lo pide):

```sql
UPDATE listas_compra SET estado = 'vencida' WHERE consultorio_id = <CP> AND estado = 'pendiente';
UPDATE consultorios SET avisos_stock_activos = true, dias_entre_compras = 7, lista_enviada_para = NULL,
  proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
WHERE id = <CP>;
```

### Casos

**Inicio de la prueba (UTC):** 2026-10-29 04:30 (Sonnet). Ids reales leídos
ese día: `<CP>` = 2 (el 3 del plan de stock ya no existe), `<D2>` = 12; el 36
es `clientes.id` 36 con charla (`conversation_id` 99) y tiene
`consultorio_id` NULL antes de la prueba (`db.py` lo pasó a 2). Valores de
antes: consultorios 1 y 2 con `proxima_compra`, `dias_entre_compras` y
`lista_enviada_para` NULL y `avisos_stock_activos` false; insumos de `<CP>`:
20 con `stock_actual` 0 y 21 con 10; `listas_compra` vacía (0 filas en total);
los dentistas 9, 10 y 12 sin historial (sin charla).

Van en este orden: el recordatorio (R) usa las listas que deja L4, y L5 las
vence. Nunca se corre una ejecución a mano mientras otra sigue corriendo
(decisión 6).

| # | Cómo | Esperado | Qué queda en la base | Tipo |
|---|---|---|---|---|
| L0 | Sin preparar nada (`<CP>` y el 1 apagados) → `Reintento de la lista` | No sale nada. En la ejecución corren solo `Reintento de la lista` y `Consultorios que compran mañana` (0 filas): ni `Avanzar fechas`, ni el recordatorio, ni `Avisar críticos` | Sin cambios | nuevo |
| L1 | Reinicio. Envío que falla: `db.py` agrega en `mensajes_historial` una fila más nueva del 36 con `conversation_id` 999999 → `Reintento de la lista` | Telegram "falló el envío por Chatwoot" (36) y "sin conversación" (`<D2>`); `enviados: 0`; Telegram "no le llegó a ningún dentista" con el id de `<CP>` | `lista_enviada_para` sigue NULL; listas `pendiente` nuevas de `<CP>` | nuevo |
| L2 | Borrar la fila del 999999 con `db.py` → `Reintento de la lista` otra vez (simula la pasada de las 13) | Al 36 le llega la lista; las listas de L1 quedan `vencida` y hay otras nuevas `pendiente` | `lista_enviada_para` = mañana; una fila `assistant` nueva del 36 | nuevo |
| L3 | `Reintento de la lista` otra vez | No sale nada (la marca frena) | Sin listas nuevas | no romper |
| L4 | Dos consultorios en la misma corrida (🟡 16): Dueño pone el consultorio 1 con `proxima_compra` = mañana, `dias_entre_compras` = 7, `avisos_stock_activos` = true, `lista_enviada_para` NULL; reinicio de `<CP>` → `Reintento de la lista` | Al 36 le llega la lista **de `<CP>`** (sus insumos, no los del 1); Telegram "sin conversación" por los dentistas 9 y 10 y "no le llegó a ningún dentista" con el id **1** | `<CP>` marcado = mañana; el 1 sigue NULL. Enseguida, limpieza del consultorio 1 (abajo) | nuevo |
| R1 | Recordatorio que falla: Dueño corre 48 h para atrás el `created_at` de las listas `pendiente` de `<CP>` (las de L4); `db.py` vuelve a poner la fila del 999999 → `Schedule Trigger` | Telegram "el recordatorio no le llegó a ningún dentista" | `recordada_at` sigue NULL | nuevo |
| R2 | Borrar la fila del 999999 → `Schedule Trigger` otra vez | Al 36 le llega **un** recordatorio con todos los proveedores de `<CP>` | `recordada_at` con fecha en **todas** las listas pendientes de `<CP>` (si son dos, las dos: prueba el `lista_ids` con coma) | nuevo |
| R3 | `Schedule Trigger` otra vez | No llega otro recordatorio | Sin cambios | no romper |
| L5 | Lista vacía: reinicio; Dueño sube el `stock_actual` de los insumos de `<CP>` a 1000 → `Reintento de la lista` → otra vez | 1ª: al 36 le llega "Por ahora no hace falta comprar nada"; 2ª: nada | `lista_enviada_para` = mañana; ninguna lista nueva | nuevo |
| L6 | Falla del generador, falla entera de `Avisar a dentistas…`, falla definitiva de una marca | No se pueden forzar sin cambiar la estructura de la base (`consumo_por_compra` tiene un CHECK > 0) | Se revisa en Validar: error del generador → Telegram, sin marca; `Armar mensaje de lista` usa `itemMatching` (Codex confirmó en el código que el enlace sigue por la salida de error, hallazgo 10); `enviados` ausente → false; marcas con `queryBatching: independently` y reintento | lectura |

### Resultado (29/10, Sonnet; `lector` leyó las ejecuciones)

El workflow siguió en borrador, sin publicar, y sin cambios. Todos los casos
dieron lo esperado:

| # | Ejecución | Resultado |
|---|---|---|
| L1 | 19293 | Envío con 404 (conversación 999999): Telegram "falló el envío" (36) y "sin conversación" (`<D2>`), `enviados: 0`, Telegram "no le llegó a ningún dentista" con el id 2; sin marca, lista 18 `pendiente` |
| L2 | 19296 | Sin la fila 999999 le llegó al 36 (Chatwoot 6036); `listas_vencidas: 1` (la 18), lista 19 nueva; `Marcar lista enviada` corrió; `lista_enviada_para` = mañana |
| L3 | 19300 | `Consultorios que compran mañana` con 0 filas; no corrió ningún otro nodo |
| L4 | 19301 | Dos consultorios en la misma corrida: la lista de `<CP>` (id 2) llegó con sus insumos (6037), Telegram "sin conversación" de los dentistas 9 y 10 y "no le llegó" con el id **1**; el 2 marcado y el 1 sigue NULL (🟡 16 ✅) |
| R1 | 19307 | Recordatorio con envío fallido: Telegram "el recordatorio no le llegó a ningún dentista" (177); `recordada_at` NULL; `Avisar críticos` sin avisos |
| R2 | 19311 | Un recordatorio al 36 (6038) con los dos proveedores; `lista_ids` = "21,22" y las dos listas con `recordada_at` (la coma funciona) |
| R3 | — | Leído con la misma consulta del workflow: 0 candidatas, no saldría otro recordatorio |
| L0, L6 | — | No corridos. L0 lo cubre L3 (0 filas corta todo, aunque con el reinicio hecho y no con ambos apagados). L6 se revisó en Validar |
| L5 | 21549, 21553 | **Corrido el 10/11 (Opus, inicio 22:50:55 UTC)**, preparación y limpieza con `apply_migration` (OK de Dueño) y `db.py`. 1ª: `listas: []`, al 36 le llegó "Mañana es día de compras. Por ahora no hace falta comprar nada.", `enviados: 1`, marca puesta (`lista_enviada_para` = 2026-11-11), 0 listas creadas. 2ª: `Consultorios que compran mañana` con 0 filas, no corrió nada más. Limpieza verificada: consultorios 1 y 2 en NULL/false, insumos 20 = 0 y 21 = 10, `listas_compra` e ítems en 0, el 36 sin consultorio y sin mensajes de prueba |

Ids reales: `<CP>` = 2, `<D2>` = 12. Dos cosas que el plan no decía: el
consultorio de prueba del plan de stock (id 3) ya no existe, y para probar la
coma de R2 sumé a mano una segunda lista pendiente con proveedor. Limpieza
hecha el mismo día: consultorios 1 y 2 en NULL/false, `listas_compra` y sus
ítems en 0, insumos 20 = 0 y 21 = 10 como estaban, cliente 36 en NULL y sus
mensajes de prueba (desde 04:30 UTC) borrados. Falta lo de la bandeja con
crédito (`casos.md`, `## Prueba general pendiente`).

R1-R3 corren por `Schedule Trigger`, así que también corren `Avanzar fechas
de compra` y `Avisar críticos`: con `proxima_compra` = mañana no avanza nada, y
`Avisar críticos` solo le puede escribir al 36 (el consultorio 1 ya se apagó
después de L4).

**No romper, por la bandeja (con crédito):** es M, así que va
`pruebas/casos.md` entero con los críticos 2-3 veces. No traba esta tanda (no
cambia ningún agente ni nada que llamen), así que se anota en `casos.md`,
`## Prueba general pendiente` (memoria "Prueba general al final").

## Parte de monitoreo — pruebas desde 2026-10-29 04:30 UTC

Codex (`gpt-6.1-sol`, `medium`, solo lectura, 10/11) leyó las ejecuciones de
`Ih33GYNAknuIGfEu`, `01UuCF3kex78L22W` y `otYrSWpO3WHdnBSQ` en la ventana de la
prueba. Claude controló L4 a mano y coincide: `Armar mensaje de lista` dejó
cada lista con su consultorio, el 2 fue por true y se marcó, y el 1 fue al
Telegram.

- ✅ L1 — ejec. 19293
- ✅ L2 — ejec. 19296
- ✅ L3 — ejec. 19300
- ✅ L4 — ejec. 19301
- ✅ R1 — ejec. 19307
- ✅ R2 — ejec. 19311
- Errores sueltos: ninguno.

Re-listado 10/11: el borrador `Ih33` sigue en `2026-10-28T16:32:54.652Z`.
`Avisar a dentistas del consultorio` se publicó de nuevo el 09/11 (portugués);
sigue devolviendo `{ ok, dentistas, enviados }`, así que el If no cambia. Sumó
un `texto_pt` opcional que este cron no manda: un dentista en `pt-BR`
recibiría la lista en español. No es de este plan (es del de portugués).

### Limpieza (siempre, aunque algo falle)

- Después de L4, Dueño vuelve el consultorio 1 a lo anotado y borra las
  listas que L4 le creó, si creó alguna (con sus ítems).
- Al final, Dueño: listas de `<CP>` de la prueba borradas (con sus ítems),
  `stock_actual` de sus insumos y `<CP>` de vuelta a lo anotado.
- `db.py`: el 36 de vuelta a `consultorio_id` NULL, la fila del 999999
  borrada si quedó, y los mensajes de prueba del 36 en `mensajes_historial`
  desde la hora de inicio.
- Claude verifica que las cantidades de listas y los valores anotados
  quedaron como al principio.

## Próximos pasos

1. ✅ (28/10) Plan escrito (Opus).
2. ✅ (28/10) Revisión de Codex: 12 puntos, todos incorporados (abajo,
   `## Revisión de Codex (28/10)`).
3. ✅ (28/10) OK de Dueño, construido por Codex y validado ("Coincide").
3b. ✅ (29/10, Sonnet) Etapa 4 (Probar): L1-L4 y R1-R2 pasaron, R3 leído
   con la consulta del workflow; limpieza hecha. Detalle en `### Resultado`.
   **Sigue: etapa 5 (Monitorear)**, y de ahí la 7. Pendiente de la etapa 4:
   anotar en `casos.md`, `## Prueba general pendiente`, la regresión con
   crédito.
4. ✅ (10/11) Etapa 5 todo ✅, L5 corrido, y en la 7: 🟠 6 y 🟡 16 marcados ✅
   en el reporte del 26/10, y anotado en el paso 46 de `control-de-stock.md`
   que la lista ya se reintenta sola (con el aviso de que no manda
   `texto_pt`).

## Revisión de Codex (28/10)

Codex (`gpt-6.1-sol`, `high`, solo lectura). Nombres, tipos, conexiones y los
tres `updatedAt` coinciden con el encabezado.

| # | Hallazgo | Qué se hizo |
|---|---|---|
| 1 | Envío parcial y después el sub-workflow se rompe → se repite a quien ya lo tenía (patrón 39) | Aceptado y escrito en la decisión 6 |
| 2 | Las marcas van después de todos los envíos: si fallan, pueden ser varios consultorios | Decisión 6; `queryBatching: independently` en los Postgres nuevos |
| 3 | Dos corridas a la vez mandan dos veces; vencer listas no lo evita | Decisión 6; regla en los casos: nunca correr a mano encima de otra |
| 4 | Los dos SELECT nuevos quedan sin reintento (patrón 36) | `retryOnFail` en los cambios 1 y 9 |
| 5 | Saltear `casos.md` contradice AGENTS.md | Va a `## Prueba general pendiente` de `casos.md` |
| 6 | Faltan casos | L0 (cero elegibles, el reintento no corre las otras ramas), L5 (lista vacía), R2 con dos `lista_ids`; L4 cubre dos consultorios. La falla del generador y la del enviador no se pueden forzar (CHECK de la base): L6 de lectura |
| 7 | R1 apuntaba a listas que L4 ya había vencido; faltaba anotar el consultorio 1 | Orden nuevo de casos y preparación con los dos |
| 8 | Parámetros del If y del Schedule implícitos; `queryBatching`; `n8n_validate_workflow` no lo tiene Codex | Escritos en el encargo; la validación por id la corre Claude en la etapa 3 |
| 9 | `catch` vacío en el cambio 4 descartaba el resultado callado | Ahora corta con error (decisión 1b) |
| 10 | Confirmado: `executeWorkflow` en `mode: each` deja `pairedItem` por ítem, también en la salida de error | — |
| 11 | Confirmado: If con `enviados` ausente va a false sin error | — |
| 12 | Confirmado: Postgres `executeQuery` corre la consulta por cada ítem | — |
