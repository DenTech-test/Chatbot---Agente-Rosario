# Retest renegociación — pendientes y estado (para seguir el 2026-09-10)

> Archivo de continuidad, escrito en la madrugada del 2026-09-10 después de una
> tanda de pruebas parcial. **No es un plan de diseño** — es la foto de qué se
> probó, qué falta, qué bugs aparecieron y cómo cruzar ejecuciones. Consolida los
> pendientes de retest de 3 planes que se prueban juntos:
>
> - `ruteo-renegociacion-multiturno.md` → sección `## Verificación` (8 escenarios, A1–A8)
> - `4-cancelar-desde-renegociacion-pruebas.md` → 7 casos (D1–D7)
> - `renegociacion-vencida.md` → sección `## Verificación` (9 ítems, V1–V9) + `## Retest — Parte B`
>
> Cuando esté todo probado y los bugs cerrados, se archivan esos 3 planes (ver
> `## Al terminar`).

---

## 1. Estado actual del sistema (2026-09-10 ~05:00 UTC)

### Config ya aplicada en n8n (verificada por MCP)

- **Cerebro `5ap95dap1xBGUVTw`** — ruteo nuevo de `ruteo-renegociacion-multiturno.md` YA aplicado:
  - `If: ¿tiene renegociación activa?` → **una sola condición** `{{ $json.estado === 'pendiente' }}` (Boolean · is true).
  - Nodo `Marcar renegociación como notificada` **borrado**. `If` salida `true` → `Call 'Renegociación de turno'` directo.
  - `Buscar renegociación activa` ya no trae `en_espera_primera_respuesta` en el SELECT.
  - Regla: **mientras la fila esté `pendiente`, TODOS los mensajes del paciente derivan** a "Renegociación de turno". Deja de derivar recién cuando la fila pasa a `resuelta` / `cancelada` / `vencida`.
- **Renegociación de turno `qaIjHARdOqVI2nIt`** — System Message **v7** pegado (regla 9: pedido fuera del reagendo → derivación con cortesía).
- **Vencer renegociaciones `Lrwhqj6rgUkI7zDc`** — **ACTIVO**. Corre solo cada hora (`Schedule Trigger`) y se puede disparar a mano con "Test workflow".
- **Cancelar turno (renegociación) `D13joDImr3hO0bnL`** (wrapper del doc 4) — aplicado y validado.
- Migración: `estado` de `renegociaciones_activas` acepta `pendiente / resuelta / vencida / cancelada`. Columna `conversation_id bigint`. Columna `en_espera_primera_respuesta boolean` sigue existiendo pero **quedó vestigial** (nadie la lee).

### Estado de la base

- `renegociaciones_activas`: **solo la fila `id = 25`** (turno 90, cliente 13, `vencida`). Antes de arrancar limpio:
  ```sql
  DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
  ```
- **Turnos 90 y 91: los dos `cancelado`.** El 91 quedó movido a 2026-09-22 09:00 y después cancelado (se probó reagendo + cancelación sobre él). Para los bloques 2 y 3 hace falta un turno **`confirmado`** nuevo para el dentista 9 → recreá el 91 o creá turnos descartables.
- El evento de Google Calendar del turno 90 **quedó sin borrar** (ver bug 3).

---

## 2. Bugs y cosas a revisar ANTES de seguir

### Bug 1 — `Call 'Cancelar turno'` del barrido rechazaba el `turno_id` — ✅ ARREGLADO (verificar que aguante)

**Síntoma** (ejecuciones con error 7849, 7850): `Invalid input for 'turno_id' [item 0]` — *"'turno_id' expects a number but we got '90'"*.
**Causa**: el SELECT `Renegociaciones a vencer` devuelve `turno_id` y `cliente_id` como **string** (columnas `bigint` de Postgres → n8n las trae string), y el sub-workflow `Cancelar turno` los espera `number` con validación estricta.
**Fix aplicado por Dueño**: el nodo `Call 'Cancelar turno'` ahora mapea
`turno_id = {{ Number($('Renegociaciones a vencer').item.json.turno_id) }}` y
`cliente_id = {{ Number($('Renegociaciones a vencer').item.json.cliente_id) }}`.
**Pendiente**: confirmarlo en una corrida limpia de V1 (que no vuelva a tirar ese error).

### Bug 2 — `¿Tiene conversación?` (IF del barrido) — ⚠️ PARCIALMENTE ARREGLADO, HAY QUE PROBAR EL CASO NULL

**Síntoma** (ejecución con error 7852): `Wrong type: '7' is a string but was expecting a boolean [condition 0, item 0]`.
**Causa**: el operador estaba configurado como tipo `boolean / is not empty`, y `conversation_id` llega como string `"7"`. Con validación estricta, revienta.
**Fix aplicado por Dueño**: cambió el `leftValue` a `{{ Number($('Renegociaciones a vencer').item.json.conversation_id) }}` con operador `number / notEmpty`.
**Riesgo que queda**: si `conversation_id` es **NULL** (fila creada sin conversación — caso V8), `Number(null)` da `0`, y `0` con `notEmpty` de tipo número **probablemente evalúa `true`** → el ítem iría a la rama "Avisar al paciente" (POST a la conversación `0`, que falla) en vez de a la rama "Avisar gap por Telegram".
**Qué hacer mañana**:
1. Correr el **caso V8** (fila `pendiente` vencida con `conversation_id` NULL) y mirar a qué rama va.
2. Si va a la rama equivocada → cambiar el operador de ese IF a **`string / is not empty`** sobre el valor crudo `{{ $('Renegociaciones a vencer').item.json.conversation_id }}` (sin `Number()`), o activar "Convert types where required". La intención del nodo es "¿la fila tiene `conversation_id` o es NULL?", que es una comprobación de string vacío / null, no numérica.

### Bug 3 — Borrado del evento de Google Calendar falla — ⚠️ CONOCIDO, NO ES DEL BARRIDO

En la corrida V1 (ejecución 7863), `Cancelar turno` → `Sincronizar turno con Calendar` **no pudo borrar** el evento y disparó el aviso por Telegram:
*"No se pudo borrar el evento de Google Calendar del turno cancelado (turno id: 90, evento: dpei3a7mv06vd52jfev9qlnu30). Borralo a mano."*
Es el problema recurrente de la credencial **OAuth2 de Google Calendar** (ya anotado en `futuras mejoras/google-oauth-produccion.md` y en la memoria del proyecto). **No es un bug del barrido** — el barrido lo manejó bien (avisó por Telegram y siguió con el WhatsApp de cierre + guardado en historial).
**Qué hacer mañana**: durante las pruebas del barrido, dar por esperado el Telegram "borralo a mano" y verificar el **resto** de la cadena (fila `vencida`, turno `cancelado` en Supabase, WhatsApp de cierre, fila `assistant` en `mensajes_historial`). El fix de la credencial de Calendar es un tema aparte.

---

## 3. Qué es "cruzar ejecuciones" (explicación)

Cada workflow de n8n guarda un historial de **ejecuciones** (pestaña "Executions" del workflow, o el panel general de Executions). Cada ejecución muestra **qué nodos corrieron y con qué datos**. "Cruzar ejecuciones" = después de mandar un mensaje de prueba o correr el barrido, abrir esas ejecuciones y confirmar que el flujo hizo lo que la prueba espera. En concreto:

**Para las pruebas de ruteo** (mandás un WhatsApp como cliente 13):
1. Abrir la última ejecución de **`Cerebro del agente` (`5ap95dap1xBGUVTw`)**.
2. Mirar el nodo **`Buscar renegociación activa`** → qué fila devolvió y con qué `estado`.
3. Mirar el nodo **`If: ¿tiene renegociación activa?`** → ¿salió por la rama **`true`** (→ `Call 'Renegociación de turno'`, o sea **derivó**) o por la **`false`** (→ `Edit Fields` → AI Agent normal, o sea **NO derivó**)?
4. Si esperabas que NO derive, confirmar que **no aparece** el nodo `Call 'Renegociación de turno'` en la lista de nodos ejecutados.

**Para las pruebas end-to-end** (reagendo / cancelación / barrido): seguir la cadena de un workflow al siguiente:
- `Cerebro` → `Renegociación de turno` (`qaIjHARdOqVI2nIt`) → ¿corrió `Call 'Reagendar turno'` o `Call 'Cancelar turno (renegociación)'`?
- Ese sub-workflow tiene su propia ejecución: `Cancelar turno (renegociación)` (`D13joDImr3hO0bnL`) → `Cancelar turno` (`PG4C3sSwatVgIMjx`) → `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`).
- El barrido: `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`) → `Marcar renegociación vencida` (¿devolvió fila o 0 filas?) → `Call 'Cancelar turno'` → `¿Tiene conversación?` → `Avisar al paciente` **o** `Avisar gap por Telegram`.
- Todas las ejecuciones de la cadena tienen que estar en `success` (salvo el Calendar, bug 3).

**Atajo**: en vez de abrir todo a mano, se le puede pasar a Claude "listo caso X.Y" y Claude saca las ejecuciones por el MCP de n8n y las cruza. Los IDs de workflow están en `## 6. Datos de referencia`.

---

## 4. Ya probado (NO repetir)

Confirmado en ejecuciones del 2026-09-10 ~03:00–04:40 UTC:

| Prueba | Evidencia | Resultado |
|---|---|---|
| Ruteo multi-turno: varios mensajes seguidos con fila `pendiente` → **todos derivan** | ejec. Cerebro 7790, 7794, 7798, 7807, 7812, 7823, 7828, 7832 | ✅ (esto es A1-ruteo + Retest-C1/C3) |
| Reagendo end-to-end (A1 / D3): "dale confirmalo" → `Call 'Reagendar turno'` → turno 91 movido a 2026-09-22 09:00 → fila `resuelta` | ejec. Renegociación 7813 | ✅ |
| Cancelación explícita end-to-end (A2 / D1): "si" → `Call 'Cancelar turno (renegociación)'` → wrapper → turno 91 `cancelado` → fila `cancelada`; el agente confirma **después** de ejecutar | ejec. Renegociación 7833 + wrapper 7834 | ✅ |
| Sin fila → AI Agent normal (A5, parcial) | cluster ejec. Cerebro 7777–7786 (antes de sembrar la fila) | ✅ parcial |
| Barrido V1 (72 h): fila 25 / turno 90 → `vencida`, turno `cancelado`, WhatsApp de cierre enviado, fila `assistant` en `mensajes_historial` | ejec. barrido 7863 | 🟡 anduvo, pero con los bugs 1 y 2 de por medio y el Calendar fallando (bug 3) → **repetir limpio** |

---

## 5. Pendiente de confirmar (probablemente hecho — cruzar nodo por nodo)

- **A3 — estado terminal corta el ruteo.** 3 ejecuciones del Cerebro (7818, 7842, 7858) **no derivaron** a "Renegociación de turno". Falta confirmar que fue porque la fila estaba en `resuelta` / `cancelada` / `vencida` (y no por otra razón). Cruzar el nodo `Buscar renegociación activa` de esas 3 ejecuciones.

---

## 6. Datos de referencia

| Cosa | Valor |
|---|---|
| Cliente de prueba | **13** = Dueño, teléfono `<tel-redactado>`, `conversation_id` de Chatwoot = **7** |
| Dentista de prueba | **9** = Dentista A |
| Tratamiento | **1** = Limpieza (60 min) |
| Cerebro del agente | `5ap95dap1xBGUVTw` |
| Renegociación de turno | `qaIjHARdOqVI2nIt` |
| Vencer renegociaciones (barrido) | `Lrwhqj6rgUkI7zDc` |
| Cancelar turno (renegociación) — wrapper doc 4 | `D13joDImr3hO0bnL` |
| Cancelar turno | `PG4C3sSwatVgIMjx` |
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` |
| Detectar turnos afectados (cascada) | `QQNHlE4sFH5Lt74l` |
| Reagendar turno | `ffX2QZ5G98mx0J4U` |
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` |
| Credencial Postgres | `Postgres account` (`BxgCJtUlvqAcshZQ`) |
| Chat de Telegram para avisos gap | `<TELEGRAM_CHAT_ID>` |

**Nota sobre horarios**: el nodo `Calcular slots libres` de `Consultar disponibilidad` tiene el `HORARIO_ATENCION` **hardcodeado a martes/miércoles/jueves 08:30–19:30**. Cualquier otro día devuelve `slots: []`. No es bug de estas pruebas — es lo de `futuras mejoras/horario-de-atencion-configurable.md`. Si el agente ofrece solo mar/mié/jue, es por esto.

**Setear turnos de prueba**: para los bloques 2 y 3 crear turnos `confirmado` para dentista 9 + un cliente de prueba (recrear el 91, o descartables). Anotá el `id` de cada uno.

**Sembrar una renegociación a mano** (columnas mínimas):
```sql
INSERT INTO renegociaciones_activas
  (turno_id, cliente_id, dentista_id, motivo, estado, conversation_id)
VALUES (<turno>, <cliente>, 9, 'prueba', '<estado>', <conv o NULL>);
```
Para casos con antigüedad forzada: agregar `, created_at` con `now() - interval '73 hours'`.
Para casos `vencida` recientes: agregar `, updated_at` con `now()`.

---

## 7. Pruebas que faltan (paso a paso)

Todos los mensajes: por WhatsApp como **cliente 13**. SQL: en el SQL Editor de Supabase.
Empezar cada bloque con `DELETE FROM renegociaciones_activas WHERE cliente_id = 13;`.

### BLOQUE 1 — Ruteo (SQL seed, sin cascada) — turno vehículo: recrear el 91 en `confirmado`, o cualquier turno confirmado del cliente 13

> Estos casos se solapan con el retest de `ruteo-renegociacion-multiturno.md`, que
> el `_LEEME.md` da por **OK (2026-09-10)**. Cubren además la "Retest — Parte B"
> de `renegociacion-vencida.md`. En las ejecuciones se ve claro el ruteo
> multi-turno + reagendo + cancelación; **no** se ve un mensaje off-topic (1.3) ni
> el corte por `vencida`/`cancelada` nodo por nodo (1.4/1.5). Corré los que no
> hayas hecho conscientemente; saltá los que sí.

#### 1.3 · Off-topic con fila `pendiente` → deriva igual + cortesía (regla 9 v7) `[A4 · Retest-C2]`
```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
INSERT INTO renegociaciones_activas (turno_id, cliente_id, dentista_id, motivo, estado, conversation_id)
VALUES (<turno91>, 13, 9, 'prueba ruteo', 'pendiente', NULL);
```
Mensaje: `che, quiero sacar un turno nuevo con Dentista B para mí`
Esperado: **igual deriva** a "Renegociación de turno" (el `If` no mira el contenido). Lo que se verifica es el *comportamiento del agente*: con la regla 9 reconoce el pedido con cortesía, dice que eso lo ve aparte / que escriba de nuevo para eso, y **no** intenta agendar. La fila sigue `pendiente`.
Cruce: ejec. `Cerebro` → `If` rama `true` → `Call 'Renegociación de turno'`; ejec. `Renegociación de turno` → la respuesta NO llama a ninguna tool de agenda.

#### 1.4 · Fila `vencida` → NO deriva, con nota de vencida `[A6 · Retest-C4 · V-ParteB]`
```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
INSERT INTO renegociaciones_activas (turno_id, cliente_id, dentista_id, motivo, estado, conversation_id, updated_at)
VALUES (<turno91>, 13, 9, 'prueba vencida', 'vencida', NULL, now());
```
Mensaje: `hola, quería reagendar el turno que tenía con Dentista A`
Esperado: **NO** deriva. El AI Agent normal reconoce que el turno quedó cancelado (por `notaRenegociacionVencida`) y ofrece agendar uno nuevo, **sin** intentar `Reagendar`.
Cruce: ejec. `Cerebro` → `If` rama `false`; **no** aparece `Call 'Renegociación de turno'`.

#### 1.5 · Fila `cancelada` → NO deriva `[A3 · D5]`
```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
INSERT INTO renegociaciones_activas (turno_id, cliente_id, dentista_id, motivo, estado, conversation_id, updated_at)
VALUES (<turno91>, 13, 9, 'prueba cancelada', 'cancelada', NULL, now());
```
Mensaje: `hola, quiero sacar un turno nuevo`
Esperado: lo atiende el AI Agent **normal**. Sin `Call 'Renegociación de turno'` en la ejecución.

#### 1.6 · Sin fila → regresión `[A5 · Retest-C5]`
```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
```
Mensaje: una consulta normal (`¿qué obras sociales toman?`)
Esperado: AI Agent normal, idéntico a siempre. `Buscar renegociación activa` devuelve item vacío, `If` → `false`.

#### Cierre Bloque 1
```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
```

### BLOQUE 2 — End-to-end con cascada real

Ya se probó el reagendo (2.A) y la cancelación (2.B). **Falta el guardrail:**

#### 2.C · Guardrail: no afirma sin ejecutar `[D2]`
1. Setup: crear un turno `confirmado` para dentista 9 + cliente 13, bloquear ese día con el script de dentista → la cascada crea la fila `pendiente` y manda la apertura.
2. En n8n, forzar que el wrapper `D13joDImr3hO0bnL` falle: en el nodo `Cerrar renegociación (cancelada)`, cambiar el `WHERE` a `WHERE id = -1` (o poner mal la credencial Postgres).
3. Como cliente 13: `no voy a poder ir, cancelalo` → (el agente confirma) → `sí`.
4. Esperado: el agente **NO** dice "quedó cancelado" — se disculpa por un problema técnico y no inventa el cierre. Cruce: ejec. del wrapper con el nodo tool en `error`; la fila sigue `pendiente`; el turno sigue `confirmado`.
5. **Revertir el forzado.**

### BLOQUE 3 — Barrido "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`)

Disparar el barrido: abrir el workflow en n8n → botón **"Test workflow"**. Recordar el bug 3 (Calendar) como esperado.

#### 3.1 · V1 limpio — vencimiento por 72 h, camino completo
1. Crear turno `confirmado` para dentista 9 + cliente 13. Bloquear ese día con el script → cascada crea fila `pendiente` con `conversation_id` NO nulo. Verificar:
   ```sql
   SELECT id, turno_id, estado, conversation_id, created_at FROM renegociaciones_activas WHERE cliente_id = 13;
   ```
2. Envejecerla: `UPDATE renegociaciones_activas SET created_at = now() - interval '73 hours' WHERE cliente_id = 13 AND estado = 'pendiente';`
3. Correr el barrido.
4. Verificar TODO:
   ```sql
   SELECT id, estado FROM renegociaciones_activas WHERE cliente_id = 13;  -- vencida
   SELECT id, estado FROM turnos WHERE id = <turno>;                      -- cancelado
   SELECT id, rol, contenido, created_at FROM mensajes_historial WHERE telefono = '<tel-redactado>' ORDER BY created_at DESC LIMIT 3;  -- fila assistant nueva con el texto de cierre
   ```
   + te llegó el WhatsApp de cierre. El evento de Calendar probablemente NO se borra (bug 3, Telegram "borralo a mano") — anotarlo, no bloquea.
5. Confirmar que **NO** hubo errores de tipo (bugs 1 y 2) en la ejecución.
6. `[A7]` Mandá un mensaje nuevo como cliente 13 → lo toma el Cerebro **normal** (la fila ya está `vencida`).

#### 3.2 · V2 — vence porque el turno ya pasó
1. Turno descartable `<T2>` dentista 9, `fecha` = ayer, `confirmado`.
2. `INSERT ... (turno_id, cliente_id, dentista_id, motivo, estado, conversation_id, created_at) VALUES (<T2>, <cli>, 9, 'prueba turno pasado', 'pendiente', NULL, now());`  ← created_at RECIENTE a propósito.
3. Barrido → igual pasa a `vencida` y `<T2>` a `cancelado` (2ª condición del SELECT: `(t.fecha + t.hora_inicio) <= now()`).

#### 3.3 · V3 — guarda de carrera
1. Fila `pendiente` a 73 h contra turno descartable `<T3>` `confirmado`.
2. Antes del barrido: `UPDATE renegociaciones_activas SET estado = 'resuelta' WHERE turno_id = <T3>;`
3. Barrido → `Marcar renegociación vencida` devuelve **0 filas** (por el `AND estado = 'pendiente'`); NO cancela `<T3>` ni avisa.

#### 3.4 · V4 — plazo fijo, no deslizante
1. Fila `pendiente` creada hace 73 h contra turno descartable `<T4>` `confirmado`.
2. Insertar 1–2 filas de prueba en `mensajes_historial` para ese teléfono, sin cerrar el reagendo.
3. Barrido → igual la vence. Contestar no estira el plazo.

#### 3.5 · V8 — sin `conversation_id` → rama Telegram (PRIORITARIO, ver bug 2)
1. `INSERT ... (turno_id, cliente_id, dentista_id, motivo, estado, conversation_id, created_at) VALUES (<T5>, <cli>, 9, 'prueba sin conv', 'pendiente', NULL, now() - interval '73 hours');` con `<T5>` descartable `confirmado`.
2. Barrido → fila `vencida`, turno `cancelado`, y en vez del WhatsApp tiene que llegar el aviso a **Telegram** (`Avisar gap por Telegram`, chat `<TELEGRAM_CHAT_ID>`).
3. **Si NO llega a Telegram** (va a la rama "Avisar al paciente" y falla) → es el bug 2: cambiar el operador del IF `¿Tiene conversación?` a `string / is not empty` sobre el valor crudo (sin `Number()`), y repetir.

#### 3.6 · V9 — nodo `Guardar conversation_id en renegociación` no-bloqueante
1. En `Detectar turnos afectados` (`QQNHlE4sFH5Lt74l`), en el nodo `Guardar conversation_id en renegociación`, forzar error: agregar `AND 1/0 = 1` al `WHERE` de la query.
2. Bloquear un día (cascada) con turno descartable `<T6>`.
3. Cruce ejec. `QQNHlE4sFH5Lt74l`: la ejecución **NO** queda en `error`; `Call 'Renegociación de turno'` corre igual; el paciente recibe la apertura; la fila queda `pendiente` con `conversation_id` NULL.
4. **Revertir** el `AND 1/0 = 1`. (Esa fila NULL sirve de insumo para el V8 si se la envejece.)

#### 3.7 · V6 — regresión: renegociación que SÍ se resuelve
Con una fila en `resuelta` (la del reagendo, o sembrala), correr el barrido → **no la toca**, no manda ningún mensaje de vencimiento.

#### 3.8 · V7 — regresión: sin filas vencidas
Tabla sin `pendiente` vencidas → barrido → 0 filas, no hace nada, sin errores.

#### 3.9 · D4 — el barrido ignora `cancelada`
Con una fila en `cancelada` (queda del 1.5 o de 2.B), correr el barrido → su `WHERE estado = 'pendiente'` la ignora, no la toca.

#### Cierre Bloque 3
```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13 OR motivo LIKE '%prueba%';
```
- Turnos descartables: borrarlos o dejarlos `cancelado`.
- Confirmar que `QQNHlE4sFH5Lt74l` volvió a la query normal (sin `AND 1/0 = 1`).
- Dejar "Vencer renegociaciones" **activo**.

### BLOQUE 4 — Validación estructural (lo corre Claude por MCP)

`[A8 · D7 · V-regresión general]`
- `n8n_validate_workflow` sobre `5ap95dap1xBGUVTw`, `qaIjHARdOqVI2nIt`, `D13joDImr3hO0bnL`, `Lrwhqj6rgUkI7zDc`, `QQNHlE4sFH5Lt74l` → en verde (salvo falsos positivos de `typeVersion`).
- Sin ejecuciones `status: error` nuevas en ninguno.

---

## 8. Notas / lo que queda afuera

- **`AI Agent(reintento)` del Cerebro**: el `_LEEME.md` confirma que esa cadena está **desconectada del flujo vivo** → no hay que espejar nada ahí. No es pendiente.
- **D6** (fila `id 16` del doc 4): ya resuelto, nada que hacer.
- **Drop de la columna `en_espera_primera_respuesta`** de `renegociaciones_activas`: limpieza trivial, sin apuro, NO es una prueba.
- **Credencial OAuth2 de Google Calendar** (bug 3): fix aparte, tracked en `futuras mejoras/google-oauth-produccion.md`.
- **Horario de atención hardcodeado** (mar/mié/jue): `futuras mejoras/horario-de-atencion-configurable.md`.

---

## Al terminar (cuando todos los bloques estén ✅ y los bugs cerrados)

Cerrar los 3 planes según los pasos 6–7 del "Flujo de trabajo" de `AGENTS.md`:

1. **Notas de nodo** en `nodos/nodos-Renegociación de turno/`:
   - `ruteo-renegociacion-multiturno.md`: el `If: ¿tiene renegociación activa?` modificado + registrar el nodo `Marcar renegociación como notificada` borrado.
   - `4-cancelar-desde-renegociacion.md`: la tool `Call 'Cancelar turno (renegociación)'` + los 4 nodos del wrapper `D13joDImr3hO0bnL`.
   - `renegociacion-vencida.md`: el nodo `Guardar conversation_id en renegociación` de "Detectar turnos afectados" + el workflow `Vencer renegociaciones` completo (incluir los fixes de los bugs 1 y 2).
2. **`index/index-Renegociación de turno.md`**: mover de "Pendientes" a "Implementados", agregar el barrido a "Nodos principales" y "Conexiones".
3. **`resultados esperados/Acciones esperadas del agente.md`** si corresponde.
4. **`_LEEME.md`**: estado de los 3 planes.
5. Archivar en `Archivo/Renegociación de turno/planes/` los 3 planes (+ sus `-proceso.md`) y este archivo.
