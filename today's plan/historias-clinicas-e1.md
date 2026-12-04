> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 4 Probar (02/12: ensayo, 0005 aplicada, punto 7 de `claude_pruebas`, B y C ✅ salvo C3)
> - [x] 1 Planificar (OK Dueño 2026-11-15) · [x] 2 Construir · [x] 3 Validar (vuelta 2) · [ ] 4 Probar (falta C3) · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** ninguno (E1 es solo base; no hay re-listado de n8n).

# Historias clínicas E1: la base

## Contexto

Es el escalón E1 de `historias-clinicas.md` (`## Próximos pasos`, punto 3):
tablas, reglas de acceso, huellas, registro de lecturas y las funciones que
validan, con datos de prueba. Va antes que E2 (herramientas del Asesor) porque
esas herramientas necesitan las tablas. No toca n8n.

Las 15 decisiones del plan general (OK de Dueño, 15/11) se aplican tal cual.
Este plan agrega las decisiones técnicas que hacen falta para construirlas.
Las fuentes legales están en `historias-clinicas-proceso.md`.

## Alcance

- **Entra:** migración `0005-historias-clinicas.sql` (6 tablas, 1 vista, 7
  funciones públicas más las internas, triggers, permisos), la misma
  estructura en `config/esquema-base.sql`, las líneas de `claude_pruebas` en
  `today's plan/pruebas-automaticas.md` (`### Instalación` y `### Modo
  producción`), y el script de pruebas `pruebas/hc-e1.sql`.
- **No entra:** herramientas del Asesor (E2), panel y login (E3), firma con
  certificado (solo queda el lugar), adjuntos, la limpieza por años de
  conservación (nada se borra en E1) y el anclaje externo de las huellas
  (decisión 5, va antes de datos reales).

## Decisiones (con el porqué)

### 1. Una base por clínica: la clínica no es una columna

Las reglas de acceso trabajan dentro de una sola clínica. Por qué: Dueño
eligió la opción A el 15/11, porque ya está decidido un Supabase por clínica.
Si algún día se juntan clínicas, se suma la columna con una migración.

### 2. Nadie toca las tablas: ni n8n, ni Claude, ni el panel

`n8n_app`, `claude_pruebas`, `anon` y `authenticated` no tienen ningún permiso
sobre las tablas `hc_*`, la vista ni sus secuencias, ni siquiera para leer.
Todo pasa por funciones `security definer`. Por qué: `n8n_app` tiene
BYPASSRLS, así que las reglas de fila no lo frenan; lo único que lo frena es
no tener permiso sobre la tabla. Y si pudiera leer directo, la lectura no
quedaría registrada (decisión 8 del plan general).

### 3. Bloqueo de cambios con triggers

Cada tabla `hc_*` (salvo `hc_ajustes`) tiene triggers que rechazan UPDATE,
DELETE y TRUNCATE, también para el dueño de la base. Por qué: es la regla
"solo se agrega" puesta en la base, no en la buena conducta de quien escribe.

### 4. Huella encadenada con una receta escrita campo por campo

La receta exacta está en el Cambio 8. Por qué (Codex, hallazgo 4): si el
constructor elige el orden de los campos o el formato de las horas, la
verificación de mañana puede no coincidir con la de hoy. Las horas van en UTC
con microsegundos: n8n está en Nueva York y Supabase en UTC, y la huella no
puede depender de la zona de la sesión.

### 5. Qué detecta la huella y qué no

Detecta cualquier cambio en una ficha, una entrada, sus piezas o una firma
**que sigue guardada**, y una entrada borrada en el medio. **No detecta** que
alguien con acceso de dueño borre la última entrada o una firma, ni que
recalcule todas las huellas. Por qué (Codex, hallazgo 5): para detectar eso
hace falta guardar fuera de la base la cantidad de entradas y la última huella
de cada ficha (por ejemplo, en el respaldo diario). Va en la lista de "antes de
datos reales"; en E1 `hc_verificar_cadena` ya devuelve esos dos valores para
poder guardarlos.

### 6. La firma es una fila nueva, no un cambio de estado

`hc_firmas` guarda cada firma; una entrada está "firmada" si tiene una fila
ahí. Por qué: cambiar `borrador_ia` a `firmada` sería un UPDATE, y la decisión
5 del plan general dice que nada se pisa. Firma solo quien atendió
(`dentista_id` de la entrada).

### 7. Corregir: la entrada nueva conserva el tipo y dice qué corrige

Una corrección es una entrada del **mismo tipo** que la que corrige, con
`corrige_id` y `correccion` = `reemplaza` o `anula`. Vigente = ninguna otra
entrada la tiene en `corrige_id` y no es una anulación. Solo se corrige una
entrada vigente. Anular un reemplazo deja sin contenido vigente a las dos
(para volver, se carga una entrada nueva). Por qué (Codex, hallazgo 6): con un
tipo `reemplazo` aparte se perdía si lo corregido era una consulta o un
antecedente, y la regla de vigencia se contradecía. Hay una sola función de
vigencia, que usan leer, firmar, corregir y el odontograma.

### 8. `antecedentes` y `datos_paciente` son fotos completas

Cada entrada de esos tipos repite todos los datos, no solo lo que cambió;
leer muestra la última vigente. Por qué: si cada una trajera solo el campo
nuevo, "tomar la última" perdería las alergias o el tutor.

### 9. La ficha guarda la identidad; el resto son entradas

`hc_fichas` tiene la identidad (documento, nombre, fecha de nacimiento) y los
datos del primer día. Alergias, antecedentes, cambios de contacto o de tutor
son entradas. Por qué: esos datos cambian con el tiempo, y como entradas
quedan con fecha, autor y huella.

### 10. La ficha no exige un número de WhatsApp

`hc_fichas.cliente_id` puede quedar vacío. Por qué: un chico puede no tener
teléfono, y `clientes.numero` es obligatorio y único. La ficha guarda su
propio documento y, si es menor, los datos del tutor.

### 11. Modelo "independiente": cada dentista tiene su propia ficha

En `compartida`, la ficha no tiene titular y la ven todos los dentistas. En
`independiente`, cada ficha tiene `dentista_titular_id` y solo la ve y la
escribe ese dentista; el mismo paciente puede tener una ficha con cada uno.
**El modelo no se puede cambiar una vez que hay alguna ficha.** Por qué
(Codex, hallazgo 3): cambiarlo con fichas cargadas deja documentos repetidos o
fichas sin titular, y como no se pueden editar, no hay arreglo.

### 12. Todo lo que toca una ficha la traba primero

`hc_agregar_entrada` y `hc_firmar` traban la ficha (`select ... for update`)
antes de mirar vigencia, firma o huella anterior. `hc_crear_ficha` traba la
fila de `hc_ajustes` (`for share`), así no se cruza con un cambio de modelo.
`unique (ficha_id, huella_anterior)` frena dos entradas colgadas de la misma.
Por qué (Codex, hallazgo 7): sin el mismo candado, una firma podía caer sobre
una entrada que otro estaba corrigiendo en ese momento.

### 13. Un rechazo de acceso no tira error: devuelve `ok: false`

Cuando alguien no puede ver una ficha, la función guarda la fila `denegada` en
`hc_lecturas` y **devuelve** `{"ok": false, "error": "..."}`. Los datos mal
cargados (pieza inválida, documento repetido) sí tiran error, porque ahí no
hay nada que registrar. Por qué (Codex, hallazgo 1): un error deshace todo lo
de la llamada, también la fila `denegada`. Límite: si quien llama deshace su
propia transacción, se pierde el registro; n8n confirma cada consulta sola,
así que no pasa.

### 14. n8n es quien dice qué dentista llama

La base comprueba que `p_actor` es un dentista, pero no puede saber si
realmente es él: todas las llamadas de n8n entran con el mismo usuario. Por
qué (Codex, hallazgo 10): queda escrito para E2, donde el actor sale del
número de WhatsApp verificado (`clientes`), **nunca** de un texto que arme el
modelo. El panel (E3) no usa este parámetro: saca al actor de su login.

### 15. Firmar no se puede desde WhatsApp

`hc_firmar` rechaza la sesión de `n8n_app` y no se le da permiso. Por qué: un
"sí" desde un número de WhatsApp no identifica a una persona (decisión 4 del
plan general). En E1 solo la usa `claude_pruebas` para probar; en E3 se le da
al panel.

### 16. `claude_pruebas` pierde las 7 funciones en producción

Por qué (Codex, hallazgo 2): las funciones corren como dueño de la base, así
que la regla de "solo teléfonos de prueba" del modo producción no las frena.
Con datos reales, Claude no lee ni escribe historias.

### 17. `turno_id` sin clave foránea

Por qué: con clave foránea, borrar un turno de prueba fallaría o tendría que
pisar la entrada. Mismo criterio que `turnos_eventos`.

### 18. Los datos de prueba no se borran con funciones

No hay función para borrar. Antes del primer paciente real, Dueño corre una
vez, a mano, el bloque "Vaciar antes de datos reales" (queda comentado).
Dueño, 15/11: por ahora no se borra nada. Por qué: una función de borrado
sería una puerta abierta para siempre.

### 19. E1 es la migración 0005

La `0004-dentistas-tratamientos.sql` se aplicó el 15/11 a las 05:36 UTC
(`esquema_migraciones` tiene 1-4). E1 es `0005-historias-clinicas.sql` y va
como fila 5 en `config/esquema-base.sql`, encima de los cambios de dentistas.

## Encargo para el constructor

**Archivos:** nuevo `migraciones/0005-historias-clinicas.sql` (`-- tipo:
agrega`, registro con `migraciones.hash_0005` igual que la 0004); parte nueva
`-- 9. Historias clínicas` en `config/esquema-base.sql` (después de la parte 8,
antes del `commit`); líneas nuevas en `today's plan/pruebas-automaticas.md`;
nuevo `pruebas/hc-e1.sql`.

**No tocar:** ninguna tabla, función ni permiso que ya exista; los `alter
default privileges` de la parte 4; n8n; `historias-clinicas.md`; los cambios
de dentistas sin commit en `config/esquema-base.sql`.

**Terminó cuando:** los cuatro archivos están escritos; la migración se puede
correr dos veces seguidas con el mismo hash sin error y sin cambiar nada la
segunda vez; el bloque de permisos (Cambio 11) está dentro de la transacción;
`pruebas/hc-e1.sql` tiene todos los casos de la parte A. Codex no aplica nada
en ninguna base.

**Convenciones:** PostgreSQL 17 (la base actual es 17.6).
`bigint generated always as identity`; `text` con `check` (no enum);
`timestamptz`; índice en cada clave foránea; comentarios en castellano como el
resto del esquema. Para que se pueda repetir: `create table if not exists`,
`create or replace function`, `drop trigger if exists` + `create trigger`,
`insert ... on conflict do nothing`. Constantes: canales `('whatsapp','panel','papel')`.

### Cambio 1 — tabla `hc_ajustes` (una fila)

| Columna | Tipo y regla |
|---|---|
| `id` | `smallint primary key default 1`, `check (id = 1)` |
| `pais` | `text not null default 'AR'`, `check (pais in ('AR','BR'))` |
| `provincia` | `text` (nulo = sin cargar) |
| `zona_horaria` | `text not null default 'America/Argentina/Buenos_Aires'` (para "hoy" de la clínica) |
| `anios_conservacion` | `smallint not null default 10`, `check (anios_conservacion > 0)` |
| `modelo_acceso` | `text not null default 'compartida'`, `check in ('compartida','independiente')` |
| `edad_mayoria` | `smallint not null default 18`, `check (edad_mayoria between 14 and 21)` |
| `updated_at` | `timestamptz not null default now()` |

`insert ... values (default...) on conflict do nothing`. Trigger `before
update`: si cambia `modelo_acceso` y existe alguna fila en `hc_fichas`, error
"No se puede cambiar el modelo de acceso con fichas cargadas"; siempre pone
`updated_at = now()`. Trigger que rechaza DELETE y TRUNCATE.

### Cambio 2 — tabla `hc_fichas` (solo se agrega)

| Columna | Tipo y regla |
|---|---|
| `id` | identity, primary key |
| `documento_tipo` | `text not null`, `check in ('DNI','pasaporte','CPF','RG','otro')` |
| `documento_numero` | `text not null`, `check (documento_numero ~ '^[A-Z0-9]+$')` |
| `nombre_completo` | `text not null`, `check (btrim(nombre_completo) <> '')` |
| `fecha_nacimiento` | `date not null` |
| `cliente_id` | `bigint references clientes(id)`, nulo permitido |
| `dentista_titular_id` | `bigint references clientes(id)`; nulo en `compartida`, obligatorio en `independiente` (lo controla la función) |
| `datos_iniciales` | `jsonb not null default '{}'`, `check (jsonb_typeof(datos_iniciales) = 'object')` |
| `fecha_inicio` | `date not null` |
| `creada_por` | `bigint not null references clientes(id)` |
| `canal` | `text not null`, check de canales |
| `sesion` | `text not null default session_user` |
| `created_at` | `timestamptz not null` (lo pone la función) |
| `huella` | `text not null` |

Índices únicos: `(documento_tipo, documento_numero, coalesce(dentista_titular_id, 0))`
y `(cliente_id, coalesce(dentista_titular_id, 0)) where cliente_id is not null`.
Búsqueda: función `hc_normalizar(text) returns text immutable` =
`lower(public.unaccent('public.unaccent'::regdictionary, $1))` y un índice
sobre `hc_normalizar(nombre_completo)`. Comentario: si cambian las reglas de
`unaccent`, `reindex`.

### Cambio 3 — tabla `hc_entradas` (solo se agrega)

| Columna | Tipo y regla |
|---|---|
| `id` | identity, primary key |
| `ficha_id` | `bigint not null references hc_fichas(id)` |
| `tipo` | `text not null`, `check in ('consulta','hallazgo','plan','consentimiento','antecedentes','datos_paciente')` |
| `correccion` | `text`, `check in ('reemplaza','anula')` |
| `corrige_id` | `bigint references hc_entradas(id)`; `check ((correccion is null) = (corrige_id is null))` |
| `fecha_atencion` | `date not null` |
| `dentista_id` | `bigint not null references clientes(id)` (quien atendió) |
| `cargada_por` | `bigint not null references clientes(id)` (quien la cargó) |
| `canal` | `text not null`, check de canales |
| `estado_inicial` | `text not null`, `check in ('borrador_ia','firmada')`; `check (canal <> 'whatsapp' or estado_inicial = 'borrador_ia')` |
| `motivo`, `diagnostico`, `tratamiento`, `materiales`, `observaciones`, `proxima_indicacion` | `text` |
| `tratamiento_id` | `bigint references tratamientos(id)` |
| `datos` | `jsonb not null default '{}'`, objeto |
| `turno_id` | `bigint` **sin** clave foránea (decisión 17) |
| `sesion` | `text not null default session_user` |
| `created_at` | `timestamptz not null` (lo pone la función) |
| `huella_anterior` | `text not null` |
| `huella` | `text not null` |

`unique (ficha_id, huella_anterior)`. Índice único parcial `(corrige_id) where
corrige_id is not null` (una entrada se corrige una sola vez). Índices en
`ficha_id`, `dentista_id`, `cargada_por`, `tratamiento_id`. En E1 la función
siempre guarda `borrador_ia`; `firmada` queda para la carga del papel (E3).

### Cambio 4 — tabla `hc_piezas` (solo se agrega)

| Columna | Tipo y regla |
|---|---|
| `id` | identity, primary key |
| `entrada_id` | `bigint not null references hc_entradas(id)` |
| `pieza` | `smallint not null`; `check ((pieza / 10 between 1 and 4 and pieza % 10 between 1 and 8) or (pieza / 10 between 5 and 8 and pieza % 10 between 1 and 5))` |
| `cara` | `text`, `check in ('oclusal','mesial','distal','vestibular','lingual_palatino')`; nulo = pieza entera |
| `estado` | `text not null`, `check in ('hallazgo','a_realizar','realizado','ausente','corona','implante','endodoncia','extraccion_indicada')` |
| `detalle` | `text` |

`unique nulls not distinct (entrada_id, pieza, cara)`. La pieza entera (cara
nula) y cada cara son renglones distintos del odontograma.

### Cambio 5 — tabla `hc_firmas` (solo se agrega)

| Columna | Tipo y regla |
|---|---|
| `id` | identity, primary key |
| `entrada_id` | `bigint not null unique references hc_entradas(id)` |
| `firmada_por` | `bigint not null references clientes(id)` |
| `tipo_firma` | `text not null`, `check in ('panel_login','certificado')` |
| `certificado` | `jsonb` (nulo en E1) |
| `sesion` | `text not null default session_user` |
| `created_at` | `timestamptz not null` (lo pone la función) |
| `huella` | `text not null` |

### Cambio 6 — tabla `hc_lecturas` (solo se agrega)

| Columna | Tipo y regla |
|---|---|
| `id` | identity, primary key |
| `ficha_id` | `bigint references hc_fichas(id)` (nulo en búsquedas) |
| `actor_id` | `bigint references clientes(id)` (nulo si el id no existe) |
| `accion` | `text not null`, `check in ('busqueda','lectura','exportacion','denegada')` |
| `canal` | `text not null`, check de canales |
| `detalle` | `text` (texto buscado, motivo o razón del rechazo) |
| `sesion` | `text not null default session_user` |
| `created_at` | `timestamptz not null default now()` |

Índices en `ficha_id` y `actor_id`. No entra en la cadena de huellas.

### Cambio 7 — triggers de "solo agregar"

`hc_no_se_modifica()` (`raise exception 'Las historias clínicas no se
modifican ni se borran: corregí con una entrada nueva'`), con trigger `before
update or delete ... for each row` y `before truncate ... for each statement`
en `hc_fichas`, `hc_entradas`, `hc_piezas`, `hc_firmas` y `hc_lecturas`.

### Cambio 8 — receta de las huellas

- `hc_texto_hora(timestamptz)` = `to_char($1 at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"')`;
  fechas `date` = `to_char($1, 'YYYY-MM-DD')`. Los nulos quedan `null` de JSON.
- `hc_sha(text)` = `encode(sha256(convert_to($1, 'UTF8')), 'hex')`.
- Los `id` propios no entran (el orden lo da la cadena). Cada función guarda
  `created_at` con un valor calculado una vez (`clock_timestamp()`) y usa ese
  mismo valor en la huella.
- **Ficha:** `hc_sha(jsonb_build_array('ficha_v1', documento_tipo,
  documento_numero, nombre_completo, fecha_nacimiento, cliente_id,
  dentista_titular_id, datos_iniciales, fecha_inicio, creada_por, canal,
  sesion, created_at)::text)`.
- **Piezas de una entrada:** `coalesce(jsonb_agg(jsonb_build_array(pieza,
  cara, estado, detalle) order by pieza, cara nulls first), '[]')`.
- **Entrada:** `hc_sha(jsonb_build_array('entrada_v1', huella_anterior,
  ficha_id, tipo, correccion, corrige_id, fecha_atencion, dentista_id,
  cargada_por, canal, estado_inicial, motivo, diagnostico, tratamiento,
  materiales, observaciones, proxima_indicacion, tratamiento_id, datos,
  turno_id, sesion, created_at, <piezas>)::text)`.
- **Firma:** `hc_sha(jsonb_build_array('firma_v1', <huella de la entrada>,
  entrada_id, firmada_por, tipo_firma, certificado, sesion, created_at)::text)`.
- `huella_anterior` de la primera entrada = huella de la ficha; de las demás =
  huella de la entrada de `id` anterior en la misma ficha.

### Cambio 9 — vigencia y vista `hc_odontograma`

`hc_vigente(entrada_id) returns boolean stable` (interna): la entrada existe,
`correccion` no es `anula` y ninguna otra la tiene en `corrige_id`.

Vista `hc_odontograma` (`security_invoker = true`), sobre las piezas de
entradas vigentes. Por `(ficha_id, pieza, cara)`: `estado_inicial` y
`entrada_inicial_id` (la primera por `fecha_atencion, id`), `estado_actual`,
`entrada_actual_id` y `fecha_actual` (la última). Sin permisos para nadie: se
lee dentro de `hc_leer_ficha`.

### Cambio 10 — funciones

Todas: `security definer`, `set search_path = ''`, objetos con `public.`,
built-ins sin calificar, dueño `postgres`, `revoke execute ... from public,
anon, authenticated`. Las públicas devuelven `jsonb`.

**Reglas comunes de las públicas:**
- `p_canal` dentro de los canales; si `session_user = 'n8n_app'`, solo
  `whatsapp`.
- **Actor:** `p_actor` existe en `clientes` con `rol = 'dentista'`. Si no, y
  hay ficha en juego: fila `denegada` y `{"ok": false, "error": "Ese usuario no
  es un dentista"}`; sin ficha, igual pero con `ficha_id` nulo.
- **Acceso a una ficha** (`hc_puede_ver(p_actor, p_ficha_id)`, interna):
  `compartida` → sí; `independiente` → solo si es el titular. Si no: fila
  `denegada` y `{"ok": false, "error": "No tenés acceso a esta ficha"}`. Ficha
  inexistente: `{"ok": false, "error": "No existe esa ficha"}` (sin fila).
- Éxito: `{"ok": true, ...}`. Datos inválidos: `raise exception` con un texto
  en castellano que el Asesor pueda repetir.
- "Hoy" = `(now() at time zone hc_ajustes.zona_horaria)::date`.

**`hc_crear_ficha(p_actor bigint, p_canal text, p_datos jsonb)`**
| Clave de `p_datos` | Regla |
|---|---|
| `documento_tipo` | obligatoria, de la lista |
| `documento_numero` | obligatoria; se limpia: mayúsculas y solo `[A-Z0-9]`; vacía después de limpiar → error |
| `nombre_completo` | obligatoria; `btrim`; vacía → error |
| `fecha_nacimiento` | obligatoria, `AAAA-MM-DD`; futura o de hace más de 120 años → error |
| `cliente_id` | opcional; si viene, existe con `rol = 'cliente'` |
| `fecha_inicio` | opcional, por defecto hoy; futura → error |
| `datos_iniciales` | opcional, objeto. Si es menor (edad < `edad_mayoria`): `datos_iniciales.tutor` con `nombre`, `documento` y `vinculo` no vacíos → si no, error. `tutor.cliente_id` opcional, debe existir |

Traba `hc_ajustes` (`for share`); en `independiente`, titular = actor.
Duplicado → error "Ya existe una ficha con ese documento (ficha N)".
Devuelve `{"ok": true, "ficha_id", "huella"}`.

**`hc_buscar_paciente(p_actor bigint, p_canal text, p_texto text)`**
`p_texto` vacío → error. Si `p_texto` limpio (como el documento) tiene dígitos
y coincide con un documento, busca por documento exacto; si no, por
`hc_normalizar(nombre_completo) like '%' || hc_normalizar(p_texto) || '%'`.
Solo fichas que el actor puede ver; máximo 5, por nombre. Registra
`busqueda` con el texto. Devuelve `{"ok": true, "candidatos": [{ficha_id,
nombre_completo, fecha_nacimiento, documento_tipo, documento_final (3 últimos),
es_menor}]}`.

**`hc_agregar_entrada(p_actor bigint, p_canal text, p_ficha_id bigint, p_entrada jsonb, p_piezas jsonb)`**
Acceso → traba la ficha (`for update`) → valida → inserta entrada y piezas.
| Clave de `p_entrada` | Regla |
|---|---|
| `tipo` | obligatoria, de la lista |
| `correccion`, `corrige_id` | juntas o ninguna. `corrige_id`: misma ficha, vigente, mismo `tipo` |
| `fecha_atencion` | opcional, por defecto hoy; futura → error |
| `dentista_id` | opcional, por defecto el actor; debe ser dentista; en `independiente`, igual al actor |
| `motivo` … `proxima_indicacion` | opcionales, texto; vacío = nulo |
| `tratamiento_id` | opcional; existe en `tratamientos` |
| `datos` | opcional, objeto |
| `turno_id` | opcional; existe en `turnos` |

Contenido mínimo (si `correccion = 'anula'`: solo `observaciones` obligatoria
como motivo, sin piezas ni otros campos):
`consulta` → `motivo` o `tratamiento`; `hallazgo` → `diagnostico` o piezas;
`plan` → `tratamiento` o piezas; `consentimiento` → `datos.tratamiento_texto`
no vacío y `datos.aceptado` booleano; `antecedentes` y `datos_paciente` →
`datos` no vacío (foto completa, decisión 8).
`p_piezas`: lista (puede ser `[]`, nunca nulo) de `{pieza, cara, estado,
detalle}`; `(pieza, cara)` repetido → error.
`estado_inicial = 'borrador_ia'`, `cargada_por` = actor. Devuelve
`{"ok": true, "entrada_id", "huella"}`.

**`hc_firmar(p_actor bigint, p_entrada_id bigint)`**
`session_user = 'n8n_app'` → error. Traba la ficha de la entrada → acceso →
vigente (si no, error "Esa entrada fue corregida o anulada") → sin firma (si
no, error "Ya está firmada") → actor = `dentista_id` de la entrada (si no,
error "Firma quien atendió"). `tipo_firma = 'panel_login'`. Devuelve
`{"ok": true, "firma_id"}`.

**`hc_leer_ficha(p_actor bigint, p_canal text, p_ficha_id bigint, p_motivo text, p_limite int default 20)`**
`p_limite` nulo → 20; menor a 1 → 1; mayor a 100 → 100. Registra `lectura`
con el motivo. Devuelve `{"ok": true, "ficha": {identidad, datos_iniciales},
"datos_paciente": <última vigente o null>, "antecedentes": <última vigente o
null>, "entradas": [últimas p_limite vigentes de los otros tipos, con
estado (firmada / borrador_ia), correccion y corrige_id], "odontograma":
[filas de la vista]}`.

**`hc_exportar_ficha(p_actor bigint, p_canal text, p_ficha_id bigint)`**
Registra `exportacion`. Devuelve todo: ficha, todas las entradas (también las
corregidas, con su vigencia), piezas, firmas y huellas.

**`hc_verificar_cadena(p_ficha_id bigint)`**
Recalcula ficha → entradas por `id` (y que cada `huella_anterior` sea la huella
recalculada del eslabón previo) → firmas. No devuelve contenido clínico ni
registra lectura. Devuelve `{"ok": bool, "primera_rota": null | "ficha" |
"entrada N" | "firma N", "entradas": cantidad, "huella_final": text}`.

**Internas** (`hc_normalizar`, `hc_texto_hora`, `hc_sha`, `hc_vigente`,
`hc_puede_ver`, las de huella y las de triggers): sin `execute` para nadie
salvo el dueño. `hc_normalizar` necesita poder usarse en el índice: queda con
dueño `postgres`.

### Cambio 11 — permisos y verificación dentro de la transacción

Al final, después de crear todo: `revoke all` sobre las 6 tablas, sus
secuencias y la vista `from public, anon, authenticated, n8n_app` (y
`claude_pruebas` si el rol existe). `enable row level security` en las 6, sin
políticas. `grant execute` a `n8n_app` en: `hc_buscar_paciente`,
`hc_crear_ficha`, `hc_agregar_entrada`, `hc_leer_ficha`, `hc_exportar_ficha`,
`hc_verificar_cadena`.

**Matriz que el bloque `do` comprueba antes del `commit`** (aborta si algo no
da). Roles: `anon`, `authenticated`, `n8n_app` y `claude_pruebas` (si existe).
- Tablas, vista y secuencias `hc_*`: ningún privilegio para los cuatro.
- Funciones: `n8n_app` ejecuta exactamente las 6 de arriba; `anon` y
  `authenticated` ninguna `hc_*`; ningún rol ejecuta una interna.
- La consulta de la matriz va también comentada al final de la parte 9, para
  correrla después de instalar `claude_pruebas`.

### Cambio 12 — `claude_pruebas` (en `pruebas-automaticas.md`)

En `### Instalación`, punto 7 nuevo: `grant execute` en las 7 funciones
públicas (también `hc_firmar`, solo para probar) a `claude_pruebas`; después,
`revoke all` sobre tablas, vista y secuencias `hc_*`; al final, la consulta de
la matriz. Sin políticas, auditoría ni tope: las funciones ya dejan `sesion =
claude_pruebas` en cada fila. Regla escrita ahí: **todo `grant` general que se
corra después termina con este `revoke` y la matriz**. En `### Modo
producción`: `revoke execute` de las 7 funciones a `claude_pruebas`. En la
base actual estas líneas se corren aparte, con el mismo OK que la migración.

### Cambio 13 — `config/esquema-base.sql`

Parte 9 con el mismo contenido que la migración, sin el bloque de hash; el
`insert` de `esquema_migraciones` suma `(5, '0005-historias-clinicas.sql',
<hash>)`; el comentario de verificación final pasa de 34 a 40 tablas y suma la
consulta de la matriz. Al final de la parte 9, comentado:

```sql
-- Vaciar antes de datos reales: correr UNA vez, a mano (decisión 18 del plan E1).
-- begin;
-- alter table public.hc_lecturas disable trigger user; -- (ídem las otras 4)
-- truncate public.hc_lecturas, public.hc_firmas, public.hc_piezas,
--          public.hc_entradas, public.hc_fichas restart identity;
-- alter table public.hc_lecturas enable trigger user;  -- (ídem las otras 4)
-- commit;
```

## Verificación

Las pruebas van en tres partes, porque cada una necesita una conexión distinta
(Codex, hallazgos 12-14). **Orden: A, después B** (B deja fichas guardadas, y
con fichas ya no se puede cambiar el modelo que usa A).

**A. Como dueño, sin guardar nada** — `pruebas/hc-e1.sql`: `begin;` … `rollback;`,
lo corre Claude por el conector de claude.ai con OK de Dueño (o Dueño en el SQL
Editor). Cada caso va en su propio bloque `do` que captura el error, compara
SQLSTATE y mensaje, y tira `FALLÓ caso N` si el resultado no es el esperado
(también si algo que tenía que fallar funcionó). Al final, `select 'A: todo OK'`.

| # | Qué se prueba | Resultado esperado |
|---|---|---|
| A1 | `update` y `delete` sobre cada una de las 5 tablas protegidas | Error "no se modifican ni se borran" |
| A2 | `truncate` de las 5 juntas en un solo comando | El mismo error (del trigger, no de las claves foráneas) |
| A3 | Apagar el trigger de `hc_entradas`, cambiar el `diagnostico` de la 2ª entrada, verificar | `ok = false`, `primera_rota = 'entrada <id>'` |
| A4 | Ídem cambiando una pieza; y cambiando una firma | Rota en esa entrada; rota en esa firma |
| A5 | Verificar con `set local timezone = 'America/New_York'` | `ok = true` |
| A6 | Pasar a `independiente` (sin fichas); A crea ficha; B lee | B: `ok = false` y fila `denegada`; búsqueda de B vacía; B crea su propia ficha del mismo documento |
| A7 | Con una ficha cargada, cambiar `modelo_acceso` | Error |
| A8 | Ficha + consulta con 16 (oclusal, `a_realizar`) y 55 (`hallazgo`) + otra consulta con 16 oclusal `realizado` | Odontograma: 16 inicial `a_realizar`, actual `realizado`; 55 `hallazgo` |
| A9 | Piezas 19 y 56; 85; mismo `(pieza, cara)` dos veces | Rechazadas; aceptada; error |
| A10 | `reemplaza` de una consulta; `anula` de otra; corregir otra vez la ya corregida; corregir con otro tipo | Leer: solo vigentes; exportar: todas; error; error |
| A11 | `corrige_id` de otra ficha | Error |
| A12 | Documento repetido escrito con puntos | Error con el número de ficha |
| A13 | Menor sin tutor; con tutor `{}`; con tutor completo | Error; error; ok |
| A14 | Actor que es paciente | `ok = false`; fila `denegada` |
| A15 | Buscar, leer, exportar y un rechazo | Una fila cada uno en `hc_lecturas`, con actor, canal y acción |
| A16 | Firmar: quien no atendió; quien atendió; otra vez; una entrada corregida | Error; ok; error; error |
| A17 | Fecha de nacimiento futura; nombre vacío; consentimiento sin `aceptado` | Error las tres |
| A18 | `p_limite` nulo, 0 y 500 | 20, 1 y 100 como máximo |

**B. Con el usuario real de Claude** (`db.py`, como `claude_pruebas`; cada
llamada se confirma sola, así que deja datos de prueba guardados):
| # | Qué se prueba | Resultado esperado |
|---|---|---|
| B1 | `select`, `update` y `delete` directos sobre `hc_entradas` | `permission denied` las tres |
| B2 | Crear la ficha "Paciente Prueba E1" (documento falso `<DOC_PRUEBA>`) y una consulta por `whatsapp` | `ok = true`; `sesion = 'claude_pruebas'` en las dos filas; estado `borrador_ia` |
| B3 | Firmar esa consulta | `ok = true`; leer dice `firmada` |
| B4 | `hc_verificar_cadena` de esa ficha | `ok = true` |

**C. Permisos y estructura, en lectura** (MCP de Supabase):
| # | Qué se prueba | Resultado esperado |
|---|---|---|
| C1 | La consulta de la matriz (Cambio 11) | Todo como dice la matriz |
| C2 | `esquema_migraciones` | Fila 5 con el hash del archivo |
| C3 | Volver a aplicar la 0005 con el mismo hash (con OK) | Sin error y sin cambios (C2 igual, `hc_ajustes` igual) |
| C4 | `get_advisors` de seguridad | Nada nuevo grave |
| C5 | Tablas viejas: la consulta de permisos del final de `esquema-base.sql` | Igual que antes de la migración |

**Revisión, no prueba:** dos sesiones a la vez (dos entradas, o firma contra
corrección) no se pueden correr desde acá; en Validar se revisa que
`hc_agregar_entrada` y `hc_firmar` traben la ficha antes de leer.

"No romper": E1 solo agrega objetos nuevos y no cambia permisos de lo que
ya existe, así que no corre `pruebas/casos.md` (C5 lo comprueba).

**Queda para DEV** (`armar-dev-y-ensayo.md`): instalar desde cero
`esquema-base.sql` + `claude_pruebas` y correr C1. Hoy no hay una base aislada
para hacerlo; en Validar, Codex compara que la parte 9 sea igual a la
migración.

## Próximos pasos

1. **✅ Hecho 02/12 (ensayo OK):** OK de Dueño al ensayo con rollback: en una sola tanda por el
   conector de claude.ai (el que escribe), la migración 0005 sin `begin`,
   `commit` ni registro de hash + `pruebas/hc-e1.sql` sin `begin`/`rollback`,
   y al final un `raise exception 'ENSAYO_OK'` a propósito que deshace todo.
   Si sale `FALLÓ caso N` o un error de la migración → etapa 6.
   - **18/11 (intento, sin correr):** OK de Dueño dado. Tanda armada (0005
     líneas 5-593 + hc-e1.sql líneas 7-630 + `raise exception 'ENSAYO_OK'`,
     1214 líneas) y revisada: sin begin/commit/rollback a nivel de tanda, sin
     CONCURRENTLY/VACUUM/ADD VALUE. Prueba previa: el conector corre varias
     sentencias en una sola transacción (`set_config(...,true)` visible en la
     sentencia siguiente) y como `postgres`. Antes de correr: Postgres 17.6,
     0 objetos `hc_*`, unaccent ya instalada, migraciones 1-4, roles
     n8n_app y claude_pruebas, 5 dentistas y 24 pacientes. La tanda **no
     corrió**: la confirmación de `execute_sql` venció a los 10 min sin
     respuesta. La base sigue igual (0 `hc_*`, migraciones 1-4). Para
     reintentar: misma tanda, con Dueño atento a aprobar el pedido.
   - **02/12 (ensayo corrido, OK):** misma tanda (1219 líneas, hash de la 0005
     coincide) por el conector que escribe, una sola vez: devolvió `ERROR
     P0001: ENSAYO_OK` (sin `FALLÓ caso N`; los 18 casos pasaron). Después:
     0 objetos `hc_*`, migraciones 1-4. Listo para pedir el OK de aplicar.
2. **✅ 0005 aplicada el 02/12** con `apply_migration` (nombre
   `0005_historias_clinicas`, `set migraciones.hash_0005` + archivo completo en
   la misma tanda, OK de Dueño). Verificado en solo lectura: registro 5 con
   hash `dc5f7aa5…c69f` (el texto guardado por `apply_migration` menos el
   `set` tiene ese mismo SHA-256, o sea, igual al archivo); 7 tablas/vista
   (6 tablas con RLS activa + `hc_odontograma`), 5 secuencias, 22 índices, 19
   funciones, 13 triggers; `n8n_app` con EXECUTE solo en las 6 funciones
   previstas y sin permisos sobre tablas; `anon`, `authenticated` y
   `claude_pruebas` sin nada; clientes 34 y turnos 45 sin cambios; 0 fichas.
   **Punto 7 de `claude_pruebas` ✅ 02/12** (OK de Dueño, por el conector, una
   vez): `claude_pruebas` con EXECUTE en las 7 públicas y nada sobre tablas,
   vista ni secuencias; `n8n_app` solo las 6 (sin `hc_firmar`); `anon` y
   `authenticated` sin nada (matriz del plan, 0 filas fuera de lo previsto).
   **B (db.py) y C (lectura, C3) ✅ 02/12**, con datos obviamente falsos. B:
   crear ficha, agregar entrada con una pieza, firmar y verificar cadena como
   `claude_pruebas`; lectura y borrado directos de `hc_fichas` y la función
   interna `hc_acceso` negados. C: buscar, leer y exportar (C3 = la
   exportación completa, la lectura más sensible). Las tres lecturas quedaron
   en `hc_lecturas` con su canal y `sesion = claude_pruebas`. **Quedan en la
   base** 1 ficha, 1 entrada, 1 pieza, 1 firma y 3 lecturas de prueba: no se
   pueden borrar por diseño (triggers de inmutabilidad); se sacan con el bloque
   "Vaciar" de `config/esquema-base.sql` (decisión 18), una vez, antes de datos
   reales. **Ojo (02/12):** al correr esto el plan estaba truncado (desde su
   primer commit) y las pruebas se armaron sin sus tablas B y C. Las secciones
   `## Contexto` a `## Verificación` se recuperaron ese día de la sesión del
   15/11; lo que falta contra ellas está abajo.
   - **B y C contra sus tablas (02/12, Claude):** B1 ✅ (`select`, `update` y
     `delete` sobre `hc_entradas`: permiso denegado las tres), B2 ✅ (entrada 2 por
     `whatsapp`, `sesion = claude_pruebas`, `borrador_ia`; la ficha es la 1, con
     documento falso `FALSOE1B0001`), B3 ✅ (firmada), B4 ✅. C1 ✅ (matriz del
     punto 7), C2 ✅, C4 ✅ (`get_advisors`: sobre `hc_*` solo el INFO "RLS sin
     políticas", esperado; el aviso de `unaccent` es de antes), C5 ✅ (permisos de
     `n8n_app` sobre las 3 tablas de versión, como pide `esquema-base.sql`).
   - **C3 sin correr:** es volver a aplicar la 0005 con el mismo hash. El OK de
     Dueño del 02/12 se dio sin tener a la vista esa definición: se le pregunta.
   - En la base quedan 1 ficha, 2 entradas, 1 pieza, 2 firmas y las lecturas de
     prueba, para el bloque "Vaciar".
3. Antes de datos reales (sumar a la lista de `historias-clinicas.md`, punto
   6): anclaje externo de las huellas (decisión 5) y correr el bloque "Vaciar".
4. E2 parte de las 6 funciones de `n8n_app` como herramientas del Asesor, con
   el actor sacado del número verificado (decisión 14).

## Decisiones fuera del encargo

Las entregó Codex al construir (15/11). Hash de la 0005:
`dc5f7aa50a14383d402bfa198c306f65212108b7a13e85469ef59da23005c69f`.

- Mensajes en castellano con SQLSTATE `P0001` para los errores sin texto
  definido — el encargo no los escribía.
- Al repetir la migración se conservan los permisos de `claude_pruebas` sobre
  las funciones — así no se deshace su instalación.
- `hc_verificar_cadena` toma un candado compartido de la ficha — para no
  cruzarse con una entrada o firma que se está guardando.
- Cada caso de `pruebas/hc-e1.sql` corre en su propia subtransacción — así A6
  no ve las fichas de otros casos.

Aceptadas en Validar vuelta 1 (las encontró el revisor; no cambian el diseño):
- `create extension if not exists unaccent` al principio de la 0005 — no hace
  nada si ya existe y evita fallar en una base sin ella.
- `hc_firmar` con una entrada que no existe devuelve `ok: false` sin fila en
  `hc_lecturas` — igual que "ficha inexistente" en las reglas comunes.
- `hc_puede_ver` también exige que el actor sea dentista — doble candado.
- `hc_crear_ficha` rechaza un `cliente_id` que ya tiene ficha — es el índice
  único del Cambio 2 con un mensaje claro.
- La anulación rechaza cualquier campo además de `observaciones` — es "solo
  `observaciones`" del Cambio 10, aplicado a todos los campos.

## Medición
| Diferencia | Gravedad | Origen | Cómo se encontró |
|---|---|---|---|
| `hc_agregar_entrada`: variable `x` y alias `x` de `jsonb_array_elements` → "column reference x is ambiguous" en toda llamada | grave | error de lectura (constructor) | Validar vuelta 1 |
| Comentario de verificación final de `esquema-base.sql` sin la consulta de la matriz | menor | error de lectura | Validar vuelta 1 |

Vuelta 2 (15/11): Codex renombró el alias a `pz(valor)` y otro alias `p` → `pr` en el bloque de permisos; sumó la matriz al final de `esquema-base.sql`. Claude revisó el cambio: la parte 9 es igual a la migración salvo el encabezado y el registro del hash. Hash nuevo `dc5f7aa5…c69f`. Coincide.
