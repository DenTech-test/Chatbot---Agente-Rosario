# Nodo 07: Marcar borrado fallido

- **ID en n8n**: `d2b9c096-5fd4-43f7-81f9-0f4c2b2c718e`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Marcar borrado fallido
- **Grupo funcional**: sincronización con Google Calendar — rama de borrado
- **Estado**: Productivo

- **Descripción**:
  Marca el resultado del sub-workflow como fallido cuando el `DELETE` del
  evento de Calendar no funcionó, con un motivo legible.

- **Rol en el sistema**:
  Es el único punto de salida "error" de la rama de borrado — el llamador
  (típicamente "Cancelar turno") lo usa para avisar que el turno se
  canceló en Supabase pero el evento de Calendar quedó huérfano.

- **Credenciales**: N/A.

- **Entradas**: ítem de `Borrar turno en Google Calendar` (salida de
  error).

- **Parámetros técnicos**:
  - Assignments: `sync_exitosa` = `false` (boolean), `motivo` = `" No se
    pudo borrar el evento del calendario"` (string, con un espacio inicial
    en el valor real).

- **Expresiones clave**: N/A.

- **Comportamiento**: agrega `sync_exitosa: false` y `motivo` al ítem.

- **Salidas**: `{ ..., sync_exitosa: false, motivo: " No se pudo borrar el
  evento del calendario" }`. Nodo final del workflow (sin conexiones
  salientes).

- **Conexiones**:
  - Nodo(s) anterior(es): `Borrar turno en Google Calendar` (salida de
    error).
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  El valor de `motivo` tiene un espacio inicial (`" No se pudo..."`, no
  `"No se pudo..."`) — copiado literal de n8n, no es un error de
  transcripción de esta nota.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
