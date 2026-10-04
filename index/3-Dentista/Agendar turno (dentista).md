# Índice del flujo: Agendar turno (dentista)

## Visión global

Sub-workflow de n8n (`2LPXRyLlHfLdU4lH`) invocado por "Asesor dentista" como
tool para agendarle un turno nuevo a un paciente existente, por nombre. Es un
clon de "Agendar turno" (paciente, `mzjO31ZGj9opz0d4`) con una cadena extra:
si el turno se confirma y sincroniza bien con Google Calendar, avisa al
paciente por WhatsApp de que el dentista le agendó un turno (Función 1 de
`today's plan/notificacion-acciones-dentista.md`). Revalida disponibilidad,
evita duplicar turnos en reintentos, calcula la hora de fin, inserta (o
reactiva) el turno, sincroniza con Calendar invocando al sub-workflow
compartido, y avisa al paciente.

## Nodos principales

- `01-agendar-turno-trigger.md` → recibe `cliente_id`, `dentista_id`, `tratamiento_id`, `fecha`, `hora_inicio` desde "Asesor dentista".
- `02-revalidar-slot-libre.md` → revalida en DB que el horario sigue libre.
- `03-slot-libre-if.md` → bifurca según disponibilidad.
- `04-responder-no-dispobible.md` → responde error si el slot ya no está libre.
- `05-buscar-turno-error-existente.md` → busca un intento fallido previo con las mismas características (fix de duplicados).
- `06-existe-turno-error-previo-if.md` → bifurca según si hay que reutilizar una fila `error` o insertar una nueva.
- `07-reactiva-turno-existente.md` → reactiva la fila `error` encontrada.
- `08-preparar-id-para-sync.md` → nodo de fusión entre la ruta de fila nueva y la de fila reutilizada.
- `09-call-sincronizar-turno-con-calendar.md` → invoca al sub-workflow compartido de Calendar.
- `10-sync-exitosa-if.md` → bifurca según si la sincronización salió bien.
- `11-responder-exito.md` → responde éxito al agente.
- `12-marcar-turno-con-error-de-sync.md` → marca el turno como `error` si falló la sincronización.
- `13-responder-error-de-sincronizacion.md` → responde error al agente.
- `14-send-a-text-message.md` → avisa por Telegram a Dueño.
- `15-duracion-del-tratamiento.md` → trae duración y nombre del tratamiento (ruta sin turno error previo).
- `16-calcular-hora-fin.md` → calcula `hora_fin` sumando duración a `hora_inicio`.
- `17-insertar-turno.md` → inserta el turno nuevo en la tabla `turnos` (estado `confirmado`).
- `18-traer-datos-de-contacto.md` → trae teléfono/nombre del paciente y nombre del dentista, para el aviso.
- `19-buscar-contacto-en-chatwoot-agendar-dentista.md` → busca el contacto de Chatwoot del paciente.
- `20-buscar-conversacion-vigente-agendar-dentista.md` → trae las conversaciones del contacto.
- `21-preparar-mensaje-de-agendado.md` → arma el texto del aviso y la conversación destino.
- `22-avisar-al-paciente-agendar-dentista.md` → manda el aviso por Chatwoot.
- `23-guardar-aviso-en-historial-agendar-dentista.md` → guarda el aviso en `mensajes_historial`.

## Conexiones y lógica

### Validación de disponibilidad

- **`Agendar turno` (trigger) → `Revalidar slot libre`**
  - **Razón**: antes de tocar nada, confirmar que el horario sigue libre.
  - **Lógica**: consulta si hay un turno `confirmado` del dentista (o de otro
    que comparta su `consultorio_id`) que empiece a la misma hora o se
    superponga con el intervalo solicitado, calculado con la duración del
    tratamiento. No consulta bloqueos de agenda.

- **`Revalidar slot libre` → `¿Slot libre?`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa el booleano `ocupado`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | `ocupado == true` | `Responder no dispobible` |
| false | `ocupado == false` | `Buscar turno error existente` |

### Deduplicación de reintentos

- **`¿Slot libre?` (false) → `Buscar turno error existente` → `¿existe turno error previo?`**
  - **Razón**: evitar turnos duplicados cuando el paciente/dentista reintenta
    agendar después de que un intento anterior quedó en `error` por una
    falla de sincronización con Calendar.
  - **Lógica**: busca una fila `error` con las mismas características
    (cliente, dentista, tratamiento, fecha, hora). `alwaysOutputData: true`
    para no cortar el flujo si no encuentra nada.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | hay fila `error` reutilizable | `Reactiva turno existente` |
| false | no hay | `Duración del tratamiento` |

- **`Reactiva turno existente` → `Preparar id para sync`**
  - **Razón**: reutilizar la fila vieja en vez de insertar una nueva.
  - **Lógica**: `UPDATE turnos SET estado = 'confirmado'`.

- **`Duración del tratamiento` → `Calcular hora_fin` → `Insertar turno` → `Preparar id para sync`**
  - **Razón**: ruta de inserción normal cuando no hay fila `error` que reutilizar.
  - **Lógica**: trae la duración del tratamiento, calcula `hora_fin`, inserta la fila nueva `confirmado`.

- **`Preparar id para sync` → `Call 'Sincronizar turno con Calendar'`**
  - **Razón**: punto de fusión entre las dos rutas — el nodo siguiente
    (`Marcar turno con error de sync`) necesita el `id` del turno sin
    importar de qué rama vino.

### Sincronización con Google Calendar

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`**
  - **Razón**: no confirmarle el agendado a nadie si Calendar no quedó reflejado.
  - **Lógica**: invoca al sub-workflow compartido (`6-Calendar`) con `turno_id`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | `sync_exitosa == true` | `Responder éxito` **y** `Traer datos de contacto` (aviso al paciente) |
| false | `sync_exitosa == false` | `Marcar turno con error de sync` |

- **`Marcar turno con error de sync` → `Responder error de sincronización` + `Send a text message`**
  - **Razón**: si falla, el turno queda en `error` (reutilizable en un
    reintento) y se avisa a Dueño por Telegram.
  - **Lógica**: `UPDATE turnos SET estado = 'error'`, en paralelo dispara el aviso a Dueño.

### Aviso al paciente (dentista agendó)

- **`¿Sync exitosa?` (true) → `Traer datos de contacto` → `Buscar contacto en Chatwoot (agendar dentista)` → `Buscar conversación vigente (agendar dentista)` → `Preparar mensaje de agendado` → `Avisar al paciente (agendar dentista)` → `Guardar aviso en historial (agendar dentista)`**
  - **Razón**: Función 1 de `today's plan/notificacion-acciones-dentista.md`
    — el paciente antes no se enteraba cuando el dentista le agendaba un
    turno por su cuenta. Corre en paralelo a `Responder éxito`, sin bloquear
    la respuesta al `AI Agent`.
  - **Lógica**: trae teléfono/nombre del paciente y nombre del dentista,
    busca el contacto y la conversación más reciente en Chatwoot, arma el
    texto, lo manda y lo guarda en `mensajes_historial` con `rol =
    'assistant'`. El texto lleva la fecha en lenguaje natural ("martes 6 de
    octubre") y la hora `HH:MM`, leyendo la fecha en UTC (ver nota 21).

## Estado actual del flujo

- **Implementados**: los 23 nodos, activos desde el 2026-09-12.
- **En desarrollo**: ninguno.
- **Pendientes**:
  - Aplicado el 2026-10-03 (fecha-en-avisos): `Preparar mensaje de agendado`,
    `Avisar al paciente` y `Guardar aviso en historial` tienen
    `onError: continueRegularOutput`, así que una falla del aviso ya no tira
    el sub-workflow a error. Los nodos de búsqueda (18-20) siguen sin
    `onError`.
  - `today's plan/historial-de-turnos.md` (paso 4): `Insertar turno` y
    `Marcar turno con error de sync` no completan `modificado_por`.
  - Gotcha heredado del original de pacientes: `Send a text message` (nodo
    14) referencia `$('Insertar turno')` directo, no `Preparar id para
    sync` — si el turno que falló viene de la rama de reactivación, el
    aviso de Telegram sale con el id roto (ver nota 14, "A confirmar con
    Dueño" en el node-list).

## Historial de cambios

- 2026-09-12: workflow creado, clonando "Agendar turno" (`mzjO31ZGj9opz0d4`)
  y agregando la cadena de aviso al paciente
  (`today's plan/notificacion-acciones-dentista.md`, Función 1).
- 2026-09-24 (L6): índice creado por primera vez, junto con las 23 notas de
  nodo. Verificado contra n8n en modo `full` (updatedAt 2026-09-16T22:56:46.090Z).
- 2026-10-03 (fecha-en-avisos): texto del aviso con fecha en lenguaje natural; `onError: continueRegularOutput` en los 3 nodos finales de la cadena. Conexiones sin cambios.
