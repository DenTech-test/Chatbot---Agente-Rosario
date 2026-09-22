# Proceso de investigación — 2026-09-12

Bitácora de qué se consultó para cada decisión de `control-de-stock.md`. Mismo
orden y títulos que la sección "Decisiones (con el porqué)" de ese archivo.

### 1. El stock vive en Supabase, no en una planilla

Fuente: MCP de Supabase, `list_tables` sobre `public` — 8 tablas activas
(`clientes` 27 filas, `turnos` 26, `tratamientos` 9, `bloqueos_agenda` 9,
`renegociaciones_activas` 2, `mensajes_historial` 532, `n8n_chat_histories`
110, `resumenes_conversaciones` 0). Confirmado que el sistema ya opera contra
Postgres y que agregar tablas no suma infra.

`REFERENCES.md` → "Esquemas de servicios externos / Supabase" confirma que
Supabase es la fuente de verdad del proyecto y que el patrón de acceso son
nodos Postgres.

Advertencia colateral que devolvió `list_tables` y se le reportó a Dueño:
`public.n8n_chat_histories` tiene RLS deshabilitado. No forma parte de este
plan, queda como hallazgo aparte.

### 2. El stock es del consultorio, no del dentista

Fuente: `execute_sql` sobre `clientes` filtrando `rol <> 'cliente'`. Resultado:
4 dentistas — Dentista A (id 9, consultorio 1), Dentista B (id 10, consultorio 1),
Dentista C (id 11, `consultorio_id` NULL), Dentista D (id 12, consultorio 2).
Dentista A y Dentista B compartiendo el consultorio 1 es lo que hizo evidente que el
stock no puede ser por dentista y que hay riesgo de compra duplicada.

Dueño aportó el dato de negocio (a confirmar con los dentistas): Dentista A y
Dentista B salen a comprar juntos, o compra uno de los dos. Eso redirigió la
decisión 11 de "un encargado designado" a "avisar a todos con lista compartida".

Memoria de proyecto `project_alcance_saas_multiclinica` — el sistema es producto
para varias clínicas, no solo la actual. Refuerza que todo cuelgue de
`consultorio_id` desde el día uno.

### 3. Se crea la tabla `consultorios`

Fuente: `information_schema.columns` sobre `clientes` — `consultorio_id` es
`integer` nullable, sin tabla referenciada. Cruzado con la ausencia de
`consultorios` en el `list_tables`. El `NULL` de Dentista C salió de la misma
query de la decisión 2 y es evidencia directa de la falta de FK.

### 4. Cada insumo tiene unidad de consumo y unidad de compra

Fuente: decisión de Dueño por `AskUserQuestion` ("Doble unidad", recomendada).
Sin consulta técnica externa — es modelado de dominio estándar de inventario
(unidad base vs. unidad de empaque).

### 5. Las recetas son un kit base por turno más extras por tratamiento

Fuente: `execute_sql` → `SELECT * FROM tratamientos`. Los 9 tratamientos:
Limpiezas (60 min), Restauraciones (60), Blanqueamientos (30), Extracciones
(60), Extracciones muela de juicio (120), Coronas e incrustaciones (60),
Prótesis (30), Tratamientos de conducto (120), Placas bruxismo (30).

Ver los 9 concretos es lo que mostró que una receta completa por tratamiento
repetiría el mismo kit de barrera nueve veces. La decisión se tomó sin
preguntarle a Dueño por ser objetivamente superior (misma expresividad, menos
carga y un solo punto de cambio).

El detalle de los índices únicos parciales: Postgres no aplica unicidad cuando
la columna admite `NULL`, así que el kit base (`tratamiento_id IS NULL`)
necesita su propio índice parcial separado del de tratamiento.

### 6. Se guarda el historial de movimientos, no solo el saldo

Fuente: patrón estándar de libro mayor de inventario. Decidido sin preguntar
por no tener contrapartida real (el costo de guardar la fila es despreciable y
la información perdida no se reconstruye).

El saldo denormalizado en `insumos.stock_actual` en vez de suma del historial:
las lecturas de stock son la operación más frecuente del sistema y la suma
completa crece sin techo.

### 7. El descuento es automático por receta, con cierre de día para corregir

Fuente: decisión de Dueño por `AskUserQuestion` ("Híbrido con cierre de día",
recomendada). Las tres opciones presentadas salieron de la propia lluvia de
ideas de Dueño (receta automática vs. declaración por tratamiento); el híbrido
con cierre diario se agregó como tercera vía para atacar la fricción, que es el
modo de falla dominante en control de stock de consultorios chicos.

### 8. Si el dentista no contesta el cierre, se descuenta igual y se marca

Fuente: decisión de Dueño por `AskUserQuestion` ("Descuenta igual, marcado como
no confirmado", recomendada).

### 9. Se agregan los estados `atendido` y `ausente` a `turnos`

Fuente: `execute_sql` → `SELECT estado, count(*) FROM turnos GROUP BY estado`.
Resultado: `confirmado` 19, `cancelado` 6, `error` 1. No existe ningún estado
que represente "el turno ocurrió". Este hallazgo es el que dejó a la vista que
el descuento automático no tenía sobre qué dispararse, y es anterior a toda la
discusión de recetas.

`information_schema.columns` sobre `turnos` confirmó el resto del esquema:
`cliente_id`, `dentista_id`, `tratamiento_id`, `fecha` (date), `hora_inicio` /
`hora_fin` (time), `estado`, `google_event_id`, los dos flags de recordatorio,
`created_at` / `updated_at`.

El riesgo de los filtros `estado = 'confirmado'` sale de los handoffs: varios
sub-workflows documentados (`Consultar agenda propia` `OiYh8KSPIoyxcnIX`,
`Consultar mis turnos` `SuvpnwCy2yUryDpF`, `Detectar turnos afectados`) filtran
por ese estado. Queda como verificación previa a la migración, punto 11 de
"Próximos pasos".

### 10. El agotamiento se calcula con dos fuentes, no con un mínimo fijo

Fuente: el esquema de `turnos` (decisión 9) — la presencia de `tratamiento_id`
y `fecha` en cada turno es lo que hace viable proyectar consumo contra la
agenda. Sin esa columna, la única opción habría sido el mínimo fijo.

El límite de la proyección pura (agenda incompleta a 3 semanas, gente que saca
turno con pocos días) se apoya en el patrón de uso visible en `turnos`: 19
confirmados sobre una base de 27 clientes, con horizonte corto. De ahí el
`max(histórico, agenda)` en vez de usar solo la agenda.

### 11. La lista de compras es una sola por consultorio, con estado propio

Fuente: corrección explícita de Dueño sobre la propuesta original. La versión
inicial proponía designar un encargado de compras por consultorio; Dueño
indicó que compran juntos y que avisarle a los dos es deseable como redundancia
(celular sin batería, lista olvidada). El riesgo de doble confirmación se
resolvió con el índice único parcial sobre `(consultorio_id, proveedor_id)
WHERE estado = 'pendiente'`.

El agrupamiento por proveedor quedó abierto: Dueño respondió "no sé todavía" a
si compran en uno o varios lugares. El modelo soporta ambos (`proveedores` como
tabla, `insumos.proveedor_id` nullable); si resulta ser uno solo, la
agrupación colapsa a una lista única sin cambiar nada.

Referencia conceptual: es el "joint replenishment problem" de logística. Se
implementa la versión práctica de dos parámetros (ventana de consolidación +
umbral de disparo), no el óptimo matemático, que no aporta nada a esta escala.

### 12. Los insumos críticos pueden avisar fuera del día de compras

Fuente: decisión de Dueño por `AskUserQuestion` ("Avisa al toque, aparte de la
lista semanal", recomendada). El día fijo semanal también fue elección suya en
una tanda anterior.

### 13. La vista es una planilla espejo de Google Sheets, de solo lectura

Fuente: la analogía la trajo Dueño — los dentistas interactúan con el
calendario por WhatsApp pero lo miran en Google Calendar, sin poder editarlo.
El patrón ya está implementado en el proyecto: `turnos.google_event_id` y el
workflow `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`) son exactamente
esa relación fuente-espejo.

Decidido por Dueño con `AskUserQuestion` en dos partes: "Google Sheets espejo"
y "Solo lectura, correcciones por WhatsApp", ambas recomendadas.

La nota sobre la credencial OAuth2: `REFERENCES.md` → "Google Calendar"
documenta que la credencial existente es de Calendar. Sheets es otro scope y
necesita credencial propia. `futuras mejoras/google-oauth-produccion.md` tiene
el estado de publicación de la app de Google, que afecta a cualquier scope
nuevo.

### 14. Sub-agente "Stock" separado, no dentro del Asesor Dentista

Fuente: decisión de Dueño por `AskUserQuestion` ("Sub-agente Stock separado",
recomendada).

El dato de los ~7.000 tokens del prompt del Asesor sale de la medición con
`tiktoken` / `o200k_base` registrada en el handoff del 2026-09-07: Asesor
6.991 → 6.843 tras el recorte de la palanca 4. El plan de recorte abierto es
`today's plan/optimizacion-tokens-palanca-4.md`, con la decisión de profundidad
todavía sin cerrar.

El patrón de sub-agentes está en `REFERENCES.md` → "Examples of good work"
("Sub-agent separation pattern") y ya se aplica tres veces: Cerebro
(`5ap95dap1xBGUVTw`), Asesor dentista (`ATCmt3cnHKezcwZw`), Renegociación de
turno (`qaIjHARdOqVI2nIt`).

Memoria `feedback_estructura_prompts_hibrida` — contenido fijo una sola vez +
pipelines numerados por acción. Aplica al prompt nuevo del sub-agente Stock.

### 15. Se construye por escalones encadenados, sin pausa entre medio

Fuente: propuesta de Dueño. La versión original del plan proponía fases con
validación entre medio; Dueño pidió escalones encadenados, atacando uno y
siguiendo directo con el resto, para entregar todo junto sin implementar todo a
la vez. Se agregó el matiz del control corto entre escalones y la excepción del
descuento automático (necesita días de uso real para que sus errores se hagan
visibles).

El orden interno (descuento antes que listas) lo eligió Dueño por
`AskUserQuestion` tras pedir la justificación de por qué arrancar por lo
manual.

Memoria `feedback_workflow_feature_nueva` — un archivo con secciones por etapa,
no carpetas separadas por etapa. Por eso los tres escalones viven dentro de
`control-de-stock.md` y no en documentos sueltos.

### 16. Se arranca con inventario ficticio, se reemplaza cuando lleguen los datos reales

Fuente: propuesta de Dueño (2026-09-14) — no esperar a los dentistas para
empezar a construir, usando datos inventados de insumos típicos de
consultorio dental mientras tanto. Decisión técnica sin trade-off de gustos,
tomada sin `AskUserQuestion`: es la misma lógica de la decisión 15 (separar
carga de datos del desarrollo) aplicada un paso más allá.

Nota operativa: en esta sesión el MCP de Supabase falló al conectar
(`CONNECT_TIMEOUT`), así que la migración y la semilla quedaron redactadas en
`control-de-stock.md` pero sin aplicar. Pendiente correrlas cuando el MCP
reconecte o Dueño las aplique manualmente.

**Actualización 2026-09-14 — aplicado**: Dueño reconectó el MCP de Supabase
(`/mcp`) en la misma sesión. Se aplicó la migración completa de las 7 tablas
nuevas + FK `clientes` → `consultorios` y la semilla ficticia del
consultorio 1, vía `apply_migration` sobre el proyecto `<SUPABASE_PROJECT_REF>`
(el servidor `supabase` local resultó de solo lectura para `execute_sql` —
"cannot execute CREATE TABLE in a read-only transaction" — así que el DDL se
corrió por el servidor `claude_ai_Supabase`, mismo proyecto verificado por
`project_url`/`list_projects`).

Antes de aplicar se hizo el chequeo de la decisión 9/16: `list_tables`
mostró que el CHECK real de `turnos.estado` es
`ANY (ARRAY['confirmado','cancelado','reagendado','error'])` — el SQL
original del plan para el paso 9 omitía `'reagendado'` y lo hubiera roto. Se
corrigió el SQL en `control-de-stock.md` pero **no se aplicó el `ALTER` de
`turnos`**: sigue pendiente el paso 11 (revisar por n8n-mcp los
sub-workflows que filtran `estado = 'confirmado'`), más sensible ahora que
"Renegociación de turno" está en desarrollo activo (ver git status) y es
probable candidato a escribir `'reagendado'`.

De paso, `pg_policies` confirmó que ninguna tabla del proyecto tiene
políticas propias (RLS habilitado sin políticas en todas) — el acceso real es
por conexión directa/service role, nunca por el rol `anon`. Las tablas nuevas
se crearon con el mismo patrón (RLS on, sin políticas) para no romper esa
consistencia.

**Actualización 2026-09-14 (2) — paso 11 resuelto**: se listaron los 51
workflows (`n8n_list_workflows`) y se leyó la estructura + el SQL real
(`n8n_get_workflow`, modo `structure` y `filtered`) de los 12 workflows
activos que tocan `turnos`: `Consultar agenda propia`, `Consultar mis
turnos`, `Detectar turnos afectados`, `Cancelar turno`, `Cancelar turno
(dentista)`, `Cancelar turno (renegociación)`, `Reagendar turno`, `Reagendar
turno (dentista)`, `Renegociación de turno`, `Vencer renegociaciones`,
`Consultar disponibilidad`, `Agendar turno`, `Agendar turno (dentista)`,
`Sincronizar turno con Calendar`. Se leyó también la única inactiva con
`estado='confirmado'` (`Limpieza de turnos sin calendario`) para descartarla.

Ninguna de las 13 consultas que filtran `estado = 'confirmado'` depende de
que un turno pasado siga marcado `confirmado`: las de agenda ya acotan por
`(fecha + hora_inicio) > now()`, las de disponibilidad/slot preguntan por una
fecha/hora que en la práctica es la de un turno a agendar (futura), y
`Cancelar`/`Reagendar turno` sin filtro de fecha dependen de una escritura de
`atendido`/`ausente` que todavía no existe (escalón 2 sin construir) — cuando
exista, que dejen de encontrar turnos ya ocurridos es el comportamiento
correcto, no una regresión. El `ALTER` en sí solo agrega valores al CHECK, no
saca ninguno, así que ninguna consulta cambia de resultado por aplicarlo.

**Intento de aplicar bloqueado**: `apply_migration` sobre el `ALTER` de
`turnos.estado` fue rechazado por el clasificador de auto mode de Claude Code
("Production Deploy") — a diferencia de las migraciones anteriores (crear
tablas nuevas), esta altera una tabla existente y pide confirmación explícita
de Dueño. Queda pendiente que él lo apruebe o lo corra directamente.

---

## Patrones del proyecto aplicados al diseño

No son decisiones nuevas, son restricciones heredadas que condicionaron el
modelo:

- **Envelope explícito en sub-workflows** (memoria
  `project_patron_subworkflow_sin_respuesta`): un tool-sub-workflow que
  devuelve 0 filas produce "The workflow did not return a response" y el agente
  lo reporta como error del sistema. Ya pasó tres veces. Todos los
  sub-workflows de lectura de stock necesitan `alwaysOutputData` + Code node
  con item explícito + aclaración en el prompt. Está reflejado en el paso 14 de
  "Próximos pasos".
- **Guarda antes de parsear fechas** (memoria
  `project_bug_alwaysoutputdata_fecha_vacia`): con `alwaysOutputData` y 0
  filas, un Code node que hace `new Date($json.campo)` tira "Invalid time
  value". Aplica a los cálculos de fecha de agotamiento del escalón 3.
- **`flows/*.json` es solo referencia** (memoria `feedback_no_editar_json_flujo`)
  y el MCP de n8n está en solo lectura a propósito (`REFERENCES.md` → "Uso del
  MCP de n8n"). Todos los flujos nuevos los construye Dueño en la UI, en modo
  profesor.
- **Agrupar nodos al explicar** (memoria `feedback_modo_profesor_agrupar_nodos`):
  al abrir cada escalón, mandar varios nodos ya definidos en la misma
  respuesta.

---

# Proceso de investigación — Etapa 2 (2026-09-20)

Mismo orden y títulos que la sección "Decisiones (con el porqué)" de la Etapa 2
de `control-de-stock.md`.

Nota de herramienta: en esta sesión el MCP de Supabase falló al conectar
(`CONNECT_TIMEOUT`), así que nada de esta etapa se verificó contra la base en
vivo. El estado que se da por cierto sale del plan, del handoff del 09-16 y de
las memorias de proyecto — hay que reconfirmarlo contra Supabase antes de
aplicar la migración del paso 31.

### 17. Primero los datos reales, después automatizar encima

Fuente: decisión de Dueño por `AskUserQuestion` ("Datos reales → descuento →
planilla → compras", recomendada). El razonamiento es la decisión 15 ya
cerrada, extendida a esta etapa; lo nuevo es dónde cae la planilla, que se puso
al final por su dependencia de la credencial de Google
(`futuras mejoras/google-oauth-produccion.md`).

### 18. La planilla espejo va en Google Sheets, no en Excel

Fuente: decisión de Dueño por `AskUserQuestion` ("Google Sheets",
recomendada). Dueño había dejado la puerta abierta a Excel en el pedido
("Google Sheets o de Excel"). El argumento decisivo fue de infraestructura, no
de producto: Sheets reusa el ecosistema de Google que el proyecto ya tiene por
Calendar, Excel obligaría a dar de alta Microsoft 365 con OneDrive/SharePoint
solo para esto. La decisión 13 del diseño original ya había elegido "planilla
espejo de solo lectura"; acá solo se resolvió con qué proveedor.

### 19. El cierre de día se contesta por excepción

Fuente: decisión de Dueño por `AskUserQuestion` ("Lista + respuesta por
excepción", recomendada). Las tres opciones se derivaron de la decisión 7 ya
cerrada, que define el cierre de día pero no el formato de la conversación —
era un hueco del plan original.

### 20. La hora del cierre de día es fija y vive en `consultorios`

Fuente: decisión de Dueño por `AskUserQuestion` ("Hora fija por consultorio",
recomendada), después de pedir explícitamente el porqué. El argumento que
inclinó la elección: calcular la hora desde el fin del último turno se adelanta
justo los días en que agregan un turno tarde, que son los días en que más se
atrasan. La columna en `consultorios` en vez de una constante sigue el patrón
que ya tienen `dia_compras` y `frecuencia_recuento` (memoria
`project_alcance_saas_multiclinica`).

### 21. El recuento físico se pide entero, no por tandas

Fuente: Dueño pidió la recomendación en vez de elegir de una
("cuál es la mejor opción en este caso? y por qué?"), y después confirmó
"todo junto".

El argumento se apoyó en el esquema real: `consultorios.frecuencia_recuento`
tiene `CHECK (frecuencia_recuento IN ('mensual','semanal'))` — una sola
frecuencia por consultorio, sin ningún lugar donde guardar grupo de rotación ni
última fecha contada por insumo. Las otras dos opciones pedían columnas nuevas.

**Corrección de la propia opción planteada**: la tercera opción que Claude le
ofreció a Dueño ("críticos seguido, el resto espaciado") tenía la premisa mal y
se lo dijo explícitamente. `es_critico` mide la consecuencia de quedarse sin un
insumo, no la velocidad a la que se desvía su número; lo que desvía el stock
teórico son los descuentos con `confirmado = false` (decisión 8) y el consumo
atípico, que afectan a todos los insumos por igual.

### 22. La cantidad a comprar cubre hasta la compra siguiente, más un colchón

Fuente: hueco detectado al releer el plan original — la decisión 10 define
*cuándo* entra un insumo en la lista y `listas_compra_items.cantidad_sugerida`
existe en el esquema, pero en ningún lado estaba escrito cómo se calcula ese
número. Se le presentó a Dueño como pregunta nueva y eligió la cobertura
calculada (recomendada).

La fórmula reusa el `consumo_diario = max(histórico, agenda)` de la decisión 10
a propósito, para no introducir una segunda fuente de estimación que pudiera
contradecir a la que dispara la alerta. El `ceil` a unidad de compra sale de la
decisión 4 (doble unidad): el stock se lleva en unidad de consumo y la lista se
muestra en unidad de compra.

`dias_colchon_compra` como columna de `consultorios`, mismo criterio que la
decisión 20.

### 23. La compra se confirma con "compré todo" más las excepciones

Fuente: decisión de Dueño por `AskUserQuestion` (recomendada). Se eligió
deliberadamente el mismo formato que la decisión 19 para que sea un solo patrón
de conversación y no dos. `listas_compra_items.cantidad_recibida` ya existía en
el esquema justamente para este caso (queda en `NULL` si coincidió con lo
sugerido).

### 24. Esta etapa es solo para el consultorio 1

Fuente: decisión de Dueño por `AskUserQuestion` ("Solo consultorio 1",
recomendada). El dato de base es del handoff y del plan: el consultorio 2
(Dentista D) no tiene ni una fila, ni siquiera ficticia.

Consecuencia que se registró en el archivo: la prueba de aislamiento entre
consultorios de la "Verificación → Escalón 1" no se corrió y no se puede
correr — sin filas del otro lado no distingue "aísla bien" de "no hay nada".
Quedó marcada ⬜ en vez de ✅ para no dar por probado algo que no se probó.

### 25. El estado del cierre y del recuento se deriva de los datos, no se guarda

Fuente: decisión técnica de Claude, sin `AskUserQuestion` — no hay trade-off de
preferencia, es evitar un estado duplicado que se desincroniza.

Se apoya en dos cosas que ya están en el esquema: el CHECK de `turnos.estado`
con `atendido`/`ausente` (aplicado el 09-14) permite derivar "pendiente de
cerrar" como `confirmado` + fecha pasada; y el índice único parcial
`movimientos_stock (turno_id, insumo_id) WHERE tipo = 'consumo'` ya garantiza
la idempotencia del descuento, que es lo único que una tabla de sesión hubiera
aportado.

### 29. El dentista puede confirmar un turno apenas termina

Fuente: pregunta de Dueño en conversación ("imaginate que atienden a un
paciente y ya agarran el celular y te confirman, mirá, vino tal persona, ¿ahí
qué pasa?"). No salió de una revisión del plan — el plan simplemente no había
contemplado el caso.

El diagnóstico salió de leer dos cosas que ya estaban escritas, sin herramientas
nuevas:

- `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`, changelog
  v20 y el bloque "Contexto de esta conversación" (última línea): la variable
  `cierre_pendiente` se calcula con **dos** condiciones, y la segunda —un
  mensaje de cierre enviado en las últimas 72 h— es la que bloquea el caso. El
  pipeline 7 la usa como segundo disparador de `DERIVAR_STOCK`.
- `control-de-stock.md`, paso 32: `Registrar cierre de día` marca `ausente` a
  los ids de `ausentes` y `atendido` a **todos los demás pendientes de la
  ventana**. O sea que confirmar a una sola persona marcaría al resto sin dato.

Las dos piezas que hacen que el caso sea barato ya estaban decididas: la
decisión 25 (estado derivado de los datos, sin tabla de sesión) y el índice
único parcial `movimientos_stock (turno_id, insumo_id) WHERE tipo = 'consumo'`.
Por eso la decisión no toca el modelo de datos.

**Decisión de Dueño por `AskUserQuestion`**: eligió que el plan cubriera este
tema junto con el de los eventos de calendario, en vez de dejarlo como mejora
futura.

**Trade-off que se resolvió sin preguntar** (es técnico, no de preferencia):
relajar `cierre_pendiente` a una sola condición mete falsos positivos —"faltó
José" sobre un turno futuro se derivaría a Stock—. Se aceptó porque el fallo es
recuperable y barato: la regla dura 7 de `prompt-stock.md` ya prohíbe marcar
por un parecido dudoso, así que Stock consulta los pendientes, no lo encuentra
y lo dice. La alternativa (un `cierre_pendiente` de tres valores que distinga
"hay pendientes" de "ya le escribimos") agrega una rama al prompt para evitar
un error que se auto-corrige solo.

**Por qué se pliega dentro del paso 34 y no va después**: el paso 34 está
escrito pero sin aplicar en n8n (changelog de los dos prompts: "Pendiente:
pegar en n8n"). Las tres cosas que toca el 34b —la query de `Traer agenda del
dentista`, el campo `cierre_pendiente` en `Edit Fields` y los dos prompts— son
exactamente las tres que Dueño ya tiene pendientes de tocar. Plegarlo es un
solo viaje a n8n; separarlo son dos pasadas sobre los mismos nodos.

### 30. Los días de compra y de recuento se ven en el calendario del consultorio

Fuente: idea de Dueño en conversación. Él aportó el dato de negocio que la hace
viable: los calendarios de Google ya están organizados **por consultorio**, no
por dentista.

Se lanzó un agente de exploración sobre el repo para contestar cuatro preguntas
antes de escribir la decisión. Resultados:

- **Ningún flujo lee Google Calendar para calcular disponibilidad.**
  `Consultar disponibilidad` (`Archivo/Consultar disponibilidad/flow.json`) y
  `Revalidar slot libre` (dentro de `Agendar turno`) son 100% Postgres contra
  `turnos` y `bloqueos_agenda`. No hay ningún nodo `googleCalendar` ni llamada
  a `freebusy` en ninguno de los dos. Confirmado además en
  `Archivo/Consultorios y calendarios/planes/cambios-en-consultorios-y-calendarios-proceso.md`,
  que lo verificó en su momento leyendo n8n por MCP. **Esto es lo que descartó
  el riesgo que quedó abierto en la conversación**: un evento manual no puede
  bloquear un horario ni confundirse con un turno.
- **El calendario vive en `clientes.google_calendar_id`**, no en
  `consultorios`, y no está hardcodeado en ningún nodo ni prompt. Dentista A y
  Dentista B comparten `<GCAL_ID_4>@group.calendar.google.com` ("Consultorio 1");
  Dentista D tiene `<GCAL_ID_1>`. De ahí sale el `DISTINCT` del paso 39b: sin él se
  crearían dos eventos idénticos. Fuente:
  `Archivo/Consultorios y calendarios/planes/cambios-en-consultorios-y-calendarios.md`.
- **Todas las escrituras a Calendar usan `HTTP Request`** con la credencial
  predefinida `Google Calendar - Clínica rosario` (`PlZ11gRe5Yc83HUJ`), nunca
  el nodo nativo. `REFERENCES.md` registra el anti-patrón: el nodo
  `nodes-base.googleCalendar` v1.3 tira 400 "Bad request" siempre.
- **La credencial está en modo "Testing"** y Google caduca el refresh token
  cada 7 días (`futuras mejoras/google-oauth-produccion.md`). Es el dato que
  decidió el diseño, no un detalle: un evento creado **una sola vez** es inmune
  a la caducidad, mientras que un cron semanal habría fallado cada 7-10 días.

**Decisiones de Dueño por `AskUserQuestion`**: evento recurrente creado una
sola vez (en vez de uno por ocurrencia creado por cron), y fecha del recuento
calculada como `último + frecuencia` (en vez de un día fijo con columna nueva).

**Incompatibilidad que hubo que resolver sin volver a preguntar**: las dos
elecciones chocan para el recuento — un evento recurrente fijo no puede seguir
una fecha que se mueve. La salida respeta las dos: compras va como recurrente
(su día sí es fijo, `dia_compras` es día de la semana) y el recuento va como
evento puntual creado **al final del flujo del paso 36**, que igual hay que
escribir. Así se evita el costo que Dueño quiso evitar al descartar la otra
opción —un flujo más que mantener— sin renunciar a la fecha calculada.

**Limitación anotada, no resuelta**: `Sincronizar turno con Calendar`
(`EiYAShjmkhLNSSpj`) no tiene export local en el repo y `nodos/nodos-Calendario/`
está vacía, así que todo lo que se sabe de ese flujo sale de planes que lo
documentaron leyéndolo por MCP en agosto/septiembre. Antes de construir el paso
39b conviene releer por MCP el formato exacto de los `HTTP Request` de Calendar
en vez de copiarlo de un plan viejo.

### Patrones del proyecto que condicionan esta etapa

- **Envelope explícito** (memoria `project_patron_subworkflow_sin_respuesta`):
  los 2 sub-workflows nuevos del paso 32 lo necesitan. Van 4 veces que aparece
  este patrón en el proyecto.
- **Guarda antes de parsear fechas** (memoria
  `project_bug_alwaysoutputdata_fecha_vacia`): aplica directo al cálculo de
  fecha de agotamiento del paso 40 y al cron de cierre del paso 33.
- **Error no capturado tira la respuesta** (memoria
  `project_patron_error_no_capturado_tira_respuesta`): el aviso al dentista del
  cierre de día y de la lista de compras es best-effort — si falla no puede
  tirar abajo el registro del movimiento. Los nodos de aviso van con
  On Error → Continue.
- **GRANT de secuencia**: cualquier tabla nueva de esta etapa lo necesita. Ya
  rompió una vez el 09-15.
- **Dueño construye en la UI, en modo profesor** (memorias
  `feedback_no_editar_json_flujo`, `feedback_modo_profesor_no_dar_json_pegar`,
  `feedback_modo_profesor_agrupar_nodos`): nada de JSON para pegar; se explica
  nodo por nodo, agrupando varios por respuesta.

### Pruebas del paso 34b (2026-09-22, sesión 8) — cómo se verificó cada cosa

**Punto de partida**: Dueño creía que las 5 pruebas ya estaban hechas. Se
verificó con `n8n_executions` (`action: 'list'` filtrado por `workflowId` de
`Registrar cierre de día`, `Stock` y `Asesor dentista`) que la última ejecución
real de `Registrar cierre de día` era del 09-20 19:47 — nada del 09-21. Dueño
pasó 4 capturas de WhatsApp; se cruzaron sus horarios ({{CIUDAD}}, UTC-3) contra
los `startedAt` (UTC) de las ejecuciones y las 4 resultaron ser del paso 34
original (3 del 09-20, 1 del 09-21 pre-publicación), no del 34b. Regla aplicada:
el log de ejecuciones es la fuente dura, no la memoria del proyecto ni lo que
crea Dueño — pero ante la duda explícita, se ofrece contrastar con evidencia
externa (las capturas) en vez de solo reafirmar.

**Hallazgo 1 — cron activo por accidente**: al investigar por qué el cierre de
día disparó sin que nadie lo probara, se listaron las ejecuciones de
`Enviar cierre de día` (`1nqFcnLYryrgBMPw`) y su `mode` daba `"trigger"` (no
`"manual"` ni `"integrated"`) a las 23:00 UTC de dos días seguidos — eso ya
confirma disparo automático de un Schedule Trigger, no una prueba manual.
`n8n_get_workflow(mode: 'minimal')` confirmó `active: true`. Leyendo el nodo
`Dentistas a revisar` (`mode: 'filtered'`) se vio que el `WHERE` de la query no
menciona `hora_cierre_dia` en ningún lado — filtra por
`EXISTS (... insumos ... WHERE activo)`, que es `true` para el consultorio 1
desde que existen insumos de prueba. La guarda documentada en el handoff nunca
estuvo implementada así; quedó anotado en el plan para corregir antes del paso
46.

**Hallazgo 2 — el bug de `esperando_cierre`**: la primera corrida de la prueba
3 dio un resultado incorrecto (José ausente, resto sin cerrar). Antes de tocar
el prompt de Stock se releyó su pipeline 3 completo — la lógica ya estaba bien
escrita (paso 3: "si `esperando_cierre: true`, no mandes `turno_ids`"), así que
el problema no podía ser de prompt-following. Se bajó un nivel: la ejecución de
`Consultar turnos pendientes de cierre` (`n8n_executions get, mode: 'full'`,
sin truncar) mostró `esperando_cierre: true` en cada fila de `pendientes` pero
`false` en el campo raíz que arma `Armar respuesta` — un resultado que, leyendo
el código del Code node, no debería ser posible (`filas[0]` y `pendientes[0]`
vienen del mismo objeto). Se confirmó que no era un problema de draft/publish
comparando `n8n_get_workflow` en `mode: 'full'` vs `mode: 'active'`: el código
que corrió es el mismo que está guardado. No se llegó a la causa raíz exacta
(posible peculiaridad de cómo el nodo Postgres tipa `boolean` en n8n, o algo
del sandbox del Code node) — se optó por un fix defensivo (leer del mismo
array ya construido) en vez de seguir especulando sin acceso al inspector de
la UI. Dueño lo aplicó, se re-probó la prueba 3 y dio el resultado correcto.

**Por qué se hizo el "apagado" del mensaje de cierre con SQL** (para las
pruebas 1, 2, 4 y 5, que necesitan `esperando_cierre: false`): la alternativa
de esperar 14 h reales no era viable en la sesión. Se le atrasó el
`created_at` a la fila puntual de `mensajes_historial` (no se borró) y se
restauró al valor original al cerrar la tanda de pruebas — mismo principio que
restaurar `turnos`/`movimientos_stock` entre pruebas, aplicado a la tabla que
usa la ventana de 14 h.

### Paso 35 (2026-09-22, sesión 9) — por qué no hizo falta preguntarle nada a Dueño

Antes de diseñar nada se releyó la nota del paso 32 sobre `Registrar cierre de
día`: ya decía explícito que la llamada con `confirmado: false` "reutiliza el
paso 35" y que ese camino **ya estaba probado** (5 atendidos, 25 movimientos
con `confirmado = false` y la nota "Descuento sin confirmar (barrido)"). Eso
cambió el alcance del paso 35 de raíz: no hace falta ni un `ALTER`, ni un SQL
nuevo, ni una nueva rama en un prompt — solo un cron que llame a algo que ya
funciona.

Lo único que quedaba por decidir era el horario, y se resolvió sin
`AskUserQuestion` porque no es una preferencia de Dueño: sale de dos datos ya
fijados en el plan, no de un gusto.
- `hora_atencion_inicio` de los dos dentistas de prueba es `08:30:00`
  (confirmado en la ejecución `8846` de esta misma sesión, nodo `Traer agenda
  del dentista`).
- El cierre de la noche se manda a las `20:00` (`Schedule Trigger` de `Enviar
  cierre de día`, ya construido).

Con esos dos límites fijos, cualquier hora entre las 20:00 y las 08:30 es
válida; 06:00 se eligió por dar el margen más grande posible sin acercarse a
ninguno de los dos bordes — no hay una segunda opción con un trade-off real
que justifique preguntar (adelantarlo no gana nada, atrasarlo solo resta
margen). Si en el futuro `hora_atencion_inicio` varía mucho entre dentistas de
un mismo consultorio, esto se reabre.

**Por qué sin mensaje al dentista**: se revisó la decisión 8 completa (no solo
la frase citada en el paso 35) y en ningún lado pide avisar — el "por qué" de
esa decisión habla de no dejar el stock inflado y de la lectura del recuento
periódico, no de la relación con el dentista. Agregar un aviso sería una
decisión nueva no pedida, y además chocaría con la decisión 19 (la fricción es
el modo de falla dominante) sin que nadie lo pidiera.

### Paso 36 (2026-09-22, sesión 10) — por qué se resolvió el hueco de "estado → número" sin preguntar

Al releer la decisión 26 completa para diseñar el paso 36 apareció un hueco
real: "el recuento... para los grupos 2 y 3 no se pide un número sino un
estado aproximado" nunca decía a qué valor de `stock_actual` corresponde cada
estado. Antes de inventar una escala nueva se revisó qué columnas ya existen
en `insumos` (`execute_sql` sobre las 10 filas reales) buscando algo que ya
describa "cuánto es un envase lleno" — `consumo_por_compra` lo hace (id 9:
`consumo_por_compra = 10`, un frasco rinde 10 usos; id 10:
`consumo_por_compra = 1`, un frasco = 1 "envase"). Reusarla evita una columna
nueva y es consistente con cómo ya se usa esa misma columna en la fórmula de
compra de la decisión 22.

**No se le preguntó a Dueño los porcentajes exactos** (100/50/20/0%) porque no
hay una segunda opción con un trade-off real que dependa de su gusto — son una
calibración del margen de error que la propia decisión 26 ya acepta ("el error
queda acotado a un uso o dos por envase"), no una decisión de negocio. Quedan
marcados en el plan como ajustables.

**Confirmación de la regla de grupo contra datos reales**, no contra la
descripción de la decisión 26 (que es prosa, no una regla SQL): se corrió
`execute_sql` sobre los 10 insumos con `unidad_consumo`,
`consumo_diario_estimado` y un `count(*)` de `recetas_consumo` por insumo.
Confirmó `unidad_consumo = 'uso'` → grupo 2 (id 9) y
`consumo_diario_estimado IS NULL` → grupo 3 (id 10, sin ninguna receta), sin
necesitar el conteo de recetas para nada — quedó descartado del diseño final
por no aportar nada que las otras dos columnas no dijeran ya.

**Por qué se manda a los dos dentistas del consultorio, no a uno**: es lo
único consistente con que el stock ya es "del consultorio, no del dentista"
(decisión del escalón 1, ver memoria `project_plan_control_de_stock`) — un
solo destinatario sería un punto de falla nuevo que la decisión 25 (todo
derivado de los datos, nada de tablas de sesión) ya evita en el resto de la
etapa. No es una pregunta con trade-off de gustos: mandarlo a uno solo no
tiene ninguna ventaja real sobre mandarlo a los dos.
