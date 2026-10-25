# Proceso de investigación — 2026-09-11

Un ítem por cada decisión de la sección "Decisiones" del plan principal
(`cobertura-parcial-bloqueo.md`), mismo orden y título.

### 1. Insertar solo el tramo que falta, sin tocar el bloqueo existente

Fuente:
- Conversación con Dueño (2026-09-11): confirmó el enfoque "insertar lo que
  falta" sobre "modificar/recrear", explícitamente por el riesgo de tener que
  borrar+crear el evento real de Google Calendar del bloqueo `id=45`.
- `mcp__claude_ai_Supabase__execute_sql` sobre `bloqueos_agenda` (proyecto
  `<SUPABASE_PROJECT_REF>`) → confirmado que `id=45` (dentista 9, 2026-09-17,
  00:00:00–09:00:00) tiene `google_event_id: 95c8a67v3dlphu7v2635no5kkc` —
  evento real, no huérfano, del retest del 2026-09-07.
- `nodos/nodos-Asesor dentista/13-crear-evento-bloque-en-google-calendar.md`
  y `14-guardar-google-event-id-en-bloqueo.md` → confirman el patrón 1:1
  fila-evento ya establecido, sin update/delete implementado — construir esa
  superficie nueva para este bug sería más trabajo que insertar un tramo
  nuevo.

### 2. El gate pasa de "¿hay algún solapamiento?" a "¿el rango pedido quedó 100% cubierto?"

Fuente:
- `mcp__n8n-mcp__n8n_get_workflow` (`pysarHA4RAN2DVit`, mode `structure` y
  `filtered` sobre `Chequear bloqueo existente`, `If: ¿Hay bloqueo
  existente?`, `Bloqueo ya existente`, `Insertar bloqueo`, `Call 'Detectar
  turnos afectados'`) — confirmado contra el workflow real: el nodo `Set`
  `Bloqueo ya existente` y el `onError: continueRegularOutput` en el nodo de
  Calendar ya están aplicados en producción (cambios de
  `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`, confirmado también por
  `flujos afectados/checkpoint-2026-09-06/manifiesto.md` y
  `pickup/handoff/latest.md`). `If: ¿Hay bloqueo existente?` sigue con la
  condición original `$json.id !== undefined`, sin cambios desde el
  2026-08-16.
- Caso real 2026-09-11, reconstruido con `mcp__n8n-mcp__n8n_executions`
  (ejecuciones 8009/8015/8020/8021 de `ATCmt3cnHKezcwZw`/`pysarHA4RAN2DVit`)
  + `mcp__claude_ai_Supabase__execute_sql` (`bloqueos_agenda id=45`,
  `turnos id=92`): Dentista A pide bloquear el 17/09 completo → `Chequear
  bloqueo existente` encuentra `id=45` (solapa 00:00–09:00 con
  00:00–23:59:59 pedido) → `If` → rama `true` → `Bloqueo ya existente` →
  nada se inserta para 09:00–23:59:59, `Call 'Detectar turnos afectados'`
  nunca corre → turno 92 nunca se detecta.

### 3. `Chequear bloqueo existente` no se toca

Fuente:
- `mcp__n8n-mcp__n8n_get_workflow` (mode `filtered`, nodo `Chequear bloqueo
  existente`) → query confirmada exacta:
  ```sql
  SELECT b.id, to_char(b.fecha, 'YYYY-MM-DD') AS fecha, b.hora_inicio, b.hora_fin, b.motivo
  FROM bloqueos_agenda b
  JOIN (...) nuevo ON nuevo.fecha = b.fecha
  WHERE b.dentista_id = $1 AND b.hora_inicio < nuevo.hora_fin AND b.hora_fin > nuevo.hora_inicio
  ORDER BY b.fecha
  ```
  con `alwaysOutputData: true` — ya trae `fecha`/`hora_inicio`/`hora_fin`
  reales de cada bloqueo existente que se solapa, insumo suficiente para la
  resta de intervalos sin ningún cambio de query.

### 4. `Insertar bloqueo` pasa de "una ejecución con `generate_series`" a "una ejecución por tramo"

Fuente:
- `mcp__n8n-mcp__n8n_get_workflow` (mode `filtered`, nodo `Insertar bloqueo`)
  → confirmado que hoy usa `generate_series($2::date, $3::date, ...)` y que
  el Query Replacement lee `$('When Executed by Another Workflow').item...`
  (no `$json` del nodo anterior) — es decir, hoy ignora por completo
  cualquier item que le llegue y siempre repite el rango original completo
  del trigger. Confirma que el nodo necesita reescritura, no solo un ajuste
  de parámetros, para aceptar tramos puntuales por item.
- `nodos/nodos-Asesor dentista/12-buscar-calendario-del-dentista.md` → "n8n
  ejecuta este nodo una vez por cada ítem que le llega" — confirma que el
  patrón "una ejecución por fila" ya es el comportamiento default de los 3
  nodos siguientes de la cadena (Calendar incluido), así que hacer que
  `Insertar bloqueo` también reciba N items en vez de generar N filas
  internamente es consistente con el resto de la cadena, no una excepción.
- Trazado a mano del algoritmo nuevo contra 3 casos (solapamiento simple,
  cobertura total, hueco en el medio con 2 bloqueos existentes) antes de
  cerrar el plan — confirmado que produce los tramos esperados en los tres,
  incluida la fusión de bloqueos que se tocan entre sí.

### 5. Nodo agregador nuevo al final, con un contrato de respuesta explícito

Fuente:
- `mcp__n8n-mcp__n8n_get_workflow` (mode `structure`, `pysarHA4RAN2DVit`) →
  confirmado que `Guardar google_event_id en bloqueo` → `Call 'Detectar
  turnos afectados'` es el final real de la rama `false` (la nota de
  `nodos/nodos-Asesor dentista/14-guardar-google-event-id-en-bloqueo.md`,
  que dice "no conecta a ningún nodo más", está desactualizada — quedó así
  antes de que se conectara la cascada el 2026-08-11).
  `mcp__n8n-mcp__n8n_get_workflow` sobre `QQNHlE4sFH5Lt74l` (mode
  `structure`) → confirmado que el propio terminal de "Detectar turnos
  afectados" es interno a ese sub-workflow (`Loop Over Items` / `Call
  'Renegociación de turno'`), sin ningún campo relacionado a `bloqueos_agenda`
  — es decir, hoy la rama "bloqueo nuevo" no tiene ningún contrato de
  respuesta pensado, es lo que devuelve por accidente el último nodo de otro
  sub-workflow.
- Pedido explícito de esta tarea (mensaje original de Dueño): 3 mensajes
  distintos al dentista según el resultado.
- Corrección aplicada sobre el primer borrador: `hubo_bloqueo_previo` se
  calcula por día (`ocupados.length > 0` dentro del loop de ese día
  puntual), no de forma global sobre todo `existentes` — para que un rango
  multi-día con estados mixtos no marque como "parcial" un día que en
  realidad estaba completamente libre.

### 6. Segundos como unidad interna del cálculo, no minutos

Fuente:
- `mcp__n8n-mcp__n8n_get_workflow` (`O0HPAy2gzbT3uveh`, mode `filtered`, nodo
  `Calcular slots libres`) → código real leído: usa `aMinutos`/`aHoraStr` en
  formato `HH:MM` (sin segundos), consistente con que "Turnos ocupados del
  día" siempre cae en pasos de 15 minutos.
- `nodos/nodos-Asesor dentista/11-insertar-bloqueo.md` y query real de
  `Chequear bloqueo existente`/`Insertar bloqueo` → los defaults del sistema
  son `'00:00:00'`/`'23:59:59'` (con segundos) y la columna es `time` de
  Postgres — confirmado que todo el resto de `bloqueos_agenda` usa
  `HH:MM:SS`, por lo que replicar el patrón de minutos de "Calcular slots
  libres" introduciría una pérdida de precisión nueva en este dominio.

### Prompt v18 (pipeline 3, pasos 6-7)

Fuente:
- Lectura directa de `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`
  (líneas 557-654, versión v17 en el repo, todavía sin pegar en n8n) para
  basar el reemplazo en el texto real vigente, no en la versión v14 que
  todavía corre en el `AI Agent` de n8n (confirmado con
  `mcp__n8n-mcp__n8n_get_workflow` sobre `ATCmt3cnHKezcwZw` que el
  System Message live sigue siendo v14 — v15/v16/v17 están escritas en el
  repo pero bloqueadas por la infraestructura de
  `agenda-dentista-y-preview-afectados.md`). Los pasos 6-7 de la v17 resultaron
  casi idénticos a los de la v14 (el texto ya menciona "extender el bloqueo
  existente" como opción hipotética en el paso 6, sin mecanismo real detrás —
  exactamente el hueco que este plan cierra), así que el reemplazo se escribió
  sobre la base v17 real.
