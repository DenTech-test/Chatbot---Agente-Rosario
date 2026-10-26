> **Tamaño:** L (3 workflows) · **Construye:** Codex · **Etapa actual:** 7. Cerrar y aprender: **publicados los tres (26/10, OK de Dueño; validación independiente de Claude Opus antes de publicar: coincide)**; falta el pase de documentación (Codex), la línea del Asesor v31 y archivar
> - [x] 1 Planificar (orden de Dueño 26/10; Codex revisó el plan: 12 hallazgos, ver "Revisión del plan")
> - [x] 2 Construir (Codex, 26/10 23:14-23:28 UTC; respaldos `*-2026-10-26-2013.json`) · [x] 3 Validar (vuelta 1: "Coincide", Sonnet) · [x] 4 Probar (inicio 23:29:47 UTC) · [x] 5 Monitorear (0 ejecuciones en error)
> - [x] 6 Corregir (sin rondas; un ajuste mío: `.first()` en el Telegram de A4) · [ ] 7 Cerrar y aprender
> **Publicados (26/10):** `Agregar insumo` (versión `374b6f7a…`), `Bloquear horario` (`343ede31…`), `Agendar turno (dentista)` (`1b52287d…`). updatedAt al publicar: 23:27:53, 23:29:28 y 23:27:52 UTC.
> **Detalles menores vistos al validar (sin cambios):** el "N de M tramos" del Telegram cuenta items devueltos por `Detectar`, no tramos; `stock_inicial` sigue tipado `number` en el trigger de `Agregar insumo` (hoy el agente manda número).
> **Workflows del encargo:** `Bloquear horario` (`pysarHA4RAN2DVit`, updatedAt al planificar: 2026-10-25T23:57:04.655Z) ·
> `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, 2026-10-25T23:57:22.590Z) ·
> `Agregar insumo` (`8vA87uY3ucUcZoJ7`, 2026-10-02T20:59:44.271Z)

# Lote de Codex: hallazgos 45, 52, 53 y documentación desfasada

Orden de Dueño del 26/10 (handoff, punto 3). Detalle de cada tema:
`today's plan/hallazgos-documentacion.md`, temas 45, 52 y 53.

## Contexto

Se leyeron los tres workflows reales (26/10) antes de planificar. Dos cosas
cambian lo que decía el hallazgo:

- **Tema 52 ya está casi resuelto.** La cadena de seis nodos que describe
  (`Buscar contacto…` → `Guardar aviso en historial`) ya no existe en
  `Agendar turno (dentista)`: desde el tema 47 llama al sub-workflow
  `Avisar al paciente` (`JZEfWBgoX5MWKhxJ`), que **no guarda en el historial si
  el envío falla** y avisa por Telegram. Lo que falta es que
  `Responder éxito` siga diciendo "Turno agendado con éxito." sin decir que al
  paciente no se le avisó.
- **Cancelar y Reagendar (dentista) ya llaman a `Avisar al paciente`** (lo
  comprobó Codex en la revisión; se actualizaron el 25/10, igual que
  Agendar). Sus notas 10-14 y 18-22 siguen describiendo la cadena vieja: es
  documentación desfasada, no un tema pendiente de construcción.

## Decisiones (con el porqué)

1. **Tema 45: aviso por Telegram + mensaje claro al dentista, sin tocar el
   prompt del Asesor.** Si `Detectar turnos afectados` falla, el bloqueo ya está
   guardado: no hay que deshacerlo, hay que decirlo. El texto con la instrucción
   viaja en la respuesta de la herramienta (mismo recurso que
   `tratamiento_no_encontrado`). Por qué no el prompt ahora: el Asesor v31 está
   en borrador esperando la prueba general; tocarlo ahora mezcla dos cambios.
   **Costo conocido (revisión de Codex, hallazgo 1):** el paso 6 del pipeline 3
   del prompt manda decir "los pacientes afectados ya están siendo contactados"
   y choca con el mensaje nuevo. Solo ocurre en la rama de falla (hoy rara), y
   la línea que lo resuelve está escrita abajo en "Cierre" para sumarla a v31
   **antes de publicarlo**. Hasta entonces el arreglo es parcial.
   **Parciales:** el `Call` corre una vez por tramo y `Detectar` avisa a los
   pacientes en un loop, así que una falla puede dejar tramos o pacientes ya
   avisados. Por eso los textos no afirman "nadie fue avisado": dicen que no se
   pudo confirmar. Tampoco prometen que el administrador recibió el Telegram
   (el nodo sigue ante fallas): dicen que necesita su revisión.
2. **Tema 45: la falla se atrapa en el `Call` y se resume en un solo item.** El
   `Call` pasa a `onError: continueRegularOutput` (ya tiene `alwaysOutputData`).
   Un Code resume todos los items en uno (`fallo`, `fallidos`, `total`); un If
   decide sobre ese único item y manda a Telegram antes de responder (así un
   tramo fallido no repite el aviso por cada tramo; patrón 9). Todo en serie,
   con `Responder resultado del bloqueo` al final (patrón de ramas paralelas
   por posición, memoria `project_ramas_paralelas_por_posicion`).
3. **Tema 52: solo `Responder éxito`.** El sub-workflow ya hace el trabajo
   (no guarda el historial en falso, avisa por Telegram). Se agrega a la
   respuesta la verdad sobre el aviso.
4. **Tema 53: validar en la propia query, sin tipar el trigger.** Tipar
   `stock_minimo` como `number` en el trigger haría que "2 cajas" falle antes de
   entrar, sin respuesta (patrón del sub-workflow sin respuesta). Con la
   validación en SQL el agente siempre recibe un `resultado` con mensaje.
   Números con coma ("1,5") se aceptan.
5. **Documentación en un solo pase al final**, no ahora: las mismas notas se
   tocarían dos veces (desfasadas + cambios nuevos). Y de a un Codex por vez
   sobre n8n (memoria `project_codex_revisiones_de_a_una`).

## Encargo para el constructor

**No tocar:** credenciales, el prompt de cualquier agente, `Avisar al paciente`,
`Detectar turnos afectados`, el resto de los nodos de los tres workflows.
**Terminó cuando:** cada cambio está escrito en el borrador, el workflow
guardado se relee con `get_workflow_details` y coincide con este encargo, y la
lista de "Decisiones fuera del encargo" está entregada. Nada se publica ni se
ejecuta. (`validate_workflow` de `n8n-nativo` recibe código SDK, no un id: la
validación del guardado la hace Claude después con `n8n_validate_workflow`.)
El `chatId` y la credencial de Telegram se copian del nodo `Send a text message`
de `Agendar turno (dentista)` (credencial "Aviso de errores"); el valor real es
`<TELEGRAM_CHAT_ID>` y no se escribe en ningún archivo del repo.

### A. `Bloquear horario` (`pysarHA4RAN2DVit`) — tema 45

**Cambio A1 — modificar `Call 'Detectar turnos afectados'`.** Solo el setting
`onError` = `continueRegularOutput`. `alwaysOutputData` queda en true; los
parámetros no cambian.

**Cambio A2 — agregar `Resumir detección`** (`n8n-nodes-base.code`, v2, modo
`runOnceForAllItems`), a la derecha del `Call`, sin pisar nodos. Código completo:

```js
const items = $input.all().map(i => i.json);
const fallidos = items.filter(j => j.error !== undefined).length;
return [{ json: { fallo: fallidos > 0, fallidos, total: items.length } }];
```

**Cambio A3 — agregar `If: ¿Falló la detección?`** (`n8n-nodes-base.if`, v2.3),
a la derecha de `Resumir detección`.

| Parámetro | Valor |
|---|---|
| Condición (boolean, `true`) | `={{ $json.fallo === true }}` |
| `typeValidation` | `strict`, `caseSensitive` true, `version` 3 |

**Cambio A4 — agregar `Avisar falla de detección por Telegram`**
(`n8n-nodes-base.telegram`, v1.2, operación `sendMessage`).

| Parámetro | Valor |
|---|---|
| `chatId` | el mismo de `Send a text message` de `Agendar turno (dentista)` |
| `text` | `=Se guardó el bloqueo {{ $('Insertar bloqueo').item.json.id }} del dentista {{ $('Insertar bloqueo').item.json.dentista_id }} ({{ $('Insertar bloqueo').item.json.fecha }} de {{ $('Insertar bloqueo').item.json.hora_inicio }} a {{ $('Insertar bloqueo').item.json.hora_fin }}), pero falló la búsqueda de turnos afectados en {{ $json.fallidos }} de {{ $json.total }} tramos. Puede que haya pacientes sin avisar: revisar a mano.` |
| Credencial | `Aviso de errores` (la misma) |
Settings: `onError`: `continueRegularOutput`.

**Cambio A5 — modificar `Responder resultado del bloqueo`** (Code, v2). Código completo:

```js
const tramos = $('Calcular tramos sin cubrir').all().map(item => item.json);
const bloqueoParcial = tramos.some(t => t.hubo_bloqueo_previo === true);
const resumen = $('Resumir detección').first().json;

const respuesta = {
  bloqueo_nuevo: true,
  bloqueo_parcial: bloqueoParcial,
  tramos_bloqueados: tramos.map(t => ({
    fecha: t.fecha,
    hora_inicio: t.hora_inicio,
    hora_fin: t.hora_fin,
  })),
};

if (resumen.fallo) {
  respuesta.aviso_pacientes_fallo = true;
  respuesta.mensaje_para_el_dentista = 'El bloqueo quedó guardado, pero falló la búsqueda de los pacientes con turno en esa franja y no puedo confirmar que todos hayan sido avisados. Esto necesita revisión del administrador. Decile al dentista que el bloqueo está hecho y que no lo repita; no le digas que los pacientes ya están siendo contactados.';
}

return [{ json: respuesta }];
```

**Conexiones (una por línea):**
- **sacar**: de `Call 'Detectar turnos afectados'` salida 0 → `Responder resultado del bloqueo`
- de `Call 'Detectar turnos afectados'` salida 0 → `Resumir detección` entrada 0
- de `Resumir detección` salida 0 → `If: ¿Falló la detección?` entrada 0
- de `If: ¿Falló la detección?` salida 0 (true) → `Avisar falla de detección por Telegram` entrada 0
- de `If: ¿Falló la detección?` salida 1 (false) → `Responder resultado del bloqueo` entrada 0
- de `Avisar falla de detección por Telegram` salida 0 → `Responder resultado del bloqueo` entrada 0

### B. `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`) — tema 52

**Cambio B1 — modificar `Responder éxito`** (Set, v3.4). Solo el campo `mensaje`
(`disponible` queda en `true`):

```
={{ ($json.enviado === false || $json.error !== undefined) ? 'Turno agendado con éxito, pero no se pudo avisar al paciente. Decile al dentista que el turno quedó agendado y que avise él al paciente.' : 'Turno agendado con éxito.' }}
```

Sin cambios de conexiones. (`$json` es la salida de `Call 'Avisar al paciente'`:
`enviado` true/false, o `error` si el `Call` falló y siguió por
`continueRegularOutput`.)

### C. `Agregar insumo` (`8vA87uY3ucUcZoJ7`) — tema 53

**Cambio C1 — modificar `Agregar insumo a la base`** (Postgres, v2.7). Dos
parámetros:

`options.queryReplacement` pasa a:
`={{ [$json.dentista_id, $json.nombre, $json.unidad, $json.stock_inicial ?? '', $json.stock_minimo ?? ''] }}`

`query` completa:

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
p AS (
  SELECT NULLIF(trim($4::text), '') AS ini_txt, NULLIF(trim($5::text), '') AS min_txt
),
v AS (
  SELECT
    (ini_txt ~ '^[0-9]+([.,][0-9]+)?$') AS ini_ok,
    (min_txt IS NULL OR min_txt ~ '^[0-9]+([.,][0-9]+)?$') AS min_ok,
    CASE WHEN ini_txt ~ '^[0-9]+([.,][0-9]+)?$' THEN replace(ini_txt, ',', '.')::numeric END AS ini,
    CASE WHEN min_txt ~ '^[0-9]+([.,][0-9]+)?$' THEN replace(min_txt, ',', '.')::numeric END AS minimo
  FROM p
),
ins AS (
  INSERT INTO insumos (consultorio_id, nombre, unidad_consumo, unidad_compra,
                       consumo_por_compra, stock_actual, stock_minimo)
  SELECT d.consultorio_id, trim($2), trim($3), trim($3), 1, v.ini, v.minimo
  FROM d, v
  WHERE NOT EXISTS (SELECT 1 FROM existe) AND COALESCE(v.ini_ok, false) AND v.min_ok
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
                    WHEN NOT COALESCE((SELECT ini_ok FROM v), false) THEN 'stock_inicial_invalido'
                    WHEN NOT (SELECT min_ok FROM v) THEN 'stock_minimo_invalido'
                    ELSE 'error' END,
  'mensaje', COALESCE(
    (SELECT 'Insumo agregado: ' || nombre || ', ' || stock_actual::float8 || ' ' || unidad_consumo
            || COALESCE(', mínimo ' || stock_minimo::float8, '') || '.' FROM ins),
    (SELECT 'Ya existe un insumo cargado como ' || nombre || '.' FROM existe),
    CASE WHEN NOT EXISTS (SELECT 1 FROM d) THEN 'Tu usuario no tiene un consultorio asociado.'
         WHEN NOT COALESCE((SELECT ini_ok FROM v), false) THEN 'No se agregó nada: falta el stock inicial o no es un número. Preguntale cuántas unidades hay ahora (un número, por ejemplo 20; el 0 también vale).'
         WHEN NOT (SELECT min_ok FROM v) THEN 'No se agregó nada: el mínimo tiene que ser un número (por ejemplo 5), o dejarlo vacío. Preguntale qué mínimo quiere.' END,
    'No se pudo agregar el insumo.'),
  'consultorio_id', (SELECT consultorio_id FROM d),
  'insumo', (SELECT json_build_object('id', id::int, 'nombre', nombre,
             'stock_actual', stock_actual::float8, 'unidad', unidad_consumo,
             'stock_minimo', stock_minimo::float8) FROM ins),
  'movimientos', (SELECT count(*) FROM mov)::int
) AS resultado
```

Sin cambios de conexiones ni de settings. El trigger no cambia.
**Decisión sobre formatos:** se aceptan `5`, `5.5` y `5,5`; ya no se aceptan
`+5`, `.5` ni `1e2` (nadie los escribe por WhatsApp y antes pasaban por
casualidad del `::numeric`). Un negativo es inválido, como antes el inicial.

## Verificación (casos de prueba)

**Sin OpenAI, ahora.** Los casos de abajo van por `ZZ Probar sub-workflow`
(`nnW5koHzNnL3h356`, `execute_workflow` `manual`, body `{workflowId, inputs}`):
los tres son sub-workflows y el borrador solo se prueba así. No gastan crédito.

**Con OpenAI, a la prueba general** (decisión de Dueño del 25/10: con crédito
se prueba solo lo que traba otra construcción): la regresión **entera** de
`pruebas/casos.md` que pide el ciclo en L, los críticos 2-3 veces (sacar,
cancelar, reagendar) y la cascada D de renegociación. Se suman a
`pruebas/casos.md`, `## Prueba general pendiente`. **Hoy no traban nada:** los
tres arreglos se publican recién después de los casos de abajo, y el flujo feliz
(casos 1, 8, 9, 11) los cubre sin conversación.

Preparación de Stock: `claude_pruebas` no escribe en `insumos`; Dueño corre el
SQL de limpieza (ver "Limpieza"). Nombres únicos: `ZZ prueba insumo 1`, `… 2`, etc.

| # | Workflow | Entrada | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| 1 | Agregar insumo | `ZZ prueba insumo 1`, `stock_inicial` 20, `stock_minimo` 5 | `ok`, mensaje con mínimo 5 | 1 insumo + 1 movimiento `ajuste` | no romper |
| 2 | Agregar insumo | `ZZ prueba insumo 2`, sin `stock_inicial` | `stock_inicial_invalido` + mensaje que pide el número | Nada | nuevo (53) |
| 3 | Agregar insumo | `ZZ prueba insumo 3`, `stock_inicial` 0, sin mínimo | `ok`, insumo con 0 | 1 insumo, 0 movimientos | nuevo |
| 4 | Agregar insumo | `ZZ prueba insumo 4`, `stock_inicial` 10, `stock_minimo` "2 cajas" | `stock_minimo_invalido` (no "error del sistema") | Nada | nuevo (53) |
| 5 | Agregar insumo | `ZZ prueba insumo 5`, `stock_inicial` 10, `stock_minimo` "1,5" | `ok`, mínimo 1,5 | 1 insumo + 1 movimiento `ajuste` (10) | nuevo |
| 6 | Agregar insumo | nombre de un insumo que ya existe, con `stock_inicial` válido | `ya_existe` | Nada | no romper |
| 7 | Agregar insumo | `dentista_id` sin consultorio | `sin_consultorio` | Nada | no romper |
| 7b | Agregar insumo | nombre que ya existe + `stock_inicial` vacío | `ya_existe` (no `stock_inicial_invalido`) | Nada | nuevo |
| 7c | Agregar insumo | `stock_inicial` −5; y otro con `stock_minimo` −1 | `stock_inicial_invalido` y `stock_minimo_invalido` | Nada | nuevo |
| 8 | Bloquear horario | bloqueo de una franja sin turnos | `bloqueo_nuevo: true`, sin `aviso_pacientes_fallo` | 1 fila en `bloqueos_agenda` + evento de Calendar | no romper |
| 8b | Bloquear horario | bloqueo de 2 días, con una franja del día 1 ya bloqueada | `bloqueo_parcial: true` y todos los `tramos_bloqueados` | Filas solo de los tramos nuevos | no romper |
| 8c | Bloquear horario | la misma franja otra vez | `ya_bloqueado` (rama sin cambios) | Nada nuevo | no romper |
| 9 | Bloquear horario | bloqueo con un turno afectado | igual que hoy; se abre la renegociación | `renegociaciones_activas` con 1 fila | no romper |
| 10 | Bloquear horario | provocar la falla de `Detectar` como el 12/10 (ver "Procedimiento del caso 10") | `aviso_pacientes_fallo: true` + `mensaje_para_el_dentista`; llega el Telegram con "N de M tramos" | Bloqueo creado; sin renegociación nueva | nuevo (45) |
| 11 | Agendar (dentista) | caso feliz | `Turno agendado con éxito.` | Turno + evento + aviso en historial | no romper |
| 11b | Agendar (dentista) | caso feliz con aviso `ok_sin_memoria` (si se puede provocar; si no, leerlo del código) | `Turno agendado con éxito.` (conserva el éxito) | Turno; aviso enviado | no romper |
| 12 | Agendar (dentista) | paciente sin conversación de Chatwoot | `Turno agendado con éxito, pero no se pudo avisar al paciente…`; Telegram del sub-workflow | Turno creado; sin fila en `mensajes_historial` | nuevo (52) |
| 12b | Agendar (dentista) | falla del envío (por ejemplo, teléfono de contacto inexistente en Chatwoot con conversación rota) o error del propio `Call` | mismo mensaje que el caso 12 | Turno creado; sin fila en `mensajes_historial` | nuevo (52) |

### Procedimiento del caso 10

Excepción deliberada a la regla "sembrar sin `id`": hace falta que el `id`
choque con la secuencia.
1. Leer `last_value` de la secuencia de `renegociaciones_activas`
   (`pg_sequences`, lectura).
2. Con `db.py`, sembrar un turno confirmado dentro de la franja a bloquear
   (contacto de prueba) y una fila en `renegociaciones_activas` con `id` =
   `last_value + 1`.
3. Ejecutar el caso. Comprobar en la ejecución que `Call 'Detectar turnos
   afectados'` salió con `error` (si no falló, el caso no probó nada).
4. Limpiar siempre, aunque falle: borrar la fila sembrada, el turno, los
   eventos de `turnos_eventos` del turno, el bloqueo (y su evento de Calendar).

### Limpieza

- Stock (la corre Dueño en el SQL Editor, porque `claude_pruebas` no escribe
  en `insumos`): borrar `movimientos_stock` de los insumos `ZZ prueba%` y
  después esos insumos.
- Turnos, eventos, bloqueos y `renegociaciones_activas` de los contactos de
  prueba: `db.py` (regla de AGENTS.md; una fila `pendiente` olvidada secuestra
  mensajes). Evento de Calendar de los bloqueos de prueba: borrarlo a mano.

## Documentación desfasada (pase final, etapa 7)

Un solo Codex `workspace-write`, después de publicar. Lista del informe del
19/10, **más** lo que se vio al leer n8n el 26/10:

1. `nodos/3-Dentista/Agendar turno (dentista)/`: el workflow tiene 22 nodos y
   hay 25 notas. Las 19, 20, 22 y 23 describen la cadena vieja
   (`Buscar contacto…`, `Buscar conversación vigente…`, `Guardar aviso…`):
   ahora es `Call 'Avisar al paciente'`. Mover a `_eliminados/` con `git mv`
   las que ya no existen y renombrar/reescribir la que sigue. Además los
   "Pendientes" del `_index` (ya resueltos), la nota `07` (`modificado_por`),
   `15` y `02` (dicen "sin reintentos" y tienen 3) y `18` y `23`.
2. `nodos/3-Dentista/Cancelar turno (dentista)/` (notas 10-14) y
   `…/Reagendar turno (dentista)/` (notas 18-22): ya llaman a `Avisar al
   paciente` (se actualizaron el 25/10); mismo trabajo que el punto 1.
3. `nodos/2-Paciente/Agendar turno/`: las notas del informe.
4. `nodos/7-Stock/`: `updatedAt` en el `workflow.md` de `Actualizar planilla
   de stock` y de `Agregar insumo` (este último, además del cambio C1).
5. `nodos/3-Dentista/Bloquear horario/`: el `updatedAt` documentado
   (2026-10-16) es más viejo que el de n8n (2026-10-25): leer qué cambió y
   las notas nuevas de A1-A5.
6. `hallazgos-auditoria-final.md`: confirmar contra n8n que el 13b (y la
   pregunta 8b) quedó resuelto.
7. `index/` si cambiaron conexiones; fila de cada workflow en
   `project status/node-list-sistema.md` con el `updatedAt` nuevo.
8. `index/_sistema.md` y el `index` de `4-Compartidas`: quién llama a `Avisar
   al paciente` (hoy solo figura `Enviar recordatorios de turnos`; lo llaman
   también Agendar, Cancelar y Reagendar (dentista), y `Avisar demora a
   pacientes` y `Avisar cambio al dentista`).

## Cierre y aprendizaje (cuando todo esté en ✅)

- `pruebas/casos.md`: sumar los casos 2, 4, 7b, 7c, 10 y 12 (y los de la prueba
  general pendiente de arriba).
- `auditoria nocturna/patrones.md`: sembrar con `db.py` **sin** `id` en tablas
  con identidad (`renegociaciones_activas`, `bloqueos_agenda`), salvo para
  provocar la colisión a propósito (tema 45).
- `hallazgos-documentacion.md`: marcar 45, 52 y 53 con ✅ y fecha, y quitar del
  tema 52 el pedido de revisar la "cadena" de Cancelar/Reagendar (ya usan el
  sub-workflow).
- **Línea para el prompt del Asesor, a sumar a v31 antes de publicarlo** (paso 6
  del pipeline 3, donde dice "los pacientes afectados ya están siendo
  contactados"): *"Salvo que la respuesta traiga `aviso_pacientes_fallo`: en ese
  caso no digas que están siendo contactados; decile el
  `mensaje_para_el_dentista` tal cual."* Y en el pipeline de agendar, una
  línea igual para el `mensaje` de `Agendar turno (dentista)`: relatarlo tal
  cual si dice que no se pudo avisar. Se anota también en
  `today's plan/reunion-y-salida.md`/handoff para que no se pierda.
- **Publicación:** solo con el OK de Dueño, primero los de abajo
  (`Agregar insumo`, `Bloquear horario`, `Agendar turno (dentista)`); no hace
  falta publicar Cerebro ni Asesor.

## Sospechas sin cambios (para después)

- `Traer datos de contacto` (Agendar dentista) sigue por
  `continueRegularOutput` con `alwaysOutputData`: si la consulta falla, el
  mensaje al paciente saldría con "undefined". Menor; se anota en el 52.
- Repetir un bloqueo cuyo `Detectar` falló da "bloqueo ya existente" y deja a
  los pacientes sin avisar. Con el Telegram de A4 el administrador lo sabe;
  queda así.

## Revisión del plan (Codex, 26/10)

12 hallazgos. Incorporados: 1 (prompt del Asesor: costo conocido y línea para
v31), 2 y 3 (un solo item resumido, textos con parciales), 4 (los textos ya no
prometen que el administrador fue avisado), 5 (validación del guardado por
Claude), 6 (regresión entera y críticos a la prueba general, con el motivo), 7
(formatos numéricos decididos), 8-11 (casos 7b, 7c, 8b, 8c, 11b, 12b, 5 con
movimiento, procedimiento del caso 10 y limpieza de Stock), 12 (tamaño L y
Cancelar/Reagendar ya migrados).

## Decisiones fuera del encargo (Codex)

- Posición de los nodos nuevos de `Bloquear horario` (`[2016,400]`, `[2240,400]`,
  `[2464,304]`) — faltaban coordenadas exactas.

## Diferencias y ajustes (etapa 3)

| Diferencia | Gravedad | Origen | Cómo se encontró |
|---|---|---|---|
| Ninguna contra el encargo (40 nodos y 6 conexiones nuevas revisados) | — | — | Validar vuelta 1 |
| Riesgo: `$('Insertar bloqueo').item` en el Telegram nuevo, detrás de un Code `runOnceForAllItems` | menor | hueco del encargo (lo escribí yo) | Validar; corregido por Claude a `.first()` (26/10, 23:29 UTC) |
| `n8n_validate_workflow`: solo el falso positivo de `typeVersion` (2.7/3.5) en nodos que no se tocaron | — | — | Validar |

## Resultado de las pruebas (26/10, desde 23:29:47 UTC; sin OpenAI)

Todas por `ZZ Probar sub-workflow`; dentista de prueba 12 (consultorio 2) para
Stock y 36 para bloqueos y turnos; cliente de prueba 35.

| Caso | Resultado | Ejecución |
|---|---|---|
| 2 sin `stock_inicial` | ✅ `stock_inicial_invalido` + mensaje | 18933 |
| 3 inicial 0 | ✅ `ok`, 0 movimientos (insumo 20) | 18953 |
| 4 mínimo "2 cajas" | ✅ `stock_minimo_invalido` | 18937 |
| 5 mínimo "1,5" | ✅ `ok`, mínimo 1,5, 1 movimiento (insumo 21) | 18958 |
| 6 nombre existente (otra mayúscula) y 7b sin inicial | ✅ `ya_existe` las dos | 18963, 18968 |
| 7 dentista sin consultorio | ✅ `sin_consultorio` | 18928 |
| 7c inicial −5 · mínimo −1 | ✅ `stock_inicial_invalido` · `stock_minimo_invalido` | 18939, 18940 |
| 8 bloqueo simple | ✅ sin `aviso_pacientes_fallo` | 18973 |
| 10 falla de `Detectar` | ✅ `Detectar` salió con `duplicate key…renegociaciones_activas_pkey`; resumen `fallo:true, 1 de 1`; Telegram enviado; respuesta con `aviso_pacientes_fallo` y `mensaje_para_el_dentista` | 18976 / 18977 |
| 11 Agendar, caso feliz | ✅ `enviado: true`, mensaje `Turno agendado con éxito.` | 18979 / 18980 |
| 12 Agendar, paciente sin conversación | ✅ mensaje nuevo ("no se pudo avisar al paciente…"); 0 filas en `mensajes_historial` | 18984 / 18985 |

**No probados ahora** (quedan en la prueba general, `pruebas/casos.md`): 1 (igual
al 5), 8b y 8c (varios tramos y bloqueo repetido: código sin cambios), 9
(bloqueo con turno afectado y renegociación real), 11b y 12b (`ok_sin_memoria` y
falla del envío; se leen del código), la regresión entera con OpenAI y los
críticos 2-3 veces.

**Patrón 34 (ítem vacío `{}` tras un error con `alwaysOutputData`):** no ocurrió;
el `Call` devolvió un solo ítem de error ("1 de 1").

**Limpieza hecha** con `db.py`: renegociación 73, turnos 340-342 y sus eventos,
bloqueos 129-130, un mensaje de `mensajes_historial` y el paciente de prueba 48.
**Queda para Dueño:**
1. SQL Editor (`claude_pruebas` no escribe en `insumos`):
   `DELETE FROM movimientos_stock WHERE insumo_id IN (20,21); DELETE FROM insumos WHERE id IN (20,21);`
2. Eventos de Google Calendar del dentista de prueba 36: 2027-03-02 y
   2027-03-03 ("Bloqueado - ZZ prueba lote…") y dos turnos del 2027-03-04
   (10:00 y 12:00). Se borran a mano; no hay herramienta para eso.
3. La memoria del chat de la conversación 355 (`n8n_chat_histories`) tiene el
   aviso de prueba; `db.py` no puede borrarla (workflow "Limpieza manual").
