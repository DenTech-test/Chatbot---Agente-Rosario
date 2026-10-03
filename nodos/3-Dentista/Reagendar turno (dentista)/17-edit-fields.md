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

- **Entradas**: ítem vacío/sin `dentista_id` (rama `false` de `If: ¿turno existe?`). Desde el 2026-10-02 llega de verdad (ver `02-traer-turno.md`).

- **Parámetros técnicos**:
  - Assignments: `mensaje` (string) = `"No encontré ese turno como vigente en tu agenda: puede que ya se haya cancelado o movido."`; `disponible` (boolean) = `false`; `motivo` (string) = `"turno_no_encontrado"` (id del assignment: `motivo-turno-no-encontrado`).

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**: Reemplaza el ítem por `{ mensaje: "No encontré ese turno como vigente en tu agenda: puede que ya se haya cancelado o movido.",
  disponible: false, motivo: "turno_no_encontrado" }`. El `motivo` es la
  señal para el `AI Agent` del Asesor (paso 9 del pipeline 5): el turno ya
  no está vigente, no es un error ni hay que reintentar; vuelve a consultar
  la agenda.

- **Salidas**: `{ mensaje: string, disponible: false, motivo: "turno_no_encontrado" }`. Nodo final de esta rama.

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
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `mensaje` nuevo (antes "Ese turno ya no está disponible para reagendar.") y campo nuevo `motivo: "turno_no_encontrado"`. Revisada contra n8n (updatedAt 2026-10-02T23:55:58.842Z). Esta rama no se puede provocar por chat (el Asesor consulta la agenda antes y no llama a la herramienta); queda verificada por lectura.
