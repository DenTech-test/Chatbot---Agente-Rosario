> **Tamaño:** L · **Construye:** Codex (scripts y migración) · **Etapa actual:** 4. Probar — tanda A aplicada (A1-A3 ✅); A4 y A5 esperan a DEV y la clínica de ensayo
> - [x] 1 Planificar (OK Dueño 2026-10-25)
> - [x] 2 Construir (tanda A, 25/10) · [x] 3 Validar (tanda A, vuelta 1: coincide) · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** ninguno. Se construyen scripts, tablas en la
> base y cambios en `config/esquema-base.sql`; los workflows de n8n no se tocan.
> **Orden (Dueño, 25/10, decisión 13):**
> - **Antes de la salida:** DEV y la clínica de ensayo armados (requisito, no
>   parte de este encargo), **tanda A** (cambios 1-2, tablas de versión) y el
>   **método a mano** de la decisión 13, probado una vez. La salida se corre
>   unos días si hace falta.
> - **Después de la salida, antes de la 2ª clínica:** **tanda B** (cambios
>   3-8, scripts), construida y probada solo en DEV y en la de ensayo.

# Actualizar clínicas en producción (tema 22)

## Contexto

Tema 22 de `today's plan/ideas-de-reuniones.md` (cubo 2, primero en el orden
confirmado por Dueño el 20/10). Hoy hay una sola instancia y los cambios se
hacen a mano en su n8n. Con el modelo "C con puertas" (decisión 1 de
`pase-a-produccion.md`) cada clínica tiene **su propio n8n y su propio
Supabase**, así que cada cambio hay que llevarlo N veces. Con 6 clínicas es 6
veces el trabajo y 6 veces la chance de que una quede atrás sin que nadie lo
note.

Lo que ya existe y este plan une:
- **Pieza 0.3** (`scripts/exportar_workflows.py`, ✅ 12/10): saca de DEV los
  42 workflows publicados conservando los IDs y, con `--destino <ficha>`,
  cambia los valores de una clínica por los de otra. Hoy todo vive dentro de
  `main()` y los faltantes solo se avisan (revisión de Codex, hallazgos 2-3).
- **`scripts/armar-prompt.py`**: arma un prompt con la ficha fija
  `config/datos-clinica.local.md`; no recibe otra ficha (hallazgo 4).
- **Pieza 0.5** del manual: "script de publicación con canario y número de
  versión", solo nombrada; era la puerta antes de la clínica 3 (pasa a la 2,
  P1).
- **Mantenimiento** de `manual-instalacion.md`: todo nace en DEV, canario,
  número de versión por instancia, cambios de base por script que frenan si
  uno falla. Son reglas sin procedimiento.
- `estrategia-entornos-dev-prod.md` §5 dice que con una clínica real el
  "swap" deja de servir y que ahí se escribe el procedimiento. Este plan es ese
  procedimiento.

API de n8n (detalle en `actualizar-clinicas-proceso.md`): `PUT
/workflows/{id}` cambia el borrador y `POST /workflows/{id}/activate` lo
publica. **Hipótesis a comprobar en el simulacro:** que crear un workflow por
API no respete un ID elegido. Mientras no se compruebe, los workflows nuevos
van por la CLI (`n8n import:workflow`, paso 2.6 del manual), que sí lo
respeta.

## Alcance

**Entra:**
- qué es una "versión" del sistema y cómo se congela;
- cómo viajan los workflows, los prompts y los cambios de base a cada clínica;
- canario, vuelta atrás, cortes a mitad y control de que ninguna quede atrás;
- los scripts (armar, publicar, controlar), las tablas de versión y la regla
  de migraciones;
- qué sigue siendo a mano (credenciales nuevas, versión de n8n, variables del
  contenedor, plantillas de Meta).

**No entra:**
- armar DEV y la clínica de ensayo (decisión 7 de `pase-a-produccion.md`,
  pasos 1.13 y parte 2 del manual): son requisito de la tanda B, no parte de
  ella;
- el alta de una clínica (manual, parte 2);
- los datos que elige cada clínica (horarios, precios, recordatorios, memoria
  del chat, renegociaciones pendientes): viven en su base y una versión nunca
  los pisa;
- **clínicas en portugués**: el interruptor de idioma
  (`idioma-portugues-switch.md`) toca nodos Code, mensajes fijos y
  transcripción, no solo el prompt. Hasta que ese plan esté construido, el
  script **se niega** a publicar en una clínica con idioma distinto de ES.

## Decisiones (con el porqué)

### 1. La unidad es la "versión", y una versión queda congelada

Una versión se llama `AAAA-MM-DD-N` y tiene dos partes:
- **En git:** `versiones/<version>.md` (qué cambió, en palabras; migraciones;
  pasos a mano; workflows nuevos y retirados; cambios de prender/apagar) y un
  tag `v<version>`.
- **Fuera de git** (tiene valores de DEV): `paquetes/<version>/`, con los
  workflows publicados de DEV, una copia de los prompts y de las migraciones
  de ese momento, la versión de n8n de DEV y un `manifiesto.json` con el hash
  de cada archivo. El hash del manifiesto va también al `.md` de git.

Publicar, controlar y volver atrás leen **siempre del paquete**, nunca de DEV
ni de la carpeta de prompts del momento. Lo único que se lee en vivo es la
ficha de cada clínica (sus datos).

**Por qué:** si volver a la versión anterior relee DEV, instala contenido nuevo
con un nombre viejo (hallazgo 1). Congelado, "¿qué versión tiene la clínica
X?" tiene una respuesta exacta.

### 2. Se describe cómo tiene que quedar, no qué cambiar

Para cada clínica, el script arma cómo **tendría** que quedar cada workflow
(el del paquete, con los valores de su ficha y sus prompts) y lo compara con lo
**publicado** en su n8n. Solo manda los que difieren.

Qué se compara y qué se manda (hallazgos 12-13):
- **Se compara y se manda:** `name`, `nodes`, `connections` y de `settings`
  solo `executionOrder`, `errorWorkflow`, `timezone`, `callerPolicy`.
- **Nunca se manda ni se compara:** `staticData` (estado de los crons y
  disparadores), `pinData`, tags, `updatedAt`, `versionId`, `meta`.
- Se compara contra la **versión publicada**; si el borrador difiere de lo
  publicado, se informa aparte ("borrador pendiente") y frena: alguien está
  tocando esa clínica.

**Por qué:** se manda lo mínimo pero nunca se pierde un cambio; si una clínica
se salteó una versión, la siguiente la pone al día. Volver atrás es publicar
la anterior. Y el mismo cálculo es el control diario (decisión 8).

### 3. Los valores de cada clínica salen de su ficha, y un faltante frena

- Workflows: la función de reemplazo de `exportar_workflows.py`, separada de
  su `main()` para recibir paquete, ficha de origen y ficha de destino.
- Prompts: `armar-prompt.py` gana `--ficha` y una función que devuelve **solo
  el cuerpo** del prompt (sin el encabezado de metadata ni el historial). Un
  mapa `prompts.json` en el paquete dice qué archivo va a qué nodo de qué
  workflow (Cerebro, Asesor, Renegociación y el agente de reintento si lo usa).
- **Cualquier faltante es error antes de escribir nada:** marcador sin valor en
  la ficha, valor de otra clínica que quedó en el paquete, `{{` en un prompt
  armado, credencial que no está en la plantilla. Las excepciones (nombres de
  recursos tipo "Agente rosario") son las de `check_datos.py`, y nada más.

**Por qué:** ya está hecho y probado; pasar los valores a la base sería más
prolijo pero toca decenas de nodos justo antes de la salida. Lo que no puede
pasar es que un aviso se pierda y una clínica quede con un dato de otra
(hallazgo 3): eso es una fuga.

### 4. Workflows por la API; cada estado tiene su receta

| Estado en la clínica | Qué hace el script |
|---|---|
| Existe y está publicado | `PUT` y `activate`. Relee y comprueba que lo publicado sea lo esperado |
| Existe y está apagado a propósito | Solo `PUT` (queda en borrador). No lo prende, salvo que `versiones/<v>.md` lo diga |
| No existe (workflow nuevo) | No lo crea. Lo lista como paso a mano (CLI) y frena en el chequeo previo |
| Retirado en esta versión | Lo apaga y lo archiva, después de comprobar que ningún otro workflow lo llama. Nunca borra workflows que no estén en la lista de retiros |
| Cambia la ruta de un webhook | Lo marca como paso a mano (hay que cambiar la URL en Chatwoot) y frena |

**Orden** (hallazgo 15): primero el workflow de errores (`errorWorkflow`),
después los sub-workflows de abajo hacia arriba, los agentes, el Cerebro y al
final las **entradas** (webhook de recepción y crons). El orden lo calcula el
script con las referencias; si encuentra un ciclo, frena.

**Por qué:** la API se usa desde la notebook, sin entrar a cada contenedor.
Respetar el estado de cada clínica evita prender, por ejemplo, los crons de
stock de una clínica que todavía no cargó su inventario.

### 5. Cambios de base: migraciones numeradas, con regla de compatibilidad

- Cada cambio de base es `migraciones/NNNN-<que-hace>.sql`, en orden, marcado
  en la primera línea como `-- tipo: agrega` o `-- tipo: saca`.
- Cada proyecto de Supabase tiene `esquema_migraciones` con las que ya corrió
  y el **hash** del archivo. Si un archivo cambió después de aplicado, el
  script frena.
- Cada migración corre en su transacción. Si falla, esa clínica queda en la
  anterior (atómico por migración, no por versión: hallazgo 8) y el script
  frena antes de tocar otra.
- **Regla de compatibilidad:** una migración `agrega` nunca rompe los
  workflows de la versión anterior. Una `saca` (borrar o renombrar) solo corre
  cuando **todas** las clínicas tienen publicada una versión que ya no usa lo
  que se saca; el script lo comprueba con `sistema_versiones`. Ejemplo para
  renombrar `nota` a `observacion`:
  - versión 1: agrega `observacion` y un trigger que copia cada escritura de
    `nota` a `observacion` (las escrituras nuevas quedan iguales), más la
    copia de los datos viejos y una consulta que verifica que no quede
    ninguna diferencia;
  - versión 2: los workflows usan `observacion`;
  - versión 3, cuando todas tienen la 2: saca `nota` y el trigger.
- **Límite de vuelta atrás:** no se puede volver a una versión anterior a la
  última migración `saca`. El script lo dice antes de empezar.
- `config/esquema-base.sql` es siempre igual a "base vacía + todas las
  migraciones". Al final inserta en `esquema_migraciones` **todas** las que ya
  incluye, con su hash; la clínica nueva arranca al día.

**Por qué:** la compatibilidad permite volver atrás solo los workflows, sin
deshacer datos. El trigger de copia evita que, en la transición, una escritura
nueva se pierda (hallazgo 6). Frenar en la primera falla evita clínicas en
esquemas distintos sin saberlo.

### 6. Orden de una publicación, con canario (respuesta de Dueño a P2)

1. **Clínica de ensayo** (instancia con datos ficticios y el número de prueba
   del integrador, apagada entre versiones): la versión **entera** (migraciones,
   pasos a mano, workflows y prompts) y `pruebas/casos.md` completo, con los
   críticos 2-3 veces.
2. **Clínica actual**: la versión entera, un mensaje de prueba con
   `probar.py --clinica` y **24 h** mirando sus ejecuciones con error y sus
   charlas.
3. **El resto**, de a una, con el mismo mensaje de prueba.

El script **hace cumplir el orden** (hallazgo 18): no publica en el paso 2 sin
`ok` de la misma versión en la de ensayo, ni en el paso 3 sin `ok` de la
actual con 24 h cumplidas y los pasos a mano marcados. La única excepción es
`--urgencia "<motivo>"`, que acorta la espera (nunca saltea la de ensayo) y
queda registrada con el OK de Dueño.

**Ventana** (hallazgo 20): se publica de noche en la zona de la clínica (de 23
a 6, configurable por clínica en `instancias.local.json`), y antes de empezar
el script comprueba que no haya ejecuciones en curso ni mensajes en el buffer
de Redis. Fuera de la ventana pide `--ahora`.

**Compatibilidad entre workflows** durante los segundos de la publicación: un
sub-workflow no cambia sus entradas de forma que rompa a quien lo llama en la
versión anterior. Si hace falta, se hace en dos versiones, igual que la base.

**Por qué:** el canario tiene que recibir **todo** antes que nadie; si las
migraciones iban a todas primero, un error de base llegaba a todas (hallazgo
7). La clínica de ensayo prueba el paquete y el reemplazo de valores sin
pacientes reales; la actual, el uso real con la clínica que mejor vigilamos.
Esto reemplaza el "canario 24 h" de `pase-a-produccion.md` decisión 1, que
se actualiza al cerrar.

### 7. Cortes a mitad y publicaciones a la vez

- Antes de escribir nada, el script revisa **toda** la clínica: workflows que
  faltan, credenciales, borradores pendientes, versión de n8n, ventana. Si
  algo falla, no toca nada.
- Un candado por clínica (fila `en_curso` en `sistema_versiones`): si ya hay
  una publicación abierta, no arranca otra.
- Cada operación (migración, `PUT`, `activate`, retiro) queda en
  `sistema_versiones_pasos`. Si se corta, `publicar` se puede volver a correr:
  relee el estado real y retoma desde lo que falta. No repite a ciegas.
- Justo antes de cada `PUT`, vuelve a mirar el `updatedAt`; si cambió desde el
  chequeo, frena (alguien tocó la clínica).
- Errores 429 o tiempos agotados: espera, **relee** el estado y recién ahí
  decide si repetir.
- Respaldo de cada workflow antes de tocarlo (lo publicado, el borrador y si
  estaba prendido) en `respaldos-n8n/<clinica>/<version>-<AAAAMMDD-HHMMSS>/`;
  nunca pisa un respaldo existente.
- `sistema_versiones` pasa a `ok` solo después de releer lo publicado y de
  correr las pruebas del paso que toca.

**Por qué:** con varias clínicas y pasos en red, cortarse a mitad va a pasar.
Lo importante es saber exactamente dónde quedó y poder seguir sin romper
(hallazgos 8, 11, 17).

### 8. Registro de versión y control diario

`controlar_clinicas.py` (solo lectura) muestra para cada clínica, por
separado (hallazgo 19):
- **versión objetivo** (la última aprobada para todas), **última versión
  `ok`** y **último intento** (si quedó `en_curso` o `fallo`);
- si está **atrasada** respecto de la objetivo;
- migraciones que faltan, contra el paquete de su versión `ok`;
- workflows que **difieren** de esa versión (alguien tocó producción a mano) y
  borradores pendientes;
- versión de n8n contra la del paquete.

Con `--telegram` avisa si algo no cierra. Corre una vez por día: primero a
mano; cuando DEV exista, como cron del n8n de DEV.

**Por qué:** cubre la señal "aparece una copia desfasada" de la decisión 1 y
hace cumplir "ningún cambio solo en producción".

### 9. Lo que no automatiza el script (paso a mano de la versión)

- **Credencial nueva** (ejemplo real: la `Crypto` de la firma del webhook): se
  suma a `config/credenciales-plantilla.json` y se importa **solo esa** en cada
  clínica (paso 2.5 del manual), sin reimportar las otras.
- **Versión de n8n**: todas iguales a la del paquete; el script frena si no.
- **Variables del contenedor** (Easypanel) y **plantillas de Meta**.
- **Workflows nuevos** (CLI) y **rutas de webhook** que cambian.

Cada paso a mano tiene su casilla por clínica en `versiones/<v>.md`; el
script no avanza a la clínica siguiente si la de la anterior no está marcada.

**Por qué:** son cambios raros y con claves; automatizarlos ahora es mucho
código para pocas veces al año.

### 10. Urgencias

Igual que dice el manual: **nunca se edita un n8n de producción directo.** Una
urgencia nace en DEV, pasa por la clínica de ensayo y usa `--urgencia` para
acortar la espera en la actual (decisión 6).

**Por qué:** un arreglo hecho solo en producción es justo lo que la próxima
publicación pisa sin aviso (decisión 2).

### 11. Permisos de quién corre qué

- `armar` y `controlar`: solo lectura de DEV y de las clínicas.
- `migrar`: conexión del dueño de cada base (la única que puede cambiar el
  esquema); sigue pidiendo el OK de Dueño como hoy (memoria "migraciones con
  permiso").
- `publicar`: escribe en n8n y en las tablas de versión, **nunca** en otras
  tablas.
- `n8n_app` (el usuario de los workflows) solo **lee** las tablas de versión.
  Hoy tiene `BYPASSRLS` y permisos generales de escritura, así que hay que
  quitárselos explícitamente en esas tablas (hallazgo 9).

### 12. Dónde queda escrito al terminar

Al cerrar (etapa 7):
- el procedimiento pasa a `estrategia-entornos-dev-prod.md` §5 (reemplaza
  "Cuándo cambiar de método");
- `manual-instalacion.md` "Mantenimiento" apunta ahí y la pieza 0.5 queda ✅
  (y pasa a "antes de la clínica 2");
- `pase-a-produccion.md` decisión 1: canario = ensayo + actual 24 h;
- `AGENTS.md`, "Mapa de carpetas": `migraciones/`, `versiones/` y
  `paquetes/` (fuera de git);
- este plan se archiva.

**Por qué:** ya existe el documento del tema; no se crea otro con una copia.

### 13. DEV antes de la salida; los scripts, después y solo en DEV

**Decisión (Dueño, 25/10):** la clínica actual no sale sin DEV y la clínica
de ensayo andando. Si hace falta, la salida se corre unos días. Mientras no
estén los scripts, un cambio viaja **a mano**, con el mismo orden de la
decisión 6:
1. se construye y se prueba en DEV (ciclo de trabajo, como hoy);
2. se exporta el workflow publicado de DEV y se importa en la de ensayo
   conservando el ID (`exportar_workflows.py --destino <ficha de ensayo>` y
   el paso 2.6 del manual); se corre `pruebas/casos.md`;
3. lo mismo en la clínica actual, de noche, con respaldo antes
   (`respaldar_n8n.py`), y una fila a mano en `sistema_versiones`;
4. 24 h mirando sus ejecuciones y charlas.

Los scripts de la tanda B se construyen y se prueban **solo** contra DEV y la
de ensayo. La primera vez que corren contra la clínica actual es con `plan`
(solo mirar), y tiene que dar "nada que hacer" antes de que se les permita
escribir.

**Por qué:** lo que protege a la clínica real es que ningún cambio le llegue
sin pasar por DEV y la de ensayo; eso ya lo pedía la decisión 7 de
`pase-a-produccion.md` ("nada se prueba en PROD") y se había postergado. Los
scripts ahorran trabajo con varias clínicas, pero con una sola no suman
seguridad: construirlos antes de la salida solo la atrasaría. Que la primera
corrida contra la clínica sea "solo mirar" evita que el primer uso del script
sea también su primera prueba sobre pacientes reales.

## Respuestas de Dueño

- **P1 (25/10): scripts antes de la 2ª clínica.** Las tablas de versión, ya
  (tanda A), porque la base de la clínica actual se crea con
  `esquema-base.sql`.
- **P2 (25/10): canario = clínica de ensayo + clínica actual** (decisión 6).
- **(25/10) DEV y ensayo antes de la salida; scripts después, solo en DEV**
  (decisión 13). Dueño acepta correr la salida unos días si hace falta. OK
  al plan el mismo día.

## Encargo para el constructor

Con marcadores. Nada real en el repo.

### Tanda A (ya)

#### Cambio 1 — `config/esquema-base.sql`: tablas de versión

- `esquema_migraciones (numero int primary key, nombre text not null,
  hash text not null, aplicada_en timestamptz not null default now())`.
- `sistema_versiones (id bigint generated always as identity primary key,
  version text not null, paso text not null check (paso in
  ('ensayo','actual','resto','urgencia')), empezo timestamptz not null
  default now(), termino timestamptz, resultado text not null default
  'en_curso' check (resultado in ('ok','fallo','en_curso')), motivo text,
  detalle text)`. Índice único parcial: una sola fila `en_curso` por base
  (`create unique index ... on sistema_versiones ((true)) where resultado =
  'en_curso'`), que es el candado de la decisión 7.
- `sistema_versiones_pasos (id bigint generated always as identity primary
  key, version_id bigint not null references sistema_versiones(id),
  operacion text not null, objeto text not null, resultado text not null,
  en timestamptz not null default now(), detalle text)`.
- RLS activo en las tres. `revoke all` para `anon`, `authenticated`,
  `PUBLIC` **y `n8n_app`**; después `grant select` a `n8n_app`. Revisar los
  `alter default privileges` del archivo: que no le devuelvan escritura a
  `n8n_app` sobre estas tablas.
- Al final: insertar en `esquema_migraciones` cada migración que el archivo ya
  incluye, con su hash (hoy: `0001`), y una fila `ok` en `sistema_versiones`
  con `version = 'inicial'`, `paso = 'actual'`.
- Verificación al final del archivo: permisos efectivos de `n8n_app` sobre las
  tres tablas (`has_table_privilege`): `select` sí, `insert/update/delete` no.

#### Cambio 2 — carpeta `migraciones/` + `0001`

- `migraciones/README.md`: decisión 5 en pocas líneas, formato del nombre y
  de la primera línea (`-- tipo: agrega|saca`), y que el hash es SHA-256 del
  archivo con fin de línea LF (memoria "CRLF al reescribir").
- `migraciones/0001-tablas-de-version.sql` (`-- tipo: agrega`): crea las tres
  tablas del cambio 1 con `if not exists`, los mismos permisos, y se registra
  a sí misma en `esquema_migraciones` más la fila `inicial` (para el proyecto
  actual, que no nace de `esquema-base.sql`). Idempotente: correrla dos veces
  no cambia nada.
- Se aplica en el proyecto actual **con OK de Dueño**.

#### Qué no tocar (tanda A)

Ninguna otra tabla, ningún workflow, ningún script.

#### Cuándo terminó (tanda A)

`esquema-base.sql` y `0001` escritos; `0001` aplicada en el proyecto actual;
la verificación de permisos da lo esperado.

#### Resultado de la construcción (tanda A, 25/10)

Codex escribió `config/esquema-base.sql` (+96 líneas), `migraciones/README.md`
y `migraciones/0001-tablas-de-version.sql`, con LF. SHA-256 de `0001`:
`f29af8796945b4572b12e60b8bf185f3ecf5587b8aed5a617fcecc6fa4509050`.
Nada aplicado en ninguna base.

**Decisiones fuera del encargo (Codex):**
- El hash de `0001` se pasa con el parámetro de sesión
  `migraciones.hash_0001` en la misma conexión, porque el archivo no puede
  contener su propio hash (explicado en el README).
- También revoca permisos sobre las dos secuencias nuevas y aborta si los
  permisos efectivos no son los esperados.

**Hueco del encargo que vio Claude:** el repo no tiene `.gitattributes` y
`core.autocrlf` está en `true`. En otra copia del repo (re-clonada en
Windows) el `.sql` saldría con CRLF y el hash ya no coincidiría con el de
`esquema_migraciones`. Arreglo: `.gitattributes` con `*.sql text eol=lf`
antes del primer commit de `migraciones/`. ✅ Hecho (25/10).

**Validación (Sonnet, vuelta 1): coincide.** Observaciones, todas menores:
`service_role` conserva sus permisos (es lo esperado en Supabase: n8n usa
`n8n_app`); el comentario de verificación de `esquema-base.sql` decía 22
tablas (corregido a 25 por Claude); `0001` aborta si no recibe el hash en la
misma conexión (seguro, está en el README).

**Prueba (25/10, inicio 14:46 UTC), con OK de Dueño:** `0001` aplicada en el
proyecto actual con `apply_migration` (el `set migraciones.hash_0001` y el
archivo entero en la misma tanda).
- **A1 ✅** `esquema_migraciones` con `1`, `0001-tablas-de-version.sql` y el
  hash `f29af879…9050`; `sistema_versiones` con la fila 1
  `inicial`/`actual`/`ok`. La segunda corrida (por `execute_sql`) no cambió
  nada: siguen 1 y 1 filas y la misma hora de aplicada.
- **A2 ✅** `n8n_app`: `select` sí, `insert/update/delete` no, en las tres.
  `anon` y `authenticated` sin `select`. RLS prendido en las tres.
- **A3 ✅** Dos filas `en_curso` dentro de un bloque que después se revierte:
  la segunda dio `unique_violation`. No quedó ninguna fila de prueba.
- **No romper ✅** Ningún workflow usa estas tablas.
- **Falta:** A4 (`esquema-base.sql` en un proyecto vacío, con el armado de
  DEV o la clínica de ensayo) y A5 (método a mano de la decisión 13).

### Tanda B (antes de la 2ª clínica; requiere DEV y la clínica de ensayo)

#### Cambio 3 — `config/instancias.local.json` (fuera de git) y su ejemplo

`config/instancias.example.json` en git, con marcadores:
```json
{
  "dev": {"n8n_url": "<N8N_DEV_URL>", "n8n_api_key": "<...>",
          "ficha": "config/datos-clinica.local.md"},
  "clinicas": [
    {"nombre": "<clinica>", "paso": "ensayo|actual|resto",
     "ficha": "config/<clinica>.local.md", "idioma": "es",
     "n8n_url": "<...>", "n8n_api_key": "<...>",
     "db_dueno": "postgresql://postgres.<ref>:<clave>@<pooler>:5432/postgres",
     "redis_db": 0, "chatwoot_bandeja": "<id>",
     "ventana": {"desde": "23:00", "hasta": "06:00"}}
  ]
}
```
Sumar `config/instancias.local.json` y `paquetes/` al `.gitignore`; que
`check_datos.py` los rechace si alguien los agrega.

#### Cambio 4 — separar funciones de los scripts existentes

- `exportar_workflows.py`: sacar de `main()` dos funciones,
  `exportar(origen_url, origen_key, ids) -> dict` y
  `reemplazar(paquete, ficha_origen, ficha_destino) -> (paquete, faltantes)`.
  El uso por consola queda **igual** (mismo paquete que hoy).
- `armar-prompt.py`: `--ficha <ruta>` (por defecto, la de hoy) y una función
  `cuerpo(prompt_md, ficha) -> (texto, faltantes)` que devuelve solo el texto
  del prompt. Mismo resultado que hoy sin `--ficha`.
- `probar.py`: `--clinica <nombre>` que toma URL y bandeja de
  `instancias.local.json`. Sin el parámetro, igual que hoy.

#### Cambio 5 — `scripts/publicar_version.py`

Subcomandos:
- `armar <version>`: congela el paquete (decisión 1) desde DEV y escribe el
  `manifiesto.json`, `prompts.json` (archivo → workflow → nodo) y el
  borrador de `versiones/<version>.md` con lo que cambió respecto de la
  versión anterior (workflows nuevos, retirados, migraciones nuevas).
- `plan <version> --clinica <n>`: no toca nada. Hace el chequeo previo
  completo (decisión 7) y lista migraciones, workflows a mandar, retiros,
  pasos a mano y bloqueos.
- `migrar <version> --clinica <n>`: decisión 5.
- `publicar <version> --clinica <n> [--ahora] [--urgencia "<motivo>"]`:
  decisiones 2, 4, 6 y 7.
- `volver <version> --clinica <n>`: `publicar` de una versión anterior;
  frena si cruza una migración `saca`.

Reglas:
- Todo sale del paquete (decisión 1); solo la ficha se lee en vivo.
- Faltantes de reemplazo = error antes de escribir (decisión 3).
- Campos enviados y comparados: los de la decisión 2, nada más.
- Recetas por estado y orden: tabla y orden de la decisión 4.
- Candado, pasos registrados, reintento con relectura, respaldos por clínica:
  decisión 7.
- Orden ensayo → actual → resto, con la espera de 24 h: decisión 6.
- Se niega con `idioma` distinto de `es` (Alcance).
- Escribe solo en n8n y en las tres tablas de versión; `migrar` además corre
  los archivos de `migraciones/` (decisión 11).

#### Cambio 6 — `scripts/controlar_clinicas.py`

Decisión 8. Solo lectura. `--telegram` usa `avisar_telegram.py`.

#### Cambio 7 — `versiones/PLANTILLA.md`

Nombre, fecha, hash del manifiesto, qué cambió (en palabras), migraciones
(con tipo), workflows nuevos, retirados, cambios de prender/apagar, rutas de
webhook, credenciales nuevas, otros pasos a mano, y una casilla por clínica
para cada paso (pasos a mano, migrar, publicar, prueba, 24 h).

#### Cambio 8 — migraciones de prueba

Dos migraciones solo para la verificación (`9998-prueba-ok.sql`,
`9999-prueba-falla.sql`), en `tests/migraciones/`, no en la carpeta real.

#### Qué no tocar (tanda B)

Ningún workflow de n8n. Ninguna tabla salvo las tres de versión. El uso actual
por consola de `exportar_workflows.py`, `armar-prompt.py` y `probar.py`.

#### Cuándo terminó (tanda B)

Los cambios 3-8 están, V1-V14 pasan en el simulacro y las Decisiones fuera
del encargo están listadas.

## Próximos pasos

1. ✅ (25/10) Revisión del plan por Codex: 23 hallazgos, incorporados
   (`actualizar-clinicas-proceso.md`, `## Revisión de Codex`).
2. ✅ (25/10) Dueño contestó P1 y P2, decidió la 13 y dio el OK.
3. ✅ (25/10) Plan escrito y con OK de Dueño: `armar-dev-y-ensayo.md`
   (seguir por su `## Próximos pasos`). **⏸ En pausa (Dueño, 25/10) hasta
   poco antes de la salida**: el servidor nuevo se compra recién ahí. Frena
   A4 (paso 4) y el paso 5. Era: **plan propio para armar DEV y la clínica de ensayo**, en una
   conversación nueva, desde `manual-instalacion.md` 1.13 y parte 2 y
   `estrategia-entornos-dev-prod.md` §3 (que hay que poner al día: hoy
   describe el clon en el VPS viejo con la base compartida). Requisito de la
   salida.
4. ✅ (25/10) Tanda A: construida por Codex, validada (Sonnet: coincide),
   `0001` aplicada con OK y A1-A3 en verde (`#### Resultado de la
   construcción (tanda A, 25/10)`). Falta A4, cuando exista un proyecto vacío
   (DEV o la de ensayo): correr ahí `esquema-base.sql` y compararlo con la
   base actual.
5. Probar una vez el método a mano de la decisión 13 (DEV → ensayo → actual)
   con un cambio chico, antes de la salida.
6. Tanda B: después de la salida, antes de la 2ª clínica, solo en DEV y
   ensayo.
7. Al cerrar: decisión 12.

## Verificación

**Tanda A:**
- **A1.** `0001` en el proyecto actual: crea las tres tablas, registra `0001`
  y la fila `inicial`. Correrla de nuevo no cambia nada.
- **A2.** `n8n_app` lee las tres tablas y no puede insertar, cambiar ni borrar.
- **A3.** Dos filas `en_curso` a la vez: la segunda falla (candado).
- **A5 (método a mano, decisión 13).** Un cambio chico hecho en DEV llega a
  la de ensayo y a la actual con el mismo ID, `casos.md` en verde en la de
  ensayo, respaldo hecho antes y fila en `sistema_versiones`.
- **A4 (en el simulacro).** `esquema-base.sql` en un proyecto vacío y `0001`
  sobre la base actual dejan las mismas tablas, permisos y filas de versión.
- No romper: ningún workflow cambia de comportamiento (las tablas son nuevas y
  nadie las usa todavía).

**Tanda B** (en DEV + clínica de ensayo + una segunda instancia ficticia;
nunca origen y destino iguales):
- **V1.** `plan` sin cambios en DEV: "nada que hacer". `publicar` dos veces
  seguidas: la segunda no manda nada.
- **V2.** Un nodo cambiado a mano en un workflow real de la clínica de ensayo:
  `controlar_clinicas.py` lo marca; `publicar` lo pisa con lo del paquete.
- **V3.** Ficha de destino con un marcador vacío: `plan` y `publicar` frenan
  sin escribir nada.
- **V4.** `migrar` con `9999-prueba-falla`: esa clínica queda en la anterior,
  no se registra y no se toca ninguna otra. `migrar` dos veces: la segunda no
  hace nada. Un archivo ya aplicado y después modificado: frena por el hash.
- **V5.** Versión con un cambio de workflow, un cambio de prompt, una
  migración y un workflow retirado llega completa a la de ensayo;
  `controlar_clinicas.py` da todo en orden.
- **V6.** `volver` a la versión anterior: workflows como antes, la base
  intacta, el retirado vuelve. Intentar volver a través de una migración `saca`:
  frena.
- **V7.** Corte a mitad (matar el script entre dos `PUT` y después de un
  `activate`): volver a correr `publicar` termina sin repetir nada y sin dejar
  borradores sueltos.
- **V8.** Un cron apagado en la clínica sigue apagado después de publicar;
  uno prendido sigue prendido. `staticData` de un cron no cambia.
- **V9.** Saltear una versión: una clínica en la N-2 queda igual que una que
  pasó por la N-1.
- **V10.** El script no publica en la actual sin `ok` en la de ensayo, ni en
  el resto sin 24 h en la actual; `--urgencia` queda registrada con motivo.
- **V11.** Respaldos de dos clínicas en el mismo minuto: dos carpetas, nada
  pisado; un respaldo se puede restaurar.
- **V12.** Aislamiento: después de publicar en la instancia ficticia 2, ningún
  workflow de esa instancia contiene un valor de la ficha de la de ensayo
  (búsqueda de cada valor).
- **V13 (con crédito).** `pruebas/casos.md` completo en la de ensayo después
  de publicar, críticos (sacar, cancelar, reagendar) 2-3 veces, con la
  limpieza. Además: derivación a dentista, renegociación, un recordatorio y un
  mensaje de stock; turno en el calendario correcto y en la base.
- **V14.** Datos de la clínica intactos después de publicar: precios,
  horarios, `recordatorios_config`, memoria del chat y renegociaciones
  pendientes, iguales antes y después.
- No romper: `exportar_workflows.py`, `armar-prompt.py` y `probar.py` sin los
  parámetros nuevos dan el mismo resultado que hoy.
