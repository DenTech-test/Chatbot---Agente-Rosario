# Nodo 14: Edit Fields

- **ID en n8n**: `fa627d2d-4ea9-47d3-b8c6-f19f67ee0be8`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Enrutamiento cliente/dentista (rama paciente) — arma el
  contexto seguro y las notas de renegociación antes del `AI Agent`
- **Estado**: Productivo.

- **Descripción**:
  Arma 4 assignments antes de entrar al `AI Agent` de pacientes:
  `conversationId`/`accountId` (tipo `number`, tomados de `Preparar
  entrada`) y dos notas internas de texto (`notaRenegociacionPendiente`,
  `notaRenegociacionVencida`) armadas a partir de `Buscar renegociación
  activa`, descartando el resto de los campos del ítem.

- **Rol en el sistema**:
  El bloque `conversationId`/`accountId` no formaba parte del diseño
  original de `asesor-dentista.md` — es un hallazgo encontrado durante la
  verificación del 2026-08-10 (no documentado hasta la versión anterior de
  esta nota, ver `pickup/handoff/latest.md`, sesión 2026-08-10 "sesión
  Asesor Dentista — paso 7 verificado"). Existe para blindar `Call 'Derivar
  a dentista'` (tool que lee `$json.accountId`/`$json.conversationId` en
  vez de referenciar `'Llamada de recepción'` directo) de un bug conocido:
  las referencias `$('Nombre del nodo')` dentro de sub-nodos del `AI Agent`
  (memoria, tools) no son confiables una vez que hay llamadas a
  herramientas de por medio, en especial sub-workflows. Los dos campos de
  nota se sumaron después (`today's plan/renegociacion-vencida.md` Parte B
  + `today's plan/fix-enrutamiento-renegociacion.md`, 2026-09-08): cuando
  `Buscar renegociación activa` trae una fila con `estado = 'pendiente'` o
  `'vencida'`, este nodo arma el texto que el `systemMessage` del `AI
  Agent` interpola en "Contexto de esta conversación", para avisarle al
  paciente sobre un turno afectado sin que el modelo tenga que inferirlo.

- **Credenciales**: N/A.

- **Entradas**: fila `{ horarios: string }` de `Traer horarios de atención` (main 0 → input 0). Las cuatro asignaciones recuperan por nombre `Preparar entrada` y `Buscar renegociación activa`; no consumen ese `$json`.

- **Parámetros técnicos**:
  - Assignments (modo no "keep all fields" — solo declara estos 4 campos, el resto del ítem se descarta):
    - `conversationId` (number) = `={{ $('Preparar entrada').item.json.conversationId }}`
    - `accountId` (number) = `={{ $('Preparar entrada').item.json.accountId }}`
    - `notaRenegociacionPendiente` (string) = `={{ $('Buscar renegociación activa').item.json.estado === 'pendiente'   ? `Nota interna: este cliente tiene un turno (id ${$('Buscar renegociación activa').item.json.turno_id}, ${$('Buscar renegociación activa').item.json.fecha} ${$('Buscar renegociación activa').item.json.hora_inicio}) afectado por "${$('Buscar renegociación activa').item.json.motivo}", pendiente de reprogramar. Si el cliente lo menciona o parece venir a resolver eso, ayudalo con Consultar disponibilidad y Reagendar turno. Si no viene al caso, no lo menciones vos.`   : '' }}`
    - `notaRenegociacionVencida` (string) = `={{ $('Buscar renegociación activa').item.json.estado === 'vencida'   ? `Nota interna: el turno de este cliente del ${$('Buscar renegociación activa').item.json.turno_fecha} a las ${$('Buscar renegociación activa').item.json.turno_hora} con ${$('Buscar renegociación activa').item.json.dentista_nombre} fue cancelado porque el dentista bloqueó ese día, y la reprogramación por chat venció sin acordar un horario nuevo. Si el cliente pregunta por ese turno o pide reprogramarlo, explicale que quedó cancelado y ofrecele agendar uno nuevo — ese turno ya no existe para reagendar.`   : '' }}`

- **Expresiones clave**:
  - `{{ $('Preparar entrada').item.json.conversationId }}` / `.accountId` →
    referencia cruzada al nodo `Preparar entrada`, segura acá porque ocurre
    en el flujo principal, antes de cualquier tool call.
  - Las dos notas usan un ternario sobre `$('Buscar renegociación
    activa').item.json.estado`: si no coincide `'pendiente'`/`'vencida'`
    (incluido el caso de ítem vacío `{}`, sin fila), ambas resuelven a
    string vacío `''`.

- **Comportamiento**: El ítem que sale de este nodo **solo** tiene
  `conversationId`, `accountId`, `notaRenegociacionPendiente` y
  `notaRenegociacionVencida` — cualquier expresión del `AI Agent` que
  necesite otro campo (`nombre`, `chatInput`, `contextoTemporal`) tiene que
  referenciar `$('Preparar entrada')` explícitamente, no `$json` a secas.

- **Salidas**: `{ conversationId: number, accountId: number,
  notaRenegociacionPendiente: string, notaRenegociacionVencida: string }`.
  Va a: `AI Agent`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer horarios de atención` (main 0 → input 0).
  - Nodo(s) siguiente(s): `AI Agent`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Solo está en la rama paciente sin renegociación activa — la rama
    dentista va directo de `If: ¿es dentista?` a `Call 'Asesor dentista'`,
    sin pasar por este nodo; la rama con renegociación `pendiente` va
    directo a `Call 'Renegociación de turno'`, tampoco pasa por acá.
  - **Riesgo residual conocido, sin corregir**: `Call 'Derivar a dentista'`
    mapea `account_id`/`conversation_id` con `$json.accountId`/
    `$json.conversationId` (gracias a este nodo) — correcto. Pero otras
    tools de "Cerebro del agente" siguen usando referencias cruzadas por
    nombre de nodo en otros campos; si se encadenan dos tools que ejecutan
    sub-workflow en el mismo turno, ese patrón podría reproducir el mismo
    tipo de bug.
  - Las expresiones de las dos notas están escritas con varios espacios
    dobles alrededor del `?`/`:` del ternario (`estado === 'pendiente'   ?
    ... : ''`) — cosmético, se cita literal tal cual está en n8n.

- **Historial de cambios**:
  - 2026-10-20: Ronda 1: recibe Traer horarios de atención y sigue directo a AI Agent. Conserva los cuatro assignments y restaura los IDs requeridos por memoria y herramientas.
  - 2026-08-10: nodo creado (assignments `conversationId`/`accountId`),
    como parte de la integración de "Asesor dentista" a "Cerebro del
    agente"; confirmado en la verificación posterior de la misma fecha.
  - 2026-09-08 (`today's plan/renegociacion-vencida.md` Parte B +
    `today's plan/fix-enrutamiento-renegociacion.md`): se agregaron los 2
    assignments de texto (`notaRenegociacionPendiente`,
    `notaRenegociacionVencida`).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-10T02:21:58.090Z);
    reescrita entera — la versión anterior (renombrada de 38 a 14 por el L0)
    solo documentaba los 2 assignments de 2026-08-10 y no reflejaba los 2
    agregados el 2026-09-08. Renumerada de 38 a 14 según el orden real del
    flujo.
