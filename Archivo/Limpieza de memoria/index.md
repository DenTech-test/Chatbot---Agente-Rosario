# Índice del flujo: Limpieza de memoria

## Visión global

Workflow de mantenimiento periódico que purga la tabla `n8n_chat_histories`
(memoria real que usa el nodo `Postgres Chat Memory` del `AI Agent` en
"Cerebro del agente") para que ninguna sesión activa acumule más mensajes
que la ventana de contexto (`Context Window Length: 25`). Corre solo
(Schedule Trigger cada 10 minutos), sin intervención de ningún flujo de
conversación — no recibe ni devuelve nada a "Cerebro del agente" ni a
"Recepción de mensajes". Nace de un bug real: la ventana de 25 mensajes
podía empezar justo en un mensaje `role: tool`, sin su `assistant` con
`tool_calls` precedente, lo que OpenAI rechazaba con un error 400.

## Nodos principales

- `01-schedule-trigger.md` → dispara la purga cada 10 minutos.
- `02-sesiones-a-purgar.md` → detecta sesiones con más de 25 mensajes.
- `03-loop-sesiones.md` → procesa una sesión a la vez.
- `04-traer-mensajes-de-la-sesion.md` → trae todos los mensajes de la sesión actual, ordenados por `id`.
- `05-calcular-corte-seguro.md` → calcula el punto de corte que no deja un mensaje `tool` huérfano.
- `06-purgar-mensajes-viejos.md` → borra todo lo anterior al corte seguro.

## Conexiones y lógica

### Disparo y detección

- **`Schedule Trigger` → `Sesiones a purgar`**
  - **Razón**: arranca el ciclo de purga cada 10 minutos, sin depender de
    ningún evento externo.
  - **Lógica**: sin condición — dispara siempre.

- **`Sesiones a purgar` → `Loop sesiones`**
  - **Razón**: solo interesa procesar sesiones que ya superaron el umbral
    de riesgo (25 mensajes, igual al `Context Window Length` de `Postgres
    Chat Memory`).
  - **Lógica**: `SELECT session_id, COUNT(*) FROM n8n_chat_histories GROUP
    BY session_id HAVING COUNT(*) > 25`.

### Loop por sesión

- **`Loop sesiones` → `Traer mensajes de la sesión`**
  - **Razón**: procesar una sesión a la vez evita mezclar datos de
    sesiones distintas en el cálculo de corte.
  - **Lógica**: `SplitInBatches` (batch size 1), salida 1 (item actual)
    mientras queden sesiones sin procesar.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (loop done) | no quedan sesiones sin procesar | sin conexión (fin del workflow) |
| Output 1 (item actual) | queda al menos una sesión sin procesar | `Traer mensajes de la sesión` |

- **`Traer mensajes de la sesión` → `Calcular corte seguro`**
  - **Razón**: el cálculo de corte seguro necesita ver la secuencia
    completa de mensajes de la sesión, no solo los que sobran.
  - **Lógica**: `SELECT id, message FROM n8n_chat_histories WHERE
    session_id = $1 ORDER BY id ASC`.

- **`Calcular corte seguro` → `Purgar mensajes viejos`**
  - **Razón**: es el corazón del fix — evita que la purga corte en medio
    de un par `assistant(tool_calls)` → `tool`, que fue la causa real del
    error 400 original.
  - **Lógica**: corte naive en `rows.length - 15`; si cae en un mensaje
    `type: 'tool'`, avanza hasta el primer mensaje que no lo sea. Sin
    corte seguro dentro del margen → no purga esa vuelta.

- **`Purgar mensajes viejos` → `Loop sesiones`**
  - **Razón**: cierra el ciclo, mismo patrón que `Purgar mensajes crudos`
    en `Limpieza - Resumir y purgar mensajes_historial`.
  - **Lógica**: `DELETE FROM n8n_chat_histories WHERE session_id = $1 AND
    id < $2`. Si `Calcular corte seguro` no devolvió item (nada que
    purgar), este nodo no se ejecuta esa vuelta.

## Estado actual del flujo

- **Implementados**: los 6 nodos, activo en producción desde 2026-08-07.
  Validado con `n8n_validate_workflow` (0 errores, 0 warnings). 63
  ejecuciones consecutivas exitosas confirmadas al 2026-08-07 13:00.
- **En desarrollo**: ninguno.
- **Pendientes**: no resuelto el caso límite de una sesión que supera el
  umbral *entre* dos corridas del Schedule Trigger — ver nota en
  `06-purgar-mensajes-viejos.md`. Si el error 400 reaparece en producción,
  la alternativa (purgar en el momento, al final de cada turno del AI
  Agent) queda para una iteración futura.

## Historial de cambios

- 2026-08-07 — Creación del flujo completo (6 nodos), a partir del plan
  "Purga con corte seguro de la memoria del AI Agent"
  (`today's plan/latest.md` de esa fecha). Documentado (index, notas de
  nodo, node-list) tras confirmar 63 ejecuciones exitosas en producción.
