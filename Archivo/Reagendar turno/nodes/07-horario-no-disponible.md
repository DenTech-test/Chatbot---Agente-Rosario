# Nodo 07: horario no disponible

- **ID en n8n**: `e43bb688-8557-44ee-bd78-867e5c542625`
- **Workflow / archivo**: `Reagendar turno`
- **Tipo**: Set (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: horario no disponible
- **Grupo funcional**: validación de disponibilidad del nuevo horario
- **Estado**: Productivo

- **Descripción**:
  Arma una respuesta fija de error para cuando el nuevo horario solicitado
  ya está ocupado.

- **Rol en el sistema**:
  Es el nodo terminal de la rama de error de `If: ¿Slot libre?` — le da al
  agente un mensaje concreto para comunicarle al cliente, sin llegar a
  tocar la base de datos ni Google Calendar.

- **Credenciales**:
  N/A

- **Entradas**:
  - Ninguna relevante (rama de error).

- **Parámetros técnicos**:
  - Assignments:
    - `disponible` (boolean) = `false`
    - `mensaje` (string) = `"Ese horario ya no está disponible"`

- **Expresiones clave**:
  N/A (valores fijos, no expresiones)

- **Comportamiento**:
  Reemplaza el item de entrada con los dos campos fijos.

- **Salidas**:
  - `{ disponible: false, mensaje: "Ese horario ya no está disponible" }`.
  - Es un nodo terminal (sin conexiones salientes).

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Slot libre?` (rama true)
  - Nodo(s) siguiente(s): None (fin de esa rama)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  A diferencia de `Edit Fields` (que solo devuelve `mensaje`), este nodo
  además incluye `disponible: false` — una pequeña inconsistencia de
  formato de respuesta entre las dos ramas de error del mismo flujo, sin
  impacto funcional porque el agente igual interpreta el `mensaje`.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
