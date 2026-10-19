# Nodo 15: Guardar google_event_id

- **ID en n8n**: `94b9a12a-082d-4256-adb7-c18a728457af`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Guardar google_event_id
- **Grupo funcional**: sincronización con Google Calendar — creación de evento
- **Estado**: Productivo

- **Descripción**:
  Guarda en `turnos.google_event_id` el `id` del evento recién creado en
  Google Calendar, para que futuras sincronizaciones de este mismo turno
  (actualizar, borrar) sepan a qué evento apuntar.

- **Rol en el sistema**:
  Cierra el círculo de la creación: sin este paso, el turno quedaría con
  un evento real en Calendar pero sin referencia guardada en Supabase, y
  la próxima sincronización lo trataría como "sin evento" y crearía uno
  duplicado.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ id }` (el evento creado, de `Crear turno en Google
  Calendar1`) + `{ id: turno_id }` (de `Traer turno completo`, referenciado
  por nombre de nodo). Viene de: `Crear turno en Google Calendar1` (salida
  de éxito).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Update.
  - Table: `turnos` (schema `public`).
  - Matching column: `id`.
  - Columns a escribir:
    - `id` = `{{ $('Traer turno completo').item.json.id }}` (matching
      column).
    - `google_event_id` = `{{ $json.id }}` (el `id` del evento de Google,
      del ítem actual).

- **Expresiones clave**:
  - `{{ $('Traer turno completo').item.json.id }}` → id del turno a
    actualizar.
  - `{{ $json.id }}` → id del evento de Google recién creado (viene en el
    ítem actual, salida de `Crear turno en Google Calendar1`).

- **Comportamiento**: hace un `UPDATE turnos SET google_event_id = ...
  WHERE id = ...`, sin tocar ninguna otra columna.

- **Salidas**: fila actualizada de `turnos`. Va a: `Marcar sync exitosa`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Crear turno en Google Calendar1` (salida de
    éxito).
  - Nodo(s) siguiente(s): `Marcar sync exitosa`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  No completa `modificado_por` en el `UPDATE` — mismo gotcha ya registrado
  en los nodos Postgres que escriben `turnos` de "Agendar turno",
  "Reagendar turno" y "Cancelar turno" (`today's plan/historial-de-turnos.md`,
  paso 4, sigue sin aplicarse). Acá el impacto es menor porque el `UPDATE`
  solo toca `google_event_id`, no campos de negocio, pero el trigger
  `BEFORE` de `turnos_eventos` igual se dispara.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
