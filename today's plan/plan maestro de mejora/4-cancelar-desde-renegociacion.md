# Plan maestro de mejora — 4. El bot afirma cancelaciones que no ejecuta (Renegociación)

## Contexto

El 2026-09-08 Dueño probó como paciente "quiero cancelar mi turno". El agente de
Renegociación contestó *"Entiendo, Dueño. Queda cancelado; cuando puedas,
escribinos y buscamos una nueva fecha."* — y **no canceló nada**: los turnos 90 y
91 (cliente 13) siguen `confirmado` y el evento de Google Calendar quedó intacto.

Reconstrucción con `n8n_executions` (instancia única PROD): ejec. 7716/7720/7724
de "Cerebro del agente" (`5ap95dap1xBGUVTw`) → 7717/7721/7725 de "Renegociación
de turno" (`qaIjHARdOqVI2nIt`). El mensaje nunca llegó al `AI Agent` normal del
Cerebro. `Buscar renegociación activa` matcheó la fila `pendiente` `id 16` (turno
91, creada 2026-09-07 por el retest de `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`,
`conversation_id` NULL) y `If: ¿tiene renegociación activa?` desvió los 3
mensajes al agente de Renegociación. Ese agente sólo tiene `Call 'Reagendar
turno'` y `Call 'Consultar disponibilidad'` — ninguna herramienta de
cancelación, ningún nodo que toque `turnos.estado` ni Calendar. El prompt (v4
vivo / v5 en cola) no contempla un pedido de cancelación pura: su marco entero es
"buscá una fecha/hora nueva". El modelo llenó el hueco afirmando una acción que
no existe.

Son **dos defectos**. El de **enrutamiento** (una fila `pendiente` vieja
secuestra el 100 % de los mensajes del cliente, sin límite de tiempo ni relación
con el mensaje) ya está diseñado en `today's plan/fix-enrutamiento-renegociacion.md`
y `today's plan/renegociacion-vencida.md` — este documento **no lo rediseña**, lo
referencia y adelanta la limpieza de la fila 16. El de **el agente afirmando
cancelaciones que no ejecuta** no lo cubre ningún plan ni la spec: este documento
lo resuelve dándole al agente de Renegociación una vía real de cancelación
(herramienta + cierre inmediato de la renegociación) y un guardrail de prompt
para que nunca afirme una acción sin respaldo de herramienta.

## Alcance

*(clasifica como "Construcción nueva" + "Decisión / diseño".)*

**Incluido:**

- **Defecto 2 (núcleo de este documento):**
  - Migración: estado `cancelada` en el `CHECK` de `renegociaciones_activas.estado`.
  - Workflow nuevo **"Cancelar turno (renegociación)"** (wrapper delgado, 4
    nodos): llama a "Cancelar turno" (`PG4C3sSwatVgIMjx`) y cierra la fila de
    renegociación como `cancelada`.
  - **"Renegociación de turno"** (`qaIjHARdOqVI2nIt`): nodo tool nuevo
    `Call 'Cancelar turno (renegociación)'` con `turno_id` / `cliente_id` fijos
    desde los inputs del trigger.
  - **`prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`
    → v6:** regla nueva para el pedido explícito de cancelación + guardrail
    "no afirmes acciones sin herramienta" + changelog.
- **Defecto 1 (punteros, no rediseño):**
  - Paso 0 inmediato: cerrar la fila `id 16` a mano (destraba el bot de paciente
    para Dueño hoy).
  - Terminar `fix-enrutamiento-renegociacion.md` y `renegociacion-vencida.md`
    (fuera de la ejecución de este plan, pero condición para que el enrutamiento
    deje de secuestrar mensajes de filas viejas).

**Explícitamente fuera de esta etapa:**

- Rediseñar el enrutamiento más allá de lo que ya hacen los dos planes citados.
  Para el escenario de hoy alcanzaba con `fix-enrutamiento` (la fila 16 ya gastó
  su "pase automático" en el retest de ayer, así que con esa guarda aplicada los
  3 mensajes de hoy habrían ido al Cerebro normal).
- Que el agente de Renegociación agende un turno nuevo o derive a la clínica.
- Aviso al paciente por canal externo / derivación a humano al cancelar. El
  paciente está en la conversación en vivo y el propio agente le confirma;
  "Cancelar turno" ya avisa por Telegram si falla el borrado de Calendar.
- Tocar "Cancelar turno" (`PG4C3sSwatVgIMjx`): se reutiliza tal cual.
- Nota de contexto al Cerebro para el estado `cancelada` (equivalente a la de
  `vencida` en `renegociacion-vencida.md` Parte B). Opcional, no core — con la
  fila fuera de `pendiente` el Cerebro normal ya atiende y "Consultar mis turnos"
  no muestra turno activo.

## Decisiones (con el porqué)

### 1. Herramienta real de cancelación en el agente, no guardrail solo

El agente de Renegociación suma una herramienta de cancelación y, ante un pedido
explícito, la ejecuta y confirma con la acción ya hecha.

**Por qué**: es la única opción donde la respuesta del bot es verdadera en el
momento en que la da y el estado del sistema queda correcto al instante — sin la
ventana de hasta 72 h (guardrail + barrido) en la que el paciente cree que
canceló, el turno sigue `confirmado` en un día bloqueado, ocupa el slot y aparece
en "consultar agenda propia". Cancelar es una acción de bajo riesgo y
`PG4C3sSwatVgIMjx` ya hace todo el trabajo correcto (verifica `confirmado`, pasa
a `cancelado`, borra el evento de Calendar vía "Sincronizar turno con Calendar",
avisa por Telegram si ese borrado falla).

### 2. Reutilizar "Cancelar turno" (`PG4C3sSwatVgIMjx`) como sub-workflow, sin tocarlo

Igual que `renegociacion-vencida.md` decisión 4: se llama al workflow existente
con `turno_id` + `cliente_id`, nunca SQL a mano.

**Por qué**: ese workflow es la ruta de cancelación ya probada en producción
(lado paciente, barrido de renegociaciones vencidas, lado dentista). Un segundo
camino de cancelación es un segundo lugar donde arreglar bugs.

### 3. Wrapper "Cancelar turno (renegociación)", no colgar el cierre dentro de `PG4C3sSwatVgIMjx`

Un sub-workflow nuevo y delgado: trigger → `Call 'Cancelar turno'` → cierre de la
fila de renegociación → respuesta. El agente de Renegociación llama a **este**, no
a `PG4C3sSwatVgIMjx` directo.

**Por qué**: "Cancelar turno" lo usan también el Cerebro (cancelación directa del
paciente), el barrido de `renegociacion-vencida.md` y el lado dentista — no sabe
ni debe saber de `renegociaciones_activas`. Meterle el cierre de la renegociación
lo acopla mal. El wrapper mantiene `PG4C3sSwatVgIMjx` intacto (decisión 2) y el
cierre determinístico (decisión 4). Es el patrón "un sub-workflow por capacidad"
que ya usa el proyecto.

### 4. El cierre de la fila lo hace un nodo determinístico, no el modelo

Dentro del wrapper, un nodo Postgres cierra la fila con
`WHERE turno_id = $1 AND estado = 'pendiente'` (guarda de carrera). No depende de
que el agente "se acuerde" de cerrarla.

**Por qué**: mismo patrón que `Cerrar renegociación si corresponde` (en "Reagendar
turno") y `Marcar renegociación vencida` (en el barrido) — el control de flujo
del proyecto no delega en la memoria del modelo. Si se cancela el turno y no se
cierra la fila, volvemos al bug original: la fila `pendiente` sigue secuestrando
los mensajes del cliente.

### 5. Estado nuevo `cancelada` en `renegociaciones_activas`, no reusar `resuelta`

Migración que agrega `cancelada` al `CHECK` (hoy `pendiente | resuelta |
vencida`). Al cancelar desde la renegociación, la fila pasa a `cancelada`.

**Por qué**: `resuelta` hoy significa "se reagendó" y lo setea `Cerrar
renegociación si corresponde`. Meter "el paciente canceló" en la misma bolsa hace
ilegible cualquier lectura de la tabla (¿cuántas renegociaciones terminaron en
turno nuevo vs. cuántas en cancelación?). Es una columna, no un costo real —
mismo criterio con el que `vencida` se separó de `resuelta` en
`renegociacion-vencida.md`. El índice único parcial
`renegociaciones_activas_turno_pendiente_uk` es `WHERE estado = 'pendiente'`:
pasar a `cancelada` libera el turno del índice, comportamiento deseado, no se
toca.

### 6. Prompt de Renegociación → v6: regla de cancelación explícita + no afirmar acciones no ejecutadas

Dos cambios en `prompt-renegociacion-turno.md`:

- **Regla nueva (`## Reglas`)**: si el paciente dice claramente que quiere
  cancelar el turno y **no** reprogramarlo ("no voy a poder ir", "cancelá", "no
  me sirve más" sin pedir otra fecha), confirmás **una vez** ("¿te lo cancelo
  entonces?") y con el sí llamás a `Cancelar turno (renegociación)`. Recién con la
  herramienta OK le confirmás que quedó cancelado y que puede escribir cuando
  quiera para sacar otro. No lo empujás a reprogramar a la fuerza.
- **Guardrail (`## Seguridad` o `## Reglas`)**: nunca afirmes que un turno quedó
  cancelado / reagendado / agendado si no lo confirmó una herramienta en esta
  misma conversación.
- Encabezado: bloque de changelog v6 + actualizar "Cuándo se actualiza" (hoy dice
  "si se agrega una tool nueva" — se agrega una).

**Por qué**: el modelo dijo "queda cancelado" porque el prompt no le daba ni la
acción ni la prohibición. La regla le da el camino correcto; el guardrail corta
la **clase** de error (afirmar cualquier acción sin respaldo de herramienta), no
sólo este caso puntual.

### 7. El defecto 1 se cierra con los planes que ya existen + limpieza inmediata

No se rediseña el enrutamiento en este documento. Se depende de
`fix-enrutamiento-renegociacion.md` (guarda `en_espera_primera_respuesta`) y
`renegociacion-vencida.md` (barrido 72 h + Parte B). Paso 0 de este plan: cerrar
la fila `id 16` a mano hoy.

**Por qué**: los dos planes ya diseñan la solución de fondo y están aprobados;
duplicar acá el diseño del `If` / la query rompe la regla de no duplicar planes.
Para el escenario de hoy, `fix-enrutamiento` habría bastado (la fila 16 ya gastó
su pase automático en el retest de ayer). La limpieza de `id 16` ya figura como
pendiente en `renegociacion-vencida.md` paso 4 — se adelanta acá porque es un
one-liner y el bot de paciente está inutilizable para Dueño hasta que se haga.

## Nodos, parámetros, credenciales y servicios definidos

### Migración de base (Dueño corre en el SQL Editor de Supabase)

```sql
ALTER TABLE public.renegociaciones_activas
  DROP CONSTRAINT renegociaciones_activas_estado_check;
ALTER TABLE public.renegociaciones_activas
  ADD CONSTRAINT renegociaciones_activas_estado_check
  CHECK (estado IN ('pendiente', 'resuelta', 'vencida', 'cancelada'));
```

### Workflow nuevo: "Cancelar turno (renegociación)"

Wrapper delgado. 4 nodos.

#### Nodo: `When Executed by Another Workflow` (`n8n-nodes-base.executeWorkflowTrigger`, v1.1)

Punto de entrada del wrapper cuando lo llama la herramienta del agente de
Renegociación.

**Ubicación en n8n:** pestaña Parameters → Workflow Inputs.

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Input `turno_id` | Number |
| Input `cliente_id` | Number |

**Credencial/servicio:** ninguna.
**Conecta a:** `Call 'Cancelar turno'`.

#### Nodo: `Call 'Cancelar turno'` (`n8n-nodes-base.executeWorkflow`, v1.3)

Ejecuta la cancelación real reutilizando el workflow ya probado (decisión 2).

**Ubicación en n8n:** pestaña Parameters.

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Source | Database |
| Workflow | `Cancelar turno` (`PG4C3sSwatVgIMjx`) |
| Mode | Run once with all items |

**Parámetros extensos:**

**Campo: Workflow Inputs** (ubicación: Parameters → Workflow Inputs)

| Input | Valor |
|---|---|
| `turno_id` | `={{ $json.turno_id }}` |
| `cliente_id` | `={{ $json.cliente_id }}` |

**Credencial/servicio:** ninguna (llamada interna a n8n).
**Conecta a:** `Cerrar renegociación (cancelada)`.

#### Nodo: `Cerrar renegociación (cancelada)` (`n8n-nodes-base.postgres`, v2.6)

Cierra la fila de `renegociaciones_activas` del turno cancelado, de forma
determinística (decisión 4). La guarda `AND estado = 'pendiente'` evita pisar una
fila que otro camino ya cerró.

**Ubicación en n8n:** pestaña Parameters. `alwaysOutputData: true`.

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Operation | Execute Query |
| Credential | `Postgres account` (`BxgCJtUlvqAcshZQ`) |

**Parámetros extensos:**

**Campo: Query** (ubicación: Parameters → Query)
```sql
UPDATE renegociaciones_activas
SET estado = 'cancelada', updated_at = now()
WHERE turno_id = $1 AND estado = 'pendiente'
RETURNING id
```

**Campo: Query Parameters** (ubicación: Parameters → Options → Query Parameters)
```
={{ [$('When Executed by Another Workflow').item.json.turno_id] }}
```

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** `Respuesta OK`.

#### Nodo: `Respuesta OK` (`n8n-nodes-base.set`, v3.4)

Garantiza un item de salida explícito aunque el `UPDATE` toque 0 filas — sin
esto, el `toolWorkflow` que lo invoca leería la salida vacía como
"The workflow did not return a response" y el agente lo tomaría como error del
sistema (patrón ya visto 3× en el proyecto).

**Ubicación en n8n:** pestaña Parameters → Fields to Set.

**Parámetros simples:**

| Campo (caja en n8n) | Tipo | Valor |
|---|---|---|
| `cancelado` | Boolean | `true` |

**Credencial/servicio:** ninguna.
**Conecta a:** (fin del workflow).

### "Renegociación de turno" (`qaIjHARdOqVI2nIt`) — nodo nuevo

#### Nodo: `Call 'Cancelar turno (renegociación)'` (`@n8n/n8n-nodes-langchain.toolWorkflow`)

Herramienta que el `AI Agent` usa cuando el paciente pide cancelar en lugar de
reprogramar. Los inputs van **fijos** (no en modo IA), igual que
`Call 'Consultar disponibilidad'` con `dentista_id` / `tratamiento_id`: el modelo
no maneja ni ve `turno_id` / `cliente_id`.

**Ubicación en n8n:** pestaña Parameters.

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Source | Database |
| Workflow | "Cancelar turno (renegociación)" (el wrapper nuevo) |

**Parámetros extensos:**

**Campo: Workflow Inputs** (fijos, no modo IA)

| Input | Valor |
|---|---|
| `turno_id` | `={{ $('When Executed by Another Workflow').item.json.turno_id }}` |
| `cliente_id` | `={{ $('When Executed by Another Workflow').item.json.cliente_id }}` |

**Campo: Description** (ubicación: Parameters → Description)
```
Cancela definitivamente el turno que estás renegociando. Usala SOLO cuando el
paciente dice claramente que quiere cancelarlo y NO reprogramarlo, después de
confirmar con él una vez. Devuelve { cancelado: true } si salió bien. No la uses
para reagendar.
```

**Credencial/servicio:** ninguna (llamada interna a n8n).
**Conecta a:** `AI Agent` (puerto `ai_tool`).

### `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md` → v6

- `## Reglas`: regla nueva (nº 8) — pedido explícito de cancelación (ver
  decisión 6).
- `## Seguridad` (o `## Reglas`): guardrail "nunca afirmes una acción sin
  confirmación de herramienta".
- Encabezado: bloque de changelog v6 + "Cuándo se actualiza".
- **Requisito antes de pegar:** la tool nueva tiene que estar creada con los
  inputs fijos (mismo tipo de requisito que ya tiene este prompt para
  `dentista_id` / `tratamiento_id`).

## Próximos pasos

0. **Inmediato (Dueño, Supabase):**
   ```sql
   UPDATE renegociaciones_activas SET estado = 'vencida', updated_at = now() WHERE id = 16;
   ```
   Verificar: `SELECT * FROM renegociaciones_activas WHERE estado = 'pendiente';`
   → 0 filas. Destraba el bot de paciente para Dueño hoy.
1. **Migración (Dueño, Supabase):** agregar `cancelada` al `CHECK` de
   `renegociaciones_activas_estado_check`.
2. **Workflow nuevo "Cancelar turno (renegociación)" (Dueño, modo profesor):** 4
   nodos (arriba). `n8n_validate_workflow` en verde.
3. **"Renegociación de turno" (Dueño, modo profesor):** nodo tool nuevo con
   inputs fijos + su Description. `n8n_validate_workflow`.
4. **Prompt (n8n):** pegar `prompt-renegociacion-turno.md` v6 en el System
   Message del `AI Agent` de `qaIjHARdOqVI2nIt` (Testing primero). Ojo: arrastra
   también v4 + v5 + palancas 1-3 si todavía no se pegaron.
5. **Defecto 1 (planes existentes, no ejecución de este plan):** priorizar /
   terminar `fix-enrutamiento-renegociacion.md` y `renegociacion-vencida.md`
   (Parte B + activar el barrido `Vencer renegociaciones` `Lrwhqj6rgUkI7zDc`).
   Sin esto, el enrutamiento sigue secuestrando mensajes de filas viejas.
6. **Retest en Testing** (ver Verificación), cruzando con `n8n_executions`.
7. Con todo probado: notas de nodo (`nodos/nodos-Renegociación de turno/` — el
   nodo tool nuevo + los 4 del wrapper), `index/index-Renegociación de turno.md`,
   `resultados esperados/Acciones esperadas del agente.md` si corresponde. Afinar
   el estado en `_LEEME.md`. Recién ahí archivar el plan en
   `Archivo/Renegociación de turno/planes/`.

## Verificación

Escenario base: Dueño crea un turno de prueba futuro para el dentista 9 con un
cliente de prueba, y bloquea ese día haciéndose pasar por el dentista (su
script) → la cascada crea la renegociación `pendiente` y le manda el mensaje de
apertura al paciente de prueba. Instancia única PROD.

1. **Cancelación explícita durante la renegociación.** Como el paciente de
   prueba, responder al mensaje de apertura con "no voy a poder ir, cancelá"
   (sin pedir otra fecha) → el agente confirma una vez ("¿te lo cancelo
   entonces?"), con el "sí" llama a `Call 'Cancelar turno (renegociación)'`, y
   recién ahí confirma que quedó cancelado. Verificar: turno en `cancelado`
   (Supabase) + evento de Google Calendar borrado; fila de
   `renegociaciones_activas` en `cancelada`; `n8n_executions` de "Renegociación
   de turno" → "Cancelar turno (renegociación)" → "Cancelar turno" →
   "Sincronizar turno con Calendar", todas `success`.
2. **No afirma sin ejecutar.** Forzar que el wrapper falle (cortar la credencial
   Postgres un momento, o `WHERE id = -1` temporal en el nodo de cierre) → el
   agente **no** dice "quedó cancelado"; se disculpa por un problema y no inventa
   el cierre. `n8n_executions`: el nodo tool en `error`, la fila sigue
   `pendiente`, el turno sigue `confirmado`. Revertir el forzado.
3. **Regresión: reagendo normal.** El paciente negocia y acepta un horario →
   `Call 'Reagendar turno'` como siempre, la fila queda `resuelta` (no
   `cancelada`), turno movido. La tool de cancelar no se toca.
4. **Regresión: el barrido.** Con `cancelada` agregado al `CHECK`, correr "Vencer
   renegociaciones" (`renegociacion-vencida.md`) → su `WHERE estado = 'pendiente'`
   ignora las filas `cancelada`, no las toca.
5. **Enrutamiento tras cancelar.** Con la fila en `cancelada`, el paciente de
   prueba escribe "hola, quiero sacar un turno nuevo" → lo atiende el `AI Agent`
   **normal** del Cerebro (no "Renegociación de turno"). `n8n_executions` de
   `5ap95dap1xBGUVTw`: sin `Call 'Renegociación de turno'` en ese turno.
6. **Fila id 16 (paso 0).** Tras el `UPDATE` a `vencida`, Dueño escribe cualquier
   cosa al bot de paciente → lo atiende el Cerebro normal, sin desvío a
   "Renegociación de turno".
7. `n8n_validate_workflow` sobre `qaIjHARdOqVI2nIt` y el wrapper nuevo en verde;
   sin ejecuciones `status: error` nuevas en ninguno de los dos.

Cruces: `n8n_executions` sobre `qaIjHARdOqVI2nIt`, el wrapper nuevo,
`PG4C3sSwatVgIMjx`, `EiYAShjmkhLNSSpj`, `5ap95dap1xBGUVTw`; SQL sobre
`renegociaciones_activas`, `turnos`.
