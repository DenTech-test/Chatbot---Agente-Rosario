# Índice del flujo: Reagendar turno (dentista)

## Visión global

Sub-workflow de n8n (`lY33QUWMDnhzyZMX`) invocado por "Asesor dentista" como
tool para mover el turno de un paciente a un nuevo horario, autorizado por
`dentista_id`. Es un clon de "Reagendar turno" (paciente, `ffX2QZ5G98mx0J4U`)
con una cadena extra: si el reagendado se confirma y sincroniza bien con
Google Calendar, avisa al paciente por WhatsApp (Función 3 de
`today's plan/notificacion-acciones-dentista.md`). A diferencia de "Reagendar
turno" (paciente), no invoca "Renegociación de turno" ni tiene paso de
"cerrar renegociación si corresponde" — si el paciente responde que el
horario nuevo no le sirve, lo atiende el "Cerebro del agente" normal.

## Nodos principales

- `01-reagendar-turno-trigger.md` → recibe `dentista_id`, `turno_id`, `nueva_fecha`, `nueva_hora_inicio` desde "Asesor dentista".
- `02-traer-turno.md` → busca el turno, valida titularidad por `dentista_id`, estado `confirmado` y calcula si es futuro.
- `03-if-turno-existe.md` → bifurca según si el turno fue encontrado.
- `04-turno-es-futuro-if.md` → bifurca según si el turno original todavía no pasó.
- `05-revalidar-slot-libre.md` → revalida en DB que el nuevo horario sigue libre.
- `06-if-slot-libre.md` → bifurca según disponibilidad del nuevo horario.
- `07-horario-no-disponible.md` → responde error si el nuevo horario ya está ocupado.
- `08-duracion-del-tratamiento.md` → trae la duración del tratamiento del turno original.
- `09-calcular-nueva-hora-fin.md` → calcula `nueva_hora_fin` sumando duración a `nueva_hora_inicio`.
- `10-actualizar-turno.md` → actualiza fecha/hora del turno existente en la tabla `turnos`.
- `11-call-sincronizar-turno-con-calendar.md` → invoca al sub-workflow compartido de Calendar.
- `12-sync-exitosa-if.md` → bifurca según si la sincronización salió bien.
- `13-responder-exito.md` → responde éxito al agente.
- `14-revertir-turno-a-horario-anterior.md` → deshace el cambio en `turnos` si falló la sincronización.
- `15-responder-error-de-sincronizacion.md` → responde error al agente.
- `16-responder-turno-ya-pasado.md` → responde error si el turno original ya pasó.
- `17-edit-fields.md` → responde error si el turno no existe/no es del dentista/ya no está confirmado.
- `18-buscar-contacto-en-chatwoot-reagendar-dentista.md` → busca el contacto de Chatwoot del paciente.
- `19-buscar-conversacion-vigente-reagendar-dentista.md` → trae las conversaciones del contacto.
- `20-preparar-mensaje-de-reagendado.md` → arma el texto del aviso y la conversación destino.
- `21-avisar-al-paciente-reagendar-dentista.md` → manda el aviso por Chatwoot.
- `22-guardar-aviso-en-historial-reagendar-dentista.md` → guarda el aviso en `mensajes_historial`.

## Conexiones y lógica

### Validación de titularidad y vigencia del turno

- **`Reagendar turno` (trigger) → `Traer turno`**
  - **Razón**: antes de reagendar, confirmar que el turno existe, está confirmado y pertenece al dentista.
  - **Lógica**: join `turnos`/`clientes` filtrando por `id`, `dentista_id` y `estado = 'confirmado'`; calcula `es_futuro` (sin corregir zona horaria) y trae los datos que necesitan la revalidación, la sincronización y el aviso.

- **`Traer turno` → `If: ¿turno existe?`**
  - **Lógica**: evalúa si `dentista_id` vino con valor. `Traer turno` no
    tiene `alwaysOutputData`: con 0 filas el `If` no corre (no recibe ningún
    ítem) y el sub-workflow se corta ahí, sin devolver nada — en la práctica
    la rama false casi no se usa.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | `dentista_id` no vacío (turno encontrado) | `¿Turno es futuro?` |
| false | `dentista_id` vacío (turno no encontrado) | `Edit Fields` |

- **`If: ¿turno existe?` (true) → `¿Turno es futuro?`**
  - **Razón**: no tiene sentido mover un turno cuyo horario original ya pasó.
  - **Lógica**: evalúa `es_futuro`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | todavía no pasó | `Revalidar slot libre` |
| false | ya pasó | `Responder turno ya pasado` |

### Revalidación y cálculo de la nueva hora

- **`Revalidar slot libre` → `If: ¿Slot libre?`**
  - **Razón**: revalidación de último momento por si el horario se ocupó
    durante la conversación (cruza también contra otro dentista que comparta
    `consultorio_id`).

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true (ocupado) | `ocupado == true` | `horario no disponible` |
| false (libre) | `ocupado == false` | `Duración del tratamiento` |

- **`Duración del tratamiento` → `Calcular nueva_hora_fin` → `Actualizar turno`**
  - **Lógica**: trae `duracion_minutos`, calcula `nueva_hora_fin`, escribe `fecha`/`hora_inicio`/`hora_fin` nuevos sobre la misma fila (`id` existente, no crea una nueva).

### Sincronización con Google Calendar y reversión

- **`Actualizar turno` → `Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`**
  - **Lógica**: invoca al sub-workflow compartido (`6-Calendar`) para actualizar el evento con la fecha/hora nueva.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| true | sincronización OK | `Responder éxito` **y** `Buscar contacto en Chatwoot (reagendar dentista)` (aviso al paciente) |
| false | falló | `Revertir turno a horario anterior` |

- **`Revertir turno a horario anterior` → `Responder error de sincronización`**
  - **Razón**: si Calendar no se pudo actualizar, deja `turnos` con la fecha/hora que tenía antes, para que ambas fuentes sigan de acuerdo.
  - **Lógica**: `UPDATE turnos SET fecha/hora_inicio/hora_fin` con los valores originales de `Traer turno`.

### Aviso al paciente (dentista reagendó)

- **`¿Sync exitosa?` (true) → `Buscar contacto en Chatwoot (reagendar dentista)` → `Buscar conversación vigente (reagendar dentista)` → `Preparar mensaje de reagendado` → `Avisar al paciente (reagendar dentista)` → `Guardar aviso en historial (reagendar dentista)`**
  - **Razón**: Función 3 de `today's plan/notificacion-acciones-dentista.md`.
    El texto invita a responder si el horario nuevo no sirve; esa respuesta
    la atiende el "Cerebro del agente" normal con el `turno_id` existente
    (decisión 2 del plan: no se usa "Renegociación de turno").

## Estado actual del flujo

- **Implementados**: los 22 nodos, activos desde el 2026-08-10 (base) /
  2026-09-12/16 aprox. (cadena de aviso al paciente).
- **En desarrollo**: ninguno.
- **Pendientes**:
  - `today's plan/zona-horaria.md`: `es_futuro` (nodo `Traer turno`) compara
    contra `now()` sin corregir a hora de {{CIUDAD}} — este workflow está
    listado explícitamente entre las 5 consultas a corregir, sin aplicar.
  - `today's plan/hallazgos-documentacion.md` (tema 1): `Traer turno` sin
    `alwaysOutputData` — mismo gotcha de sub-workflow sin respuesta que
    "Cancelar turno (dentista)".
  - `today's plan/aviso-al-paciente-no-rompe-respuesta.md`: los nodos 18-22
    no tienen `onError: continue` — confirmado en vivo (ejecuciones
    8464/8465) que un fallo ahí tira todo el sub-workflow a error aunque el
    turno ya esté movido y sincronizado.
  - `today's plan/historial-de-turnos.md` (paso 4): `Actualizar turno` y
    `Revertir turno a horario anterior` no completan `modificado_por`.

## Historial de cambios

- 2026-08-09: workflow clonado de "Reagendar turno" (paciente), con
  `cliente_id` reemplazado por `dentista_id`.
- 2026-08-10: activado.
- Fecha exacta no registrada (posterior al 08-10): agregado `¿Turno es
  futuro?`/`Responder turno ya pasado`, igual que en el original de pacientes.
- 2026-09-12/16 (aprox.): el `HTTP Request` directo de actualización en
  Calendar (`Actualizar evento`, PATCH) se reemplazó por `Call 'Sincronizar
  turno con Calendar'` con reversión (`Revertir turno a horario anterior`) si
  falla, y se agregó la cadena de aviso al paciente
  (`today's plan/notificacion-acciones-dentista.md`, Función 3).
- 2026-09-24 (L6): índice creado por primera vez. 10 notas movidas por el L0
  revisadas/renumeradas (21→01, 22→02, 23→03, 24→17, 25→05, 26→06, 27→07,
  28→08, 29→09, 30→10), 1 movida a `_eliminados/` (31, nodo ya no existe), 11
  notas nuevas (04, 11-16, 18-22). Verificado contra n8n en modo `full`
  (updatedAt 2026-09-16T22:54:36.622Z).
- 2026-09-25 (L9b): corregido "0 filas = vacío" por "con 0 filas el `If` no
  corre (sin `alwaysOutputData`)", mismo ajuste que el L5b aplicó a
  "Reagendar turno" (paciente).
