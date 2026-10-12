# Índice del flujo: Reagendar turno (dentista)

## Visión global

Reagenda un turno del dentista y sincroniza Calendar. Tras sincronización exitosa cierra la renegociación pendiente como resuelta antes de responder al Asesor y avisar al paciente.

ID `lY33QUWMDnhzyZMX` · `updatedAt` `2026-10-11T22:30:40.784Z` · versión publicada = borrador, verificado con n8n-nativo.

## Nodos principales

- [01-reagendar-turno-trigger.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/01-reagendar-turno-trigger.md>) → Reagendar turno.
- [02-traer-turno.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/02-traer-turno.md>) → Traer turno.
- [03-if-turno-existe.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/03-if-turno-existe.md>) → If: ¿turno existe?.
- [04-turno-es-futuro-if.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/04-turno-es-futuro-if.md>) → ¿Turno es futuro?.
- [05-revalidar-slot-libre.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/05-revalidar-slot-libre.md>) → Revalidar slot libre.
- [06-if-slot-libre.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/06-if-slot-libre.md>) → If: ¿Slot libre?.
- [07-horario-no-disponible.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/07-horario-no-disponible.md>) → horario no disponible.
- [08-duracion-del-tratamiento.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/08-duracion-del-tratamiento.md>) → Duración del tratamiento.
- [09-calcular-nueva-hora-fin.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/09-calcular-nueva-hora-fin.md>) → Calcular nueva_hora_fin.
- [10-actualizar-turno.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/10-actualizar-turno.md>) → Actualizar turno.
- [11-call-sincronizar-turno-con-calendar.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/11-call-sincronizar-turno-con-calendar.md>) → Call 'Sincronizar turno con Calendar'.
- [12-sync-exitosa-if.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/12-sync-exitosa-if.md>) → ¿Sync exitosa?.
- [13-responder-exito.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/13-responder-exito.md>) → Responder éxito.
- [14-revertir-turno-a-horario-anterior.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/14-revertir-turno-a-horario-anterior.md>) → Revertir turno a horario anterior.
- [15-responder-error-de-sincronizacion.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/15-responder-error-de-sincronizacion.md>) → Responder error de sincronización.
- [16-responder-turno-ya-pasado.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/16-responder-turno-ya-pasado.md>) → Responder turno ya pasado.
- [17-edit-fields.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/17-edit-fields.md>) → Edit Fields.
- [18-buscar-contacto-en-chatwoot-reagendar-dentista.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/18-buscar-contacto-en-chatwoot-reagendar-dentista.md>) → Buscar contacto en Chatwoot (reagendar dentista).
- [19-buscar-conversacion-vigente-reagendar-dentista.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/19-buscar-conversacion-vigente-reagendar-dentista.md>) → Buscar conversación vigente (reagendar dentista).
- [20-preparar-mensaje-de-reagendado.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/20-preparar-mensaje-de-reagendado.md>) → Preparar mensaje de reagendado.
- [21-avisar-al-paciente-reagendar-dentista.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/21-avisar-al-paciente-reagendar-dentista.md>) → Avisar al paciente (reagendar dentista).
- [22-guardar-aviso-en-historial-reagendar-dentista.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/22-guardar-aviso-en-historial-reagendar-dentista.md>) → Guardar aviso en historial (reagendar dentista).
- [23-cerrar-renegociacion-si-corresponde.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/23-cerrar-renegociacion-si-corresponde.md>) → Cerrar renegociación si corresponde.

## Conexiones y lógica

### Reagendar turno

- **`Reagendar turno` → `Traer turno`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Traer turno

- **`Traer turno` → `If: ¿turno existe?`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### If: ¿turno existe?

- **`If: ¿turno existe?` → `¿Turno es futuro?`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `If: ¿turno existe?`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{ $json.dentista_id }}` / `string.notEmpty` / ``.
- **`If: ¿turno existe?` → `Edit Fields`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `If: ¿turno existe?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ $json.dentista_id }}` / `string.notEmpty` / ``.

### ¿Turno es futuro?

- **`¿Turno es futuro?` → `Revalidar slot libre`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `¿Turno es futuro?`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{ $json.es_futuro }}` / `boolean.true` / ``.
- **`¿Turno es futuro?` → `Responder turno ya pasado`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `¿Turno es futuro?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ $json.es_futuro }}` / `boolean.true` / ``.

### Revalidar slot libre

- **`Revalidar slot libre` → `If: ¿Slot libre?`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### If: ¿Slot libre?

- **`If: ¿Slot libre?` → `horario no disponible`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `If: ¿Slot libre?`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{$json.ocupado}}` / `boolean.true` / ``.
- **`If: ¿Slot libre?` → `Duración del tratamiento`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `If: ¿Slot libre?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{$json.ocupado}}` / `boolean.true` / ``.

### Duración del tratamiento

- **`Duración del tratamiento` → `Calcular nueva_hora_fin`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Calcular nueva_hora_fin

- **`Calcular nueva_hora_fin` → `Actualizar turno`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Actualizar turno

- **`Actualizar turno` → `Call 'Sincronizar turno con Calendar'`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Call 'Sincronizar turno con Calendar'

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### ¿Sync exitosa?

- **`¿Sync exitosa?` → `Cerrar renegociación si corresponde`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `¿Sync exitosa?`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{ $json.sync_exitosa }}` / `boolean.true` / ``.
- **`¿Sync exitosa?` → `Revertir turno a horario anterior`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `¿Sync exitosa?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ $json.sync_exitosa }}` / `boolean.true` / ``.

### Cerrar renegociación si corresponde

- **`Cerrar renegociación si corresponde` → `Responder éxito`** (`main`, output 0 → input 0).
  - **Razón**: Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.
  - **Lógica**: Tras la sincronización exitosa, marca resuelta la renegociación pendiente del turno; después salen la respuesta al Asesor y el aviso al paciente.
- **`Cerrar renegociación si corresponde` → `Buscar contacto en Chatwoot (reagendar dentista)`** (`main`, output 0 → input 0).
  - **Razón**: Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.
  - **Lógica**: Tras la sincronización exitosa, marca resuelta la renegociación pendiente del turno; después salen la respuesta al Asesor y el aviso al paciente.

### Buscar contacto en Chatwoot (reagendar dentista)

- **`Buscar contacto en Chatwoot (reagendar dentista)` → `Buscar conversación vigente (reagendar dentista)`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Buscar conversación vigente (reagendar dentista)

- **`Buscar conversación vigente (reagendar dentista)` → `Preparar mensaje de reagendado`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Preparar mensaje de reagendado

- **`Preparar mensaje de reagendado` → `Avisar al paciente (reagendar dentista)`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Avisar al paciente (reagendar dentista)

- **`Avisar al paciente (reagendar dentista)` → `Guardar aviso en historial (reagendar dentista)`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Revertir turno a horario anterior

- **`Revertir turno a horario anterior` → `Responder error de sincronización`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

## Estado actual del flujo

- **Implementados**: 23 nodos publicados.
- **En desarrollo**: N/A para esta tanda.
- **Pendientes / límites**: N/A para esta tanda; este mantenimiento documenta la configuración publicada y no ejecuta pruebas.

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
- 2026-09-28 (L11): revisado contra n8n (`updatedAt` 2026-09-26T18:36:14.418Z): 22/22 nodos y 21/21 conexiones sin cambios; la corrección de zona horaria de `Traer turno` (`es_futuro`) ya estaba documentada.
- 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `Traer turno` con `alwaysOutputData: true` (cierra el tema 1 de `today's plan/hallazgos-documentacion.md` para este workflow) y `Edit Fields` con mensaje nuevo (`No encontré ese turno como vigente en tu agenda: puede que ya se haya cancelado o movido.`) y `motivo: "turno_no_encontrado"`. Conexiones sin cambios (21/21). Verificado contra n8n (`updatedAt` 2026-10-02T23:55:58.842Z).
- 2026-10-03 (fecha-en-avisos): fecha en lenguaje natural en el aviso y en `Responder turno ya pasado`; `onError: continueRegularOutput` en los 3 nodos finales de la cadena. Conexiones sin cambios.
- 2026-10-12: tanda-renegociacion; conexiones contrastadas una por una contra la versión publicada. Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.
