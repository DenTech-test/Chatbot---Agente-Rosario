# RETOMAR AQUÍ — control de stock (estado al cierre del 2026-09-22)

> **Atajos**: *"leé el handoff y sigamos con stock"* → este bloque.
> *"leé el handoff para el tema de portugués"* → la entrada "sesión 2" más
> abajo. *"leé el handoff para el historial de turnos"* → el plan
> `today's plan/historial-de-turnos.md` (los pendientes están resumidos acá
> abajo, en "Tres cosas a tener en cuenta").
> Para retomar stock **no hace falta leer nada más allá de este bloque**:
> todo lo de las sesiones 8 a 11 (34b, 35 y 36, todos cerrados y probados el
> 2026-09-22) ya quedó reflejado acá arriba y en `control-de-stock.md`. Las
> entradas de sesión de abajo son historial, solo hace falta abrirlas si se
> pregunta explícitamente el detalle de una de ellas.

## Próximo paso: paso 37 (pausa de uso real) o paso 38 (planilla espejo)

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
  propósito** desde la sesión 8 — estaba activo por error desde el 09-20 y le
  mandó WhatsApp reales a Dentista A dos noches con datos de prueba. Antes de
  reactivarlo (paso 46) hay que corregir el nodo `Dentistas a revisar`: filtra
  por "el consultorio tiene insumos activos" en vez de por
  `hora_cierre_dia IS NOT NULL` como dice la documentación.
- Los turnos 97 a 101 siguen con fecha 2026-09-19: a partir del 23/09 quedan
  fuera de la ventana de "últimos 3 días" (`fecha >= hoy - 3`) — re-fecharlos
  con `UPDATE` antes de la próxima prueba manual que los necesite (cierre de
  día, barrido o cualquier cosa que dependa de esos 5 turnos de prueba).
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

# Handoff — 2026-09-20 (sesión 3 — stock: lista real de los dentistas cruzada, decisiones 26 y 27 cerradas, migración del paso 31 APLICADA, mensaje único para los dentistas escrito; nada tocado en n8n)

> **Orden de trabajo (actualizado al cierre)**: lo siguiente es **seguir con
> stock, Fase A** (paso 32 sobre datos de prueba; ver el bloque "RETOMAR AQUÍ"
> de arriba). Solo la Fase B (corte a datos reales) espera a que contesten los
> dentistas. **Portugués** es la alternativa en paralelo, en otra conversación:
> *"leé el handoff para el tema de portugués"* → entrada "sesión 2" de abajo.

## Contexto

Dueño pasó la lista real de stock de los dentistas (48 líneas, consultorio 1:
Dentista A y Dentista B). Se cruzó contra `insumos`, se cerró cómo seguir los
insumos no contables y se dejó todo listo para pedirles el resto en un solo
mensaje. Es domingo: Dueño se lo manda a los dentistas cuando pueda.

## Hecho

- **Lista volcada y cruzada** en `today's plan/control-de-stock.md`, sección
  "Lista real de los dentistas — paso 28". Las 8 filas ficticias calzan con
  algo real (8 `UPDATE` + 40 altas). La lista trae nombres y cantidades, pero
  **no** unidades por envase, críticos ni consumo. 22 líneas dicen "abierto".
- **Decisión 26 (tres grupos)** ✅ confirmada por Dueño: contable (unidades) /
  no contable medido en **usos** (un envase rinde para N pacientes; sin
  columnas nuevas, los campos ya son `numeric`) / hay-falta para lo que no se
  puede estimar. Se decide por insumo según lo que contesten los dentistas.
- **Decisión 27 (chequeo puntual)** ✅, idea de Dueño: en el cierre de día el
  bot pregunta por un insumo **solo si** ese día se usó **y** queda poco.
  "Queda poco" = el mismo umbral que mete un insumo en la lista de compra.
  Límite conocido anotado: no detecta el caso "estimado alto, real bajo".
- **Efecto sobre la decisión 21** ✅ confirmado: el recuento sigue entero,
  pero lo no contable se contesta con estado (lleno / mitad / casi vacío).
- **Composite: no se discrimina por color** (el descuento va por tratamiento y
  no sabe el color). Va como pregunta de confirmación a los dentistas.
- **Los 7 ceros** (agujas largas, flow, blanqueamiento, IRM, ionómero,
  provicol, fosfato de zinc) **se cargan como faltantes**, decisión de Dueño,
  sin preguntarles antes.
- **Migración del paso 31 aplicada** (`consultorios_hora_cierre_y_colchon_compra`):
  `hora_cierre_dia time` (NULL) y `dias_colchon_compra smallint default 7`.
  Verificada en vivo: los dos consultorios con NULL y 7.
- **Mensaje único para los dentistas escrito** en
  `today's plan/plan maestro de mejora/3-info-necesaria-del-dueno.md`: sección 3
  "Segunda vuelta" (línea ~165, preguntas 1-14, stock) + sección 5 "Tanda
  única" (línea ~278, preguntas 15-20, la clínica). Se mandan juntas. La tabla
  de FAQ de la sección 2 hay que copiarla aparte.

## Pendiente

1. **Dueño manda la tanda única** y trae las respuestas.
2. **Hueco de diseño anotado para el paso 41**: la fórmula de la decisión 22
   necesita `consumo_diario` y los 7 ceros no lo tienen. Regla a agregar:
   stock 0 sin estimación → entra a la lista con 1 unidad de compra mínimo.
3. **Próximo paso de stock (sin esperar a los dentistas)**: el paso 44 ya
   está hecho (insumos de prueba id 9 y 10, receta del adhesivo, turnos de
   prueba 97 a 101 del 2026-09-19; ver el plan). Sigue el paso 32 (los dos
   sub-workflows de soporte) y después el 33 a 43 contra la semilla.
   **Regla nueva a respetar en los pasos 32 y 35**: solo turnos de los últimos
   3 días. Hay 18 turnos viejos en `confirmado` que, sin ese límite, se
   listarían en el primer cierre y se descontarían en el barrido. Con las respuestas
   de los dentistas: pasos 29 y 30 como corte (45) y prender crons (46).
4. Paso 27 (documentación de nodo/index/node-list): sigue postergado.
5. Prueba de aislamiento entre consultorios: sigue sin poder correrse (el
   consultorio 2 no tiene insumos).

## Decisiones abiertas

- **Resuelta: se construye el escalón 2 contra datos ficticios y se corta a
  los reales al final** (decisión 28, adoptada por Dueño y escrita en
  `control-de-stock.md`). Ajusta la decisión 17 y reemplaza la regla "nunca
  `DELETE`" del paso 29. Pasos nuevos 44 a 46 (preparación y corte); el
  procedimiento de corte y su verificación están en el plan.
- Si compran en uno o varios proveedores: sigue sin respuesta (va en la
  tanda única).

## Corte de datos ficticios a reales — ADOPTADO (decisión 28; detalle en el plan)

- El cambio de datos no toca el esquema: es `UPDATE`/altas sobre `insumos` y
  `recetas_consumo`, con los mismos ids.
- **Hay que purgar `movimientos_stock` y `listas_compra` de prueba** al
  cortar. Si no, los descuentos de turnos de prueba contaminan el promedio
  histórico de `consumo_diario` y las fechas de agotamiento salen mal. Esto
  **contradice** la regla anterior de "nunca DELETE" (esa protegía los
  movimientos del escalón 1, que ya no valdrían).
- El cierre de día toca `turnos` reales: probar solo con turnos de prueba
  (como los ids 92-96) y disparar el flujo a mano, no por cron.
- Los ficticios tienen que incluir un insumo de cada grupo (contable, en usos,
  hay-falta) o las pruebas no ejercitan la decisión 26.
- Lo que NO se puede probar con ficticios: la pausa del paso 37 (uso real),
  los valores reales de las recetas y el ajuste de umbrales.

## Aviso de herramienta

El MCP de Supabase **sí funcionó** esta vez, por el conector de claude.ai
(proyecto `<SUPABASE_PROJECT_REF>`); el servidor `supabase` propio dio
`CONNECT_TIMEOUT`. Por eso el esquema de `consultorios`, `insumos` y
`recetas_consumo` quedó **verificado en vivo**, a diferencia del handoff
anterior. n8n: PROD (`<N8N_HOST>`).

---

# Handoff — 2026-09-20 (sesión 2 — plan del switch de idioma ES⇄PT-BR definido y aprobado; NADA tocado en n8n ni Supabase)

> **Orden de trabajo acordado con Dueño**: primero **stock** (la entrada de
> abajo, Etapa 2 de `control-de-stock.md`), y **después** esto. Las dos son
> sesiones de planificación pura del 2026-09-20, ninguna tocó n8n.
>
> **Atajo**: si Dueño dice *"leé el handoff para el tema de portugués"*, es
> esta entrada. Los archivos son `today's plan/idioma-portugues-switch.md` y su
> hermano `-proceso.md`.

## Contexto

Dueño quiere empezar a vender el sistema en Brasil y necesita que el bot
conteste en portugués. Pero la instancia es **única** y atiende WhatsApp real
de {{CIUDAD}} todos los días, así que el cambio tiene que ser **reversible en
minutos**: probar en portugués, volver a español, y recién cuando exista la
instancia brasileña dejar cada una fija en su idioma.

Ya existía `Mapa de proyecto/planes/cambiar-idioma-a-portugues.md` (agosto),
pero **asume clonar el sistema entero** y tiene datos vencidos (dice 3 prompts,
9 workflows y `gpt-4.1-mini`). No se borró: se corrigió punto por punto dentro
del plan nuevo. De ese doc siguen sirviendo el análisis Evolution API vs. BSP,
las 5 preguntas para el socio y la advertencia sobre retestear grounding.

**Decisión explícita de Dueño: esta sesión es solo para dejar el plan
definido.** No se le pidió que hiciera nada en n8n.

## Hecho

- **Plan aprobado** → `today's plan/idioma-portugues-switch.md` (+ `-proceso.md`
  con la bitácora de investigación, que no se lee por defecto).
- **Escalón 1 ✅** — `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`
  tenía **solo changelog, sin el cuerpo del prompt**. Se recuperó desde el nodo
  `AI Agent` de `qaIjHARdOqVI2nIt` vía MCP y se pegó tal cual, con su entrada de
  changelog. Es transcripción, no edición: no se cambió ni una palabra.
- **Escalón 2 ✅** — auditoría de textos en español cerrada, incluidos los 6
  workflows que no tienen export en el repo (se leyeron vía MCP en vivo).

## Decisiones de Dueño (las 4, por `AskUserQuestion`)

1. **Capa de idioma**, no traducción completa. La lógica queda en español; se
   traduce solo lo que el modelo **copia**: tono, ejemplos y tabla de fechas.
2. **La perilla es una constante** `IDIOMA` en el Code node de cada agente.
   Supabase queda para cuando haya varias clínicas.
3. **Se traducen los 9 nombres de `tratamientos`** en la base. Es el único
   cambio fuera de n8n; va con su SQL de rollback en el plan.
4. **Los tres agentes** (Cerebro, Renegociación, Asesor dentista).

## Trampas encontradas — esto es lo que más importa para mañana

Ninguna estaba documentada antes de esta sesión:

- **El Cerebro tiene DOS nodos `AI Agent`** (`AI Agent` y `AI Agent(reintento)`)
  con el prompt duplicado. Todo cambio de prompt va **dos veces**.
- **`Sanitizar formato`** (Code, en Cerebro **y** Renegociación) relaja tildes
  españolas (`qué`→`que`) y borra `¿`/`¡` sobre el texto final que ve el
  paciente. En portugués **corrompe** palabras (`quê`, `você`). Hay que
  condicionarlo por idioma, no traducirlo.
- **`Verificar grounding`** caza alucinaciones con regex en español y hoy está
  **desconectado** del agente principal (ciclo huérfano). Si se reconecta en
  portugués, deja de detectar nada en silencio.
- **El Asesor NO calcula su `contextoTemporal`**: lo hereda del Cerebro por el
  trigger. Su tono además es *formal*, distinto al del Cerebro.
- **Offset `-03:00` hardcodeado** en `Bloquear horario` y `Sincronizar turno con
  Calendar`. Inocuo para São Paulo (UTC-3, igual que acá), rompe en Manaus o
  Acre. Es lo que hace **segura** la prueba sobre la instancia viva.

## Próximo paso — arrancar por acá

**Escalón 3: escribir los bloques PT-BR** (tono, ejemplos, tabla de fechas y
tabla de tratamientos) para cada uno de los 3 agentes. Nada de esto toca n8n
todavía.

Después siguen, en orden: **4** aplicar en n8n con la constante todavía en
`es-AR` (red de seguridad: el bot no debe cambiar en nada), **5** girar la
perilla y probar por WhatsApp, **6** documentar y volver a `es-AR`.

## Decisiones abiertas

- **Límite real del escalón 3**: Claude escribe portugués correcto, no
  portugués con manierismos de una región. Para probar alcanza; para vender
  hace falta un hablante nativo de la zona donde arranque la clínica, igual que
  se hizo acá con el tono rosarino.
- Antes del escalón 4 conviene **confirmar que `prompt-cerebro.md` coincide con
  lo que está cargado en n8n** — git lo marca modificado sin commitear y el
  cuerpo real (887 líneas) no se leyó desde la instancia en esta sesión.
- Existe un **4º prompt** (`prompt de agentes/stock/prompt-stock.md`, workflow
  `Stock` ya activo) que quedó **fuera** de este escalón. Deuda anotada.

---

# Handoff — 2026-09-20 (sesión de planificación pura — Etapa 2 de `control-de-stock.md` definida y escrita; NADA construido ni tocado en n8n/Supabase)

## Contexto

Dueño preguntó en qué estado estaba la planificación de stock porque quería
abrir una planificación nueva. Se revisó el estado real y se planificó la
etapa siguiente. **Decisión explícita de Dueño: esta sesión es solo para dejar
el plan definido.** No se ejecutó nada y no se le pidió que hiciera nada; él
retoma mañana leyendo el plan.

La documentación de nodo/index/node-list (paso 27) quedó postergada a pedido
suyo — no está hecha y sigue siendo lo que falta para poder archivar el plan.

## Hecho — todo es edición de archivos del proyecto, cero n8n y cero Supabase

### `today's plan/control-de-stock.md` — lo viejo marcado, lo nuevo agregado

Un solo archivo, sin borrar nada (`feedback_workflow_feature_nueva`).

- Escalón 1 marcado ✅ CERRADO end-to-end. Pasos 14, 15 y 16 a ✅.
- **Corregido un desfasaje real**: el paso 16 decía "Pendiente: nada probado
  todavía por WhatsApp" cuando el retest 4/4 ya había pasado el 09-16. Ahora
  tiene el detalle del retest y del bug del `If: ¿deriva a stock?` sin rama
  `false`.
- **Un caso de verificación quedó ⬜, no ✅**, a propósito: la prueba de
  aislamiento entre consultorios nunca se corrió y no se puede correr hasta
  que el consultorio 2 tenga insumos — sin filas del otro lado no distingue
  "aísla bien" de "no hay nada".
- Pasos 17 a 26 marcados como reemplazados por los nuevos, dejados como
  referencia del alcance original.
- **Sección nueva "Etapa 2" desde la línea 758**: contexto, decisiones 17 a
  25 con el porqué, cambios de esquema, datos que faltan, pasos 28 a 43 y
  verificación propia.

### Decisiones nuevas (17-25) — todas elegidas por Dueño salvo la 25

Orden acordado: **datos reales → descuento automático → planilla → listas de
compra**. La planilla va al final porque depende de una credencial de Google
que puede trabarse y no bloquea a nada más.

- **18** Planilla en Google Sheets, no Excel.
- **19** El cierre de día se contesta **por excepción** ("vinieron todos"
  aplica las recetas tal cual).
- **20** Hora del cierre fija, en `consultorios.hora_cierre_dia` (columna
  nueva).
- **21** El recuento se pide **entero**, no por tandas.
- **22** **Hueco del plan viejo que se cerró acá**: definía cuándo comprar
  pero nunca cuánto.
  `cantidad_sugerida = ceil((consumo_diario * cobertura - stock_al_comprar) / consumo_por_compra)`,
  con `cobertura = días entre compras + consultorios.dias_colchon_compra`
  (columna nueva, default 7).
- **23** La compra se confirma igual que el cierre de día: "compré todo" +
  excepciones.
- **24** Solo consultorio 1 (Dentista A y Dentista B).
- **25** El estado del cierre y del recuento se **deriva de los datos**, sin
  tabla de sesión.

**Autocorrección registrada**: una de las opciones que Claude le ofreció a
Dueño para el recuento ("contar los críticos más seguido") estaba mal fundada
y se lo dijo explícitamente — `es_critico` mide la consecuencia de quedarse
sin un insumo, no la velocidad a la que se desvía su número. Queda anotado en
el `-proceso.md` para que no se vuelva a proponer.

### Otros archivos

- **`control-de-stock-proceso.md`**: bitácora de las decisiones 17-25 (qué se
  consultó para cada una) + los patrones heredados que condicionan la etapa
  (envelope explícito, guarda antes de parsear fechas, error no capturado,
  GRANT de secuencia, modo profesor sin JSON).
- **`plan maestro de mejora/3-info-necesaria-del-dueno.md`**: sección 3
  actualizada — ya no bloquea el escalón 1, ahora bloquea la Etapa 2. Lo que
  falta quedó priorizado, con dos preguntas nuevas (hora del cierre de día,
  días de colchón de compra) y un borrador **"Segunda vuelta"** listo para
  mandarles, que no repite lo que ya contestaron.
- Memorias `project_plan_control_de_stock` y `MEMORY.md` actualizadas.

## Pendiente

1. **Dueño tiene que pasar la lista de stock de los dentistas.** Ya se la
   dieron, pero todavía no está ni en el repo ni en el chat. Es lo único que
   bloquea arrancar por el paso 28. Se confirmó con él que la lista es para
   **ejecutar**, no para definir el plan — por eso no se le pidió en esta
   sesión.
2. **Paso 28 y siguientes**: cruzar la lista contra las columnas de `insumos`,
   `UPDATE` sobre las filas ficticias (nunca `DELETE` + `INSERT`, para no
   perder los `movimientos_stock` de las pruebas), recargar recetas.
3. **Migración del paso 31**, sin aplicar:
   ```sql
   ALTER TABLE consultorios
     ADD COLUMN hora_cierre_dia      time,
     ADD COLUMN dias_colchon_compra  smallint NOT NULL DEFAULT 7;
   ```
4. **Paso 27 (documentación)**: sigue pendiente, postergado por Dueño.

## Decisiones abiertas

- **La decisión 21 se reabre si el inventario real es grande.** Se justificó
  en parte con que son ~10 a 25 insumos; si la lista trae 80, las tandas
  rotativas vuelven a la mesa. Las otras ocho decisiones no dependen del
  tamaño de la lista.
- Sigue sin resolverse si los dentistas compran en uno o varios proveedores
  (Dueño respondió "no sé todavía" el 09-12). El modelo soporta ambos.

## Próximo paso

Dueño lee el plan, trae la lista de stock, y se arranca por el paso 28.

## Aviso de herramienta

**El MCP de Supabase no conectó en esta sesión** (`CONNECT_TIMEOUT`). Todo lo
que el plan afirma sobre el esquema sale del plan viejo, del handoff del 09-16
y de las memorias — **no está verificado contra la base en vivo**.
Reconfirmarlo antes de aplicar la migración del paso 31.

---


> Entradas anteriores (2026-07-26 al 2026-09-16) archivadas en
> `pickup/handoff/archivo/handoff-hasta-2026-09-19.md`. No se leen por defecto.
