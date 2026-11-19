# Control de stock de insumos

## Contexto

Hoy el sistema gestiona la agenda pero no sabe nada de los insumos que esa
agenda consume. Los dentistas no tienen forma de saber cuánto les queda de cada
cosa ni cuándo conviene reponer, y cuando salen a comprar lo hacen de forma
reactiva: se acabaron los guantes, salen por guantes; la semana siguiente se
acaba otra cosa, salen de nuevo. El objetivo es doble: que el stock esté
siempre visible y actualizado, y que el sistema les avise **con anticipación y
agrupado**, para que salgan a comprar la menor cantidad de veces posible
llevándose todo lo que van a necesitar en el corto plazo.

La pieza que hace que esto sea más que una planilla ya está en la base:
`turnos` guarda `tratamiento_id`, así que el sistema sabe qué se va a hacer y
cuándo. Eso permite proyectar el consumo futuro contra la agenda real en vez de
adivinar con un mínimo fijo.

Es una feature del lado dentista (administradores), no del lado paciente.

## Alcance

**Incluido:**

- Modelo de datos de stock en Supabase (insumos, existencias, recetas de
  consumo, movimientos, listas de compra, proveedores) más la tabla
  `consultorios`, que hoy no existe.
- Descuento de stock automático por tratamiento, con un cierre de día por
  WhatsApp donde el dentista confirma asistencia y corrige consumos atípicos.
- Recuento físico periódico para recalibrar el stock teórico contra el real.
- Cálculo de fecha de agotamiento por insumo y generación de la lista de
  compras agrupada por proveedor, el día anterior al día fijo de compras.
- Aviso inmediato fuera del día fijo para insumos marcados como críticos.
- Sub-agente "Stock" nuevo, al que deriva el Asesor Dentista, para consultas y
  confirmaciones por WhatsApp.
- Vista espejo en Google Sheets, de solo lectura, una planilla por consultorio.

**Explícitamente fuera de esta etapa:**

- **Instrumental y equipamiento** (fresas, instrumental rotatorio, repuestos).
  Solo entran consumibles de rotación rápida: es donde el control sirve de
  verdad y donde la carga inicial es manejable. Anotado en
  `futuras mejoras/inventario-completo-y-dashboard.md`.
- **Dashboard web propio.** La vista arranca como planilla espejo. Mismo
  archivo de futuras mejoras.
- **Costos, precios y presupuesto de compra.** El sistema dice qué comprar y
  cuánto, no cuánto sale. Se puede sumar después sin rehacer nada.
- **Pedidos automáticos a proveedores.** El sistema arma la lista, la compra la
  hacen las personas.

## Decisiones (con el porqué)

### 1. El stock vive en Supabase, no en una planilla

Las tablas de stock van en la misma base que el resto del sistema. Una planilla
queda como vista espejo (decisión 12), nunca como fuente de verdad.

**Por qué**: el cálculo central de la feature —cuándo se agota cada insumo—
necesita cruzar existencias contra `turnos` y `tratamientos`. Con una planilla
aparte habría dos fuentes que se desincronizan. Además, dos dentistas del mismo
consultorio operando a la vez sobre una planilla se pisan, y la separación por
consultorio que exige el multi-clínica no se sostiene en un archivo compartido.
El agente ya lee de Supabase con nodos Postgres, así que no agrega infra nueva.

### 2. El stock es del consultorio, no del dentista

Todas las existencias, recetas y listas de compra cuelgan de `consultorio_id`.
Dentista A y Dentista B comparten el stock del consultorio 1; Dentista D tiene el suyo
en el 2.

**Por qué**: es como funciona en la realidad — comparten el mismo armario. Si
el stock fuera por dentista habría que decidir de quién descuenta cada turno y
el número no representaría nada físico. Además es la única forma de que el
multi-clínica funcione sin que una clínica vea el stock de otra.

### 3. Se crea la tabla `consultorios`

Hoy `clientes.consultorio_id` es un entero suelto sin tabla detrás. Se crea
`consultorios` con FK desde `clientes`, y guarda los parámetros configurables
por clínica: día de compras y frecuencia de recuento.

**Por qué**: la feature necesita guardar atributos a nivel consultorio y no hay
dónde ponerlos. Es deuda que ya existía y que esto destapa. Sin la FK tampoco
hay nada que impida que aparezca un `consultorio_id` que no existe, que es
justo lo que pasó con Dentista C (hoy en `NULL`).

### 4. Cada insumo tiene unidad de consumo y unidad de compra

Un insumo guarda en qué unidad se gasta (par, unidad, ml), en qué unidad se
compra (caja, sachet) y cuántas unidades de consumo trae una de compra. El
stock se lleva siempre en unidad de consumo; la lista de compras traduce a
unidad de compra.

**Por qué**: las dos puntas hablan idiomas distintos y forzar una sola obliga a
alguien a hacer la cuenta de cabeza. Si el stock se llevara en cajas, gastar
tres pares sería descontar 0,03 cajas; si la lista dijera "traer 200 pares", el
dentista tiene que dividir por el tamaño de caja parado en el mostrador, que es
exactamente donde se cometen los errores de reposición.

### 5. Las recetas son un kit base por turno más extras por tratamiento

Una receta con `tratamiento_id` en `NULL` es el kit base: lo que se gasta en
cualquier atención (guantes, barbijo, campo, eyector). Las recetas con
`tratamiento_id` cargado suman lo específico de ese tratamiento (anestesia y
aguja en extracción, gel en blanqueamiento). El consumo de un turno es la suma
de las dos.

**Por qué**: los insumos generales se usan en los 9 tratamientos por igual.
Definir nueve recetas completas significa repetir las mismas cuatro o cinco
líneas nueve veces, y que el día que cambie el kit base haya que corregir nueve
lugares sin olvidarse de ninguno. Con esta forma se carga una lista más nueve
líneas cortas.

### 6. Se guarda el historial de movimientos, no solo el saldo

Cada consumo, compra, ajuste y recuento es una fila en `movimientos_stock`, con
autor, fecha y motivo. El saldo actual se mantiene además como columna en
`insumos`, actualizada en la misma operación que inserta el movimiento.

**Por qué**: sin historial, cuando un número no cuadra no hay forma de saber
por qué, y tampoco se puede calcular el consumo real promedio, que es lo que
después afina las estimaciones. Guardar solo el saldo es el error clásico y no
tiene vuelta atrás: la información perdida no se reconstruye. El saldo se
mantiene denormalizado en vez de recalcularse sumando movimientos porque las
consultas de stock son frecuentes y la suma completa del historial se vuelve
cara y frágil con el tiempo.

### 7. El descuento es automático por receta, con cierre de día para corregir

Al final de la jornada el sub-agente le escribe a cada dentista con la lista de
sus turnos del día y le pide confirmar quiénes vinieron y si usó algo fuera de
lo normal. Con esa respuesta se descuenta según la receta más las correcciones.

**Por qué**: las dos alternativas puras fallan. La receta sola se desvía del
real, porque el paciente que no viene no consume nada y porque el consumo varía
entre pacientes. La declaración por paciente es exacta pero tiene tanta
fricción que se abandona a las pocas semanas, y un sistema de stock abandonado
es peor que no tener sistema, porque el número queda viejo y la gente le cree.
El cierre de día resuelve asistencia, descuento y corrección en una sola
interacción diaria en vez de una por paciente.

### 8. Si el dentista no contesta el cierre, se descuenta igual y se marca

Los turnos sin confirmación se descuentan según la receta, con el movimiento
marcado como no confirmado.

**Por qué**: no descontar deja el stock inflado y hace que la alerta de compra
llegue tarde, que es el fallo más caro de los dos. Descontar sin marcar
perdería la pista de qué es dato y qué es supuesto. Con la marca, el recuento
periódico corrige la diferencia y además queda medido qué tan seguido pasa, que
es la señal de si el cierre de día está funcionando.

### 9. Se agregan los estados `atendido` y `ausente` a `turnos`

Hoy `turnos.estado` solo tiene `confirmado`, `cancelado` y `error`. El cierre
de día marca cada turno pasado como `atendido` o `ausente`.

**Por qué**: sin registrar que el turno efectivamente ocurrió, cualquier
descuento automático le está cobrando insumos a pacientes que no vinieron. Es
el hueco que hace inviable la decisión 7. Como beneficio lateral, la clínica
pasa a tener medido su ausentismo, que hoy no sabe.

### 10. El agotamiento se calcula con dos fuentes, no con un mínimo fijo

Para cada insumo se estima el consumo diario tomando **el mayor** entre el
promedio real de los movimientos históricos y el que proyectan los turnos
futuros agendados. Con eso y el stock actual sale la fecha estimada de
agotamiento, y un insumo entra en la lista cuando esa fecha cae dentro de su
ventana de alerta.

**Por qué**: un mínimo fijo no sabe si lo que queda dura dos días o dos meses,
así que o avisa tarde o llena de avisos inútiles. La agenda sola tampoco
alcanza: a tres semanas vista está incompleta, porque la gente saca turno con
pocos días de anticipación, y hay consumo que no viene de turnos. Tomando el
mayor de los dos, la agenda funciona como piso cuando se viene una semana
cargada y el histórico cubre el consumo de base. Al principio no hay historial,
así que arranca con una estimación cargada a mano por insumo y se va afinando
sola a medida que se acumulan movimientos.

### 11. La lista de compras es una sola por consultorio, con estado propio

La lista se genera el día anterior al día fijo de compras, agrupada por
proveedor, e incluye todo lo que se agote dentro de la ventana de
consolidación, no solo lo que ya está en rojo. Se le manda a **todos** los
dentistas del consultorio, pero es una única lista con estado: el primero que
confirma la compra la cierra, y si otro confirma después el bot le avisa que ya
está cargada.

**Por qué**: los dentistas que comparten consultorio salen a comprar juntos, así
que mandarle la lista a los dos es redundancia útil —si uno se olvida el
celular, el otro la tiene—. Pero el stock tiene que sumarse una sola vez, y sin
estado compartido dos confirmaciones duplicarían la entrada. Agrupar por
proveedor es lo que hace que la consolidación sirva: juntar en una lista cosas
que se compran en lugares distintos no ahorra ningún viaje. Y arrastrar lo que
todavía no está crítico pero se agota pronto es justamente lo que reduce la
cantidad de salidas.

### 12. Los insumos críticos pueden avisar fuera del día de compras

Un insumo marcado como crítico —los que frenan la atención si faltan— dispara
aviso inmediato al cruzar su umbral, sin esperar al día fijo.

**Por qué**: el ritmo semanal es lo que permite consolidar, pero quedarse sin
anestesia un martes y enterarse el viernes cancela turnos. La marca de crítico
acota la excepción a los pocos insumos donde el costo de esperar es mayor que
el de una salida extra.

### 13. La vista es una planilla espejo de Google Sheets, de solo lectura

Un paso del cron vuelca el stock a una planilla por consultorio, que los
dentistas abren con un link. La planilla no se edita: las correcciones se piden
por WhatsApp y el bot las registra como ajuste. La sincronización se dispara
por cron y también después de cada movimiento.

**Por qué**: es el mismo patrón que ya usan con el calendario —interactúan por
WhatsApp, miran en otro lado— así que no hay nada nuevo que explicarles. Cuesta
casi nada porque es un nodo más en un flujo que igual hay que escribir, y sobre
todo permite medir si la vista se usa antes de invertir en construir un
dashboard: si nadie la abre, se ahorró el dashboard entero; si la abren todos
los días, ya se sabe qué columnas quieren ver.

La planilla es de solo lectura porque si fuera editable habría dos escritores
sobre el mismo dato sin nada que resuelva el conflicto, y una edición a mano no
deja movimiento registrado, que rompe la decisión 6. El caso de "veo un número
mal y lo corrijo" queda igual de cubierto y con trazabilidad: lo ven en la
planilla, se lo dicen al bot, queda el ajuste con autor y fecha.

### 14. Sub-agente "Stock" separado, no dentro del Asesor Dentista

Se construye un flujo nuevo con su propio prompt. El Asesor Dentista detecta
intención de stock y deriva.

**Por qué**: el prompt del Asesor ya está cerca de los 7.000 tokens, con nueve
pipelines y un plan de recorte abierto justamente porque pesa. Sumarle tres o
cuatro pipelines de stock lo infla alrededor de un tercio y aumenta el riesgo
de que confunda pipelines de agenda con los de stock, que es el tipo de falla
más difícil de diagnosticar. Separarlo sigue el patrón de sub-agentes que el
proyecto ya usa tres veces y deja el prompt nuevo arrancando limpio.

### 15. Se construye por escalones encadenados, sin pausa entre medio

Tres escalones: manual, después descuento automático, después listas. Entre uno
y otro hay un control corto de que lo de abajo funciona, no una pausa de
semanas. La única excepción es el descuento automático, que conviene dejar
correr unos días con uso real antes de encimarle las listas.

**Por qué**: los errores de cada capa fallan distinto. Una unidad mal cargada
—"caja de 100" que en realidad trae 50— hace que el descuento automático
multiplique ese error en cada turno, todos los días, en silencio: cuando se
detecta hay semanas de movimientos mal calculados y no se sabe cuáles corregir.
Un error en el agrupamiento de compras, en cambio, se ve el primer viernes y se
arregla. Los errores de abajo son silenciosos y acumulativos, los de arriba son
visibles y acotados, así que conviene que la capa de datos pase por manos
humanas antes de automatizar encima. El segundo motivo es práctico: la carga
inicial depende de los dentistas, no del desarrollo, así que ponerla primero
libera el cuello de botella mientras se construye el resto en paralelo.

### 16. Se arranca con inventario ficticio, se reemplaza cuando lleguen los datos reales

La migración se aplica ya, sin esperar a los dentistas: no depende de ellos,
son tablas nuevas. Para poder construir y probar los escalones 1 y 2 de punta
a punta mientras se espera la respuesta, se carga un set de insumos típicos de
consultorio dental con valores inventados (guantes, barbijos, anestesia,
gasas...). Cuando lleguen las respuestas reales (`3-info-necesaria-del-dueno.md`
sección 3), se pisan las mismas filas — mismo `id`, mismo esquema, un `UPDATE`
en vez de rediseñar nada.

**Por qué**: es la misma lógica de la decisión 15 un paso más allá — ni
siquiera hace falta esperar la carga real para probar que las consultas, el
sub-agente y el prompt funcionan. El riesgo es bajo porque el modelo de datos
ya está cerrado: los ficticios pueblan filas, no cambian columnas ni tipos.
Lo que sí queda condicionado: el escalón 3 (cálculo de agotamiento y lista de
compras agrupada) depende de que las unidades y el consumo se parezcan a la
realidad, así que esas pruebas no cuentan como válidas hasta reemplazar por
datos reales — se re-verifican con ellos antes de confiar en las alertas.

## Nodos, parámetros, credenciales y servicios definidos

El detalle nodo por nodo de n8n se define al abrir cada escalón, en modo
profesor. Acá queda el modelo de datos completo, que es transversal a los tres
y es lo primero que hay que crear.

### Servicio: Supabase — migración del escalón 1

**Tabla nueva: `consultorios`**

```sql
CREATE TABLE consultorios (
  id                   serial PRIMARY KEY,
  nombre               text NOT NULL,
  dia_compras          smallint,
  frecuencia_recuento  text NOT NULL DEFAULT 'mensual',
  created_at           timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT consultorios_frecuencia_chk
    CHECK (frecuencia_recuento IN ('mensual','semanal')),
  CONSTRAINT consultorios_dia_chk
    CHECK (dia_compras BETWEEN 1 AND 7)
);

-- Sembrar los dos consultorios que ya están en uso antes de agregar la FK.
INSERT INTO consultorios (id, nombre) VALUES (1, 'Consultorio 1'), (2, 'Consultorio 2');
SELECT setval('consultorios_id_seq', (SELECT MAX(id) FROM consultorios));

ALTER TABLE clientes
  ADD CONSTRAINT clientes_consultorio_fk
  FOREIGN KEY (consultorio_id) REFERENCES consultorios(id);
```

`dia_compras` usa ISO (1 = lunes, 7 = domingo). Queda en `NULL` hasta que los
dentistas confirmen qué día compran. **Eliminada el 2026-09-22 (decisión 31)**:
la reemplazan `proxima_compra` + `dias_entre_compras`.

**Tabla nueva: `proveedores`**

```sql
CREATE TABLE proveedores (
  id              bigserial PRIMARY KEY,
  consultorio_id  integer NOT NULL REFERENCES consultorios(id),
  nombre          text NOT NULL
);
```

**Tabla nueva: `insumos`**

```sql
CREATE TABLE insumos (
  id                       bigserial PRIMARY KEY,
  consultorio_id           integer NOT NULL REFERENCES consultorios(id),
  nombre                   text NOT NULL,
  unidad_consumo           text NOT NULL,
  unidad_compra            text NOT NULL,
  consumo_por_compra       numeric NOT NULL CHECK (consumo_por_compra > 0),
  proveedor_id             bigint REFERENCES proveedores(id),
  es_critico               boolean NOT NULL DEFAULT false,
  stock_actual             numeric NOT NULL DEFAULT 0,
  consumo_diario_estimado  numeric,
  dias_alerta              integer NOT NULL DEFAULT 14,
  activo                   boolean NOT NULL DEFAULT true,
  created_at               timestamptz NOT NULL DEFAULT now(),
  updated_at               timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX insumos_consultorio_idx ON insumos (consultorio_id) WHERE activo;
```

`stock_actual` y `consumo_diario_estimado` van siempre en unidad de consumo.
`consumo_por_compra` es cuántas unidades de consumo trae una de compra (una
caja de 100 pares → `100`). `dias_alerta` es la ventana de anticipación: el
insumo entra en la lista cuando se agota dentro de esos días.

**Tabla nueva: `recetas_consumo`**

```sql
CREATE TABLE recetas_consumo (
  id              bigserial PRIMARY KEY,
  consultorio_id  integer NOT NULL REFERENCES consultorios(id),
  tratamiento_id  bigint REFERENCES tratamientos(id),
  insumo_id       bigint NOT NULL REFERENCES insumos(id),
  cantidad        numeric NOT NULL CHECK (cantidad > 0)
);

CREATE UNIQUE INDEX recetas_kit_base_uq
  ON recetas_consumo (consultorio_id, insumo_id)
  WHERE tratamiento_id IS NULL;

CREATE UNIQUE INDEX recetas_tratamiento_uq
  ON recetas_consumo (consultorio_id, tratamiento_id, insumo_id)
  WHERE tratamiento_id IS NOT NULL;
```

`tratamiento_id IS NULL` es el kit base que aplica a cualquier turno. Los dos
índices parciales evitan cargar el mismo insumo dos veces en la misma receta
(Postgres no aplica un índice único común cuando la columna admite `NULL`).

**Tabla nueva: `movimientos_stock`**

```sql
CREATE TABLE movimientos_stock (
  id           bigserial PRIMARY KEY,
  insumo_id    bigint NOT NULL REFERENCES insumos(id),
  tipo         text NOT NULL,
  cantidad     numeric NOT NULL,
  turno_id     bigint REFERENCES turnos(id),
  dentista_id  bigint REFERENCES clientes(id),
  confirmado   boolean NOT NULL DEFAULT true,
  nota         text,
  created_at   timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT movimientos_tipo_chk
    CHECK (tipo IN ('consumo','compra','ajuste','recuento'))
);

CREATE INDEX movimientos_insumo_fecha_idx ON movimientos_stock (insumo_id, created_at DESC);
CREATE UNIQUE INDEX movimientos_turno_insumo_uq
  ON movimientos_stock (turno_id, insumo_id)
  WHERE tipo = 'consumo' AND turno_id IS NOT NULL;
```

`cantidad` va en unidad de consumo y con signo: negativa para salidas
(`consumo`), positiva para entradas (`compra`). `ajuste` y `recuento` pueden ir
en cualquiera de los dos sentidos. El índice único sobre `(turno_id, insumo_id)`
es la protección contra el doble descuento: si el cierre de día se corre dos
veces sobre el mismo turno, el segundo intento falla en vez de descontar de
nuevo.

**Tablas nuevas: `listas_compra` y `listas_compra_items`**

```sql
CREATE TABLE listas_compra (
  id              bigserial PRIMARY KEY,
  consultorio_id  integer NOT NULL REFERENCES consultorios(id),
  proveedor_id    bigint REFERENCES proveedores(id),
  estado          text NOT NULL DEFAULT 'pendiente',
  motivo          text NOT NULL,
  confirmada_por  bigint REFERENCES clientes(id),
  created_at      timestamptz NOT NULL DEFAULT now(),
  confirmada_at   timestamptz,
  CONSTRAINT listas_estado_chk CHECK (estado IN ('pendiente','comprada','vencida')),
  CONSTRAINT listas_motivo_chk CHECK (motivo IN ('semanal','critico'))
);

CREATE UNIQUE INDEX listas_una_pendiente_uq
  ON listas_compra (consultorio_id, proveedor_id)
  WHERE estado = 'pendiente';

CREATE TABLE listas_compra_items (
  id                    bigserial PRIMARY KEY,
  lista_id              bigint NOT NULL REFERENCES listas_compra(id) ON DELETE CASCADE,
  insumo_id             bigint NOT NULL REFERENCES insumos(id),
  cantidad_sugerida     numeric NOT NULL,
  cantidad_recibida     numeric
);
```

`cantidad_sugerida` va en **unidad de compra** (cajas), que es lo que se le
muestra al dentista. `cantidad_recibida` queda en `NULL` hasta que confirman, y
se llena con lo que realmente trajeron si difiere de lo sugerido. El índice
único garantiza una sola lista pendiente por proveedor y consultorio a la vez,
que es lo que implementa el "el primero que confirma la cierra" de la decisión
11.

**Cambio sobre tabla existente: `turnos` — ✅ aplicado 2026-09-14**

```sql
-- Verificado por MCP (2026-09-14): el CHECK real de turnos.estado es
-- CHECK (estado = ANY (ARRAY['confirmado','cancelado','reagendado','error'])).
-- El SQL original de este plan se olvidaba de 'reagendado' — lo hubiera roto.
ALTER TABLE turnos DROP CONSTRAINT IF EXISTS turnos_estado_check;
ALTER TABLE turnos ADD CONSTRAINT turnos_estado_check
  CHECK (estado IN ('confirmado','cancelado','reagendado','error','atendido','ausente'));
```

**Riesgo a revisar antes de aplicar**: hay flujos que filtran por
`estado = 'confirmado'`. Los turnos pasados van a pasar a `atendido` o
`ausente`, así que hay que confirmar que ninguna consulta que dependa de
`confirmado` mire hacia atrás en el tiempo. Las de agenda miran a futuro y no
deberían verse afectadas, pero se verifica antes de la migración.

**Estado (2026-09-14)**: aplicado, con confirmación explícita de Dueño (el
clasificador de auto mode lo había bloqueado como "Production Deploy" en el
primer intento). Verificado con `pg_get_constraintdef`: el CHECK real ahora
es `estado = ANY (ARRAY['confirmado','cancelado','reagendado','error',
'atendido','ausente'])`.

Se revisaron por n8n-mcp las 13 consultas activas que filtran
`estado = 'confirmado'` en 12 workflows (`Consultar agenda propia`,
`Consultar mis turnos`, `Detectar turnos afectados`, `Cancelar turno` ×2,
`Reagendar turno` ×2, `Consultar disponibilidad`, `Revalidar slot libre` en
`Agendar turno` ×2, `Vencer renegociaciones`, `Sincronizar turno con
Calendar`). Ninguna se rompe:

- Las que consultan agenda (`Consultar agenda propia`, `Consultar mis
  turnos`) ya filtran `(fecha + hora_inicio) > now()` además del estado — no
  dependen de que un turno pasado siga en `confirmado`.
- Las de disponibilidad/slot chequean una fecha/hora puntual que en la
  práctica siempre es la de un turno a agendar, o sea futura.
- `Cancelar turno` y `Reagendar turno` (ambos lados) no filtran por fecha,
  pero es lo correcto: cuando exista el cierre de día (escalón 2, todavía sin
  construir) y un turno pasado quede `atendido`/`ausente`, que estos flujos
  dejen de encontrarlo es el comportamiento deseado — no pasa nada hoy porque
  nada escribe esos valores todavía.
- El `ALTER` es puramente aditivo al CHECK (agrega valores, no saca
  ninguno), así que no cambia el resultado de ninguna consulta existente por
  sí solo.

La única inactiva (`Limpieza de turnos sin calendario`) no corre y no aplica.

### Servicio: Google Sheets

Una planilla por consultorio, de solo lectura para los dentistas. Requiere
credencial OAuth2 de Google Sheets en n8n (la de Calendar no sirve, es otro
scope). Aplica lo mismo que ya está anotado en
`futuras mejoras/google-oauth-produccion.md` sobre el estado de publicación de
la app de Google.

Columnas de la planilla: insumo, cuánto queda (en unidad de consumo), cuántos
días dura, fecha estimada de agotamiento, si está en zona de alerta, dónde se
compra y cuándo fue el último movimiento.

### Semilla ficticia — decisión 16, reemplazar cuando lleguen los datos reales

Insumos típicos de consultorio dental, con unidades y cantidades inventadas
(no preguntar a los dentistas por esto — es solo para poder construir y
probar). Cubre kit base + un extra por cada tipo de tratamiento que consume
algo distinto (extracción, blanqueamiento, conducto).

```sql
-- Un proveedor ficticio por consultorio, para poder probar el agrupamiento.
INSERT INTO proveedores (consultorio_id, nombre) VALUES
  (1, 'Proveedor ficticio 1'),
  (2, 'Proveedor ficticio 2');

-- Insumos: unidad_consumo / unidad_compra / consumo_por_compra ficticios.
INSERT INTO insumos
  (consultorio_id, nombre, unidad_consumo, unidad_compra, consumo_por_compra, proveedor_id, es_critico, stock_actual, consumo_diario_estimado, dias_alerta)
VALUES
  (1, 'Guantes de nitrilo', 'par',    'caja',    100, 1, true,  400, 12, 14),
  (1, 'Barbijos',           'unidad', 'caja',    50,  1, true,  200, 8,  14),
  (1, 'Campos descartables','unidad', 'paquete', 100, 1, false, 300, 10, 14),
  (1, 'Eyectores',          'unidad', 'bolsa',   100, 1, false, 250, 15, 14),
  (1, 'Anestesia (carpule)','unidad', 'caja',    50,  1, true,  80,  3,  14),
  (1, 'Agujas dentales',    'unidad', 'caja',    100, 1, false, 150, 3,  14),
  (1, 'Gel de blanqueamiento','ml',   'jeringa', 3,   1, false, 30,  1,  14),
  (1, 'Hipoclorito de sodio','ml',    'frasco',  500, 1, false, 1000,20, 14);

-- Kit base: tratamiento_id NULL, aplica a cualquier turno.
INSERT INTO recetas_consumo (consultorio_id, tratamiento_id, insumo_id, cantidad)
SELECT 1, NULL, id, cantidad FROM (VALUES
  ('Guantes de nitrilo', 1),
  ('Barbijos', 1),
  ('Campos descartables', 1),
  ('Eyectores', 2)
) AS kit(nombre, cantidad)
JOIN insumos ON insumos.nombre = kit.nombre AND insumos.consultorio_id = 1;

-- Extras por tratamiento (ajustar tratamiento_id a los ids reales de la tabla tratamientos).
INSERT INTO recetas_consumo (consultorio_id, tratamiento_id, insumo_id, cantidad)
SELECT 1, t.id, i.id, x.cantidad FROM (VALUES
  ('Extracciones', 'Anestesia (carpule)', 1),
  ('Extracciones', 'Agujas dentales', 1),
  ('Blanqueamientos', 'Gel de blanqueamiento', 2),
  ('Tratamientos de conducto', 'Hipoclorito de sodio', 10)
) AS x(tratamiento, insumo, cantidad)
JOIN tratamientos t ON t.nombre = x.tratamiento
JOIN insumos i ON i.nombre = x.insumo AND i.consultorio_id = 1;
```

Mismo patrón para `consultorio_id = 2` (Dentista D) si conviene probar también el
aislamiento entre consultorios — no hace falta cargarlo completo, alcanza con
uno o dos insumos para verificar que no se cruzan.

**Al reemplazar por datos reales**: `UPDATE` sobre las mismas filas
(`unidad_consumo`, `unidad_compra`, `consumo_por_compra`, `stock_actual`,
`consumo_diario_estimado`, `es_critico`, `proveedor_id`), no `DELETE` +
`INSERT` — así no se pierden los `movimientos_stock` que ya se hayan generado
en las pruebas contra esos insumos.

## Próximos pasos

### Antes de escribir una línea — datos de los dentistas

🟡 **Parcial (2026-09-20)**: los dentistas ya pasaron su lista de stock. Falta
volcarla y ver qué puntos de esta lista cubre — ver "Datos que faltan" en la
Etapa 2, al final de este archivo. Lo que sigue abierto se registra en
`today's plan/plan maestro de mejora/3-info-necesaria-del-dueno.md`.

Es el cuello de botella real y no depende del desarrollo. Conviene dispararlo
ya.

1. Lista de consumibles, con unidad de consumo, unidad de compra y cuántas
   unidades de consumo trae cada paquete.
2. Cuánto tienen hoy de cada uno.
3. El kit base por turno, y los extras de cada uno de los 9 tratamientos.
4. Dónde compran cada cosa: un solo lugar o varios.
5. Qué día de la semana hacen las compras.
6. Recuento mensual o semanal, cuál les resulta más cómodo.
7. Cuáles insumos son críticos (si faltan, no pueden atender).
8. Cuánto les dura cada insumo, a ojo, para sembrar `consumo_diario_estimado`
   antes de tener historial.
9. Confirmar que Dentista A y Dentista B efectivamente compran juntos.
10. Cargar el `consultorio_id` de Dentista C, que hoy está en `NULL`.

### Escalón 1 — manual ✅ CERRADO end-to-end (2026-09-16)

Modelo de datos + los 2 sub-workflows + el sub-agente "Stock" + la derivación
desde Asesor Dentista, todo probado por WhatsApp real. El único paso que no se
hizo es el 17 (planilla espejo), que pasó a la Etapa 2 de este archivo.

11. ✅ Verificado por n8n-mcp (2026-09-14): ninguna consulta activa se rompe.
12. ✅ Aplicada la migración de las 7 tablas nuevas + FK `clientes` →
    `consultorios`, el 2026-09-14. El `ALTER` sobre `turnos` quedó afuera,
    ver paso 11.
13. ✅ Cargada la semilla ficticia (decisión 16) para el consultorio 1, el
    2026-09-14: 1 proveedor, 8 insumos, kit base + extras de Extracciones/
    Blanqueamientos/Conducto. Reemplazar por el inventario y las recetas
    reales apenas lleguen las respuestas de los dentistas (mismas filas,
    `UPDATE`). Consultorio 2 (Dentista D) sigue sin datos, ni ficticios.
14. ✅ Construido el sub-workflow de lectura de stock, "Consultar stock"
    (`BcSkTYcF7NFZAuyK`) — consulta por insumo y listado completo del
    consultorio, con el patrón de envelope explícito para que "sin resultados"
    nunca llegue como error del agente. Probado 09-15.
15. ✅ Construido el sub-workflow de ajuste manual, "Ajustar stock"
    (`EDgQdsBlFBtw5kWW`) — registra el movimiento de tipo `ajuste` y actualiza
    `stock_actual` en la misma operación. Probado 09-15 (los casos `ok`,
    `no_encontrado` y `ambiguo`).
16. ✅ Construido el flujo "Stock" con su prompt y enganchada la derivación
    desde el Asesor Dentista.
    - ✅ Prompt v1 escrito (2026-09-15): `prompt de agentes/stock/prompt-stock.md`.
      Cubre consultar/ajustar stock, patrón híbrido igual a los otros 3
      prompts.
    - ✅ Workflow "Stock" construido en n8n (2026-09-16, `p3z8kXAtFMURi26C`,
      activo) — a mano por Dueño en modo profesor, nodo por nodo (no JSON
      pegado, ver `feedback_modo_profesor_no_dar_json_pegar`): trigger `When
      Executed by Another Workflow` (`dentista_id`, `nombre`, `chatInput`,
      `conversationId`, sin `contextoTemporal`/`rol`) + `AI Agent` (modelo
      `gpt-5.6-terra`, `reasoningEffort: low`, mismo patrón que "Asesor
      dentista") + `OpenAI Chat Model` + `Postgres Chat Memory` (`sessionKey
      = conversationId`, `contextWindowLength: 15`) + tools "Call 'Consultar
      stock'"/"Call 'Ajustar stock'" apuntando a
      `BcSkTYcF7NFZAuyK`/`EDgQdsBlFBtw5kWW` con `dentista_id` fijo. Sin nodos
      de envío de mensaje — igual que "Asesor dentista", devuelve `output`
      directo a quien lo llame.
      **Bug real encontrado y corregido**: el `AI Agent` quedó con "Source
      for Prompt (User Message)" en su default ("Connected Chat Trigger
      Node"), que espera un Chat Trigger inexistente acá (el trigger es
      "When Executed by Another Workflow") — el agente no iba a recibir
      ningún input. Corregido a "Define below" + `{{ $json.chatInput }}`.
      Verificado por MCP (estructura, parámetros, `n8n_validate_workflow`:
      `valid: true`, 0 errores).
      **Probado suelto, 4/4 ✅ (2026-09-16)**: consulta puntual, listado
      completo, insumo inexistente y ajuste con confirmación, cada uno
      corrido a mano desde el panel de test de n8n y cruzado contra Supabase
      por `execute_sql` — sin alucinaciones en ningún caso (cantidades,
      críticos, y el movimiento/stock del ajuste coinciden exacto con la
      base). Falta el retest end-to-end por WhatsApp, que espera a que esté
      enganchada la derivación desde Asesor Dentista (paso siguiente).
    - ✅ Derivación desde "Asesor dentista" diseñada, implementada y pegada
      (2026-09-16): `prompt-asesor-dentista.md` v19 — pipeline 7 nuevo
      ("Derivar a Stock", sentinel `DERIVAR_STOCK`, mismo mecanismo que
      `NO_RESPONDER`). En `ATCmt3cnHKezcwZw`: nodos `If: ¿deriva a stock?` +
      `Call 'Stock'` (ejecución directa `n8n-nodes-base.executeWorkflow`,
      `workflowId = p3z8kXAtFMURi26C`, inputs mapeados desde `When Executed
      by Another Workflow`, no desde el `AI Agent`) conectados a la salida
      del `AI Agent`. System Message v19 completo (incluye v13-v18, que
      estaban bloqueadas por la infraestructura de v15/v18 — ambas
      confirmadas ya aplicadas) pegado y releído por MCP, byte a byte igual
      al archivo. `n8n_validate_workflow`: 0 errores reales.
      **✅ Retest end-to-end por WhatsApp real, 4/4 (2026-09-16)**: como
      Dentista A (`dentista_id 9`) — consulta puntual, listado completo (8/8
      insumos, 3 críticos), ajuste real con confirmación (`stock_actual`
      340→335, con su fila en `movimientos_stock` y `nota: rotura`) e insumo
      inexistente respondido sin "error del sistema". Cruzado con
      `n8n_executions` (ejec. 8369-8392) y Supabase, sin alucinaciones.
      En el camino salió un bug real ya corregido: `If: ¿deriva a stock?`
      tenía solo la salida `true` cableada, así que la rama normal (cualquier
      pipeline que no sea derivar a stock) moría sin nodo terminal y tiraba
      "The workflow did not return a response".
      Nota de diseño (changelog v19): el sentinel duplica un turno en la
      memoria compartida (mismo `conversationId` que Cerebro), aceptado
      igual que ya lo está para `NO_RESPONDER`.
17. ⬆️ Armar la planilla espejo y el flujo de sincronización. **Movido a la
    Etapa 2** — se hace después del descuento automático, porque depende de una
    credencial de Google que puede trabarse y no tiene por qué frenar al resto
    (ver decisión 17).

### Escalón 2 — descuento automático

⬆️ **Los pasos 18 a 22 quedan reemplazados por los pasos 31 a 37 de la Etapa
2**, que los desarrollan con las decisiones que faltaban (formato del cierre de
día, hora de disparo, cómo se pide el recuento). Se dejan acá como referencia
del alcance original.

18. Cron de cierre de día: junta los turnos pasados sin resolver de cada
    dentista y le manda el mensaje de confirmación.
19. Procesamiento de la respuesta: marca `atendido` / `ausente`, aplica las
    recetas, registra los movimientos y actualiza saldos.
20. Barrido de turnos sin confirmar: descuenta con `confirmado = false`.
21. Cron de recuento según `frecuencia_recuento` del consultorio, y
    procesamiento de la respuesta como movimiento de tipo `recuento`.
22. Dejarlo correr unos días con uso real antes de seguir.

### Escalón 3 — listas de compra

⬆️ **Los pasos 23 a 26 quedan reemplazados por los pasos 40 a 43 de la Etapa
2**, que agregan lo que faltaba: la fórmula de cuánto comprar y cómo se
confirma la compra. Se dejan acá como referencia del alcance original.

23. Cálculo diario de fecha de agotamiento por insumo, tomando el mayor entre
    consumo histórico y proyección de la agenda.
24. Generación de la lista agrupada por proveedor el día previo a
    `dia_compras`, y envío a todos los dentistas del consultorio.
25. Confirmación de compra: cierra la lista, registra los movimientos de
    entrada y avisa al resto que ya está cargada.
26. Alerta inmediata para insumos críticos fuera del día fijo.

### Cierre

27. Notas de nodo, índice y node-list de cada flujo nuevo, según el paso 6 del
    flujo de trabajo de `AGENTS.md`.

## Verificación

**Modelo de datos**

- Insertar dos recetas de kit base con el mismo insumo y consultorio: la
  segunda tiene que fallar por el índice único.
- Insertar dos movimientos de tipo `consumo` para el mismo turno e insumo: el
  segundo tiene que fallar. Es la protección contra el doble descuento.
- Intentar crear una segunda lista `pendiente` para el mismo consultorio y
  proveedor: tiene que fallar.
- Después de la migración, correr las consultas de agenda existentes y
  confirmar que devuelven lo mismo que antes.

**Escalón 1** — ✅ corrido 4/4 por WhatsApp real el 2026-09-16

- ✅ Como dentista, preguntar por un insumo puntual y por el listado completo.
  Las cantidades tienen que coincidir con lo cargado.
- ✅ Consultar un insumo que no existe: el bot responde que no lo encuentra,
  nunca "error del sistema". Cruzar con `n8n_executions` que el sub-workflow
  termina en `success`.
- ⬜ Como dentista del consultorio 2, confirmar que no aparece ningún insumo
  del consultorio 1. **No corrido**: el consultorio 2 no tiene ni una fila
  cargada, así que la prueba no distingue "aísla bien" de "no hay nada". Se
  corre cuando Dentista D pase su inventario (decisión 24).
- ✅ Hacer un ajuste por WhatsApp y verificar que queda el movimiento con autor
  y fecha y que `stock_actual` cambió. La parte de la planilla queda para la
  Etapa 2, que es donde se construye.

**Escalón 2**

- Día con turnos de tratamientos distintos: confirmar todos presentes y
  verificar que el descuento es kit base más extras, por turno.
- Marcar un paciente como ausente: ese turno no genera ningún movimiento y
  queda en `ausente`.
- Declarar un consumo atípico ("usé 4 pares de guantes") y verificar que pisa a
  la receta solo para ese turno.
- No contestar el cierre: al día siguiente los movimientos existen con
  `confirmado = false` y los turnos quedan en `atendido`.
- Recuento con una diferencia deliberada: el ajuste queda registrado como
  `recuento` y el saldo pasa a ser el contado.

**Escalón 3**

- Insumo que se agota dentro de su ventana: aparece en la lista del día previo
  a `dia_compras`, con la cantidad en unidad de compra.
- Insumo del mismo proveedor que se agota un poco más adelante: tiene que
  aparecer arrastrado en la misma lista.
- Insumo de otro proveedor: tiene que salir en una lista separada.
- Confirmar la compra desde un dentista y verificar que el stock sumó una sola
  vez. Confirmar después desde el otro: el bot avisa que ya está cargada y no
  vuelve a sumar.
- Confirmar una cantidad distinta a la sugerida y verificar que entra la real.
- Insumo crítico bajo umbral un día que no es el de compras: avisa igual.
  Repetir con uno no crítico: tiene que esperar.
- Semana con agenda cargada de un tratamiento pesado: la fecha de agotamiento
  de sus insumos se adelanta respecto de la que daría el histórico solo.

---

# Etapa 2 — datos reales, descuento automático, planilla y listas de compra (2026-09-20)

## Contexto de esta etapa

El escalón 1 quedó cerrado y probado end-to-end: un dentista puede preguntar
cuánto le queda de algo y corregirlo a mano por WhatsApp. Lo que todavía no
existe es justamente lo que hace que la feature valga la pena: el stock no se
descuenta solo, no hay dónde mirarlo de un vistazo, y nadie avisa cuándo hay
que comprar. Encima el inventario cargado sigue siendo la semilla ficticia del
09-14, y los dentistas ya pasaron su lista real.

Esta etapa cubre el reemplazo de esos datos, la planilla espejo (paso 17), el
escalón 2 (descuento automático) y el escalón 3 (listas de compra). Con eso se
cierra el objetivo original: que salgan a comprar la menor cantidad de veces
posible, llevándose todo lo que van a necesitar pronto.

Queda fuera la documentación de nodo/index/node-list (paso 27), que se hace
después.

## Decisiones (con el porqué)

Siguen la numeración del plan: la última del diseño original es la 16.

### 17. Primero los datos reales, después automatizar encima

El orden es: reemplazar la semilla ficticia por el inventario real → descuento
automático → planilla espejo → listas de compra.

**Por qué**: es la decisión 15 aplicada a esta etapa. Una unidad mal cargada
—una caja que dice 100 y trae 50— se multiplica en cada turno, todos los días,
en silencio: cuando se detecta hay semanas de movimientos mal calculados y no
se sabe cuáles corregir. La planilla va después del descuento porque depende de
una credencial de Google que puede trabarse, y no tiene por qué frenar al
resto — es lo único de esta etapa que no bloquea a nada más.

> **Ajustada el 2026-09-20 por la decisión 28.** El riesgo que justifica esta
> decisión aplica a un sistema *corriendo en producción* sobre datos mal
> cargados, no a construirlo y probarlo. El orden vigente es: construir el
> descuento automático contra la semilla ficticia → cortar a los datos reales
> → recién ahí prender los crons → pausa de uso real (paso 37). Lo que se
> conserva de esta decisión es lo esencial: nada automático le escribe a los
> dentistas reales hasta que los datos sean los reales.

### 18. La planilla espejo va en Google Sheets, no en Excel

**Por qué**: n8n tiene nodo nativo, se comparte por link y es el mismo
ecosistema que Calendar, que es el patrón que los dentistas ya tienen
incorporado (gestionan por WhatsApp, miran en Google). Excel obligaría a montar
Microsoft 365 con OneDrive o SharePoint, que es infraestructura nueva para el
proyecto entero a cambio de nada. El costo real de Sheets es una credencial
OAuth2 nueva —la de Calendar no sirve, es otro scope— y arrastra lo anotado en
`futuras mejoras/google-oauth-produccion.md` sobre la publicación de la app.

### 19. El cierre de día se contesta por excepción

El bot manda los turnos del día y el dentista solo aclara lo que se salió de lo
normal ("faltó Juan", "usé 2 anestesias en la extracción"). Un "vinieron todos"
aplica las recetas tal cual.

**Por qué**: la fricción es el modo de falla dominante, no la imprecisión — es
lo que ya hizo descartar la declaración por paciente en la decisión 7.
Preguntar turno por turno son cinco o seis idas y vueltas por día, y
reintroduce exactamente el problema que el cierre de día vino a resolver.
Contestar solo las excepciones hace que un día normal se despache con un
mensaje de dos palabras, que es la única forma de que lo sigan haciendo en la
semana cuatro.

### 20. La hora del cierre de día es fija y vive en `consultorios`

Columna nueva `hora_cierre_dia`. El cron corre a esa hora y le escribe a cada
dentista que haya tenido turnos ese día. El que no tuvo turnos no recibe nada.

**Por qué**: el cierre de día solo funciona si se vuelve costumbre, y una
costumbre necesita una hora estable. Calcularla desde el fin del último turno
suena más inteligente pero llega a una hora distinta cada día, y se adelanta
justo los días en que agregan un turno tarde — que son los días en que más se
atrasan. Que la hora viva en `consultorios` y no fija en el flujo es lo mismo
que ya se hace con `dia_compras` y `frecuencia_recuento`: sin eso el
multi-clínica no se sostiene.

### 21. El recuento físico se pide entero, no por tandas

El bot manda la lista completa de insumos con la `frecuencia_recuento` del
consultorio, y el dentista contesta los números contados.

**Por qué**: es lo único que el modelo de datos ya soporta —una frecuencia por
consultorio— y las alternativas piden columnas nuevas de grupo de rotación y
última fecha contada por insumo. Con un inventario chico, contar todo es un
rato una vez por mes. Y el riesgo real no es que el conteo sea largo sino que
no lo hagan: la rotación no ataca eso, lo empeora, porque si se saltean una
tanda el sistema no puede distinguir "la saltearon" de "todavía no le tocaba".

Contar los críticos más seguido que el resto se descartó porque concentra el
esfuerzo por el eje equivocado: que un insumo sea crítico dice qué tan caro es
quedarse sin él, no qué tan rápido se desvía su número. Lo que desvía el stock
teórico son los descuentos sin confirmar y el consumo atípico, y eso le pega a
todos los insumos por igual.

Si aparece fricción, la salida es bajar la frecuencia (de semanal a mensual),
no partir el conteo.

### 22. La cantidad a comprar cubre hasta la compra siguiente, más un colchón

Fórmula por insumo, toda en unidad de consumo hasta el último paso:

```
consumo_diario    = max(promedio histórico, proyección de la agenda)   [decisión 10]
stock_al_comprar  = stock_actual - consumo_diario * días hasta la próxima compra   [decisión 31]
cobertura         = días entre compras + consultorios.dias_colchon_compra
faltante          = consumo_diario * cobertura - stock_al_comprar
cantidad_sugerida = ceil(faltante / insumos.consumo_por_compra)        [unidad de compra]
```

**Por qué**: el diseño original definía *cuándo* comprar pero nunca *cuánto*, y
eso es lo que decide si consolidar sirve de algo. Comprar una caja de cada cosa
en alerta es simple pero ciego: el sistema no sabe si esa caja dura dos semanas
o dos meses, así que sobra de unas cosas, falta de otras, y se vuelve a salir
antes de tiempo. Un nivel objetivo por insumo sería predecible, pero es un dato
más que los dentistas tienen que definir uno por uno y que queda viejo apenas
cambia el ritmo de trabajo. La cobertura calculada reusa el `consumo_diario`
que el escalón 3 ya necesita para saber cuándo avisar, así que no agrega
ninguna fuente de datos nueva.

El redondeo hacia arriba a unidad de compra no es opcional: nadie compra media
caja, y redondear hacia abajo deja el insumo corto justo hasta la próxima
salida, que es el error que la feature entera viene a evitar.

`dias_colchon_compra` va como columna de `consultorios` con default 7, no como
constante en el flujo, por el mismo motivo que la hora de cierre.

### 23. La compra se confirma con "compré todo" más las excepciones

El dentista contesta que compró y solo aclara lo que difiere ("no había gasas",
"de guantes traje 2 cajas"). El resto entra con la cantidad sugerida, y lo que
difiere queda en `cantidad_recibida`.

**Por qué**: es el mismo patrón que el cierre de día (decisión 19), así que es
una sola forma de hablarle al bot que aprenden una vez en vez de dos. Preguntar
ítem por ítem es una ida y vuelta por producto, parado en el auto después de
comprar, que es exactamente donde se abandona. Confirmar sin permitir corregir
sería más simple todavía, pero mete errores en el stock que nadie nota hasta el
recuento siguiente.

### 24. Esta etapa es solo para el consultorio 1

Dentista A y Dentista B. El consultorio 2 (Dentista D) no tiene ni una fila cargada y
se suma cuando pase su inventario.

**Por qué**: es donde están los datos y donde ya se probó todo. No debilita el
multi-clínica, porque el aislamiento se sigue ejercitando igual — cada consulta
filtra por `consultorio_id` de punta a punta, tenga el consultorio 2 datos o
no. Lo que sí queda pendiente es *verificarlo*: la prueba de aislamiento del
escalón 1 no se puede correr hasta que haya insumos del otro lado.

### 25. El estado del cierre y del recuento se deriva de los datos, no se guarda

No hay tabla de "sesión de cierre" ni de "recuento pendiente". Los turnos
pendientes de cerrar son los que están en `confirmado` con fecha pasada; el
recuento está vencido cuando el último `movimientos_stock` de tipo `recuento`
del consultorio es más viejo que su `frecuencia_recuento`. El sub-agente
"Stock" los consulta con herramientas nuevas cuando llega la respuesta del
dentista.

**Por qué**: una tabla de sesión es un segundo estado que hay que mantener
sincronizado con `turnos` y con `movimientos_stock`, y que se desincroniza
apenas alguien cancela un turno o hace un ajuste a mano en el medio.
Derivándolo, la respuesta del dentista puede llegar tarde, fuera de orden o dos
veces sin que nada quede inconsistente — el índice único
`(turno_id, insumo_id)` ya es la protección contra el doble descuento, y no
hace falta nada más.

## Cambios de esquema

Migración chica, sobre una tabla que ya existe:

```sql
ALTER TABLE consultorios
  ADD COLUMN hora_cierre_dia      time,
  ADD COLUMN dias_colchon_compra  smallint NOT NULL DEFAULT 7;
```

`hora_cierre_dia` queda en `NULL` hasta que los dentistas confirmen a qué hora
les conviene; mientras esté en `NULL`, el cron no le escribe a ese consultorio.

**Regla heredada, no olvidar**: cualquier tabla nueva que se cree en esta etapa
necesita además `GRANT USAGE, SELECT ON SEQUENCE <tabla>_id_seq TO n8n_app`.
No viene incluido en el grant de tabla y ya rompió una vez
(`permission denied for sequence movimientos_stock_id_seq`, 2026-09-15).

El resto del modelo ya está y no se toca: `listas_compra` y
`listas_compra_items` con su índice único de una sola lista pendiente por
proveedor, `movimientos_stock` con los tipos `recuento` y `compra`, y `turnos`
con `atendido`/`ausente`.

## Datos que faltan

Los dentistas ya pasaron su lista de stock. Falta volcarla y cruzarla contra
las columnas que el sistema necesita. Lo que siga abierto se registra en
`today's plan/plan maestro de mejora/3-info-necesaria-del-dueno.md` (sección 3).

**Bloquean el reemplazo de la semilla (pasos 28 a 30):**

| Dato | Para qué | Estado |
|---|---|---|
| Nombre + unidad de consumo de cada insumo | `insumos.nombre`, `unidad_consumo` | Probablemente en la lista |
| Cuánto tienen hoy de cada uno | `insumos.stock_actual` | Probablemente en la lista |
| Unidad de compra y cuántas unidades de consumo trae cada paquete | `unidad_compra`, `consumo_por_compra`. Sin esto la lista de compras no puede traducir a cajas — es el dato que más se olvida y el que más rompe | A confirmar |
| Cuáles son críticos | `es_critico`. Son los únicos que avisan fuera del día fijo | A confirmar |
| Cuánto les dura cada insumo, a ojo | `consumo_diario_estimado`, hasta que haya historial real | A confirmar |
| Kit base por turno | Recetas con `tratamiento_id` en `NULL` | A confirmar |
| Extras de cada uno de los 9 tratamientos | Recetas por tratamiento | A confirmar |

**Bloquean el escalón 2 (pasos 31 a 37):**

| Dato | Para qué |
|---|---|
| A qué hora les conviene el cierre del día | `consultorios.hora_cierre_dia`. Sin esto el cron no sabe cuándo escribir |
| Recuento mensual o semanal | `consultorios.frecuencia_recuento` (hoy en el default, `mensual`) |
| `consultorio_id` de Dentista C (hoy en `NULL`) | Sin esto no tiene stock asociado a nada |

**Bloquean el escalón 3 (pasos 40 a 43):**

| Dato | Para qué |
|---|---|
| ¿Compran en un solo lugar o en varios? | `proveedores` + `insumos.proveedor_id`. Define si la lista es una o una por lugar — agrupar cosas de lugares distintos no ahorra ningún viaje |
| Cada cuánto salen a comprar y cuándo es la próxima | `consultorios.dias_entre_compras` + `proxima_compra` (decisión 31; reemplaza a `dia_compras`). La lista sale el día anterior |
| Cuántos de cada tratamiento hacen por semana, más o menos | `ritmo_tratamientos` (decisión 31). Es el piso de la predicción durante el primer mes |
| Con cuánta anticipación quieren enterarse | `insumos.dias_alerta` (default 14) |
| Cuántos días de colchón quieren por encima de la próxima compra | `consultorios.dias_colchon_compra` (default 7) |
| Confirmar que Dentista A y Dentista B compran juntos | Confirma la decisión 11: una sola lista, los dos la reciben, el primero que confirma la cierra |

## Próximos pasos

Numeración continuando la del plan original (el 27, documentación, sigue
pendiente y fuera de esta etapa).

### Reemplazo de la semilla ficticia

> **Orden vigente desde el 2026-09-20 (decisión 28).** Los pasos 31 a 43 se
> construyen y prueban contra la semilla ficticia, *antes* de los pasos 29 y 30,
> que pasan a ejecutarse como parte del corte (pasos 44 a 46 más abajo). La
> regla "nunca `DELETE`" del paso 29 quedó reemplazada: los movimientos de
> prueba se purgan en el corte. El paso 28 (cruzar la lista) ya está hecho.

28. Volcar la lista real de los dentistas a una tabla en este archivo y
    cruzarla contra las columnas de `insumos`, marcando qué campo falta por
    insumo. Lo que falte vuelve a los dentistas como una lista corta y
    concreta, no como el cuestionario entero de nuevo.
29. `UPDATE` sobre las filas existentes —nunca `DELETE` + `INSERT`— para no
    perder los `movimientos_stock` de las pruebas del escalón 1. Alta nueva
    solo para los insumos reales que no tengan fila ficticia equivalente; baja
    lógica (`activo = false`) para los ficticios que no existan en la realidad.
30. Recargar las recetas: kit base y extras por tratamiento reales, cruzando
    por `tratamientos.nombre` contra los 9 existentes.

### Escalón 2 — descuento automático

31. Migración de las dos columnas nuevas de `consultorios` y carga de sus
    valores. **Migración aplicada el 2026-09-20**
    (`consultorios_hora_cierre_y_colchon_compra`, verificada: ambos
    consultorios con `hora_cierre_dia = NULL` y `dias_colchon_compra = 7`).
    Falta solo cargar los valores reales cuando contesten los dentistas.
32. ✅ **Hecho y probado el 2026-09-20.** Sub-workflows nuevos de soporte, los
    dos con el patrón de envelope explícito (`alwaysOutputData` + Code node con
    item explícito):
    - "Consultar turnos pendientes de cierre" (`JJPA73cGR1wTesUs`) — los turnos
      en `confirmado` de ese dentista que ya terminaron (`fecha + hora_fin <=
      ahora`, zona Buenos Aires) y con `fecha >= hoy - 3`. Devuelve
      `{cantidad, pendientes[]}` con `turno_id` (numérico, `::int`), paciente,
      hora, tratamiento y `dia_semana`. Con `dentista_id` faltante devuelve
      `error: true`, no un cero. Probado: 5 turnos de prueba, 0 con un id
      inexistente, guarda de id faltante.
    - "Registrar cierre de día" (`fsXcGxrDrZO6IbQS`) — recibe `dentista_id`,
      `ausentes[]`, `ajustes[]`, `confirmado`. **Una sola sentencia SQL**
      (CTEs con escritura, atómica): marca `ausente` a los de `ausentes` y
      `atendido` a todos los demás pendientes de la ventana, aplica las
      recetas (kit base + tratamiento, con `ajustes` que reemplazan la
      cantidad), inserta los movimientos `consumo` con cantidad **negativa** y
      suma el delta a `stock_actual`. Los ausentes no consumen. El stock puede
      quedar negativo (no se corta en 0). Idempotente: una segunda llamada no
      encuentra turnos en `confirmado` y no descuenta. Devuelve
      `ausentes_no_encontrados` y `ajustes_ignorados` para que el agente avise
      en vez de perder el dato. Con `confirmado = false` marca los movimientos
      con la nota "Descuento sin confirmar (barrido)" (lo reutiliza el paso 35).
      Probado: escenario normal (4 atendidos, 1 ausente, 20 movimientos,
      ajuste manual aplicado), segunda llamada (`sin_pendientes`, sin doble
      descuento) y camino sin confirmar con id ausente inexistente (5
      atendidos, 25 movimientos con `confirmado = false` y la nota, ajuste a
      insumo inexistente ignorado). Los dos workflows siguen **inactivos**
      (no hace falta para Execute Workflow); activarlos si el cron del paso
      33 falla por eso.
    - **Regla de tipos que salió de esto:** el driver devuelve `bigint` y
      `numeric` como texto. En todo `SELECT` de un nodo Postgres, ids con
      `::int` y cantidades con `::float8`; los parámetros de entrada no lo
      necesitan.
    - **Cómo se registran los ausentes (pendiente de los pasos 33 y 34):** el
      dentista nunca ve ids. El agente de Stock v2 vuelve a llamar a
      "Consultar turnos pendientes de cierre", traduce "faltó José" al
      `turno_id` y arma `ausentes`. El prompt tiene que cubrir: dos pacientes
      con el mismo nombre (preguntar cuál), nombre que no aparece (usar
      `ausentes_no_encontrados`, no confirmar en silencio) y "vinieron todos"
      (`ausentes` vacío).
    - Las pruebas escriben en la base: se dejan los turnos 97 a 101 en
      `confirmado`, el stock original y los movimientos de prueba borrados
      con un `DELETE` acotado a `tipo = 'consumo' AND turno_id BETWEEN 97 AND
      101` que repone el stock desde las filas borradas.
33. ✅ **Hecho y probado el 2026-09-20** — workflow `Enviar cierre de día`
    (`1nqFcnLYryrgBMPw`), **inactivo** (esa es la guarda hasta el paso 46).
    Nodos: `Schedule Trigger` (20:00) → `Dentistas a revisar` → `Loop Over
    Items` (lote 1) → `Call 'Consultar turnos pendientes de cierre'` →
    `¿Tiene pendientes?` (false vuelve al loop) → `¿Tiene conversación?` (String
    `notEmpty`, sin `Number()`; false → Telegram) → `Armar mensaje de cierre`
    (Code) → `Enviar cierre al dentista` (Chatwoot con la credencial **Agent Bot**,
    On Error → Continue *using error output*) → `Guardar cierre en el historial`.
    Telegram: `Avisar gap por telegram` (sin conversación) y `Avisar falla de
    envío por telegram` (falló Chatwoot), los dos vuelven al loop.
    Probado con ejecución manual: envío real a Dentista A (llegó por WhatsApp, fila en
    `mensajes_historial`, turnos y stock intactos), Dentista B con 0 pendientes no
    recibe nada, pin con `conversation_id: null` → rama Telegram sin escribir en la
    base (ejec. 8719), pin con conversación inexistente → 404, salida de error,
    Telegram y **sin** fila en el historial (ejec. 8723).
    **Aprendido:** (1) la credencial es Agent Bot, no la de chatwoot admin (esa es
    solo para contactos/conversaciones); (2) con On Error → Continue por la salida
    *normal*, un envío fallido se guardaba en el historial como enviado — hay que
    usar la salida de error; (3) en el pin, `conversation_id` va como **string**
    (`"7"`), no número, porque el IF es estricto. Pendiente menor: apagar "Append
    n8n Attribution" en los dos Telegram.
    *Enunciado original:* cron de cierre de día: junta los turnos pasados sin
    resolver por dentista
    y manda el mensaje con la lista. Si un dentista no tuvo turnos, no recibe
    nada. **Decisión de Dueño (2026-09-20): cron diario con hora fija en el
    `Schedule Trigger` (opción B), NO un cron cada 15 minutos que lee
    `consultorios.hora_cierre_dia` (opción A).** Porque un cron de 15 minutos
    son ~100 ejecuciones por día del mismo flujo y tapan las demás
    ejecuciones al revisar errores. Consecuencias: (1) la columna
    `hora_cierre_dia` **queda sin uso** mientras exista la opción B, y no hay
    que cargarla en el corte (paso 46); (2) la guarda "no le escribe a nadie"
    deja de ser `hora_cierre_dia IS NULL` y pasa a ser **el workflow inactivo**
    hasta el paso 46; (3) el consultorio se filtra por datos, no por columna:
    solo entran los dentistas cuyo consultorio tiene insumos activos (decisión
    24: solo consultorio 1); (4) **la hora es una sola para todas las
    clínicas**: con una segunda clínica que quiera otra hora hay que volver a
    la opción A (un nodo de consulta más y cambia el disparador; el resto del
    flujo no cambia). La hora fija de prueba es 20:00 y la real la definen los
    dentistas (va en la tanda única).
34. `prompt-stock.md` v2: pipeline nuevo para interpretar la respuesta por
    excepción (decisión 19), y las tools nuevas colgadas del `AI Agent` de
    "Stock". Sacar del pipeline 3 ("Pedido no cubierto") lo que pase a estar
    cubierto.
    **✅ Subido a n8n y probado por WhatsApp el 2026-09-20/21 (con `Stock` v2 y
    `Asesor` v20, sin el 34b).** Los 4 casos pasaron, cada uno verificado contra
    la base y con la base restaurada después:
    - "que vinieron todos" (ejec. 8740-8745): `ausentes: []`, 5 atendidos, 25
      movimientos, stock igual a las recetas.
    - "sabes que falto dueño" → el agente preguntó cuál de los 3 turnos; "falto a
      los 3" → `ausentes: [97, 99, 101]`, los ausentes sin movimientos, José
      atendido con sus 10 (ejec. 8748-8757).
    - "use 2 anestesias en la extracción" (ejec. 8759-8765): `ajustes:
      [{turno_id: 99, insumo_id: 5, cantidad: 2}]`; la anestesia descontó 2, no
      1 + 2 (el ajuste **reemplaza** la receta); stock 78.
    - "hola / falto santiago" (ejec. 8819-8823): no está entre los pendientes, no
      registra nada y muestra la lista.
    - **Lo que salió mal y se corrigió:** el tipo `'json'` de `$fromAI` rechaza `[]`
      ("Value must be a non-empty object or a non-empty array"), o sea "vinieron
      todos" fallaba siempre. Se resolvió pidiendo un `string` y convirtiendo con
      `JSON.parse($fromAI(..., 'string') || '[]')` en el nodo de la tool; el
      sub-workflow no cambió. Vale para cualquier tool futura con listas.
    - **Desviación menor, aceptada:** en un segundo mensaje que solo aclara el
      primero, el agente reutilizó los ids de la respuesta anterior en vez de
      volver a llamar a "Consultar turnos pendientes de cierre" (la regla dura 6
      pide llamar siempre). `ausentes_no_encontrados` cubre un id ya viejo.
    - **⚠️ El 34b quedó como segunda pasada**: la sesión que lo planificó asumía
      que Dueño no había subido nada todavía; ya estaba subido y probado. Sigue
      siendo el siguiente trabajo sobre las mismas tres piezas.

    *(Registro original de la sesión que lo escribió:)*
    🟡 Prompts escritos el 2026-09-20.
    - **Hueco de ruteo encontrado al arrancar (era el "verificar primero" del
      handoff):** la respuesta del dentista entra por "Asesor dentista", no por
      "Stock", y el Asesor **no ve** el mensaje de cierre (queda en
      `mensajes_historial`; su memoria es `n8n_chat_histories`). "Vinieron todos" y
      "faltó José" no tienen palabras de insumos, así que no calzaban con el
      pipeline 7 y caían en "Pedido no cubierto". **Solución:** una variable
      `cierre_pendiente` calculada con datos (decisión 25: turnos pendientes de
      cierre **y** un mensaje "ya cerró el día" enviado en las últimas 72 h) que el
      Asesor usa como segundo disparador de `DERIVAR_STOCK`. Solo se deriva si
      además el mensaje contesta al cierre. ⚠️ **La segunda condición (el mensaje
      en las últimas 72 h) queda sin efecto por la decisión 29 — ver el paso 34b,
      que se ejecuta en esta misma pasada.** Se descartó un `If` nuevo en el
      Cerebro (40 nodos, más riesgo) y depender de la memoria del Asesor (no
      contiene el cierre). Query probada contra la base (devuelve `true` para
      Dentista A, dentista 9).
    - `prompt-stock.md` v2: pipeline 3 "Cierre de día", reglas duras 6 a 8, "Pedido
      no cubierto" pasa a 4. `prompt-asesor-dentista.md` v20: pipeline 7 + línea
      de contexto.
    - **Sin confirmación previa** salvo "no vino nadie": la respuesta del dentista
      ya es la confirmación (decisión 19); se confirma después, con el detalle.
    - **Riesgo a verificar en la prueba:** las tools `Registrar cierre de día`
      reciben `ausentes` y `ajustes` como arrays. Si el modelo los manda como
      texto, el `JSON.stringify` del sub-workflow los doble-codifica y el SQL falla.
      Si pasa, se parsea en el sub-workflow.

    **34b. Confirmar un turno suelto durante el día (decisión 29).** ⚠️ **No es
    un paso posterior: se ejecuta dentro del 34, antes de que Dueño suba nada a
    n8n.** Toca exactamente las tres cosas que el paso 34 ya lo obliga a tocar
    (la query de `Traer agenda del dentista`, el campo `cierre_pendiente` y los
    dos prompts), así que plegarlo acá es un solo viaje a n8n en vez de dos. Si
    el 34 ya estuviera aplicado cuando se lea esto, el 34b se hace igual, solo
    que cuesta una segunda pasada.

    - **a) `cierre_pendiente` deja de exigir que el sistema haya escrito
      primero.** La query pide hoy dos condiciones: turnos pendientes de cierre
      **y** un mensaje de cierre enviado en las últimas 72 h. La segunda se cae
      — es justo la que impide contestar a las 15:00. La variable pasa a
      significar "hay turnos terminados sin marcar".
      *Costo aceptado*: "faltó José" referido a un turno **futuro** se derivaría
      a Stock por error. Es recuperable y barato: Stock consulta los pendientes,
      no encuentra a José entre ellos y se lo dice (regla dura 7 del prompt, que
      ya prohíbe marcar por un parecido dudoso). Perder el caso real sería peor.
    - **b) `Registrar cierre de día` (`fsXcGxrDrZO6IbQS`) acepta `turno_ids[]`
      opcional.** Si viene, el universo a procesar se acota a esos ids y **no**
      marca `atendido` al resto. Si no viene, se comporta exactamente como hoy
      (barre todos los pendientes de la ventana de 3 días). El cambio es en la
      CTE que selecciona los pendientes —
      `AND (cardinality($5) = 0 OR t.id = ANY($5))` o equivalente—, sin tocar el
      resto de la sentencia. La idempotencia no cambia: sigue siendo el índice
      único `(turno_id, insumo_id)` el que impide el doble descuento.
      **En la misma edición** (si ya está aplicado `historial-de-turnos.md`):
      el `UPDATE` de `turnos` completa `modificado_por` con `dentista` si
      `confirmado = true` y `sistema` si es el barrido. Es lo que permite
      separar "vino" de "se asumió que vino" en las estadísticas.
    - **c) Los dos prompts distinguen los dos casos.** En `prompt-stock.md`
      (v3), el pipeline 3 manda `turno_ids` con ese turno solo cuando el
      dentista nombra a alguien puntual fuera del cierre, y sigue sin mandarlo
      cuando contesta al mensaje de las 20:00 (para que barra todo). En
      `prompt-asesor-dentista.md` (v21), el pipeline 7 deja de hablar de
      "contesta al cierre" y pasa a hablar de asistencia de pacientes en
      general.
    - **Lo que NO se hace**: preguntarle al dentista después de cada turno. Son
      5 o 6 mensajes por día, que es la fricción que la decisión 19 vino a
      evitar. Es voluntario: avisa si quiere, y si no, contesta a la noche.
      ⚠️ **Reemplazado por la decisión 32 y el paso 34c (2026-09-23).**

    **34b — ✅ CERRADO (2026-09-22), publicado y probado 5/5 por WhatsApp.**
    Revisión previa a publicar: los 4 workflows coincidían con lo escrito. Se
    corrigió antes de publicar **un paréntesis sin cerrar** en el
    `AND (` de la CTE `cerrados` de `Registrar cierre` (rompía todo cierre; el
    validador de n8n no revisa el SQL) y la descripción vieja de la tool `Consultar
    turnos pendientes de cierre` en Stock. La query final se verificó con `EXPLAIN`
    en la base (sintaxis y plan correctos, sin ejecutarla). **Orden de publicación:**
    `Registrar cierre de día` y `Consultar turnos pendientes de cierre` → `Stock` →
    `Asesor dentista` (si el Asesor sale antes, deriva avisos sueltos a un Stock que
    todavía cierra todo). Los sub-workflows solo toman los cambios al publicar.
    **Implementación (2026-09-21): prompts y SQL escritos y probados en la base.**
    - **Hueco del diseño original, resuelto acá**: el plan decía que Stock manda
      `turno_ids` "solo cuando el dentista nombra a alguien puntual fuera del
      cierre", pero **nada le decía al agente si estaba dentro o fuera del cierre**:
      el mensaje de las 20:00 vive en `mensajes_historial`, no en su memoria.
      **Solución**: `esperando_cierre`, un campo nuevo que devuelve "Consultar
      turnos pendientes de cierre" (`true` si hay un mensaje "ya cerró el día" del
      bot en esa conversación en las últimas **14 h**). Se descartó mirar "el último
      mensaje del bot": una repregunta suya ("¿cuál de los tres?") lo taparía y
      "falto a los 3" pasaría a modo suelto, dejando a los otros dos pendientes.
      Con `true` se cierra todo lo pendiente (comportamiento actual); con `false`
      solo lo nombrado. "Vinieron todos" cierra todo con cualquiera de los dos.
      Ventana de 14 h ajustable: cubre contestar a las 08:00 del día siguiente y no
      llega al mediodía, que es cuando el aviso suelto ya es de turnos nuevos.
    - Consecuencia: `Call 'Stock'` en el Asesor **no cambia** (sin inputs nuevos);
      la señal se calcula donde se usa.
    - **Cambios que hace Dueño en n8n, en este orden** (cada uno con su prueba):
      1. `Registrar cierre de día` (`fsXcGxrDrZO6IbQS`): en el trigger, campo nuevo
         `turno_ids` (Array). En el nodo `Registrar cierre`: (a) `queryReplacement`
         pasa a `{{ [$json.dentista_id, JSON.stringify($json.ausentes ?? []), JSON.stringify($json.ajustes ?? []), $json.confirmado ?? true, JSON.stringify($json.turno_ids ?? [])] }}`;
         (b) en el `WHERE` de la CTE `cerrados`, después de la línea de
         `hora_fin`, agregar:
         ```sql
             AND (
               jsonb_array_length($5::jsonb) = 0
               OR t.id IN (SELECT x::bigint FROM jsonb_array_elements_text($5::jsonb) x)
               OR t.id IN (SELECT x::bigint FROM jsonb_array_elements_text($2::jsonb) x)
             )
         ```
         (c) en el `jsonb_build_object` final, una clave más:
         `'turno_ids_no_encontrados', COALESCE((SELECT jsonb_agg(x::bigint) FROM jsonb_array_elements_text($5::jsonb) x WHERE x::bigint NOT IN (SELECT id FROM cerrados)), '[]'::jsonb),`
         El `OR ... $2` hace que un `ausentes` que no esté en `turno_ids` igual
         se procese, en vez de perderse. **Probado en la base**: `turno_ids [97]` →
         solo el 97 pasa a `atendido` (4 movimientos), los otros cuatro siguen
         `confirmado`; `[98,97,999]` con `ausentes [98]` → 98 `ausente` sin
         movimientos y `turno_ids_no_encontrados: [97, 999]` (97 ya estaba
         cerrado, 999 no existe).
      2. `Consultar turnos pendientes de cierre` (`JJPA73cGR1wTesUs`): en el
         trigger, campo nuevo `conversationId` (String). En `Turnos pendientes de
         cierre`: `queryReplacement` pasa a `{{ [$json.dentista_id, $json.conversationId ?? ''] }}`
         y al `SELECT` se le suma una columna al final de la lista:
         ```sql
                ...,
                c.nombre  AS paciente,
                EXISTS (
                  SELECT 1 FROM mensajes_historial m
                  WHERE m.conversation_id::text = $2 AND m.rol = 'assistant'
                    AND m.contenido LIKE '%ya cerró el día%'
                    AND m.created_at > now() - interval '14 hours'
                ) AS esperando_cierre
         ```
         En el Code `Armar respuesta`, el `return` final pasa a
         `return [{ json: { cantidad: pendientes.length, esperando_cierre: filas.length ? !!filas[0].esperando_cierre : false, pendientes } }];`
         **Query probada** (devuelve las 5 filas con `esperando_cierre: false`,
         porque el último cierre tiene más de 14 h). El cron `Enviar cierre de día`
         llama a este mismo workflow sin `conversationId`: llega vacío y
         `esperando_cierre` da `false`, que ahí no se usa.
      3. Las dos tools del workflow `Stock`: en `Call 'Consultar turnos pendientes
         de cierre`, refrescar los inputs y poner `conversationId` = `{{ $json.conversationId }}`
         (sin IA); en `Call 'Registrar cierre de día'`, refrescar y poner
         `turno_ids` con la misma expresión con `JSON.parse` que `ausentes`. Las
         descripciones nuevas están en el encabezado de `prompt-stock.md`.
      4. Asesor: simplificar la query de `Traer agenda del dentista`: la segunda
         condición del `AND` (el `EXISTS` sobre `mensajes_historial`) se borra;
         `cierre_pendiente` queda `EXISTS (turnos pendientes de cierre)`. Con eso
         `queryReplacement` puede volver a `[$json.dentista_id]` y la query usa
         solo `$1` (o dejar `$2` sin usar es un error de Postgres: hay que sacarlo).
      5. Pegar el System Message de `prompt-stock.md` v3 (Stock) y de
         `prompt-asesor-dentista.md` v21 (Asesor).
    - **Pruebas del 34b** (por WhatsApp, restaurando la base entre cada una):
      1. Modo suelto (hoy `esperando_cierre` da `false`): "vino Dueño" → un solo
         turno queda `atendido`, los otros siguen `confirmado`.
      2. Suelto con ausente: "faltó José" → solo José pasa a `ausente`.
      3. Modo cierre: disparar `Enviar cierre de día` a mano (así hay un mensaje
         nuevo) y contestar "faltó José" → José `ausente` **y el resto `atendido`**.
      4. Suelto con "vinieron todos" → cierra todo, con cualquier valor.
      5. Turno futuro: "faltó [alguien de un turno que todavía no ocurrió]" → no
         marca nada y lo dice.

    **Resultado real de las 5 pruebas (2026-09-22, sesión 8), todas ✅, base
    restaurada entre cada una:**

    1. **Suelto, un turno puntual** ("vino Dueño" → "el de las 9:00"):
       `turno_ids: [97]`, `ausentes: []`. Solo el 97 pasó a `atendido` (4
       movimientos), el resto sin tocar (ejec. `8875`/`8881`).
    2. **Suelto, ausente con nombre repetido** ("falto jose" → "a ambos"):
       `turno_ids: [98,100]`, `ausentes: [98,100]`. Los dos turnos de José a
       `ausente`, sin movimientos, resto sin tocar (ejec. `8899`/`8905`/`8908`).
       El bot avisó "quedan 3 turnos pendientes sin marcar" sin preguntar por
       ellos — es el comportamiento esperado (decisión 29).
    3. **Modo cierre** (contestando el mensaje real de las 20:00: "faltó jose" →
       "a los dos"): `turno_ids: []`, `ausentes: [98,100]`. José `ausente`, el
       resto (97, 99, 101) `atendido` con descuento de insumos (ejec.
       `8846`/`8852`/`8855` tras el fix).
    4. **"Vinieron todos"** en modo suelto: `turno_ids: []`, `ausentes: []`. Los
       5 `atendido`, 25 movimientos, incluye el `[PRUEBA] Adhesivo (usos)` (ejec.
       `8915`).
    5. **Turno futuro** ("faltó Simo", turno de prueba 102 creado ad hoc para el
       23/09, borrado después): no encontrado entre los pendientes, no registra
       nada, lista los 5 reales (ejec. `8920`).

    **Dos hallazgos de esta sesión, ninguno del prompt:**

    - **Bug real, corregido en n8n**: el Code node `Armar respuesta` de
      `Consultar turnos pendientes de cierre` (`JJPA73cGR1wTesUs`) devolvía
      `esperando_cierre` **siempre en `false` a nivel raíz** (el campo que lee
      la tool), aunque cada turno de `pendientes` trajera el valor correcto —
      nunca se había ejercitado el caso "debería dar `true`" hasta la prueba 3.
      Por eso la primera corrida de la prueba 3 marcó a José como `ausente`
      pero dejó el resto `confirmado` en vez de `atendido` (el agente, con el
      dato que recibía, se comportó bien). Fix aplicado: computar
      `esperando_cierre` desde `pendientes[0]` (ya construido) en vez de un
      `filas[0]` separado — mismo array, sin indexado paralelo. No se pudo
      determinar la causa exacta del desvío con las herramientas de solo
      lectura del MCP; si vuelve a aparecer, revisar el nodo a mano en la UI.
    - **El cron `Enviar cierre de día` (`1nqFcnLYryrgBMPw`) estaba activo**
      desde el 09-20 pese a que el plan dice "inactivo, guarda hasta el paso
      46" — mandó un WhatsApp real a Dentista A dos noches seguidas (09-20 y 09-21,
      20:00 hora {{CIUDAD}}) con la lista de los turnos de prueba. La causa: el
      nodo `Dentistas a revisar` nunca filtró por `hora_cierre_dia IS NOT NULL`
      como dice la documentación — filtra por "el consultorio tiene insumos
      activos" (siempre `true` para el consultorio 1). **Dueño lo desactivó**
      en esta sesión. Queda pendiente corregir el filtro real antes de
      reactivarlo en el paso 46, para que coincida con lo documentado.

    **34c. Preguntar por cada turno 15 min después de que termina (decisión
    32, 2026-09-23).** ✅ CERRADO (2026-09-23, sesión 20): los 4 cambios en
    n8n (query + Code de "Consultar turnos pendientes de cierre", workflow
    nuevo "Preguntar por turno terminado", prompts Stock v6 y Asesor v22)
    aplicados y probados 5/5 por WhatsApp con Dentista A. Base de prueba
    restaurada. Dos hallazgos reales de esta sesión, ninguno del prompt:

    - **Timezone del workflow nuevo, sin copiar al duplicar**: "Enviar cierre
      de día" tiene `settings.timezone = "America/Argentina/Buenos_Aires"`
      explícito; el duplicado "Preguntar por turno terminado" quedó sin ese
      campo (probablemente se perdió al tocar "Save successful production
      executions"), así que el cron `*/15 8-21 * * *` iba a evaluarse con el
      timezone default de la instancia (Nueva York), no el de {{CIUDAD}}.
      Dueño lo corrigió a mano en Settings del workflow antes de probar.
    - **Sub-workflow guardado pero no publicado** (mismo patrón que la
      sesión 13): el cambio del punto 1 ("Consultar turnos pendientes de
      cierre" — columna `preguntado` + Code con `turnos_preguntados`) quedó
      en el borrador pero la versión activa seguía siendo la vieja. La
      prueba 3 falló la primera vez por esto (el agente no tenía
      `turnos_preguntados` y preguntó "¿a cuál turno te referís?" en vez de
      cerrar los dos preguntados). Dueño publicó el workflow y se reintentó
      con éxito.

    **Resultado real de las 5 pruebas** (turnos de prueba 97-101 re-fechados
    a hoy con horarios ad hoc, restaurados después):
    1. Turno suelto (97, único en ventana) → pregunta de un solo turno,
       formato exacto. ✅
    2. Turno siguiente (98) sin contestar el 97 → pregunta nueva lista los
       dos. ✅
    3. "Todo en orden" → cerró 97 y 98 (`atendido`, insumos descontados);
       99 (terminó después de la pregunta) siguió `confirmado`. ✅ (en el
       segundo intento, tras publicar el fix del punto 1)
    4. Turnos 99 (pendiente de antes), 100 (Juan) y 101 preguntados juntos;
       "faltó Juan" → 100 `ausente`, 99 y 101 `atendido`. ✅
    5. Con todo contestado, `Enviar cierre de día` a mano →
       `cantidad: 0`, no mandó nada. ✅

    **Qué se reutiliza**: el turno ya se puede marcar suelto (34b:
    `turno_ids` en `Registrar cierre de día`), y el Asesor ya deriva a Stock
    cuando hay turnos terminados sin marcar. Por eso `Registrar cierre de día`
    no se toca. Lo nuevo es quién escribe primero (un cron) y cómo sabe Stock
    qué turnos se preguntaron.

    **Cambios en n8n, en este orden** (cada uno se publica, no solo se guarda):

    1. **`Consultar turnos pendientes de cierre`** (`JJPA73cGR1wTesUs`), nodo
       `Turnos pendientes de cierre`: al `SELECT`, después de `esperando_cierre`,
       sumar una columna (con la coma que la separa):
       ```sql
              ,
              COALESCE((t.fecha + t.hora_fin) <= (
                SELECT max(m.created_at) AT TIME ZONE 'America/Argentina/Buenos_Aires'
                  FROM mensajes_historial m
                 WHERE m.conversation_id::text = $2 AND m.rol = 'assistant'
                   AND m.contenido ILIKE '%todo en orden con%'
                   AND m.created_at > now() - interval '14 hours'
              ), false) AS preguntado
       ```
       `preguntado` es `true` para un turno que ya había terminado cuando salió
       la última pregunta del cron nuevo. En el Code `Armar respuesta`, el
       `return` final pasa a:
       ```js
       return [{ json: { cantidad: pendientes.length, esperando_cierre: pendientes.length ? Boolean(pendientes[0].esperando_cierre) : false, turnos_preguntados: pendientes.filter(p => p.preguntado).map(p => p.turno_id), pendientes } }];
       ```
       **Probado en la base** con una pregunta simulada a las 12:15 y respuesta
       a las 13:00: 97, 98 y 99 `preguntado: true`, el 100 (terminó 12:30)
       `false`. `EXPLAIN` de la query completa, correcto.
    2. **Workflow nuevo `Preguntar por turno terminado`**: **duplicar** `Enviar
       cierre de día` (`1nqFcnLYryrgBMPw`) y cambiar solo esto:
       - `Schedule Trigger`: modo *Custom (Cron)*, expresión `*/15 8-21 * * *`
         (cada 15 min de 08:00 a 21:45; la zona del workflow ya es Buenos Aires).
       - **Settings del workflow** → *Save successful production executions* →
         *Do not save*. Es lo que evita que ~56 ejecuciones por día tapen las
         demás (el motivo por el que el paso 33 descartó un cron de 15 min). Los
         errores se siguen guardando, y cada envío queda en
         `mensajes_historial`.
       - `Dentistas a revisar`, query (solo entran los dentistas con un turno
         que terminó hace entre 15 y 30 min y sigue sin marcar; cada turno cae
         en una sola corrida, así que la pregunta sale una sola vez):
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
           AND c.hora_cierre_dia IS NOT NULL
           AND EXISTS (
                 SELECT 1 FROM turnos t
                  WHERE t.dentista_id = d.id
                    AND t.estado = 'confirmado'
                    AND t.fecha + t.hora_fin + interval '15 minutes'
                        >  (now() AT TIME ZONE 'America/Argentina/Buenos_Aires') - interval '15 minutes'
                    AND t.fecha + t.hora_fin + interval '15 minutes'
                        <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires'))
         ORDER BY d.id
         ```
         Misma guarda `hora_cierre_dia IS NOT NULL` que los otros crons: hasta el
         corte no le escribe a nadie aunque esté activo. **Probada** con horas
         simuladas sobre los turnos 97-101: 10:15 → 97, 12:15 → 99, 12:45 →
         100, 17:15 → 101; 10:30 y 17:30 → nada.
       - `Armar mensaje de cierre` → renombrar a **`Armar pregunta`**, código:
         ```js
         const dentista = $('Loop Over Items').item.json;
         if (!$json.cantidad) {
           return [{ json: { mensajePregunta: '' } }];
         }
         const p = $json.pendientes;
         let mensajePregunta;
         if (p.length === 1) {
           const t = p[0];
           mensajePregunta =
             `Hola ${dentista.dentista_nombre}, ¿todo en orden con el turno de las ${t.hora_inicio.slice(0, 5)} (${t.paciente}, ${t.tratamiento})? ` +
             `Si faltó o usaste algo de más, decime.`;
         } else {
           const lineas = p.map((t, i) => {
             const [y, m, d] = t.fecha.split('-');
             const dia = t.dia_semana.charAt(0).toUpperCase() + t.dia_semana.slice(1);
             return `${i + 1}. ${dia} ${d}/${m} ${t.hora_inicio.slice(0, 5)} – ${t.paciente} (${t.tratamiento})`;
           });
           mensajePregunta =
             `Hola ${dentista.dentista_nombre}, ¿todo en orden con estos turnos?\n\n` +
             lineas.join('\n') +
             `\n\nSi faltó alguien o usaste algo de más, decime.`;
         }
         return [{ json: { mensajePregunta } }];
         ```
         La frase "todo en orden con" es la marca que busca `preguntado` (igual
         que "ya cerró el día" para `esperando_cierre`): **no cambiarla sin
         cambiar la query del punto 1**.
       - `Enviar cierre al dentista` → **`Enviar pregunta al dentista`**; en el
         body, `content` = `{{ $('Armar pregunta').item.json.mensajePregunta }}`.
       - `Guardar cierre en el historial` → **`Guardar pregunta en el
         historial`**; en `queryReplacement`, el tercer valor pasa a
         `$('Armar pregunta').item.json.mensajePregunta`.
       - Los dos Telegram: cambiar "el cierre de día" por "la pregunta del
         turno terminado".
       - **Revisar después de duplicar** (en el paso 36 hubo 4 bugs por copiar
         un workflow como base): que ninguna expresión siga apuntando a `Armar
         mensaje de cierre` y que `Call 'Consultar turnos pendientes de
         cierre'` siga apuntando a `JJPA73cGR1wTesUs`.
       - Queda **inactivo** hasta el paso 46, como el resto de los crons.
    3. **`Stock`** (`p3z8kXAtFMURi26C`): actualizar la descripción de la tool
       `Call 'Consultar turnos pendientes de cierre'` (texto en el encabezado de
       `prompt-stock.md` v6) y pegar el System Message v6.
    4. **`Asesor dentista`**: pegar el System Message v22 (el pipeline 7 suma "todo
       en orden", "todo bien" y un "sí" a secas como avisos de asistencia,
       salvo que el "sí" conteste una pregunta del propio Asesor).
       **Prueba extra**: con turnos sin marcar, pedir un bloqueo y contestar
       "sí" a la confirmación → se bloquea, no se deriva a Stock.

    **Pruebas** (con `hora_cierre_dia` puesto en un valor solo durante la prueba y
    los turnos 97-101 re-fechados a hoy; restaurar después de cada una):
    1. Disparar el cron a mano a una hora en la que acaba de terminar uno →
       llega una pregunta por un solo turno. Otra corrida en la misma ventana de
       15 min que no coincide con otro fin de turno → no llega nada.
    2. Sin contestar, dejar pasar el fin del turno siguiente → la pregunta nueva
       lista los dos.
    3. "Todo en orden" → se marcan solo los turnos preguntados; uno terminado
       después de la pregunta sigue en `confirmado`.
    4. "Faltó Juan" contestando la pregunta → Juan `ausente`, los demás
       preguntados `atendido`.
    5. Con todo contestado, `Enviar cierre de día` a mano → no manda nada.

    **Borde anotado**: un turno que termina menos de 15 min antes de la hora
    del cierre de la noche recibe las dos cosas (su pregunta y el cierre).
    Queda en el cierre de las 20:00 de prueba; al fijar la hora real en el
    corte, conviene que sea al menos 30 min después del último turno habitual.

    **34d. Elegir el insumo mirando la lista, no comparando texto (decisión
    35, 2026-09-23, sesión 21).** Bug real: "usé 2 anestesias" no encontró
    `Anestesia (carpule)` por el plural. Diseño completo, cambios y pruebas en
    la sección `### Diseño — paso 34d (2026-09-23, sesión 21): elegir el
    insumo por lista, no por texto` (más abajo, después de la guarda de los
    crons). 🔴 Diseñado, sin implementar.

35. **Barrido diario de turnos sin confirmar** (decisión 8): descuenta con
    `confirmado = false` y deja el turno en `atendido`. **✅ CERRADO, construido
    y probado (2026-09-22, sesión 9).** Workflow `E4G8z2LvH7jl2XnI`, inactivo
    (mismo motivo que los otros dos crons: se activa recién en el corte del
    paso 46). Probado disparándolo a mano contra los turnos de prueba
    97-101 (re-fechados dentro de la ventana de 3 días): los 5 pasaron a
    `atendido`, 25 movimientos con `confirmado: false` y la nota "Descuento sin
    confirmar (barrido)". Dentista B (dentista 10, sin turnos en la ventana) no
    generó ningún movimiento — `sin_pendientes`, correcto. Base restaurada
    después. **Diseño**:
    - **No hace falta SQL nuevo.** `Registrar cierre de día` (`fsXcGxrDrZO6IbQS`)
      ya soporta este camino desde el paso 32: llamada con `confirmado: false`,
      `ausentes: []`, `ajustes: []`, `turno_ids: []` cierra **todos** los
      pendientes de la ventana de 3 días para ese dentista, marca los
      movimientos con la nota "Descuento sin confirmar (barrido)" y ya está
      probado (paso 32). El paso 35 es solo un cron nuevo que la llama sola,
      sin mensaje al dentista.
    - **Workflow nuevo "Barrido de turnos sin confirmar"**, 4 nodos: `Schedule
      Trigger` → `Dentistas a revisar` (Postgres, mismos dentistas que
      `Enviar cierre de día` pero sin `telefono`/`conversation_id`, no hacen
      falta) → `Loop Over Items` → `Call 'Registrar cierre de día'`
      (`n8n-nodes-base.executeWorkflow`, `Continue on Fail` activado para que
      un error de un dentista no frene al resto).
    - **Horario: 06:00 {{CIUDAD}}**, decidido sin preguntar (no es un trade-off
      de gustos, sale directo de dos restricciones ya fijadas): después de las
      08:30 arrancan los turnos del día (`hora_atencion_inicio` de los
      dentistas) y el cierre de la noche anterior se manda a las 20:00 — 06:00
      da toda la noche de margen para que el dentista conteste y corre antes
      de que abra el consultorio, así nunca se cruza con turnos del día en
      curso (`hora_fin <= ahora` los excluye solos).
    - **Sin mensaje al dentista**: es un barrido silencioso — decisión 8 no
      pide avisar, y sumar un mensaje más iría en contra de la decisión 19
      (minimizar fricción). Las estadísticas de cuánto se descontó "sin
      confirmar" quedan para el panel central, no para WhatsApp (ver
      `futuras mejoras/panel-central.md`).
    - **Inactivo hasta el corte (paso 46)**, mismo patrón que los otros dos
      crons de esta etapa — actúa sobre datos reales, así que no hay que
      dejarlo corriendo solo sobre la semilla de prueba.
    - **Bug encontrado al validar, antes de probar**: los campos `ausentes`,
      `ajustes` y `turno_ids` del nodo `Call 'Registrar cierre de día'`
      quedaron como el texto literal `[]` en vez de la expresión `={{ [] }}`.
      El trigger de `Registrar cierre de día` los declara `type: array`; sin el
      `=`, n8n manda el string `"[]"`, que rompe `jsonb_array_length` en el SQL
      (el mismo tipo de bug que `project_fromai_json_rechaza_listas_vacias`,
      pero en la dirección opuesta: acá había que forzar la expresión, allá
      había que evitarla). Corregido antes de la primera ejecución real.
36. **Cron de recuento según `frecuencia_recuento`, con su pipeline de
    procesamiento como movimiento de tipo `recuento` (decisión 21). ✅ CERRADO
    y probado end-to-end (2026-09-22, sesiones 10-11):**

    - **Hueco cerrado: cómo se traduce un "estado" a un número.** La decisión
      26 pide que grupos 2 y 3 contesten con estado (lleno/mitad/casi vacío/
      vacío) en vez de un número, pero nunca decía a qué valor de
      `stock_actual` corresponde cada uno. Se resuelve reutilizando
      `insumos.consumo_por_compra` (ya existe, no es columna nueva) como
      referencia de "envase lleno": `lleno = consumo_por_compra`,
      `mitad = consumo_por_compra * 0.5`, `casi_vacío = consumo_por_compra *
      0.2`, `vacío = 0`. **Por qué:** es la única columna que ya describe
      "cuánto rinde un envase" para cualquier insumo no contable — reutilizarla
      evita otra columna nueva, y el error que mete (un envase real no
      necesariamente empieza en el 100% del promedio) ya está aceptado por la
      decisión 26 ("el error queda acotado a un uso o dos y se corrige en el
      recuento siguiente"). El 20% de "casi vacío" es una calibración
      ajustable, no un valor cerrado.
    - **Cómo se distingue el grupo, sin columna nueva** (verificado contra los
      10 insumos reales de la base): `unidad_consumo = 'uso'` → grupo 2;
      `consumo_diario_estimado IS NULL` → grupo 3; el resto → grupo 1
      (contable). Confirmado 1:1 contra la semilla: insumos 1-8 grupo 1, 9
      grupo 2, 10 grupo 3.
    - **✅ Construido, corregido y validado (2026-09-22).**
    - **Sub-workflow nuevo "Registrar recuento"**, mismo patrón que `Registrar
      cierre de día` (una sola sentencia SQL atómica, con CTEs). Recibe
      `dentista_id` y `conteos[]` (`{insumo_id, valor}`, `valor` siempre texto:
      un número si el dentista contó, o uno de `lleno`/`mitad`/`casi_vacio`/
      `vacio` si describió un estado — la SQL decide con una regex si es
      numérico). Inserta un movimiento `recuento` por insumo (`cantidad =
      nuevo_valor - stock_actual`, **`confirmado: true`** siempre — un recuento
      es por definición un dato confirmado, no una suposición) y actualiza
      `stock_actual`. Devuelve `insumos_actualizados` e
      `insumos_no_encontrados`, mismo patrón de respuesta que las otras tools.
    - **Cron "Enviar recuento"**, mismo esqueleto que `Enviar cierre de día`
      (Schedule Trigger → consultorios/dentistas a revisar → Loop Over Items →
      armar mensaje → enviar → guardar en historial). Diferencias puntuales:
      - **Guarda de vencimiento** (decisión 25, sin tabla de sesión): vencido
        cuando no hay ningún `movimientos_stock` tipo `recuento` de ese
        consultorio más nuevo que `frecuencia_recuento` (`mensual` = 30 días,
        `semanal` = 7), o nunca hubo ninguno.
      - **Misma guarda `hora_cierre_dia IS NOT NULL`** que los otros dos crons
        de la etapa (ya es la que los mantiene apagados durante la Fase A,
        reutilizarla evita una tercera columna de "¿está prendido este
        consultorio?").
      - **Se manda a los dos dentistas del consultorio**, no a uno solo — el
        stock es del consultorio, no de un dentista (decisión de escalón 1), y
        mandarlo a uno solo sería un punto único de falla si ese día no
        contesta. Es consistente con la decisión 25 (todo se deriva de los
        datos): apenas cualquiera de los dos lo registra, el recuento deja de
        estar vencido y el cron no vuelve a preguntar hasta el próximo ciclo.
        **Límite aceptado, no resuelto ahora**: si los dos contestan
        junto, el segundo pisa el conteo del primero. No se agrega guarda
        extra para esto — es un caso raro y el próximo recuento lo corrige,
        mismo espíritu que la decisión 21 sobre por qué no partir en tandas.
      - **Mensaje**: la lista completa (decisión 21, sin tandas), agrupada en
        dos partes — "contá estos" (grupo 1) y "decime cómo estás de estos:
        lleno, mitad, casi vacío o vacío" (grupos 2 y 3).
      - **4 bugs reales encontrados y corregidos al construirlo** (quedaron de
        copiar `Enviar cierre de día` como base): dos nodos sobrantes de esa
        copia (`Call 'Consultar turnos pendientes de cierre'` y `¿Tiene
        pendientes?`) desviaban `Insumos a recontar` hacia el sub-workflow
        equivocado — corregido conectándolo directo a `¿Tiene conversación?`;
        una expresión con el `$` faltante (`('Armar mensaje de recuento')` en
        vez de `$('Armar mensaje de recuento')`) en `Guardar recuento en el
        historial`; y los dos avisos de Telegram decían "cierre de día" en vez
        de "recuento". Ninguno lo agarró el validador (son de contenido de
        expresión, no de estructura) — se encontraron leyendo el workflow
        nodo por nodo contra el diseño.
    - **Pipeline nuevo en `prompt-stock.md`** ("Recuento periódico", pasa a
      ser el 4): recibe la respuesta, llama primero a "Consultar stock" sin
      filtro para tener el mapeo nombre→`id`, traduce cada nombre a
      `insumo_id` (mismo patrón que el cierre de día con `turno_id` — nunca
      inventar), arma `conteos[]` y llama a "Registrar recuento". Reglas duras
      9 y 10 nuevas: nunca inventar un `insumo_id`; un estado ambiguo se
      redondea al más cercano de los 4 sin preguntar, salvo que no matchee
      ninguno. **v4 construido, colgado y validado (2026-09-22)** — sub-workflow,
      tool y prompt, los tres armados en n8n.
    - **🔴 v4 falló la primera prueba real, corregido en v5.** "Guantes 300,
      barbijos 180" y "el adhesivo está a la mitad" se fueron por el pipeline
      2 (Ajustar stock, con confirmación y `tipo: 'ajuste'`) en vez del 4:
      quedó un movimiento en la base con la nota "Corrección de recuento"
      —el modelo entendió *qué* era, pero eligió el pipeline equivocado—.
      Causa encontrada al releer los dos pipelines completos: el 2 todavía
      tenía "un recuento dio distinto" entre sus propios disparadores (texto
      viejo, de antes de que existiera el pipeline 4), y el 4 no dejaba claro
      que aplica a un solo insumo sin que medie ningún pedido. **v5**: se sacó
      esa frase del 2, se agregó en los dos la distinción explícita ("hay
      motivo → pipeline 2, no hay motivo → pipeline 4") y se sumaron 4
      ejemplos al final del pipeline 4 con los dos casos que fallaron.
      **v5 pegado y probado 4/4 ✅ (2026-09-22):**
      1. Números, varios insumos ("Guantes 300, barbijos 180") → sin
         confirmar, `tipo: recuento`, `confirmado: true`, ambos exactos.
      2. Estado, un solo insumo ("el adhesivo está a la mitad") → sin
         confirmar, `stock_actual = 5` (10 × 0.5).
      3. Insumo inexistente ("las gasas están en 40") → `conteos: []`, no
         registra nada, avisa sin trabarse.
      4. Estado ambiguo ("el silano casi no tiene nada") → redondea a
         `casi_vacio` sin preguntar, `stock_actual = 0.2` (1 × 0.2).
      **Bug aparte, ya resuelto**: `Registrar recuento` había quedado
      **inactivo** en n8n (nunca se activó al construirlo) — la prueba 1
      falló una vez con "Workflow is not active and cannot be executed"
      hasta que Dueño lo activó. Nada se escribió en la base con ese error.
      Base restaurada después de cada prueba.
    - **✅ Paso 36 CERRADO end-to-end.**
    - **Revisado el hueco de ruteo (mismo que el paso 34) y descartado, no
      hacía falta tocar nada**: a diferencia de "faltó Juan" (que no menciona
      insumos), una respuesta de recuento siempre nombra insumos por texto
      ("guantes 300, silano lleno..."), así que ya matchea la primera
      condición del pipeline 7 del Asesor ("avisa algo que cambia esa
      cantidad") sin necesitar un `recuento_pendiente` nuevo. No se tocó
      `prompt-asesor-dentista.md`.
37. Dejarlo correr unos días con uso real antes de seguir. Es la única pausa
    real de la cascada, y está ahí porque los errores de esta capa son
    silenciosos y acumulativos (decisión 15).

### Planilla espejo — era el paso 17

38. Dar de alta la credencial OAuth2 de Google Sheets en n8n (la de Calendar no
    sirve) y crear la planilla del consultorio 1.
39. Nodo de sincronización disparado por cron y también después de cada
    movimiento, con las columnas ya definidas más arriba: insumo, cuánto queda,
    cuántos días dura, fecha estimada de agotamiento, si está en zona de
    alerta, dónde se compra y cuándo fue el último movimiento.

### Diseño de nodos — pasos 38 y 39 (2026-09-22, sesión 12)

**Decisión de diseño (sin trade-off real, no se le preguntó a Dueño):** todo el
cálculo (`días que dura`, `fecha estimada de agotamiento`, `en alerta`) se hace
en una sola query SQL con `CASE`/`to_char`, sin Code node — el sub-workflow
queda en 4 nodos. La fórmula usa `consumo_diario_estimado` directo (la
estimación "a ojo" que ya cargan los dentistas), no la fórmula completa
`max(histórico, proyección de agenda)` de la decisión 10/paso 40: esa fórmula
es del escalón 3 (que todavía no se construyó) y calcula cuánto *comprar*, acá
solo hace falta una cifra aproximada para *mostrar* en la planilla. Cuando el
paso 40 exista, esta query puede apuntar a esa columna calculada en vez de
`consumo_diario_estimado` sin cambiar nada más del sub-workflow.

**Corrección (2026-09-22, al construirlo en n8n): el trigger sí lleva un
input.** n8n no permite un `executeWorkflowTrigger` con cero campos ("At
least 1 field is required" al validar). En vez de agregar un campo relleno
sin uso, se aprovecha esa obligación para sacar el `1` hardcodeado de la
query: `consultorio_id` pasa a ser el único input del trigger, y los 4
lugares que llaman al sub-workflow (el cron y los 3 enganches) le mandan el
literal `1`. Mismo resultado hoy, pero deja de haber un número fijo escondido
adentro de la query — cuando exista un segundo consultorio real, cambia el
valor que le pasa cada llamador, no el sub-workflow.

#### Sub-workflow nuevo: `Sincronizar planilla de stock`

**Nodo 1: `When Executed by Another Workflow`** (`n8n-nodes-base.executeWorkflowTrigger`)

| Input | Tipo |
|---|---|
| `consultorio_id` | number |

**Nodo 2: `Vaciar planilla`** (`n8n-nodes-base.googleSheets`, v4.7)

| Campo | Valor |
|---|---|
| Resource | Sheet |
| Operation | Clear |
| Document | la planilla creada en el paso 38 (seleccionar de la lista) |
| Sheet | la pestaña `Stock` |
| Range | `Stock!A2:G10000` |

**Por qué el rango arranca en `A2`:** deja la fila 1 (encabezados) intacta.
**Conecta a:** `Consultar stock para planilla`.

**Nodo 3: `Consultar stock para planilla`** (`n8n-nodes-base.postgres`, v2.6)

| Campo | Valor |
|---|---|
| Operation | Execute Query |

**Campo: Query**
```sql
SELECT
  i.nombre AS insumo,
  concat(i.stock_actual, ' ', i.unidad_consumo) AS stock,
  CASE WHEN i.consumo_diario_estimado > 0
       THEN floor(i.stock_actual / i.consumo_diario_estimado)::int
       ELSE NULL END AS dias_dura,
  CASE WHEN i.consumo_diario_estimado > 0
       THEN to_char(CURRENT_DATE + (floor(i.stock_actual / i.consumo_diario_estimado) || ' days')::interval, 'DD/MM/YYYY')
       ELSE '—' END AS fecha_agotamiento,
  CASE WHEN i.consumo_diario_estimado > 0
            AND (i.stock_actual / i.consumo_diario_estimado) <= i.dias_alerta
       THEN 'Sí' ELSE 'No' END AS en_alerta,
  COALESCE(p.nombre, '—') AS proveedor,
  to_char(
    (SELECT MAX(m.created_at) FROM movimientos_stock m WHERE m.insumo_id = i.id) AT TIME ZONE 'America/Argentina/Buenos_Aires',
    'DD/MM/YYYY HH24:MI'
  ) AS ultimo_movimiento
FROM insumos i
LEFT JOIN proveedores p ON p.id = i.proveedor_id
WHERE i.consultorio_id = $1 AND i.activo
ORDER BY i.nombre
```

**`AT TIME ZONE 'America/Argentina/Buenos_Aires'` agregado tras la prueba
real (sesión 13, ver más abajo):** sin eso, `created_at` (`timestamptz`) se
formatea en la zona horaria de la sesión de Postgres (UTC en esta conexión),
no en la de {{CIUDAD}} — mismo patrón que ya usa el resto del proyecto
(`renegociacion-vencida.md`, el nodo "Preparar entrada" del Cerebro, etc.).

**Campo: Query Replacement**
```
={{ [$json.consultorio_id] }}
```

**Por qué sin `consumo_diario_estimado` cae en `'—'`/`NULL`/`'No'` en vez de
romper:** cubre el grupo 3 (hay/falta), que nunca tiene esa columna cargada
(decisión 26) — la fila igual aparece en la planilla, solo sin esas tres
columnas calculadas.

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** `Escribir filas`.

**Nodo 4: `Escribir filas`** (`n8n-nodes-base.googleSheets`, v4.7)

| Campo | Valor |
|---|---|
| Resource | Sheet |
| Operation | Append Row |
| Document | la misma planilla |
| Sheet | la pestaña `Stock` |
| Mapping | Map Each Column Manually |

**Mapeo de columnas** (encabezados sugeridos para la fila 1 de la planilla,
Dueño los escribe a mano al crearla en el paso 38):

| Encabezado en la planilla | Valor mapeado |
|---|---|
| Insumo | `={{ $json.insumo }}` |
| Stock actual | `={{ $json.stock }}` |
| Días que dura | `={{ $json.dias_dura }}` |
| Fecha estimada de agotamiento | `={{ $json.fecha_agotamiento }}` |
| En alerta | `={{ $json.en_alerta }}` |
| Dónde se compra | `={{ $json.proveedor }}` |
| Último movimiento | `={{ $json.ultimo_movimiento }}` |

**Credencial/servicio:** credencial OAuth2 de Google Sheets nueva (paso 38 la
da de alta Dueño — la de Calendar no sirve, es otro scope). **Mismo riesgo que
Calendar**: si el proyecto de Google Cloud sigue en modo "Testing", el refresh
token expira cada 7 días (`futuras mejoras/google-oauth-produccion.md`) y la
planilla deja de actualizarse en silencio hasta reconectar. No bloquea esta
etapa (Fase A, sobre datos de prueba) pero conviene tenerlo presente.
**Conecta a:** nada (fin del sub-workflow).

#### Cron nuevo: `Actualizar planilla stock`

Mismo patrón que los demás crons de esta etapa (`Enviar cierre de día`,
`Barrido de turnos sin confirmar`, `Enviar recuento`): 2 nodos.

**Nodo 1: `Schedule Trigger`** — diario, 07:00 hora {{CIUDAD}} (mismo huso que ya
usa el resto de los crons del proyecto).

**Por qué hace falta el cron además del disparo por movimiento**: `días que
dura`/`fecha estimada de agotamiento` se recalculan a partir de la fecha de
hoy — si un insumo no tiene ningún movimiento nuevo, esas dos columnas igual
tienen que correrse un día. Sin el cron, la planilla se queda con la cuenta
vieja hasta el próximo movimiento real.

**Nodo 2: `Call 'Sincronizar planilla de stock'`** (`Execute Workflow`,
`n8n-nodes-base.executeWorkflow`) → llama al sub-workflow de arriba, con
**`consultorio_id` = `1`** (literal, tipeado a mano en el campo del input, no
una expresión) en la pestaña "Workflow Inputs" del nodo. **Queda inactivo
hasta el paso 46** (misma guarda que el resto de esta etapa — igual no hay
nada que ocultar corriendo sobre datos de prueba, pero mantiene el mismo
criterio que los otros crons).

#### Enganche en los 3 lugares que escriben `movimientos_stock`

Mismo nodo (`Execute Workflow` → `Sincronizar planilla de stock`, con
`consultorio_id` = `1` literal en "Workflow Inputs") agregado como rama en
paralelo, **no** en la cadena de la respuesta real — igual que los eventos de
Calendar del paso 39b, con **`On Error → Continue`** para que un fallo de
Sheets nunca tire abajo la escritura real de stock
(`project_patron_error_no_capturado_tira_respuesta`).

| Workflow | Nodo del que sale la rama nueva | Nodo(s) que ya salen de ahí (no se tocan) |
|---|---|---|
| `Ajustar stock` (`EDgQdsBlFBtw5kWW`) | `Actualizar stock_actual` | `Respuesta ok` |
| `Registrar cierre de día` (`fsXcGxrDrZO6IbQS`) | `Registrar cierre` | `Armar respuesta` |
| `Registrar recuento` (`dMjF0o2XoLA8Ykgn`) | `Execute a SQL query` | `Armar respuesta` |

**Corrección real al construirlo (2026-09-22): NO va en paralelo, va en serie
y ANTES del nodo de respuesta.** El diseño original de "rama en paralelo"
estaba mal: el nodo `toolWorkflow` que usa el agente "Stock" para llamar a
estos 3 workflows documenta explícitamente que "looks in the last node for
the response" — con dos ramas terminales, el último nodo que ejecuta pasa a
ser el que responde al agente, y no hay garantía de que sea el nodo de
respuesta real y no el de Sheets. La cadena correcta es:

`<nodo Postgres real>` → `Call 'Sincronizar planilla de stock'` (con **On
Error → Continue**) → `<nodo de respuesta real>`

Esto exige además nombrar explícitamente el nodo de origen en el nodo de
respuesta, porque insertar algo en el medio rompe cualquier `$json`/`$input`
que asumiera que el nodo anterior era el Postgres:

| Workflow | Cadena correcta | Fix de referencia necesario en el nodo de respuesta |
|---|---|---|
| `Ajustar stock` | `Actualizar stock_actual` → `Call` → `Respuesta ok` | En `Respuesta ok`, las dos apariciones de `$json.stock_actual` pasan a `{{ $('Actualizar stock_actual').item.json.stock_actual }}` |
| `Registrar cierre de día` | `Registrar cierre` → `Call` → `Armar respuesta` | En `Armar respuesta`, `$input.first().json.resultado` pasa a `$('Registrar cierre').first().json.resultado` |
| `Registrar recuento` | `Execute a SQL query` → `Call` → `Armar respuesta` | En `Armar respuesta`, `$input.first().json.resultado` pasa a `$('Execute a SQL query').first().json.resultado` |

El **On Error → Continue** en el nodo de Sheets sigue siendo necesario: si
Sheets falla, la cadena sigue igual hacia la respuesta real, que ya no
depende de lo que haya pasado en el nodo de Sheets gracias al fix de
referencias de arriba.

39b. **Eventos en el calendario del consultorio para los días de compra y de
    recuento (decisión 30).** Dos formas distintas, porque los dos días no son
    igual de fijos:

    - **Compras: un evento recurrente, creado una sola vez.** `dia_compras` es
      un día de la semana, así que alcanza un evento de día completo con
      `RRULE` (`FREQ=WEEKLY;BYDAY=…`). Se crea al configurar el consultorio y
      **no necesita cron ni flujo nuevo**. **Actualizado por la decisión 31**:
      `dia_compras` ya no existe. El evento se repite cada
      `dias_entre_compras` días desde `proxima_compra`
      (`FREQ=DAILY;INTERVAL=N`, con `DTSTART` en `proxima_compra`). Sigue
      siendo recurrente y creado una sola vez, pero hay que recrearlo si
      cambian la frecuencia o si una compra se corre de fecha.
    - **Recuento: un evento puntual, creado como cola del flujo del paso 36.**
      Acá la fecha se mueve (la decisión 25 la deriva del último recuento), así
      que un recurrente fijo se desincronizaría apenas se atrasen una vez. Pero
      **no hace falta un cron nuevo**: cuando el paso 36 registra un recuento,
      dos nodos más al final crean el evento del siguiente, con fecha
      `último + frecuencia_recuento`. Si todavía no hay ningún `recuento`
      previo, la semilla es la fecha del corte (paso 46).

    **Detalles que hay que respetar:**

    | Punto | Qué hacer | Por qué |
    |---|---|---|
    | Calendario | `SELECT DISTINCT google_calendar_id FROM clientes WHERE consultorio_id = $1 AND rol = 'dentista' AND google_calendar_id IS NOT NULL` | El id vive en `clientes`, **no** en `consultorios`. Dentista A y Dentista B comparten el mismo valor (`<GCAL_ID_4>@group.calendar.google.com`): sin `DISTINCT` se crean dos eventos idénticos |
    | Nodo | `HTTP Request` con credencial predefinida `Google Calendar - Clínica rosario` (`PlZ11gRe5Yc83HUJ`) | El nodo nativo `googleCalendar` v1.3 tira 400 al crear eventos (`REFERENCES.md`). Es como escriben en Calendar los 4 flujos que ya lo hacen |
    | Tipo de evento | Día completo (`start.date` / `end.date`, no `dateTime`) y `transparency: transparent` | Que no ocupe una franja ni figure como ocupado, aunque hoy nada lo lea |
    | Errores | `On Error → Continue` en el nodo de Calendar | La credencial caduca cada 7 días (ver abajo). Un fallo al crear el evento no puede tirar abajo el registro del recuento — es el patrón de `project_patron_error_no_capturado_tira_respuesta` |
    | Cuándo se activa | Con el corte (paso 46), igual que los crons | Necesita `dia_compras` y `frecuencia_recuento` reales, que están en la tanda única |

    **Por qué esto no puede romper la agenda**: ni `Consultar disponibilidad`
    ni `Revalidar slot libre` leen Google Calendar — son 100% Postgres
    (`turnos` + `bloqueos_agenda`). Calendar es espejo de salida, write-only.
    Un evento de "día de compras" no bloquea ningún horario ni se confunde con
    un turno.

    **Por qué el de compras se crea una sola vez**: la credencial OAuth de
    Google está en modo "Testing" y Google caduca el refresh token **cada 7
    días** (`futuras mejoras/google-oauth-produccion.md`). Un evento creado una
    sola vez es inmune a eso; un cron semanal habría fallado cada 7-10 días.

    **Lo que el evento NO hace**: no reemplaza al mensaje de WhatsApp. Es un
    recordatorio pasivo y no recibe respuestas — la lista de compra y el pedido
    de recuento siguen llegando por el bot, que es lo único que puede leer la
    contestación. La lista tampoco va dentro del evento: cambia todos los días
    y quedaría vieja.

### Pruebas del paso 38/39 (sesión 13, 2026-09-22) — ✅ CERRADO

Retomado con el handoff de la sesión 12 (construido, 3 bugs corregidos, sin
terminar de probar). Se probaron los 3 caminos que escriben `movimientos_stock`
y se encontraron y corrigieron 2 bugs reales más, ninguno de diseño:

1. **Conversación de WhatsApp con Dentista A, retomada**: contestó "anestesia"
   (singular, resolviendo la fragilidad de `ILIKE` contra "anestesias" plural
   que había dejado colgada la sesión 12) → `Ajustar stock` → `Registrar
   cierre de día` (ejec. 9036: turno 99 atendido, 6 movimientos, Anestesia
   80→78) → `Sincronizar pantalla de stock` (ejec. 9037) → confirmado en la
   planilla real por captura de Dueño (tras recargar la página — la primera
   captura mostraba datos viejos por caché del navegador, no un bug).
2. **`Registrar recuento` ("Guantes 300, barbijos 180"), primer intento sin
   sincronizar**: la ejecución (9046) corrió con una versión vieja del
   workflow (3 nodos, sin el enganche a `Sincronizar pantalla de stock`, nodo
   SQL con el nombre viejo "Execute a SQL query") a pesar de que la API ya
   mostraba el workflow actualizado con los 4 nodos. Causa: Dueño había
   guardado el cambio pero no lo había **publicado** — n8n sigue sirviendo la
   versión vieja del sub-workflow activo hasta que se publica. Publicado y
   reprobado (ejec. 9053): sync corrió completo (Guantes 300, Barbijos 180 en
   la planilla).
3. **Bug real encontrado en la prueba anterior: "Último movimiento" en hora
   UTC, no hora {{CIUDAD}}.** `created_at` es `timestamptz` y `to_char` lo
   formatea en la zona horaria de la sesión de Postgres (UTC), no en
   `America/Argentina/Buenos_Aires`. Fix aplicado en la query de `Consultar
   stock de planilla` (ver el bloque de la query más arriba). **Primer intento
   de fix con error de sintaxis** (ejec. 9062: `AT TIME ZONE` quedó como
   argumento separado por coma dentro de `to_char(...)` en vez de aplicarse al
   valor del subselect) — corregido y reprobado (ejec. 9074): Guantes en 320
   con `ultimo_movimiento: "22/09/2026 15:30"`, ejecución real a las 18:30 UTC.
   Ambos errores de este punto y del punto 2 los absorbió el `On Error →
   Continue` del enganche: la escritura real de stock nunca se vio afectada,
   solo faltó sincronizar la planilla hasta corregirlos.
4. **Base de prueba restaurada** tras las pruebas: turnos 97-101 en
   `confirmado`, stock original (335/200/300/250/80/150 para los insumos
   1-6), y de vuelta a los 3 movimientos viejos (se borraron los 12
   movimientos de prueba, ids 208 a 219). La planilla de Sheets quedó con los
   valores de la última prueba (no había forma de volver a disparar el sync
   desde la sesión de Claude) — se actualiza sola con la próxima prueba real
   o un test manual en n8n.

**✅ Paso 38/39 CERRADO end-to-end.** Sigue pendiente el paso 27
(documentación de nodo/index/node-list, postergado desde varias sesiones
atrás) y el paso 39b (eventos de calendario), que espera el corte (paso 46).

### Diseño de nodos — paso 39c ✅ CERRADO (2026-09-23, sesión 17; probado 5/5, sesiones 22 y 24): historial de movimientos por mes

39c. **Pestaña "Movimientos <mes> <año>" en la planilla de stock (decisión
    34).** Se agrega al final del sub-workflow `Sincronizar planilla de
    stock`. No hay que tocar nada más: los 3 enganches (`Ajustar stock`,
    `Registrar cierre de día`, `Registrar recuento`) y el cron de las 07:00
    ya llaman a ese sub-workflow, y los 3 enganches ya tienen **On Error →
    Continue**, así que un fallo de esta parte nunca tira abajo la escritura
    real de stock.

**Cómo funciona**: en cada sincronización se vacía y se reescribe entera la
pestaña del mes en curso, igual que la pestaña `Stock`. Son pocas filas por
mes, así que no vale la pena sumar filas de a una. La pestaña se crea sola
la primera vez que se sincroniza en un mes nuevo. **El día 1 también se
reescribe el mes anterior**, para que no se pierda un movimiento de las
últimas horas del mes si esa sincronización había fallado.

**Por qué se escribe con un HTTP Request y no con el nodo de Google Sheets**:
`Append Row` ubica cada dato según los encabezados de la fila 1, así que no
puede escribir títulos de día, encabezados repetidos por día ni filas vacías
entre días. La API de Sheets recibe la hoja entera como tabla (lista de
filas) en una sola llamada, con la misma credencial OAuth2 de Sheets. Crear
y vaciar la pestaña sí se hace con el nodo de Sheets (`Sheet → Create` y
`Sheet → Clear`, confirmados en el nodo v4.7).

**Costo**: suma 3 llamadas a Google por sincronización (crear, vaciar,
escribir), o sea 1 o 2 segundos más antes de que el bot confirme un ajuste,
porque la sincronización va en serie antes de la respuesta (corrección de
los pasos 38/39).

**Antes de armarlo**: copiar el ID de la planilla, que es la parte de la URL
entre `/d/` y `/edit`. Lo usa el nodo 10.

#### Nodos nuevos del sub-workflow `Sincronizar pantalla de stock`

Van a continuación de `Escribir filas`, en serie: `Escribir filas` →
5 → 6 → 6b → 7 → 8 → 9 → 10. El 6b recibe además una segunda flecha
directa desde el 5 (ver nodo 6b).

**Nodo 5: `Meses a sincronizar`** (`n8n-nodes-base.code`, modo **Run Once for
All Items**)

**Por qué "Run Once for All Items"**: `Escribir filas` devuelve un ítem por
insumo. En el otro modo este nodo correría una vez por insumo.

```js
const MESES = ['enero','febrero','marzo','abril','mayo','junio','julio',
  'agosto','septiembre','octubre','noviembre','diciembre'];
const consultorio_id = $('When Executed by Another Workflow').first().json.consultorio_id;
const hoy = DateTime.now().setZone('America/Argentina/Buenos_Aires');

// El día 1 también se reescribe el mes anterior (por si la última
// sincronización de ese mes falló).
const meses = hoy.day === 1 ? [hoy, hoy.minus({ months: 1 })] : [hoy];

return meses.map(m => ({
  json: {
    consultorio_id,
    mes: m.toFormat('yyyy-MM'),
    pestana: `Movimientos ${MESES[m.month - 1]} ${m.year}`,
  },
}));
```

**Conecta a:** `Crear pestaña del mes` **y** `Esperar pestaña` (input 2).
Son dos flechas que salen del mismo nodo.

**Nodo 6: `Crear pestaña del mes`** (`n8n-nodes-base.googleSheets`, v4.7;
en n8n quedó con el nombre `Create sheet`)

| Campo | Valor |
|---|---|
| Resource | Sheet |
| Operation | Create |
| Document | la planilla de stock (de la lista) |
| Title | `={{ $json.pestana }}` |
| Settings → On Error | **Continue** |
| Settings → Always Output Data | **activado** |

**Por qué On Error → Continue**: salvo la primera vez de cada mes, la pestaña
ya existe y Google devuelve error. Ese error es lo normal, así que se sigue
de largo.

**Corrección (2026-09-23, ejec. 9163)**: el diseño original suponía que el
error salía como un ítem y el flujo seguía. No es así: cuando la pestaña ya
existe, el nodo termina "bien" pero **sin ningún ítem**, y el sub-workflow
se corta ahí sin avisar. Always Output Data hace que salga un ítem vacío,
y con eso alcanza los días 2 a 31 (un solo mes). **El día 1 no alcanza**,
porque se sincronizan dos meses:
- Primera sincronización del día 1: la pestaña del mes nuevo se crea (sale 1
  ítem) y la del mes anterior da error (no sale nada). Como salió algo,
  Always Output Data no actúa, así que el mes anterior no se vacía ni se
  consulta. Además, el nodo 9 igual recorre los dos meses y le escribe
  "Sin movimientos este mes todavía." en A1, encima de lo que había.
- Siguientes sincronizaciones del día 1: las dos pestañas ya existen, sale
  **un solo** ítem vacío ligado a los dos meses, y `.item` no sabe a qué
  mes corresponde (error o un solo mes vaciado).

Por eso lo que sale de este nodo no se usa más: el 6b espera a que termine
y pasa adelante los ítems de `Meses a sincronizar`.
**Conecta a:** `Esperar pestaña` (input 1).

**Nodo 6b: `Esperar pestaña`** (`n8n-nodes-base.merge`, v3)

| Campo | Valor |
|---|---|
| Mode | Choose Branch |
| Output Type | Wait for Both Inputs to Arrive |
| Output | Input 2 Data |
| Input 1 | ← `Crear pestaña del mes` |
| Input 2 | ← `Meses a sincronizar` |

**Por qué**: el Merge no arranca hasta que terminan las dos entradas. Así la
pestaña siempre está creada antes de vaciarla, pero lo que sigue adelante son
los ítems de `Meses a sincronizar`: uno por mes y bien ligados. No importa
cuántos ítems saque el nodo 6 (0, 1, 2 o un error). Los nodos 7 a 9 siguen
leyendo `$('Meses a sincronizar').item`, así que no hay que cambiar ninguna
expresión. Always Output Data en el nodo 6 sigue haciendo falta: asegura
que a la entrada 1 llegue algo, así el Merge no se queda esperando.
**Conecta a:** `Vaciar pestaña del mes` (sacar la conexión directa
`Crear pestaña del mes` → `Vaciar pestaña del mes`).

**Nodo 7: `Vaciar pestaña del mes`** (`n8n-nodes-base.googleSheets`, v4.7)

| Campo | Valor |
|---|---|
| Resource | Sheet |
| Operation | Clear |
| Document | la planilla de stock |
| Sheet | **By Name**: `={{ $('Meses a sincronizar').item.json.pestana }}` |
| Clear | Whole Sheet |

**Conecta a:** `Consultar movimientos del mes`.

**Nodo 8: `Consultar movimientos del mes`** (`n8n-nodes-base.postgres`, v2.6)

| Campo | Valor |
|---|---|
| Operation | Execute Query |
| Settings → Always Output Data | **activado** |

**Por qué Always Output Data**: un mes sin movimientos devuelve 0 filas y el
sub-workflow se cortaría acá sin reescribir la pestaña. El nodo 9 ya ignora
el ítem vacío (patrón `project_bug_alwaysoutputdata_fecha_vacia`).

**Campo: Query**
```sql
WITH mov AS (
  SELECT mv.*, i.nombre AS insumo, i.unidad_consumo,
         mv.created_at AT TIME ZONE 'America/Argentina/Buenos_Aires' AS local_ts,
         d.nombre AS dentista
  FROM movimientos_stock mv
  JOIN insumos i ON i.id = mv.insumo_id
  LEFT JOIN clientes d ON d.id = mv.dentista_id
  WHERE i.consultorio_id = $1
    AND mv.created_at >= (to_date($2, 'YYYY-MM')::timestamp AT TIME ZONE 'America/Argentina/Buenos_Aires')
    AND mv.created_at <  ((to_date($2, 'YYYY-MM') + interval '1 month')::timestamp AT TIME ZONE 'America/Argentina/Buenos_Aires')
),
-- Descuentos de turnos: una fila por turno, con lo que difiere de la receta
por_turno AS (
  SELECT m.turno_id,
         min(m.local_ts) AS local_ts,
         min(m.dentista) AS dentista,
         bool_and(m.confirmado) AS confirmado,
         string_agg(
           CASE WHEN -m.cantidad <> COALESCE(r.esperado, 0)
                THEN m.insumo || ' ' || trim_scale(-m.cantidad) || ' (receta ' || trim_scale(COALESCE(r.esperado, 0)) || ')'
           END, ', ' ORDER BY m.insumo
         ) AS cambios
  FROM mov m
  JOIN turnos t ON t.id = m.turno_id
  LEFT JOIN LATERAL (
    SELECT sum(rc.cantidad) AS esperado
    FROM recetas_consumo rc
    WHERE rc.consultorio_id = $1
      AND rc.insumo_id = m.insumo_id
      AND (rc.tratamiento_id IS NULL OR rc.tratamiento_id = t.tratamiento_id)
  ) r ON true
  WHERE m.tipo = 'consumo' AND m.turno_id IS NOT NULL
  GROUP BY m.turno_id
),
filas AS (
  SELECT p.local_ts,
         COALESCE(p.dentista, '—') AS dentista,
         'Turno '
           || CASE WHEN t.fecha <> p.local_ts::date THEN to_char(t.fecha, 'DD/MM') || ' ' ELSE '' END
           || to_char(t.hora_inicio, 'HH24:MI') || ' '
           || COALESCE(c.nombre, 'paciente') || ' (' || COALESCE(tr.nombre, 'sin tratamiento') || '): '
           || COALESCE('con cambios — ' || p.cambios, 'receta') AS que_paso,
         CASE WHEN p.confirmado THEN '—' ELSE 'sin confirmar (descuento automático)' END AS motivo
  FROM por_turno p
  JOIN turnos t ON t.id = p.turno_id
  LEFT JOIN clientes c ON c.id = t.cliente_id
  LEFT JOIN tratamientos tr ON tr.id = t.tratamiento_id
  UNION ALL
  -- Ajustes, compras y recuentos: una fila por insumo
  SELECT m.local_ts,
         COALESCE(m.dentista, '—'),
         initcap(m.tipo) || ': ' || m.insumo || ' '
           || CASE WHEN m.cantidad > 0 THEN '+' ELSE '−' END
           || trim_scale(abs(m.cantidad)) || ' '
           || CASE WHEN abs(m.cantidad) = 1 OR m.unidad_consumo = 'ml' THEN m.unidad_consumo
                   WHEN m.unidad_consumo ~ '[aeiou]$' THEN m.unidad_consumo || 's'
                   ELSE m.unidad_consumo || 'es' END,
         COALESCE(NULLIF(trim(m.nota), ''), '—')
  FROM mov m
  WHERE NOT (m.tipo = 'consumo' AND m.turno_id IS NOT NULL)
)
SELECT $2 AS mes,
       to_char(local_ts, 'YYYY-MM-DD') AS dia,
       to_char(local_ts, 'HH24:MI') AS hora,
       dentista, que_paso, motivo
FROM filas
ORDER BY local_ts DESC
```

**Campo: Query Replacement**
```
={{ [$('Meses a sincronizar').item.json.consultorio_id, $('Meses a sincronizar').item.json.mes] }}
```

**Detalles de la query**:
- Los límites del mes se calculan en hora de {{CIUDAD}}: un ajuste del 31/08 a
  las 20:30 (23:30 UTC) cae en agosto, no en septiembre.
- Si el turno es de otro día que el descuento (el barrido de las 06:00
  descuenta los turnos del día anterior), la fila muestra la fecha del turno
  ("Turno 21/09 15:00 …").
- La comparación con la receta suma kit base + extras del tratamiento,
  igual que el cierre. Como en el cierre el ajuste **reemplaza** la cantidad
  de la receta (regla 8 del prompt de Stock), la cantidad guardada ya es el
  total usado.
- El plural de la unidad sale de `unidad_consumo`: par → pares, unidad →
  unidades, envase → envases, uso → usos; ml queda igual.

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** `Armar hoja del mes`.

**Nodo 9: `Armar hoja del mes`** (`n8n-nodes-base.code`, modo **Run Once for
All Items**)

```js
const DIAS = ['domingo','lunes','martes','miércoles','jueves','viernes','sábado'];
// Con Always Output Data, un mes sin movimientos llega como {} → se descarta.
const filas = $input.all().map(i => i.json).filter(f => f.dia);

return $('Meses a sincronizar').all().map(m => {
  const values = [];
  let diaActual = null;
  // Las filas ya vienen del movimiento más nuevo al más viejo.
  for (const f of filas.filter(f => f.mes === m.json.mes)) {
    if (f.dia !== diaActual) {
      if (diaActual !== null) values.push(['']);
      const fecha = DateTime.fromISO(f.dia);
      values.push([`${DIAS[fecha.weekday % 7].toUpperCase()} ${fecha.toFormat('dd/MM')}`]);
      values.push(['Hora', 'Dentista', 'Qué pasó', 'Motivo']);
      diaActual = f.dia;
    }
    values.push([f.hora, f.dentista, f.que_paso, f.motivo]);
  }
  if (values.length === 0) values.push(['Sin movimientos este mes todavía.']);
  return { json: { pestana: m.json.pestana, values } };
});
```

**Por qué recorre `Meses a sincronizar` y no las filas**: así cada mes sale
con su hoja aunque no tenga movimientos. Si no, un mes vacío quedaría en
blanco sin ninguna explicación.
**Conecta a:** `Escribir hoja del mes`.

**Nodo 10: `Escribir hoja del mes`** (`n8n-nodes-base.httpRequest`)

| Campo | Valor |
|---|---|
| Method | PUT |
| URL | `=https://sheets.googleapis.com/v4/spreadsheets/<ID de la planilla>/values/{{ encodeURIComponent("'" + $json.pestana + "'!A1") }}?valueInputOption=RAW` |
| Authentication | Predefined Credential Type |
| Credential Type | Google Sheets OAuth2 API → la misma credencial de la planilla |
| Send Body | activado, **JSON** |
| JSON | `={{ { values: $json.values } }}` |

**Por qué `RAW`**: con la otra opción (`USER_ENTERED`), Google interpreta el
contenido: "09:40" pasaría a ser una hora con formato y un texto que empiece
con "+" o "=" podría tomarse como fórmula. `RAW` guarda el texto tal cual.
**Conecta a:** nada (fin del sub-workflow).

#### Pruebas del paso 39c

La consulta del nodo 8 ya se probó en la base (sesión 17), sin escribir
nada: los movimientos de prueba se simularon con un CTE que tapaba la tabla.
Con los 3 ajustes reales de Dentista A más cierres simulados de los turnos 97
(receta justa), 99 (anestesia 2 en vez de 1) y 101 (barrido sin confirmar),
más una compra, un recuento y un ajuste del 31/08:
- 97 → "Turno 09:00 Dueño (Limpiezas): receta".
- 99 → "Turno 11:00 Dueño (Extracciones): con cambios — Anestesia (carpule)
  2 (receta 1)".
- 101 → "Turno 21/09 15:00 Dueño (Tratamientos de conducto): receta", en el
  día 22/09 a las 06:00 y con "sin confirmar (descuento automático)".
- El ajuste del 31/08 quedó afuera de septiembre. Horas en hora de {{CIUDAD}}.

**Cuando Dueño lo arme en n8n:**
1. Disparar el sub-workflow a mano con `consultorio_id = 1`. Se tiene que
   crear la pestaña "Movimientos septiembre 2026" con los 3 ajustes de
   Dentista A (16/09 arriba, 15/09 abajo).
2. Dispararlo otra vez: tiene que quedar igual, sin duplicar filas (el error
   de "la pestaña ya existe" se sigue de largo).
3. Por WhatsApp, un ajuste con motivo ("se me rompieron 2 pares de guantes").
   Tiene que aparecer arriba de todo, en el día de hoy, con dentista y
   motivo.
4. Un cierre de día sobre los turnos 97-101 (sirven hasta el 24/09) con un
   cambio ("usé 2 anestesias en la extracción"). Tiene que salir una fila
   por turno y la de la extracción con el cambio. Después Claude restaura la
   base (movimientos de prueba, stock y estado de los turnos), igual que en
   la sesión 13.
5. **Caso del día 1** (se agregó después de la ejec. 9163, ver nodo 6b). En
   `Meses a sincronizar` cambiar por un rato `hoy.day === 1` por `true` y
   disparar el sub-workflow **dos veces**:
   - 1ª: se crea "Movimientos agosto 2026" y la de septiembre ya existía
     (caso mezclado). Las dos pestañas tienen que quedar escritas, y la de
     septiembre con sus movimientos, no con "Sin movimientos este mes
     todavía.".
   - 2ª: las dos ya existen. En la ejecución tienen que verse 2 ítems en
     `Esperar pestaña` y 2 en `Escribir hoja del mes`, y las dos pestañas
     tienen que quedar iguales que en la 1ª.
   Después volver a `hoy.day === 1`, borrar la pestaña de agosto si no se
   quiere y **publicar** el workflow (el borrador con Always Output Data del
   23/09 16:29 todavía no estaba publicado).

**Estado (2026-09-23, revisión de ejecuciones):**
- Ejec. 9162: la pestaña de septiembre se creó bien y la consulta del nodo 8
  falló por un bloque `SELECT m.local_ts, …` pegado dos veces. **Ya está
  corregido** en n8n.
- Ejec. 9163: se cortó en `Create sheet` con 0 ítems porque la pestaña ya
  existía (ver la corrección del nodo 6). Always Output Data ya está en el
  borrador, pero sin publicar. **Falta**: agregar el nodo 6b, publicar y
  correr las pruebas 1, 2 y 5.

**✅ CERRADO (2026-09-23, sesión 24) — prueba 5, caso del día 1**: se cambió
`Meses a sincronizar` a mano (`const meses = [hoy, hoy.minus({ months: 1
})];`, sin el `if` del día 1) y se disparó el sub-workflow dos veces
seguidas.
- 1ª corrida (ejec. 9294): `Esperar pestaña` y `Escribir hoja del mes` con 2
  ítems. Se creó "Movimientos agosto 2026" (`Sin movimientos este mes
  todavía.`, correcto, no hay datos reales de agosto) y "Movimientos
  septiembre 2026" quedó con sus 4 movimientos reales de Dentista A, sin
  pisarse.
- 2ª corrida (ejec. 9295): mismos 2 ítems en los mismos nodos, las dos
  pestañas quedaron idénticas a la 1ª corrida — nada duplicado ni pisado
  distinto.
- Dueño revirtió `Meses a sincronizar` al `if (hoy.day === 1)` original y
  **publicó** el workflow (seguía sin publicar desde el borrador del 23/09
  16:29 con Always Output Data).

**Paso 39c queda 5/5, completo.**

### Escalón 3 — listas de compra

40. Cálculo diario de `consumo_diario` y fecha de agotamiento por insumo,
    tomando el mayor entre histórico y proyección de la agenda (decisión 10),
    **por tratamiento** (decisión 31). **Vistas aplicadas y verificadas
    (sesión 14); falta que la planilla las lea (Dueño, un cambio de query).**
40b. Estado de compra en la planilla (rojo/naranja/gris, decisión 33). **SQL
    verificada en la base (sesión 16); falta que Dueño cambie la query, el
    mapeo y arme el formato condicional en Sheets.** Reemplaza el cambio de
    query pendiente del paso 40: con pegar esta alcanza para los dos.
41. Generación de la lista el día previo a `proxima_compra` (decisión 31),
    agrupada por proveedor, con `cantidad_sugerida` por la fórmula de la
    decisión 22. **SQL verificada en la base (sesión 14); falta que Dueño arme
    el sub-workflow y el cron.**
42. ✅ (15/10) Envío a todos los dentistas del consultorio y pipeline de confirmación por
    excepción: cierra la lista, registra los movimientos de entrada y avisa al
    resto que ya está cargada.
43. ✅ (15/10) Alerta inmediata para insumos críticos fuera del día fijo (decisión 12).
    Los dos construidos, probados (P1-P3) y publicados, salvo el cron
    `Generar lista de compra`, que queda en borrador hasta el paso 46. Plan
    archivado en `Archivo/Stock/planes/2026-10-15-lista-y-criticos.md`.
    (10/11) El borrador ya se reintenta solo: marca la lista recién después de
    que le llega a alguien, y si no llega vuelve a probar a las 13 y a las 17
    (cambia las decisiones 6 y 13 de ese plan). Plan
    `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md`.

> 🔴 **(2026-10-12) Dueño: los pasos 42 y 43 se construyen YA**, apenas se
> cierre el cuestionario de la clínica (`today's plan/cuestionario-clinica.md`,
> bloque E, que les cuenta cómo funcionan). El plan propio se crea en una
> conversación nueva, para no mezclar contextos. Antes de diseñar el 42, leer
> el bloque "Pendiente para el paso 42" (más abajo, en el diseño del paso 41)
> y el tema 18 de `hallazgos-documentacion.md`.
>
> **(2026-10-12) Plan propio escrito:** `Archivo/Stock/planes/2026-10-15-lista-y-criticos.md`
> (tamaño L, etapa 1: falta revisión de Codex y OK de Dueño). Todo el diseño
> de los pasos 42 y 43 vive ahí, no acá.

### Diseño — paso 40 (2026-09-22, sesión 14): vistas de consumo por tratamiento

> Reemplaza un primer diseño de esta misma sesión (columna
> `consumo_diario_calculado` + promedio de 30 días por insumo) que se descartó
> antes de construirlo. El porqué está en la decisión 31 y en `-proceso.md`.

**✅ Aplicado en la base y verificado (migración
`stock_prediccion_por_tratamiento`, 2026-09-22).** Qué incluye la migración:

- `consultorios`: columnas nuevas `fecha_inicio_stock date`, `proxima_compra
  date` y `dias_entre_compras smallint` (CHECK > 0). Se eliminó
  `dia_compras` con su CHECK: estaba en `NULL` y ningún flujo la leía.
- Tabla nueva `ritmo_tratamientos (consultorio_id, tratamiento_id,
  por_semana)`, con PK en los dos ids. Tiene RLS activado sin políticas y
  GRANT a `n8n_app`, igual que el resto de las tablas: `n8n_app` tiene
  `BYPASSRLS`.
- `listas_compra.motivo`: el CHECK pasó a `'programada','critico'` (antes
  `'semanal'`, que ya no describe la compra).
- Vista `ritmo_tratamientos_esperado`: una fila por consultorio y tipo de
  tratamiento, con `dias_historia`, `agendados_14d`, `atendidos`,
  `ritmo_historico`, `ritmo_estimado`, `ritmo_agenda`,
  `esperados_por_semana` y `fuente` (`agenda`/`historico`/`estimado`). Sirve
  para explicar de dónde sale cada número.
- Vista `consumo_diario_insumos`: `insumo_id`, `consultorio_id`,
  `consumo_diario` y `fuente` (`recetas`/`estimado_manual`). Deja afuera el
  grupo 3 (sin receta y sin estimado).
- Las dos vistas son `security_invoker`, con REVOKE a `anon`/`authenticated`
  y SELECT a `n8n_app`. "Hoy" se calcula en hora de {{CIUDAD}}, no con
  `CURRENT_DATE` (que en esta conexión es UTC).
- Semilla de prueba en `ritmo_tratamientos`, consultorio 1: limpiezas 5,
  restauraciones 4, blanqueamientos 2, extracciones 3, y 1 o 2 del resto (20
  por semana en total). Se reemplaza en el corte.

**Verificación (sesión 14), las tres situaciones, contra la cuenta a mano:**

1. Sin corte (`fecha_inicio_stock` NULL), manda el estimado: guantes 2,857/día
   (20/7), eyectores 5,714 (kit ×2), anestesia 0,429 (3 extracciones/7), gel
   0,571 (2 blanqueamientos × 2 ml / 7), hipoclorito 2,857, adhesivo 0,571.
   Silano (grupo 3) no aparece. ✅
2. Agenda cargada (10 blanqueamientos extra en los próximos 14 días, dentro de
   una transacción revertida): blanqueamientos pasan a 5,5/semana con fuente
   `agenda`, gel a 1,571 y guantes a 3,357 (el kit base también sube). ✅
3. Más de 28 días de historia (`fecha_inicio_stock` = hoy − 40, turno 97
   `atendido`, transacción revertida): el estimado deja de contar. Limpiezas
   con histórico 0,25 contra agenda 0,5 (gana la agenda), extracciones en
   0. ✅

**Falta (Dueño, en n8n): que la planilla lea la vista.** En el nodo
`Consultar stock de planilla` (sub-workflow `Sincronizar pantalla de stock`,
`Cycu3ROINJr965W0`) se reemplaza la query entera por esta. Cambian dos cosas:
el `LEFT JOIN` a la vista y `c.consumo_diario` en lugar de
`i.consumo_diario_estimado`. Query Replacement no cambia.

```sql
SELECT
  i.nombre AS insumo,
  concat(i.stock_actual, ' ', i.unidad_consumo) AS stock,
  CASE WHEN c.consumo_diario > 0
       THEN floor(i.stock_actual / c.consumo_diario)::int
       ELSE NULL END AS dias_dura,
  CASE WHEN c.consumo_diario > 0
       THEN to_char(CURRENT_DATE + (floor(i.stock_actual / c.consumo_diario) || ' days')::interval, 'DD/MM/YYYY')
       ELSE '—' END AS fecha_agotamiento,
  CASE WHEN c.consumo_diario > 0
            AND (i.stock_actual / c.consumo_diario) <= i.dias_alerta
       THEN 'Sí' ELSE 'No' END AS en_alerta,
  COALESCE(p.nombre, '—') AS proveedor,
  to_char(
    (SELECT MAX(m.created_at) FROM movimientos_stock m WHERE m.insumo_id = i.id) AT TIME ZONE 'America/Argentina/Buenos_Aires',
    'DD/MM/YYYY HH24:MI'
  ) AS ultimo_movimiento
FROM insumos i
LEFT JOIN consumo_diario_insumos c ON c.insumo_id = i.id
LEFT JOIN proveedores p ON p.id = i.proveedor_id
WHERE i.consultorio_id = $1 AND i.activo
ORDER BY i.nombre
```

No lleva nodos nuevos ni cron, porque la vista siempre está al día.
**Prueba**: disparar el sub-workflow a mano. En la planilla, "Días que dura"
de guantes tiene que pasar de ~27 (335/12, con el estimado viejo) a ~117
(335/2,857).

### Diseño de nodos — paso 41 ✅ CERRADO (2026-09-22, sesión 14; probado 2026-09-23, sesión 24): generar la lista de compras

**SQL escrita y verificada en la base** (transacción revertida): con compra
mañana cada 7 días, guantes en 30 y silano en 0, genera 2 listas. Proveedor
1: 1 caja de guantes. Sin proveedor: 1 frasco de adhesivo y 1 de silano. Da
igual que la cuenta a mano. Corrida dos veces seguidas, la segunda vence las 2
listas anteriores y crea 2 nuevas sin chocar con el índice único
`listas_una_pendiente_uq`.

#### Sub-workflow nuevo: `Generar lista de compra`

**Nodo 1: `When Executed by Another Workflow`**, con un input `consultorio_id`
(number).

**Nodo 2: `Generar lista`** (Postgres, Execute Query, credencial `Postgres
account`). Query Replacement: `={{ [$json.consultorio_id] }}`.

```sql
WITH co AS (
  SELECT id, proxima_compra, dias_entre_compras, dias_colchon_compra,
         (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date AS hoy
  FROM consultorios
  WHERE id = $1 AND proxima_compra IS NOT NULL AND dias_entre_compras IS NOT NULL
),
vencidas AS (
  UPDATE listas_compra l SET estado = 'vencida'
  FROM co
  WHERE l.consultorio_id = co.id AND l.estado = 'pendiente'
  RETURNING l.id
),
calculo AS (
  SELECT i.id AS insumo_id, i.nombre, i.unidad_compra, i.proveedor_id,
    CASE
      WHEN c.consumo_diario IS NULL OR c.consumo_diario = 0 THEN
        CASE WHEN i.stock_actual <= 0 THEN 1 ELSE 0 END
      ELSE GREATEST(0, ceil(
        (c.consumo_diario * (co.dias_entre_compras + co.dias_colchon_compra)
         - GREATEST(0, i.stock_actual - c.consumo_diario * GREATEST(0, co.proxima_compra - co.hoy)))
        / i.consumo_por_compra))
    END AS cantidad_sugerida
  FROM insumos i
  CROSS JOIN co
  LEFT JOIN consumo_diario_insumos c ON c.insumo_id = i.id
  WHERE i.consultorio_id = co.id AND i.activo
),
a_comprar AS (
  SELECT * FROM calculo WHERE cantidad_sugerida > 0
),
listas AS (
  INSERT INTO listas_compra (consultorio_id, proveedor_id, motivo)
  SELECT DISTINCT co.id, a.proveedor_id, 'programada'
  FROM a_comprar a CROSS JOIN co
  WHERE (SELECT count(*) FROM vencidas) >= 0
  RETURNING id, proveedor_id
),
items AS (
  INSERT INTO listas_compra_items (lista_id, insumo_id, cantidad_sugerida)
  SELECT l.id, a.insumo_id, a.cantidad_sugerida
  FROM a_comprar a
  JOIN listas l ON l.proveedor_id IS NOT DISTINCT FROM a.proveedor_id
  RETURNING lista_id, insumo_id, cantidad_sugerida
)
SELECT json_build_object(
  'listas_vencidas', (SELECT count(*) FROM vencidas)::int,
  'listas', COALESCE((
    SELECT json_agg(json_build_object(
      'lista_id', l.id::int,
      'proveedor', COALESCE(p.nombre, 'Sin proveedor'),
      'items', (SELECT json_agg(json_build_object(
                  'insumo', a.nombre,
                  'cantidad', it.cantidad_sugerida::float8,
                  'unidad', a.unidad_compra) ORDER BY a.nombre)
                FROM items it JOIN a_comprar a ON a.insumo_id = it.insumo_id
                WHERE it.lista_id = l.id)
    ) ORDER BY p.nombre NULLS LAST)
    FROM listas l LEFT JOIN proveedores p ON p.id = l.proveedor_id
  ), '[]'::json)
) AS resultado
```

**Por qué cada parte:**

- **Fórmula (decisión 22)**: `stock_al_comprar = stock − consumo × días hasta
  la compra`; `cobertura = dias_entre_compras + dias_colchon_compra`; se
  compra lo que falte para cubrirla, en unidad de compra y redondeado hacia
  arriba. Lo que se agota "un poco más adelante" entra solo, porque la
  cobertura mira hasta la compra siguiente más el colchón.
- **Hueco de la línea "Hueco a cubrir en el paso 41"**: un insumo sin consumo
  calculable (grupo 3, o sin receta ni estimado) entra con 1 unidad solo si
  está en 0.
- **Lista vieja sin confirmar**: se marca `vencida` y se genera una nueva con
  los números de hoy. `WHERE (SELECT count(*) FROM vencidas) >= 0` obliga a
  Postgres a ejecutar el `UPDATE` antes del `INSERT`; sin eso, el orden de los
  CTE que escriben no está garantizado y el `INSERT` podría chocar con el
  índice único de "una pendiente por proveedor".
- **Sin Code node ni `alwaysOutputData`**: el `SELECT` final es un agregado y
  devuelve **siempre una fila**, aunque no haya nada que comprar (`listas: []`)
  o el consultorio no tenga `proxima_compra`. El patrón "sub-workflow sin
  respuesta" no puede pasar acá.
- **Solo genera, no manda**: el envío por WhatsApp y la confirmación son el
  paso 42. El JSON `resultado` ya trae lo que va a necesitar el mensaje
  (proveedor, insumo, cantidad y unidad).

#### Cron nuevo: `Generar listas de compra` (inactivo hasta el paso 46)

**Nodo 1: `Schedule Trigger`**: todos los días, 09:00 hora {{CIUDAD}}.

**Nodo 2: `Consultorios que compran mañana`** (Postgres, Execute Query):

```sql
SELECT id::int AS consultorio_id
FROM consultorios
WHERE proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
  AND dias_entre_compras IS NOT NULL
```

**Nodo 3: `Call 'Generar lista de compra'`** (Execute Workflow): en "Workflow
Inputs", `consultorio_id` = `{{ $json.consultorio_id }}`. Acá sí va una
expresión, porque el valor sale de la query y no es un literal. Si no hay
ningún consultorio que compre mañana, el nodo 2 devuelve 0 filas y el flujo
termina sin hacer nada, que es lo correcto.

~~**Pendiente para el paso 42**: al confirmar la compra, correr `proxima_compra
= proxima_compra + dias_entre_compras`. Además hay que decidir qué pasa si
nadie confirma: si `proxima_compra` queda en el pasado, este cron no vuelve a
generar ninguna lista.~~ ✅ (15/10) Resuelto en el paso 42: `proxima_compra`
avanza sola, no cuando se confirma (decisión 5 de
`Archivo/Stock/planes/2026-10-15-lista-y-criticos.md`).

**Prueba (cuando Dueño lo arme)**: Claude pone en la base `proxima_compra =
mañana` y `dias_entre_compras = 7` en el consultorio 1, más un stock bajo en
guantes. Dueño ejecuta el cron a mano, Claude revisa `listas_compra` /
`listas_compra_items` y después restaura todo (`proxima_compra` en NULL,
listas de prueba borradas, stock original).

**✅ CERRADO (2026-09-23, sesión 24)**: Dueño armó el sub-workflow `Generar
lista de compra` y el cron `Generar listas de compra`. Prueba con
`proxima_compra` = mañana, `dias_entre_compras = 7`, guantes en 30 y silano
en 0: Dueño corrió el sub-workflow suelto (listas 7-8) y después el cron
completo (21:12:05), que venció esas dos y generó las listas 9-10 —
comportamiento esperado, ya anotado en el diseño ("corrida dos veces
seguidas, la segunda vence las 2 anteriores"). Resultado verificado contra
la base, coincide con la cuenta a mano: lista con proveedor 1 → 1 caja de
guantes; lista sin proveedor → 1 frasco de adhesivo y 1 de silano. Base
restaurada (`proxima_compra`/`dias_entre_compras` en NULL, stock de guantes
y silano a su valor original, las 4 listas de prueba borradas). Pendiente
para el paso 42, sin cambios: ver el bloque de arriba.

**🟡 Pendiente (2026-09-28): retest con datos reales, no sintéticos.** Dueño
corrió `Generar lista de compras` a mano con `consultorio_id = 1` (estado
real de la base, sin cargar nada de prueba) y no trajo ninguna lista. No es
un bug: `proxima_compra` y `dias_entre_compras` del Consultorio 1 siguen en
`NULL` (nunca se cargó un día de compra real), así que el CTE `co` de la
query da 0 filas y todo lo que sigue también — el `SELECT` final igual
responde `{"listas_vencidas": 0, "listas": []}`, sin error. Verificado
cruzando la ejecución (`01UuCF3kex78L22W`) contra `consultorios` e `insumos`
en Supabase. Esta prueba con datos sintéticos ya está cerrada (bloque de
arriba); lo que falta es correrla con un día de compra **real** cargado en
`consultorios.proxima_compra`/`dias_entre_compras` y con el inventario real
(no la semilla ficticia) — o sea, depende del corte a datos reales, Fase B
(ver `## El camino a producción son dos fases, NO dos sistemas`, más abajo
en este archivo).

### Diseño — paso 40b (2026-09-23, sesión 16): estado de compra en la planilla

Tres cambios, todos de Dueño: uno en n8n (query), otro en n8n (mapeo) y el
tercero en Google Sheets (encabezado + formato condicional). Sin nodos nuevos
ni cron: la sincronización ya corre por cron y después de cada movimiento.

**1. Nodo `Consultar stock de planilla`** (sub-workflow `Sincronizar pantalla
de stock`, `Cycu3ROINJr965W0`): reemplazar la query entera por esta. Query
Replacement no cambia (`={{ [$json.consultorio_id] }}`). Ya lee la vista
`consumo_diario_insumos`, así que el cambio pendiente del paso 40 queda
incluido.

```sql
WITH co AS (
  SELECT id, proxima_compra, dias_entre_compras, dias_colchon_compra,
         (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date AS hoy
  FROM consultorios
  WHERE id = $1
),
base AS (
  SELECT i.id, i.nombre, i.stock_actual, i.unidad_consumo, i.es_critico,
         i.dias_alerta, i.proveedor_id, c.consumo_diario,
         co.proxima_compra, co.dias_entre_compras, co.dias_colchon_compra, co.hoy,
         GREATEST(0, co.proxima_compra - co.hoy) AS dias_hasta_compra
  FROM insumos i
  JOIN co ON co.id = i.consultorio_id
  LEFT JOIN consumo_diario_insumos c ON c.insumo_id = i.id
  WHERE i.activo
),
con_estado AS (
  SELECT b.*,
    CASE
      WHEN b.stock_actual <= 0 THEN 'Comprar ya'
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
  FROM base b
)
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
    (SELECT MAX(m.created_at) FROM movimientos_stock m WHERE m.insumo_id = e.id) AT TIME ZONE 'America/Argentina/Buenos_Aires',
    'DD/MM/YYYY HH24:MI'
  ) AS ultimo_movimiento
FROM con_estado e
LEFT JOIN proveedores p ON p.id = e.proveedor_id
ORDER BY CASE e.estado WHEN 'Comprar ya' THEN 1
                       WHEN 'Sumar a la próxima compra' THEN 2
                       WHEN 'Sin datos' THEN 3
                       ELSE 4 END,
         e.nombre
```

**Por qué cada parte:**

- **Rojo, primera regla**: stock en 0, tenga o no consumo calculable. Cubre
  el "falta" del grupo 3 y los 7 insumos que se cargan en cero.
- **Rojo por fecha**: `stock <= consumo × días hasta la compra` (más el
  colchón si es crítico). Con `<=` y no `<`: llegar justo en 0 a la mañana
  del día de compra ya deja sin stock para los turnos de esa mañana.
- **Naranja**: la misma expresión que `Generar lista` (paso 41), sin el
  `ceil(… / consumo_por_compra)`, que es > 0 exactamente cuando lo de adentro
  es > 0. Así planilla y lista no pueden discrepar.
- **Compra atrasada**: `GREATEST(0, proxima_compra - hoy)` ya la trata como
  hoy (igual que el paso 41); lo que daría naranja pasa a rojo.
- **`fecha_agotamiento` con `hoy` de {{CIUDAD}}** en vez de `CURRENT_DATE`, que
  en esta conexión es UTC (entre las 21:00 y las 00:00 de {{CIUDAD}} daba un
  día de más).
- **La columna `en_alerta` desaparece**: la reemplaza `estado`.

**2. Nodo `Escribir filas`**: en el mapeo, cambiar la fila `En alerta` por
`Estado` con valor `={{ $json.estado }}`. El resto queda igual.

**3. En Google Sheets** (pestaña `Stock`):
- Renombrar el encabezado de la columna E de `En alerta` a `Estado`.
- Formato → Formato condicional, rango `A2:G1000`, "La fórmula personalizada
  es", tres reglas:

| Fórmula | Relleno |
|---|---|
| `=$E2="Comprar ya"` | rojo claro |
| `=$E2="Sumar a la próxima compra"` | naranja claro |
| `=$E2="Sin datos"` | gris claro |

El `$` antes de la `E` hace que se pinte la fila entera según la columna
Estado. El formato condicional no se borra cuando el sub-workflow vacía y
vuelve a escribir las filas, porque vive en la hoja y no en las celdas.

**Prueba (cuando Dueño lo arme)**: ejecutar el sub-workflow a mano. Hoy
ningún consultorio tiene `proxima_compra`, así que tiene que verse (corrido
en la base el 09-23): adhesivo de prueba en naranja (4 usos, dura 7 días),
silano en gris y el resto sin color, en ese orden. Para ver rojo y
naranja reales, Claude pone `proxima_compra` y stock bajo en la base, Dueño
ejecuta de nuevo y después Claude restaura todo.

**✅ CERRADO (2026-09-23, sesión 23) — probado con `proxima_compra` real:**

- Los 3 cambios (query, mapeo, formato condicional) están hechos en n8n y
  Sheets.
- **Bug real encontrado y corregido al aplicarlo**: las 3 reglas de formato
  condicional se habían escrito contra `$E2`/`A2:G1000` asumiendo que
  "Insumo" arranca en la columna A, pero la planilla real tiene una columna
  A vacía antes de "Insumo" — todo corrido un lugar. `Estado` quedó en **F**,
  no en E. Corregido a `$F2` con rango `B2:H1000` en las 3 reglas.
- **Caso base probado y correcto** (sesión 19): con todos los consultorios en
  `proxima_compra IS NULL` (estado real hoy), el adhesivo de prueba salió
  naranja, el silano gris y el resto sin color — tal cual lo esperado.
- **Prueba extra probada y correcta** (sesión 23): Claude cargó
  `proxima_compra` = hoy + 10 y `dias_entre_compras` = 30 en el Consultorio 1,
  y bajó el stock de Eyectores (id 4, a 40) y Agujas dentales (id 6, a 15)
  para forzar los dos casos que faltaban. Verificado primero contra la base
  con la query completa antes de pedirle a Dueño que corriera el
  sub-workflow. Resultado en la planilla, confirmado por Dueño: Eyectores y
  el Adhesivo de prueba en **rojo** (el adhesivo pasó de naranja a rojo
  porque ahora compara contra `proxima_compra` en vez de `dias_alerta` — con
  3 unidades y consumo diario ~0,57, no llega a los 10 días), Agujas
  dentales en **naranja real** (con 15 unidades y consumo diario ~0,43 llega
  a la próxima compra pero no a la siguiente: 15 − 0,43×10 ≈ 10,7 restantes,
  contra 0,43×37 ≈ 15,9 que necesita para el ciclo completo), Silano en
  **gris** (sin `consumo_diario`, no cambia con `proxima_compra`) y el resto
  sin color. Base restaurada (Eyectores 242, Agujas dentales 149,
  `proxima_compra`/`dias_entre_compras` del Consultorio 1 en NULL).

### Guarda de los crons de cierre y barrido (sesión 14, 2026-09-22)

Leído por MCP: `Enviar recuento` ya filtra bien (`JOIN consultorios` +
`hora_cierre_dia IS NOT NULL`). **`Enviar cierre de día` y `Barrido de turnos
sin confirmar` no**: su nodo `Dentistas a revisar` filtra por "el consultorio
tiene insumos activos", que da verdadero desde que existe la semilla. Por eso
el cierre le escribió a Dentista A el 20 y el 21/09. Se corrigen los dos para usar
la misma guarda que el resto: `hora_cierre_dia IS NOT NULL`. El barrido la
comparte porque solo tiene sentido cuando el cierre de día está funcionando.

`Enviar cierre de día` (`1nqFcnLYryrgBMPw`), nodo `Dentistas a revisar`:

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
  AND c.hora_cierre_dia IS NOT NULL
ORDER BY d.id
```

`Barrido de turnos sin confirmar` (`E4G8z2LvH7jl2XnI`), nodo `Dentistas a
revisar`:

```sql
SELECT d.id::int AS dentista_id
FROM clientes d
JOIN consultorios c ON c.id = d.consultorio_id
WHERE d.rol = 'dentista'
  AND c.hora_cierre_dia IS NOT NULL
ORDER BY d.id
```

Con `hora_cierre_dia` en `NULL`, los dos devuelven 0 filas y no hacen nada,
aunque alguien los active por error. **Efecto en las pruebas manuales**:
disparados a mano, tampoco hacen nada hasta el corte. Para probarlos hay que
poner `hora_cierre_dia` en un valor dentro de una prueba y volverlo a `NULL`
después.

**✅ CERRADO (2026-09-23)**: probado ejecutando solo el nodo `Dentistas a
revisar` de cada workflow (no el workflow completo, para no disparar el envío
real de WhatsApp) con `hora_cierre_dia = '20:00:00'` en el Consultorio 1.
`Enviar cierre de día` devolvió a Dentista A (9) y Dentista B (10) con sus datos
completos; `Barrido de turnos sin confirmar` devolvió los mismos dos
`dentista_id`. Antes de la guarda, los dos daban 0 filas con `NULL`. Base
restaurada (`hora_cierre_dia` de vuelta en `NULL`).

### Diseño — paso 34d (2026-09-23, sesión 21): elegir el insumo por lista, no por texto

*Diseñado por Opus a pedido de Dueño. Lo implementa Dueño (con Sonnet) en
n8n. Porqué completo en la decisión **35**; bitácora en
`control-de-stock-proceso.md`, `## Decisión 35 / paso 34d`.*

**El bug** (ejec. 9185, 23/09 18:43): "vinieron todos, pero en la extracción
usé 2 anestesias" → el agente llamó a `Consultar stock` con
`insumo_nombre: "anestesias"` (ejec. 9187), la consulta busca
`ILIKE '%anestesias%'`, el insumo se llama `Anestesia (carpule)` → 0 filas →
"No encontré ningún insumo cargado como 'anestesias'". `Ajustar stock` →
`Buscar insumo` tiene la misma búsqueda. `Registrar cierre de día` y
`Registrar recuento` no: ya reciben `insumo_id`.

**La idea**: la base deja de adivinar el insumo por texto. El agente ve la
lista del consultorio y elige él, como ya hace en el recuento (pipeline 4,
paso 2 del prompt). Ninguna herramienta que escribe en la base recibe un
nombre: todas reciben `insumo_id`.

Son tres cambios. Van juntos (el prompt v7 asume A y B), se publican juntos y
recién ahí se prueba.

#### A. `Consultar stock` (workflow `BcSkTYcF7NFZAuyK`): si el nombre no coincide, devolver la lista completa

**Nodo `Consultar stock del consultorio`**, reemplazar la query (el
`queryReplacement` no cambia):

```sql
WITH base AS (
  SELECT i.id, i.nombre, i.unidad_consumo, i.stock_actual, i.consumo_diario_estimado,
         i.dias_alerta, i.es_critico,
         CASE WHEN i.consumo_diario_estimado > 0
              THEN round(i.stock_actual / i.consumo_diario_estimado)
              ELSE NULL END AS dias_estimados_restantes
  FROM insumos i
  WHERE i.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)
    AND i.activo
), filtrado AS (
  SELECT * FROM base
  WHERE $2::text IS NULL OR unaccent(nombre) ILIKE unaccent('%' || $2 || '%')
)
SELECT *, true AS coincide_nombre FROM filtrado
UNION ALL
SELECT *, false AS coincide_nombre FROM base
WHERE NOT EXISTS (SELECT 1 FROM filtrado)
ORDER BY nombre
```

Si el nombre coincide con algo, devuelve lo mismo que hoy. Si no coincide con
nada, devuelve todos los insumos activos del consultorio con
`coincide_nombre = false`. Probada en la base (solo lectura) con
"anestesias" y el dentista 9: devuelve los 10 insumos, incluido
`Anestesia (carpule)`.

**Nodo `Code in JavaScript`**, reemplazar el código:

```js
const rows = $input.all().map(i => i.json).filter(r => r && r.id);
const coincide_nombre = rows[0]?.coincide_nombre ?? true;
const insumos = rows.map(({ coincide_nombre, ...r }) => r);
return [{ json: { cantidad: insumos.length, coincide_nombre, insumos } }];
```

`cantidad: 0` ahora solo pasa si el consultorio no tiene insumos cargados.

**Descripción de la tool `Call 'Consultar stock'`** (en el agente `Stock`):

> Consulta el stock de insumos del consultorio del dentista que está
> escribiendo. Si se pasa insumo_nombre, filtra por ese nombre (ignora
> tildes/mayúsculas, puede devolver varios). Si ese nombre no coincide con
> ningún insumo, devuelve el listado completo con coincide_nombre: false,
> para que elijas vos el insumo que corresponde. Si insumo_nombre va vacío,
> devuelve el listado completo. No pedir dentista_id, se completa solo.
> Devuelve {cantidad, coincide_nombre, insumos: [...]}, cada insumo con id,
> nombre, unidad_consumo, stock_actual, consumo_diario_estimado, dias_alerta,
> es_critico, dias_estimados_restantes. cantidad: 0 significa que el
> consultorio no tiene insumos cargados, no es un error.

#### B. `Ajustar stock` (workflow `EDgQdsBlFBtw5kWW`): recibir `insumo_id` en vez del nombre

1. **Trigger `When Executed by Another Workflow`**: cambiar el input
   `insumo_nombre` por `insumo_id`, tipo `number`. Los demás
   (`dentista_id`, `delta`, `nota`) quedan igual.
2. **Nodo `Buscar insumo`**, query nueva:
   ```sql
   SELECT id, nombre, stock_actual, unidad_consumo
   FROM insumos
   WHERE id = $2
     AND consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)
     AND activo
   ```
   `queryReplacement`: `={{ [$json.dentista_id, $json.insumo_id] }}`.
   El filtro por consultorio se queda: impide que un dentista toque un
   insumo de otro consultorio aunque el agente pase un id equivocado.
3. **Nodo `Evaluar coincidencias`**: como el id es único, el caso `ambiguo`
   desaparece. Código nuevo:
   ```js
   const rows = $input.all().map(i => i.json).filter(r => r && r.id);
   const trigger = $('When Executed by Another Workflow').first().json;

   if (rows.length === 0) {
     return [{ json: {
       resultado: 'no_encontrado',
       mensaje: 'Ese insumo no está cargado en tu consultorio.'
     } }];
   }

   return [{ json: {
     resultado: 'ok',
     insumo_id: rows[0].id,
     insumo_nombre: rows[0].nombre,
     unidad_consumo: rows[0].unidad_consumo,
     delta: trigger.delta,
     dentista_id: trigger.dentista_id,
     nota: trigger.nota ?? null
   } }];
   ```
   El resto del workflow no cambia: `Respuesta ok` ya arma el mensaje con el
   nombre real del insumo (`$('Evaluar coincidencias')…insumo_nombre`), así
   que la confirmación dice "Anestesia (carpule)" aunque el dentista haya
   escrito "anestesias".
4. **Tool `Call 'Ajustar stock'`** (en el agente `Stock`): refrescar el
   esquema de inputs para que aparezca `insumo_id` y desaparezca
   `insumo_nombre`. Valor de `insumo_id`:
   `={{ $fromAI('insumo_id', 'el campo id del insumo, sacado de Consultar stock', 'number') }}`.
   Descripción nueva:

   > Ajusta manualmente el stock de un insumo del consultorio del dentista
   > que está escribiendo: registra un movimiento de tipo 'ajuste' y
   > actualiza stock_actual en la misma operación. insumo_id es el campo id
   > que devolvió Consultar stock, nunca un nombre. delta va siempre con
   > signo (negativo resta, positivo suma) en la unidad_consumo del insumo —
   > nunca un valor final, nunca convertido de unidad de compra. nota es
   > opcional, un motivo corto. No pedir dentista_id, se completa solo.
   > Confirmar el cambio con el dentista antes de llamar a esta herramienta.
   > Devuelve resultado: 'ok' (con stock_actual y mensaje ya armado con el
   > nombre del insumo) o 'no_encontrado' (con mensaje).

#### C. Prompt de Stock v7 (`prompt de agentes/stock/prompt-stock.md`)

Agregar la entrada v7 en el encabezado del archivo (qué cambió y por qué,
apuntando a este paso) y actualizar ahí las descripciones de las dos tools
(A y B). Cambios en el System Message:

1. **Regla dura 11 nueva** (al final de las reglas duras, para no renumerar
   las que ya se citan por número):

   > 11. **Cómo elegir el insumo.** El dentista nombra los insumos como le
   >     sale ("anestesias", "carpules", "guantes"), no como están cargados.
   >     Elegí vos el insumo del listado que te devolvió "Consultar stock",
   >     con el mismo criterio del recuento: ignorá tildes, mayúsculas y
   >     plural, y aceptá sinónimos, abreviaturas o un nombre parcial.
   >     - Si hay **un solo** insumo que corresponde con claridad, usalo sin
   >       preguntar y **nombralo tal como está cargado** en la confirmación
   >       o en la respuesta (ej. "registré 2 de Anestesia (carpule)"), así el
   >       dentista ve cuál elegiste.
   >     - Si hay **más de uno** que podría ser, preguntá cuál, nombrando las
   >       opciones. Nunca elijas por un parecido dudoso (igual que la regla 7
   >       con los pacientes).
   >     - Si **ninguno** corresponde, decile que ese insumo no está cargado y
   >       mostrale la lista de nombres.
   >     Nunca le pidas al dentista que escriba el nombre "tal como figura":
   >     encontrarlo es tu trabajo.

2. **Regla dura 2**, reemplazar entera (el `ambiguo` de "Ajustar stock" ya no
   existe):

   > 2. A "Ajustar stock" nunca le pases un nombre: siempre el `insumo_id`
   >    (campo `id`) que te devolvió "Consultar stock", elegido con la regla
   >    11.

3. **Regla dura 5**, agregar al final:

   > Lo mismo vale para "Consultar stock" con `coincide_nombre: false`: no
   > encontró el nombre literal y te devuelve el listado completo para que
   > elijas vos el insumo (regla 11). Nunca le digas al dentista que no lo
   > encontraste sin antes mirar esa lista.

4. **Pipeline 1, paso 2**, reemplazar:

   > 2. Si `coincide_nombre` es `false`, el nombre no coincidió literal e
   >    `insumos` es el listado completo: elegí el insumo con la regla 11 y
   >    seguí con el paso 3 como si hubiera venido solo ese. Si `cantidad` es
   >    0, decile que el consultorio no tiene insumos cargados.
   >    → Regla dura 5 y 11.
   >    - Herramienta: ninguna.

5. **Pipeline 2**:
   - Paso 2: "Consultar stock" deja de ser condicional. Siempre se llama,
     porque de ahí sale el `insumo_id` (y el `stock_actual` si dio un valor
     final). Elegir el insumo con la regla 11.
     `- Herramienta: Consultar stock (siempre).`
   - Paso 3: la confirmación nombra el insumo como está cargado ("¿te resto
     2 de Anestesia (carpule), quedarían en 76?").
   - Paso 4: llamar a "Ajustar stock" con el **`insumo_id`**, el `delta` con
     signo y la `nota`.
   - Paso 5: sacar el caso `ambiguo`. `no_encontrado` ahora solo pasa si el
     id no es del consultorio: volvé a llamar a "Consultar stock" y elegí de
     nuevo; si sigue sin aparecer, avisale con el `mensaje`.

6. **Pipeline 3, paso 5**, reemplazar "llamá a 'Consultar stock' con el
   nombre del insumo para obtener su `id`" por:

   > llamá a "Consultar stock" con el nombre del insumo y elegí su `id` con
   > la regla 11 (aunque venga `coincide_nombre: false`). En la confirmación
   > final, nombrá el insumo como está cargado.

El pipeline 4 (recuento) no cambia: ya trabaja así.

#### Pruebas del paso 34d

Publicar antes `Consultar stock`, `Ajustar stock` y `Stock` (guardar no
alcanza; pasó en las sesiones 13 y 20). Turnos 97-101 sirven hasta el 24/09;
después hay que re-fecharlos. Claude restaura la base al final
(movimientos de la prueba, `stock_actual`, estado de los turnos y el insumo
temporal).

1. **El caso real**: "vinieron todos, pero en la extracción usé 2
   anestesias" → no pregunta el nombre, registra el cierre con el ajuste de
   `Anestesia (carpule)` = 2 en el turno 99 y lo nombra así en la respuesta.
2. **Sinónimo**: mismo cierre con "usé 2 carpules" → igual que el 1.
3. **No existe**: "se me rompieron 3 fresas" → dice que no está cargado y
   muestra la lista. No registra nada.
4. **Ambiguo**: Claude carga temporalmente un insumo activo "Anestesia
   tópica" en el consultorio 1 → "usé 2 anestesias" → pregunta cuál de las
   dos. Después Claude borra el insumo temporal.
5. **Ajuste manual** por `Ajustar stock`: "se me rompieron 4 pares de
   guantes" → confirma con "Guantes de nitrilo", ajusta −4 por `insumo_id` y
   la planilla se sincroniza.

**✅ CERRADO (2026-09-23, sesión 21/22) — 5/5 probado por WhatsApp con
Dentista A, código sin cambios, dos fixes de prompt en el camino.**

Los cambios A y B (código n8n) funcionaron a la primera. Los tres bugs reales
que aparecieron fueron todos de pegado en n8n al armar el diseño (query
duplicada en `Consultar movimientos del mes` del paso 39c, texto de más
pegado en `Buscar insumo`, código viejo sin reemplazar en `Evaluar
coincidencias`) — no del diseño en sí, corregidos antes de esta tanda de
pruebas.

Ya en las pruebas del 34d, el código (`Consultar stock` con
`coincide_nombre`) funcionó siempre a la primera. Lo que falló dos veces fue
que el modelo no seguía la regla 11 tal como estaba escrita:
- **Prueba 3** (ejec. 9220): con "fresas" (0 insumos parecidos), en vez de
  mostrar la lista completa pidió "indicame cómo figura el insumo" — lo que
  la regla 11 prohíbe explícitamente. Se agregó un ejemplo concreto a la
  regla ("Ejemplo (ninguno corresponde)"); reintentado, mostró la lista
  completa sin pedir nada.
- **Prueba 4** (ejec. 9241/9248): con dos insumos que contienen "anestesia"
  (`Anestesia (carpule)` y el temporal `[PRUEBA] Anestesia tópica`), eligió
  la de prueba por su cuenta sin preguntar — la tool sí había devuelto las
  dos opciones, el modelo no siguió "nunca elijas por un parecido dudoso".
  Se agregó un segundo ejemplo ("Ejemplo (más de uno corresponde)");
  reintentado, preguntó "¿Te referís a 2 unidades de Anestesia (carpule) o
  de [PRUEBA] Anestesia tópica?" y respetó la elección.

**Aprendizaje**: en este prompt, un ejemplo concreto corrigió el
comportamiento donde la regla en prosa no alcanzaba, en los dos casos a la
primera. Sigue el mismo patrón que el pipeline 4 (que ya tenía ejemplos al
final). Prompt en `prompt-stock.md`, sigue siendo v7 (los ejemplos se
agregaron dentro de la misma versión, no ameritó un v8).

Base de prueba restaurada después de cada prueba (movimientos, `stock_actual`,
estado de los turnos 97-101 y el insumo temporal `[PRUEBA] Anestesia tópica`,
borrado). Pendiente sin resolver, sin bloquear el cierre: el fraseo de la
prueba 1 nombró el insumo como "anestesia" en vez de "Anestesia (carpule)"
tal como pide la regla 11 — no se reforzó con ejemplo porque no impide nada
(el registro en la base fue correcto), solo es menos explícito de lo pedido.

### Diseño — paso 47 (2026-09-23, sesión 25): agregar insumo nuevo + mínimo a tener

Qué y por qué en la **decisión 36**. Son 7 cambios. El orden importa solo en
el primero: la columna tiene que existir antes que todo lo demás.

**Paso 0, antes que nada (limpieza de la reunión del 23/09)**:
`hora_cierre_dia` del consultorio 1 quedó en `'20:00:00'` después de la demo
del cierre de día. Hay que volverla a `NULL`. Los turnos 97-101 quedaron
`atendido`, con `dentista_id = 10` y fecha 23/09. Se restauran (dentista 9,
21/09, `confirmado`, borrando los movimientos de receta de la demo y
devolviendo `stock_actual`) solo con el OK de Dueño.

**✅ Hecho (2026-09-23, sesión 25, con OK de Dueño)**: en una sola
transacción se devolvieron los 25 movimientos de receta de la demo a
`stock_actual`, se borraron esos movimientos, los turnos 97-101 volvieron a
dentista 9, 21/09 y `confirmado`, y `hora_cierre_dia` volvió a `NULL`.
Verificado después. Los ajustes y recuentos que hicieron los dentistas en la
reunión quedan (son de prueba y se purgan en el corte).

#### 1. Migración (la aplica Claude con el OK de Dueño)

```sql
ALTER TABLE insumos ADD COLUMN stock_minimo numeric NULL CHECK (stock_minimo >= 0);
```

Con `NULL` en todas las filas, ningún flujo cambia de comportamiento.

#### 2. Sub-workflow nuevo `Agregar insumo`

**Nodo 1: `When Executed by Another Workflow`**, inputs: `dentista_id`
(number), `nombre` (string), `unidad` (string), `stock_inicial` (number) y
`stock_minimo` (string, porque `$fromAI` no maneja bien los valores vacíos,
ver `project_fromai_json_rechaza_listas_vacias`).

**Nodo 2: `Agregar insumo en la base`** (Postgres, Execute Query, credencial
`Postgres account`). Query Replacement:
`={{ [$json.dentista_id, $json.nombre, $json.unidad, $json.stock_inicial, $json.stock_minimo ?? ''] }}`

```sql
WITH d AS (
  SELECT consultorio_id FROM clientes
  WHERE id = $1 AND rol = 'dentista' AND consultorio_id IS NOT NULL
),
existe AS (
  SELECT i.id, i.nombre FROM insumos i
  JOIN d ON d.consultorio_id = i.consultorio_id
  WHERE i.activo
    AND lower(unaccent(trim(i.nombre))) = lower(unaccent(trim($2)))
  LIMIT 1
),
ins AS (
  INSERT INTO insumos (consultorio_id, nombre, unidad_consumo, unidad_compra,
                       consumo_por_compra, stock_actual, stock_minimo)
  SELECT d.consultorio_id, trim($2), trim($3), trim($3), 1, $4::numeric,
         NULLIF(trim($5), '')::numeric
  FROM d
  WHERE NOT EXISTS (SELECT 1 FROM existe) AND $4::numeric >= 0
  RETURNING id, nombre, unidad_consumo, stock_actual, stock_minimo
),
mov AS (
  INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, dentista_id, confirmado, nota)
  SELECT id, 'ajuste', stock_actual, $1, true, 'alta de insumo nuevo'
  FROM ins WHERE stock_actual > 0
  RETURNING id
)
SELECT json_build_object(
  'resultado', CASE WHEN NOT EXISTS (SELECT 1 FROM d) THEN 'sin_consultorio'
                    WHEN EXISTS (SELECT 1 FROM existe) THEN 'ya_existe'
                    WHEN EXISTS (SELECT 1 FROM ins) THEN 'ok'
                    ELSE 'error' END,
  'mensaje', COALESCE(
    (SELECT 'Insumo agregado: ' || nombre || ', ' || stock_actual::float8 || ' ' || unidad_consumo
            || COALESCE(', mínimo ' || stock_minimo::float8, '') || '.' FROM ins),
    (SELECT 'Ya existe un insumo cargado como ' || nombre || '.' FROM existe),
    CASE WHEN NOT EXISTS (SELECT 1 FROM d) THEN 'Tu usuario no tiene un consultorio asociado.' END,
    'No se pudo agregar el insumo.'),
  'consultorio_id', (SELECT consultorio_id FROM d),
  'insumo', (SELECT json_build_object('id', id::int, 'nombre', nombre,
             'stock_actual', stock_actual::float8, 'unidad', unidad_consumo,
             'stock_minimo', stock_minimo::float8) FROM ins),
  'movimientos', (SELECT count(*) FROM mov)::int
) AS resultado
```

**Por qué así**:
- **El consultorio sale del dentista**, nunca del agente. Así sirve para
  cualquier clínica.
- **El `SELECT` final es un agregado**: devuelve siempre una fila, aunque no
  se haya insertado nada. No hace falta `alwaysOutputData` y no puede pasar el
  patrón de "sub-workflow sin respuesta".
- **Sin `stock_actual` a mano por fuera del `INSERT`**: el insumo nace con su
  stock y el movimiento `ajuste` con nota "alta de insumo nuevo" lo deja en el
  historial del mes. No se toca el `CHECK` de `tipo`. Si nace en 0, no hay
  movimiento, porque sumar 0 no dice nada.
- **Duplicados**: se compara sin tildes, sin mayúsculas y sin espacios de más.
  Es una red de seguridad: el que decide si "implante" y "implantes" son lo
  mismo es el agente, con la regla 11.

**Nodo 3: `Call 'Sincronizar planilla de stock'`** (Execute Workflow, igual
que en `Ajustar stock`, con **On Error → Continue**). En "Workflow Inputs",
`consultorio_id` = `={{ $json.resultado.consultorio_id ?? 1 }}`.

**Nodo 4: `Respuesta`** (Code):
```js
return [{ json: $('Agregar insumo en la base').first().json.resultado }];
```
Va con referencia explícita por la corrección de la sesión 12: el nodo de
Sheets queda en el medio.

**Probada sin escribir (2026-09-23, sesión 25)**, dentro de `BEGIN …
ROLLBACK` y con la columna creada en la misma transacción:
- dentista 10 + "Implantes", 3 unidades, mínimo 2 → `ok`, 1 movimiento,
  mensaje "Insumo agregado: Implantes, 3 unidad, mínimo 2.".
- dentista 9 + "  GUANTES de nitrilo " → `ya_existe` (Guantes de nitrilo).
- dentista 9 + "anestesia (carpulé)" → `ya_existe` (Anestesia (carpule)).
- dentista 11 (Dentista C, sin consultorio) → `sin_consultorio`.
- Después del `ROLLBACK`: la columna no existe y el id máximo de `insumos`
  sigue en 10.

#### 3. Tool nueva en el agente `Stock`: `Call 'Agregar insumo'`

`dentista_id` igual que en `Call 'Ajustar stock'`. El resto con `$fromAI`:
- `nombre`: `={{ $fromAI('nombre', 'nombre del insumo nuevo, como lo dijo el dentista, con mayúscula inicial', 'string') }}`
- `unidad`: `={{ $fromAI('unidad', 'cómo se cuenta: unidad, par, caja, frasco, etc.', 'string') }}`
- `stock_inicial`: `={{ $fromAI('stock_inicial', 'cuántos tiene ahora, en esa unidad', 'number') }}`
- `stock_minimo`: `={{ $fromAI('stock_minimo', 'cuántos quiere tener siempre como mínimo; texto vacío si no dio mínimo', 'string') }}`

Descripción:

> Agrega un insumo nuevo al stock del consultorio del dentista que está
> escribiendo. Usar solo después de llamar a Consultar stock y confirmar
> que no hay ningún insumo parecido cargado, y después de que el dentista
> confirmó los datos. stock_inicial es cuántos tiene ahora (0 si no tiene).
> stock_minimo es opcional: texto vacío si no lo dio. No pedir dentista_id,
> se completa solo. Devuelve resultado: 'ok' (con mensaje ya armado),
> 'ya_existe' (con el nombre del que ya está), 'sin_consultorio' o 'error'.

#### 4. `Consultar stock` (`BcSkTYcF7NFZAuyK`), nodo `Consultar stock del consultorio`

En el `SELECT` del CTE `base`, agregar `i.stock_minimo,` después de
`i.es_critico,`. El Code node no se toca: ya pasa todas las columnas.

#### 5. Planilla: `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`), nodo `Consultar stock de planilla`

- En el CTE `base`, agregar `i.stock_minimo,` después de `i.es_critico,`.
- En `con_estado`, justo después de `WHEN b.stock_actual <= 0 THEN 'Comprar ya'`:
  ```sql
  WHEN b.stock_minimo IS NOT NULL AND b.stock_actual < b.stock_minimo THEN 'Comprar ya'
  ```
  Tiene que ir antes de `consumo_diario IS NULL`. Si no, un esporádico por
  debajo del mínimo caería en "Sin datos" y quedaría en gris.

#### 6. Lista de compra: sub-workflow `Generar lista de compra`, nodo `Generar lista`

En el CTE `calculo`, envolver el `CASE … END AS cantidad_sugerida` actual:
```sql
GREATEST(
  CASE … END,   -- el CASE actual, sin tocar
  CASE WHEN i.stock_minimo IS NOT NULL
       THEN ceil(GREATEST(0, i.stock_minimo - i.stock_actual) / i.consumo_por_compra)
       ELSE 0 END
) AS cantidad_sugerida
```
Ejemplo: implantes, mínimo 2, 0 en stock. El `CASE` actual da 1 (regla de
"sin consumo y en 0") y el del mínimo da 2, así que se piden 2. Con 1 en
stock: el actual da 0 y el del mínimo da 1, así que se pide 1, igual que el
rojo de la planilla.

#### 7. Prompts

- **Stock v8** (`prompt de agentes/stock/prompt-stock.md`): pipeline 8 nuevo
  "Agregar insumo", regla 11 (ofrecer agregarlo cuando no existe), pipeline 1
  paso 3 (avisar por debajo del mínimo), pipeline 5 e índice. El texto
  completo está en el archivo.
- **Stock v9** (2026-09-28, después de la prueba 1): el insumo no cargado ya
  no muestra la lista; si el dentista ya dijo que no está, va directo a la
  confirmación. Detalle en `##### ✅ Prueba 1 corrida` más abajo.
- **Asesor v23** (`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`):
  el pipeline 7 (Derivar a Stock) suma "o quiere agregar un insumo nuevo".

Publicar cada workflow tocado (`Consultar stock`, `Sincronizar pantalla de
stock`, `Generar lista de compra`, `Agregar insumo`, el agente `Stock` y el
Asesor). El patrón "guardado pero sin publicar" ya pasó dos veces.

#### Pruebas del paso 47

Por WhatsApp con Dentista A o Dentista B. Después de cada una, Claude verifica
contra la base y restaura.
1. **Alta con mínimo**: "compré 3 implantes, no están cargados" → sin la
   lista de insumos, una sola pregunta: "¿Agrego Implantes, contados por
   unidad, con 3 en stock? Si querés, también te aviso…". Contestar "sí,
   mínimo 2" → lo crea sin volver a preguntar (v9). En la planilla aparece
   en gris y en el historial figura "alta de insumo nuevo" a nombre del
   dentista.
   1b. **No cargado, sin decirlo** (v9): "se me rompieron 3 fresas" → "No
   tengo fresas cargadas. ¿Querés que las agregue?", sin la lista y sin
   crear nada. Contestar "no".
2. **Baja del mínimo**: "usé 2 implantes" (ajuste de siempre) → queda 1, en
   rojo. "¿Cuántos implantes me quedan?" → avisa que está por debajo del
   mínimo.
3. **Duplicado**: "agregá guantes" → encuentra Guantes de nitrilo y pregunta si
   es ese, sin crear nada.
4. **Sin mínimo**: "agregá hilo de sutura, tengo 10" → no insiste con el
   mínimo, lo crea en gris.
5. **Lista de compra**: con `proxima_compra` de prueba, correr `Generar lista
   de compra` a mano → los implantes entran con lo que falta para llegar al
   mínimo.
6. **Restaurar**: borrar los insumos de prueba y sus movimientos, y volver
   `proxima_compra` a `NULL`.

##### ✅ Prueba 1 CERRADA (2026-09-28) — prompt Stock v9 pegado, publicado y probado

"compré 3 implantes, no están cargados" (ejec. Asesor `9647` → deriva a Stock
→ ejec. Stock `9648`). El bot contestó como estaba diseñada la regla 11 en
v8: listó los 10 insumos cargados y después preguntó "¿Querés que agregue
Implantes, contados por unidad, con 3 en stock? También puedo avisarte
cuando queden menos de una cantidad que definas como mínimo."

Funcionaba, pero Bruno pidió cambiarlo. Ahora que existe "Agregar insumo",
no tiene sentido listar insumos que no tienen nada que ver con lo que pidió.
Lo que quiere:
- **Caso A**, nombra un insumo que no está y no dice nada más ("se me
  rompieron 3 fresas"): "No tengo fresas cargadas. ¿Querés que las agregue
  como insumo nuevo?", sin la lista.
- **Caso B**, ya dice que no está cargado o que lo quiere sumar: una sola
  pregunta de confirmación ("¿Agrego Implantes, contados por unidad, con 3
  en stock?") y con el "sí" lo crea. Bruno confirmó que prefiere una
  pregunta de confirmación y no crearlo sin preguntar, porque la unidad y la
  cantidad las deduce el bot.

**Aplicado en `prompt-stock.md` v9** (revisión de Opus sobre la propuesta de
Sonnet, que solo cubría el caso A y tenía un error de redacción, "si querés
que lo agregues"):
- Regla dura 11, "ninguno corresponde": los dos casos, sin lista, con un
  ejemplo de cada uno.
- Pipeline 4, pasos 2 y 4: los nombres del recuento que no están cargados,
  además de avisarlos, ofrece agregarlos (misma regla).
- Pipeline 8: se activa también con el caso B; la pregunta del mínimo va
  dentro de la confirmación; "sí, mínimo 2" ya es la confirmación, no se
  vuelve a preguntar; ejemplos nuevos. El ejemplo viejo del pipeline 8
  también mostraba la lista, y Sonnet no lo había visto.
- Pipeline 1, paso 2 ("el consultorio no tiene insumos cargados"): queda
  igual, es otro caso. La regla dura 5 también queda igual: el bot sigue
  mirando la lista, solo que no se la muestra al dentista.

**Hecho y probado (2026-09-28)**: Bruno pegó el prompt v9 (Stock, ya
publicado) y repitió la prueba 1 por WhatsApp (ejec. Asesor `9657` → Stock
`9658`, y el turno siguiente Stock `9664`):
1. "compré 3 implantes, no están cargados" → *"No tengo implantes cargados.
   ¿Querés que te avise cuando queden menos de cierta cantidad? Por ejemplo,
   tener siempre 2."* — sin la lista, caso B funcionando.
2. "mejor 1. pero sí agregalo" → llamó a `Agregar insumo` → *"Insumo
   agregado: Implantes, 3 unidades, mínimo 1. Ya aparece en la planilla."*

Verificado contra la base: `insumos` id 13 "Implantes", `stock_actual = 3`,
`stock_minimo = 1`, consultorio 1; `movimientos_stock` con tipo `ajuste`,
cantidad 3, `dentista_id` 9, nota "alta de insumo nuevo". Todo como debía
quedar. **Prueba 1 cerrada.**

**Observación menor, no bloquea nada**: en el paso 1 el bot no repitió la
confirmación del alta ("¿Agrego Implantes...?"), fue directo a preguntar por
el mínimo. Funcionó porque la respuesta trajo datos explícitos ("agregalo"),
pero si el dentista solo dice "sí" ahí puede ser ambiguo (¿sí a agregar, o sí
a que le avise?). Sin acción por ahora — si se repite en otra prueba, ajustar
el ejemplo del pipeline 8 para reforzar la pregunta combinada.

##### ✅ Pruebas 2 a 5 CERRADAS (2026-09-28) — hallazgo real: "por debajo" no alcanzaba, corregido a "menor o igual"

**Prueba 2** (baja del mínimo): "usé 2 implantes" → confirmó antes de aplicar
("¿Te resto 2 de Implantes? Quedarían 1 unidad en stock.") → "si" → *"Ajuste
registrado: Implantes pasa a 1 unidad."* Verificado: `stock_actual = 1`,
movimiento `-2`.

**Hallazgo real** (Dueño, al revisar el resultado): con mínimo 1 y stock 1
(igual, no por debajo), la regla `stock_actual < stock_minimo` no disparaba
nada — ni la planilla en rojo, ni el aviso por WhatsApp, ni la lista de
compra. El mínimo es "siempre quiero tener al menos X", así que llegar
justo a X ya tiene que avisar, no recién al pasar por debajo. **Corregido a
`<=`** en los 3 lugares, con `+ 1` en la cantidad de la lista de compra para
que al comprar quede por encima del mínimo, no otra vez justo en el límite:
- `prompt-stock.md` **v10**: pipeline 1, pasos 3 y 4, "menor o igual" en vez
  de "por debajo".
- `Sincronizar pantalla de stock` → `Consultar stock de planilla`:
  `b.stock_actual <= b.stock_minimo`.
- `Generar lista de compras` → `Execute a SQL query`: `i.stock_minimo -
  i.stock_actual + 1`.

Los 3 workflows quedaron publicados (`versionId` = `activeVersionId` en los
tres, verificado). Reprobado: "¿cuántos implantes me quedan?" → *"Te queda 1
implante, justo tu mínimo."* — **prueba 2 completa, cerrada.**

**Prueba 3** (duplicado): "agregá guantes" → *"Ya está cargado como
**Guantes de nitrilo**. ¿Te referís a ese insumo? Si llegó una compra,
indicame cuántos pares ingresaron."* Verificado: no se creó nada, Guantes de
nitrilo sin tocar (324). **Cerrada.**

**Prueba 4** (sin mínimo): "agregá hilo de sutura, tengo 10" → *"¿Hilo de
sutura lo contás por unidad, caja u otra medida?"* → "por unidada" → *"¿Agrego
Hilo de sutura, contado por unidad, con 10 en stock? Si querés, también te
aviso cuando te queden menos de cierta cantidad."* → "agrega si" → *"Insumo
agregado: Hilo de sutura, 10 unidad. Ya aparece en la planilla."* Verificado:
id 14, `stock_actual = 10`, `stock_minimo = NULL`. **Cerrada.**

**Prueba 5** (lista de compra): sin tool de n8n para disparar el sub-workflow
desde acá, Claude corrió la misma query del nodo `Execute a SQL query`
directo contra la base (con `proxima_compra` y `dias_entre_compras` puestos
a mano). Resultado: Implantes entró con cantidad `1` (`mínimo 1 − stock 1 +
1`), unidad "unidad" — correcto. También entró "[PRUEBA] Adhesivo (usos)",
insumo de otra semilla de prueba vieja (decisión 16), sin relación con este
cambio. **Cerrada.**

**Observación que sigue en pie** (de la prueba 1, sin resolver todavía): el
bot a veces no repite la confirmación del alta antes de preguntar por el
mínimo — funcionó en las 4 pruebas porque las respuestas traían datos
explícitos, pero un "sí" a secas ahí podría ser ambiguo. No bloquea nada,
queda anotado para revisar si se repite.

**Restaurado (verificado)**: insumos 13 y 14 borrados junto a sus
movimientos, la lista de compra de la prueba 5 borrada, `proxima_compra` y
`dias_entre_compras` del consultorio 1 vueltos a `NULL`, id máximo de
`insumos` de vuelta en 10. La planilla de Sheets va a mostrar "Implantes" y
"Hilo de sutura" hasta la próxima sincronización real (no crítico, se
corrige solo o disparando `Sincronizar pantalla de stock` a mano).

**PASO 47 COMPLETO: los 7 cambios aplicados, publicados y las 5 pruebas
pasaron.** No queda nada pendiente de este paso salvo la observación menor
de arriba.

### Preparación y corte (decisión 28)

44. **Antes del paso 32**: ampliar la semilla ficticia con al menos un insumo
    medido en usos y uno de hay/falta (nombres visiblemente ficticios), y
    dejar preparados turnos de prueba en `confirmado` con fecha pasada, del
    dentista 9 y del cliente de prueba, para poder disparar el cierre de día
    a mano. `hora_cierre_dia` sigue en `NULL`.
    **Hecho el 2026-09-20.** Se cargó:
    - `insumos` id 9 `[PRUEBA] Adhesivo (usos)` (grupo 2: `unidad_consumo =
      'uso'`, un frasco = 10 usos, `stock_actual = 4`, consumo estimado 1 por
      día, por lo que ya está en zona de "queda poco") y id 10
      `[PRUEBA] Silano (hay/falta)` (grupo 3: sin receta, sin consumo
      estimado, `stock_actual = 1`).
    - Una receta: Restauraciones (tratamiento 2) gasta 1 uso del adhesivo.
    - 5 turnos de prueba del **2026-09-19**, dentista 9, `confirmado`, sin
      evento de Calendar y con los dos recordatorios ya marcados como enviados
      (para que ningún cron pueda escribirles): ids 97 (limpieza, cliente 13),
      98 (restauración, cliente 7), 99 (extracción, cliente 13), 100
      (blanqueamiento, cliente 7) y 101 (conducto, cliente 13). Cubren kit
      base, el adhesivo en usos, anestesia y aguja, gel e hipoclorito.
    - Como los turnos de prueba tienen fecha fija, si pasan más de 3 días
      hay que **re-fecharlos con `UPDATE`** para que sigan dentro de la
      ventana de cierre (regla de abajo).
45. **Al llegar las respuestas de los dentistas**: ejecutar los pasos 29 y 30
    (insumos y recetas reales) como parte del procedimiento de corte de la
    decisión 28, con la purga de movimientos y listas de prueba.
46. **Con el corte hecho**: cargar `hora_cierre_dia` real y prender los
    crons. Recién ahí empieza la pausa de uso real del paso 37, que sigue
    siendo la única pausa de la cascada.
    Lista al 03/11 (plan `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`):
    1. Condición del tema 19 cumplida, y 🟡 11, 14 y 21 de la auditoría del
       26/10 arreglados: están en el borrador de los crons.
    2. ✅ (10/11) La lista de compra se reintenta sola a las 13 y a las 17 y
       se marca recién cuando le llega a alguien: está en el borrador de
       `Generar lista de compra`, probado (plan
       `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md`). Al publicar,
       vigilar también las pasadas de las 13 y las 17. Ojo: el cron no manda
       `texto_pt` a `Avisar a dentistas del consultorio`, así que un dentista
       en portugués la recibe en español.
    3. En el corte: cargar `hora_cierre_dia` y `frecuencia_recuento` reales. Es
       el interruptor de los 4 crons del dentista. **Además (revisión del
       18/11):** cargar en `consultorios` `avisos_stock_activos = true`,
       `proxima_compra` y `dias_entre_compras`. Sin esos 3, `Generar lista de
       compra` no genera la lista, ni los recordatorios, ni el aviso de
       críticos (`Consultorios que compran mañana`, `Listas para recordar`,
       `Marcar críticos nuevos` los exigen). Al 18/11 los dos consultorios los
       tienen en NULL/false.
    4. Publicar los 6 crons en la misma sentada, y vigilar la primera noche
       (20:00 cierre, 06:00 barrido, 07:00 recuento y planilla, 09:00 lista,
       13:00 y 17:00 reintentos de la lista, y `Preguntar por turno terminado`
       cada 15 min de 08:00 a 21:45).
    4b. Decidir antes de publicar (revisión del 18/11): `Actualizar planilla de
       stock` no tiene interruptor (escribe la planilla del consultorio 1
       todos los días a las 07:00 desde que se publica), y `Preguntar por
       turno terminado` tiene `saveDataSuccessExecution: none` (sus corridas
       exitosas no quedan en el historial). El resto de los 6 borradores
       coincide con el plan, nodo por nodo.
    5. Los dentistas 9 y 10 siguen con números falsos hasta que se carguen los
       reales en el corte.

## Lista real de los dentistas — paso 28 (recibida 2026-09-20)

Consultorio 1 (Dentista A y Dentista B). 48 líneas, transcritas tal cual y
normalizadas. La columna "Semilla" dice con qué fila ficticia de `insumos`
calza (el `UPDATE` del paso 29 pisa esa fila); "alta" es un insumo que no
existe todavía.

| # | Lo que dijeron | Insumo | Contado | Semilla | Duda puntual |
|---|---|---|---|---|---|
| 1 | 9 cajas de guantes de nitrilo | Guantes de nitrilo | 9 cajas | id 1 | ¿La caja trae 100 unidades (50 pares) o 100 pares? La semilla asumía 100 pares |
| 2 | 2 ristras de vasos x100 | Vasos descartables | 2 × 100 | alta | — (el contenido ya viene dado) |
| 3 | 1 bolsa de algodón abierta | Algodón (bolsa) | 1 abierta | alta | Cuánto trae la bolsa |
| 4 | 2 bolsas de algodón en rollo | Algodón en rollo | 2 cerradas | alta | Cuántos rollos por bolsa |
| 5 | 1 bolsa de gasa abierta | Gasa | 1 abierta | alta | Cuánto trae la bolsa |
| 6 | 2 paquetes x 50 de compresas | Compresas | 2 × 50 | alta | — |
| 7 | 2 cajas de agujas cortas | Agujas cortas | 2 cajas | id 6 | Unidades por caja |
| 8 | 0 agujas largas | Agujas largas | 0 | alta | Unidades por caja |
| 9 | 1 caja de anestubos abierta | Anestesia (carpule) | 1 abierta | id 5 | Tubos por caja |
| 10 | Yeso abierto | Yeso | abierto | alta | Sin cantidad, sin envase |
| 11 | Alginato abierto | Alginato | abierto | alta | Sin cantidad, sin envase |
| 12 | 6 placas 0.3 blandas | Placas 0.3 blandas | 6 | alta | — |
| 13 | 2 placas 0.8 rígidas | Placas 0.8 rígidas | 2 | alta | — |
| 14 | 1 paquete de baberos abiertos | Baberos | 1 abierto | id 3 (¿?) | ¿Baberos es lo que la semilla llamaba "campos descartables"? |
| 15 | 2 paquetes de suctores | Suctores | 2 cerrados | id 4 (¿?) | ¿Suctores = eyectores? Unidades por paquete |
| 16 | 1 placa de bucales 0.8 | Placa de bucales 0.8 | 1 | alta | — |
| 17 | 2 tubos de microbrash | Microbrush | 2 tubos | alta | Unidades por tubo |
| 18 | 1 caja de bisturí abierta | Bisturí | 1 abierta | alta | Unidades por caja |
| 19 | 1 caja de sutura x 36 abierta | Sutura | 1 abierta (x36) | alta | — |
| 20 | 1 cemento dual abierto | Cemento dual | 1 abierto | alta | — |
| 21 | 1 adhesivo abierto | Adhesivo | 1 abierto | alta | — |
| 22 | 1 silano abierto | Silano | 1 abierto | alta | — |
| 23 | 2 papeles de articular | Papel de articular | 2 | alta | Hojas por libro |
| 24 | 1 hidróxido de calcio | Hidróxido de calcio | 1 | alta | — |
| 25 | 1 detector de caries | Detector de caries | 1 | alta | — |
| 26 | 2 pastas para pulir | Pasta para pulir | 2 | alta | — |
| 27 | 5 jeringas de composite, todas abiertas | Composite | 5 abiertas | alta | Pregunta suya: ¿por color? Ver recomendación abajo |
| 28 | 0 flow | Flow | 0 | alta | — |
| 29 | 1 caja de barbijos abierta | Barbijos | 1 abierta | id 2 | Unidades por caja |
| 30 | 2 frascos acrílico rosa | Acrílico rosa | 2 frascos | alta | — |
| 31 | 1 frasco de monómero | Monómero | 1 frasco | alta | — |
| 32 | 2 frascos de acrílico P corona | Acrílico P corona | 2 frascos | alta | — |
| 33 | 1 silicona pesada abierta | Silicona pesada | 1 abierta | alta | — |
| 34 | 1 silicona liviana abierta | Silicona liviana | 1 abierta | alta | — |
| 35 | 1 endoice abierto | Endo-Ice | 1 abierto | alta | — |
| 36 | 8 cajas de ortodoncia | Ortodoncia (cajas) | 8 cajas | alta | ¿Qué trae cada caja? Es la línea más ambigua |
| 37 | 0 jeringas blanqueamiento | Gel de blanqueamiento | 0 | id 7 | La semilla lo tenía en ml (jeringa de 3 ml) |
| 38 | 0 IRM | IRM | 0 | alta | — |
| 39 | 0 ionómero | Ionómero | 0 | alta | — |
| 40 | 0 provicol | Provicol | 0 | alta | — |
| 41 | 0 fosfato de zinc | Fosfato de zinc | 0 | alta | — |
| 42 | 1 caja de tiras P pulir composite abierta | Tiras para pulir composite | 1 abierta | alta | — |
| 43 | 1 caja de tiras metálicas abierta | Tiras metálicas | 1 abierta | alta | — |
| 44 | 1 botella de alcohol abierta | Alcohol | 1 abierta | alta | — |
| 45 | 1 bidón de alcohol en gel abierto | Alcohol en gel | 1 abierto | alta | — |
| 46 | 1 bidón de hipoclorito abierto | Hipoclorito de sodio | 1 abierto | id 8 | La semilla decía frasco de 500 ml; acá es bidón |
| 47 | 1 botella de jabón enzimático abierto | Jabón enzimático | 1 abierta | alta | — |
| 48 | 2 paquetes x3 de rolisex | Rolisex | 2 × 3 | alta | No sé qué es. No lo adivino |

### Lo que sale del cruce

- **8 de las 8 filas ficticias calzan con algo real** (dos con duda: baberos y
  suctores). Ninguna queda para baja lógica. `Agujas dentales` se parte: la
  fila id 6 queda como "Agujas cortas" y "Agujas largas" es un alta.
  En total son 8 `UPDATE` y 40 altas.
- **Ninguna línea trae los 3 datos que el sistema necesita para calcular**:
  cuáles son críticos, cuánto se consume por día y cuántas unidades trae cada
  envase. Solo 4 líneas traen el contenido del envase (vasos, compresas,
  sutura, rolisex).
- **22 líneas dicen "abierto/a"**: hay un envase en uso y no se sabe cuánto
  queda. El sistema guarda `stock_actual` en unidad de consumo, así que esas
  líneas no se pueden convertir a número sin inventar.
- **7 líneas en cero** (agujas largas, flow, jeringas de blanqueamiento, IRM,
  ionómero, provicol, fosfato de zinc). Son las primeras que aparecerían en
  una lista de compra. **Decisión de Dueño (2026-09-20): se cargan como
  faltantes** (`stock_actual = 0`, `activo = true`), sin preguntarles antes si
  los usan. Si alguno no lo usan, lo avisan y se da de baja. La pregunta
  igual va en la tanda única, como aviso.
  **Hueco a cubrir en el paso 41**: la fórmula de la decisión 22 necesita
  `consumo_diario`, y estos siete no lo tienen. Regla a agregar: insumo con
  stock 0 y sin estimación de consumo entra a la lista con 1 unidad de compra
  como mínimo, en vez de dar `cantidad_sugerida = 0`.
- **Son 48 insumos, no los 10 a 25 que supuso la decisión 21.** Es la
  condición que el handoff dejó marcada para reabrirla. Ver la decisión
  pendiente 26 abajo.

### Composite por color — su pregunta, con recomendación

**No discriminar por color.** El descuento automático (escalón 2) resta por
receta de tratamiento, y una receta no sabe qué color va a necesitar el
paciente: descontaría siempre de la misma fila, y el stock de cada color se
desincronizaría de la realidad desde el primer día. Sirve un solo insumo
"Composite" y, si el color se agota, se avisa por el ajuste manual. Se
reabre solo si los dentistas necesitan la alerta de compra por color.

### 26. Cada insumo se sigue de una de tres formas, según lo que los dentistas sepan decir

*Confirmada por Dueño el 2026-09-20, junto con la decisión 27 y el efecto sobre
la 21 (recuento con estado aproximado para lo no contable).*

1. **Contable** (guantes, vasos, compresas, agujas): unidades, con receta.
2. **No contable, pero un envase rinde para N pacientes** (silano, adhesivo,
   cemento dual): se mide en **usos**. `unidad_consumo = 'uso'`,
   `consumo_por_compra = N`, y la receta descuenta 1 uso por turno del
   tratamiento que lo lleva. Los que se gastan en todos los turnos
   (hipoclorito, alcohol) entran al kit base como fracción de uso.
3. **No contable y sin estimación** ("depende"): hay / falta. Sin receta; el
   stock baja solo cuando el dentista avisa que se acabó.

A qué grupo va cada insumo lo define la respuesta de los dentistas a una sola
pregunta: *"¿un envase te rinde para cuántos pacientes, más o menos, y en qué
tratamientos lo usás?"* Si dan un número, grupo 2; si dicen "depende", grupo 3.

**Por qué**: medir en ml exige un dato que nadie tiene (cuánto se gasta por
turno) y termina en números inventados que generan avisos falsos. Medir en
usos pide algo que sí saben decir —"me rinde para tres pacientes"— y cabe en
el modelo actual sin columnas nuevas (`stock_actual`, `cantidad` y
`consumo_por_compra` son `numeric`). El error de estimar mal un uso queda
acotado a un uso o dos por envase y se corrige en el recuento. El grupo 3
existe solo para lo que de verdad no se puede estimar, en vez de usarlo como
comodín para los 30 insumos no contables.

**Efecto sobre la decisión 21**: el recuento sigue siendo entero, pero para
los grupos 2 y 3 no se pide un número sino un estado aproximado
(lleno / mitad / casi vacío / vacío). Eso baja la fricción de contar 48
insumos sin partir el recuento en tandas.

### 27. Chequeo puntual en el cierre de día, con doble condición (idea de Dueño)

Al final del mensaje del cierre de día, el bot suma una línea solo por los
insumos que cumplen **las dos** condiciones a la vez:

- ese día hubo un turno cuyo tratamiento lo usa, y
- el stock estimado está por debajo del umbral de "queda poco".

Ejemplo: *"Vi que quedaba poco adhesivo. ¿Lo agrego a la lista de compra?"*
El bot no pregunta cuánto queda, sugiere. El dentista contesta sí, "no lo
usé", "usé poco", o "me pasé, lo necesito ya", y esa respuesta corrige el
saldo por el mismo camino de ajuste que ya existe.

"Queda poco" no es un parámetro nuevo: es el mismo umbral con el que el
escalón 3 mete un insumo en la lista de compra (decisión 22). Una sola
definición para las dos cosas.

**Por qué**: si el stock estimado dice que hay 7 usos, preguntar "¿cómo
estamos de adhesivo?" es ruido, y es lo que hace que dejen de contestar. La
pregunta vale cuando el dato está en zona de riesgo *y* el insumo acaba de
usarse, porque ahí una respuesta corrige el saldo y evita que la lista de
compra salga con un número viejo. Todos los insumos que entran ese día van
en una sola línea del mismo mensaje del cierre, no en un mensaje aparte.

**Límite conocido**: no detecta el desfasaje cuando el saldo estimado es alto
y el real es bajo. Ahí lo único que lo atrapa es el recuento mensual o un "se
acabó" que el dentista dice por su cuenta. Es el precio de no preguntar
siempre, y es aceptable porque el error por envase es de un uso o dos.

### 28. Se construye contra la semilla ficticia y se corta a los datos reales al final (decidida por Dueño, 2026-09-20)

El descuento automático, los crons de cierre y recuento, y las listas de compra
se arman y se prueban contra la semilla ficticia del 09-14, sin esperar a que
los dentistas contesten. Cuando llegan sus respuestas se hace un **corte**: los
datos reales reemplazan a los ficticios y recién ahí se prenden los crons. Esto
ajusta la decisión 17 (que pedía datos reales primero) y **reemplaza la regla
del paso 29** ("nunca `DELETE`").

**Por qué**: los datos ficticios y los reales tienen la misma estructura. Los
flujos leen `insumos` y `recetas_consumo` por `consultorio_id` y no tienen
ningún insumo escrito a mano, así que lo único que cambia es el contenido de
las tablas. Esperar a los dentistas frenaba cuatro escalones de construcción
por un dato que solo hace falta en el momento de confiar en los números. El
riesgo que la decisión 17 quería evitar —datos mal cargados que se multiplican
en silencio— sigue cubierto: nada automático le escribe a un dentista real
mientras los datos sean ficticios.

**Lo que este camino NO reemplaza**: la pausa de uso real del paso 37, los
valores reales de las recetas y el ajuste de los umbrales de "queda poco".
Esos solo se pueden validar después del corte.

**Reglas mientras se construye sobre ficticios**

- **Los crons no le escriben a nadie**: `consultorios.hora_cierre_dia` queda en
  `NULL` (ya es la guarda del cron) y el cron de recuento se comporta igual. Se
  prueba disparando los flujos **a mano**, no esperando el horario.
- **El cierre de día escribe en `turnos`** (`atendido`/`ausente`). Hoy **todos**
  los turnos de la base son de prueba (lo confirmó Dueño el 2026-09-20; algunos
  llevan nombres de personas de la clínica porque en su momento se clonó su
  calendario), así que se puede probar sobre cualquiera y romper lo que haga
  falta. Los ids 97 a 101 quedan como juego limpio y controlado. Esta regla
  vuelve a valer en cuanto entre el primer turno real.
- **La semilla tiene que ejercitar la decisión 26.** Hoy son 8 insumos, todos
  contables. Se suman al menos uno medido en usos y uno de hay/falta, con
  nombres que se vean ficticios, para poder probar el chequeo puntual del
  cierre de día (decisión 27) y el recuento con estados.
- **No hardcodear nada de la semilla** (ni nombres ni ids de insumos) en flujos
  ni en prompts: el corte es solo un cambio de datos.
- **Ventana de cierre: solo turnos de los últimos 3 días.** Regla nueva, salió
  de revisar la base al hacer el paso 44. Hoy hay **18 turnos pasados en
  `confirmado`** de agosto y septiembre, todos de prueba —algunos con
  nombres de personas de la clínica, de cuando se clonó su calendario— (ids 65,
  67, 72, 73, 75 a 86, 88 y 89). Sin un límite de fechas, el
  primer cierre de día los listaría a todos en un mismo mensaje, y el barrido
  del paso 35 les descontaría stock a cada uno: consumo de agosto restado de un
  inventario contado en septiembre, o sea doble conteo. Por eso "Consultar
  turnos pendientes de cierre" (paso 32) y el barrido (paso 35) filtran
  `fecha >= hoy - 3 días`. Tres días cubren un fin de semana sin cierre. Es un
  valor dentro del sub-workflow, sin columna nueva. Los turnos viejos quedan en
  `confirmado` para siempre, y eso no molesta: es lo que ya hacían. **La regla
  se mantiene aunque sean de prueba**: protege también en producción real
  (dentista que no contesta durante días, caída del sistema). Y como son de
  prueba, si molestan se pueden limpiar en el corte con un `UPDATE` o `DELETE`,
  sin ningún cuidado especial.

**Procedimiento de corte** (pasos 44 a 46)

Se hace de una vez, cuando llegan las respuestas de los dentistas, y **justo
después de una compra de ellos** (decisión 31): así el stock que cargan está
recién contado.

1. **Fijar la fecha de corte** y avisar que desde ahí los movimientos cuentan:
   `consultorios.fecha_inicio_stock` = ese día. Desde ahí la vista
   `ritmo_tratamientos_esperado` empieza a contar turnos atendidos.
2. **Purgar lo de prueba**: `DELETE` de `movimientos_stock`,
   `listas_compra_items` y `listas_compra` del consultorio 1, y de
   `turnos_eventos` entero (historial de turnos, plan
   `historial-de-turnos.md`: todos sus eventos hasta el corte son de prueba). Si no se borran,
   los descuentos de turnos de prueba contaminan el promedio histórico de
   `consumo_diario` con el que el escalón 3 calcula cuándo se agota cada cosa.
3. **Recetas**: `DELETE` de las recetas ficticias y recarga de las reales.
4. **Insumos**: `UPDATE` de las 8 filas originales (mismos ids), altas de los
   demás, y baja lógica (`activo = false`) de los ficticios extra que se
   sumaron para probar. `stock_actual` pasa a ser lo que hay de verdad.
5. **Parámetros del consultorio**: cargar `hora_cierre_dia`, `proxima_compra`,
   `dias_entre_compras`, `frecuencia_recuento` y `dias_colchon_compra` con lo
   que contesten (`dia_compras` ya no existe, decisión 31). **Ritmo**:
   reemplazar la semilla de prueba de `ritmo_tratamientos` por los "cuántos
   por semana" reales de cada tratamiento. **Estimado por insumo**: los
   insumos con receta no lo necesitan para calcular, pero
   `consumo_diario_estimado` tiene que quedar con algún valor, porque la regla
   de grupos del paso 36 lee `consumo_diario_estimado IS NULL` como grupo 3
   (hay/falta). Cargarlo con el valor de `consumo_diario_insumos` del día del
   corte.
6. **Recién ahí prender los crons** (poner `hora_cierre_dia` en su valor real).
   Con esto arranca la pausa del paso 37.

**Lo que se conserva de la regla vieja**: los ids de `insumos` no cambian (se
hace `UPDATE`, no `DELETE` + `INSERT` de esa tabla), porque `recetas_consumo`
y los flujos apuntan a ellos.

### 29. El dentista puede confirmar un turno apenas termina, no solo a la noche

*Decidida el 2026-09-20, a partir de una pregunta de Dueño.*

El cierre de día deja de ser el único momento de confirmación. El dentista
puede decir "vino Juan" o "faltó la de las 10" en cualquier momento del día, y
el sistema marca **solo ese turno**. El mensaje de las 20:00 no cambia: sigue
saliendo y recoge lo que haya quedado sin marcar. Sigue siendo voluntario —
el sistema nunca pregunta turno por turno.

**Por qué**: el modelo de datos ya lo permite sin tocar nada. La decisión 25
deriva el estado de los datos, así que un turno ya marcado deja de figurar como
pendiente por sí solo, y el índice único `(turno_id, insumo_id)` ya impide el
doble descuento si la confirmación llega dos veces o fuera de orden. Lo único
que faltaba era dejar de asumir que la conversación empieza siempre con el
mensaje del cron: hoy el disparador exige que el sistema haya escrito primero,
y la herramienta procesa todos los turnos pendientes de una sola vez, así que
confirmar a Juan a las 15:00 marcaría como atendida a gente que todavía no se
sabe si vino.

**Lo que se descartó**: que el sistema pregunte después de cada turno. Son 5 o
6 mensajes por día, que es exactamente la fricción que la decisión 19 vino a
evitar y la que hace que un sistema de stock se abandone en la semana cuatro.
⚠️ **Reemplazado por la decisión 32 (2026-09-23)**: el sistema sí pregunta,
pero solo por lo que no se avisó y juntando todo en una sola pregunta.

Implementación en el **paso 34b**, que se ejecuta dentro del paso 34.

### 30. Los días de compra y de recuento se ven en el calendario del consultorio

*Idea de Dueño, 2026-09-20.*

Un evento de día completo en el calendario que el consultorio ya usa, para que
al abrir la agenda sepan que ese día toca comprar o contar. El de compras es un
evento recurrente creado una sola vez; el de recuento es puntual y lo crea el
propio flujo del recuento al cerrar el anterior.

**Por qué**: es el mismo patrón que la decisión 13 —gestionan por WhatsApp,
miran en Google—, así que no hay nada nuevo que explicarles, y es donde ya
miran todos los días. Cuesta poco: reusa la credencial de Calendar que el
proyecto ya tiene, a diferencia de la planilla espejo, que necesita un scope
nuevo de Google. Y no hay riesgo de interferencia con la agenda, porque ningún
flujo lee de Calendar para calcular disponibilidad: Calendar es espejo de
salida, la verdad está en Supabase.

**Lo que el evento no es**: no reemplaza al mensaje del bot. Es un recordatorio
pasivo, no recibe respuestas, y no lleva la lista adentro porque la lista
cambia y quedaría vieja. Quien recibe la contestación sigue siendo el bot.

Implementación en el **paso 39b**.

### 31. El consumo futuro se predice por tratamiento, no por insumo

*Decidida el 2026-09-22 (sesión 14), a partir de una pregunta de Dueño. Cambia
cómo se implementa la decisión 10 y el dato de compra de la decisión 22.*

Para cada tipo de tratamiento se estima cuántos se van a hacer por semana, y el
consumo de cada insumo sale de multiplicar eso por la receta (kit base + extras
del tratamiento). "El mayor entre agenda e histórico" de la decisión 10 se
aplica a la **cantidad de tratamientos**, no a los insumos:

```
agenda     = turnos confirmados de ese tipo en los próximos 14 días / 2   (por semana)
histórico  = atendidos de ese tipo desde el corte (hasta 28 días), por semana
estimado   = lo que dijeron los dentistas ("5 limpiezas por semana")
base       = histórico si ya hay 28 días de historia; si no, el mayor entre histórico y estimado
esperados  = el mayor entre agenda y base
consumo_diario(insumo) = Σ tipos esperados / 7 × (receta del tipo + kit base)
```

Lo calculan dos vistas (`ritmo_tratamientos_esperado` y
`consumo_diario_insumos`), que siempre están al día y no necesitan cron.

**Por qué por tratamiento**: es como ya se descuenta (decisión 5), es como lo
piensan los dentistas ("esperamos 3 blanqueamientos"), y cuando se corrige una
receta la predicción se ajusta en el momento, sin esperar un mes de datos. Un
promedio por insumo mezclaría todo en un número que nadie sabe explicar.

**Arranque**: después del corte el historial está vacío. Por eso el estimado de
los dentistas sirve de piso durante los primeros 28 días y después deja de
contar. Sin ese piso, con 3 días de datos el histórico da una fracción del
consumo real, el sistema cree que todo dura el triple y las alertas llegan
tarde. El estimado se pide por tratamiento (9 preguntas) y no por insumo (48):
para eso alcanza con las recetas. Solo los insumos sin receta mantienen su
estimado a mano (`consumo_diario_estimado`). Además, **el corte se hace justo
después de una compra**, para que el stock inicial arranque bien contado.

**Las pérdidas no entran en el promedio** (roto, vencido, recuento que da
menos). El recuento ya corrige `stock_actual`, y la lista compara contra ese
stock, así que lo perdido se repone igual. Sumarlo también al consumo lo
contaría dos veces.

**La compra deja de ser un día fijo de la semana**: `dia_compras` se reemplaza
por `proxima_compra` (fecha) + `dias_entre_compras`. Dueño no sabe si compran
semanal, quincenal o mensual, y así funciona con cualquiera de las tres. El
paso 42, al confirmar la compra, corre `proxima_compra` hacia adelante.
Impacto en el paso 39b: el evento recurrente de compras pasa a repetirse cada
`dias_entre_compras` días a partir de `proxima_compra`, en vez de un día de la
semana.

**Horizonte de agenda fijo en 14 días**: más allá, la agenda está casi vacía y
no aporta. Es un valor técnico, no una preferencia.

### 32. El sistema pregunta por cada turno 15 minutos después de que termina

*Idea de Dueño y su socio, 2026-09-23. Reemplaza el "lo que se descartó" de la
decisión 29.*

Si el dentista no avisó nada de un turno, 15 minutos después de la hora de fin
le llega: *"¿Todo en orden con el turno de las 9:00 (Juan, limpieza)? Si faltó
o usaste algo de más, decime."* Lo contesta cuando puede. Tres reglas, las dos
primeras elegidas por Dueño:

- **Cuándo**: `hora_fin` + 15 min, no "cuando empieza el turno siguiente". Si
  hay un hueco (turno a las 9, el siguiente a las 15), lo agarra libre y con el
  turno fresco, en vez de cinco horas después y justo cuando entra otro
  paciente. Con turnos seguidos da casi lo mismo.
- **Si no contesta, se junta todo en uno**: cada pregunta nueva lista **todos**
  los turnos del día que siguen sin marcar ("¿Todo en orden con estos
  turnos?"). Nunca hay dos preguntas abiertas a la vez, y un "todo en orden"
  cierra los que se preguntaron.
- **El mensaje de las 20:00 sigue igual**: pasa a ser el repaso de lo que
  quedó sin contestar. Como ya manda solo lo pendiente, si todo se contestó en
  el día no manda nada. El barrido de las 06:00 (decisión 8) tampoco cambia.

**Por qué cambió respecto de la 29**: la 29 descartaba preguntar después de
cada turno por la fricción de 5 o 6 mensajes por día (decisión 19). Esta
versión la acota por tres lados: pregunta solo por lo que el dentista no avisó
por su cuenta, se contesta con dos palabras y nunca deja más de una pregunta
colgada. A cambio, el dato llega el mismo día y con el turno fresco, en vez de
depender de que a las 20:00 se acuerde de cómo fue el de las 9.

**"Todo en orden" marca solo lo que se preguntó.** Si Dentista A contesta a las
13:00 una pregunta de las 12:15, se marcan los turnos que ya habían terminado
a las 12:15, no el que terminó a las 12:30 (ese recibe su propia pregunta).
Se deriva de los datos, sin tabla nueva (decisión 25): son los pendientes con
`fecha + hora_fin` anterior a la última pregunta de ese tipo en la
conversación.

**Riesgo conocido**: la decisión de Dueño del paso 33 descartó un cron cada 15
minutos porque llenaba la lista de ejecuciones. Acá es inevitable (la pregunta
tiene que salir cerca de la hora de fin de cada turno), así que se acota: corre
solo de 08:00 a 21:00 y no guarda las ejecuciones que salen bien. Los envíos
quedan igual en `mensajes_historial`, y los errores sí se guardan.

Implementación en el **paso 34c**.

### 33. La planilla marca cada insumo con un estado de compra, sin verde

*Idea de Dueño, 2026-09-23. Reemplaza la columna `En alerta` (Sí/No) de los
pasos 38/39.*

Una columna `Estado` con texto, pintada por formato condicional de Sheets:

| Estado | Cuándo | Ejemplo |
|---|---|---|
| **Rojo** · "Comprar ya" | no llega al día de la próxima compra; o está en 0; o la compra ya está atrasada y le falta | 10 pares de guantes, se gastan 3 por día, la compra es en 5 días → duran 3 |
| **Naranja** · "Sumar a la próxima compra" | llega a la compra, pero no alcanza hasta la siguiente más el colchón | 5 pastas, compra en 3 días, 4 blanqueamientos la semana siguiente → después de la compra queda 1 |
| **Gris** · "Sin datos" | insumo de hay/falta (grupo 3 de la decisión 26) que todavía hay | silano |
| Sin color · "—" | el resto | — |

Los **críticos** pasan a rojo antes: no alcanza con que lleguen a la compra,
tienen que llegar con los días de colchón (`dias_colchon_compra`, 7 por
defecto) de margen. Ejemplo: anestesia que dura 9 días con la compra en 5 →
llega, pero sin 7 días de margen → rojo.

**Por qué el rojo es "no llega a la compra" y no una cantidad mínima por
insumo**: 10 pares de guantes duran 3 días y 10 cartuchos de anestesia un
mes; un número fijo dice poco y serían 48 valores más para definir y
mantener. Medido contra la fecha de compra, el rojo significa exactamente "hay
que salir antes de lo planeado" y se ajusta solo si cambia el ritmo de
trabajo.

**Por qué el naranja es la misma regla que la lista de compra**: es
`faltante > 0` de la decisión 22, con el `consumo_diario` de la vista, que ya
mira la agenda de los próximos 14 días (decisión 31). Lo naranja en la
planilla es lo que va a aparecer en la lista del día previo a la compra, y no
puede haber dos reglas que se contradigan. Todo lo rojo también entra en la
lista.

**Por qué texto además del color**: se entiende aunque alguien no distinga
colores y permite ordenar la planilla por urgencia (rojo, naranja, gris, sin
color).

**Sin verde**: "sin color" no dice que está todo bien, solo que no hay que
hacer nada con ese insumo en esta compra.

**Casos técnicos (decididos por Claude)**:
- **Compra atrasada** (`proxima_compra` pasó y nadie la confirmó): se toma hoy
  como día de compra y lo que le falta pasa a rojo, porque la compra ya se
  debería haber hecho.
- **Sin fecha de compra cargada** (hoy, antes del corte): no se puede saber si
  "no llega a la compra", así que se usa la ventana vieja de `dias_alerta`
  (14 días) y marca **naranja**, no rojo. Rojo solo lo que está en 0.

**Colores descartados, porque ya se resuelven solos o no hay dato**: "ya está
en la lista" (sigue rojo/naranja hasta que se confirme la compra, y es
correcto), "fui y no había" (el stock no sube y sigue marcado), vencimientos
(el sistema no los guarda), "el número puede estar mal" (lo cubren el
recuento y la pregunta por turno), sobra stock (costos quedaron fuera de esta
etapa).

Implementación en el **paso 40b**.

### 34. Historial de movimientos: una hoja por mes, dividida por día

*Idea de Dueño, 2026-09-23 (sesión 17).*

La planilla de stock suma una pestaña por mes ("Movimientos septiembre 2026").
Adentro los movimientos van agrupados por día, del día más reciente al más
viejo. Cada día tiene su título ("MARTES 23/09") y abajo una fila por
movimiento, con hora, dentista, qué pasó y motivo:

```
MARTES 23/09
Hora  | Dentista | Qué pasó                                          | Motivo
15:30 | Dentista A   | Recuento: Guantes de nitrilo −6 pares             | —
14:02 | Lucía    | Compra: Guantes de nitrilo +300 pares             | —
11:15 | Dentista A   | Ajuste: Guantes de nitrilo −4 pares               | rotura

LUNES 22/09
06:00 | Dentista A   | Turno 21/09 15:00 Dueño (Conducto): receta        | sin confirmar (descuento automático)
```

**Por qué**: "Último movimiento" dice cuándo cambió un insumo, pero no quién
lo cambió, cuánto ni por qué. Cuando una cuenta no da, el error es de la
persona que cargó el dato (dijo 5 cuando quería decir 4), no del sistema, y
para encontrarlo hay que ver quién cargó qué. El dato ya se guardaba
(decisión 6, `movimientos_stock` tiene autor, cantidad, motivo y fecha). Lo
que faltaba era mostrarlo en un lugar que el consultorio ya abre.

- **Por día primero** (Dueño): es como se busca un error ("¿qué pasó el
  martes?").
- **Los descuentos de cada turno van en una sola fila por turno** (Dueño),
  no una por insumo. Si el turno se descontó tal cual la receta, dice
  "receta". Si el dentista cambió algo en el cierre, dice qué cambió
  ("Anestesia (carpule) 2 (receta 1)"), que es justo lo que hay que ver
  cuando alguien se equivoca. Una fila por insumo daría 50 filas o más en
  un día de 10 turnos.
- **Dentro del día, todo junto por hora, con una columna "Dentista"**, sin
  subdividir por dentista. Con 2 o 3 dentistas, subdividir parte cada día en
  tablitas de 1 o 2 filas y cuesta más ver el día entero. Para ver solo lo de
  uno, alcanza con filtrar la columna.
- **Pestañas en la misma planilla, no un archivo por mes**: el consultorio
  sigue teniendo un solo link.
- **El día más nuevo arriba**: casi siempre se entra a mirar los últimos días.

**Lo que se descartó**: un Google Docs por mes. Un documento de texto no se
puede filtrar por dentista ni por insumo, y pedía una conexión nueva con
Google más un paso que cree el documento de cada mes. La planilla ya está
armada y conectada.

**El reconteo sigue siendo opcional**, como hasta ahora (decisión 21). Si un
recuento corrige el stock, también queda en el historial con la diferencia
("Recuento: Guantes de nitrilo −6 pares").

Implementación en el **paso 39c**.

### 35. El insumo lo elige el agente mirando la lista, no la base comparando texto

*Bug real encontrado por Dueño, 2026-09-23 (sesión 21). Fix diseñado por
Opus.*

"Usé 2 anestesias en la extracción" terminó en "No encontré ningún insumo
cargado como 'anestesias'", porque el insumo se llama `Anestesia (carpule)` y
la búsqueda compara texto: "anestesias" con S no está dentro de "Anestesia
(carpule)".

**Decisión**: la base deja de adivinar a qué insumo se refiere el dentista.
`Consultar stock`, cuando el nombre no coincide, le devuelve al agente la
lista completa del consultorio, y el agente elige. Las herramientas que
escriben en la base reciben siempre el número del insumo (`insumo_id`), nunca
un nombre.

**Por qué**: el dentista tiene que poder escribir como habla ("usé 5
anestesias", "2 carpules", "un anestésico") sin aprenderse cómo está cargado
cada insumo. Entender eso es lenguaje, y el lenguaje lo resuelve el modelo,
no una comparación de texto. La lista de un consultorio es corta (10 hoy,
del orden de 100 en una clínica grande), así que mostrársela entera no
cuesta casi nada. Además, el recuento (pipeline 4) ya funciona así desde el
paso 36 y no dio problemas.

**Cómo elige el agente** (va como regla dura en el prompt):
- **Un solo insumo corresponde con claridad** → lo usa sin preguntar y lo
  **nombra tal como está cargado** en la respuesta ("registré 2 de Anestesia
  (carpule)"). Así no se pregunta de más, y si eligió mal, el dentista lo ve
  en el momento.
- **Más de uno podría ser** → pregunta cuál, con las opciones.
- **Ninguno** → dice que no está cargado y muestra la lista.

**Lo que se descartó**:
- **Sacar la S final antes de buscar**: arregla "anestesias", pero no
  "carpules" (no está en el nombre), ni "anestésicos", ni plurales como
  "lápices".
- **Búsqueda por parecido de letras** (trigramas, `pg_trgm`): no entiende
  sinónimos y necesita un umbral de parecido. Si es permisivo, puede
  **descontar stock del insumo equivocado sin avisar**, que es peor que no
  encontrarlo. Tampoco está instalada en la base.
- **Contestar el nombre exacto y seguir** (lo que se hizo en la sesión 13):
  sirve para destrabar una prueba, pero deja el problema para cada dentista y
  cada mensaje.

Implementación en el **paso 34d**.

### 36. El dentista puede agregar un insumo nuevo por WhatsApp, con un "mínimo a tener" opcional

*Pedido de los dentistas en la reunión del 2026-09-23 (implantes). Decidida
con Dueño ese mismo día (sesión 25).*

El agente de Stock suma una herramienta, "Agregar insumo". Si el dentista
nombra algo que no está cargado ("compré 3 implantes"), el bot ofrece
agregarlo. Pide en un solo mensaje lo que falte: cómo lo cuenta (unidad),
cuántos tiene ahora y, opcional, **cuántos quiere tener siempre como
mínimo**. Confirma y lo crea. El insumo aparece en la planilla y el alta
queda en el historial del mes a nombre de quien lo cargó.

El mínimo es una columna nueva, `insumos.stock_minimo` (vacía = sin
mínimo). Si el stock queda **por debajo** del mínimo, la planilla lo pinta en
rojo ("Comprar ya") y la lista de compra pide lo que falta para volver a
llegar. Ejemplo: implantes con mínimo 2. Con 2 en stock no pasa nada. Se usa
uno y queda 1: se pinta en rojo y la lista pide 1.

**Por qué el mínimo (elegido por Dueño)**: los implantes son de uso
esporádico. Un mes no se usa ninguno y otro mes se usan 3, así que no hay
consumo diario que calcular (decisiones 10 y 31) y hoy se verían en gris
hasta llegar a 0. Los dentistas dijeron que los compran "para tener", y eso
es justamente un mínimo. La decisión 33 descartó un mínimo fijo **para todos
los insumos**, porque para lo que se gasta todos los días la fecha de compra
dice más que un número. Esta decisión no la contradice: el mínimo es
opcional y está pensado para lo esporádico. Si un insumo tiene consumo y
además mínimo, gana el que pida más.

**Por qué pide tan poco**: solo nombre, unidad, cantidad y mínimo, que es lo
que el dentista sabe decir sin pensar. El resto queda con valores por
defecto y se completa a mano si hace falta: la unidad de compra es la misma
que la de uso, `consumo_por_compra = 1`, sin proveedor y no crítico. Pedir
proveedor o cuántos trae la caja convierte un mensaje en un formulario.

**Reabre algo descartado el 2026-09-16**: esa vez se descartó que el bot
creara insumos, por dos motivos: juntar 5 o 6 datos (unidades, conversión,
crítico, consumo estimado) en un chat apurado, y el riesgo de ensuciar los
cálculos de agotamiento con datos mal cargados. Tampoco había evidencia de
que fuera a pedirse. Ahora cambian las tres cosas:
- **Hay evidencia**: los dentistas lo pidieron en la reunión.
- **Se piden 2 o 3 datos**, no 6.
- **No ensucia los cálculos**: un insumo creado por el bot nace sin receta y
  sin `consumo_diario_estimado`. Así no entra en la vista
  `consumo_diario_insumos`, y la planilla y la lista lo tratan solo por su
  stock y su mínimo. Ningún número inventado llega al cálculo de
  agotamiento.

**Contra duplicados**: antes de crear, el agente mira la lista con la regla
11 (si hay algo parecido, pregunta "¿es este?"). Como red de seguridad, la
base no crea uno con el mismo nombre (sin tildes ni mayúsculas) que otro ya
activo.

**Lo que queda afuera**: dar de baja un insumo, cambiar el mínimo de uno que
ya existe y cargarle receta a uno nuevo. Hoy se hacen a mano; si se piden, se
diseñan aparte.

Implementación en el **paso 47**.

## Verificación de esta etapa

**Corte a datos reales**

- Ningún `movimientos_stock`, `listas_compra` ni `listas_compra_items` anterior
  a la fecha de corte.
- Ningún insumo ficticio queda con `activo = true`.
- Los crons siguieron sin escribirle a nadie hasta el paso 6 del corte
  (`hora_cierre_dia` en `NULL` hasta ese momento).
- Si al momento del corte ya hubiera turnos de pacientes reales, ninguno
  cambió de estado durante las pruebas. Hoy no hay ninguno: todos los turnos
  de la base son de prueba.

**Reemplazo de datos**

- Ningún insumo activo queda con `consumo_por_compra` o `unidad_compra` sin
  valor real: es lo que rompe la traducción a cajas del escalón 3.
- Los `movimientos_stock` de las pruebas del escalón 1 siguen existiendo y
  apuntando a los mismos `insumo_id`.

**Escalón 2**

- Día con turnos de tratamientos distintos, contestado "vinieron todos": el
  descuento es kit base más extras, por turno, sin ningún movimiento duplicado.
- Marcar un paciente como ausente: ese turno no genera movimientos y queda en
  `ausente`.
- Declarar un consumo atípico ("usé 4 pares de guantes"): pisa la receta solo
  para ese turno.
- No contestar el cierre: al día siguiente los movimientos existen con
  `confirmado = false` y los turnos quedan en `atendido`.
- Contestar el cierre dos veces, o tarde: el segundo intento no descuenta de
  nuevo (falla contra el índice único `(turno_id, insumo_id)`) y el bot lo
  explica sin decir "error del sistema".
- Recuento con una diferencia deliberada: queda un movimiento de tipo
  `recuento` y el saldo pasa a ser el contado.
- Un dentista sin turnos ese día no recibe ningún mensaje de cierre.
- **Confirmación suelta durante el día (paso 34b)**: con dos turnos ya
  terminados y sin marcar, decir "vino Juan" antes del cierre deja **solo** el
  de Juan en `atendido` y genera movimientos solo de ese turno; el otro sigue
  en `confirmado`. A las 20:00, el mensaje de cierre lista únicamente el que
  quedó.
- **Nombre de un turno futuro (paso 34b)**: decir "faltó José" cuando el turno
  de José todavía no ocurrió — el bot responde que no está entre los
  pendientes, no marca nada y no dice "error del sistema".

**Planilla**

- Un ajuste por WhatsApp se ve en la planilla sin esperar al cron.
- La planilla del consultorio 1 no muestra ningún insumo de otro consultorio.
- **Estado de compra (paso 40b)**: con `proxima_compra` cargada, todo lo
  naranja o rojo de la planilla es exactamente lo que `Generar lista` mete en
  la lista, y nada sin color entra. Un crítico que llega a la compra pero sin
  los días de colchón sale en rojo.

**Eventos de calendario (paso 39b)**

- El evento del día de compras aparece **una sola vez** en el calendario del
  consultorio 1, aunque el consultorio tenga dos dentistas, y es de día
  completo (no ocupa una franja horaria).
- Crear un turno para ese mismo día sigue funcionando igual: el evento no
  bloquea ningún horario ni aparece como ocupado.
- Registrar un recuento crea el evento del siguiente, con la fecha correcta
  según `frecuencia_recuento`.
- Con la credencial de Google caída, registrar un recuento **sigue
  funcionando**: lo único que falta es el evento.

**Escalón 3**

- Insumo que se agota dentro de su ventana: aparece en la lista del día previo
  a `proxima_compra`, con la cantidad en unidad de compra y redondeada hacia
  arriba.
- Insumo del mismo proveedor que se agota un poco más adelante: aparece
  arrastrado en la misma lista.
- Insumo de otro proveedor: sale en una lista separada.
- Confirmar la compra desde un dentista y verificar que el stock sumó una sola
  vez. Confirmar después desde el otro: avisa que ya está cargada y no suma de
  nuevo.
- Confirmar con una excepción ("de guantes traje 2 cajas"): entra la cantidad
  real, no la sugerida, y queda registrada en `cantidad_recibida`.
- Insumo crítico bajo umbral un día que no es el de compras: avisa igual.
  Repetir con uno no crítico: tiene que esperar.
- Semana con agenda cargada de un tratamiento pesado: la fecha de agotamiento
  de sus insumos se adelanta respecto de la que daría el histórico solo.

**Transversal, antes de dar por cerrado cualquier escalón**

Correr los casos de `resultados esperados/Comportamiento esperado del bot.md`
que tocan al dentista, para confirmar que la agenda no se rompió. El escalón 2
es lo primero que escribe `atendido`/`ausente` en `turnos`, y hay flujos de
cancelar y reagendar que filtran por `estado = 'confirmado'` sin acotar por
fecha: que dejen de encontrar turnos ya ocurridos es el comportamiento
deseado, pero hay que verlo pasar en vivo, no asumirlo.
