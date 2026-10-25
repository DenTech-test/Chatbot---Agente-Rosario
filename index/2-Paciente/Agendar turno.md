# Índice del flujo: Agendar turno

## Visión global

Sub-workflow de n8n (`mzjO31ZGj9opz0d4`) invocado por "Cerebro del agente"
como tool para confirmar un turno nuevo. Revalida que el horario siga
disponible, evita duplicar turnos cuando el paciente reintenta después de un
error, calcula la hora de fin según la duración del tratamiento, inserta (o
reactiva) el turno en la tabla `turnos`, y sincroniza el evento en el Google
Calendar del dentista invocando al sub-workflow compartido "Sincronizar turno
con Calendar".

Verificado con n8n-nativo: publicado = borrador; `updatedAt` `2026-10-20T23:01:19.238Z`.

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

- `18-tratamiento-existe-if.md` → Comprueba que el SELECT devolvió `duracion_minutos` antes de calcular el fin del turno.
- `19-responder-tratamiento-no-encontrado.md` → Devuelve una respuesta de negocio para un ID de tratamiento inexistente.

## Conexiones y lógica

### Agendar turno

- **`Agendar turno` → `Revalidar slot libre`** (Output 0, entrada 0)
  - **Razón**: Consulta ocupación en la base antes de insertar o reactivar.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Revalidar slot libre

- **`Revalidar slot libre` → `¿Slot libre?`** (Output 0, entrada 0)
  - **Razón**: Evalúa `ocupado`; true significa ocupado, pese al nombre del nodo.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### ¿Slot libre?

- **`¿Slot libre?` → `Responder no dispobible`** (Output 0, entrada 0)
  - **Razón**: Horario ocupado: devuelve la respuesta de no disponibilidad.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿Slot libre?` → `Buscar turno error existente`** (Output 1, entrada 0)
  - **Razón**: Horario libre: busca un turno `error` del mismo paciente, dentista, tratamiento, fecha y hora.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

### Buscar turno error existente

- **`Buscar turno error existente` → `¿existe turno error previo?`** (Output 0, entrada 0)
  - **Razón**: La consulta tiene `alwaysOutputData: true`; decide si hay un ID reutilizable.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### ¿existe turno error previo?

- **`¿existe turno error previo?` → `Reactiva turno existente`** (Output 0, entrada 0)
  - **Razón**: Con ID previo: cambia estado a `confirmado` y devuelve el ID.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿existe turno error previo?` → `Duración del tratamiento`** (Output 1, entrada 0)
  - **Razón**: Sin turno error previo: trae `duracion_minutos` y `nombre` por `tratamiento_id`.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

### Reactiva turno existente

- **`Reactiva turno existente` → `Preparar id para sync`** (Output 0, entrada 0)
  - **Razón**: Normaliza el ID desde inserción o reactivación.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Duración del tratamiento

- **`Duración del tratamiento` → `¿Tratamiento existe?`** (Output 0, entrada 0)
  - **Razón**: `alwaysOutputData: true` entrega `{}` con 0 filas; `number exists` comprueba `$json.duracion_minutos` con validación loose.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### ¿Tratamiento existe?

- **`¿Tratamiento existe?` → `Calcular hora_fin`** (Output 0, entrada 0)
  - **Razón**: Tratamiento encontrado: suma la duración a `hora_inicio`.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿Tratamiento existe?` → `Responder tratamiento no encontrado`** (Output 1, entrada 0)
  - **Razón**: Sin duración: devuelve `disponible: false`, `motivo: "tratamiento_no_encontrado"` y el mensaje de corrección del ID; no inserta ni sincroniza.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

### Calcular hora_fin

- **`Calcular hora_fin` → `Insertar turno`** (Output 0, entrada 0)
  - **Razón**: Persiste el turno nuevo con estado `confirmado`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Insertar turno

- **`Insertar turno` → `Preparar id para sync`** (Output 0, entrada 0)
  - **Razón**: Normaliza el ID desde inserción o reactivación.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Preparar id para sync

- **`Preparar id para sync` → `Call 'Sincronizar turno con Calendar'`** (Output 0, entrada 0)
  - **Razón**: Pasa el ID como `turno_id` al sub-workflow compartido y espera el resultado.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Call 'Sincronizar turno con Calendar'

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`** (Output 0, entrada 0)
  - **Razón**: Evalúa `sync_exitosa` de Calendar.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### ¿Sync exitosa?

- **`¿Sync exitosa?` → `Responder éxito`** (`main`, output 0 → input 0).
  - **Razón**: Sigue el resultado exitoso de Calendar.
  - **Lógica**: `sync_exitosa == true`.

- **`¿Sync exitosa?` → `Marcar turno con error de sync`** (`main`, output 1 → input 0).
  - **Razón**: Gestiona el fallo de Calendar antes de responder.
  - **Lógica**: `sync_exitosa == false`.

### Marcar turno con error de sync

- **`Marcar turno con error de sync` → `Send a text message`** (`main`, output 0 → input 0).
  - **Razón**: Marca el turno con error antes del aviso interno.
  - **Lógica**: Tras escribir `estado = 'error'`, intenta Telegram y después ejecuta `Responder error de sincronización`.

### Send a text message

- **`Send a text message` → `Responder error de sincronización`** (`main`, output 0 → input 0).
  - **Razón**: Continúa en serie después del intento de aviso interno.
  - **Lógica**: `onError: continueRegularOutput` mantiene la salida aunque Telegram falle; el destino arma la respuesta final de negocio.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Crear o actualizar el evento de Google Calendar del turno confirmado/reactivado |

## Estado actual del flujo

- **Implementados**: los 19 nodos, activo y en producción en n8n (id `mzjO31ZGj9opz0d4`).
- **En desarrollo**: ninguno.
- **Pendientes**: N/A para este recableado. El aviso de Telegram toma el ID de `Preparar id para sync` y `Marcar turno con error de sync` configura `modificado_por = 'sistema'`, verificados en la versión publicada.

## Historial de cambios

- 2026-08-07: Documentación inicial (bloque directo con Google Calendar, 12 nodos).
- Fecha no registrada (entre 2026-08-07 y 2026-08-23): se extrajo la
  integración con Calendar a un sub-workflow compartido, y se agregó el fix
  de deduplicación de reintentos.
- 2026-09-24: Índice reescrito desde cero contra el estado real de n8n (17
  nodos, `updatedAt` 2026-08-23T17:03:30.179Z) — la documentación archivada
  describía una estructura (bloque directo de Calendar) que ya no existe.
- 2026-10-06 (tanda 1): conexiones contrastadas una por una contra la versión
  publicada `8ab19472-3cc1-48eb-a8bd-fc61981d2eea` (updatedAt 2026-10-06T22:18:23.328Z);
  nodos nuevos y respuestas para resultados vacíos documentados.
- 2026-10-25: W1 de respuesta-subworkflows-y-horario, publicado el 2026-10-21 15:07 UTC: recableado en serie con `Responder…` al final. 19/19 conexiones contrastadas una por una con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-20T23:01:19.238Z`.
