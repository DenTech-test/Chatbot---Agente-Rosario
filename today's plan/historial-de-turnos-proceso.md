# Proceso de investigación — 2026-09-21

Bitácora de qué se consultó para cada decisión de `historial-de-turnos.md`.
Mismo orden y títulos.

## Origen del plan

Salió de una conversación con Dueño (2026-09-20/21) sobre estadísticas de la
clínica, a partir del paso 34b del plan de stock (confirmar un turno apenas
termina). Dueño planteó que el ausentismo ya se iba a medir gracias al cierre
de día, y que para las otras métricas "capaz habría que crear las mediciones
primero". Claude lo verificó contra la base antes de opinar, y eso cambió el
diagnóstico: cancelados y agendados ya se pueden contar; lo que falta es el
*quién* y el *cuándo*, y los reagendamientos directamente no se guardan.

Dueño decidió: aplicar ahora, mientras los turnos son de prueba, y que las
estadísticas vivan en el panel central, no en WhatsApp.

Consultas en vivo, MCP de Supabase por el conector de claude.ai (proyecto
`<SUPABASE_PROJECT_REF>`):

- `information_schema.columns` de `turnos`: 13 columnas (`id`, `cliente_id`,
  `dentista_id`, `tratamiento_id`, `fecha`, `hora_inicio`, `hora_fin`,
  `estado`, `google_event_id`, `recordatorio_24h_enviado`,
  `recordatorio_2h_enviado`, `created_at`, `updated_at`). Ninguna de historia.
- `GROUP BY estado`: `confirmado` 26 (7 con `updated_at > created_at`),
  `cancelado` 8, `error` 1. **Cero `reagendado`**, aunque el CHECK lo permite.
  Es la evidencia de que reagendar actualiza la fila en su lugar.
- Listado de tablas de `public`: 15, ninguna de historial ni auditoría.
  `renegociaciones_activas` sí guarda eventos (motivo, estado, fechas), pero
  solo de renegociaciones.
- `pg_trigger` sobre `turnos`: **ningún trigger**. `updated_at` lo escriben los
  workflows a mano.
- Dueño de `turnos`: `postgres`. `n8n_app` tiene `UPDATE` sobre la tabla.
- 6 turnos con fecha futura, todos de prueba (memoria
  `project_turnos_son_de_prueba`).

### 1. Se mide en la base, no en n8n

Fuente: la ausencia de triggers (arriba) y la lista de workflows que escriben
en `turnos` del paso 11 de `control-de-stock.md` (13 consultas en 12 workflows,
revisadas por n8n-mcp el 2026-09-14), más `Registrar cierre de día`
(`fsXcGxrDrZO6IbQS`, paso 32).

El argumento de la arquitectura sale de
`futuras mejoras/historial-clinico-dashboard-y-asesor.md`, sección
"Arquitectura acordada (2026-08-11)": el dashboard y n8n son dos clientes
independientes de la misma fuente de verdad en Supabase. Un trigger es la
única forma de medir que no depende de ninguno de los dos.

Decisión técnica sin `AskUserQuestion`: es el patrón estándar de auditoría y
la alternativa (registrar en cada workflow) tiene un modo de falla conocido y
silencioso.

### 2. El registro nunca puede romper un turno

Fuente: memoria `project_patron_error_no_capturado_tira_respuesta` (un fallo
en una cadena accesoria tiró abajo la respuesta principal). El mecanismo es el
bloque `BEGIN … EXCEPTION WHEN OTHERS` de PL/pgSQL, que abre un
sub-transacción: si el `INSERT` del evento falla, se revierte solo eso y el
`UPDATE` del turno sigue.

`SECURITY DEFINER` + `SET search_path = public`: evita tener que dar a
`n8n_app` permisos sobre la tabla y la secuencia nuevas. El handoff del
2026-09-15 registra que el `GRANT USAGE` de secuencia faltó en 7 tablas y rompió
el primer `INSERT` (`permission denied for sequence movimientos_stock_id_seq`).

### 3. Solo se registra lo que cambia algo para las estadísticas

Fuente: esquema de `turnos` (arriba). Los flags `recordatorio_24h_enviado` y
`recordatorio_2h_enviado` los escriben los crons de recordatorio en cada turno;
`google_event_id` lo escribe `Sincronizar turno con Calendar`
(`EiYAShjmkhLNSSpj`). Ninguno cambia nada que una estadística cuente.

Se incluyó `dentista_id` como disparador de "reprogramado" porque un turno
puede pasar de un dentista a otro del mismo consultorio.

### 4. Cada cambio dice quién lo hizo

Fuente: razonamiento sobre los workflows. `Cancelar turno` y `Cancelar turno
(dentista)` hacen el mismo `UPDATE … SET estado = 'cancelado'`; la base no
tiene forma de distinguirlos.

**Alternativa descartada**: una variable de sesión (`set_config('app.actor',
…, true)` antes del `UPDATE`). Necesita que las dos sentencias corran en la
misma transacción, y las consultas de n8n que usan parámetros (`$1`) van por
el protocolo extendido de Postgres, que no admite varias sentencias en una
sola llamada. Una columna es explícita y funciona en cualquier nodo.

El vaciado de la columna después de cada cambio evita el error de atribución
por valor viejo. Es lo que obliga a que el trigger sea `BEFORE`: un trigger
`AFTER` no puede modificar la fila.

El efecto sobre el ausentismo responde al sesgo que Claude le marcó a Dueño en
la conversación: la decisión 8 de `control-de-stock.md` descuenta y marca
`atendido` los turnos sin contestar, así que "atendido" no significa "vino".

### 5. El historial sobrevive aunque se borre el turno

Fuente: práctica estándar de tablas de auditoría. El motivo técnico: el evento
`creado` se inserta dentro de un trigger `BEFORE INSERT`, cuando la fila del
turno todavía no existe. Una FK inmediata falla al final de esa sentencia; una
FK `DEFERRABLE` funcionaría, pero su falla ocurre al confirmar la transacción,
fuera del bloque `EXCEPTION`, y tiraría abajo el turno — lo contrario de la
decisión 2.

Consecuencia anotada: al purgar turnos de prueba hay que borrar también sus
eventos a mano (no hay `ON DELETE CASCADE`).
