# Nodo 17: Edit Fields (turno no encontrado — Reagendar turno (dentista))

- **ID en n8n**: `41c57ba4-609e-403b-9f3d-4d4e8425b02f`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Manejo de caso "turno no encontrado" (lado dentista)
- **Estado**: Productivo.

- **Descripción**:
  Arma el mensaje de error cuando el turno no existe, no está confirmado, o
  no pertenece al dentista que pide reagendar.

- **Rol en el sistema**: Igual que su equivalente en "Cancelar turno
  (dentista)" — le da al `AI Agent` un texto claro para el caso de error.

- **Credenciales**: N/A.

- **Entradas**: ítem vacío/sin `dentista_id` (rama `false` de `If: ¿turno existe?`).

- **Parámetros técnicos**:
  - Assignments: `mensaje` (string) = `"Ese turno ya no está disponible para reagendar."`; `disponible` (boolean) = `false`.

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**: Reemplaza el ítem por `{ mensaje: "Ese turno ya no
  está disponible para reagendar.", disponible: false }`.

- **Salidas**: `{ mensaje: string, disponible: false }`. Nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿turno existe?` (rama false).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Mismo texto/patrón que el nodo homónimo de "Cancelar
  turno (dentista)", adaptado a "reagendar" en vez de "cancelar".

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:54:36.622Z); renumerada de 24 a 17 (ahora es una rama
    lateral, va después de la rama principal); agregado el assignment
    `disponible: false`, que la nota vieja no documentaba.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
