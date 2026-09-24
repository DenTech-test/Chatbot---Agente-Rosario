# Nodo 24: Edit Fields (turno no encontrado — Reagendar turno (dentista))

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
  - Assignment: `mensaje` (string) = `"Ese turno ya no está disponible para reagendar."`.

- **Expresiones clave**: N/A (valor fijo).

- **Comportamiento**: Reemplaza el ítem por `{ mensaje: "Ese turno ya no
  está disponible para reagendar." }`.

- **Salidas**: `{ mensaje: string }`. Nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿turno existe?` (rama false).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Mismo texto/patrón que el nodo homónimo de "Cancelar
  turno (dentista)", adaptado a "reagendar" en vez de "cancelar".

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
