# Nodo 16: Marcar sync exitosa

- **ID en n8n**: `c907d3fc-495a-4f30-af04-60334bc206f5`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Marcar sync exitosa
- **Grupo funcional**: sincronización con Google Calendar — creación de evento
- **Estado**: Productivo

- **Descripción**:
  Marca el resultado del sub-workflow como exitoso, tras crear el evento
  nuevo y guardar su `google_event_id`.

- **Rol en el sistema**:
  Punto de salida "éxito" de la sub-rama de creación (ver
  `06-marcar-sync-exitosa3.md` sobre el patrón de los 4 nodos `Set` de
  éxito). Es el único de los cuatro sin sufijo numérico en el nombre —
  probablemente el primero creado en el canvas.

- **Credenciales**: N/A.

- **Entradas**: ítem de `Guardar google_event_id`.

- **Parámetros técnicos**:
  - Assignment: `sync_exitosa` = `true` (boolean).

- **Expresiones clave**: N/A.

- **Comportamiento**: agrega `sync_exitosa: true` al ítem.

- **Salidas**: `{ ..., sync_exitosa: true }`. Nodo final del workflow (sin
  conexiones salientes).

- **Conexiones**:
  - Nodo(s) anterior(es): `Guardar google_event_id`.
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
