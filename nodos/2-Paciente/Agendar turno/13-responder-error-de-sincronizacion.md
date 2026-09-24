# Nodo 13: Responder error de sincronización

- **ID en n8n**: `a88d8851-c791-4bb8-8a9d-754edea12ec8`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder error de sincronización
- **Grupo funcional**: Respuesta al agente — manejo de error
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta de error para "Cerebro del agente" cuando falló la
  sincronización con Calendar.

- **Rol en el sistema**:
  Es el mensaje que el agente usa para avisarle al paciente que el turno
  no quedó agendado, sin exponer detalle técnico.

- **Credenciales**:
  N/A

- **Entradas**:
  - Viene de `Marcar turno con error de sync`.

- **Parámetros técnicos**:
  - Asigna `disponible` = `false` (boolean)
  - Asigna `mensaje` = `"Tuve un problema para confirmar el turno en el
    calendario, no quedó agendado. Probá de nuevo en un momento."` (string)

- **Expresiones clave**:
  N/A (valores fijos, no expresiones)

- **Comportamiento**:
  Reemplaza el item con un objeto fijo de error.

- **Salidas**:
  - `{ disponible: false, mensaje: "Tuve un problema para confirmar el
    turno en el calendario, no quedó agendado. Probá de nuevo en un
    momento." }`
  - Nodo terminal (no tiene salida conectada; `connections` del workflow
    lo define con un array de salida vacío).

- **Conexiones**:
  - Nodo(s) anterior(es): `Marcar turno con error de sync`
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  El mensaje le dice al paciente "probá de nuevo en un momento" — el
  reintento real lo cubre el fix de deduplicación (nodos 05-08): si
  reintenta, no se crea una fila nueva.

- **Historial de cambios**:
  - Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
