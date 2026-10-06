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

### Disponibilidad

- **`Agendar turno` → `Revalidar slot libre`** (Output 0, entrada 0)
  - **Razón**: Consulta ocupación en la base antes de insertar o reactivar.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Revalidar slot libre` → `¿Slot libre?`** (Output 0, entrada 0)
  - **Razón**: Evalúa `ocupado`; true significa ocupado, pese al nombre del nodo.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`¿Slot libre?` → `Responder no dispobible`** (Output 0, entrada 0)
  - **Razón**: Horario ocupado: devuelve la respuesta de no disponibilidad.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿Slot libre?` → `Buscar turno error existente`** (Output 1, entrada 0)
  - **Razón**: Horario libre: busca un turno `error` del mismo paciente, dentista, tratamiento, fecha y hora.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

### Deduplicación y tratamiento

- **`Buscar turno error existente` → `¿existe turno error previo?`** (Output 0, entrada 0)
  - **Razón**: La consulta tiene `alwaysOutputData: true`; decide si hay un ID reutilizable.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`¿existe turno error previo?` → `Reactiva turno existente`** (Output 0, entrada 0)
  - **Razón**: Con ID previo: cambia estado a `confirmado` y devuelve el ID.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿existe turno error previo?` → `Duración del tratamiento`** (Output 1, entrada 0)
  - **Razón**: Sin turno error previo: trae `duracion_minutos` y `nombre` por `tratamiento_id`.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

- **`Reactiva turno existente` → `Preparar id para sync`** (Output 0, entrada 0)
  - **Razón**: Normaliza el ID desde inserción o reactivación.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Duración del tratamiento` → `¿Tratamiento existe?`** (Output 0, entrada 0)
  - **Razón**: `alwaysOutputData: true` entrega `{}` con 0 filas; `number exists` comprueba `$json.duracion_minutos` con validación loose.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`¿Tratamiento existe?` → `Calcular hora_fin`** (Output 0, entrada 0)
  - **Razón**: Tratamiento encontrado: suma la duración a `hora_inicio`.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿Tratamiento existe?` → `Responder tratamiento no encontrado`** (Output 1, entrada 0)
  - **Razón**: Sin duración: devuelve `disponible: false`, `motivo: "tratamiento_no_encontrado"` y el mensaje de corrección del ID; no inserta ni sincroniza.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

### Persistencia y sincronización

- **`Calcular hora_fin` → `Insertar turno`** (Output 0, entrada 0)
  - **Razón**: Persiste el turno nuevo con estado `confirmado`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Insertar turno` → `Preparar id para sync`** (Output 0, entrada 0)
  - **Razón**: Normaliza el ID desde inserción o reactivación.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Preparar id para sync` → `Call 'Sincronizar turno con Calendar'`** (Output 0, entrada 0)
  - **Razón**: Pasa el ID como `turno_id` al sub-workflow compartido y espera el resultado.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`** (Output 0, entrada 0)
  - **Razón**: Evalúa `sync_exitosa` de Calendar.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`¿Sync exitosa?` → `Responder éxito`** (Output 0, entrada 0)
  - **Razón**: Sync true: devuelve `{ disponible: true, mensaje: "Turno agendado con éxito." }`.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿Sync exitosa?` → `Traer datos de contacto`** (Output 0, entrada 0)
  - **Razón**: Sync true: rama paralela de aviso; trae teléfono y nombres. `onError: continueRegularOutput`.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`¿Sync exitosa?` → `Marcar turno con error de sync`** (Output 1, entrada 0)
  - **Razón**: Sync false: marca el turno como `error` para poder reutilizarlo.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

- **`Marcar turno con error de sync` → `Responder error de sincronización`** (Output 0, entrada 0)
  - **Razón**: Devuelve la respuesta de error al agente.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Marcar turno con error de sync` → `Send a text message`** (Output 0, entrada 0)
  - **Razón**: Avisa por Telegram; conserva la referencia a `Insertar turno` (pendiente en la ruta de reactivación).
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

### Aviso al paciente

- **`Traer datos de contacto` → `Buscar contacto en Chatwoot (agendar dentista)`** (Output 0, entrada 0)
  - **Razón**: Busca por teléfono. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Buscar contacto en Chatwoot (agendar dentista)` → `Buscar conversación vigente (agendar dentista)`** (Output 0, entrada 0)
  - **Razón**: Lee las conversaciones del contacto. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Buscar conversación vigente (agendar dentista)` → `Preparar mensaje de agendado`** (Output 0, entrada 0)
  - **Razón**: Elige la conversación más reciente y arma fecha en lenguaje natural y hora `HH:MM`. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Preparar mensaje de agendado` → `Avisar al paciente (agendar dentista)`** (Output 0, entrada 0)
  - **Razón**: Envía el mensaje por Chatwoot. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Avisar al paciente (agendar dentista)` → `Guardar aviso en historial (agendar dentista)`** (Output 0, entrada 0)
  - **Razón**: Intenta guardar el mismo texto en `mensajes_historial`, aun si el envío falló. `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

## Estado actual del flujo

- **Implementados**: los 25 nodos, activos desde el 2026-09-12.
- **En desarrollo**: ninguno.
- **Pendientes**:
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
- 2026-10-06 (tanda 1): conexiones contrastadas una por una contra la versión
  publicada `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z);
  nodos nuevos y respuestas para resultados vacíos documentados.
