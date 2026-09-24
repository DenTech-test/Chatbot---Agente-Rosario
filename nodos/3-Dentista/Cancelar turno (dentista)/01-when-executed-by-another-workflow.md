# Nodo 01: When Executed by Another Workflow (trigger de "Cancelar turno (dentista)")

- **ID en n8n**: `b2544299-901a-4b21-97df-b317cd6f524a`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`), clon de "Cancelar turno" (`PG4C3sSwatVgIMjx`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Punto de entrada del sub-workflow de cancelación (lado dentista)
- **Estado**: Productivo, activo desde el 2026-08-10.

- **Descripción**:
  Recibe el `turno_id` a cancelar y el `dentista_id` de quien lo pide,
  invocado por `Call 'Cancelar turno (dentista)'` desde "Asesor dentista".

- **Rol en el sistema**:
  Única diferencia real de inputs respecto al original "Cancelar turno"
  (que recibe `cliente_id`): acá el segundo campo es `dentista_id`, porque
  la autorización de esta acción es "el dentista dueño del turno", no "el
  paciente dueño del turno".

- **Credenciales**: N/A.

- **Entradas**:
  - `{ turno_id: number, dentista_id: number }`.
  - Viene de: `Call 'Cancelar turno (dentista)'` en "Asesor dentista".

- **Parámetros técnicos**:
  - Workflow Inputs → Values, 2 campos: `turno_id` (Number), `dentista_id` (Number).

- **Expresiones clave**: N/A.

- **Comportamiento**: Pasa los 2 campos tal cual. Va a: `Traer turno`.

- **Salidas**: `{ turno_id, dentista_id }`. Va a: `Traer turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Traer turno`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Este workflow es un clon exacto de "Cancelar turno" (`PG4C3sSwatVgIMjx`)
    con `cliente_id` reemplazado por `dentista_id` en el trigger y en la
    query de "Traer turno" (decisión 4 de `asesor-dentista.md`: clonar en
    vez de agregar una rama condicional, para no mezclar las dos reglas de
    autorización en el mismo lugar).

- **Historial de cambios**:
  - 2026-08-09: workflow clonado y adaptado, validado con `n8n_validate_workflow` sin errores.
  - 2026-08-10: activado.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt 2026-09-16T22:57:50.479Z); renumerada de 15 a 01; sin cambios de contenido.
