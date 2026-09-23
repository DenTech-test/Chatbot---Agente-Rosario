# Handoff archivado — hasta 2026-09-20

Entradas movidas de `pickup/handoff/latest.md` el 2026-09-22 (sesión 12) para
mantener ese archivo por debajo de las ~500 líneas. No se leen por defecto —
solo si Dueño pide el detalle de una de estas sesiones. Lo que valía de cada
una ya vive en `today's plan/control-de-stock.md`,
`today's plan/idioma-portugues-switch.md`, los prompts y la memoria.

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
