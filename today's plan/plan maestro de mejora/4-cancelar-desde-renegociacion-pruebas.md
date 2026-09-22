# Plan maestro de mejora — 4. Pruebas pendientes (cancelar desde renegociación)

## Contexto

Retest del documento 4 (`4-cancelar-desde-renegociacion.md`), sacado a su propio
archivo para poder correrlo en tanda con las demás pruebas de la renegociación
sin mezclarlo con el cuerpo del plan.

**El build del doc 4 está terminado y validado** (2026-09-09) — esto es lo único
que queda de ese documento:

| Paso de build | Estado |
|---|---|
| 1 · Migración: `cancelada` en el `CHECK` de `renegociaciones_activas.estado` | ✅ verificado por MCP |
| 2 · Workflow nuevo `Cancelar turno (renegociación)` (`D13joDImr3hO0bnL`), 4 nodos | ✅ `n8n_validate_workflow` limpio (2 "errores" de typeVersion = falso positivo del MCP) |
| 3 · Tool `Call 'Cancelar turno (renegociación)'` en `Renegociación de turno` (`qaIjHARdOqVI2nIt`), inputs `turno_id`/`cliente_id` fijos desde el trigger | ✅ conectada al `AI Agent`, `valid: true` |
| 4 · `prompt-renegociacion-turno.md` v6 (regla 8 de cancelación + guardrail "no afirmes sin herramienta") pegado en el System Message de `qaIjHARdOqVI2nIt` | ✅ pegado por Dueño (idéntico byte a byte a la copia del repo) |

**Precondición (2026-09-09):** los casos 1 y 2 son **multi-turno** (el agente
confirma, y recién con el "sí" del paciente —2º mensaje— llama a la
herramienta). Eso necesita que esté aplicado
`today's plan/plan maestro de mejora/ruteo-renegociacion-multiturno.md` (quitar
la condición `en_espera_primera_respuesta` del `If` del Cerebro): sin eso, el
"sí" cae en el `AI Agent` normal y el wrapper `D13joDImr3hO0bnL` queda
inalcanzable por el flujo real de mensajes. Con ese cambio en n8n, los casos 1-3
y 5 se corren end-to-end sin tocar SQL a mano. El caso 4 además cruza con el
barrido de `renegociacion-vencida.md` (activar `Lrwhqj6rgUkI7zDc`).

## Cómo se corre

Escenario base: Dueño crea un turno de prueba futuro para el dentista 9 con un
cliente de prueba, y bloquea ese día haciéndose pasar por el dentista (su
script) → la cascada crea la renegociación `pendiente` y le manda el mensaje de
apertura al paciente de prueba. Instancia única PROD.

Cruces: `n8n_executions` sobre `qaIjHARdOqVI2nIt`, `D13joDImr3hO0bnL` (wrapper),
`PG4C3sSwatVgIMjx` ("Cancelar turno"), `EiYAShjmkhLNSSpj` ("Sincronizar turno
con Calendar"), `5ap95dap1xBGUVTw` (Cerebro); SQL sobre `renegociaciones_activas`
y `turnos`.

## Casos

- ⬜ **1. Cancelación explícita durante la renegociación.** Como el paciente de
  prueba, responder al mensaje de apertura con "no voy a poder ir, cancelá" (sin
  pedir otra fecha) → el agente confirma una vez ("¿te lo cancelo entonces?"),
  con el "sí" llama a `Call 'Cancelar turno (renegociación)'`, y recién ahí
  confirma que quedó cancelado. **Verificar:** turno en `cancelado` (Supabase) +
  evento de Google Calendar borrado; fila de `renegociaciones_activas` en
  `cancelada`; `n8n_executions`: "Renegociación de turno" → "Cancelar turno
  (renegociación)" → "Cancelar turno" → "Sincronizar turno con Calendar", todas
  `success`.

- ⬜ **2. No afirma sin ejecutar (guardrail).** Forzar que el wrapper falle
  (cortar la credencial Postgres un momento, o `WHERE id = -1` temporal en
  `Cerrar renegociación (cancelada)`) → el agente **no** dice "quedó cancelado";
  se disculpa por un problema y no inventa el cierre. `n8n_executions`: el nodo
  tool en `error`, la fila sigue `pendiente`, el turno sigue `confirmado`.
  Revertir el forzado.

- ⬜ **3. Regresión: reagendo normal.** El paciente negocia y acepta un horario →
  `Call 'Reagendar turno'` como siempre, la fila queda `resuelta` (no
  `cancelada`), turno movido. La tool de cancelar no se toca.

- ⬜ **4. Regresión: el barrido.** Con `cancelada` en el `CHECK`, correr "Vencer
  renegociaciones" (`Lrwhqj6rgUkI7zDc`, de `renegociacion-vencida.md`) → su
  `WHERE estado = 'pendiente'` ignora las filas `cancelada`, no las toca.
  *(Requiere activar ese workflow — se corre junto con el retest de
  `renegociacion-vencida.md`.)*

- ⬜ **5. Enrutamiento tras cancelar.** Con la fila en `cancelada`, el paciente de
  prueba escribe "hola, quiero sacar un turno nuevo" → lo atiende el `AI Agent`
  **normal** del Cerebro (no "Renegociación de turno"). `n8n_executions` de
  `5ap95dap1xBGUVTw`: sin `Call 'Renegociación de turno'` en ese turno.

- ✅ **6. Fila `id 16` (paso 0 del doc 4).** Ya resuelto — la fila se borró el
  2026-09-08 (`DELETE ... WHERE id = 16`) y `renegociaciones_activas` quedó
  vacía. No hay fila vieja secuestrando mensajes. Nada que probar.

- ⬜ **7. Validación estructural.** `n8n_validate_workflow` sobre `qaIjHARdOqVI2nIt`
  y `D13joDImr3hO0bnL` en verde; sin ejecuciones `status: error` nuevas en
  ninguno de los dos.

## Al terminar

Con los casos 1-5 y 7 en ✅: cerrar el doc 4 según los pasos 6-7 del "Flujo de
trabajo" de `AGENTS.md` — notas de nodo (`nodos/nodos-Renegociación de turno/`:
la tool nueva + los 4 del wrapper), `index/index-Renegociación de turno.md`,
`resultados esperados/Acciones esperadas del agente.md` si corresponde, estado en
`_LEEME.md`, y recién ahí archivar en `Archivo/Renegociación de turno/planes/`.
