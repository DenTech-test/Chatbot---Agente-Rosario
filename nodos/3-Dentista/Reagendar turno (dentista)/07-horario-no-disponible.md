# Nodo 07: horario no disponible

- **ID en n8n**: `73d2ea8f-8bff-440b-b4f4-cbd412af48ad`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: horario no disponible
- **Grupo funcional**: Manejo de caso "slot ocupado" al revalidar
- **Estado**: Productivo.

- **Descripción**:
  Arma la respuesta de error cuando la revalidación de último momento
  encuentra que el horario nuevo ya no está libre.

- **Rol en el sistema**:
  Le da al `AI Agent` un shape consistente (`disponible: false`) para que
  pueda pedirle disculpas y volver a ofrecer otro horario, sin que el
  sub-workflow termine en un error técnico.

- **Credenciales**: N/A.

- **Entradas**: `{ ocupado: true }` (rama true de `If: ¿Slot libre?`).

- **Parámetros técnicos**:
  - Assignments: `disponible` (boolean) = `false`; `mensaje` (string) =
    `"Ese horario ya no está disponible"`.

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**: Reemplaza el ítem por `{ disponible: false, mensaje: "Ese horario ya no está disponible" }`.

- **Salidas**: `{ disponible: false, mensaje: string }`. Nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Slot libre?` (rama true).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: desde el 2026-11-09 este mensaje también se devuelve cuando la hora nueva elegida ya pasó (ver `05-revalidar-slot-libre.md`); el texto no cambió.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt 2026-09-16T22:54:36.622Z); renumerada de 27 a 07; sin cambios de contenido.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-11-09: nodo sin cambios; solo se aclara en gotchas el caso nuevo de hora pasada. Cotejado con n8n-nativo, `updatedAt` `2026-11-09T19:32:34.996Z`.
