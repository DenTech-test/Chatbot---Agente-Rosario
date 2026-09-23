# RETOMAR AQUÍ — control de stock (estado al cierre del 2026-09-23, sesiones 14 a 17)

> ## ⚠️ Cómo retomar — leer esto primero
>
> Cuando Dueño dice *"leé el handoff y sigamos"* (o *"sigamos con lo que
> falta"*), **este handoff es solo el índice**: dice qué falta y **dónde está
> el detalle completo**. Antes de proponer o explicar nada, **abrir el plan y
> leer las secciones indicadas abajo**. Ahí están los pasos exactos, la SQL
> probada, el código de los nodos y las pruebas. No trabajar con el resumen
> de este archivo. Dueño no va a nombrar el plan: lo tiene que encontrar el
> agente desde acá.
>
> **Plan (fuente de verdad):** `today's plan/control-de-stock.md`
>
> | Qué falta | Dónde leerlo en el plan | Archivos extra |
> |---|---|---|
> | **Pregunta por turno terminado** (sesión 15) — Dueño arma en n8n y se prueba | Paso **34c**: buscar `**34c.` (dentro del paso 34). Contexto y porqué: decisión **32**, buscar `### 32.` | Prompts ya escritos: `prompt de agentes/stock/prompt-stock.md` (v6) y `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (v22) |
> | **Guarda de dos crons** (sesión 14) | Sección `### Guarda de los crons de cierre y barrido (sesión 14, 2026-09-22)` | — |
> | **Estado de compra en la planilla** (sesión 16: rojo/naranja/gris). **Reemplaza** a "Planilla lee la vista" de la sesión 14: su query ya lee la vista | Sección `### Diseño — paso 40b (2026-09-23, sesión 16): estado de compra en la planilla`. Porqué: decisión **33**, buscar `### 33.` | Bitácora de la prueba: `today's plan/control-de-stock-proceso.md`, sección `## Decisión 33 / paso 40b` |
> | **Paso 41, lista de compra** (sesión 14) | Sección `### Diseño de nodos — paso 41 (2026-09-22, sesión 14): generar la lista de compras` | — |
> | **Historial de movimientos por mes** (sesión 17): una pestaña por mes en la planilla de stock, con quién movió qué, cuánto y por qué, agrupado por día. Claude ya diseñó y probó la consulta a la base; falta que Dueño arme los nodos en n8n y probarlo | Sección `### Diseño de nodos — paso 39c (2026-09-23, sesión 17): historial de movimientos por mes` (nodos, consulta, pruebas). Porqué: decisión **34**, buscar `### 34.` | Bitácora de la prueba: `today's plan/control-de-stock-proceso.md`, sección `## Decisión 34 / paso 39c` |
> | Después: **paso 42** (enviar la lista y confirmar la compra), todavía sin diseñar | Sección `### Escalón 3 — listas de compra` de la **Etapa 2** (la segunda vez que aparece; la primera es del plan viejo). Ya anotado para el 42: correr `proxima_compra` al confirmar y decidir qué pasa si nadie confirma (al final de la sección del paso 41) | — |
>
> Las tandas (34c, sesión 14, 40b y 39c) no dependen entre sí. Si Dueño no dice
> cuál, preguntarle por cuál arrancar.
>
> **Otros temas (no stock):** *"leé el handoff para el tema de portugués"* →
> `pickup/handoff/archivo/handoff-hasta-2026-09-20.md` (entrada "sesión 2").
> *"leé el handoff para el historial de turnos"* → el plan
> `today's plan/historial-de-turnos.md`.
>
> Las entradas de sesión de más abajo son historial. Solo hace falta
> abrirlas si se pregunta explícitamente por el detalle de una.
>
> **Estado de la base de prueba** (no está en el plan, se usa para probar):
> turnos 97-101 con fecha 2026-09-21, sirven para cierre y barrido hasta el
> 24/09; después hay que re-fecharlos con `UPDATE`. `ritmo_tratamientos`
> tiene una semilla de prueba (20 tratamientos por semana) y
> `proxima_compra` está en NULL.
>
> **Si hay varias conversaciones en paralelo** (pasó el 2026-09-23, sesiones
> 15 a 17): cada una agrega **su propia fila** a la tabla y **su propio
> bloque** abajo, y vuelve a leer el archivo justo antes de editarlo. Nunca
> reescribir el archivo entero ni renumerar decisiones o pasos sin antes
> buscar el número más alto en el plan.

## Nuevo (2026-09-23, sesión 17): historial de movimientos por mes — decisión 34, paso 39c

**Plan:** `today's plan/control-de-stock.md` → decisión **34** (qué y por
qué) y sección `### Diseño de nodos — paso 39c (2026-09-23, sesión 17):
historial de movimientos por mes` (qué arma Dueño en n8n y cómo se prueba).
Bitácora de la investigación: `today's plan/control-de-stock-proceso.md`,
`## Decisión 34 / paso 39c`.

Qué pasó: idea de Dueño. "Último movimiento" solo dice cuándo cambió un
insumo, y él quiere ver quién se equivocó cuando una cuenta no da. Se
descartó un Google Docs por mes y se definió una pestaña por mes en la misma
planilla, agrupada por día. Claude escribió la consulta y la probó con datos
simulados, sin escribir en la base. Nada tocado en n8n. Toca el mismo
sub-workflow que el 40b (`Sincronizar pantalla de stock`), pero en otra
parte, así que se pueden armar en cualquier orden.

## Nuevo (2026-09-23, sesión 16): estado de compra en la planilla — decisión 33, paso 40b

**Plan:** `today's plan/control-de-stock.md` → decisión **33** (qué y por
qué) y sección `### Diseño — paso 40b (2026-09-23, sesión 16): estado de
compra en la planilla` (qué arma Dueño en n8n y Sheets, y cómo se prueba).
Bitácora de la investigación: `today's plan/control-de-stock-proceso.md`,
`## Decisión 33 / paso 40b`.

Qué pasó: idea de Dueño, se discutió y se definió un semáforo sin verde
(rojo "Comprar ya", naranja "Sumar a la próxima compra", gris "Sin datos")
que reemplaza la columna `En alerta`. Claude escribió la SQL y la verificó
en la base. Nada tocado en n8n. Reemplaza el pendiente "Planilla lee la
vista" de la sesión 14.

## Nuevo (2026-09-23, sesión 15): pregunta por cada turno terminado — decisión 32, paso 34c

**Plan:** `today's plan/control-de-stock.md` → decisión **32** (qué y por
qué) y paso **34c**, dentro del paso 34 y después del 34b (qué arma Dueño en
n8n, en qué orden, y las 5 pruebas más la del "sí" a un bloqueo). Prompts ya
escritos: `prompt de agentes/stock/prompt-stock.md` (**v6**) y
`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (**v22**).
Bitácora de la investigación: `today's plan/control-de-stock-proceso.md`,
`## Decisión 32 / paso 34c`.

Qué pasó: idea de Dueño y su socio. 15 min después de que termina un turno
sin marcar, el bot le pregunta al dentista "¿todo en orden con el turno de
las 9:00 (Juan, limpieza)?". Si no contesta, la pregunta siguiente junta
todos los pendientes. El cierre de las 20:00 sigue como repaso. Reemplaza el
"no preguntar después de cada turno" de la decisión 29. SQL probada en la
base y prompts escritos. Nada tocado en n8n.

## Nuevo (2026-09-22, sesión 14): consumo por tratamiento y lista de compra — decisión 31, pasos 40 y 41

**Plan:** `today's plan/control-de-stock.md` → decisión **31** (qué y por
qué), secciones `### Diseño — paso 40 (2026-09-22, sesión 14)` (vistas, ya
aplicadas), `### Diseño de nodos — paso 41 (2026-09-22, sesión 14)` (qué
arma Dueño y cómo se prueba) y `### Guarda de los crons de cierre y barrido
(sesión 14, 2026-09-22)`. El corte actualizado está en **Procedimiento de
corte** (dentro de la decisión 28). Tanda para los dentistas:
`today's plan/plan maestro de mejora/3-info-necesaria-del-dueno.md`, sección
3 ("Segunda vuelta"), preguntas 6 y 7 y aviso final. Bitácora de la
investigación: `today's plan/control-de-stock-proceso.md`, `### Diseño de
nodos — paso 40 (2026-09-22, sesión 14)`, que incluye el diseño descartado y
por qué.

Qué pasó: se planificó con Dueño. El consumo futuro se predice **por
tratamiento** (idea de Dueño), con el estimado de los dentistas como piso el
primer mes, el corte justo después de una compra, las pérdidas fuera del
promedio y la compra con `proxima_compra` + `dias_entre_compras` en lugar de
`dia_compras`. Dueño manda la tanda **esta semana**. Al arrancar se encontró
que este handoff seguía diciendo "38/39 sin probar" aunque el plan ya tenía
las pruebas de la sesión 13 cerradas (la sesión 13 no llegó a actualizarlo).
Se corrigió.

**Ya hecho por Claude (base, verificado):**
- Migración `stock_prediccion_por_tratamiento`: columnas nuevas en
  `consultorios` (`fecha_inicio_stock`, `proxima_compra`,
  `dias_entre_compras`; `dia_compras` eliminada), tabla `ritmo_tratamientos`
  (con semilla de prueba), CHECK de `listas_compra.motivo` →
  `'programada','critico'`, y las vistas `ritmo_tratamientos_esperado` y
  `consumo_diario_insumos`. Verificadas contra la cuenta a mano en las tres
  situaciones (estimado, agenda, histórico).
- SQL del paso 41 escrita y verificada (dos corridas, vence la lista vieja
  sin chocar con el índice único). Base restaurada.
- Turnos 97-101 re-fechados a **2026-09-21**: sirven para pruebas de cierre y
  barrido hasta el 24/09 inclusive.
- Tanda para los dentistas actualizada (preguntas 6 y 7 + aviso final).
  **Dueño la manda esta semana.**

Lo que quedó para Dueño está en la tabla de arriba: guarda de los dos crons
y paso 41. El pendiente "planilla lee la vista" de esta sesión lo reemplazó
el paso 40b (sesión 16). Paso 27 (documentación) sigue postergado.

### Qué se armó hoy (sesión 12) — 3 bugs reales encontrados y corregidos

Sub-workflow nuevo `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`,
inactivo) + cron `Actualizar planilla de stock` (`Dr5qi021lbslILWt`, inactivo
hasta el paso 46) + enganche en los 3 workflows que ya escriben
`movimientos_stock` (`Ajustar stock`, `Registrar cierre de día`, `Registrar
recuento`). Detalle completo, con el porqué de cada fix, en
`control-de-stock.md` → sección "Diseño de nodos — pasos 38 y 39" y su
`-proceso.md`.

1. **El trigger del sub-workflow no podía tener cero inputs** (n8n lo exige:
   "At least 1 field is required"). Se resolvió agregando `consultorio_id`
   como el único input, sacando el `1` hardcodeado que tenía la query —
   mejora de paso, no solo un parche.
2. **El enganche no podía ir en rama paralela** (diseño original
   equivocado): el nodo `toolWorkflow` que llama a estos 3 sub-workflows
   documenta que devuelve al agente lo que haya en el **último nodo**
   ejecutado — con dos ramas terminales no hay garantía de cuál gana. Se
   corrigió a cadena lineal: `<nodo Postgres real>` → `Call 'Sincronizar
   pantalla de stock'` (On Error → Continue) → `<nodo de respuesta real>`,
   con las referencias `$json`/`$input` de los nodos de respuesta reescritas
   a `$('nombre del nodo')` para no depender del nodo inmediato anterior.
3. **En `Registrar recuento`, el nodo Postgres se había renombrado** a
   `Query` sin actualizar la referencia `$('Execute a SQL query')` en
   `Armar respuesta` — corregido a `$('Query')`.

También: Dueño tocó sin querer "Insertar tabla" en Google Sheets (le puso
tipo "selección" a dos columnas y dejó una fila sin nombre en un sync) —
resuelto con "Convertir en rango" y volviendo a sincronizar. Confirmado
arreglado.

### Fragilidad anotada, sin resolver — no bloquea el cierre de esta etapa

`Buscar insumo` (en `Ajustar stock`) y `Consultar stock` matchean por
`ILIKE '%texto%'`, sensible a plural/singular exacto — "anestesias" no
matchea "Anestesia (carpule)". Funciona la mayoría de las veces porque el
modelo suele normalizar al buscar, pero no siempre (variabilidad del
modelo, no del código). Mejora futura posible: `similarity()`/trigramas en
vez de `ILIKE` puro. Dueño no dijo si le interesa priorizarlo — no está en
ningún plan todavía, solo anotado acá.

## (Histórico) Diseño y prueba del paso 38/39 (sesiones 12-13)

**Sesión 12 (diseño y construcción)**: sub-workflow `Sincronizar planilla de
stock`, cron `Actualizar planilla stock` (ambos inactivos) y el enganche en
los 3 workflows que escriben `movimientos_stock`, con 3 bugs reales
encontrados y corregidos (trigger sin inputs, enganche en rama paralela en
vez de serie, referencia a nodo renombrado en `Registrar recuento`). Detalle
completo en `control-de-stock.md` → "Diseño de nodos — pasos 38 y 39" y su
`-proceso.md`.

**Sesión 13 (pruebas) — ✅ CERRADO end-to-end**: se probaron los 3 caminos que
escriben `movimientos_stock` (WhatsApp con Dentista A retomado, `Registrar
recuento`, y el fix de zona horaria de "Último movimiento") y se encontraron
2 bugs reales más: (a) un sub-workflow publicado en n8n pero no re-publicado
tras el último cambio, que n8n sigue sirviendo en su versión vieja hasta
publicar; (b) `created_at` formateado en UTC en vez de hora {{CIUDAD}} en la
query de la planilla. Ambos corregidos y reprobados. Base de prueba
restaurada. Detalle completo, con números de ejecución, en
`control-de-stock.md` → "Pruebas del paso 38/39 (sesión 13)".

**Pendiente que sigue igual**: paso 27 (documentación, postergado), paso 39b
(eventos de calendario, espera el corte del paso 46), el filtro real de
`Dentistas a revisar` en `Enviar cierre de día` (antes del paso 46),
re-fechar los turnos 97-101, y la tanda única a los dentistas (Dueño todavía
no la mandó).

## (Histórico) Próximo paso anterior: paso 37 (pausa de uso real)

Pasos 32 a 36 **todos cerrados y probados end-to-end** (sesiones 8 a 11,
2026-09-22, ver esas entradas más abajo). El escalón 2 completo (descuento
automático) está terminado: cierre de día, barrido de sin confirmar y
recuento periódico, los tres construidos y probados contra la semilla de
prueba. **Paso 37 es la única pausa real de la cascada** (dejarlo correr unos
días con uso real antes de seguir) — pero depende del corte a datos reales
(Fase B, pasos 44-46), que sigue esperando la tanda única a los dentistas. Si
Dueño prefiere seguir construyendo mientras tanto, el siguiente sin depender
del corte es el **paso 38** (planilla espejo de Google Sheets, escalón 3).

**Tres cosas a tener en cuenta antes de seguir**:
- El cron `Enviar cierre de día` (`1nqFcnLYryrgBMPw`) **está desactivado a
  propósito** desde la sesión 8. Estaba activo por error desde el 09-20 y le
  mandó WhatsApp reales a Dentista A dos noches con datos de prueba. **Sesión 14**:
  el SQL corregido de `Dentistas a revisar` (con `hora_cierre_dia IS NOT
  NULL`) está listo en `control-de-stock.md`, para este cron y para
  `Barrido`, pero **falta que Dueño lo pegue**. Una vez aplicado, disparados
  a mano no hacen nada hasta el corte. Para probarlos hay que cargar
  `hora_cierre_dia` durante la prueba.
- Los turnos 97 a 101 quedaron con fecha **2026-09-21** (sesión 14): siguen
  dentro de la ventana de "últimos 3 días" hasta el 24/09. Después hay que
  re-fecharlos con `UPDATE` antes de otra prueba que los use.
- **`turnos` tiene un trigger desde el 2026-09-21** (plan
  `today's plan/historial-de-turnos.md`): cada creación, cambio de estado o
  reprogramación queda en `turnos_eventos`, con quién lo hizo según
  `turnos.modificado_por`. Funciona y no rompió nada (46 eventos de las pruebas
  de los pasos 34b-36). Pendiente:
  1. **Completar `modificado_por`** (`paciente` / `dentista` / `sistema`) en
     los workflows que escriben `turnos`. **Hoy no lo hace ninguno**, tampoco
     `Registrar cierre de día`. Conviene antes del primer turno real: sin eso
     no se distingue "vino" de "se asumió que vino", ni quién canceló.
  2. Ver un agendar/reprogramar/cancelar del lado paciente con el trigger
     activo (bajo riesgo, misma credencial Postgres).
  3. **En el corte (paso 45)**: `DELETE FROM turnos_eventos;` junto con la purga
     de `movimientos_stock` — son todos eventos de prueba.
  Cualquier workflow nuevo que escriba en `turnos` (y el panel central, a
  futuro) tiene que completar `modificado_por`.

## El camino a producción son dos fases, NO dos sistemas

Los workflows que se construyen ahora (paso 32 en adelante) **son los de
producción**: misma instancia de n8n, mismas tablas. No se rehace nada después.
Lo único "de prueba" son los **datos** y que los **crons están apagados**.

- **Fase A — construir sobre datos de prueba (ahora, pasos 32 a 43).** Datos de
  prueba: los 8 insumos de la semilla (ids 1-8), `[PRUEBA] Adhesivo (usos)`
  (id 9, grupo 2), `[PRUEBA] Silano (hay/falta)` (id 10, grupo 3), una receta
  del adhesivo y 5 turnos de prueba (ids 97 a 101, fecha 2026-09-19, dentista
  9). Los crons no le escriben a nadie porque `consultorios.hora_cierre_dia`
  está en `NULL`. Se prueba disparando los flujos a mano.
- **Fase B — corte a datos reales (cuando los dentistas contesten, pasos 45 y
  46).** Es un cambio de datos, no de flujos: purgar `movimientos_stock` y
  `listas_compra` de prueba, `UPDATE` de los insumos originales con lo real,
  altas de los demás, baja lógica de los `[PRUEBA]`, recetas reales, cargar
  `hora_cierre_dia` / `dia_compras` / `frecuencia_recuento` /
  `dias_colchon_compra`, y **recién ahí prender los crons**.
- **Fase C — pausa de uso real (paso 37).** Dejarlo correr unos días con datos
  reales antes de seguir con lo que falte de listas de compra.

**Igual hay que consultar a los dentistas** (Dueño): es lo que habilita la
Fase B. El mensaje está escrito y listo en
`today's plan/plan maestro de mejora/3-info-necesaria-del-dueno.md`, secciones 3
("Segunda vuelta") y 5 ("Tanda única"). **Dueño todavía no lo mandó.**

## Ya hecho (todo verificado en la base)

Lista real cruzada (48 insumos) · decisiones 26 (tres grupos: contable / en
usos / hay-falta), 27 (chequeo puntual del cierre de día), 28 (construir sobre
prueba y cortar al final) · migración del paso 31 aplicada · paso 44 hecho ·
mensaje único para los dentistas escrito · plan y memoria actualizados.

## Dónde leer en `today's plan/control-de-stock.md` (Etapa 2, desde la línea 758)

Leer **solo** esto, no el archivo entero (los números de línea quedaron viejos
con las decisiones 29 y 30 — buscar por título): decisiones 19, 25, 26, 27, 28
y las nuevas **29** (confirmar un turno apenas termina) y **30** (eventos de
calendario); pasos 32 a 36 —**el 34 incluye ahora el 34b**— y la sección
"Preparación y corte". **No hace falta** la sección "Lista real de los
dentistas" salvo que se necesite un dato de la lista.

## Paso 32 ✅ CERRADO (2026-09-20, sesión 4) — los dos sub-workflows armados y probados

`Consultar turnos pendientes de cierre` (`JJPA73cGR1wTesUs`) y `Registrar cierre
de día` (`fsXcGxrDrZO6IbQS`), ambos inactivos, probados end-to-end. Detalle
completo en `control-de-stock.md`, paso 32. La base quedó limpia: turnos 97 a
101 en `confirmado`, stock original (335, 200, 300, 250, 80, 150, 30, 1000, 4,
1) y 3 movimientos. **Regla de tipos nueva:** en todo `SELECT` de un nodo
Postgres, ids `::int` y cantidades `::float8` (el driver devuelve bigint y
numeric como texto). *(Ya cerrado, ver el bloque "Paso 33" más abajo; la guarda pasó a ser el
workflow inactivo, no `hora_cierre_dia`. Lo que decía acá:)* **paso 33**, el cron de cierre de día (manda a
cada dentista la lista de sus turnos pendientes; el que no tuvo turnos no
recibe nada; la guarda es `hora_cierre_dia IS NOT NULL`), y el paso 34, el
prompt de Stock v2, que traduce "faltó José" a `turno_id` y llama a los dos
sub-workflows. Sigue pendiente la documentación de nodos (paso 27). Los turnos
97 a 101 hay que re-fecharlos con `UPDATE` pasado el 22/09.

## Paso 33 ✅ CERRADO (2026-09-20, sesión 4) — `Enviar cierre de día` armado y probado

Workflow `1nqFcnLYryrgBMPw`, **inactivo** (la guarda hasta el paso 46), sin pin.
Probado: envío real a Dentista A (fila en `mensajes_historial`), dentista sin
pendientes (no recibe nada), sin `conversation_id` (Telegram, ejec. 8719) y envío
fallido (404 → salida de error → Telegram, sin fila en el historial, ejec. 8723).
Detalle y aprendizajes en `control-de-stock.md`, paso 33. **Credencial de envío:
Agent Bot**, no chatwoot admin. **Siguiente: paso 34**, el prompt de Stock v2:
interpretar la respuesta del dentista ("vinieron todos" / "faltó José"), traducir
el nombre a `turno_id` con "Consultar turnos pendientes de cierre" y llamar a
"Registrar cierre de día". **Al arrancar el 34, verificar primero** que la
respuesta del dentista llegue al agente de Stock (ruteo del Cerebro,
`If ¿deriva a stock?`): el mensaje de cierre queda en el historial pero nada
garantiza aún que la contestación se derive. Sigue pendiente la documentación de
nodos (paso 27) y apagar "Append n8n Attribution" en los dos Telegram del flujo.

## Historial de turnos (2026-09-21, sesión 7) — migración APLICADA y probada en la base

> **Actualización al cierre de la sesión 7**: Dueño dio el OK. Migración
> aplicada (`turnos_historial_de_eventos` + `turnos_historial_restaurar_execute_funcion`),
> probada 4/4 sobre el turno 97 y el turno restaurado idéntico. `turnos_eventos`
> arranca vacía. **Revisado el 09-22**: las pruebas de los pasos 34b-36 ya
> dejaron 46 eventos, así que n8n escribe bien con el trigger. **Pendientes que
> siguen**: (a) completar `modificado_por` en n8n — **ningún workflow lo hace
> todavía**, tampoco `Registrar cierre de día` (el 34b se cerró sin eso); (b) ver
> un agendar/cancelar del lado paciente con el trigger activo (bajo riesgo);
> (c) en el corte, `DELETE FROM turnos_eventos` (son todos de prueba). Lo de
> abajo es el texto original de la entrada.

Plan nuevo, aparte del de stock: `today's plan/historial-de-turnos.md` (+
`-proceso.md`). Hoy `turnos` no guarda historia: reagendar pisa la fila (0
turnos en `reagendado`, 7 confirmados modificados) y no se sabe quién canceló.
Se agrega `turnos_eventos` + columna `turnos.modificado_por`, registrados por un
trigger `BEFORE` sobre `turnos` que nunca puede romper un turno. Va **ahora**
porque todos los turnos son de prueba. Las estadísticas en sí quedan para el
panel central (`futuras mejoras/panel-central.md`, visión nueva de Dueño).

**Pendiente**: (1) Dueño da el OK y Claude aplica la migración (toca la tabla
que el bot real escribe a diario; rollback en el plan); (2) prueba sobre el
turno 97 y por WhatsApp; (3) Dueño completa `modificado_por` en los workflows
que escriben `turnos` — el de `Registrar cierre de día` entra en el paso 34b —,
idealmente antes del primer turno real.

## Pasos nuevos 34b y 39b (2026-09-20, sesión 6) — planificados, nada construido

Salieron de dos preguntas de Dueño en conversación. **Sesión de planificación
pura**: solo se editaron `control-de-stock.md` y su `-proceso.md`.

- **Decisión 29 → paso 34b: el dentista puede confirmar un turno apenas
  termina**, no solo a la noche. ⚠️ **Se ejecuta DENTRO del paso 34, antes de
  que Dueño suba nada a n8n** — toca las mismas tres cosas que el 34 ya lo
  obliga a tocar (query de `Traer agenda del dentista`, campo
  `cierre_pendiente`, los dos prompts), así que es un solo viaje a n8n. Tres
  cambios: (a) `cierre_pendiente` deja de exigir el mensaje de cierre en las
  últimas 72 h y pasa a significar "hay turnos terminados sin marcar"; (b)
  `Registrar cierre de día` acepta `turno_ids[]` opcional para acotar el
  universo y no marcar `atendido` al resto; (c) los prompts pasan a v3
  (Stock) y v21 (Asesor). **Los prompts no se escribieron todavía** — se
  escriben al ejecutar el 34, para no dejar dos versiones sin aplicar.
- **Decisión 30 → paso 39b: eventos en el calendario del consultorio** para
  los días de compra y de recuento. Compras: evento recurrente de día
  completo, creado **una sola vez** (inmune a que la credencial de Google
  caduque cada 7 días). Recuento: evento puntual creado como cola del flujo
  del paso 36, con fecha `último + frecuencia_recuento`. Va después de la
  planilla y se activa con el corte (paso 46).
- **Verificado en el repo, importa para el 39b**: ni `Consultar
  disponibilidad` ni `Revalidar slot libre` leen Google Calendar (son 100%
  Postgres), así que un evento manual **no** bloquea horarios ni se confunde
  con un turno. El `google_calendar_id` vive en `clientes`, no en
  `consultorios`, y Dentista A y Dentista B comparten el mismo valor → hace falta
  `DISTINCT`. Las escrituras van por `HTTP Request` con la credencial
  `Google Calendar - Clínica rosario` (`PlZ11gRe5Yc83HUJ`); el nodo nativo
  tira 400.

**Siguiente sigue siendo el paso 34** (con el 34b plegado adentro).

## Paso 34 ✅ CERRADO (2026-09-21) — subido a n8n y probado (4 casos); SIGUE el 34b

**Estado real, que reemplaza a lo que dice el bloque "Pasos nuevos 34b y 39b" de
arriba**: el 34 (prompts Stock v2 y Asesor v20 + las 2 tools nuevas + la variable
`cierre_pendiente`) **ya está en n8n y probado por WhatsApp**: "vinieron todos",
"faltó Dueño" (nombre repetido → pregunta cuál → "los 3"), "usé 2 anestesias en
la extracción" (ajuste que reemplaza la receta) y "faltó santiago" (no existe →
no registra). Base restaurada: turnos 97-101 en `confirmado`, stock original,
0 movimientos. El 34b **no** se pudo plegar adentro como se planeó: se hace como
**segunda pasada** sobre las mismas tres piezas (query de `Traer agenda del
dentista`, `Registrar cierre de día` con `turno_ids[]`, prompts Stock v3 y
Asesor v21). Detalle y aprendizaje del `$fromAI` con listas vacías en
`control-de-stock.md`, paso 34.

**34b — ✅ CERRADO (2026-09-22, sesión 8): publicado y probado 5/5 por WhatsApp.**
Detalle completo, con hallazgos y fix de un bug real, en la entrada "sesión 8"
más abajo y en `control-de-stock.md` → paso 34b → "Resultado real de las 5
pruebas". Antes de publicar se encontró y corrigió un paréntesis sin cerrar en
`Registrar cierre` y una descripción vieja de tool en Stock. Orden de
publicación real: `Consultar` → `Registrar` → `Asesor` → `Stock` (el orden
Asesor-antes-que-Stock invierte lo recomendado en el plan; no tuvo consecuencia
porque no hubo tráfico real en esa ventana). Lo de abajo es el
texto anterior de esta entrada:
**34b (2026-09-21): prompts y SQL escritos y probados en la base, falta que
Dueño los aplique en n8n.** Prompts `Stock` v3 y `Asesor` v21 en sus archivos;
los 5 cambios de n8n, con el SQL exacto y las pruebas, están en
`control-de-stock.md` → paso 34b → "implementación". Hueco que se resolvió: el
agente no sabía si el dentista contestaba al cierre de las 20:00 o avisaba algo
suelto → campo nuevo `esperando_cierre` (bot mandó "ya cerró el día" en las
últimas 14 h), devuelto por "Consultar turnos pendientes de cierre". `Call
'Stock'` no cambia. `historial-de-turnos.md` (`modificado_por`) **no** se
incluyó: su migración sigue sin aplicar. Dueño dijo que todavía no puede hablar
con los dentistas → se sigue con la Fase A sobre datos de prueba. Sigue
pendiente la documentación de nodos (paso 27) y apagar "Append n8n Attribution"
en los dos Telegram del cron.

### (Registro original de la sesión 5, antes de subir nada a n8n)

## Paso 34 🟡 (2026-09-20, sesión 5) — prompts escritos, falta subirlos a n8n y probar

**El "verificar primero" del paso 33 resultó ser un hueco real**: la respuesta del
dentista al cierre entra por "Asesor dentista", que no ve el mensaje de cierre
(otra tabla) y no derivaba "vinieron todos" / "faltó José". Se resolvió con una
variable `cierre_pendiente` (datos, no tabla de sesión). Escrito: `prompt-stock.md`
v2 (pipeline 3 "Cierre de día", reglas 6 a 8) y `prompt-asesor-dentista.md` v20
(pipeline 7 con segundo disparador). **Nada tocado en n8n.** Lo que hace Dueño,
en este orden:
1. Asesor (`ATCmt3cnHKezcwZw`): ampliar la query de `Traer agenda del dentista`
   (`queryReplacement` pasa a `[dentista_id, conversationId]`), agregar el campo
   `cierre_pendiente` (boolean) en `Edit Fields`, y pegar el prompt v20.
2. Stock (`p3z8kXAtFMURi26C`): colgar las dos tools nuevas del `AI Agent` (tabla en
   el encabezado de `prompt-stock.md`) y pegar el prompt v2.
3. Probar por WhatsApp con Dentista A (dentista 9, turnos 97-101 en `confirmado`): los
   4 casos del paso 32 más "vinieron todos". **Después de cada prueba real, dejar
   la base como estaba** (turnos 97-101 en `confirmado`, stock original, sin
   movimientos de prueba nuevos). Riesgo a mirar: arrays de `ausentes`/`ajustes`
   como texto (ver plan, paso 34).

## (Histórico) Próximo paso que había — paso 32, modo profesor

Armar los dos sub-workflows de soporte, con envelope explícito
(`alwaysOutputData` + Code node con item explícito). Empezar por **"Consultar
turnos pendientes de cierre"**. Convenciones que hay que respetar (ya rompieron
cosas antes): explicar cada nodo para que Dueño lo arme en la UI de n8n y no
darle JSON para pegar; agrupar nodos ya definidos en la misma respuesta;
guarda `if (!$json.campo)` antes de parsear fechas; en cadenas de aviso o
historial, `On Error → Continue`; las tablas nuevas necesitan `GRANT USAGE,
SELECT ON SEQUENCE ... TO n8n_app`.

**Reglas de esta etapa a respetar en el diseño**:

- **Ventana de cierre**: solo turnos de los últimos 3 días (`fecha >= hoy - 3`)
  en el paso 32 y en el barrido del paso 35. Hoy hay 18 turnos viejos en
  `confirmado` que, sin ese límite, se listarían en el primer cierre.
- **Detalle a resolver al arrancar**: el cierre corre a la noche del mismo día,
  así que los turnos **de hoy** ya ocurridos deberían contar. Definir si el
  filtro incluye `fecha = hoy` (con `hora_fin` pasada) o solo días anteriores.
- **Todos los turnos de la base son de prueba** (lo dijo Dueño): se puede
  modificar o romper lo que haga falta al probar. Ver memoria
  `project_turnos_son_de_prueba`. Esto cambia cuando entre el primer turno real.
- Los turnos 97 a 101 tienen fecha fija (2026-09-19): pasados 3 días, hay que
  **re-fecharlos con `UPDATE`** para que sigan dentro de la ventana.

## Herramientas

- Supabase: usar el conector de claude.ai con `project_id`
  `<SUPABASE_PROJECT_REF>` (funcionó; el servidor `supabase` propio da
  `CONNECT_TIMEOUT`). n8n: PROD, `<N8N_HOST>`, MCP de solo
  lectura (no se puede escribir el flujo, Dueño lo arma).
- El plan de portugués está aparte; el orden acordado es: stock primero, pero
  como stock queda esperando a los dentistas en la Fase B, portugués se puede
  arrancar en paralelo en otra conversación.

---

# Handoff — 2026-09-22 (sesión 8 — stock: paso 34b cerrado y probado 5/5; un bug real encontrado y corregido; cron desactivado)

## Contexto

Dueño pidió retomar stock leyendo el handoff. El handoff decía que el 34b
estaba "aplicado, publicado por Dueño y probado en otra conversación" — al
revisar `n8n_executions` no había ningún registro de esas 5 pruebas. Dueño
mandó capturas de WhatsApp para contrastar: al cruzar sus horarios contra los
timestamps de las ejecuciones, las 4 capturas resultaron ser del paso 34
original (3 del 09-20, 1 del 09-21 antes de publicar el 34b), no las 5 nuevas.
Se corrieron las 5 en esta sesión.

## Hecho

- **Encontrado y apagado por Dueño**: el cron `Enviar cierre de día`
  (`1nqFcnLYryrgBMPw`) estaba **activo** desde el 09-20 (debía seguir inactivo
  hasta el paso 46) y le mandó un WhatsApp real a Dentista A dos noches seguidas
  (09-20 y 09-21, 20:00 {{CIUDAD}}) con la lista de los turnos de prueba. Causa:
  el nodo `Dentistas a revisar` nunca filtró por `hora_cierre_dia IS NOT NULL`
  como dice la documentación — filtra por "el consultorio tiene insumos
  activos", que es `true` desde que existen insumos de prueba. **Pendiente**:
  corregir ese filtro antes de reactivar el cron en el paso 46.
- **Bug real encontrado y corregido**: el Code node `Armar respuesta` de
  `Consultar turnos pendientes de cierre` (`JJPA73cGR1wTesUs`) devolvía
  `esperando_cierre: false` siempre a nivel raíz (el campo que lee la tool),
  aunque cada turno de `pendientes` trajera el valor correcto. Nunca se había
  ejercitado el caso "debería dar `true`" hasta la prueba 3. Causa exacta no
  determinada con las herramientas de solo lectura disponibles. Fix aplicado
  y publicado por Dueño: leer `esperando_cierre` desde `pendientes[0]` (ya
  construido) en vez de un `filas[0]` indexado aparte. Detalle completo de la
  investigación en `control-de-stock-proceso.md`, sección "Pruebas del paso
  34b".
- **Las 5 pruebas del 34b, todas ✅** (detalle y números de ejecución en
  `control-de-stock.md`, paso 34b): suelto con un turno puntual, suelto con
  ausente y nombre repetido, modo cierre (contestando el mensaje real de las
  20:00 — la que expuso el bug), "vinieron todos", y turno futuro (se creó y
  borró un turno de prueba, id 102, para el 23/09).
- Base de prueba restaurada al estado original (turnos 97-101 `confirmado`,
  stock original, 3 movimientos viejos, mensaje de cierre del 09-21 con su
  `created_at` original).
- `control-de-stock.md` y `control-de-stock-proceso.md` actualizados con el
  resultado real y la investigación.

## Pendiente

1. **Paso 35** (barrido diario de turnos sin confirmar) — siguiente paso, ver
   bloque "RETOMAR AQUÍ" arriba.
2. Corregir el filtro real de `Dentistas a revisar` en `Enviar cierre de día`
   para que coincida con `hora_cierre_dia IS NOT NULL`, antes del paso 46.
3. Re-fechar los turnos 97-101 (quedaron fuera de la ventana de 3 días a
   partir del 22/09).
4. Paso 27 (documentación de nodo/index/node-list): sigue postergado.
5. La tanda única para los dentistas: Dueño todavía no la mandó (bloquea la
   Fase B).

## Decisiones abiertas

Ninguna nueva esta sesión — fue debugging y prueba, no diseño.

---

# Handoff — 2026-09-22 (sesión 9 — stock: paso 35 diseñado, construido y probado)

## Contexto

Continuación directa de la sesión 8 (34b cerrado), misma conversación. Paso 35
= barrido diario de turnos sin confirmar (decisión 8).

## Hecho

- **Hallazgo clave al diseñar**: no hacía falta SQL nuevo. `Registrar cierre de
  día` ya soportaba el camino `confirmado: false` desde el paso 32 (probado
  entonces). El paso 35 quedó reducido a un cron nuevo que lo llama solo.
- **Workflow nuevo `Barrido de turnos sin confirmar`** (`E4G8z2LvH7jl2XnI`,
  inactivo): `Schedule Trigger` (06:00 {{CIUDAD}}) → `Dentistas a revisar`
  (Postgres, dentistas con insumos activos) → `Loop Over Items` → `Call
  'Registrar cierre de día'` (`confirmado: false`, resto vacío, `Continue On
  Fail`). Horario y "sin mensaje al dentista" decididos sin preguntar — el
  porqué está en `control-de-stock.md` y `-proceso.md`.
- **Bug encontrado al validar**: `ausentes`/`ajustes`/`turno_ids` quedaron
  como texto literal `[]` en vez de la expresión `={{ [] }}` — rompía
  `jsonb_array_length` en el SQL. Corregido por Dueño antes de probar.
- **Probado disparándolo a mano**: turnos 97-101 (re-fechados dentro de la
  ventana de 3 días) → los 5 `atendido`, 25 movimientos `confirmado: false`
  con la nota "Descuento sin confirmar (barrido)". Dentista B (dentista 10,
  sin turnos en la ventana) sin cambios. Base restaurada después.
- `control-de-stock.md` actualizado, paso 35 marcado ✅ CERRADO.

## Pendiente

1. **Paso 36** (cron de recuento) — siguiente paso, ver "RETOMAR AQUÍ" arriba.
2. Corregir el filtro real de `Dentistas a revisar` en `Enviar cierre de día`
   antes del paso 46 (arrastrado de la sesión 8).
3. Paso 27 (documentación de nodo/index/node-list): sigue postergado.
4. La tanda única para los dentistas: Dueño todavía no la mandó.

---

# Handoff — 2026-09-22 (sesiones 10-11 — stock: paso 36 (recuento periódico) diseñado, construido y probado 4/4; escalón 2 completo)

## Contexto

Continuación directa de las sesiones 8-9, misma conversación. Paso 36 = cron
de recuento periódico (decisión 21), la última pieza del escalón 2.

## Hecho

- **Hueco de diseño resuelto**: la decisión 26 pedía que los grupos 2 y 3
  contesten el recuento con un estado (lleno/mitad/casi vacío/vacío) pero
  nunca decía a qué número de `stock_actual` corresponde cada uno. Se resolvió
  reutilizando `insumos.consumo_por_compra` como referencia: lleno=100%,
  mitad=50%, casi_vacio=20%, vacio=0%. Confirmado contra los 10 insumos
  reales qué columna distingue cada grupo sin agregar ninguna nueva
  (`unidad_consumo='uso'` → grupo 2; `consumo_diario_estimado IS NULL` →
  grupo 3).
- **Sub-workflow nuevo `Registrar recuento`** (`dMjF0o2XoLA8Ykgn`): una sola
  SQL atómica, recibe `{dentista_id, conteos[]}`, cada `conteo` es
  `{insumo_id, valor}` (número o estado como texto), `confirmado: true`
  siempre. Construido, 1 error real corregido al validar (typo mínimo, ver
  detalle en el plan).
- **Cron nuevo `Enviar recuento`** (`edqoK2zhxq12Gl84`, inactivo hasta el
  corte): mismo esqueleto que `Enviar cierre de día`. Se manda a **los dos**
  dentistas del consultorio (el stock es del consultorio, no de uno). 4 bugs
  reales encontrados y corregidos al construirlo (nodos sobrantes de copiar
  el otro workflow, una expresión sin `$`, textos de alerta desactualizados)
  — ninguno lo agarró el validador de n8n, se encontraron leyendo el workflow
  nodo por nodo. Detalle completo en `control-de-stock.md`.
- **Hueco de ruteo del Asesor, revisado y descartado**: a diferencia del
  cierre de día, una respuesta de recuento siempre nombra insumos por texto,
  así que ya matchea el pipeline 7 existente sin tocar nada.
- **Pipeline nuevo en `prompt-stock.md`**, v4 → **v5 tras la primera prueba
  real**: v4 chocaba con el pipeline 2 (Ajustar stock), que todavía tenía "un
  recuento dio distinto" entre sus propios disparadores — las dos primeras
  pruebas se fueron por ahí (con confirmación, `tipo: ajuste`) en vez del
  pipeline nuevo. v5 corrigió la distinción ("hay motivo → pipeline 2, no hay
  motivo → pipeline 4") y sumó 4 ejemplos.
- **Probado 4/4 ✅** tras v5 + activar `Registrar recuento` (había quedado
  inactivo, causó un error de prueba, resuelto): números varios insumos,
  estado un solo insumo, insumo inexistente, estado ambiguo. Todos con los
  valores exactos esperados. Base restaurada después de cada uno.
- **Escalón 2 (descuento automático) queda completo**: cierre de día (34,
  34b), barrido de sin confirmar (35) y recuento periódico (36), los tres
  construidos y probados contra la semilla de prueba.

## Pendiente

1. **Paso 37** (pausa de uso real) espera el corte a datos reales — no se
   puede avanzar sin las respuestas de los dentistas.
2. Si se sigue construyendo mientras tanto: **paso 38** (planilla espejo,
   escalón 3) no depende del corte.
3. Corregir el filtro real de `Dentistas a revisar` en `Enviar cierre de día`
   antes del paso 46 (arrastrado de la sesión 8).
4. Paso 27 (documentación de nodo/index/node-list): sigue postergado — ahora
   con 3 workflows nuevos más (`Barrido de turnos sin confirmar`, `Registrar
   recuento`, `Enviar recuento`).
5. La tanda única para los dentistas: Dueño todavía no la mandó.

---

> Entradas de sesiones anteriores archivadas — no se leen por defecto:
> - 2026-07-26 al 2026-09-16 → `pickup/handoff/archivo/handoff-hasta-2026-09-19.md`
> - 2026-09-20 (sesiones 2 y 3, y la de planificación pura de Etapa 2) →
>   `pickup/handoff/archivo/handoff-hasta-2026-09-20.md`
