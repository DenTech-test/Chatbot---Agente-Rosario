# Nodo 18: Edit Fields

- **ID en n8n**: `378d06cb-729a-48e8-97b8-bcc8cf27f8a4`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Set (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Validación de titularidad del turno — respuesta de error
- **Estado**: Productivo

- **Descripción**:
  Arma una respuesta fija de error para cuando el turno a reagendar no
  existe, no está confirmado, o no pertenece al cliente.

- **Rol en el sistema**:
  Es el nodo terminal de la rama de error de `If: ¿turno existe?` — le da
  al agente un mensaje concreto para comunicarle al cliente.

- **Credenciales**:
  N/A

- **Entradas**:
  - Ninguna relevante (rama de error).

- **Parámetros técnicos**:
  - Assignments:
    - `mensaje` (string) = `"Ese turno ya no está disponible para
      reagendar."`
    - `disponible` (boolean) = `false`

- **Expresiones clave**:
  N/A (valor fijo, no expresión)

- **Comportamiento**:
  Reemplaza el item de entrada con los dos campos fijos.

- **Salidas**:
  - `{ mensaje: "Ese turno ya no está disponible para reagendar.",
    disponible: false }`.
  - Nodo terminal (sin conexiones salientes).

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿turno existe?` (rama false)
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  La documentación archivada solo registraba el campo `mensaje` en este
  nodo; el nodo real en n8n también asigna `disponible = false`.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (solo campo `mensaje` registrado).
  - 2026-09-24: Nota reescrita contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`, renumerada de `04` a
    `18` (orden real del flujo); agregado el campo `disponible` que
    faltaba en la nota vieja.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
