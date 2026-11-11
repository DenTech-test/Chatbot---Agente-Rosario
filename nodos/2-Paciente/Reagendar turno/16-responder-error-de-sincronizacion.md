# Nodo 16: Responder error de sincronización

- **ID en n8n**: `70926034-ad9d-4112-aa71-515e68b81189`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder error de sincronización
- **Grupo funcional**: Respuesta al agente — manejo de error
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta de error para "Cerebro del agente" cuando falló la
  sincronización con Calendar del reagendo.

- **Rol en el sistema**:
  Es el mensaje que el agente usa para avisarle al paciente que el turno
  no se movió de horario.

- **Credenciales**:
  N/A

- **Entradas**:
  - Viene de `Revertir turno a horario anterior`.

- **Parámetros técnicos**:
  - Asigna `disponible` = `false` (boolean)
  - Asigna `mensaje` = `"Tuve un problema para actualizar el turno en el
    calendario, no se  movió de horario. Probá de nuevo en un momento."`
    (string — doble espacio entre "se" y "movió" tal cual está en n8n)

- **Expresiones clave**:
  N/A (valores fijos, no expresiones)

- **Comportamiento**:
  Reemplaza el item con un objeto fijo de error.

- **Salidas**:
  - `{ disponible: false, mensaje: "..." }`
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Revertir turno a horario anterior`
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  El mensaje tiene un doble espacio ("no se  movió") — se documenta tal
  cual está en n8n, no se corrige.

- **Historial de cambios**:
  - Fecha no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); sin cambios.
