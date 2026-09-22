# Proceso — Días/horario de atención + preview de turnos afectados

Bitácora de investigación del plan hermano
`agenda-dentista-y-preview-afectados.md`. No se lee por defecto — solo si
Dueño pregunta el porqué de una decisión.

## Diagnóstico (de dónde salió cada afirmación del Contexto)

- **Ejecuciones reales** (`n8n_executions`, PROD `<N8N_HOST>`,
  solo lectura):
  - `7637` (`ATCmt3cnHKezcwZw`): input *"la semana que viene… no voy a poder
    asistir"* → respuesta *"no vas a atender del lunes 14 al domingo 20… ¿El
    lunes y el domingo los bloqueamos completos…?"*. `contextoTemporal`: lunes
    7/09.
  - `7641`: input *"arranca el lunes a primera hora y termina el jueves a las
    9"* → llamó a `Call 'Consultar agenda propia'` y respondió con los 2
    turnos como afectados (martes 15 10:00 + jueves 17 10:00).
  - `7642` (`OiYh8KSPIoyxcnIX` `Consultar agenda propia`): devolvió exactamente
    id 91 (2026-09-15 10:00–11:00 Limpiezas) e id 90 (2026-09-17 10:00–10:30
    Blanqueamientos), ambos `paciente: Dueño`, con `dia_semana` calculado.
  - `7648`: input "si" → `Call 'Consultar bloqueos propios'` devolvió
    `sin_bloqueos` y el bot lo manejó bien (fix v11 OK). Volvió a pedir
    confirmación.
  - `pysarHA4RAN2DVit` (`Bloquear horario`) y `QQNHlE4sFH5Lt74l` (`Detectar
    turnos afectados`): **0 ejecuciones** → la charla nunca llegó a bloquear.

- **Config real de los workflows** (`n8n_get_workflow` mode `filtered` /
  `structure`, solo lectura):
  - `Bloquear horario` → `Insertar bloqueo`: `INSERT … SELECT … FROM
    generate_series($2::date,$3::date,'1 day')` con `CASE WHEN dia = $2 THEN
    COALESCE($4,'00:00:00') ELSE '00:00:00'` (y simétrico con `$5`/'23:59:59'
    para el último día). O sea: una fila de `bloqueos_agenda` por día, jueves
    con `hora_fin` = la hora que pasó el agente (09:00).
  - `Bloquear horario` → `Call 'Detectar turnos afectados'`: `mode: each`,
    mapea `fecha`/`hora_inicio`/`hora_fin` desde `$('Insertar bloqueo').item`
    → se llama **una vez por día** con la ventana de ese día.
  - `Detectar turnos afectados` → `Turnos afectados`: `WHERE t.fecha = $2 AND
    t.hora_inicio < $4 AND t.hora_fin > $3`. Para el jueves (ventana
    00:00–09:00) el turno de las 10:00 no cumple `hora_inicio < 09:00` →
    **excluido correctamente**. De acá sale "la cascada real está bien, el bug
    es solo el preview".
  - `Asesor dentista` (`ATCmt3cnHKezcwZw`): 12 nodos; el `AI Agent` recibe
    `dentista_id/nombre/chatInput/conversationId/contextoTemporal/rol` del
    trigger. Lo llama `Cerebro del agente` (`5ap95dap1xBGUVTw`), no `Recepción
    anterior` directo — por eso el nodo `Traer agenda del dentista` se pone
    dentro de `Asesor dentista` (más acotado que tocar el Cerebro de 40 nodos).
  - `Consultar agenda propia` (`OiYh8KSPIoyxcnIX`): 3 nodos; el `Code`
    calcula `dia_semana` con `Intl.DateTimeFormat('es-AR',{weekday:'long',
    timeZone:'UTC'})` — patrón reusado en el `Code` del workflow nuevo.
  - Esquema visto por las queries: dentistas y pacientes en `clientes` (cols
    `id`, `nombre`, `numero`, `google_calendar_id`, `rol`); `turnos` con
    `id`, `fecha`, `hora_inicio`, `hora_fin`, `dentista_id`, `cliente_id`,
    `tratamiento_id`, `estado`; `tratamientos` con `id`, `nombre`.

## Decisiones de diseño — insumos

- **Decisión 1 (columnas en `clientes`)**: AskUserQuestion 2026-09-07, Dueño
  eligió "columnas en `clientes`" sobre "tabla `dentistas` aparte".
- **Decisión 2 (días + horario)**: AskUserQuestion 2026-09-07, Dueño eligió
  "días + horario de atención" sobre "solo días".
- **Decisión 3 (query real, no cálculo del modelo)**: alineado con la "Regla
  dura" del propio `prompt-asesor-dentista.md` (datos de herramienta, no
  cuentas del modelo) y con el diagnóstico de que `Detectar turnos afectados`
  ya resuelve bien el solapamiento parcial.
- **Decisión 3 (no flag dry-run en `Detectar turnos afectados`)**: ese
  workflow tiene `Insertar renegociaciones` + `Buscar contacto en Chatwoot` +
  `Call 'Renegociación de turno'` — un flag mal evaluado dispara la cascada.
- **Patrón envelope `{ cantidad, afectados }`**: memoria
  `project_patron_subworkflow_sin_respuesta` + lo ya hecho en `Consultar
  bloqueos propios` (`sin_bloqueos`) y `Buscar paciente por nombre`
  (`cantidad`/`encontrados`).
- **Decisión 4 (doble capa herramienta + regla)**: pedido explícito de Dueño
  en la conversación de esta sesión.
