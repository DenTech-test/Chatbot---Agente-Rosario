# Nodo 07: Responder cancelación confirmada

- **ID en n8n**: `6201d733-e560-4497-8467-a27c349eb52b`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder cancelación confirmada
- **Grupo funcional**: Respuesta al agente
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta de éxito para "Cerebro del agente" — el turno quedó
  cancelado en base de datos, haya salido bien o mal el borrado en
  Calendar.

- **Rol en el sistema**:
  Es el mensaje que recibe el paciente confirmando la cancelación.

- **Credenciales**:
  N/A

- **Entradas**:
  - Viene de `¿Sync exitosa?` (ambas ramas).

- **Parámetros técnicos**:
  - Asigna `cancelado` = `true` (boolean)
  - Asigna `mensaje` = `"Listo, tu turno quedó cancelado."` (string)

- **Expresiones clave**:
  N/A (valores fijos, no expresiones)

- **Comportamiento**:
  Reemplaza el item con un objeto fijo de éxito. Se ejecuta tanto si la
  sincronización con Calendar salió bien como si falló.

- **Salidas**:
  - `{ cancelado: true, mensaje: "Listo, tu turno quedó cancelado." }`
  - Nodo terminal en la rama true; en la rama false corre en paralelo con
    `Avisar fallo de borrado en Calendar` (mismo nodo de entrada, sin
    conexión entre ellos).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (ambas ramas)
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  N/A

- **Historial de cambios**:
  - Fecha no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
