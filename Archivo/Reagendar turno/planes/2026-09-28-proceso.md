# Proceso de investigación — zona horaria (2026-09-23)

Relevamiento: `n8n_list_workflows` (66 workflows; 39 del sistema activo) y
`n8n_get_workflow` en modo `full` de cada uno, en dos lotes, más una segunda
pasada sobre los 6 que Dueño creó o editó mientras se auditaba (`Generar lista
de compras`, `Generar lista de compra`, `Consultar stock`, `Sincronizar
pantalla de stock`, `Ajustar stock`, `Stock`). En cada uno se miró: tipo de
trigger, `settings.timezone`, y uso de `now()`, `CURRENT_DATE`, `AT TIME ZONE`,
`$now`, `DateTime`, `new Date()`, `.toLocal()`.

### 1. La zona horaria se cambia en toda la instancia de n8n, no workflow por workflow

Fuente:
- Zona real de la instancia: `n8n_executions` get 9346 (Recepción anterior,
  2026-09-23 23:09 UTC), nodo `Edit Fields`, campo `created_at` =
  `2026-09-23T19:09:15.940-04:00`. La expresión es
  `$('Webhook').item.json.body.created_at.toDateTime().toLocal().toISO()` y el
  workflow no tiene `settings.timezone`, así que `.toLocal()` usa la zona de la
  instancia: `-04:00` en septiembre = America/New_York (default de fábrica de
  `GENERIC_TIMEZONE`).
- Crons sin `settings.timezone` y con hora fija: `Actualizar planilla de
  stock` (07:00), `Barrido de turnos sin confirmar` (06:00), `Enviar recuento`
  (07:00). Los tres inactivos.
- Crons con `settings.timezone = America/Argentina/Buenos_Aires`: `Limpieza -
  Resumir y purgar mensajes_historial` (03:00), `Enviar cierre de día`
  (20:00), `Preguntar por turno terminado` (`*/15 8-21 * * *`), `Generar lista
  de compra` (09:00).
- Sin dependencia de Nueva York al cambiar: los Code que calculan hora usan
  zona explícita (`Cerebro del agente` y `Renegociación de turno`:
  `toLocaleDateString('es-AR', { timeZone: 'America/Argentina/Buenos_Aires' })`;
  `Sincronizar pantalla de stock`: `DateTime.now().setZone(...)`). No se
  encontró `$now`/`$today` sin zona en ningún workflow del sistema activo.
- Antecedente del duplicado que perdió la zona: handoff, entrada "sesión 20"
  (`Preguntar por turno terminado`).
- `TZ` se suma a `GENERIC_TIMEZONE` porque `GENERIC_TIMEZONE` rige los crons y
  las expresiones de n8n, y `TZ` rige el proceso de Node (`new Date()` sin zona
  en nodos Code).

### 2. Las consultas se corrigen con el mismo arreglo que ya usa el resto del proyecto

Fuente:
- Supabase (conector claude.ai, proyecto `<SUPABASE_PROJECT_REF>`):
  `current_setting('TimeZone')` = `UTC`; `pg_settings.TimeZone` = `UTC`; sin
  overrides de zona por rol ni por base en `pg_db_role_setting`. `turnos.fecha`
  es `date` y `turnos.hora_inicio` es `time without time zone`, así que
  `fecha + hora_inicio` es un `timestamp` sin zona; al compararlo con `now()`
  (`timestamptz`) Postgres lo interpreta en la zona de la sesión (UTC).
- Prueba de solo lectura (2026-09-24 02:50 UTC = 23:50 {{CIUDAD}}):
  `CURRENT_DATE` = 2026-09-24 vs. hoy {{CIUDAD}} = 2026-09-23; bloqueos vigentes
  con la consulta vieja = 1, con la nueva = 2. Turno 2026-09-23 15:00
  consultado a las 13:00 {{CIUDAD}} (16:00 UTC): vieja = `false` (ya pasó),
  nueva = `true` (vigente). Turnos confirmados vigentes: 3 con las dos (a esa
  hora no había ningún turno en la franja de 3 horas).
- Las 5 consultas, con el nombre exacto del nodo, leídas con
  `n8n_get_workflow` modo `full`: `Traer turno` (×2), `Turnos agendados del
  dentista`, `Turnos agendados del paciente`, `Bloqueos activos del dentista`.
- Los 7 flujos que ya usan `AT TIME ZONE 'America/Argentina/Buenos_Aires'`
  salieron del mismo relevamiento.
- `now()` que no se corrige porque compara `timestamptz` contra
  `timestamptz` (no depende de la zona): `updated_at = now()` en varios,
  `created_at > now() - interval ...` en `Enviar recuento`, `Cerebro del
  agente` y `Consultar turnos pendientes de cierre`.

### 3. Lo que no se toca

Fuente:
- `Vencer renegociaciones`: `scheduleTrigger` con `interval: hours`, consulta
  con `(now() AT TIME ZONE ...)`. `Limpieza - Purgar memoria`: cada hora,
  purga por cantidad de mensajes, no por fecha.
- `Recepción anterior`: el `created_at` convertido solo llega hasta el campo
  `timestamp` de `Mensaje Audio1`/`Merge` (ejecución 9346, modo `preview`);
  `Unir mensajes` no lo pasa al Cerebro. Mismo offset en todos los mensajes →
  el orden no cambia.
- `-03:00` fijo: `Sincronizar turno con Calendar` y `Bloquear horario`, en el
  `dateTime` que se manda a Google Calendar.
- Coordinación con el Plan Omega: `today's plan/plan-omega.md`, punto 2.2 y
  verificación 0.2 (`Consultar mis turnos`).
