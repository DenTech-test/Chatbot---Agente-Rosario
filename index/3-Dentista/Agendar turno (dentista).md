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
compartido, y avisa al paciente. Los seis nodos del aviso tienen `onError: continueRegularOutput`: una falla de esa cadena no anula la confirmación del turno.

Verificado con n8n-nativo: publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.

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

- `24-tratamiento-existe-if.md` → Comprueba que el SELECT devolvió `duracion_minutos` antes de calcular el fin del turno.
- `25-responder-tratamiento-no-encontrado.md` → Devuelve una respuesta de negocio para un ID de tratamiento inexistente.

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

- **`¿Sync exitosa?` → `Traer datos de contacto`** (`main`, output 0 → input 0).
  - **Razón**: Sigue el resultado exitoso de Calendar.
  - **Lógica**: `sync_exitosa == true`. Inicia el aviso al paciente; el historial precede a `Responder éxito`.

- **`¿Sync exitosa?` → `Marcar turno con error de sync`** (`main`, output 1 → input 0).
  - **Razón**: Gestiona el fallo de Calendar antes de responder.
  - **Lógica**: `sync_exitosa == false`.

### Traer datos de contacto

- **`Traer datos de contacto` → `Buscar contacto en Chatwoot (agendar dentista)`** (Output 0, entrada 0)
  - **Razón**: Busca por teléfono. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Marcar turno con error de sync

- **`Marcar turno con error de sync` → `Send a text message`** (`main`, output 0 → input 0).
  - **Razón**: Marca el turno con error antes del aviso interno.
  - **Lógica**: Tras escribir `estado = 'error'`, intenta Telegram y después ejecuta `Responder error de sincronización`.

### Buscar contacto en Chatwoot (agendar dentista)

- **`Buscar contacto en Chatwoot (agendar dentista)` → `Buscar conversación vigente (agendar dentista)`** (Output 0, entrada 0)
  - **Razón**: Lee las conversaciones del contacto. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Send a text message

- **`Send a text message` → `Responder error de sincronización`** (`main`, output 0 → input 0).
  - **Razón**: Continúa en serie después del intento de aviso interno.
  - **Lógica**: `onError: continueRegularOutput` mantiene la salida aunque Telegram falle; el destino arma la respuesta final de negocio.

### Buscar conversación vigente (agendar dentista)

- **`Buscar conversación vigente (agendar dentista)` → `Preparar mensaje de agendado`** (Output 0, entrada 0)
  - **Razón**: Elige la conversación más reciente y arma fecha en lenguaje natural y hora `HH:MM`. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Preparar mensaje de agendado

- **`Preparar mensaje de agendado` → `Avisar al paciente (agendar dentista)`** (Output 0, entrada 0)
  - **Razón**: Envía el mensaje por Chatwoot. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Avisar al paciente (agendar dentista)

- **`Avisar al paciente (agendar dentista)` → `Guardar aviso en historial (agendar dentista)`** (Output 0, entrada 0)
  - **Razón**: Intenta guardar el mismo texto en `mensajes_historial`, aun si el envío falló. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Guardar aviso en historial (agendar dentista)

- **`Guardar aviso en historial (agendar dentista)` → `Responder éxito`** (`main`, output 0 → input 0).
  - **Razón**: Devuelve al agente la respuesta de negocio después de guardar el aviso.
  - **Lógica**: `alwaysOutputData: true` mantiene la salida con 0 filas y `onError: continueRegularOutput` permite responder aunque falle el historial.

## Estado actual del flujo

- **Implementados**: los 25 nodos, activos desde el 2026-09-12.
- **En desarrollo**: ninguno.
- **Pendientes**: N/A para este recableado. El aviso de Telegram toma el ID de `Preparar id para sync`; `Marcar turno con error de sync` configura `modificado_por = 'sistema'`. La revalidación del dentista conserva su consulta sin comprobar `horarios_atencion`.

## Historial de cambios

- 2026-09-12: workflow creado, clonando "Agendar turno" (`mzjO31ZGj9opz0d4`)
  y agregando la cadena de aviso al paciente
  (`today's plan/notificacion-acciones-dentista.md`, Función 1).
- 2026-09-24 (L6): índice creado por primera vez, junto con las 23 notas de
  nodo. Verificado contra n8n en modo `full` (updatedAt 2026-09-16T22:56:46.090Z).
- 2026-10-03 (fecha-en-avisos): texto del aviso con fecha en lenguaje natural; `onError: continueRegularOutput` en los 3 nodos finales de la cadena. Conexiones sin cambios.
- 2026-10-06 (tanda 1): conexiones contrastadas una por una contra la versión
  publicada `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z);
  nodos nuevos y respuestas para resultados vacíos documentados.
- 2026-10-25: W2 de respuesta-subworkflows-y-horario, publicado el 2026-10-21 15:07 UTC: recableado en serie con `Responder…` al final. 25/25 conexiones contrastadas una por una con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
