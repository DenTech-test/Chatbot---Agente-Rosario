# Nodo 14: Responder éxito

- **ID en n8n**: `4fbbfccb-5a82-4b37-9aac-42e99271a99d`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder éxito
- **Grupo funcional**: Respuesta al agente
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta de éxito para "Cerebro del agente" cuando el turno
  quedó reagendado y sincronizado con Calendar.

- **Rol en el sistema**:
  Es el mensaje final del flujo feliz de este sub-workflow.

- **Credenciales**:
  N/A

- **Entradas**:
  - Viene de `Call 'Avisar cambio al dentista'`.

- **Parámetros técnicos**:
  - Asigna `disponible` = `true` (boolean)
  - Asigna `mensaje` = `"Turno reagendado con éxito."` (string)

- **Expresiones clave**:
  N/A (valores fijos, no expresiones)

- **Comportamiento**:
  Reemplaza el item con un objeto fijo de éxito.

- **Salidas**:
  - `{ disponible: true, mensaje: "Turno reagendado con éxito." }`
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Avisar cambio al dentista'`
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  N/A

- **Historial de cambios**:
  - Fecha no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); el nodo no cambió; su entrada ahora viene de `Call 'Avisar cambio al dentista'` (nodo 19), antes de `Cerrar renegociación si corresponde`.
