# Índice del flujo: Asesor dentista

## Visión global

Le da a los dentistas (`rol = dentista`) su propio agente por WhatsApp,
separado del que atiende a pacientes, para consultar agenda/bloqueos,
bloquear horarios (con cascada de renegociación), cancelar/reagendar/
agendar turnos de sus pacientes y consultar o ajustar stock — todo
autorizado por `dentista_id` propio, sin excepción. Lo invoca "Cerebro del
agente" cuando resuelve, por `rol`, que quien escribe es un dentista.
Termina en el mismo pipeline de envío que ya usan los pacientes, salvo
cuando deriva a "Stock" (pipeline 7), que devuelve su propia respuesta.

## Nodos principales

**Preparación del contexto**
- `01-trigger-asesor-dentista.md` → punto de entrada, recibe 6 campos de
  "Cerebro del agente".
- `02-traer-agenda-del-dentista.md` → trae días/horario de atención y si
  tiene turnos pendientes de cierre.
- `03-edit-fields.md` → recompone el ítem completo (10 campos) para el
  `AI Agent`.

**Agente principal**
- `04-ai-agent-asesor-dentista.md` → genera la respuesta (10 pipelines).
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

**Derivación a Stock**
- `16-if-deriva-a-stock.md` → detecta el sentinel `DERIVAR_STOCK`.
- `17-call-stock.md` → reenvía el mensaje original a "Stock".
- `18-no-operation-do-nothing.md` → nodo terminal de la rama normal.

## Conexiones y lógica

### Preparación del contexto

- **`When Executed by Another Workflow` → `Traer agenda del dentista`**
  - **Razón**: el `AI Agent` necesita, además de lo que ya manda "Cerebro
    del agente", los días/horario de atención (para acotar bloqueos de
    rango) y si el dentista tiene turnos terminados sin marcar (para
    derivar a Stock).
  - **Lógica**: `SELECT` a `clientes` por `dentista_id`, con un `EXISTS`
    calculado (`cierre_pendiente`) en la misma query.

- **`Traer agenda del dentista` → `Edit Fields`**
  - **Razón**: el nodo Postgres reemplaza el ítem por el resultado de su
    query — hay que recomponer los 6 campos originales del trigger.
  - **Lógica**: 10 assignments, 6 leídos por nombre de nodo del trigger + 4
    de la query.

- **`Edit Fields` → `AI Agent`**
  - **Razón**: entrega el ítem final de 10 campos al agente.
  - **Lógica**: sin transformación.

### Generación de la respuesta

- **`AI Agent` (+ `OpenAI Chat Model`, `Postgres Chat Memory`, 9 tools) → `If: ¿deriva a stock?`**
  - **Razón**: la respuesta del modelo puede ser texto normal, el sentinel
    `NO_RESPONDER` (pipeline 10) o el sentinel `DERIVAR_STOCK` (pipeline 7)
    — hay que enrutar el segundo caso antes de responder.
  - **Lógica**: el `AI Agent` decide libremente entre los 10 pipelines del
    `systemMessage`, llamando a 0 o más de las 9 tools conectadas.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `$json.output == 'DERIVAR_STOCK'` | `Call 'Stock'` |
| Output 1 (false) | cualquier otro texto (incluido `NO_RESPONDER`) | `No Operation, do nothing` |

### Derivación a Stock

- **`If: ¿deriva a stock?` → `Call 'Stock'`** (rama true)
  - **Razón**: el dentista preguntó por insumos/stock, o avisó asistencia de
    un paciente con turnos pendientes de cierre.
  - **Lógica**: reenvía el `chatInput` **original** (no `DERIVAR_STOCK`) al
    sub-workflow "Stock", leído por nombre de nodo del trigger. Su
    respuesta (`{ output }`) es la respuesta final.

- **`If: ¿deriva a stock?` → `No Operation, do nothing`** (rama false)
  - **Razón**: nodo terminal explícito para que el workflow no tire "The
    workflow did not return a response" en el caso normal (bug real
    corregido — ver `16-if-deriva-a-stock.md`).
  - **Lógica**: ninguna, pasa el ítem tal cual.

## Estado actual del flujo

- **Implementados**: los 18 nodos, activo y en producción (id
  `ATCmt3cnHKezcwZw`).
- **En desarrollo**: ninguno.
- **Pendientes**:
  - `reasoningEffort` real (`low`) vs. lo que registra
    `today's plan/modelo-por-agente.md` (`high`) — ver "A confirmar con
    Dueño".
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
| `Call 'Stock'` | Stock (`p3z8kXAtFMURi26C`) | Derivar consultas/avisos de insumos y asistencia |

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
