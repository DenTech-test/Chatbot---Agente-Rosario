> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 1. Planificar (falta revisión de Codex y OK de Dueño)
> - [ ] 1 Planificar (OK Dueño AAAA-MM-DD)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo** (updatedAt al planificar, 2026-10-12, leídos por MCP):
> - `Generar lista de compra` (`Ih33GYNAknuIGfEu`, cron, apagado): 2026-10-02T20:59:44.271Z
> - `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`): 2026-10-06T22:18:24.526Z
> - `Stock` (`p3z8kXAtFMURi26C`): 2026-10-05T05:18:52.823Z
> - `Asesor dentista` (`ATCmt3cnHKezcwZw`): 2026-10-09T22:59:39.123Z (la fila de `node-list-sistema.md` está vieja: dice 10-03)
> - Nuevos: `Avisar a dentistas del consultorio`, `Consultar listas de compra`, `Registrar compra`, `Avisar críticos`
> - Sin cambios (solo se llama): `Generar lista de compras` (`01UuCF3kex78L22W`): 2026-10-02T20:59:44.271Z

# Stock pasos 42 y 43 — lista de compra a los dentistas y aviso de críticos

> **Para que Dueño revise antes del OK (12/10):**
> 1. **Interruptor de seguridad.** Hoy, publicar el aviso de críticos les
>    escribiría a los dentistas reales del consultorio 1 con la semilla
>    ficticia. Ver "Contexto" (último punto, "Riesgo") y la decisión 1.
> 2. **El "sí" a la lista no llegaba a Stock.** El Clasificador del Asesor no
>    ve los mensajes de los crons. Ver "Contexto" (punto del `Clasificador`),
>    la decisión 7 y el Cambio H.
> 3. **SQL que corre Dueño.** Son tres piezas: la migración (Cambio 0), la
>    preparación del consultorio de prueba y la limpieza (las dos en
>    "Verificación"). El porqué está en la decisión 12.

## Contexto

El 12/10 Dueño pidió construir ya los pasos 42 y 43 de `control-de-stock.md`.
El bloque E de `cuestionario-clinica.md` les promete a los dentistas dos cosas:
antes de cada compra les llega la lista separada por lugar, y el primero que
confirma la cierra; y si algo que no les deja atender se está por terminar,
les avisa en el momento. Hasta que esto exista, ese texto no se manda.

Cómo está hoy, leído en n8n y en la base el 12/10:

- **Paso 41 hecho.** `Generar lista de compras` crea las listas en la base, una
  por proveedor, y vence las pendientes viejas. El cron `Generar lista de
  compra` (09:00, apagado) lo llama para los consultorios que compran mañana.
  **Nadie manda la lista y nadie la confirma** (tema 18 de
  `hallazgos-documentacion.md`).
- **No hay tool ni sub-workflow de compra.** La base ya está preparada:
  - `movimientos_stock.tipo` acepta `'compra'`.
  - `listas_compra` tiene `estado` (`pendiente`/`comprada`/`vencida`),
    `confirmada_por`, `confirmada_at` y el índice único
    `listas_una_pendiente_uq` (una pendiente por proveedor).
  - En `listas_compra_items`, `cantidad_recibida` queda en NULL hasta la
    confirmación.
- **`proxima_compra` no avanza nunca.** Si queda en el pasado, el cron no
  vuelve a generar listas (bloque "Pendiente para el paso 42" del paso 41).
- **Stock v14** dice en el pipeline 5 que listas y alertas "todavía no están".
- **El Asesor tiene un `Clasificador`** (`chainLlm`) que decide stock o agenda
  mirando "Último mensaje del bot", y ese dato sale de `n8n_chat_histories`.
  Los crons guardan sus mensajes en `mensajes_historial`, otra tabla. Así, un
  "listo, ya compramos" no sabría que contesta a la lista: el mismo hueco que
  tapó el Asesor v20 con "Turnos sin marcar".
- **Riesgo.** El consultorio 1 tiene a los dos dentistas reales (A y B), y la
  semilla ficticia tiene 3 insumos críticos (guantes, barbijos, anestesia).
  Sin un interruptor, publicar el aviso de críticos les escribiría por WhatsApp
  con datos falsos.

## Alcance

**Entra:**
- Mandar la lista de compra.
- Confirmarla por excepción: el primero que confirma la cierra y se avisa al
  resto.
- Recordatorio único si nadie confirma.
- Avance automático de `proxima_compra`.
- Aviso inmediato de críticos.
- Interruptor por consultorio.
- Ruteo en el Clasificador.
- Stock v15.

**No entra:**
- Prender el cron y los avisos: es el paso 46, con los temas 19 y 21
  (`errorWorkflow` y `onError` de los crons).
- Arreglar el `consultorio_id` fijo en 1 de los llamadores de `Sincronizar`
  (temas 14 y 15, multi-consultorio).
- Compras por fuera de la lista: siguen por el pipeline 2 (ajuste), como hoy.

## Decisiones (con el porqué)

Todas son técnicas: tienen una respuesta mejor, así que no hizo falta
preguntar. Si Dueño no está de acuerdo con alguna, se cambia antes del OK.

### 1. Interruptor por consultorio: `consultorios.avisos_stock_activos`

Es una columna nueva, `boolean NOT NULL DEFAULT false`. Todo mensaje de stock
que sale solo la mira: la lista, el recordatorio, el "ya está cargada" y el
aviso de críticos. El cron tampoco genera listas si está apagada. Se prende en
el paso 46, junto con los crons.

**Por qué:** protege a los dentistas reales mientras la semilla sea ficticia y
deja probar todo con un consultorio de prueba. Los otros crons usan
`hora_cierre_dia IS NOT NULL` como interruptor, pero eso mezcla dos cosas: una
hora con un sí/no. Para el multi-clínica sirve que cada clínica prenda los
avisos cuando cargó su stock real.

### 2. Un solo enviador: sub-workflow `Avisar a dentistas del consultorio`

Copia el armado probado de `Enviar cierre de día`:
1. El `conversation_id` sale del último mensaje en `mensajes_historial`.
2. Un loop por dentista.
3. HTTP Request a Chatwoot.
4. Telegram si falla o si el dentista no tiene conversación.
5. `INSERT` en `mensajes_historial`.

Siempre devuelve un ítem.

**Por qué:** hay cuatro usos del mismo envío. Si mañana cambia cómo se manda
(plantillas de Meta, `pase-a-produccion.md`), se arregla en un solo lugar.

### 3. El estado de la compra se deriva de los datos (decisión 25)

No hay tabla de "sesión de compra". El agente pregunta por las listas
`pendiente` del consultorio con una tool nueva (`Consultar listas de compra`).
Una respuesta tardía, repetida o desordenada no rompe nada.

### 4. "El primero que confirma la cierra" (decisión 11) se resuelve en una sola consulta SQL

`Registrar compra` hace todo en una sentencia:
1. `UPDATE listas_compra … WHERE estado = 'pendiente' AND id IN (…)
   RETURNING`.
2. Solo con las listas que **este** dentista cerró: completa
   `cantidad_recibida` (la excepción o, si no hay, la sugerida), inserta los
   movimientos `'compra'` (cantidad × `consumo_por_compra`, porque el stock va
   en unidad de consumo) y sube `stock_actual`.
3. Las listas que otro ya había cerrado vuelven en `ya_cargadas`, con quién y
   cuándo.

**Por qué:** Postgres bloquea la fila durante el `UPDATE … WHERE estado =
'pendiente'`. Si dos dentistas confirman a la vez, el segundo encuentra la
lista ya `comprada` y no suma nada. Cualquier versión con "leer y después
escribir" deja una ventana donde se suma dos veces.

### 5. `proxima_compra` avanza sola, no cuando se confirma

El primer nodo del cron de las 09:00 corre la fecha vencida al próximo ciclo
(`+ dias_entre_compras` las veces que haga falta).

**Por qué:** si avanzara al confirmar, un olvido frenaría las listas para
siempre. Así, una compra sin confirmar solo deja el stock sin sumar, y la lista
siguiente lo vuelve a sugerir, que es la señal correcta. La planilla sigue
viendo la fecha real hasta el día de la compra.

### 6. Un solo recordatorio

El día después de la compra, el mismo cron le recuerda una vez al consultorio
cada lista `programada` que siga `pendiente`. Columna nueva
`listas_compra.recordada_at`. Si tampoco contestan, la lista vence sola cuando
se genera la siguiente (ya lo hace el paso 41).

**Por qué:** uno solo, porque insistir es lo que hace que dejen de contestar
(mismo criterio que la decisión 19).

### 7. Ruteo: dato nuevo "Lista de compra pendiente" en el Clasificador del Asesor

`Traer agenda del dentista` calcula `lista_pendiente`: hay una lista
`pendiente` del consultorio del dentista y el consultorio tiene los avisos
prendidos. `Edit Fields` la pasa al `Clasificador`, que suma una línea a la
definición de stock y una línea de contexto.

El prompt del `AI Agent` del Asesor **no cambia**: el pipeline 7 ya deriva
"una compra que llegó", y el Clasificador va antes.

**Por qué:** es el mismo arreglo que "Turnos sin marcar" (v20), con datos
derivados, y cambia lo mínimo.

### 8. Stock v15: pipeline nuevo "10. Confirmar compra"

El agente:
1. Consulta las listas.
2. Arma las excepciones eligiendo el `item_id` de la lista, nunca comparando
   texto (decisión 35).
3. No pide confirmación si el mensaje es claro (decisión 23).
4. Registra.
5. Contesta qué cargó o quién ya la había cargado.

Las cantidades van **en la unidad de compra de la lista** (cajas). Es una
excepción a la regla dura 4, porque la conversión la hace la base con
`consumo_por_compra`. El pipeline 5 deja de decir que las listas "todavía no
están".

### 9. Una sola definición de "se está terminando": vista `estado_compra_insumos`

La vista tiene el mismo `CASE` que hoy usa la planilla (`Comprar ya` / `Sumar a
la próxima compra` / `Sin datos` / `—`), con la regla de `stock_minimo`
incluida. La planilla pasa a leerla y el aviso de críticos también.

**Por qué:** si fueran dos copias del `CASE`, la planilla podría decir "Comprar
ya" sin aviso, o al revés. Es el mismo principio que la decisión 27: un solo
umbral para todo.

### 10. Aviso de críticos (paso 43): sub-workflow `Avisar críticos`, sin repetir

1. Una consulta pone `alerta_critico_at = NULL` a los que salieron de "Comprar
   ya" (por ejemplo, después de una compra).
2. Otra marca `alerta_critico_at = now()` a los críticos en "Comprar ya" que no
   estaban marcados (`UPDATE … RETURNING`, atómico) y avisa solo por esos.

Columna nueva `insumos.alerta_critico_at`. Solo corre entre las 08:00 y las
21:00 de {{CIUDAD}} y con el interruptor prendido. Fuera de horario no marca
nada y el aviso sale en la próxima pasada.

No crea una lista con `motivo 'critico'`: chocaría con el índice único si hay
una programada pendiente del mismo proveedor, y la decisión 12 solo pide
avisar.

### 11. El aviso de críticos se dispara desde `Sincronizar pantalla de stock`

Por ese sub-workflow ya pasan el cierre de día, el ajuste, el recuento, agregar
insumo y el cron de la planilla. Una sola rama nueva cubre todo:
- va en paralelo, arriba de la de la planilla;
- no espera a que termine (`waitForSubWorkflow: false`);
- con `onError: continueRegularOutput`.

Así, si Google falla (la credencial en Testing vence sola), el aviso sale
igual. El cron de las 09:00 también lo llama, como red de seguridad.

`Avisar críticos` **no recibe consultorio**: revisa todos los que tienen el
interruptor prendido. Hay un n8n por clínica (`pase-a-produccion.md`), así que
son pocos. Además, esquiva el `consultorio_id` fijo en 1 de los llamadores
(tema 14).

### 12. Pruebas en un consultorio de prueba, nunca en el 1

`claude_pruebas` no puede escribir en `insumos` (`pruebas/casos.md`,
"Limpieza"). Por eso la semilla y la limpieza son SQL que corre Dueño. Están
abajo, en "Verificación".

## Encargo para el constructor

**Valores con marcadores.** Los reales están en `config/datos-clinica.local.md`:
- host de Chatwoot: `<CHATWOOT_HOST>`, con la misma cuenta que usa `Enviar
  cierre de día`;
- chat de Telegram: `<TELEGRAM_CHAT_ID>`.

**Credenciales (ids de n8n):**
- Postgres `BxgCJtUlvqAcshZQ` ("Postgres account").
- Header Auth de Chatwoot `FYcxpI51skYx27JV`.
- Telegram `MPve2V985WcfShFv` ("Aviso de errores").

**Zona horaria:** en SQL, `'America/Argentina/Buenos_Aires'`, igual que el
resto de Stock.

**No tocar:**
- `Generar lista de compras` (`01UuCF3kex78L22W`).
- Los nodos de agenda del Asesor y el prompt de su `AI Agent`.
- Las tools existentes de Stock.
- Los nodos de la planilla en `Sincronizar`, salvo la consulta del Cambio E2.

**Terminó cuando:**
- `n8n_validate_workflow` no da errores en los 7 workflows.
- Cada sub-workflow nuevo devuelve siempre exactamente 1 ítem, con 0 filas
  también.
- No se publicó nada.

### Cambio 0 — Migración de la base (la corre Dueño en el SQL Editor; Claude la verifica después)

```sql
BEGIN;

ALTER TABLE consultorios
  ADD COLUMN avisos_stock_activos boolean NOT NULL DEFAULT false;
ALTER TABLE insumos ADD COLUMN alerta_critico_at timestamptz;
ALTER TABLE listas_compra ADD COLUMN recordada_at timestamptz;

CREATE VIEW estado_compra_insumos WITH (security_invoker = true) AS
WITH co AS (
  SELECT id, proxima_compra, dias_entre_compras, dias_colchon_compra,
         (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date AS hoy
  FROM consultorios
),
base AS (
  SELECT i.id, i.consultorio_id, i.nombre, i.stock_actual, i.unidad_consumo,
         i.unidad_compra, i.es_critico, i.stock_minimo, i.dias_alerta,
         i.proveedor_id, c.consumo_diario,
         co.proxima_compra, co.dias_entre_compras, co.dias_colchon_compra, co.hoy,
         GREATEST(0, co.proxima_compra - co.hoy) AS dias_hasta_compra
  FROM insumos i
  JOIN co ON co.id = i.consultorio_id
  LEFT JOIN consumo_diario_insumos c ON c.insumo_id = i.id
  WHERE i.activo
)
SELECT b.id AS insumo_id, b.consultorio_id, b.nombre, b.stock_actual,
       b.unidad_consumo, b.unidad_compra, b.es_critico, b.proveedor_id,
       b.consumo_diario, b.hoy,
  CASE
    WHEN b.stock_actual <= 0 THEN 'Comprar ya'
    WHEN b.stock_minimo IS NOT NULL AND b.stock_actual <= b.stock_minimo THEN 'Comprar ya'
    WHEN b.consumo_diario IS NULL THEN 'Sin datos'
    WHEN b.consumo_diario = 0 THEN '—'
    WHEN b.proxima_compra IS NULL OR b.dias_entre_compras IS NULL THEN
      CASE WHEN b.stock_actual / b.consumo_diario <= b.dias_alerta
           THEN 'Sumar a la próxima compra' ELSE '—' END
    WHEN b.stock_actual <= b.consumo_diario
           * (b.dias_hasta_compra + CASE WHEN b.es_critico THEN b.dias_colchon_compra ELSE 0 END)
      THEN 'Comprar ya'
    WHEN b.consumo_diario * (b.dias_entre_compras + b.dias_colchon_compra)
           - GREATEST(0, b.stock_actual - b.consumo_diario * b.dias_hasta_compra) > 0
      THEN CASE WHEN b.proxima_compra < b.hoy
                THEN 'Comprar ya' ELSE 'Sumar a la próxima compra' END
    ELSE '—'
  END AS estado
FROM base b;

REVOKE ALL ON estado_compra_insumos FROM anon, authenticated;
GRANT SELECT ON estado_compra_insumos TO n8n_app;

COMMIT;
```

Después de correrla, Claude verifica (lectura):
- Que existen las 3 columnas y la vista.
- Que `SELECT estado FROM estado_compra_insumos WHERE consultorio_id = 1` da
  lo mismo que la consulta actual de la planilla (caso 11).
- Que `n8n_app` puede leer la vista.

### Cambio A — workflow nuevo `Avisar a dentistas del consultorio`

Settings: `executionOrder: v1`, `callerPolicy: workflowsFromSameOwner`,
`timezone: America/Argentina/Buenos_Aires`.

**A1. `When Executed by Another Workflow`** (`executeWorkflowTrigger` v1.2).
Inputs:
- `consultorio_id` (number)
- `texto` (string)
- `excepto_dentista_id` (number)

**A2. `Dentistas del consultorio`** (Postgres v2.7, Execute Query).
`alwaysOutputData: true`. Query Replacement:
`={{ [$json.consultorio_id, $json.excepto_dentista_id || 0] }}`.

```sql
SELECT d.id::int AS dentista_id,
       d.nombre  AS dentista_nombre,
       d.numero  AS telefono,
       (SELECT h.conversation_id
          FROM mensajes_historial h
         WHERE h.telefono = d.numero
         ORDER BY h.created_at DESC
         LIMIT 1) AS conversation_id
FROM clientes d
JOIN consultorios c ON c.id = d.consultorio_id
WHERE d.rol = 'dentista'
  AND c.id = $1::int
  AND c.avisos_stock_activos
  AND d.id <> $2::bigint
ORDER BY d.id
```

**A3. `¿Hay a quién avisar?`** (If v2.3, `and`, `typeValidation: loose`).
Dos condiciones:
- `={{ $json.dentista_id }}` number `exists`;
- `={{ $('When Executed by Another Workflow').first().json.texto }}` string
  `notEmpty`.

**A4. `Loop Over Items`** (`splitInBatches` v3, opciones vacías).

**A5. `¿Tiene conversación?`** (If v2.3).
`={{ $('Loop Over Items').item.json.conversation_id }}` string `notEmpty`.

**A6. `Enviar al dentista`** (HTTP Request v4.5). Igual que `Enviar cierre al
dentista` de `Enviar cierre de día`:
- `POST` a `=https://<CHATWOOT_HOST>/api/v1/accounts/<n>/conversations/{{ $('Loop Over Items').item.json.conversation_id }}/messages`;
- header `Content-Type: application/json`;
- body `content` = `={{ $('When Executed by Another Workflow').first().json.texto }}`;
- credencial `FYcxpI51skYx27JV`;
- `onError: continueErrorOutput`.

**A7. `Guardar en el historial`** (Postgres v2.7). `onError: continueRegularOutput`.
Query Replacement:
`={{ [$('Loop Over Items').item.json.conversation_id, $('Loop Over Items').item.json.telefono, $('When Executed by Another Workflow').first().json.texto] }}`.

```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```

**A8. `Avisar sin conversación`** (Telegram v1.2). `onError: continueRegularOutput`.
- chat `<TELEGRAM_CHAT_ID>`, credencial `MPve2V985WcfShFv`;
- texto: `=No pude mandar un aviso de stock a {{ $('Loop Over Items').item.json.dentista_nombre }}: no tiene una conversación registrada.`

**A9. `Avisar falla de envío`** (Telegram v1.2). Igual que A8, con el texto:
`=No pude mandar un aviso de stock a {{ $('Loop Over Items').item.json.dentista_nombre }}: falló el envío por Chatwoot.`

**A10. `Resumen`** (Code v2, `runOnceForAllItems`). `executeOnce: true`.

```js
const dentistas = $('Dentistas del consultorio').all().filter(i => i.json.dentista_id);
return [{ json: { ok: true, dentistas: dentistas.length } }];
```

**Conexiones:**
- de `When Executed by Another Workflow` salida 0 → `Dentistas del consultorio`
- de `Dentistas del consultorio` salida 0 → `¿Hay a quién avisar?`
- de `¿Hay a quién avisar?` salida 0 (true) → `Loop Over Items`
- de `¿Hay a quién avisar?` salida 1 (false) → `Resumen`
- de `Loop Over Items` salida 0 (done) → `Resumen`
- de `Loop Over Items` salida 1 (loop) → `¿Tiene conversación?`
- de `¿Tiene conversación?` salida 0 → `Enviar al dentista`
- de `¿Tiene conversación?` salida 1 → `Avisar sin conversación`
- de `Enviar al dentista` salida 0 → `Guardar en el historial`
- de `Enviar al dentista` salida 1 (error) → `Avisar falla de envío`
- de `Guardar en el historial` salida 0 → `Loop Over Items`
- de `Avisar sin conversación` salida 0 → `Loop Over Items`
- de `Avisar falla de envío` salida 0 → `Loop Over Items`

### Cambio B — workflow nuevo `Consultar listas de compra` (tool de Stock)

**B1. Trigger.** Input `dentista_id` (number).

**B2. `Consultar listas`** (Postgres v2.7). `alwaysOutputData: true`.
Query Replacement: `={{ [$json.dentista_id] }}`.

```sql
WITH d AS (SELECT consultorio_id FROM clientes WHERE id = $1::bigint)
SELECT jsonb_build_object(
  'sin_consultorio', COALESCE((SELECT consultorio_id IS NULL FROM d), true),
  'pendientes', COALESCE((
    SELECT jsonb_agg(jsonb_build_object(
      'lista_id', l.id::int,
      'proveedor', COALESCE(p.nombre, 'Sin proveedor'),
      'creada', to_char(l.created_at AT TIME ZONE 'America/Argentina/Buenos_Aires', 'DD/MM'),
      'items', (SELECT jsonb_agg(jsonb_build_object(
                  'item_id', it.id::int,
                  'insumo', i.nombre,
                  'cantidad', it.cantidad_sugerida::float8,
                  'unidad', i.unidad_compra) ORDER BY i.nombre)
                FROM listas_compra_items it JOIN insumos i ON i.id = it.insumo_id
                WHERE it.lista_id = l.id)
    ) ORDER BY p.nombre NULLS LAST)
    FROM listas_compra l
    JOIN d ON d.consultorio_id = l.consultorio_id
    LEFT JOIN proveedores p ON p.id = l.proveedor_id
    WHERE l.estado = 'pendiente'), '[]'::jsonb),
  'compradas_recientes', COALESCE((
    SELECT jsonb_agg(jsonb_build_object(
      'lista_id', l.id::int,
      'proveedor', COALESCE(p.nombre, 'Sin proveedor'),
      'confirmada_por', c.nombre,
      'confirmada', to_char(l.confirmada_at AT TIME ZONE 'America/Argentina/Buenos_Aires', 'DD/MM HH24:MI')
    ) ORDER BY l.confirmada_at DESC)
    FROM listas_compra l
    JOIN d ON d.consultorio_id = l.consultorio_id
    LEFT JOIN proveedores p ON p.id = l.proveedor_id
    LEFT JOIN clientes c ON c.id = l.confirmada_por
    WHERE l.estado = 'comprada' AND l.confirmada_at > now() - interval '7 days'), '[]'::jsonb)
) AS resultado
```

**B3. `Armar respuesta`** (Code v2).

```js
const t = $('When Executed by Another Workflow').first().json;
if (!t.dentista_id) return [{ json: { error: true, mensaje: 'Falta dentista_id' } }];
const r = $('Consultar listas').first().json.resultado;
if (!r) return [{ json: { error: true, mensaje: 'No se pudieron consultar las listas' } }];
return [{ json: { error: false, cantidad: r.pendientes.length, ...r } }];
```

**Conexiones:** Trigger → `Consultar listas` → `Armar respuesta`.

### Cambio C — workflow nuevo `Registrar compra` (tool de Stock)

**C1. Trigger.** Inputs:
- `dentista_id` (number)
- `lista_ids` (array)
- `excepciones` (array)

**C2. `Registrar compra`** (Postgres v2.7). `alwaysOutputData: true`.
Query Replacement:
`={{ [$json.dentista_id, JSON.stringify($json.lista_ids ?? []), JSON.stringify($json.excepciones ?? [])] }}`.

```sql
WITH d AS (
  SELECT id, consultorio_id, nombre FROM clientes WHERE id = $1::bigint
),
pedidas AS (
  SELECT DISTINCT x::bigint AS lista_id FROM jsonb_array_elements_text($2::jsonb) x
),
ganadas AS (
  UPDATE listas_compra l
  SET estado = 'comprada', confirmada_por = d.id, confirmada_at = now()
  FROM d
  WHERE l.consultorio_id = d.consultorio_id
    AND l.estado = 'pendiente'
    AND l.id IN (SELECT lista_id FROM pedidas)
  RETURNING l.id, l.proveedor_id
),
exc AS (
  SELECT (e->>'item_id')::bigint AS item_id,
         GREATEST(0, (e->>'cantidad')::numeric) AS cantidad
  FROM jsonb_array_elements($3::jsonb) e
),
items AS (
  UPDATE listas_compra_items it
  SET cantidad_recibida = COALESCE(
        (SELECT exc.cantidad FROM exc WHERE exc.item_id = it.id LIMIT 1),
        it.cantidad_sugerida)
  WHERE it.lista_id IN (SELECT id FROM ganadas)
  RETURNING it.id, it.lista_id, it.insumo_id, it.cantidad_recibida
),
mov AS (
  INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, dentista_id, confirmado, nota)
  SELECT it.insumo_id, 'compra', it.cantidad_recibida * i.consumo_por_compra,
         $1::bigint, true, 'Lista de compra ' || it.lista_id
  FROM items it JOIN insumos i ON i.id = it.insumo_id
  WHERE it.cantidad_recibida > 0
  RETURNING insumo_id, cantidad
),
stock AS (
  UPDATE insumos i
  SET stock_actual = i.stock_actual + s.delta, updated_at = now()
  FROM (SELECT insumo_id, sum(cantidad) AS delta FROM mov GROUP BY insumo_id) s
  WHERE i.id = s.insumo_id
  RETURNING i.id, i.nombre, i.stock_actual, i.unidad_consumo
)
SELECT jsonb_build_object(
  'sin_consultorio', COALESCE((SELECT consultorio_id IS NULL FROM d), true),
  'dentista_nombre', (SELECT nombre FROM d),
  'consultorio_id', (SELECT consultorio_id FROM d),
  'registradas', COALESCE((
    SELECT jsonb_agg(jsonb_build_object('lista_id', g.id::int,
             'proveedor', COALESCE(p.nombre, 'Sin proveedor')))
    FROM ganadas g LEFT JOIN proveedores p ON p.id = g.proveedor_id), '[]'::jsonb),
  'items', COALESCE((
    SELECT jsonb_agg(jsonb_build_object('insumo', i.nombre,
             'sugerido', li.cantidad_sugerida::float8,
             'recibido', it.cantidad_recibida::float8,
             'unidad', i.unidad_compra) ORDER BY i.nombre)
    FROM items it
    JOIN insumos i ON i.id = it.insumo_id
    JOIN listas_compra_items li ON li.id = it.id), '[]'::jsonb),
  'stock_nuevo', COALESCE((
    SELECT jsonb_agg(jsonb_build_object('insumo', nombre,
             'stock_actual', stock_actual::float8, 'unidad', unidad_consumo) ORDER BY nombre)
    FROM stock), '[]'::jsonb),
  'ya_cargadas', COALESCE((
    SELECT jsonb_agg(jsonb_build_object('lista_id', l.id::int,
             'proveedor', COALESCE(p.nombre, 'Sin proveedor'),
             'confirmada_por', c.nombre,
             'confirmada', to_char(l.confirmada_at AT TIME ZONE 'America/Argentina/Buenos_Aires', 'DD/MM HH24:MI')))
    FROM listas_compra l
    LEFT JOIN proveedores p ON p.id = l.proveedor_id
    LEFT JOIN clientes c ON c.id = l.confirmada_por
    WHERE l.id IN (SELECT lista_id FROM pedidas)
      AND l.id NOT IN (SELECT id FROM ganadas)
      AND l.estado = 'comprada'), '[]'::jsonb),
  'no_encontradas', COALESCE((
    SELECT jsonb_agg(pd.lista_id)
    FROM pedidas pd
    WHERE pd.lista_id NOT IN (SELECT id FROM ganadas)
      AND NOT EXISTS (SELECT 1 FROM listas_compra l
                      WHERE l.id = pd.lista_id AND l.estado = 'comprada')), '[]'::jsonb),
  'excepciones_ignoradas', (SELECT count(*) FROM exc
                            WHERE exc.item_id NOT IN (SELECT id FROM items))::int
) AS resultado
```

> **Nota para Validar:** el `JOIN listas_compra_items li` del bloque `items`
> lee la fila de antes del `UPDATE` (misma foto de la sentencia), y eso está
> bien: `cantidad_sugerida` no cambia. `ya_cargadas` también mira la foto del
> inicio. Si dos dentistas confirman en el mismo instante, el segundo puede
> ver la lista en `no_encontradas` en vez de `ya_cargadas`. **Nunca suma dos
> veces**; solo cambia el texto de la respuesta.

**C3. `Call 'Sincronizar pantalla de stock'`** (Execute Workflow v1.3).
- `Cycu3ROINJr965W0`, `consultorio_id` = `1` (fijo, como los demás
  llamadores; tema 14);
- `onError: continueRegularOutput`.

**C4. `Preparar aviso al resto`** (Code v2).

```js
const r = $('Registrar compra').first().json.resultado || {};
const reg = r.registradas || [];
if (!reg.length || !r.consultorio_id) return [{ json: { texto: '' } }];
const lugares = reg.map(l => l.proveedor === 'Sin proveedor' ? 'lo que no tiene proveedor' : l.proveedor);
const lista = lugares.length > 1
  ? lugares.slice(0, -1).join(', ') + ' y ' + lugares[lugares.length - 1]
  : lugares[0];
return [{ json: {
  consultorio_id: r.consultorio_id,
  excepto_dentista_id: $('When Executed by Another Workflow').first().json.dentista_id,
  texto: `${r.dentista_nombre} ya cargó la compra de ${lista}. No hace falta que me la confirmes.`
} }];
```

**C5. `¿Avisar al resto?`** (If v2.3). `={{ $json.texto }}` string `notEmpty`.

**C6. `Call 'Avisar a dentistas del consultorio'`** (Execute Workflow v1.3).
- id del Cambio A;
- inputs: `consultorio_id` = `={{ $json.consultorio_id }}`, `texto` =
  `={{ $json.texto }}`, `excepto_dentista_id` = `={{ $json.excepto_dentista_id }}`;
- `onError: continueRegularOutput`.

**C7. `Armar respuesta`** (Code v2). `executeOnce: true`.

```js
const t = $('When Executed by Another Workflow').first().json;
if (!t.dentista_id) return [{ json: { resultado: 'error', mensaje: 'Falta dentista_id' } }];
const r = $('Registrar compra').first().json.resultado;
if (!r) return [{ json: { resultado: 'error', mensaje: 'No se pudo registrar la compra' } }];
if (r.sin_consultorio) return [{ json: { resultado: 'sin_consultorio' } }];
let resultado = 'sin_pendientes';
if (r.registradas.length) resultado = 'ok';
else if (r.ya_cargadas.length) resultado = 'ya_cargada';
const { dentista_nombre, consultorio_id, ...resto } = r;
return [{ json: { resultado, ...resto } }];
```

**Conexiones:**
- Trigger → `Registrar compra` → `Call 'Sincronizar pantalla de stock'` →
  `Preparar aviso al resto` → `¿Avisar al resto?`
- de `¿Avisar al resto?` salida 0 → `Call 'Avisar a dentistas del consultorio'`
  → `Armar respuesta`
- de `¿Avisar al resto?` salida 1 → `Armar respuesta`

### Cambio D — workflow nuevo `Avisar críticos`

**D1. `When Executed by Another Workflow`** (v1.2): `inputSource: passthrough`
(acepta cualquier dato; no usa ninguno).

**D2. `Rearmar avisos`** (Postgres v2.7). `executeOnce: true`,
`alwaysOutputData: true`.

```sql
UPDATE insumos i
SET alerta_critico_at = NULL
FROM estado_compra_insumos e
WHERE e.insumo_id = i.id
  AND i.alerta_critico_at IS NOT NULL
  AND e.estado <> 'Comprar ya'
RETURNING i.id
```

**D3. `Marcar críticos nuevos`** (Postgres v2.7). `executeOnce: true`,
`alwaysOutputData: true`.

```sql
WITH marcados AS (
  UPDATE insumos i
  SET alerta_critico_at = now()
  FROM estado_compra_insumos e, consultorios c
  WHERE e.insumo_id = i.id
    AND c.id = i.consultorio_id
    AND c.avisos_stock_activos
    AND i.es_critico AND i.activo
    AND i.alerta_critico_at IS NULL
    AND e.estado = 'Comprar ya'
    AND (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::time
        BETWEEN time '08:00' AND time '21:00'
  RETURNING i.consultorio_id, i.nombre, i.stock_actual, i.unidad_consumo, e.consumo_diario
)
SELECT consultorio_id::int AS consultorio_id,
       jsonb_agg(jsonb_build_object(
         'insumo', nombre,
         'stock', stock_actual::float8,
         'unidad', unidad_consumo,
         'dias', CASE WHEN consumo_diario > 0
                      THEN floor(stock_actual / consumo_diario)::int END
       ) ORDER BY nombre) AS insumos
FROM marcados
GROUP BY consultorio_id
```

**D4. `Armar aviso de críticos`** (Code v2, `runOnceForAllItems`).

```js
const plural = (n, u) => {
  if (n === 1 || !u) return u;
  if (/[aeiou]$/i.test(u)) return u + 's';
  if (/[dlnr]$/i.test(u)) return u + 'es';
  return u;
};
const avisos = $input.all().filter(i => i.json.consultorio_id);
if (!avisos.length) return [{ json: { consultorio_id: 0, texto: '' } }];
return avisos.map(a => {
  const lineas = a.json.insumos.map(x => {
    if (x.stock <= 0) return `- ${x.insumo}: no queda`;
    const dura = x.dias === null || x.dias === undefined ? ''
      : x.dias <= 1 ? ' (alcanza para hoy o mañana)' : ` (alcanza para unos ${x.dias} días)`;
    return `- ${x.insumo}: quedan ${x.stock} ${plural(x.stock, x.unidad)}${dura}`;
  });
  return { json: {
    consultorio_id: a.json.consultorio_id,
    texto: 'Te aviso que se está por terminar algo que necesitás para atender:\n\n'
      + lineas.join('\n')
      + '\n\nConviene comprarlo antes del día de compras. Si ya lo compraste, avisame cuánto y lo sumo.'
  } };
});
```

**D5. `Call 'Avisar a dentistas del consultorio'`** (Execute Workflow v1.3).
- `mode: each`;
- inputs: `consultorio_id` = `={{ $json.consultorio_id }}`, `texto` =
  `={{ $json.texto }}`, `excepto_dentista_id` = `0`;
- `onError: continueRegularOutput`.

**Conexiones:** Trigger → `Rearmar avisos` → `Marcar críticos nuevos` →
`Armar aviso de críticos` → `Call 'Avisar a dentistas del consultorio'`.

### Cambio E — `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`)

**E1. Agregar `Call 'Avisar críticos'`** (Execute Workflow v1.3).
- id del Cambio D, `options.waitForSubWorkflow: false`;
- `onError: continueRegularOutput`;
- posición `[224, -224]`: arriba de la rama de la planilla, para que en
  `v1` corra primero.

**E2. `Consultar stock de planilla`:** reemplazar la consulta por esta. La
salida es la misma y Query Replacement no cambia.

```sql
SELECT
  e.nombre AS insumo,
  concat(e.stock_actual, ' ', e.unidad_consumo) AS stock,
  CASE WHEN e.consumo_diario > 0
       THEN floor(e.stock_actual / e.consumo_diario)::int
       ELSE NULL END AS dias_dura,
  CASE WHEN e.consumo_diario > 0
       THEN to_char(e.hoy + floor(e.stock_actual / e.consumo_diario)::int, 'DD/MM/YYYY')
       ELSE '—' END AS fecha_agotamiento,
  e.estado,
  COALESCE(p.nombre, '—') AS proveedor,
  to_char(
    (SELECT MAX(m.created_at) FROM movimientos_stock m WHERE m.insumo_id = e.insumo_id) AT TIME ZONE 'America/Argentina/Buenos_Aires',
    'DD/MM/YYYY HH24:MI'
  ) AS ultimo_movimiento
FROM estado_compra_insumos e
LEFT JOIN proveedores p ON p.id = e.proveedor_id
WHERE e.consultorio_id = $1
ORDER BY CASE e.estado WHEN 'Comprar ya' THEN 1
                       WHEN 'Sumar a la próxima compra' THEN 2
                       WHEN 'Sin datos' THEN 3
                       ELSE 4 END,
         e.nombre
```

**Conexiones:**
- agregar: de `When Executed by Another Workflow` salida 0 → `Call 'Avisar críticos'`;
- queda igual: de `When Executed by Another Workflow` salida 0 → `Consultar stock de planilla`.

### Cambio F — cron `Generar lista de compra` (`Ih33GYNAknuIGfEu`, sigue apagado)

**F1. Agregar `Avanzar fechas de compra`** (Postgres v2.7). `executeOnce: true`,
`alwaysOutputData: true`.

```sql
UPDATE consultorios
SET proxima_compra = proxima_compra + dias_entre_compras * ceil(
      ((now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - proxima_compra)::numeric
      / dias_entre_compras)::int
WHERE proxima_compra < (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date
  AND dias_entre_compras IS NOT NULL
RETURNING id
```

**F2. Modificar `Consultorios que compran mañana`.** Agregar
`AND avisos_stock_activos` al `WHERE` y poner `executeOnce: true`.

**F3. Modificar `Call 'Generar lista de compras'`.** `mode: each` (explícito).

**F4. Agregar `Armar mensaje de lista`** (Code v2, `runOnceForAllItems`).

```js
const plural = (n, u) => {
  if (n === 1 || !u) return u;
  if (/[aeiou]$/i.test(u)) return u + 's';
  if (/[dlnr]$/i.test(u)) return u + 'es';
  return u;
};
const cons = $('Consultorios que compran mañana').all();
return $input.all().map((it, i) => {
  const consultorio_id = cons[i] ? cons[i].json.consultorio_id : 0;
  const r = it.json.resultado;
  if (!r || !consultorio_id) return { json: { consultorio_id: 0, texto: '' } };
  const listas = r.listas || [];
  if (!listas.length) {
    return { json: { consultorio_id, texto: 'Mañana es día de compras. Por ahora no hace falta comprar nada.' } };
  }
  const bloques = listas.map(l =>
    `*${l.proveedor}*\n` +
    (l.items || []).map(x => `- ${x.insumo}: ${x.cantidad} ${plural(x.cantidad, x.unidad)}`).join('\n'));
  return { json: { consultorio_id, texto:
    'Mañana es día de compras. Esto es lo que hay que comprar:\n\n' +
    bloques.join('\n\n') +
    '\n\nCuando compren, avisame "compré todo" y lo que haya cambiado (por ejemplo: "de guantes traje 3 cajas" o "no había gasas"). Con que me avise uno alcanza.'
  } };
});
```

**F5. Agregar `Call 'Avisar a dentistas del consultorio'`** (Execute Workflow
v1.3). `mode: each`; inputs `consultorio_id` = `={{ $json.consultorio_id }}`,
`texto` = `={{ $json.texto }}`, `excepto_dentista_id` = `0`;
`onError: continueRegularOutput`.

**F6. Agregar `Listas para recordar`** (Postgres v2.7). `executeOnce: true`,
`alwaysOutputData: true`.

```sql
WITH r AS (
  UPDATE listas_compra l
  SET recordada_at = now()
  FROM consultorios c
  WHERE c.id = l.consultorio_id
    AND c.avisos_stock_activos
    AND l.estado = 'pendiente'
    AND l.motivo = 'programada'
    AND l.recordada_at IS NULL
    AND l.created_at <= now() - interval '47 hours'
  RETURNING l.consultorio_id, l.proveedor_id
)
SELECT r.consultorio_id::int AS consultorio_id,
       string_agg(COALESCE(p.nombre, 'lo que no tiene proveedor'), ', ' ORDER BY p.nombre) AS proveedores
FROM r LEFT JOIN proveedores p ON p.id = r.proveedor_id
GROUP BY r.consultorio_id
```

> 47 horas: la lista se genera a las 09:00 del día anterior a la compra. El
> día siguiente a la compra, a las 09:00, ya pasaron 48 horas. La hora de
> margen cubre que el cron arranque unos segundos antes.

**F7. Agregar `Armar recordatorio`** (Code v2, `runOnceForAllItems`).

```js
const items = $input.all().filter(i => i.json.consultorio_id);
if (!items.length) return [{ json: { consultorio_id: 0, texto: '' } }];
return items.map(i => ({ json: {
  consultorio_id: i.json.consultorio_id,
  texto: `Pudieron hacer la compra de ${i.json.proveedores}? Si ya compraron, avisame "compré todo" y lo que haya cambiado, así lo sumo al stock.`
} }));
```

> El texto empieza sin "¿" a propósito: es el estilo del bot
> (memoria `feedback_bot_lo_mas_humano_posible`).

**F8. Agregar `Call 'Avisar a dentistas del consultorio'1`**. Igual que F5.

**F9. Agregar `Call 'Avisar críticos'`** (Execute Workflow v1.3).
`onError: continueRegularOutput`.

**Conexiones:**
- de `Schedule Trigger` salida 0 → `Avanzar fechas de compra`
- **sacar**: de `Schedule Trigger` salida 0 → `Consultorios que compran mañana`
- de `Avanzar fechas de compra` salida 0 → `Consultorios que compran mañana`
- de `Consultorios que compran mañana` salida 0 → `Call 'Generar lista de compras'` (queda)
- de `Call 'Generar lista de compras'` salida 0 → `Armar mensaje de lista`
- de `Armar mensaje de lista` salida 0 → `Call 'Avisar a dentistas del consultorio'`
- de `Schedule Trigger` salida 0 → `Listas para recordar`
- de `Listas para recordar` salida 0 → `Armar recordatorio`
- de `Armar recordatorio` salida 0 → `Call 'Avisar a dentistas del consultorio'1`
- de `Schedule Trigger` salida 0 → `Call 'Avisar críticos'`

> Si `Consultorios que compran mañana` devuelve 0 filas, la rama de la lista
> termina ahí. Es lo correcto, igual que hoy.

### Cambio G — `Stock` (`p3z8kXAtFMURi26C`): dos tools nuevas + prompt v15

**G1. `Call 'Consultar listas de compra'`** (`toolWorkflow` v2.2). Workflow del
Cambio B. Input `dentista_id` = `={{ $json.dentista_id }}`. Description:

```
=Devuelve las listas de compra pendientes del consultorio del dentista, una por lugar de compra, con sus ítems ({item_id, insumo, cantidad, unidad}; la cantidad está en la unidad de compra: cajas, frascos). También devuelve compradas_recientes (las que alguien ya confirmó en los últimos 7 días, con quién y cuándo). No pedir dentista_id, se completa solo. cantidad: 0 significa que no hay ninguna lista pendiente, no es un error. error: true sí es un fallo.
```

**G2. `Call 'Registrar compra'`** (`toolWorkflow` v2.2). Workflow del Cambio C.
Inputs:
- `dentista_id` = `={{ $json.dentista_id }}`
- `lista_ids` = ``={{ JSON.parse($fromAI('lista_ids', `Texto JSON con los lista_id (números) de las listas que el dentista dice que compró, sacados de "Consultar listas de compra". Si dijo que compró todo, todas las pendientes. Ejemplo: [12,13]`, 'string') || '[]') }}``
- `excepciones` = ``={{ JSON.parse($fromAI('excepciones', `Texto JSON con una lista de objetos con exactamente estas claves: item_id, cantidad. Uno por cada ítem de la lista cuya cantidad comprada difiere de la sugerida; cantidad es lo que compró, en la unidad de la lista (cajas, frascos), y 0 si no lo consiguió. Ejemplo: [{"item_id":45,"cantidad":2}]. Si compró todo tal cual, el texto []`, 'string') || '[]') }}``

Schema `array` para los dos, como en `Registrar cierre de día` (memoria
`$fromAI json rechaza listas vacías`). Description:

```
=Registra que el dentista compró una o más listas de compra: las marca compradas, suma al stock lo recibido (la sugerida, o lo de excepciones) y avisa a los demás dentistas del consultorio. El primero que confirma una lista la cierra: si otro ya la había cargado, vuelve en ya_cargadas y no suma de nuevo. No pedir dentista_id, se completa solo. Devuelve {resultado: ok | ya_cargada | sin_pendientes | sin_consultorio | error, registradas, items, stock_nuevo, ya_cargadas, no_encontradas, excepciones_ignoradas}. ya_cargada y sin_pendientes no son errores.
```

**G3. Conexiones:** las dos → `AI Agent` (`ai_tool`).

**G4. `AI Agent`: `systemMessage` = Stock v15.** Claude lo prepara en
`prompt de agentes/stock/prompt-stock.md` y lo arma con `armar-prompt.py`.
El texto está en la sección "Prompt Stock v15" de abajo. Codex no escribe
prompts.

### Cambio H — `Asesor dentista` (`ATCmt3cnHKezcwZw`): dato nuevo para el Clasificador

**H1. `Traer agenda del dentista`.** Agregar esta columna al `SELECT`, después
de `AS cierre_pendiente`:

```sql
,
  EXISTS (
    SELECT 1 FROM listas_compra l
    JOIN consultorios co ON co.id = l.consultorio_id
    WHERE l.consultorio_id = c.consultorio_id
      AND l.estado = 'pendiente'
      AND co.avisos_stock_activos
  ) AS lista_pendiente
```

**H2. `Edit Fields`.** Agregar `lista_pendiente` (boolean) =
`={{ $json.lista_pendiente }}`.

**H3. `Clasificador`, campo `text`.** Dos cambios:
- Después de la oración de "Turnos sin marcar" en la definición de stock,
  agregar:
  `También va a stock, si "Lista de compra pendiente" es sí, la respuesta a la lista de compras: "compré todo", "ya compramos", "listo, compré", "no había X", "traje 2 cajas de X".`
- Después de `Si el mensaje es corto y depende de lo anterior (…), decidí por el último mensaje del bot.`,
  agregar:
  `Si el último mensaje del bot no lo explica y "Lista de compra pendiente" es sí, es stock.`
- Agregar esta línea de contexto debajo de `Turnos sin marcar: …`:
  `Lista de compra pendiente: {{ $('Edit Fields').item.json.lista_pendiente ? 'sí' : 'no' }}`

## Prompt Stock v15 (lo prepara Claude en la etapa 2)

Cambios sobre v14, en `prompt de agentes/stock/prompt-stock.md`, con nota de
versión arriba:

- **Índice:** sumar "10. Confirmar compra".
- **Regla dura 4:** agregar al final: "Excepción: en el pipeline 10 (Confirmar
  compra) las cantidades van en la unidad que figura en la lista (cajas,
  frascos); la conversión la hace el sistema."
- **Regla dura 5:** agregar: "Lo mismo vale para 'Consultar listas de compra'
  con `cantidad: 0` y para 'Registrar compra' con `resultado: 'ya_cargada'` o
  `'sin_pendientes'`."
- **Regla dura 6:** agregar: "`lista_id` e `item_id` salen de 'Consultar listas
  de compra', y se llama de nuevo cada vez que el dentista habla de la
  compra."
- **Pipeline 5:** reemplazar el paso 1 por: "Se activa cuando pide algo que
  este asistente no hace: cambiar el día de compras, cargar un proveedor o una
  receta. Decile con naturalidad que eso por ahora lo maneja Dueño. Cualquier
  cambio de cantidad sí lo podés registrar (pipeline 2)."
- **Pipeline 10 nuevo, "Confirmar compra":**
  1. Se activa cuando el dentista avisa que compró lo de la lista ("compré
     todo", "ya compramos", "listo, compré", "no había gasas", "de guantes
     traje 3"), o cuando pregunta qué hay que comprar. Llamá a "Consultar
     listas de compra". → Regla dura 6.
  2. Si pregunta qué hay que comprar, mostrale las pendientes por lugar, en
     lista, sin registrar nada.
  3. Si no hay pendientes:
     - si `compradas_recientes` tiene alguna, decile quién la cargó y cuándo
       ("Ya la cargó Dentista B el 14/10 a las 18:30, no hace falta nada
       más");
     - si no, decile que no hay ninguna lista de compra abierta. Si nombró
       algo concreto que compró, seguí con el pipeline 2.
  4. Armá `lista_ids`:
     - "compré todo", "ya compramos": todas las pendientes;
     - si nombra un lugar, solo esa.

     Armá `excepciones`: por cada cosa que difiere, el `item_id` del ítem,
     elegido con la regla 11 entre los ítems de la lista, y lo que compró en
     la unidad de la lista. "No había" → 0.
     - Si la cantidad no se entiende ("traje más guantes"), preguntá cuántas
       antes de registrar.
     - Si nombra algo que no está en ninguna lista, no lo pongas en
       excepciones: después de registrar, preguntale si querés sumarlo
       (pipeline 2).
  5. Si el mensaje es claro, no pidas confirmación: llamá a "Registrar
     compra".
  6. Leé el `resultado`:
     - `ok`: "Listo, cargué la compra de <lugares>." Si hubo excepciones,
       nombrálas en la misma frase ("…con 2 cajas de guantes y sin gasas").
       No digas que avisaste a los demás.
     - `ya_cargada`: "Ya la había cargado <confirmada_por> el <confirmada>,
       no sumé nada."
     - Si hubo `ok` en unas y `ya_cargadas` en otras, decí las dos cosas.
     - `sin_pendientes`: igual que el paso 3.
     - `sin_consultorio` o `error`: no pudiste cargarla, que lo consulte con
       Dueño. → Regla dura 1.
  - Ejemplos:
    - "compré todo" con 2 listas → registra las 2, sin excepciones.
    - "compré todo, pero de guantes traje 2 cajas y no había gasas" →
      excepciones con el ítem de guantes en 2 y el de gasas en 0.
    - Dentista B escribe "compré todo" después de A → `ya_cargada`.
- **Pipeline 9:** en "No derives cuando", agregar "Habla de la compra o de la
  lista de compras (pipeline 10)."

## Verificación

### Preparación (la corre Dueño en el SQL Editor; `claude_pruebas` no escribe en `insumos`)

```sql
-- Consultorio de prueba, solo con el dentista 36. Anotar los ids que devuelve.
INSERT INTO consultorios (nombre, dias_colchon_compra, proxima_compra, dias_entre_compras, avisos_stock_activos)
VALUES ('[PRUEBA] Consultorio 42-43', 7,
        (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1, 7, true)
RETURNING id;   -- = <CP>
INSERT INTO proveedores (consultorio_id, nombre) VALUES (<CP>, '[PRUEBA] Droguería') RETURNING id; -- = <PR>
INSERT INTO insumos (consultorio_id, nombre, unidad_consumo, unidad_compra, consumo_por_compra,
                     proveedor_id, es_critico, stock_actual, consumo_diario_estimado) VALUES
  (<CP>, '[PRUEBA] Guantes',   'par',    'caja',   50, <PR>, true,  20, 5),
  (<CP>, '[PRUEBA] Gasas',     'unidad', 'paquete',100, <PR>, false, 30, 10),
  (<CP>, '[PRUEBA] Anestesia', 'unidad', 'caja',   50, NULL, true, 100, 1),
  (<CP>, '[PRUEBA] Eyectores', 'unidad', 'bolsa', 100, NULL, false, 500, 2);
UPDATE clientes SET consultorio_id = <CP> WHERE id = 36;
```

Con esos números, la lista debería salir así:
- **Droguería:** guantes 1 caja (stock 20, 5/día, cubre 14 días) y gasas 3
  paquetes.
- **Sin proveedor:** anestesia 0 → no entra. Eyectores 0 → no entra.

Claude confirma las cantidades exactas con la consulta del paso 41 antes de
correr el caso 1. La consulta de `insumos` va en una sola sentencia; si el
`INSERT` falla por alguna columna `NOT NULL` que falte, se ajusta ahí.

### Casos

**Inicio de la prueba (UTC):** —

| # | Rol / cómo | Mensaje(s) o acción | Esperado | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| 1 | `execute_workflow` del cron (borrador) | — | Le llega al 36 un mensaje con el bloque "*[PRUEBA] Droguería*" y sus ítems; ningún dentista del consultorio 1 recibe nada | 1 lista `pendiente` (`programada`); fila `assistant` en `mensajes_historial` de la conversación del 36 | nuevo |
| 2 | dentista 36 (bandeja) | `listo, compré todo` | Va a Stock (Clasificador) y dice que cargó la compra de la Droguería | Lista `comprada` (`confirmada_por` 36); `cantidad_recibida` = sugerida; movimientos `compra` = cantidad × `consumo_por_compra`; `stock_actual` sube una vez | nuevo |
| 3 | dentista 36 | `compré todo` (otra vez) | "Ya la había cargado…", sin sumar | Nada nuevo en `movimientos_stock` | nuevo |
| 4 | Dueño vuelve a generar la lista (caso 1) → 36 | `compré todo, pero de guantes traje 2 cajas y no había gasas` | Cargó, nombrando las dos excepciones | Guantes `cantidad_recibida` 2 (+100 pares); gasas 0, sin movimiento | nuevo |
| 5 | `ZZ Probar sub-workflow` → `Registrar compra` dos veces seguidas con la misma lista | — | 1ª `ok`, 2ª `ya_cargada` | Una sola tanda de movimientos | nuevo |
| 6 | Dueño baja `[PRUEBA] Anestesia` a 2 (`claude_pruebas` no escribe en `insumos`) → `ZZ` → `Avisar críticos` | — | Al 36 le llega el aviso de anestesia (si son entre las 08 y las 21) | `alerta_critico_at` con fecha | nuevo |
| 7 | Repetir el 6 | — | No llega nada | Sin cambios | nuevo |
| 8 | Subir la anestesia a 100 → `Avisar críticos` → bajarla a 2 → `Avisar críticos` | — | 1ª pasada: nada; 2ª: avisa de nuevo | `alerta_critico_at` pasa a NULL y vuelve a llenarse | nuevo |
| 9 | Bajar `[PRUEBA] Eyectores` a 0 (no crítico) → `Avisar críticos` | — | No avisa | `alerta_critico_at` NULL | nuevo |
| 10 | `avisos_stock_activos = false` en `<CP>` → casos 1 y 6 | — | No sale ningún mensaje | Sin lista nueva | nuevo |
| 11 | Lectura (Validar) | La consulta vieja de la planilla contra `estado_compra_insumos`, consultorio 1 | Mismas filas y mismos estados | — | no romper |
| 12 | `execute_workflow` del cron con `proxima_compra` de `<CP>` = ayer y una lista `pendiente` creada hace 48 h (`created_at` corrido por Dueño) | — | `proxima_compra` pasa a ayer + 7; llega 1 recordatorio; una 2ª corrida no lo repite | `recordada_at` con fecha | nuevo |
| 13 | dentista 36 | `¿qué hay que comprar?` con lista pendiente | Muestra la lista por lugar, sin registrar | Nada | nuevo |
| 14 | `ZZ` → `Sincronizar pantalla de stock` (consultorio 1) | — | La planilla igual que antes; `Avisar críticos` corre y no manda nada (el consultorio 1 está apagado) | Ningún mensaje a los dentistas A y B | no romper |
| — | Bloque C de `pruebas/casos.md` (C1-C3 y C14) y `banco-clasificador-casos.md` | — | Igual que antes | — | no romper |

Para los casos 2-4 y 13, el Asesor, Stock y las dos tools tienen que estar
**publicados**: la bandeja usa la versión publicada. Antes, todo lo que se pueda
se prueba en borrador con `ZZ Probar sub-workflow` (casos 5-9, 12 y 14). Con
eso, Dueño da un OK para publicar la tanda y recién ahí van los casos por la
bandeja. Publicar es seguro: el consultorio 1 tiene el interruptor apagado,
así que no puede salir ningún mensaje a los dentistas reales.

### Limpieza (la corre Dueño; siempre, aunque algo falle)

```sql
UPDATE clientes SET consultorio_id = NULL WHERE id = 36;
DELETE FROM movimientos_stock WHERE insumo_id IN (SELECT id FROM insumos WHERE consultorio_id = <CP>);
DELETE FROM listas_compra WHERE consultorio_id = <CP>;   -- cascade a items
DELETE FROM insumos WHERE consultorio_id = <CP>;
DELETE FROM proveedores WHERE consultorio_id = <CP>;
DELETE FROM consultorios WHERE id = <CP>;
```

Después, Claude borra con `db.py` los mensajes de prueba que quedaron en
`mensajes_historial` de la conversación del 36, desde la hora de inicio.

## Próximos pasos

1. Dueño lee este plan. Si alguna decisión no le cierra, se cambia acá.
2. Con su OK para gastar cuota: Codex revisa el plan en solo lectura
   (`.claude/skills/ciclo/encargos.md`, "Revisión del plan") y se incorpora lo
   que encuentre.
3. OK de Dueño → `[x] 1 Planificar`. Etapa 2:
   - re-listar los `updatedAt`;
   - respaldo con `respaldar_n8n.py` de los 4 workflows que se tocan;
   - Dueño corre la migración del Cambio 0 y Claude la verifica;
   - Claude prepara Stock v15;
   - Codex construye en borrador los Cambios A-H.
4. Validar → Probar (casos de arriba) → un OK para publicar la tanda →
   bandeja → Monitorear (Codex).
5. Cerrar:
   - en `control-de-stock.md`, marcar ✅ los pasos 42 y 43;
   - en el bloque del paso 41, cerrar el "Pendiente para el paso 42";
   - en `hallazgos-documentacion.md`, el tema 18 queda ✅ en la línea de
     "Generar lista de compras";
   - en `cuestionario-clinica.md`, sacar la "Nota para el técnico" del bloque E;
   - documentar en `nodos/` (Codex);
   - archivar en `Archivo/Stock/planes/`.

## Revisión de Codex (2026-10-13) — SIN INCORPORAR

> Texto tal cual de Codex (`gpt-6.1-sol`, `high`, solo lectura). Falta que
> Claude lo incorpore al plan (una conversación aparte por plan) y recién
> ahí pedir el OK. **Revisión parcial:** a Codex no le arrancó el MCP
> de n8n; hay que repetir el punto 2 (contra los workflows reales).
>
> **Primer paso de la próxima conversación (acordado con Dueño, 13/10):**
> relanzar esta revisión **sola**, sin otras en paralelo (sospecha: al
> lanzar tres a la vez, el MCP de n8n de esta no llegó a arrancar; las otras
> dos sí lo usaron). Mismo texto de `encargos.md`, "Revisión del plan". Si
> vuelve a decir que no tiene el MCP, revisar la configuración de Codex
> antes de seguir. Después, incorporar estos 16 hallazgos junto con los
> nuevos, en una sola pasada.
>
> **Actualización (13/10 tarde):** relanzada sola, volvió a decir "SIN MCP".
> No era el paralelo: Codex no ve `n8n-mcp`, pero sí `n8n-nativo`, que lee
> bien. Se relanzó pidiéndole `n8n-nativo` (el texto de `encargos.md` ya
> está corregido). ✅ Terminó: leyó los 4 workflows, confirmó los 16
> hallazgos de acá abajo y sumó 2 (sección `## Revisión de Codex con n8n
> (2026-10-13) — SIN INCORPORAR`, al final). Sigue: incorporar los 18.

No cambié archivos ni ejecuté workflows. **La revisión queda parcial:** n8n-mcp no está disponible en esta sesión; no pude verificar nombres, tipos ni `updatedAt` reales. Estos hallazgos surgen del [plan](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/today's plan/stock-lista-y-criticos.md>) y los archivos del proyecto.

1. **Los avisos pueden quedar registrados aunque nadie los reciba.** D3 marca `alerta_critico_at` y F6 marca `recordada_at` antes del envío. A devuelve `ok: true` incluso si faltan conversaciones o falla Chatwoot. Las siguientes corridas omiten esos avisos: falta definir recuperación o reintento.

2. **Falta filtro por consultorio en una parte de `Registrar compra`.** C2, bloque `ya_cargadas`, consulta cualquier lista comprada cuyo ID venga en `lista_ids`, sin cruzarla con el consultorio del dentista. Puede devolver proveedor, quién confirmó y cuándo de otro consultorio. Repite el patrón de auditoría 18.

3. **No está definido qué listas cerrar ante una excepción aislada.** Pipeline 10, paso 4, define `lista_ids` para “compré todo” o un proveedor nombrado, pero también se activa con “no había gasas” o “traje 3 guantes”. Falta indicar si debe preguntar qué compró; cerrar una lista completa sumaría otros insumos sin confirmación.

4. **Una compra reciente puede ocultar una compra nueva.** Pipeline 10, paso 3: sin pendientes y con `compradas_recientes`, responde quién cargó la compra anterior. El paso al pipeline 2 solo aparece cuando tampoco hay compras recientes. Un mensaje concreto sobre una compra nueva puede quedar sin registrar; reproduce el patrón 30.

5. **La respuesta no contempla resultados parciales o descartados.** C2 devuelve `no_encontradas` y `excepciones_ignoradas`, pero el pipeline 10 no indica cómo comunicarlos. Una excepción con un `item_id` incorrecto se ignora y se carga la cantidad sugerida; el bot podría anunciar éxito sin explicar esa diferencia.

6. **El avance de fechas falla para una frecuencia válida.** F1 usa `ceil(diferencia / dias_entre_compras)`, que puede dejar `proxima_compra` en hoy. Con frecuencia diaria —permitida por el esquema— y fecha de ayer, cada corrida la deja en hoy; F2 busca mañana y nunca genera la lista.

7. **La vista nueva no queda accesible para `claude_pruebas`.** Cambio 0 concede `SELECT` únicamente a `n8n_app`. La sección Instalación de `pruebas-automaticas.md` concede permisos sobre objetos existentes, sin permisos por defecto para vistas futuras. Falta el permiso para consultar esta vista mediante `db.py`.

8. **Falta incorporar la migración al esquema instalable.** Cambio 0 y Próximos pasos no incluyen actualizar `config/esquema-base.sql`, pese a su regla explícita de mantenimiento. Una clínica nueva instalada desde ese archivo no tendría las tres columnas ni la vista.

9. **`Avisar críticos` no garantiza exactamente un ítem.** D4 genera un ítem por consultorio y D5 usa `mode: each`; no hay un resumen final. Para varios consultorios, el diseño no cumple el criterio de “exactamente 1 ítem” de Terminó cuando.

10. **El número de workflows a validar es incorrecto.** Terminó cuando pide validar siete; el encabezado y los cambios A–H abarcan **ocho**: cuatro existentes y cuatro nuevos. Puede quedar uno sin validar.

11. **Quedan parámetros y nombres implícitos.** A4 omite `batchSize`; B1/C1 no fijan el nombre del trigger aunque sus Code lo referencian literalmente; B3/C4/C7 omiten el modo del Code; varias llamadas omiten `waitForSubWorkflow`. AGENTS.md exige valores explícitos: estas omisiones trasladan decisiones al constructor.

12. **Las cantidades esperadas de la semilla están equivocadas.** Preparación, líneas 1001–1004: aplicando la fórmula documentada del paso 41, corresponden **2 cajas de guantes y 2 paquetes de gasas**, no 1 y 3. La verificación arrancaría con un resultado esperado incorrecto.

13. **Los casos no restablecen sus precondiciones.** Tras el caso 2, la compra deja guantes en 120 y gasas en 230; volver a generar listas en el caso 4 no vuelve a sugerir esos insumos. El caso 5 tampoco prepara una lista pendiente, y el 10 apaga el interruptor sin indicar cuándo prenderlo para el 12. Faltan preparaciones entre casos.

14. **La regresión seleccionada es insuficiente.** La última fila solo incluye C1–C3 y C14. Faltan C4–C13 y C15 del agente Stock, además de los casos del Asesor afectado. El banco existente tampoco cubre expresamente `lista_pendiente = true` durante confirmaciones de agenda, cierre de turnos y cambios de tema.

15. **No se prueba el comportamiento entre dos dentistas.** Preparación asigna únicamente al 36. Ningún caso verifica el aviso al resto ni la exclusión del confirmante. El caso 5 usa llamadas consecutivas, por lo que tampoco prueba dos confirmaciones simultáneas.

16. **Faltan pruebas de fallos y límites del diseño nuevo.** Casos: no cubren Chatwoot/Telegram fallidos, dentista sin conversación, varios proveedores y consultorios, listas vencidas, excepciones inválidas, ni avisos fuera de horario y su envío posterior. Tampoco prueban que el aviso salga cuando falla Sheets, que es el propósito principal de la rama E1.

## Revisión de Codex con n8n (2026-10-13) — SIN INCORPORAR

> Texto tal cual de Codex (`gpt-6.1-sol`, `high`, solo lectura, leyó n8n
> por `n8n-nativo`, 108.485 tokens). Confirma los 16 hallazgos de arriba y
> suma 2. Incorporar los 18 juntos en una sola pasada.

Pude leer los cuatro workflows con **n8n-nativo**. Los `updatedAt`, nombres y tipos de los nodos referidos coinciden con el plan. E2 conserva el cálculo real de la planilla y H1–H3 encajan con el Asesor actual. No cambié archivos ni ejecuté workflows.

Encontré dos hallazgos adicionales a los 16 anteriores:

1. **Repetir el cron regenera y reenvía las listas del mismo ciclo.**  
   **Dónde:** [Cambio F2–F5](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/today's plan/stock-lista-y-criticos.md:760>) y el workflow real `Generar lista de compras` (`01UuCF3kex78L22W`).  
   **Por qué importa:** el generador vence todas las pendientes del consultorio y crea otras cada vez que se lo llama. Una segunda corrida mientras `proxima_compra` siga siendo mañana reemplaza las listas recién enviadas y manda otro mensaje. Falta definir cómo evitar esa repetición y probar dos corridas del mismo ciclo; el caso 12 solo verifica que no se repita el recordatorio.

2. **La llamada sin espera deja sin definir cómo detectar errores de `Avisar críticos`.**  
   **Dónde:** [Cambio E1](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/today's plan/stock-lista-y-criticos.md:706>), D2–D3 y “Decisiones intencionales” de `patrones.md`.  
   **Por qué importa:** con `waitForSubWorkflow: false`, un fallo posterior de las consultas de críticos no puede devolverse al llamador por esa llamada. El `onError` de E1 no cubre ese fallo posterior. La regla del proyecto presupone que los errores de sub-workflows llegan al padre, pero aquí falta definir otra vía de aviso o supervisión. Conviene probar un fallo de D2/D3 y verificar cómo se detecta; esto es distinto del fallo de entrega ya señalado en la revisión anterior.
