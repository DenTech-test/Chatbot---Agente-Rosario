# Nodo 11: Responder éxito

- **ID en n8n**: `daa6c942-c852-4373-a6e6-c0673edb694c`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder éxito
- **Grupo funcional**: Respuesta al agente
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta de éxito para "Cerebro del agente" cuando el turno
  quedó agendado y sincronizado con Calendar.

- **Rol en el sistema**:
  Es el mensaje final del flujo feliz de este sub-workflow.

- **Credenciales**:
  N/A

- **Entradas**:
  - Viene de `¿Sync exitosa?` (rama true).

- **Parámetros técnicos**:
  - Asigna `disponible` = `true` (boolean)
  - Asigna `mensaje` = `"Turno agendado con éxito."` (string)

- **Expresiones clave**:
  N/A (valores fijos, no expresiones)

- **Comportamiento**:
  Reemplaza el item con un objeto fijo de éxito.

- **Salidas**:
  - `{ disponible: true, mensaje: "Turno agendado con éxito." }`
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama true)
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  N/A

- **Historial de cambios**:
  - Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
