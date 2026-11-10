# Índice del flujo: Asesor dentista

## Visión global

Le da a los dentistas (`rol = dentista`) su propio agente por WhatsApp,
separado del que atiende a pacientes, para consultar agenda/bloqueos,
bloquear horarios (con cascada de renegociación), cancelar/reagendar/
agendar turnos de sus pacientes y consultar o ajustar stock — todo
autorizado por `dentista_id` propio, sin excepción. Lo invoca "Cerebro del
agente" cuando resuelve, por `rol`, que quien escribe es un dentista.
Termina en el mismo pipeline de envío que ya usan los pacientes, salvo
cuando el mensaje es de stock: desde el escalón 4 de
`today's plan/reduccion-tokens-openai.md` (2026-09-29), un `Clasificador`
barato (`gpt-5.6-luna`) decide antes del `AI Agent` si el mensaje es de stock
y, si lo es, lo manda directo a "Stock" sin que corra el Asesor. Los dos
agentes pueden devolverse el mensaje una sola vez (`DERIVAR_ASESOR` /
`DERIVAR_STOCK`); si no lo toma ninguno, sale un mensaje fijo.

## Nodos principales

**Preparación del contexto**
- `01-trigger-asesor-dentista.md` → punto de entrada, recibe 7 campos (incluido `idioma`) de
  "Cerebro del agente".
- `02-traer-agenda-del-dentista.md` → trae días/horario de atención y si
  tiene turnos pendientes de cierre y lista de compra pendiente (con avisos activos).
- `03-edit-fields.md` → recompone el ítem completo (11 campos).

**Clasificación stock/agenda (escalón 4)**
- `19-ultimo-mensaje-del-bot.md` → último mensaje real del bot en la
  conversación (sin sentinels).
- `20-clasificador.md` → decide "stock" o "agenda".
- `21-openai-chat-model1.md` → modelo del clasificador (`gpt-5.6-luna`, `low`).
- `22-if-es-stock.md` → manda a Stock o al Asesor.

**Camino directo a Stock**
- `23-call-stock2.md` → ejecuta "Stock" con el mensaje original.
- `24-if-stock-lo-devuelve.md` → si Stock contesta `DERIVAR_ASESOR`, pasa al
  Asesor.
- `25-no-operation-do-nothing2.md` → nodo terminal cuando Stock contesta.

**Agente principal**
- `26-preparar-asesor.md` → rearma el ítem de `Edit Fields` + `vino_de_stock`.
- `04-ai-agent-asesor-dentista.md` → genera la respuesta (10 pipelines,
  prompt v25).
- `05-openai-chat-model-asesor-dentista.md` → modelo de lenguaje.
- `06-postgres-chat-memory-asesor-dentista.md` → memoria de conversación.

**Tools (9, todas `ai_tool` del `AI Agent`)**
- `07-call-consultar-agenda-propia.md` → agenda vigente del dentista.
- `08-call-bloquear-horario.md` → bloquear un rango, con cobertura parcial.
- `09-call-cancelar-turno-dentista.md` → cancelar el turno de un paciente.
- `10-call-reagendar-turno-dentista.md` → reagendar el turno de un paciente.
- `11-call-consultar-disponibilidad-asesor-dentista.md` → chequear horarios
  libres.
- `12-call-consultar-bloqueos-propios.md` → bloqueos vigentes del dentista.
- `13-call-buscar-paciente-por-nombre.md` → resolver `cliente_id` por nombre.
- `14-call-agendar-turno-dentista.md` → agendar un turno nuevo.
- `15-call-consultar-turnos-afectados-por-bloqueo.md` → preview de a quién
  afecta un bloqueo antes de confirmarlo.

**Derivación a Stock desde el Asesor (camino de respaldo)**
- `16-if-deriva-a-stock.md` → detecta el sentinel `DERIVAR_STOCK`.
- `27-if-ya-paso-por-stock.md` → si el mensaje ya vino de Stock, no vuelve.
- `28-mensaje-fijo.md` → "No te entendí bien…" (ya pasó por los dos).
- `17-call-stock.md` → reenvía el mensaje original a "Stock".
- `29-if-stock-lo-devuelve1.md` → si Stock contesta `DERIVAR_ASESOR`, corta.
- `30-mensaje-fijo1.md` → "No te entendí bien…" (ya pasó por los dos).
- `31-no-operation-do-nothing1.md` → nodo terminal cuando Stock contesta.
- `18-no-operation-do-nothing.md` → nodo terminal de la rama normal del
  Asesor.

## Conexiones y lógica

### Preparación del contexto

- **`When Executed by Another Workflow` → `Traer agenda del dentista`**
  - **Razón**: el `AI Agent` necesita, además de lo que ya manda "Cerebro
    del agente", los días/horario de atención (para acotar bloqueos de
    rango) y si el dentista tiene turnos terminados sin marcar (para
    derivar a Stock).
  - **Lógica**: `SELECT` a `clientes` por `dentista_id`, con un `EXISTS`
    para cierre_pendiente y otro para lista_pendiente, con filtro por consultorio e interruptor de avisos.

- **`Traer agenda del dentista` → `Edit Fields`**
  - **Razón**: el nodo Postgres reemplaza el ítem por el resultado de su
    query — hay que recomponer los 7 campos originales del trigger.
  - **Lógica**: 11 assignments, 6 leídos por nombre de nodo del trigger + 5
    de la query.

- **`Edit Fields` → `Último mensaje del bot`**
  - **Razón**: el clasificador necesita saber qué le dijo el bot por última
    vez, para entender un "sí" o un número suelto.
  - **Lógica**: `SELECT` del último mensaje `ai` de `n8n_chat_histories`
    de la sesión, sin vacíos ni sentinels. `alwaysOutputData`: con 0 filas
    sigue con un ítem vacío.

### Clasificación stock/agenda (escalón 4)

- **`Último mensaje del bot` → `Clasificador`** (+ `OpenAI Chat Model1`)
  - **Razón**: separar los mensajes de stock antes de gastar una vuelta del
    `AI Agent` del Asesor (Terra, ~8 mil tokens).
  - **Lógica**: una llamada a `gpt-5.6-luna` con turnos sin marcar, lista de compra pendiente, último
    mensaje del bot y mensaje del dentista; contesta una palabra.

- **`Clasificador` → `If: ¿Es stock?`**

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | respuesta normalizada == `stock` | `Call 'Stock'2` |
| Output 1 (false) | cualquier otra | `Preparar Asesor` |

### Camino directo a Stock

- **`If: ¿Es stock?` → `Call 'Stock'2`** (rama true)
  - **Razón**: el mensaje es de stock; Stock lo contesta sin pasar por el
    Asesor.
  - **Lógica**: mismos seis inputs que `Call 'Stock'`, leídos del trigger
    original: `dentista_id: number`, `nombre: string`, `chatInput: string`,
    `conversationId: string`, `contextoTemporal: string` e `idioma: string`. La fecha y hora
    permite a Stock v16 distinguir el uso del día de pendientes de otros días.

- **`Call 'Stock'2` → `If: ¿Stock lo devuelve?`**
  - **Razón**: red de seguridad por si el clasificador mandó a Stock un
    mensaje de agenda (prompt de Stock v16, pipeline 9).

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `output` == `DERIVAR_ASESOR` | `Preparar Asesor` |
| Output 1 (false) | respuesta normal o `NO_RESPONDER` | `No Operation, do nothing2` |

### Entrada al Asesor

- **`If: ¿Es stock?` (false) y `If: ¿Stock lo devuelve?` (true) → `Preparar Asesor` → `AI Agent`**
  - **Razón**: el `AI Agent` lee todo de `$json`, y el ítem que llega ya no
    es el de `Edit Fields`.
  - **Lógica**: Code que copia los 10 campos de `Edit Fields` y suma
    `vino_de_stock` (`true` si llegó por el `DERIVAR_ASESOR` de Stock).

### Generación de la respuesta

- **`AI Agent` (+ `OpenAI Chat Model`, `Postgres Chat Memory`, 9 tools) → `If: ¿deriva a stock?`**
  - **Razón**: la respuesta del modelo puede ser texto normal, el sentinel
    `NO_RESPONDER` (pipeline 10) o el sentinel `DERIVAR_STOCK` (pipeline 7)
    — hay que enrutar el segundo caso antes de responder.
  - **Lógica**: el `AI Agent` decide libremente entre los 10 pipelines del
    `systemMessage`, llamando a 0 o más de las 9 tools conectadas.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `$json.output == 'DERIVAR_STOCK'` | `If: ¿Ya pasó por stock?` |
| Output 1 (false) | cualquier otro texto (incluido `NO_RESPONDER`) | `No Operation, do nothing` |

### Derivación a Stock desde el Asesor (camino de respaldo)

- **`If: ¿deriva a stock?` → `If: ¿Ya pasó por stock?`** (rama true)
  - **Razón**: cortar la ida y vuelta: si el mensaje ya vino de Stock, no se
    le vuelve a mandar.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `$('Preparar Asesor').item.json.vino_de_stock` | `Mensaje fijo` |
| Output 1 (false) | el mensaje no pasó por Stock | `Call 'Stock'` |

- **`If: ¿Ya pasó por stock?` → `Call 'Stock'`** (rama false)
  - **Razón**: el clasificador dijo agenda pero el Asesor ve un pedido de
    stock explícito (ej. un mensaje mixto con una rotura).
  - **Lógica**: reenvía el `chatInput` **original** (no `DERIVAR_STOCK`) al
    sub-workflow "Stock", leído por nombre de nodo del trigger. Envía el mismo
    contrato de seis inputs que `Call 'Stock'2`, incluido `contextoTemporal`:
    `={{ $('When Executed by Another Workflow').item.json.contextoTemporal }}`.
    `idioma` en ambas llamadas: `={{ $('When Executed by Another Workflow').item.json.idioma }}` (string; escalón 4b, 2026-11-10). Conexiones sin cambios.

- **`Call 'Stock'` → `If: ¿Stock lo devuelve?1`**
  - **Razón**: el Asesor ya habló; si Stock tampoco lo toma, sale el
    mensaje fijo. Como máximo hay 3 llamadas a agentes grandes por mensaje.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `output` == `DERIVAR_ASESOR` | `Mensaje fijo1` |
| Output 1 (false) | respuesta normal o `NO_RESPONDER` | `No Operation, do nothing1` |

- **`If: ¿deriva a stock?` → `No Operation, do nothing`** (rama false)
  - **Razón**: nodo terminal explícito para que el workflow no tire "The
    workflow did not return a response" en el caso normal (bug real
    corregido — ver `16-if-deriva-a-stock.md`).
  - **Lógica**: ninguna, pasa el ítem tal cual.

## Estado actual del flujo

- **Implementados**: los 31 nodos, activo y en producción (id
  `ATCmt3cnHKezcwZw`).
- **En desarrollo**: ninguno.
- **Pendientes**:
  - Banco del Asesor `low` contra `high` (`today's plan/modelo-por-agente.md`,
    `## Banco del Asesor: low contra high`), planificado, sin armar.
  - `Call 'Agendar turno (dentista)'` sin `description` propia — ver "A
    confirmar con Dueño".

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Consultar agenda propia'` | Consultar agenda propia (`OiYh8KSPIoyxcnIX`) | Traer los turnos vigentes del dentista |
| `Call 'Bloquear horario'` | Bloquear horario (`pysarHA4RAN2DVit`) | Bloquear un rango de fecha(s)/hora(s) |
| `Call 'Cancelar turno (dentista)'` | Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`) | Cancelar el turno de un paciente |
| `Call 'Reagendar turno (dentista)'` | Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`) | Reagendar el turno de un paciente |
| `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`) | Chequear horarios libres |
| `Call 'Consultar bloqueos propios'` | Consultar bloqueos propios (`939oGHOgnuYil45K`) | Traer bloqueos vigentes del dentista |
| `Call 'Buscar paciente por nombre'` | Buscar paciente por nombre (`Tg36zktXWXiLjkjT`) | Resolver `cliente_id` por nombre |
| `Call 'Agendar turno (dentista)'` | Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`) | Agendar un turno nuevo |
| `Call 'Consultar turnos afectados por bloqueo'` | Consultar turnos afectados por bloqueo (`PNAjDFEmBDfemoZP`) | Preview de a quién afecta un bloqueo |
| `Call 'Stock'2` | Stock (`p3z8kXAtFMURi26C`) | Camino directo: el clasificador dijo stock |
| `Call 'Stock'` | Stock (`p3z8kXAtFMURi26C`) | Camino de respaldo: el Asesor contestó `DERIVAR_STOCK` |

## Historial de cambios

- 2026-08-09/11: workflow creado (Fase 1 del "plan maestro Asesor
  Dentista"), 12 nodos, 5 tools.
- 2026-09-06 (`today's plan/modelo-por-agente.md`): modelo a `gpt-5.6-terra`.
- 2026-09-16 (`agenda-dentista-y-preview-afectados.md` +
  `control-de-stock.md`, paso 16): agregados `Traer agenda del dentista`,
  `Edit Fields`, 4 tools nuevas, `If: ¿deriva a stock?`, `Call 'Stock'`,
  `No Operation, do nothing` — 18 nodos, 9 tools.
- 2026-09-2x (`plan maestro de mejora/cobertura-parcial-bloqueo.md`):
  pipeline 3 reescrito para cobertura parcial de bloqueos.
- 2026-09-23 (v23 del prompt, decisión 36): pipeline 7 extendido para
  "agregar un insumo nuevo" — sin pegar en n8n a la fecha de esta nota.
- 2026-09-24 (L5, operación `documentacion-flujos.md`): índice reescrito
  completo en `index/3-Dentista/`, a partir de las 18 notas verificadas
  contra n8n (updatedAt 2026-09-23T15:05:14.818Z).
- 2026-09-28 (L11): revisado contra n8n (`updatedAt` 2026-09-28T20:27:48.537Z): 18/18 nodos y las mismas conexiones (6 main + 11 IA); las 10 llamadas a otros workflows no cambiaron. El `systemMessage` del `AI Agent` ya está en la v23 (pipeline 7 con "agregar un insumo nuevo"): se quitó el pendiente de pegarla. Documentación de Stock: `nodos/7-Stock/Stock/` e `index/7-Stock/Stock.md`.
- 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 4): el Asesor deja de hacer de cartero. 13 nodos nuevos (`Último mensaje del bot`, `Clasificador`, `OpenAI Chat Model1`, `If: ¿Es stock?`, `Call 'Stock'2`, `If: ¿Stock lo devuelve?`, `No Operation, do nothing2`, `Preparar Asesor`, `If: ¿Ya pasó por stock?`, `Mensaje fijo`, `If: ¿Stock lo devuelve?1`, `Mensaje fijo1`, `No Operation, do nothing1`). Escalones 0 y 1: credencial `OpenAI Agente rosario` y `promptCacheKey: asesor`.
- 2026-10-01: prompt v24 pegado. Revisado contra n8n (`updatedAt` 2026-10-01T17:45:56.401Z, versión activa): 31/31 nodos; 19 conexiones main (+12 IA: 9 tools, memoria y 2 modelos). Notas 19-31 nuevas; 03, 04, 05, 16, 17 y 18 actualizadas.
- 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): prompt v25 (paso nuevo al final de los pipelines 4 y 5 para `motivo: "turno_no_encontrado"`). Revisado contra n8n (`updatedAt` 2026-10-02T23:57:31.455Z): conexiones sin cambios (19 main + 12 IA).

- 2026-10-03 (Ronda 1 de `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`): los dos
  Call Stock pasan `contextoTemporal` desde el trigger original. Versión
  publicada `0adcbe59-e4bf-477f-a27d-13dad190e40e`, igual al borrador,
  leída con `n8n-nativo`; `updatedAt: 2026-10-03T21:17:05.584Z`.
  Las conexiones y los workflows llamados no cambiaron.

## Mantenimiento de listas de compra y corrección del Clasificador

Versión publicada `9c00d238-9ab7-4147-91ba-83e427598553`, igual al borrador; `updatedAt: 2026-10-14T22:58:07.724Z`.
Se mantuvieron todas las conexiones. Traer agenda del dentista agrega lista_pendiente; Edit Fields lo conserva como booleano; Clasificador agrega el dato y las respuestas a listas pendientes. El cambio publicado el 14/10 exige además «Turnos sin marcar: no» para usar una lista pendiente como respaldo cuando el último mensaje no explica una respuesta corta. Preserva el cierre de día y permite el «sí» a la lista enviada por el cron. Texto completo, versión y evidencia del banco en `nodos/3-Dentista/Asesor dentista/20-clasificador.md`.
