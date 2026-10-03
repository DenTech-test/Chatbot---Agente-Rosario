# Índice del flujo: Cancelar turno (dentista)

## Visión global

Sub-workflow de n8n (`dOYqA4iAM1OVenKT`) invocado por "Asesor dentista" como
tool para cancelar el turno de un paciente, autorizado por `dentista_id` en
vez de `cliente_id`. Es un clon de "Cancelar turno" (paciente,
`PG4C3sSwatVgIMjx`) con una cadena extra: siempre avisa al paciente por
WhatsApp que su turno fue cancelado, invitándolo a reagendar (Función 2 de
`today's plan/notificacion-acciones-dentista.md`). A diferencia de
"Agendar"/"Reagendar" (dentista), el borrado en base es irreversible y el
aviso al paciente no espera el resultado de la sincronización con Calendar.

## Nodos principales

- `01-when-executed-by-another-workflow.md` → recibe `turno_id`, `dentista_id` desde "Asesor dentista".
- `02-traer-turno.md` → busca el turno, valida titularidad por `dentista_id` y estado `confirmado`.
- `03-if.md` → bifurca según si el turno fue encontrado.
- `04-update-rows-in-a-table.md` → marca el turno como `cancelado` en la tabla `turnos`.
- `05-call-sincronizar-turno-con-calendar.md` → invoca al sub-workflow compartido de Calendar (borra el evento).
- `06-sync-exitosa-if.md` → bifurca según si el borrado del evento salió bien.
- `07-responder-cancelacion-confirmada.md` → responde éxito al agente (en ambas ramas).
- `08-send-a-text-message.md` → avisa por Telegram a Dueño si falló el borrado del evento.
- `09-edit-fields.md` → responde error si el turno no existe/no es del dentista/ya no está confirmado.
- `10-buscar-contacto-en-chatwoot-cancelar-dentista.md` → busca el contacto de Chatwoot del paciente.
- `11-buscar-conversacion-vigente-cancelar-dentista.md` → trae las conversaciones del contacto.
- `12-preparar-mensaje-de-cancelacion.md` → arma el texto del aviso y la conversación destino.
- `13-avisar-al-paciente-cancelar-dentista.md` → manda el aviso por Chatwoot.
- `14-guardar-aviso-en-historial-cancelar-dentista.md` → guarda el aviso en `mensajes_historial`.

## Conexiones y lógica

### Validación de titularidad del turno

- **`When Executed by Another Workflow` (trigger) → `Traer turno`**
  - **Razón**: antes de cancelar, confirmar que el turno existe, está confirmado y pertenece al dentista que lo pide.
  - **Lógica**: join `turnos`/`clientes` filtrando por `id`, `dentista_id` y `estado = 'confirmado'`; trae además los datos de contacto del paciente/dentista.

- **`Traer turno` → `If`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa si `dentista_id` vino con valor. Desde el 2026-10-02 `Traer turno` tiene `alwaysOutputData: true`: con 0 filas emite un ítem vacío, así que este `If` siempre corre y la rama false se alcanza.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | `dentista_id` no vacío (turno encontrado) | `Update rows in a table` |
| false | `dentista_id` vacío (turno no encontrado/no autorizado) | `Edit Fields` |

### Persistencia y sincronización

- **`Update rows in a table` → `Call 'Sincronizar turno con Calendar'` + `Buscar contacto en Chatwoot (cancelar dentista)`** (en paralelo)
  - **Razón**: la cancelación en base ya es un hecho irreversible acá —
    sincronizar Calendar y avisar al paciente son dos efectos en paralelo,
    ninguno bloquea al otro (decisión 3 de
    `notificacion-acciones-dentista.md`).
  - **Lógica**: `UPDATE turnos SET estado = 'cancelado'`, dispara ambas ramas a la vez.

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`**
  - **Lógica**: invoca al sub-workflow compartido (`6-Calendar`), que detecta `estado = 'cancelado'` y borra el evento.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | borrado exitoso | `Responder cancelación confirmada` |
| false | falló el borrado | `Responder cancelación confirmada` **y** `Send a text message` (aviso a Dueño) |

  Nota: **ambas** ramas confirman la cancelación al dentista — a diferencia
  de "Agendar"/"Reagendar" (dentista), acá no hay reversión posible.

### Aviso al paciente (dentista canceló)

- **`Update rows in a table` → `Buscar contacto en Chatwoot (cancelar dentista)` → `Buscar conversación vigente (cancelar dentista)` → `Preparar mensaje de cancelación` → `Avisar al paciente (cancelar dentista)` → `Guardar aviso en historial (cancelar dentista)`**
  - **Razón**: Función 2 de `today's plan/notificacion-acciones-dentista.md`
    — el paciente antes no se enteraba cuando el dentista le cancelaba el
    turno. El texto invita a reagendar; si el paciente responde, lo atiende
    el "Cerebro del agente" normal (no se dispara "Renegociación de turno").
  - **Lógica**: mismo patrón de búsqueda de contacto/conversación y armado de
    mensaje que "Agendar turno (dentista)"/"Reagendar turno (dentista)". El
    texto lleva la fecha en lenguaje natural ("martes 6 de octubre") y la hora
    `HH:MM` (ver nota 12).

### Turno no encontrado

- **`If` (false) → `Edit Fields`**
  - **Razón**: dar un mensaje claro sin distinguir "no existe" de "es de otro dentista".
  - **Lógica**: `{ mensaje: "No encontré ese turno como vigente en tu agenda: puede que ya se haya cancelado o movido.", cancelado: false, motivo: "turno_no_encontrado" }`, fijo. El `motivo` le avisa al `AI Agent` del Asesor que el turno ya no está vigente (no es un error); no corre la cadena de aviso al paciente.

## Estado actual del flujo

- **Implementados**: los 14 nodos, activos desde el 2026-08-10 (base) /
  2026-09-12/16 aprox. (cadena de aviso al paciente).
- **En desarrollo**: ninguno.
- **Pendientes**:
  - Aplicado el 2026-10-03 (fecha-en-avisos): `Preparar mensaje de
    cancelación`, `Avisar al paciente` y `Guardar aviso en historial` tienen
    `onError: continueRegularOutput`. Los nodos de búsqueda (10-11) siguen
    sin `onError`.
  - `today's plan/historial-de-turnos.md` (paso 4): `Update rows in a table`
    no completa `modificado_por`.
  - Discrepancia registrada en el node-list: la nota 09 de "Asesor dentista"
    (`Call 'Cancelar turno (dentista)'`) documenta la salida de este
    sub-workflow como `{ success: true }`, que no coincide con el shape real
    (`{ cancelado: boolean, mensaje: string }`).

## Historial de cambios

- 2026-08-09: workflow clonado de "Cancelar turno" (paciente), con
  `cliente_id` reemplazado por `dentista_id`.
- 2026-08-10: activado.
- 2026-09-12/16 (aprox.): el `HTTP Request` directo de borrado en Calendar se
  reemplazó por `Call 'Sincronizar turno con Calendar'`, y se agregó la
  cadena de aviso al paciente (`today's plan/notificacion-acciones-dentista.md`, Función 2).
- 2026-09-24 (L6): índice creado por primera vez. 5 notas movidas por el L0
  revisadas/renumeradas/reescritas (15→01, 16→02, 17→03, 18→04, 19→09), 1
  movida a `_eliminados/` (20, nodo ya no existe), 9 notas nuevas (05-08,
  10-14). Verificado contra n8n en modo `full` (updatedAt
  2026-09-16T22:57:50.479Z).
- 2026-09-25 (L9b): corregido el texto literal del `mensaje` de `Edit Fields`
  (antes `"..."`) y la descripción de `Traer turno → If` con 0 filas (el `If`
  no corre, en vez de "0 filas = vacío"). Verificado contra n8n (modo
  `filtered`).
- 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `Traer turno` con `alwaysOutputData: true` (cierra el tema 1 de `today's plan/hallazgos-documentacion.md` para este workflow) y `Edit Fields` con mensaje nuevo y `motivo: "turno_no_encontrado"`. Conexiones sin cambios (14/14). Verificado contra n8n (`updatedAt` 2026-10-02T23:55:58.523Z).
- 2026-10-03 (fecha-en-avisos): fecha en lenguaje natural en el aviso; `onError: continueRegularOutput` en los 3 nodos finales de la cadena. Conexiones sin cambios.
