# Índice del flujo: Reagendar turno

## Visión global

Sub-workflow de n8n (`ffX2QZ5G98mx0J4U`) invocado por "Cerebro del agente"
como tool para mover un turno existente a un nuevo horario. Valida que el
turno exista, esté confirmado, pertenezca al cliente y todavía no haya
pasado; revalida que el nuevo horario esté libre; actualiza el turno en la
tabla `turnos` (mismo `id`, sin crear fila nueva); sincroniza el evento en
Google Calendar invocando al sub-workflow compartido "Sincronizar turno con
Calendar"; y, si la sincronización falla, revierte el turno al horario que
tenía antes. Si sale bien, cierra la renegociación pendiente (si la hay),
pide el aviso al dentista sin esperar y responde éxito.

## Nodos principales

- `01-reagendar-turno-trigger.md` → recibe `cliente_id`, `turno_id`, `nueva_fecha`, `nueva_hora_inicio` desde Cerebro del agente.
- `02-traer-turno.md` → busca el turno, valida titularidad, estado `confirmado` y calcula si es futuro.
- `03-if-turno-existe.md` → bifurca según si el turno fue encontrado.
- `04-turno-es-futuro-if.md` → bifurca según si el turno todavía no pasó.
- `05-revalidar-slot-libre.md` → revalida en DB que el nuevo horario sigue libre.
- `06-if-slot-libre.md` → bifurca según disponibilidad del nuevo horario.
- `07-horario-no-disponible.md` → responde error si el nuevo horario ya está ocupado.
- `08-duracion-del-tratamiento.md` → trae la duración del tratamiento del turno original.
- `09-calcular-nueva-hora-fin.md` → calcula `nueva_hora_fin` sumando duración a `nueva_hora_inicio`.
- `10-actualizar-turno.md` → actualiza fecha/hora del turno existente en la tabla `turnos`.
- `11-call-sincronizar-turno-con-calendar.md` → invoca al sub-workflow compartido de Calendar.
- `12-sync-exitosa-if.md` → bifurca según si la sincronización salió bien.
- `13-cerrar-renegociacion-si-corresponde.md` → cierra renegociaciones pendientes de ese turno.
- `14-responder-exito.md` → responde éxito al agente.
- `15-revertir-turno-a-horario-anterior.md` → deshace el cambio en `turnos` si falló la sincronización.
- `16-responder-error-de-sincronizacion.md` → responde error al agente.
- `17-responder-turno-ya-pasado.md` → responde error si el turno original ya pasó.
- `18-edit-fields.md` → responde error si el turno no existe/no es del cliente/ya no está confirmado.
- `19-call-avisar-cambio-al-dentista.md` → pide el aviso al dentista (sin esperar) antes de responder éxito.

## Conexiones y lógica

### Validación de titularidad del turno

- **`Reagendar turno` (trigger) → `Traer turno`**
  - **Razón**: antes de reagendar hay que confirmar que el turno existe, está confirmado y pertenece al cliente.
  - **Lógica**: join `turnos`/`clientes` filtrando por `id`, `cliente_id` y `estado = 'confirmado'`; calcula `es_futuro` y trae los datos necesarios para revalidar el nuevo horario, sincronizar con Calendar y, si hace falta, revertir.

- **`Traer turno` → `If: ¿turno existe?`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa si `dentista_id` vino con valor. Desde el 2026-10-02 `Traer turno` tiene `alwaysOutputData: true`: con 0 filas emite un ítem vacío, así que este `If` siempre corre y la rama false se alcanza.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `dentista_id` no vacío (turno encontrado) | `¿Turno es futuro?` |
| Output 1 (false) | `dentista_id` vacío (turno no encontrado) | `Edit Fields` |

- **`If: ¿turno existe?` → `Edit Fields`** (rama false)
  - **Razón**: cortar el flujo temprano si el turno no es válido para reagendar.
  - **Lógica**: arma una respuesta fija: `{ mensaje: "No encontré ese turno como vigente: puede que ya se haya cancelado o movido.", disponible: false, motivo: "turno_no_encontrado" }`. El `motivo` distingue "turno ya no vigente" de "horario ya no disponible" (que se resuelve ofreciendo otro horario).

### Validación de que el turno todavía no pasó

- **`If: ¿turno existe?` → `¿Turno es futuro?`** (rama true)
  - **Razón**: no tiene sentido "mover" un turno cuyo horario original ya pasó.
  - **Lógica**: evalúa `es_futuro`, calculado por `Traer turno`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `es_futuro == true` | `Revalidar slot libre` |
| Output 1 (false) | `es_futuro == false` | `Responder turno ya pasado` |

- **`¿Turno es futuro?` → `Responder turno ya pasado`** (rama false)
  - **Razón**: informar al paciente en vez de intentar mover un turno vencido.
  - **Lógica**: arma un mensaje citando la fecha/hora original del turno.

### Validación de disponibilidad del nuevo horario

- **`¿Turno es futuro?` → `Revalidar slot libre`** (rama true)
  - **Razón**: el horario nuevo pudo haberse ocupado entre que el cliente lo consultó y confirmó el cambio.
  - **Lógica**: consulta si hay otro turno `confirmado` del dentista (o de otro que comparta su `consultorio_id`) que empiece a la misma hora o se superponga con el intervalo nuevo, calculado con la duración del tratamiento; excluye el propio turno. También revisa bloqueos de agenda del propio dentista, que el intervalo entero caiga dentro de `horarios_atencion` y, desde el 2026-11-09, que el horario nuevo no sea igual o anterior a la hora actual de {{CIUDAD}} (hora pasada → `ocupado: true`).

- **`Revalidar slot libre` → `If: ¿Slot libre?`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa `ocupado` (incluye el caso de horario nuevo ya pasado).

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `ocupado == true` | `horario no disponible` |
| Output 1 (false) | `ocupado == false` | `Duración del tratamiento` |

- **`If: ¿Slot libre?` → `horario no disponible`** (rama true)
  - **Razón**: cortar el flujo si el nuevo horario ya no está disponible.
  - **Lógica**: arma una respuesta fija de error.

### Cálculo y persistencia del nuevo horario

- **`If: ¿Slot libre?` → `Duración del tratamiento`** (rama false)
  - **Razón**: el tratamiento no cambia al reagendar, pero hace falta su duración para calcular la nueva `hora_fin`.
  - **Lógica**: trae `duracion_minutos` del `tratamiento_id` original.

- **`Duración del tratamiento` → `Calcular nueva_hora_fin`**
  - **Razón**: el cálculo de horario de fin es lógica pura.
  - **Lógica**: convierte `nueva_hora_inicio` a minutos, suma la duración, reconvierte a `HH:MM`.

- **`Calcular nueva_hora_fin` → `Actualizar turno`**
  - **Razón**: con los horarios calculados, ya se puede persistir el cambio.
  - **Lógica**: update de la fila existente (mismo `id`) con la nueva `fecha`, `hora_inicio`, `hora_fin`.

### Sincronización con Google Calendar

- **`Actualizar turno` → `Call 'Sincronizar turno con Calendar'`**
  - **Razón**: delega la integración con Calendar al sub-workflow compartido.
  - **Lógica**: pasa `turno_id` y espera la respuesta.

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`**
  - **Razón**: separar la invocación de la decisión.
  - **Lógica**: evalúa `sync_exitosa`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `sync_exitosa == true` | `Cerrar renegociación si corresponde` |
| Output 1 (false) | `sync_exitosa == false` | `Revertir turno a horario anterior` |

- **`¿Sync exitosa?` → `Cerrar renegociación si corresponde`** (rama true)
  - **Razón**: si este reagendo resolvió una renegociación pendiente, cerrarla sola, sin depender del agente de Renegociación.
  - **Lógica**: `UPDATE renegociaciones_activas SET estado = 'resuelta' WHERE turno_id = $1 AND estado = 'pendiente' RETURNING id` — sin efecto si no había ninguna; con `alwaysOutputData: true` emite un ítem vacío en ese caso.

- **`Cerrar renegociación si corresponde` → `Call 'Avisar cambio al dentista'`**
  - **Razón**: avisar al dentista del cambio, indicando si el reagendo cerró una renegociación.
  - **Lógica**: llama al sub-workflow compartido con `accion: "movio"`, `origen: "paciente"`, fecha/hora anteriores (de `Traer turno`) y `es_renegociacion` según si el nodo anterior devolvió algún `id` (`RETURNING id`). `waitForSubWorkflow: false` y `onError: continueRegularOutput`: no espera ni se cae si el aviso falla.

- **`Call 'Avisar cambio al dentista'` → `Responder éxito`**
  - **Razón**: cierre del flujo feliz.
  - **Lógica**: arma la respuesta de éxito para el agente.

- **`¿Sync exitosa?` → `Revertir turno a horario anterior`** (rama false)
  - **Razón**: si Calendar rechazó el cambio, no dejar el turno reagendado en base de datos pero desincronizado del evento real.
  - **Lógica**: vuelve a poner `fecha`/`hora_inicio`/`hora_fin` a los valores que trajo `Traer turno` al principio.

- **`Revertir turno a horario anterior` → `Responder error de sincronización`**
  - **Razón**: informar al paciente que el cambio no se pudo hacer.
  - **Lógica**: arma la respuesta de error.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Actualizar el evento de Google Calendar con el nuevo horario del turno |
| `Call 'Avisar cambio al dentista'` | Avisar cambio al dentista (`30sSU3xC2lEeiRWb`) | Avisar al dentista que el paciente movió el turno, sin esperar el resultado |

## Estado actual del flujo

- **Implementados**: los 19 nodos y 18 conexiones, activo y en producción en n8n (id `ffX2QZ5G98mx0J4U`); versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador, `updatedAt` `2026-10-28T02:48:35.015Z`.
- **En desarrollo**: ninguno.
- **Pendientes**: ninguno de este flujo. (`modificado_por` en `Actualizar turno` y
  `Revertir turno a horario anterior` ya está completo desde el 2026-10-08;
  la zona horaria de `Traer turno` quedó corregida el 2026-09-26; plan en
  `Archivo/Reagendar turno/planes/2026-09-28.md`.)

## Historial de cambios

- 2026-08-07: Documentación inicial (11 nodos, HTTP Request directo a
  Google Calendar, sin `¿Turno es futuro?` ni reversión ante fallo).
- 2026-08-11: agregado `Cerrar renegociación si corresponde` (Fase 3 de
  renegociación).
- Fecha no registrada (antes de 2026-08-16): se agregó `¿Turno es futuro?`
  + `Responder turno ya pasado`, y se reemplazó el HTTP Request directo por
  el sub-workflow compartido "Sincronizar turno con Calendar" con
  reversión ante fallo (`Revertir turno a horario anterior`).
- 2026-09-24: Índice reescrito desde cero contra el estado real de n8n (18
  nodos, `updatedAt` 2026-08-16T21:06:56.442Z) — la documentación archivada
  describía una estructura (11 nodos, HTTP Request directo) que ya no
  existe.
- 2026-09-28: revisado contra n8n (`updatedAt` 2026-09-26T18:36:02.827Z): 18/18 nodos y 17/17 conexiones sin cambios; `Revalidar slot libre` ya no cruza por `consultorio_id` (ver nota 05).
- 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `Traer turno` con `alwaysOutputData: true` y `Edit Fields` con mensaje nuevo y `motivo: "turno_no_encontrado"`. Conexiones sin cambios (17/17). Verificado contra n8n (`updatedAt` 2026-10-02T23:55:58.008Z).
- 2026-11-11: revisado contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador): 19 nodos y 18 conexiones. Se documenta el arreglo "hora pasada" (🟠 4, publicado el 2026-11-09) en `Revalidar slot libre` (nodo 05), y se completan cambios publicados antes sin reflejar en el índice: nodo `Call 'Avisar cambio al dentista'` (nota 19) entre `Cerrar renegociación si corresponde` y `Responder éxito`; `RETURNING id` y `alwaysOutputData` en `Cerrar renegociación si corresponde`; query de `Revalidar slot libre` con `horarios_atencion`. El resto de las conexiones, sin cambios.
