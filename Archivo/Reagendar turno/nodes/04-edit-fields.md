# Nodo 04: Edit Fields

- **ID en n8n**: `378d06cb-729a-48e8-97b8-bcc8cf27f8a4`
- **Workflow / archivo**: `Reagendar turno`
- **Tipo**: Set (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: validación de titularidad del turno
- **Estado**: Productivo

- **Descripción**:
  Arma una respuesta fija de error para cuando el turno a reagendar no
  existe, no está confirmado, o no pertenece al cliente.

- **Rol en el sistema**:
  Es el nodo terminal de la rama de error de `If: ¿turno existe?` — le da al
  agente un mensaje concreto para comunicarle al cliente.

- **Credenciales**:
  N/A

- **Entradas**:
  - Ninguna relevante (rama de error).

- **Parámetros técnicos**:
  - Assignment: `mensaje` (string) = `"Ese turno ya no está disponible para
    reagendar."`

- **Expresiones clave**:
  N/A (valor fijo, no expresión)

- **Comportamiento**:
  Reemplaza el item de entrada con un único campo `mensaje` fijo.

- **Salidas**:
  - `{ mensaje: "Ese turno ya no está disponible para reagendar." }`.
  - Es un nodo terminal (sin conexiones salientes).

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿turno existe?` (rama false)
  - Nodo(s) siguiente(s): None (fin de esa rama)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  N/A

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
