# Nodo 04: Responder no dispobible

- **ID en n8n**: `dd156009-ed11-42cf-b94a-6a6af97c0f63`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder no dispobible
- **Grupo funcional**: Respuesta de error al agente
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta que recibe "Cerebro del agente" cuando el horario
  solicitado ya no está disponible.

- **Rol en el sistema**:
  Es el mensaje de salida del sub-workflow para el caso de conflicto de
  horario — el agente lo usa para informarle al cliente que tiene que
  elegir otro horario.

- **Credenciales**:
  N/A

- **Entradas**:
  - `{ ocupado: true }` — viene de `¿Slot libre?` (rama true).

- **Parámetros técnicos**:
  - Asigna `disponible` = `false` (boolean)
  - Asigna `mensaje` = `"Ese horario ya no está disponible"` (string)

- **Expresiones clave**:
  N/A (valores fijos, no expresiones)

- **Comportamiento**:
  Reemplaza el item con un objeto fijo de error — no consulta nada
  adicional.

- **Salidas**:
  - `{ disponible: false, mensaje: "Ese horario ya no está disponible" }`
  - Nodo terminal de esta rama (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Slot libre?` (rama true)
  - Nodo(s) siguiente(s): `None` (fin del sub-workflow en esta rama)

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  El nombre visible tiene un typo ("dispobible" en vez de "disponible") —
  se documenta tal cual está en n8n, no se corrige acá porque el proyecto
  no edita workflows directamente.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; sin cambios de contenido.
