# Índice del flujo: Agendar turno

## Visión global

Sub-workflow de n8n (`mzjO31ZGj9opz0d4`) invocado por "Cerebro del agente"
como tool para confirmar un turno nuevo. Revalida que el horario siga
disponible, evita duplicar turnos cuando el paciente reintenta después de un
error, calcula la hora de fin según la duración del tratamiento, inserta (o
reactiva) el turno en la tabla `turnos`, y sincroniza el evento en el Google
Calendar del dentista invocando al sub-workflow compartido "Sincronizar turno
con Calendar".

## Nodos principales

- `01-agendar-turno-trigger.md` → recibe `cliente_id`, `dentista_id`, `tratamiento_id`, `fecha`, `hora_inicio` desde Cerebro del agente.
- `02-revalidar-slot-libre.md` → revalida en DB que el horario sigue libre.
- `03-slot-libre-if.md` → bifurca según disponibilidad.
- `04-responder-no-disponible.md` → responde error si el slot ya no está libre.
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

## Conexiones y lógica

### Validación de disponibilidad

- **`Agendar turno` (trigger) → `Revalidar slot libre`**
  - **Razón**: antes de tocar nada, hay que confirmar que el horario sigue libre.
  - **Lógica**: consulta si hay un turno `confirmado` del dentista (o de otro que comparta su `consultorio_id`) que empiece a la misma hora o se superponga con el intervalo solicitado, calculado con la duración del tratamiento. También revisa bloqueos de agenda del propio dentista.

- **`Revalidar slot libre` → `¿Slot libre?`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa el booleano `ocupado`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `ocupado == true` | `Responder no dispobible` |
| Output 1 (false) | `ocupado == false` | `Buscar turno error existente` |

- **`¿Slot libre?` → `Responder no dispobible`** (rama true)
  - **Razón**: cortar el flujo temprano si el horario ya no está disponible.
  - **Lógica**: arma una respuesta fija de error.

### Deduplicación de reintentos

- **`¿Slot libre?` → `Buscar turno error existente`** (rama false)
  - **Razón**: antes de insertar, chequear si ya existe un intento fallido con las mismas características (mismo cliente, dentista, tratamiento, fecha y hora) — evita duplicar filas cuando el paciente pide reintentar.
  - **Lógica**: `SELECT id ... WHERE ... AND estado = 'error' ORDER BY created_at DESC LIMIT 1`.

- **`Buscar turno error existente` → `¿existe turno error previo?`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa si `id` vino con valor.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `id` no vacío | `Reactiva turno existente` |
| Output 1 (false) | `id` vacío | `Duración del tratamiento` |

- **`¿existe turno error previo?` → `Reactiva turno existente`** (rama true)
  - **Razón**: reutilizar la fila existente en vez de crear una nueva.
  - **Lógica**: `UPDATE turnos SET estado = 'confirmado' WHERE id = $1 RETURNING id`.

- **`Reactiva turno existente` → `Preparar id para sync`**
  - **Razón**: unificar el punto de referencia del `id` del turno, sin importar de qué rama viene.
  - **Lógica**: `Set` que normaliza el campo `id`.

### Cálculo y persistencia del turno (ruta sin turno error previo)

- **`¿existe turno error previo?` → `Duración del tratamiento`** (rama false)
  - **Razón**: para calcular `hora_fin` hace falta saber cuánto dura el tratamiento.
  - **Lógica**: trae `duracion_minutos` y `nombre` del tratamiento solicitado.

- **`Duración del tratamiento` → `Calcular hora_fin`**
  - **Razón**: el cálculo de horario de fin es lógica pura.
  - **Lógica**: convierte `hora_inicio` a minutos, suma la duración, reconvierte a `HH:MM`.

- **`Calcular hora_fin` → `Insertar turno`**
  - **Razón**: con `hora_inicio` y `hora_fin` calculados, ya se puede persistir el turno.
  - **Lógica**: insert (sin matching de `id`, siempre crea fila nueva) con estado `confirmado`.

- **`Insertar turno` → `Preparar id para sync`**
  - **Razón**: converge con la ruta de reactivación en el mismo nodo de fusión.
  - **Lógica**: mismo `Set` que normaliza `id`.

### Sincronización con Google Calendar

- **`Preparar id para sync` → `Call 'Sincronizar turno con Calendar'`**
  - **Razón**: delega la integración con Google Calendar al sub-workflow compartido (grupo `6-Calendar`).
  - **Lógica**: pasa `turno_id` al sub-workflow y espera su respuesta.

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`**
  - **Razón**: separar la invocación de la decisión.
  - **Lógica**: evalúa `sync_exitosa`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `sync_exitosa == true` | `Responder éxito` |
| Output 1 (false) | `sync_exitosa == false` | `Marcar turno con error de sync` |

- **`¿Sync exitosa?` → `Responder éxito`** (rama true)
  - **Razón**: cierre del flujo feliz.
  - **Lógica**: arma la respuesta de éxito para el agente.

- **`¿Sync exitosa?` → `Marcar turno con error de sync`** (rama false)
  - **Razón**: registrar que el turno quedó sin sincronizar, para que un reintento futuro lo detecte (ver deduplicación arriba).
  - **Lógica**: `UPDATE turnos SET estado = 'error' WHERE id = $1`, referenciando `Preparar id para sync` (no `Insertar turno`, para funcionar en ambas rutas).

- **`Marcar turno con error de sync` → `Responder error de sincronización`** y **→ `Send a text message`** (dos salidas en paralelo)
  - **Razón**: el agente necesita el mensaje de error para el paciente, y Dueño necesita enterarse por Telegram.
  - **Lógica**: `Responder error de sincronización` arma el mensaje al paciente; `Send a text message` avisa por Telegram (⚠️ referencia rota si la ejecución vino de la ruta de reactivación, ver nota del nodo 14).

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Crear o actualizar el evento de Google Calendar del turno confirmado/reactivado |

## Estado actual del flujo

- **Implementados**: los 17 nodos, activo y en producción en n8n (id `mzjO31ZGj9opz0d4`).
- **En desarrollo**: ninguno.
- **Pendientes**: completar `modificado_por` en `Insertar turno` y `Marcar turno con error de sync` (`today's plan/historial-de-turnos.md`, paso 4). Corregir (o confirmar como aceptable) la referencia rota de `Send a text message` a `Insertar turno` cuando el turno viene de la ruta de reactivación.

## Historial de cambios

- 2026-08-07: Documentación inicial (bloque directo con Google Calendar, 12 nodos).
- Fecha no registrada (entre 2026-08-07 y 2026-08-23): se extrajo la
  integración con Calendar a un sub-workflow compartido, y se agregó el fix
  de deduplicación de reintentos.
- 2026-09-24: Índice reescrito desde cero contra el estado real de n8n (17
  nodos, `updatedAt` 2026-08-23T17:03:30.179Z) — la documentación archivada
  describía una estructura (bloque directo de Calendar) que ya no existe.
