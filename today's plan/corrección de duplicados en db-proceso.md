# Proceso de investigación — 2026-08-16

### 1. Reutilizar la fila `error` existente, no una tool nueva de reintento
Fuente: `today's plan/latest.md` (decisión 4 y contexto de la sección
"Sincronizar turno con Calendar") — confirma que `estado='error'` ya
excluye la fila de `Revalidar slot libre`, y que el diseño del proyecto ya
había optado por estado en DB en vez de memoria del LLM en la Fase 3 de
renegociación (`renegociaciones_activas`, ver handoff 2026-08-11).
Confirmado con `mcp__supabase__execute_sql` sobre `turnos` (16 filas
`error` para `cliente_id=13`, varias con fecha/hora/dentista/tratamiento
idénticos — ids 58-61, 62-64 entre otros).

### 2. Descartado: completar/activar "Limpieza de turnos sin calendario"
Fuente: `mcp__n8n-mcp__n8n_list_workflows` para ubicar el workflow
(`o7DqMpzd02H9Fklp`, "Limpieza de turnos sin calendario", `active: false`)
y `mcp__n8n-mcp__n8n_get_workflow` (modo `full`) sobre ese id — confirmó
que son solo 2 nodos (`Schedule Trigger` cada 15 min + un `Postgres
executeQuery` que busca `estado='confirmado' AND google_event_id IS NULL`)
sin ninguna conexión de salida, y que la query ya no calza con el diseño
actual (los turnos fallidos hoy pasan a `estado='error'`, no se quedan en
`confirmado` sin evento). El descarte del enfoque de reconciliación por
cron ya estaba documentado en `today's plan/latest.md`, sección "Alcance"
("Explícitamente fuera de esta etapa... reconciliación por cron").

### 3. Sin lógica extra para el caso `google_event_id` ya cargado
Fuente: `mcp__n8n-mcp__n8n_get_workflow` (modo `structure`) sobre
"Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`) — confirmó el nodo
`¿tiene google_event_id? (confirmado)` que ya rama entre `Actualizar
evento` (PATCH) y la ruta de creación nueva (`Buscar nombre del
paciente` → ... → `Crear turno en Google Calendar1`, POST) según ese
campo.

Nota aparte investigada en la misma sesión: se encontró el turno `id=64`
con `estado='error'` pero `google_event_id` cargado. Se revisó la
ejecución real con `mcp__n8n-mcp__n8n_executions` (`get`, id `4584`, modo
`filtered` sobre `Call 'Sincronizar turno con Calendar'`/`¿Sync
exitosa?`/`Marcar turno con error de sync`) — el sub-workflow devolvió
`sync_exitosa: false` en esa ejecución real, pese a que la fila terminó
con `google_event_id` cargado. Dueño confirmó por chat que fue un
reintento manual suyo en la UI de n8n durante una prueba (no ocurre así
en producción), cerrando el hallazgo sin acción pendiente.

### 4. Nodo de fusión antes de llamar a "Sincronizar turno con Calendar"
Fuente: `mcp__n8n-mcp__n8n_get_workflow` (modo `filtered`, nodeNames
`["Insertar turno", "Revalidar slot libre", "Agendar turno"]`) sobre
"Agendar turno" (`mzjO31ZGj9opz0d4`) — confirmó que `Marcar turno con
error de sync` usa `Query Replacement: {{ [$('Insertar turno').item.json.id] }}`,
una referencia nombrada al nodo de insert, que se rompería si el camino
real de ejecución pasa por una fila reutilizada en vez de por ese insert.

### 5. Plan separado del plan abierto de retry/rollback de sync
Fuente: pedido explícito de Dueño en el chat ("llamalo 'corrección de
duplicados en db'"), y `today's plan/latest.md` ya abierto con paso 5, 6,
7, 9, 11 pendientes (retry/rollback de sync Calendar/DB) — se mantiene
intacto, sin mezclar.

### 6. Limpieza de los duplicados de prueba, aparte y opcional
Fuente: `mcp__supabase__execute_sql` sobre `turnos` — confirmó que las 16
filas `error` duplicadas corresponden todas a `cliente_id=13`. Handoff
2026-08-08 documenta que el MCP de Supabase de este proyecto es de solo
lectura (Dueño corre el SQL a mano en el SQL Editor), así que cualquier
`DELETE` queda para que Dueño lo ejecute si decide hacerlo.
