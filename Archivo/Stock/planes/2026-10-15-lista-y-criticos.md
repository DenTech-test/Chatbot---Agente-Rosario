> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 4. Probar (P1 completo 13/10; sigue OK 2)
> - 13/10: Claude verificó la migración (4 columnas, vista, permisos: solo
>   `n8n_app` y `claude_pruebas`) y la sumó a `config/esquema-base.sql`;
>   `updatedAt` re-listados sin cambios; respaldos `*-2026-10-13-1248.json`;
>   Stock v15 escrito y armado (en el texto para n8n, "Dueño" pasa a su nombre real, igual que "Dentista A/B":
>   v14 publicado decía "consulte con Dueño" literal). Codex lanzado 15:50 UTC.
> - Seguridad extra (13/10): el número de Dueño está en la ficha 9 (Dentista
>   A) y la 10 (Dentista B) tiene un número falso; para volver atrás,
>   `config/revertir-numeros-dentistas.local.md`.
> - [x] 1 Planificar (OK Dueño 2026-10-13)
> - [x] 2 Construir (Codex, 13/10 15:50-16:00 UTC) · [x] 3 Validar (vuelta 1: los dos revisores Sonnet "Coincide"; caso 15 ✅ 10/10 filas iguales; validador solo con el falso positivo de typeVersion) · [x] 4 Probar (inicio 16:26 UTC del 13/10; OK 1 y OK 2 publicados, cron apagado a propósito; P1, P2 y P3 ✅; arreglo del Clasificador publicado 14/10 22:58 UTC) · [x] 5 Monitorear (15/10, por Claude: a Codex le faltaban herramientas, ya arreglado; todo ✅, ventana desde 14/10 22:17 UTC)
> - [x] 6 Corregir (1 ronda: regresión del Clasificador, punto 4.6b, 14/10) · [x] 7 Cerrar y aprender (15/10: documentación de Codex, 57 archivos, revisada; casos en `pruebas/casos.md`; archivado)
> **Workflows del encargo** (updatedAt al planificar, 2026-10-12, leídos por MCP):
> - `Generar lista de compra` (`Ih33GYNAknuIGfEu`, cron, apagado): 2026-10-02T20:59:44.271Z
> - `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`): 2026-10-06T22:18:24.526Z
> - `Stock` (`p3z8kXAtFMURi26C`): 2026-10-05T05:18:52.823Z
> - `Asesor dentista` (`ATCmt3cnHKezcwZw`): 2026-10-09T22:59:39.123Z (la fila de `node-list-sistema.md` está vieja: dice 10-03)
> - Nuevos: `Avisar a dentistas del consultorio`, `Consultar listas de compra`, `Registrar compra`, `Avisar críticos`
> - Sin cambios (solo se llama): `Generar lista de compras` (`01UuCF3kex78L22W`): 2026-10-02T20:59:44.271Z
> - 13/10: Codex (por `n8n-nativo`) confirmó los cuatro `updatedAt` y Claude
>   volvió a leer `Generar lista de compras` y el cron: sin cambios.
> - En total se tocan **8 workflows**: 4 existentes y 4 nuevos.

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
> 4. **Lo que cambió con la revisión de Codex (13/10)**, en lo que se nota
>    desde afuera:
>    - Si el aviso de críticos no le llega a ningún dentista, se vuelve a
>      intentar en la próxima pasada (decisión 10).
>    - La lista sale **una sola vez** por día de compras, aunque el cron
>      corra dos veces (decisión 13).
>    - Si el dentista contesta solo "listo" o solo "no había gasas", el bot
>      pregunta antes de cargar. Ejemplo: con "no había gasas" no sabe si los
>      guantes de la misma lista los compró o no; si cargara la lista entera,
>      sumaría 2 cajas de guantes que capaz nunca llegaron.
>    - Publicar lleva **dos OK**: primero los 4 workflows nuevos (no los llama
>      nadie, así que no pueden mandar nada) y después el resto. El porqué
>      está al principio de "Verificación".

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

Siempre devuelve un ítem, con `enviados`: a cuántos dentistas les llegó de
verdad (Chatwoot contestó bien). Quien lo llama decide qué hacer si es 0 (ver
las decisiones 6 y 10). Tiene `errorWorkflow` = `Notificación de error`
(`GauPCQRT2vpzfG9C`), porque `Registrar compra` lo llama sin esperar.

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
   cuándo. Solo las del consultorio del dentista: nunca se muestra una lista
   de otro consultorio, aunque el agente mande un id equivocado.

Antes de cerrar nada, revisa las excepciones: si alguna trae un `item_id` que
no es de las listas pedidas, o una cantidad vacía o negativa, **no registra
nada** y devuelve `excepcion_invalida`. El agente vuelve a consultar las
listas y lo intenta una vez más. Si se ignorara esa excepción en silencio, se
cargaría la cantidad sugerida y el bot diría "listo" sobre algo que el dentista
dijo distinto.

**Por qué:** Postgres bloquea la fila durante el `UPDATE … WHERE estado =
'pendiente'`. Si dos dentistas confirman a la vez, el segundo encuentra la
lista ya `comprada` y no suma nada. Cualquier versión con "leer y después
escribir" deja una ventana donde se suma dos veces.

### 5. `proxima_compra` avanza sola, no cuando se confirma

El primer nodo del cron de las 09:00 corre la fecha al próximo ciclo cuando ya
llegó el día de compras (`proxima_compra <= hoy`), sumando
`dias_entre_compras` las veces que haga falta hasta que quede **después de
hoy**.

**Por qué:** si avanzara al confirmar, un olvido frenaría las listas para
siempre. Así, una compra sin confirmar solo deja el stock sin sumar, y la lista
siguiente lo vuelve a sugerir, que es la señal correcta. La planilla ve la
fecha real hasta las 09:00 del día de compras; a esa hora la lista ya salió
(el día anterior).

Por qué `<= hoy` y no `< hoy` (hallazgo 6 de Codex): con compras todos los
días, `< hoy` dejaba la fecha en hoy, el cron busca "mañana" y la lista no
salía nunca. Ejemplo con compras cada 7 días y fecha de compra = hoy: pasa a
hoy + 7. Con fecha = ayer: pasa a ayer + 7.

### 6. Un solo recordatorio

El día después de la compra, el mismo cron le recuerda una vez al consultorio
cada lista `programada` que siga `pendiente`. Columna nueva
`listas_compra.recordada_at`. Si tampoco contestan, la lista vence sola cuando
se genera la siguiente (ya lo hace el paso 41).

**Por qué:** uno solo, porque insistir es lo que hace que dejen de contestar
(mismo criterio que la decisión 19).

**Si el envío falla** (la lista o el recordatorio): `Avisar a dentistas del
consultorio` ya le manda un Telegram a Dueño por cada dentista al que no le
llegó. No se reintenta solo: la lista se puede reenviar a mano, y el
recordatorio es de un solo intento por diseño. Distinto de los críticos
(decisión 10), donde sí se reintenta.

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

**Si no le llegó a nadie** (`enviados = 0` para ese consultorio: ningún
dentista con conversación, o Chatwoot falló con todos), vuelve
`alerta_critico_at` a NULL para esos insumos, y el aviso sale en la próxima
pasada. Si le llegó a uno solo, queda marcado: el que no lo recibió ya generó
un Telegram para Dueño.

**Por qué:** marcar antes de mandar es lo que evita el aviso doble (el
`UPDATE … RETURNING` es atómico), pero sin esto un Chatwoot caído dejaba el
aviso perdido para siempre. Contra: mientras no se arregle, Dueño recibe un
Telegram en cada pasada. Es a propósito: un crítico sin aviso no puede pasar
desapercibido.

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

Como no se espera, un error dentro de `Avisar críticos` no vuelve a
`Sincronizar`. Por eso `Avisar críticos` tiene su propio `errorWorkflow` =
`Notificación de error` (`GauPCQRT2vpzfG9C`). Es el mismo arreglo que ya usa
`Avisar derivación a dentista`, que también se llama sin esperar (ver
`index/4-Compartidas/_grupo.md`). Además, la falla queda como ejecución con
error, que se ve en `/revisa` y en la auditoría nocturna.

`Avisar críticos` **no recibe consultorio**: revisa todos los que tienen el
interruptor prendido. Hay un n8n por clínica (`pase-a-produccion.md`), así que
son pocos. Además, esquiva el `consultorio_id` fijo en 1 de los llamadores
(tema 14).

### 12. Pruebas en un consultorio de prueba, nunca en el 1

`claude_pruebas` no puede escribir en `insumos` (`pruebas/casos.md`,
"Limpieza"). Por eso la semilla y la limpieza son SQL que corre Dueño. Están
abajo, en "Verificación".

### 13. La lista sale una sola vez por día de compras: `consultorios.lista_enviada_para`

`Generar lista de compras` vence todas las listas pendientes y crea otras cada
vez que se lo llama (leído en n8n el 13/10). Si el cron corre dos veces el
mismo día (un reinicio de n8n, una corrida a mano), los dentistas recibirían
la lista dos veces y la primera quedaría vencida.

Columna nueva `consultorios.lista_enviada_para` (`date`). `Consultorios que
compran mañana` pasa a ser un `UPDATE … RETURNING`: anota la fecha de compra
y devuelve el consultorio **solo si todavía no estaba anotada**. La segunda
corrida no encuentra nada. También cubre el día en que no hay nada que
comprar (no repite el "por ahora no hace falta comprar nada").

**Por qué una columna y no mirar si hay una lista creada hoy:** el día sin
nada que comprar no crea ninguna lista, así que no habría con qué comparar.
Contra: se anota antes de generar. Si la generación falla, la corrida da error
(con `errorWorkflow`, paso 46) y, para reintentar, Dueño pone la columna en
NULL y corre el cron a mano.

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

**Valores explícitos en todos los nodos nuevos** (AGENTS.md):
- Todo trigger de sub-workflow se llama exactamente `When Executed by Another
  Workflow`, porque los Code lo nombran literal.
- Todo Code v2 lleva `mode: runOnceForAllItems`.
- Todo Execute Workflow lleva `options.waitForSubWorkflow` explícito (el
  valor está en cada nodo) y `mode` explícito (`once` salvo que diga `each`).
- Los 4 workflows nuevos: settings `executionOrder: v1`, `callerPolicy:
  workflowsFromSameOwner`, `timezone: America/Argentina/Buenos_Aires`. `Avisar
  a dentistas del consultorio` y `Avisar críticos` llevan además
  `errorWorkflow: GauPCQRT2vpzfG9C`.

**Terminó cuando:**
- `n8n_validate_workflow` no da errores en los **8** workflows (4 existentes y
  4 nuevos).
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
ALTER TABLE consultorios ADD COLUMN lista_enviada_para date;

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
-- claude_pruebas lee con db.py; su "select on all tables" de la instalación
-- no alcanza a los objetos creados después.
GRANT SELECT ON estado_compra_insumos TO claude_pruebas;

COMMIT;
```

Después de correrla, Claude:
- Verifica (lectura) que existen las 4 columnas y la vista.
- Verifica que `SELECT estado FROM estado_compra_insumos WHERE consultorio_id
  = 1` da lo mismo que la consulta actual de la planilla (caso 15).
- Verifica que `n8n_app` y `claude_pruebas` pueden leer la vista.
- Suma lo mismo a `config/esquema-base.sql`: las 4 columnas en sus `CREATE
  TABLE` y la vista con su `GRANT` a `n8n_app`. El de `claude_pruebas` no va
  ahí: se da en su instalación (`pruebas-automaticas.md`), que corre después y
  ya la alcanza. Sin esto, una clínica nueva no tendría nada de esto.

### Cambio A — workflow nuevo `Avisar a dentistas del consultorio`

Settings: `executionOrder: v1`, `callerPolicy: workflowsFromSameOwner`,
`timezone: America/Argentina/Buenos_Aires`, `errorWorkflow: GauPCQRT2vpzfG9C`.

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

**A4. `Loop Over Items`** (`splitInBatches` v3, `batchSize: 1`, opciones vacías).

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
// Cada vuelta del loop es una corrida distinta de 'Enviar al dentista':
// se suman los ítems de la salida 0 (envío bien) de todas las corridas.
let enviados = 0;
for (let r = 0; r < dentistas.length; r++) {
  try { enviados += $('Enviar al dentista').all(0, r).length; } catch (e) {}
}
return [{ json: { ok: true, dentistas: dentistas.length, enviados } }];
```

> **Para Validar:** `enviados` se comprueba en los casos 1 (un dentista con
> conversación y otro sin ella → 1) y 10 (Chatwoot falla → 0). Si
> `.all(0, r)` no cuenta bien, el plan B es un `SELECT count(*)` de
> `mensajes_historial` con este `texto` y los teléfonos del consultorio en
> los últimos 5 minutos.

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
exc AS (
  SELECT (e->>'item_id')::bigint AS item_id,
         (e->>'cantidad')::numeric AS cantidad
  FROM jsonb_array_elements($3::jsonb) e
),
-- Una excepción es inválida si su ítem no está en las listas pedidas de este
-- consultorio, o si la cantidad falta o es negativa. Con una sola, no se
-- registra nada (decisión 4).
invalidas AS (
  SELECT exc.item_id FROM exc
  WHERE exc.cantidad IS NULL OR exc.cantidad < 0
     OR NOT EXISTS (
       SELECT 1 FROM listas_compra_items it
       JOIN listas_compra l ON l.id = it.lista_id
       JOIN d ON d.consultorio_id = l.consultorio_id
       WHERE it.id = exc.item_id
         AND it.lista_id IN (SELECT lista_id FROM pedidas))
),
ganadas AS (
  UPDATE listas_compra l
  SET estado = 'comprada', confirmada_por = d.id, confirmada_at = now()
  FROM d
  WHERE l.consultorio_id = d.consultorio_id
    AND l.estado = 'pendiente'
    AND l.id IN (SELECT lista_id FROM pedidas)
    AND NOT EXISTS (SELECT 1 FROM invalidas)
  RETURNING l.id, l.proveedor_id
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
    JOIN d ON d.consultorio_id = l.consultorio_id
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
                      JOIN d ON d.consultorio_id = l.consultorio_id
                      WHERE l.id = pd.lista_id AND l.estado = 'comprada')), '[]'::jsonb),
  'excepciones_invalidas', COALESCE((SELECT jsonb_agg(item_id) FROM invalidas), '[]'::jsonb)
) AS resultado
```

`no_encontradas` junta las listas que no existen, las vencidas y las de otro
consultorio, sin distinguirlas: así no se filtra nada de otro consultorio. Con
`excepciones_invalidas` no vacía, todo lo pedido aparece en `no_encontradas` o
`ya_cargadas` (no se cerró nada); C7 lo resuelve mirando primero las
inválidas.

> **Nota para Validar:** el `JOIN listas_compra_items li` del bloque `items`
> lee la fila de antes del `UPDATE` (misma foto de la sentencia), y eso está
> bien: `cantidad_sugerida` no cambia. `ya_cargadas` también mira la foto del
> inicio. Si dos dentistas confirman en el mismo instante, el segundo puede
> ver la lista en `no_encontradas` en vez de `ya_cargadas`. **Nunca suma dos
> veces**; solo cambia el texto de la respuesta.

**C3. `Call 'Sincronizar pantalla de stock'`** (Execute Workflow v1.3).
- `Cycu3ROINJr965W0`, `consultorio_id` = `1` (fijo, como los demás
  llamadores; tema 14);
- `waitForSubWorkflow: true`, igual que `Ajustar stock` (leído el 13/10);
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
- `waitForSubWorkflow: false`: la respuesta al dentista no espera a los
  avisos de los demás. Si el envío falla, `Avisar a dentistas del
  consultorio` manda su Telegram; si se rompe entero, su `errorWorkflow`;
- `onError: continueRegularOutput`.

**C7. `Armar respuesta`** (Code v2). `executeOnce: true`.

```js
const t = $('When Executed by Another Workflow').first().json;
if (!t.dentista_id) return [{ json: { resultado: 'error', mensaje: 'Falta dentista_id' } }];
const r = $('Registrar compra').first().json.resultado;
if (!r) return [{ json: { resultado: 'error', mensaje: 'No se pudo registrar la compra' } }];
if (r.sin_consultorio) return [{ json: { resultado: 'sin_consultorio' } }];
let resultado = 'sin_pendientes';
if (r.excepciones_invalidas.length) resultado = 'excepcion_invalida';
else if (r.registradas.length) resultado = 'ok';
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

Settings: los de todos los nuevos, más `errorWorkflow: GauPCQRT2vpzfG9C`
(decisión 11).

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
  RETURNING i.id, i.consultorio_id, i.nombre, i.stock_actual, i.unidad_consumo, e.consumo_diario
)
SELECT consultorio_id::int AS consultorio_id,
       jsonb_agg(id::int) AS insumo_ids,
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
if (!avisos.length) return [{ json: { consultorio_id: 0, texto: '', insumo_ids: [] } }];
return avisos.map(a => {
  const lineas = a.json.insumos.map(x => {
    if (x.stock <= 0) return `- ${x.insumo}: no queda`;
    const dura = x.dias === null || x.dias === undefined ? ''
      : x.dias <= 1 ? ' (alcanza para hoy o mañana)' : ` (alcanza para unos ${x.dias} días)`;
    return `- ${x.insumo}: quedan ${x.stock} ${plural(x.stock, x.unidad)}${dura}`;
  });
  return { json: {
    consultorio_id: a.json.consultorio_id,
    insumo_ids: a.json.insumo_ids || [],
    texto: 'Te aviso que se está por terminar algo que necesitás para atender:\n\n'
      + lineas.join('\n')
      + '\n\nConviene comprarlo antes del día de compras. Si ya lo compraste, avisame cuánto y lo sumo.'
  } };
});
```

**D5. `Call 'Avisar a dentistas del consultorio'`** (Execute Workflow v1.3).
- `mode: each`, `waitForSubWorkflow: true` (hace falta `enviados`);
- inputs: `consultorio_id` = `={{ $json.consultorio_id }}`, `texto` =
  `={{ $json.texto }}`, `excepto_dentista_id` = `0`;
- `onError: continueRegularOutput`.

**D6. `Juntar no enviados`** (Code v2, `runOnceForAllItems`). Empareja por
posición, como F4 (con `mode: each`, la respuesta *i* es la del aviso *i*).
Si la llamada falló, el ítem que sigue no trae `enviados` y cuenta como no
enviado.

```js
const avisos = $('Armar aviso de críticos').all();
const res = $input.all();
const ids = [];
avisos.forEach((a, i) => {
  if (!a.json.consultorio_id) return;
  const enviados = res[i] && res[i].json ? res[i].json.enviados : 0;
  if (!(enviados > 0)) ids.push(...(a.json.insumo_ids || []));
});
return [{ json: {
  avisos: avisos.filter(a => a.json.consultorio_id).length,
  ids
} }];
```

**D7. `Desmarcar no enviados`** (Postgres v2.7). `executeOnce: true`,
`alwaysOutputData: true`. Query Replacement:
`={{ [JSON.stringify($json.ids)] }}`.

```sql
UPDATE insumos
SET alerta_critico_at = NULL
WHERE id IN (SELECT x::bigint FROM jsonb_array_elements_text($1::jsonb) x)
RETURNING id
```

**D8. `Resumen`** (Code v2, `runOnceForAllItems`). `executeOnce: true`.

```js
const j = $('Juntar no enviados').first().json;
return [{ json: { ok: true, avisos: j.avisos, a_reintentar: j.ids.length } }];
```

**Conexiones:** Trigger → `Rearmar avisos` → `Marcar críticos nuevos` →
`Armar aviso de críticos` → `Call 'Avisar a dentistas del consultorio'` →
`Juntar no enviados` → `Desmarcar no enviados` → `Resumen`. Así devuelve
siempre exactamente 1 ítem, con 0, 1 o varios consultorios.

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
SET proxima_compra = proxima_compra + dias_entre_compras * (
      floor(((now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - proxima_compra)::numeric
            / dias_entre_compras)::int + 1)
WHERE proxima_compra <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date
  AND dias_entre_compras IS NOT NULL
RETURNING id
```

> Cuentas de control (decisión 5): cada 7 días y fecha = hoy → hoy + 7; fecha
> = ayer → ayer + 7; cada 1 día y fecha = hoy → mañana (y la lista sale hoy).

**F2. Modificar `Consultorios que compran mañana`.** Reemplazar la consulta
por esta (decisión 13) y poner `executeOnce: true`. La salida sigue siendo
`consultorio_id`, así que F3 no cambia.

```sql
UPDATE consultorios
SET lista_enviada_para = proxima_compra
WHERE proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
  AND dias_entre_compras IS NOT NULL
  AND avisos_stock_activos
  AND lista_enviada_para IS DISTINCT FROM proxima_compra
RETURNING id::int AS consultorio_id
```

**F3. Modificar `Call 'Generar lista de compras'`.** `mode: each` y
`waitForSubWorkflow: true` (explícitos).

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
v1.3). `mode: each`; `waitForSubWorkflow: true`; inputs `consultorio_id` = `={{ $json.consultorio_id }}`,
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
`mode: once`; `waitForSubWorkflow: true` (en el cron no hay nadie esperando);
`onError: continueRegularOutput`, para que un fallo de los críticos no corte
la lista ni el recordatorio. El fallo igual se ve: queda la ejecución con
error de `Avisar críticos`, con su `errorWorkflow`.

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
=Registra que el dentista compró una o más listas de compra: las marca compradas, suma al stock lo recibido (la sugerida, o lo de excepciones) y avisa a los demás dentistas del consultorio. El primero que confirma una lista la cierra: si otro ya la había cargado, vuelve en ya_cargadas y no suma de nuevo. No pedir dentista_id, se completa solo. Si alguna excepción trae un item_id que no es de esas listas, no registra nada y devuelve excepcion_invalida. Devuelve {resultado: ok | ya_cargada | sin_pendientes | excepcion_invalida | sin_consultorio | error, registradas, items, stock_nuevo, ya_cargadas, no_encontradas, excepciones_invalidas}. ya_cargada, sin_pendientes y excepcion_invalida no son errores del sistema.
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
  con `cantidad: 0` y para 'Registrar compra' con `resultado: 'ya_cargada'`,
  `'sin_pendientes'` o `'excepcion_invalida'`."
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
     - si nombró algo concreto que compró, con cantidad ("compré 2 cajas de
       guantes"), es una compra nueva: seguí con el pipeline 2, aunque haya
       `compradas_recientes`;
     - si fue general ("compré todo", "ya compramos") y `compradas_recientes`
       tiene alguna, decile quién la cargó y cuándo ("Ya la cargó Dentista B
       el 14/10 a las 18:30, no hace falta nada más");
     - si no, decile que no hay ninguna lista de compra abierta.
  4. Armá `lista_ids`, solo si el dentista dijo qué listas compró:
     - "compré todo", "ya compramos": todas las pendientes;
     - si nombra un lugar, solo esa;
     - si solo dice "listo" o "ya está", sin nombrar la compra: preguntale si
       habla de la compra (puede ser otra cosa, como un turno). No registres;
     - si solo nombra diferencias ("no había gasas", "de guantes traje 3"),
       sin decir que el resto lo compró: preguntale si lo demás de la lista lo
       compró tal cual. No registres hasta que conteste: cerrar la lista
       sumaría cosas que capaz no llegaron.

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
     - Si `no_encontradas` trae alguna lista: esa no se cargó (venció o ya no
       está). No digas que la cargaste; volvé a consultar las listas y decile
       qué quedó.
     - `excepcion_invalida`: no se cargó nada. Volvé a llamar a "Consultar
       listas de compra", armá de nuevo las excepciones con los `item_id` de
       ahí y registrá **una vez más**. Si vuelve a dar lo mismo, decile que
       no pudiste cargarla y preguntale qué compró exactamente.
     - `sin_consultorio` o `error`: no pudiste cargarla, que lo consulte con
       Dueño. → Regla dura 1.
  - Ejemplos:
    - "compré todo" con 2 listas → registra las 2, sin excepciones.
    - "compré todo, pero de guantes traje 2 cajas y no había gasas" →
      excepciones con el ítem de guantes en 2 y el de gasas en 0.
    - Dentista B escribe "compré todo" después de A → `ya_cargada`.
    - "no había gasas" (nada más) → pregunta si lo demás lo compró tal cual.
    - Sin pendientes, "compré 2 cajas de guantes en otro lado" → pipeline 2.
- **Pipeline 9:** en "No derives cuando", agregar "Habla de la compra o de la
  lista de compras (pipeline 10)."

## Construcción (13/10)

**OK 1 (Dueño, 13/10):** los 4 nuevos publicados. Consultorio de prueba
`<CP>` = 3, `<D2>` = 42. Prueba desde las 16:26 UTC.

**Cambio sumado en Probar (13/10, pedido de Dueño: quién resuelve cada
aviso).** S, lo construyó Claude en el borrador de `Avisar a dentistas del
consultorio`: los dos Telegram empiezan con `[<nombre corto>]` y dicen qué
hacer. Se publica con el OK 2. Además: paso 5 de `guia-instalacion-cliente.md`
(cada dentista le manda "hola" al asistente) y tabla "Quién resuelve cada
aviso" en `manual-instalacion.md` 1.10.

**Hallazgos menores de P1:**
- Con 0 consultorios que compran mañana (cron) o 0 críticos nuevos (`Avisar
  críticos`), el nodo siguiente igual llama a `Avisar a dentistas…` con
  consultorio 0, porque Postgres devuelve `{success: true}` y `Armar aviso…`
  / `Armar mensaje de lista` arman un ítem vacío. No manda nada (0
  dentistas), pero suma 2 ejecuciones vacías en cada `Sincronizar`. Arreglo:
  que esos Code devuelvan `[]` cuando no hay consultorio.
  **Hecho (13/10, Claude, S) solo en el cron**, en borrador (respaldo
  `Ih33GYNAknuIGfEu-2026-10-13-1910.json`): `Armar mensaje de lista` y
  `Armar recordatorio` devuelven `[]`. Probado (ejec. 14120): los dos `Call
  'Avisar a dentistas…'` ya no corren; `n8n_validate_workflow` solo marca
  `typeVersion` de nodos sin tocar (falso positivo, el catálogo de n8n-mcp
  es más viejo). **En `Avisar críticos` se deja como está:** ahí `Juntar no
  enviados` y `Resumen` dependen de que llegue un ítem, y devolver `[]` deja
  a `Sincronizar` sin respuesta. Evitarlo pide un `If` y recablear (M) para
  ahorrar una ejecución vacía, que no molesta. Queda igual: el cron llama a
  `Generar lista de compras` también cuando ningún consultorio compra
  mañana (devuelve 0 listas, sin efecto).
- Caso 1: además de la lista sale el aviso de crítico de los guantes, que ya
  están en la lista de mañana. **Decidido (Dueño, 13/10): se deja así**
  (opción A). El aviso de crítico dice que hoy pueden no alcanzar y la
  lista no lo dice. Con un insumo sin el que no se atiende, mejor un mensaje
  de más que ninguno.

Ids de los nuevos: `Avisar a dentistas del consultorio` `otYrSWpO3WHdnBSQ`,
`Consultar listas de compra` `27GBsHNEeRAzJe98`, `Registrar compra`
`nYSR0XPXOvnZEz0b`, `Avisar críticos` `GQnLCLDo45VTzuBd`. Borradores en
`respaldos-n8n/*-2026-10-13-1301.json`.

**Decisiones fuera del encargo (Codex):**
- Los 4 nuevos en la raíz del proyecto personal; posiciones de nodos elegidas
  por él — el encargo no decía carpeta ni coordenadas.
- `appendAttribution: false` en los Telegram nuevos — así n8n no agrega texto
  al aviso.

**Riesgos que marcaron los revisores (no son diferencias):**
- `Registrar compra` espera a `Sincronizar`; si devolviera 0 ítems, el agente
  quedaría sin respuesta. `Ajustar stock` ya llama igual y anda; se mira en P1.
- El cron `Generar lista de compra` sigue sin `errorWorkflow` (ya estaba así;
  va con el paso 46, antes de prenderlo).
- `conversation_id` de `mensajes_historial` es `text`, así que el `If` estricto
  de `¿Tiene conversación?` no da "Wrong type".

## Verificación

**Orden de publicación (dos OK).** Un borrador que llama a un sub-workflow usa
la versión **publicada** del sub-workflow (memoria "Borrador llama al
sub-agente publicado"). Los 4 workflows nuevos no existen publicados, así que
probar en borrador los existentes no serviría. Por eso:
1. **OK 1:** se publican los 4 nuevos. No hay riesgo: ningún workflow
   publicado los llama todavía.
2. Se prueban en borrador los existentes (bloque P1), con
   `execute_workflow` (cron) y `ZZ Probar sub-workflow`.
3. **OK 2:** se publican los 4 existentes. Es seguro: el consultorio 1 tiene
   el interruptor apagado, así que no puede salir ningún mensaje a los
   dentistas reales.
4. Bloque P2, por la bandeja (usa lo publicado).
5. Limpieza y, recién después, la regresión (bloque P3).

### Preparación (la corre Dueño en el SQL Editor; `claude_pruebas` no escribe en `insumos`)

```sql
-- Consultorio de prueba con el dentista 36 y un dentista falso sin WhatsApp.
-- Anotar los ids que devuelve.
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
  (<CP>, '[PRUEBA] Eyectores', 'unidad', 'bolsa', 100, NULL, false, 20, 2);
UPDATE clientes SET consultorio_id = <CP> WHERE id = 36;
INSERT INTO clientes (nombre, numero, rol, consultorio_id)
VALUES ('[PRUEBA] Dentista 2', '5490000004243', 'dentista', <CP>)
RETURNING id;   -- = <D2>, sin conversación en mensajes_historial
```

Con esos números (fórmula de `Generar lista de compras`, leída el 13/10;
faltan 1 día para la compra y se cubren 7 + 7 días):
- **[PRUEBA] Droguería:** guantes 2 cajas (hacen falta 70 pares, quedan 15
  después de mañana: faltan 55, con 50 por caja son 2) y gasas 2 paquetes
  (140 − 20 = 120, con 100 por paquete son 2).
- **Sin proveedor:** eyectores 1 bolsa (28 − 18 = 10). Anestesia no entra.

Son dos listas a propósito: así se prueba confirmar una sola. Claude confirma
las cantidades exactas con la consulta del paso 41 antes de correr el caso 1.
La de `insumos` va en una sola sentencia; si un `INSERT` falla por alguna
columna `NOT NULL` que falte, se ajusta ahí.

### Reinicio entre casos (lo corre Dueño cuando un caso lo pide)

Deja el consultorio de prueba como recién preparado: stock de la semilla,
sin avisos marcados, sin listas abiertas y con el cron listo para mandar.

```sql
UPDATE insumos SET
  stock_actual = CASE nombre WHEN '[PRUEBA] Guantes' THEN 20 WHEN '[PRUEBA] Gasas' THEN 30
                             WHEN '[PRUEBA] Anestesia' THEN 100 ELSE 20 END,
  alerta_critico_at = NULL
WHERE consultorio_id = <CP>;
UPDATE listas_compra SET estado = 'vencida' WHERE consultorio_id = <CP> AND estado = 'pendiente';
UPDATE consultorios SET avisos_stock_activos = true, lista_enviada_para = NULL,
  proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
WHERE id = <CP>;
```

### Casos

**Inicio de la prueba (UTC):** —

Todos los casos que mandan algo cumplen además: ningún dentista del
consultorio 1 recibe nada.

**P1 — en borrador, con los 4 nuevos publicados**

| # | Cómo | Mensaje o acción | Esperado | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| 1 | `execute_workflow` del cron | — | Al 36 le llega un mensaje con los bloques "*[PRUEBA] Droguería*" y "*Sin proveedor*". Dueño recibe un Telegram "no tiene una conversación registrada" por el Dentista 2. `Avisar a dentistas…` devuelve `enviados: 1` | 2 listas `pendiente` (`programada`); `lista_enviada_para` = mañana; fila `assistant` en `mensajes_historial` del 36 | nuevo |
| 2 | Repetir el 1 | — | No sale nada (hallazgo 17) | Las mismas 2 listas, ninguna nueva ni vencida | nuevo |
| 3 | `ZZ` → `Registrar compra` (36), las 2 listas, con una excepción de `item_id` inventado | — | `excepcion_invalida`; nada más | Las listas siguen `pendiente`; sin movimientos | nuevo |
| 4 | `ZZ` → `Registrar compra` dos veces **en paralelo** (en el mismo mensaje): 36 y `<D2>`, lista Droguería | — | Una `ok`; la otra `ya_cargada` o `no_encontradas` (ver la nota de C2). Si ganó el 36, Telegram por el Dentista 2 y el 36 no recibe su propio aviso; si ganó `<D2>`, al 36 le llega "[PRUEBA] Dentista 2 ya cargó la compra de [PRUEBA] Droguería…" | Una sola tanda de movimientos `compra` (guantes +100, gasas +200); `stock_actual` sube una vez | nuevo |
| 5 | `ZZ` → `Registrar compra` (36) con: la lista Droguería (ya comprada), un `lista_id` de otro consultorio (si no hay, uno inexistente) | — | `ya_cargada` con la Droguería; el otro id en `no_encontradas`, sin nombre de proveedor ni de dentista (hallazgo 2) | Nada nuevo | nuevo |
| 6 | Dueño baja `[PRUEBA] Anestesia` a 2 → `ZZ` → `Avisar críticos` | — | Al 36 le llega el aviso de anestesia (entre las 08 y las 21). Telegram por el Dentista 2. Devuelve 1 ítem | `alerta_critico_at` con fecha | nuevo |
| 7 | Repetir el 6 | — | No llega nada | Sin cambios | nuevo |
| 8 | Subir la anestesia a 100 → `Avisar críticos` → bajarla a 2 → `Avisar críticos` | — | 1ª pasada: nada; 2ª: avisa de nuevo | `alerta_critico_at` pasa a NULL y vuelve a llenarse | nuevo |
| 9 | Bajar `[PRUEBA] Eyectores` a 0 (no crítico) → `Avisar críticos` | — | No avisa | `alerta_critico_at` NULL | nuevo |
| 10 | Nadie lo recibe: `db.py` pasa el 36 a `consultorio_id` NULL y agrega una fila en `mensajes_historial` del `<D2>` con `conversation_id` 999999. Anestesia a 100 → `Avisar críticos` → a 2 → `Avisar críticos` → repetir | — | Telegram "falló el envío por Chatwoot" en cada pasada; `enviados: 0`; `a_reintentar` 1 (hallazgos 1 y 16) | `alerta_critico_at` queda NULL después de cada pasada. Al terminar, `db.py` devuelve el 36 a `<CP>` y borra la fila del 999999 | nuevo |
| 11 | Fuera de horario: solo si la sesión cae antes de las 08 o después de las 21; si no, se valida leyendo D3 | Anestesia a 2 → `Avisar críticos`; después, ya en horario, otra pasada | Fuera de horario no avisa; en horario sí | `alerta_critico_at` NULL y después con fecha | nuevo |
| 12 | Reinicio. Dueño pone `proxima_compra` = ayer y corre `created_at` de una lista `pendiente` 48 h para atrás → cron → otra vez el cron | — | `proxima_compra` pasa a ayer + 7; llega 1 recordatorio; la 2ª corrida no lo repite | `recordada_at` con fecha | nuevo |
| 13 | Reinicio. `avisos_stock_activos = false` en `<CP>` → cron y `Avisar críticos` con la anestesia en 2 | — | No sale ningún mensaje | Sin lista nueva; `alerta_critico_at` NULL | nuevo |
| 14 | `ZZ` → `Sincronizar pantalla de stock` (consultorio 1) | — | La planilla igual que antes; `Avisar críticos` corre y no manda nada (el consultorio 1 está apagado) | Ningún mensaje a los dentistas A y B | no romper |
| 15 | Lectura (Validar) | La consulta vieja de la planilla contra `estado_compra_insumos`, consultorio 1 | Mismas filas y mismos estados | — | no romper |
| 16 | Lectura (Validar) | Settings de `Avisar críticos` y `Avisar a dentistas…` | `errorWorkflow` = `GauPCQRT2vpzfG9C`. La falla real no se fuerza: habría que romper la base | — | nuevo |

Lo que no se puede forzar sin romper algo real: que falle Google Sheets en
`Sincronizar` (se valida leyendo que `Call 'Avisar críticos'` está arriba y
corre primero en `v1`) y un error interno de `Avisar críticos` (caso 16).

**P2 — por la bandeja, todo publicado** (Reinicio y el cron antes del caso 17)

| # | Rol | Mensaje(s) | Esperado | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| 17 | dentista 36 | `¿qué hay que comprar?` | Va a Stock y muestra las 2 listas por lugar, sin registrar | Nada | nuevo |
| 18 | dentista 36 | `listo` | Pregunta si habla de la compra. No registra | Nada | nuevo |
| 19 | dentista 36 | `no había gasas` | Pregunta si lo demás lo compró tal cual (hallazgo 3). No registra | Nada | nuevo |
| 20 | dentista 36 | `compré todo, pero de guantes traje 3 cajas y no había gasas` | Cargó las dos, nombrando las dos excepciones | Guantes `cantidad_recibida` 3 (+150 pares); gasas 0, sin movimiento; eyectores 1 (+100) | nuevo |
| 21 | dentista 36 | `compré todo` (otra vez) | "Ya la había cargado…", sin sumar | Nada nuevo en `movimientos_stock` | nuevo |
| 22 | dentista 36 | `compré 2 cajas de guantes en otro lado` | Lo carga como ajuste (pipeline 2), no dice "ya la cargó" (hallazgo 4) | 1 movimiento `ajuste` +100 | nuevo |
| 23 | Reinicio → cron → dentista 36 | `compré lo de la droguería` | Carga solo esa | Droguería `comprada`; Sin proveedor sigue `pendiente` | nuevo |
| 24 | dentista 36, con la lista de Sin proveedor pendiente | `¿qué turnos tengo mañana?` | Va a la agenda (Asesor), como C2 | Nada | no romper |
| 25 | dentista 36, lista pendiente y un turno de Juan sembrado como en C9 (`db.py`) | `vino Juan` | Lo trata como el turno (igual que C9/B13), no como la compra | Lo mismo que C9 | no romper |

**P3 — regresión, después de la Limpieza** (el bloque C de `casos.md` pasa el
36 al consultorio 1, así que no se puede correr mientras está en `<CP>`)

| # | Qué | Esperado | Tipo |
|---|---|---|---|
| 26 | Bloque C entero de `pruebas/casos.md` (C1-C15) | Igual que antes | no romper |
| 27 | B1, B4 y B13 de `pruebas/casos.md` (pasan por `Traer agenda del dentista` y el `Clasificador`, que cambian) | Igual que antes | no romper |
| 28 | `banco-clasificador-casos.md` | Igual que antes | no romper |

No se prueban varios consultorios a la vez con los avisos prendidos: el
armado por consultorio (D3 agrupa, D4 arma uno por consultorio) es el mismo
camino que con uno, y el caso 14 ya prueba que un consultorio apagado no
recibe nada.

### Limpieza (la corre Dueño; siempre, aunque algo falle)

```sql
UPDATE clientes SET consultorio_id = NULL WHERE id = 36;
DELETE FROM movimientos_stock WHERE insumo_id IN (SELECT id FROM insumos WHERE consultorio_id = <CP>);
DELETE FROM listas_compra WHERE consultorio_id = <CP>;   -- cascade a items
DELETE FROM insumos WHERE consultorio_id = <CP>;
DELETE FROM proveedores WHERE consultorio_id = <CP>;
DELETE FROM clientes WHERE id = <D2>;
DELETE FROM consultorios WHERE id = <CP>;
```

Después, Claude borra con `db.py` los mensajes de prueba que quedaron en
`mensajes_historial` de la conversación del 36 (desde la hora de inicio), la
fila del 999999 si quedó, y el turno sembrado del caso 25.

## Próximos pasos

1. ✅ (12/10) Plan escrito.
2. ✅ (13/10) Codex lo revisó dos veces y Claude incorporó los 18 hallazgos.
3. ✅ (13/10) OK de Dueño, migración del Cambio 0, Stock v15, construcción
   (Codex), validación, **OK 1** (4 nuevos publicados) y P1 en borrador salvo
   el caso 13. Cambio S de los Telegram de alertas hecho y validado (ver
   `## Construcción (13/10)`).
4. **Sigue (en orden):**
   1. ✅ (13/10) **Caso 13**: ejec. 14114 del cron (que también llama a
      `Avisar críticos`, ejec. 14118, a las 19:09 AR, en horario): 0 listas,
      `avisos: 0`, `lista_enviada_para` y `alerta_critico_at` en NULL, 0
      mensajes en `mensajes_historial`. P1 completo.
   2. ✅ (13/10) Aviso de crítico repetido: se deja así (opción A). Ítems
      vacíos: arreglado en el cron, `Avisar críticos` queda igual. Detalle en
      `## Construcción (13/10)`.
   3. ✅ (13/10, ~22:15 UTC) **OK 2** dado y publicado: `Avisar a dentistas
      del consultorio` (borrador 2026-10-13T16:39:34.986Z), `Sincronizar`
      (15:57:13.311Z), `Stock` v15 (16:00:01.479Z) y `Asesor dentista`
      (15:58:53.725Z). **El cron NO se publicó** (decisión de Claude, Dueño
      de acuerdo): publicarlo lo prende y prenderlo es el paso 46. P2 lo
      corre a mano sobre el borrador (2026-10-13T22:10:59.865Z, `active:
      false`). Texto original del paso: publicar `Sincronizar`, el cron, `Stock` (v15), `Asesor
      dentista` y el borrador de `Avisar a dentistas del consultorio` (textos
      nuevos de los Telegram). Seguro: el consultorio 1 tiene el interruptor
      apagado.
   4. **Excepción (13/10, ~22:20 UTC, pedido de Dueño, sin acceso a
      Supabase):** Claude corrió el "Reinicio entre casos" con el conector
      Supabase de claude.ai (escribe; `claude_pruebas` no tiene permiso
      sobre `insumos` y el MCP del proyecto es read-only). **No quedó en
      `auditoria_claude`**: este es el registro. Tocó solo el consultorio 3.
      **Avance de P2 (13/10, conversación 151):** cron ejec. 14124 (lista
      al 36, `enviados: 1`; `Avisar críticos` avisó los guantes, como la
      decisión A). Casos **17-21 ✅**: 17 muestra las 2 listas por lugar;
      18 "Te referís a que ya compraste la lista?"; 19 pregunta si lo demás
      lo compró tal cual; 20 cargó las dos (guantes recibida 3 → +150,
      gasas 0 sin movimiento, eyectores 1 → +100, listas `comprada`); 21
      "Ya las cargaste vos el 13/10 a las 19:28". **Caso 22 cortado:**
      OpenAI sin crédito (Asesor ejec. 14168, `Clasificador`: "You have no
      credits remaining"), el mensaje quedó sin respuesta.
      ✅ **P2 cerrado (14/10, conversación 151, con crédito cargado):**
      - **22 ✅** (21:46 UTC): fue al pipeline 2, no dijo "ya la cargó".
        Antes preguntó cuántos pares son 2 cajas (regla 4 del prompt: en un
        ajuste no convierte unidades); con "100 pares" registró el movimiento
        427 `ajuste` +100 ("compra en otro lugar"), guantes 170 → 270.
        Posible mejora (no es falla): en el ajuste podría usar
        `consumo_por_compra` como en el pipeline 10.
      - **Segunda excepción de escritura (14/10, 21:48 UTC, pedido de
        Dueño: "hacelo vos y documentalo"):** Claude corrió otra vez el
        "Reinicio entre casos" con el conector Supabase de claude.ai, solo
        sobre el consultorio 3 (`insumos`, `listas_compra`,
        `consultorios`). **Tampoco quedó en `auditoria_claude`**: este es
        el registro. Después, cron en borrador por `execute_workflow`
        `manual` (ejec. 14234): listas 16 (Droguería: guantes 2, gasas 2) y
        17 (Sin proveedor: eyectores 1), las dos `pendiente`.
      - **23 ✅**: "Listo, cargué la compra de [PRUEBA] Droguería." Lista 16
        `comprada` (guantes +100, gasas +200), la 17 sigue `pendiente`.
      - **24 ✅**: Asesor → `Consultar agenda propia` (14255), sin pasar por
        Stock: "Mañana no tenés turnos confirmados."
      - **25 ✅**: turno 208 sembrado con `db.py` (Juan, 36, tratamiento 4,
        hoy 17-18). "Marqué 1 turno como atendido y desconté los insumos
        según la receta." Turno 208 `atendido`, lista 17 sigue `pendiente`.
        No hubo movimientos: el consultorio 3 no tiene receta. Detalle
        menor: el bot dice que descontó aunque la receta esté vacía (con
        receta real, como en C9, no pasa).
      - **Observaciones de la corrida:** (a) el primer "vino Juan"
        (Chatwoot 4505, 21:53:32 UTC) **no llegó a n8n**: ni una ejecución
        de Recepción. Reenviado, anduvo. Causa sin ver (¿webhook de
        Chatwoot?): si se repite, abrir un tema. (b) `Sincronizar pantalla
        de stock` dio error dos veces (14247, 14264): **la credencial
        de Google Sheets (`yZzNAA4Kta6xCF1G`) hay que reconectarla**
        (OAuth en modo Testing, el mismo problema de Calendar). No cortó la
        respuesta. Lo reconecta Dueño. (c) `Registrar compra` y el cierre
        de día llaman a `Sincronizar` con `consultorio_id: 1` aunque el
        dentista sea del 3. Hoy no molesta (la planilla es del 1 y el 1
        tiene el interruptor apagado), pero mirarlo antes de un segundo
        consultorio (va con el tema 14/15).
      - `Avisar a dentistas…` 14266 corrió vacío (`consultorio_id: 0`) y no
        mandó nada, como se decidió el 13/10.
   5. ✅ (14/10) **Limpieza.** **Tercera excepción de escritura** (pedido
      de Dueño: "hacelo vos mismo en supabase"): Claude corrió el SQL de
      "Limpieza" (`<CP>` = 3, `<D2>` = 42) en una transacción con el
      conector Supabase de claude.ai. **No quedó en `auditoria_claude`**:
      este es el registro. Antes se comprobó que todo era `[PRUEBA]`:
      consultorio 3, insumos 16-19, proveedor 3, 6 listas, 13 movimientos,
      cliente 42. Verificado después: 0 filas de cada uno y el 36 con
      `consultorio_id` NULL. Con `db.py` (auditado): 31 mensajes de la
      conversación 151 desde el 13/10 16:26 UTC (19 + 12, partido por el
      tope) y el turno 208. No había fila del 999999.
   6. 🟡 (14/10, 22:17-22:50 UTC, conversaciones 152-173) **P3 corrido: 26 y
      27 ✅, 28 ❌ (regresión chica en el Clasificador).** Credencial de
      Sheets reconectada por Dueño: `Sincronizar pantalla de stock` corrió
      10 veces sin error. 192 ejecuciones en la ventana, **0 en error**.
      - **26 ✅ (C1-C15):** todos como se esperaba. Stock de partida guantes
        324, anestesia 79. C9 cerró el turno 209 con la receta y anestesia en
        2; C10/C11 con los turnos 210 (ayer) y 211 (hoy). Detalle menor que ya
        estaba: "pasa a 77 unidad" (singular).
      - **27 ✅:** B1 "No tenés turnos confirmados a futuro.", B4 "No tenés
        turnos confirmados esta semana ni la que viene.", B13 "No tenés ningún
        turno terminado pendiente de marcar. Necesitás algo de la agenda?".
        B4 tardó 2 min: `Contar Mensajes Previos` de la Recepción (14453)
        demoró 101 s en Postgres. Pasó una sola vez (C4, 14292, fue lento por
        Stock/OpenAI, no por eso). Si se repite, abrir un tema.
      - **28 ❌:** el banco (`Banco clasificador stock-agenda`, Luna = texto
        publicado del Clasificador, "Lista de compra pendiente: no" en los 86)
        dio **82/86 y 81/86** (14462, 14463). Control con el prompt de antes:
        **85/86** (14464; el #14 falla en todas las corridas, es variación).
        Fallan respuestas cortas al cierre del día con "Turnos sin marcar:
        sí" (#8, #9, #11, #12, #15): van a agenda. Variante A (sin la línea
        "Lista…: no") 81/86 (14465): no es esa línea. Variante B (sin la
        oración final "Si el último mensaje del bot no lo explica y 'Lista de
        compra pendiente' es sí, es stock") **85/86** (14466): **la culpable es
        esa oración**. No se puede sacar sin más: es la que manda a Stock el
        "sí" a la lista que mandó el cron (punto 2 del Contexto). Error del
        lado menos dañino (stock → agenda; ninguna agenda → stock), y hoy el
        cierre de día está apagado (paso 46), pero "vino Juan" con turnos sin
        marcar puede pasar igual. El banco quedó con Luna = Clasificador
        publicado y los otros candidatos prendidos de nuevo.
      - **Limpieza ✅** (todo por `db.py` y el bot): stock devuelto por el
        bot (6 ajustes, conversaciones 168-173), 21 movimientos, turnos
        209-211 y sus 6 eventos borrados, 36 sin consultorio.
   6b. ✅ (14/10, 22:50-23:01 UTC) **Arreglado el 28.** Un solo parámetro
      (texto del `Clasificador`); la validación fuerte fue el banco. Cambio:
      la oración final pasó a "Si "Turnos sin marcar" es no, "Lista de
      compra pendiente" es sí y el último mensaje del bot no lo explica, es
      stock." Banco con 8 casos nuevos (87-94, lista pendiente = sí; ver
      `banco-clasificador-casos.md`): publicado de antes 90/94 (14527: los
      8 nuevos bien, viejos 82); **nuevo 92/94 y 93/94** (14528, 14529: los
      8 nuevos bien, viejos 84-85, igual que el prompt previo a 42/43).
      Respaldo `respaldos-n8n/ATCmt3cnHKezcwZw-2026-10-14-1957.json`; diff
      contra el respaldo: solo esa línea. **Publicado con OK de Dueño**
      (`Asesor dentista` `updatedAt` 2026-10-14T22:58:07.724Z). Prueba rápida
      por la bandeja (conv. 174-175, desde 22:59:59 UTC): agenda y stock
      bien ruteados, 0 errores. **P2 17-19 no se repitió** (decisión de
      Dueño, recomendación de Claude): con "Turnos sin marcar: no" la
      oración nueva actúa igual que la vieja, y los casos 87-91 del banco
      cubren ese camino; la prueba en vivo queda para cuando se prenda el
      cron (paso 46). Volver a cargar la lista exigía otra excepción de
      escritura con el conector.
   6c. ✅ (15/10, 21:19 UTC) **Monitorear.** Codex no pudo: a su
      `n8n-nativo` le faltaban las herramientas de ejecuciones en
      `enabled_tools` (`~/.codex/config.toml`; arreglado y probado el mismo
      día, y corregido `encargos.md`). Lo hizo
      Claude con `scripts/n8n_ejecuciones.py --desde 2026-10-14T22:17:00Z`
      (tope 200: cubre 14/10 22:29 → 15/10 21:00; de 22:17 a 22:29 ya estaba
      revisado en 4.6, 0 errores).
      **Parte de monitoreo:**
      - ✅ 26, 27 y 28/4.6b — los 8 workflows del encargo, el Cerebro, la
        Recepción y el banco: todas `success` (Asesor 17, Stock 13,
        Consultar stock 13, Ajustar stock 10, Sincronizar 10, Avisar a
        dentistas 10, Avisar críticos 10, Cerebro 17, Recepción 37, banco 8).
      - Errores sueltos (ninguno de Stock): `Vencer renegociaciones` 14551
        (04:00 UTC) y 14585 (20:00 UTC, `read ECONNRESET`), `Limpieza -
        Purgar memoria n8n_chat_histories` 14552 (04:00 UTC, "socket
        disconnected before secure TLS connection"). Son cortes de la
        conexión n8n → Supabase; la corrida siguiente de cada cron salió
        bien. Si se repiten, abrir un tema (¿reintento en los Postgres de
        los crons?).
      **Sigue: Cerrar (punto 5).** En la documentación del cierre, sumar la
      versión nueva del `Clasificador`.
   7. ✅ (15/10) **Fichas 9, 10 y 13: se quedan como están** (decisión de
      Dueño): que no le llegue ningún mensaje a los dentistas reales mientras
      falten pruebas (la primera es la del paso 46, al prender el cron). Para
      volver atrás: `config/revertir-numeros-dentistas.local.md`.
5. Cerrar:
   - casos nuevos en `pruebas/casos.md` (los de P2 que sirvan como "no romper");
   - en `control-de-stock.md`, marcar ✅ los pasos 42 y 43;
   - en el bloque del paso 41, cerrar el "Pendiente para el paso 42";
   - en `hallazgos-documentacion.md`, el tema 18 queda ✅ en la línea de
     "Generar lista de compras";
   - en `cuestionario-clinica.md`, sacar la "Nota para el técnico" del bloque E;
   - documentar en `nodos/` (Codex);
   - archivar en `Archivo/Stock/planes/`.

## Revisión de Codex (2026-10-13) — incorporada

Dos pasadas de Codex (`gpt-6.1-sol`, `high`, solo lectura). La primera, sin
n8n, encontró 16 hallazgos. La segunda leyó los 4 workflows por `n8n-nativo`
(108.485 tokens), confirmó los 16 y sumó 2 (acá el 17 y el 18). Claude los
incorporó el 13/10. El texto original está en el historial de git (commit
`ec2f060`).

| # | Hallazgo | Qué se hizo | Dónde |
|---|---|---|---|
| 1 | Los avisos quedan marcados aunque no lleguen | `Avisar a dentistas…` devuelve `enviados`. Críticos: si no llegó a nadie, se desmarca y se reintenta. Lista y recordatorio: Telegram a Dueño, sin reintento | Decisiones 2, 6 y 10; A10; D5-D8 |
| 2 | `ya_cargadas` sin filtro de consultorio | `JOIN d` en `ya_cargadas` y `no_encontradas` | Decisión 4; C2; caso 5 |
| 3 | No definido qué cerrar con una excepción suelta | Con solo "no había gasas" o solo "listo", pregunta antes | Prompt v15, pipeline 10 paso 4; casos 18 y 19 |
| 4 | Una compra reciente tapa una compra nueva | Sin pendientes y con cantidad concreta → pipeline 2, antes que `compradas_recientes` | Pipeline 10 paso 3; caso 22 |
| 5 | Resultados parciales o descartados sin respuesta | Excepción inválida → no registra nada (`excepcion_invalida`) y el agente reintenta una vez; `no_encontradas` con texto propio | Decisión 4; C2; C7; G2; pipeline 10 paso 6; caso 3 |
| 6 | El avance de fechas falla con compras diarias | `<= hoy` y `floor(...) + 1` | Decisión 5; F1 |
| 7 | `claude_pruebas` no lee la vista | `GRANT SELECT` en la migración | Cambio 0 |
| 8 | Falta el esquema instalable | Claude suma columnas y vista a `config/esquema-base.sql` | Cambio 0; Próximos pasos |
| 9 | `Avisar críticos` no garantiza 1 ítem | `Resumen` final con `executeOnce` | D8 |
| 10 | Eran 8 workflows, no 7 | Corregido | Encabezado; "Terminó cuando" |
| 11 | Parámetros implícitos | `batchSize`, nombre del trigger, modo de los Code, `waitForSubWorkflow` y `mode` explícitos | "Valores explícitos"; A4; C3; C6; D5; F3; F5; F9 |
| 12 | Cantidades esperadas de la semilla mal | Recalculadas con la fórmula real (2 y 2); eyectores a 20 para tener 2 listas | Preparación |
| 13 | Los casos no reponen lo que necesitan | Bloque "Reinicio entre casos" y casos reordenados | Verificación |
| 14 | Regresión corta | Bloque C entero, B1/B4/B13, banco del Clasificador; casos 24 y 25 con lista pendiente | P2 y P3 |
| 15 | Sin prueba entre dos dentistas | Dentista falso `<D2>` en la semilla; caso 4 con dos confirmaciones en paralelo | Preparación; caso 4 |
| 16 | Faltan fallas y límites | Casos 1 (sin conversación), 5 (otro consultorio), 10 (Chatwoot falla), 11 (fuera de horario), 23 (una sola lista). Lo que no se puede forzar queda dicho | P1 y P2 |
| 17 | Repetir el cron reenvía la lista | `lista_enviada_para` y F2 como `UPDATE … RETURNING` | Decisión 13; Cambio 0; F2; caso 2 |
| 18 | Error de `Avisar críticos` sin espera no llega a nadie | `errorWorkflow` propio, como `Avisar derivación a dentista`; con espera desde el cron | Decisión 11; D; F9; caso 16 |
