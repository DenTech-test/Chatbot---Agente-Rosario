> **Tamaño:** L (4 workflows; 5 textos + 1 setting en 9 nodos) · **Construye:** Codex · **Etapa actual:** cerrado (revisión de Codex del plan: 03/10 02:21 UTC, 4 hallazgos incorporados)
> - [x] 1 Planificar (OK Dueño 2026-10-03)
> - [x] 2 Construir (Codex, 02:27-02:29 UTC; decisiones fuera del encargo: ninguna) · [x] 3 Validar (vuelta 1: "Coincide", revisor Sonnet; validador sin errores fuera de la línea de base) · [x] 4 Probar (inicio 02:30 UTC; publicado con OK Dueño) · [x] 5 Monitorear (10/10 ✅)
> - [ ] 6 Corregir (no hizo falta) · [x] 7 Cerrar y aprender (2026-10-03: patrón 27, B2 ampliado en casos.md, docs por subagente revisadas)
> **Workflows del encargo** (updatedAt al planificar, 2026-10-03):
> - `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, 2026-10-02T20:59:39.270Z)
> - `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`, 2026-10-02T23:55:58.523Z)
> - `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-10-02T23:55:58.842Z)
> - `Reagendar turno` (paciente) (`ffX2QZ5G98mx0J4U`, 2026-10-02T23:55:58.008Z)

# Fecha legible en los avisos (tema 29)

## Contexto

Tema 29 de `today's plan/hallazgos-documentacion.md`. Cuando el dentista
agenda, mueve o cancela un turno, el bot le avisa al paciente por WhatsApp con
la fecha cruda:

- Cancelar (ejec. 10484): "tu turno del Tue Oct 06 2026 00:00:00 GMT+0000
  (Coordinated Universal Time) a las 11:00:00hs".
- Agendar (caso B2 del 02/10): "para el 2026-10-07 a las 11:00hs".

Tendría que decir "el martes 6 de octubre a las 11:00".

**Por qué pasa:** la columna `fecha` de Postgres llega a n8n como un objeto
`Date` (medianoche UTC). Metida en un texto, JavaScript la escribe en inglés y
con zona. En Agendar y Reagendar la fecha llega como texto `AAAA-MM-DD` desde
el agente, y se pega tal cual. La hora sale de una columna `time` como
`HH:MM:SS`.

## Alcance

**Entra (5 nodos, un solo parámetro en cada uno):**

| Workflow | Nodo | A quién le llega | Hoy |
|---|---|---|---|
| Cancelar turno (dentista) | `Preparar mensaje de cancelación` | Paciente | `Date` en inglés + "11:00:00hs" (visto) |
| Agendar turno (dentista) | `Preparar mensaje de agendado` | Paciente | "2026-10-07 a las 11:00hs" (visto en B2) |
| Reagendar turno (dentista) | `Preparar mensaje de reagendado` | Paciente | Igual que Agendar |
| Reagendar turno (dentista) | `Responder turno ya pasado` | Dentista (vía Asesor) | `fecha.slice(0,10)`: con un `Date` **probablemente falla** |
| Reagendar turno (paciente) | `Responder turno ya pasado` | Paciente (vía Cerebro) | Igual que el anterior |

**No entra:** los Telegram de error al administrador (fecha cruda, pero es un
aviso interno); `Agendar turno` y `Cancelar turno` del paciente (no arman
textos con fecha, verificado); las respuestas que redacta el agente (ya
formatea él).

## Decisiones (con el porqué)

### 1. Arreglar la expresión del mismo nodo, sin nodos nuevos
Cada aviso ya se arma en un nodo `Set`. Cambiar solo su texto no toca
conexiones ni el resto del flujo: menos riesgo y menos para documentar.

### 2. Formato "martes 6 de octubre a las 11:00", sin año y sin "hs"
Es como lo escribiría una secretaria. Los turnos son siempre de las próximas
semanas, así que el año no hace falta.

### 3. Leer la fecha en UTC, sin pasarla a hora de Argentina
La fecha llega como medianoche UTC. Si se convirtiera a hora de Argentina
(UTC−3), daría las 21:00 del **día anterior** y el aviso diría "lunes 5" en vez
de "martes 6". Se usa `toLocaleDateString('es-AR', { ..., timeZone: 'UTC' })`,
la misma función que ya usa `Preparar entrada` del Cerebro.

### 4. Sirve para las dos formas en que llega la fecha
Como objeto `Date` (Cancelar, turno ya pasado) o como texto `AAAA-MM-DD`
(Agendar y Reagendar, desde el agente). Si no se puede leer, el aviso sale con
el valor tal cual: mejor una fecha fea que un aviso que no sale.

### 5. De paso, la cadena del aviso no tira abajo la respuesta
Los nodos `Preparar mensaje…`, `Avisar al paciente…` y `Guardar aviso en
historial…` de los 3 workflows del dentista no tienen `onError` (visto en los
respaldos del 02/10; lo marcó Codex en la revisión del plan). Es el patrón de
`auditoria nocturna/patrones.md`: si falla Chatwoot o el historial, el
sub-workflow entero termina en error y el bot le dice al dentista "no se pudo"
aunque el turno sí se agendó, movió o canceló. Son los mismos nodos que se
tocan acá y el arreglo estándar es una opción por nodo, así que entra.

## Encargo para el constructor

**Regla común:** en cada nodo se cambia **solo** el texto del assignment
indicado. Todo lo demás del nodo (nombre, tipo, versión, el otro assignment
`conversationId`, `includeOtherFields`, settings) y todas las conexiones quedan
igual. Construir sobre el **borrador** con `n8n-nativo` → `update_workflow`.
No publicar ni ejecutar.

**Bloque de fecha** (`<ORIGEN>` se reemplaza por la referencia de cada cambio):

```
{{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })(<ORIGEN>) }}
```

**Bloque de hora** (`<ORIGEN_HORA>` igual):

```
{{ String(<ORIGEN_HORA>).slice(0, 5) }}
```

**Antes de escribir (Claude, no el constructor):** re-listar los 4 workflows y
comparar el `updatedAt` con el del encabezado (si cambió, frenar y avisarle a
Dueño) y respaldarlos con `scripts/respaldar_n8n.py`. Si al abrir el borrador
el constructor ve un `updatedAt` distinto del encabezado, frena y lo informa.

**Terminó cuando:** los 5 assignments tienen exactamente el texto de abajo,
los 9 nodos del cambio 6 tienen `onError: continueRegularOutput`, no cambió
nada más, y `n8n_validate_workflow` no da errores fuera de la línea de base.
**Línea de base** (antes del cambio, según la revisión de Codex del 03/10):
errores de `typeVersion` mayor al máximo conocido por el validador en
`Agendar`, `Cancelar` y `Reagendar turno (dentista)` (falso positivo conocido)
y un aviso estructural que ya estaba en `Agendar turno (dentista)`. Lista
exacta (validación de Claude, 03/10 antes de construir):
- `Agendar turno (dentista)`: 7 errores = 6 de `typeVersion` (`Traer datos de
  contacto`, `Buscar contacto en Chatwoot…`, `Buscar conversación vigente…`,
  `Preparar mensaje de agendado`, `Guardar aviso en historial…`, `Avisar al
  paciente…`) + 1 de "error output" en `Marcar turno con error de sync`.
- `Cancelar turno (dentista)`: 5 de `typeVersion` (los 2 de Chatwoot,
  `Preparar mensaje de cancelación`, `Avisar al paciente…`, `Guardar aviso…`).
- `Reagendar turno (dentista)`: 5 de `typeVersion` (los mismos 5, versión reagendar).
- `Reagendar turno` (paciente): válido, 0 errores.

### Cambio 1 — modificar `Preparar mensaje de cancelación` (`n8n-nodes-base.set`, v3.5) en `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`)

| Parámetro | Valor |
|---|---|
| assignment `mensajeCancelacion` (string) | ver abajo |

```
=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} tuvo que cancelar tu turno del {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Traer turno').item.json.fecha) }} a las {{ String($('Traer turno').item.json.hora_inicio).slice(0, 5) }}. Escribinos cuándo te quedaría bien reagendarlo y vemos los horarios disponibles.
```

### Cambio 2 — modificar `Preparar mensaje de agendado` (`n8n-nodes-base.set`, v3.5) en `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`)

| Parámetro | Valor |
|---|---|
| assignment `mensajeAgendado` (string) | ver abajo |

```
=Hola {{ $('Traer datos de contacto').item.json.nombre_paciente }}, {{ $('Traer datos de contacto').item.json.nombre_dentista }} te agendó un turno para el {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Agendar turno').item.json.fecha) }} a las {{ String($('Agendar turno').item.json.hora_inicio).slice(0, 5) }}. Cualquier cosa, escribinos por acá.
```

### Cambio 3 — modificar `Preparar mensaje de reagendado` (`n8n-nodes-base.set`, v3.5) en `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`)

| Parámetro | Valor |
|---|---|
| assignment `mensajeReagendado` (string) | ver abajo |

```
=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} movió tu turno para el {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Reagendar turno').item.json.nueva_fecha) }} a las {{ String($('Reagendar turno').item.json.nueva_hora_inicio).slice(0, 5) }}. Si por algo ese horario no te sirve, escribinos y lo vemos.
```

### Cambio 4 — modificar `Responder turno ya pasado` (`n8n-nodes-base.set`, v3.4) en `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`)

| Parámetro | Valor |
|---|---|
| assignment `mensaje` (string) | ver abajo |

```
=Ese turno ya pasó (era el {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Traer turno').item.json.fecha) }} a las {{ String($('Traer turno').item.json.hora_inicio).slice(0, 5) }}). No lo puedo mover — si querés, te agendo uno nuevo para otro horario.
```

### Cambio 5 — modificar `Responder turno ya pasado` (`n8n-nodes-base.set`, v3.4) en `Reagendar turno` (paciente) (`ffX2QZ5G98mx0J4U`)

Mismo texto exacto que el cambio 4.

### Cambio 6 — settings de la cadena del aviso (3 workflows del dentista)

Solo el setting `onError` = `continueRegularOutput` (en la UI: "On Error →
Continue"), sin tocar parámetros, en estos 9 nodos:

| Workflow | Nodos |
|---|---|
| `Agendar turno (dentista)` | `Preparar mensaje de agendado`, `Avisar al paciente (agendar dentista)`, `Guardar aviso en historial (agendar dentista)` |
| `Cancelar turno (dentista)` | `Preparar mensaje de cancelación`, `Avisar al paciente (cancelar dentista)`, `Guardar aviso en historial (cancelar dentista)` |
| `Reagendar turno (dentista)` | `Preparar mensaje de reagendado`, `Avisar al paciente (reagendar dentista)`, `Guardar aviso en historial (reagendar dentista)` |

Si alguno ya tiene un `onError` distinto de vacío, no se cambia: se anota en
"Decisiones fuera del encargo".

### Conexiones

Ninguna cambia.

## Verificación

Hora de inicio de las pruebas: 02:30 UTC (03/10). Fecha `<M>` elegida: —.

**Resultados sobre el borrador (antes de publicar):**
- ✅ Caso 4 — ejec. 10553 (`test_workflow` con datos fijados; `execute_workflow`
  no admite el disparador "Execute Workflow Trigger"): "Ese turno ya pasó (era
  el jueves 1 de octubre a las 11:00)…". Las ejec. 10551 y 10552 fallaron en
  `If: ¿turno existe?` porque fijé `dentista_id` como número (el `If` compara
  texto en modo estricto); con texto pasó. En la prueba real (caso 2) mirar
  que ese `If` siga pasando.
- ✅ Caso 5 — ejec. 10554: mismo texto.
- La fecha fijada era texto ISO, no un `Date`: el camino con `Date` real se ve
  en el caso 3 (Cancelar). El turno sembrado (id 126) se borró.

**Publicado** con OK de Dueño (03/10 ~02:38 UTC), los 4 workflows.
**Resultados con la versión publicada** (`<M>` = martes 6 de octubre):
- ✅ Caso 1 (B2) — aviso: "te agendó un turno para el martes 6 de octubre a las 11:00".
- ✅ Caso 2 — aviso: "movió tu turno para el martes 13 de octubre a las 11:00".
  El `If: ¿turno existe?` pasó bien con datos reales.
- ✅ Caso 3 — aviso: "tuvo que cancelar tu turno del martes 13 de octubre a las
  11:00" (camino con `Date` real, el del error del 02/10).
- ✅ B9 y B10: "ya no figura como vigente", sin "error del sistema".
- ✅ A4, A7 y A10 (paciente): agenda, reagenda y "ya no figura como vigente".
- Limpieza: turnos 127-129 cancelados por el bot (eventos borrados) y después
  borrados; 0 renegociaciones. Fin de pruebas: 02:59 UTC.

Preparación y limpieza: las de `pruebas/casos.md`. Los avisos al paciente se
leen en `mensajes_historial` (Supabase, lectura) o con `probar.py paciente`.

| # | Rol | Mensaje(s) | Respuesta esperada | Qué queda en la base / Calendar | Tipo |
|---|---|---|---|---|---|
| 1 | dentista | B2: `agendame un turno para Juan Prueba Pérez el <M> a las 11, limpieza` → `sí` | Agenda. Aviso al paciente: "te agendó un turno para el <día> <n> de <mes> a las 11:00" | Turno `confirmado` + evento; aviso en `mensajes_historial` con ese texto | nuevo + no romper |
| 2 | dentista | `pasá el turno de Juan al <M+1 semana> a las 11` → `sí` | Reagenda. Aviso: "movió tu turno para el <día> <n> de <mes> a las 11:00" | Turno con la fecha nueva | nuevo |
| 3 | dentista | `cancelá el turno de Juan del <M+1 semana>` → `sí` | Cancela. Aviso: "tu turno del <día> <n> de <mes> a las 11:00" (el día de la semana tiene que coincidir con la fecha, no el anterior) | Turno `cancelado`, evento borrado | nuevo |
| 4 | — (pieza suelta) | `db.py`: turno `confirmado` de cliente 35 / dentista 36, fecha de ayer, 11:00-11:30, sin `google_event_id` → `execute_workflow` manual de `Reagendar turno (dentista)` con `{ turno_id: <el sembrado>, dentista_id: 36, nueva_fecha: "<M>", nueva_hora_inicio: "11:00" }` | Devuelve "Ese turno ya pasó (era el <día de ayer> a las 11:00)…", sin error. Corta en `¿Turno es futuro?` → no toca Calendar ni la base | Nada cambia | nuevo |
| 5 | — (pieza suelta) | El mismo turno sembrado → `execute_workflow` manual de `Reagendar turno` (paciente) con `{ cliente_id: 35, turno_id: <el sembrado>, nueva_fecha: "<M>", nueva_hora_inicio: "11:00" }`. Después, borrar el turno sembrado con `db.py` | Igual que el 4 | Nada cambia | nuevo |
| 6 | dentista | B9 y B10 de `pruebas/casos.md` | Como dice casos.md | Como dice casos.md | no romper |
| 7 | paciente | A7 y A10 de `pruebas/casos.md` | Como dice casos.md | Como dice casos.md | no romper |

Los casos 4 y 5 prueban el borrador antes de publicar. Los 1-3 y 6-7 hablan
con la versión publicada: hace falta el OK de Dueño para publicar primero.

## Parte de monitoreo — pruebas desde 2026-10-03 02:30
- ✅ caso 1 (B2) — ejec. 10565
- ✅ caso 2 — ejec. 10579
- ✅ caso 3 — ejec. 10591 (evento borrado, sin Telegram)
- ✅ B9 — ejec. 10617 (por `Edit Fields`, sin aviso)
- ✅ B10 — Asesor 10628 (no llama a Reagendar, como dice casos.md)
- ✅ limpieza dentista — 10605 / 10639 (aviso formateado)
- ✅ A4 — ejec. 10652 · ✅ A7 — ejec. 10665 · ✅ A10 — ejec. 10678 (`Edit Fields`)
- ✅ limpieza paciente — ejec. 10687
- Errores sueltos: ninguno en la ventana (solo las manuales 10551/10552, a propósito).

## Decisiones fuera del encargo
Ninguna.

## Medición
| Diferencia | Gravedad | Origen | Cómo se encontró |
|---|---|---|---|
| (ninguna) | — | — | Validar vuelta 1: "Coincide" |

- Pruebas que pasaron en la primera vuelta: 12 de 12 (casos 1-5 + B9, B10, A4, A7, A10 + 2 limpiezas)
- Rondas de corrección: 0
- Revisión del plan por Codex: 4 hallazgos útiles, todos incorporados (línea de base de validación, inputs de los casos 4-5, patrón `onError` de la cadena de aviso, re-listado antes de escribir).
- Codex construyó en ~2 min (02:27-02:29 UTC), ~94 mil tokens; revisión del plan ~110 mil tokens.
- Tiempo total: planificación ~02:00 → cierre de pruebas 02:59 UTC.
- Lección de prueba: `execute_workflow` de `n8n-nativo` no corre sub-workflows con "Execute Workflow Trigger"; `test_workflow` con datos fijados sí, pero los IDs tienen que ir como texto (los `If` comparan en modo estricto).
