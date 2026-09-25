# Índice del flujo: Limpieza - Purgar memoria n8n_chat_histories

## Visión global

Workflow de mantenimiento periódico (`Limpieza - Purgar memoria
n8n_chat_histories`, id n8n `JEBhk4uylKdWfKNZ`) que mantiene cada sesión de
`n8n_chat_histories` (memoria real del `AI Agent` de "Cerebro del agente",
vía el nodo `Postgres Chat Memory`) por debajo de 25 mensajes. Corre solo,
cada 1 hora, sin intervención de ningún flujo de conversación. Nació para
resolver el error 400 de OpenAI (`messages with role 'tool' must be a
response to a preceeding message with 'tool_calls'`) que aparecía cuando la
ventana de contexto cortaba justo en medio de un par `tool_calls`/`tool`:
por eso no borra por conteo fijo, sino que calcula un "corte seguro" que
nunca deja un mensaje `tool` huérfano.

## Nodos principales

- `01-schedule-trigger.md` → dispara la corrida cada 1 hora.
- `02-sesiones-a-purgar.md` → detecta sesiones con más de 25 mensajes.
- `03-loop-sesiones.md` → procesa una sesión a la vez.
- `04-traer-mensajes-de-la-sesion.md` → trae todos los mensajes de la sesión actual, en orden de inserción.
- `05-calcular-corte-seguro.md` → calcula hasta qué `id` se puede borrar sin dejar un `tool` huérfano.
- `06-purgar-mensajes-viejos.md` → borra los mensajes anteriores al corte seguro.

## Conexiones y lógica

### Disparo y detección

- **`Schedule Trigger` → `Sesiones a purgar`**
  - **Razón**: arranca el ciclo cada hora, sin depender de ningún evento
    externo.
  - **Lógica**: sin condición — dispara siempre.

- **`Sesiones a purgar` → `Loop sesiones`**
  - **Razón**: solo interesa procesar sesiones que superaron el umbral de
    riesgo (25 mensajes, igual al `contextWindowLength` del `Postgres Chat
    Memory` de "Cerebro del agente"), no todas las sesiones existentes.
  - **Lógica**: `SELECT session_id, COUNT(*) AS cantidad FROM
    n8n_chat_histories GROUP BY session_id HAVING COUNT(*) > 25`.

### Loop por sesión

- **`Loop sesiones` → `Traer mensajes de la sesión`**
  - **Razón**: procesar una sesión a la vez evita mezclar el cálculo de
    corte seguro de sesiones distintas.
  - **Lógica**: `SplitInBatches` (batch size 1), salida 1 (item actual)
    mientras queden sesiones sin procesar.

  | Rama / output | Condición | Nodo destino |
  |---|---|---|
  | Output 0 (loop done) | ya no quedan sesiones sin procesar | sin conexión (fin del workflow) |
  | Output 1 (item actual) | queda al menos una sesión sin procesar | `Traer mensajes de la sesión` |

- **`Traer mensajes de la sesión` → `Calcular corte seguro`**
  - **Razón**: el cálculo de corte necesita ver la secuencia completa de
    mensajes de la sesión, ordenada por `id`, para poder avanzar el punto
    de corte si cae en medio de un mensaje `tool`.
  - **Lógica**: `SELECT id, message FROM n8n_chat_histories WHERE
    session_id = $1 ORDER BY id ASC`.

- **`Calcular corte seguro` → `Purgar mensajes viejos`**
  - **Razón**: es el corazón del flujo — decide hasta dónde se puede purgar
    sin romper la integridad de un par `assistant(tool_calls)`/`tool`, la
    causa raíz del bug original.
  - **Lógica**: `KEEP_TARGET = 15`; si la sesión tiene 15 mensajes o menos
    no purga (`return []`); si no, calcula `cutIndex = rows.length - 15` y
    avanza mientras el mensaje en ese índice sea `type === 'tool'`; si no
    encuentra corte seguro dentro del margen, tampoco purga esa vuelta.

- **`Purgar mensajes viejos` → `Loop sesiones`**
  - **Razón**: cierra el ciclo, mismo patrón que `Purgar mensajes crudos`
    en "Limpieza - Resumir y purgar mensajes_historial".
  - **Lógica**: `DELETE FROM n8n_chat_histories WHERE session_id = $1 AND
    id < $2`. Si `Calcular corte seguro` no devuelve ítem esa vuelta, este
    nodo no se ejecuta y **no vuelve nada a `Loop sesiones`**: la corrida
    termina ahí, no sigue con la sesión siguiente
    (`today's plan/hallazgos-auditoria-final.md`, tema 13a).

## Estado actual del flujo

- **Implementados**: los 6 nodos, activo en producción desde 2026-08-07.
- **En desarrollo**: ninguno.
- **Pendientes**:
  - No resuelve el caso límite de una sesión que supera el umbral *entre*
    dos corridas del trigger — ver nota 06.
  - Si `Calcular corte seguro` no encuentra un corte seguro para una sesión,
    la corrida entera termina ahí y las sesiones siguientes de esa vuelta no
    se purgan (`today's plan/hallazgos-auditoria-final.md`, tema 13a).

## Historial de cambios

- 2026-08-07 — Creación del flujo completo (6 nodos), corriendo cada 10
  minutos.
- Fecha no registrada (entre 2026-08-07 y 2026-08-29, `updatedAt` del
  workflow 2026-08-29T15:13:21.797Z) — el intervalo del `Schedule Trigger`
  se cambió de cada 10 minutos a cada 1 hora, sin registro en ningún plan
  del repo.
- 2026-09-24 (L8) — primera documentación completa (6 notas de nodo, este
  índice). La documentación archivada (`Archivo/Limpieza de memoria/`)
  describía el intervalo de 10 minutos, ya desactualizado — corregido contra
  n8n (ver "Discrepancias" del node-list).
- 2026-09-25 (L9b) — corregido el comportamiento con 0 ítems de `Calcular
  corte seguro`: la corrida termina ahí (no sigue con la sesión siguiente
  como decía este índice antes).
