# Nodo 01: Reagendar turno (trigger de "Reagendar turno (dentista)")

- **ID en n8n**: `5d5c48e4-87d8-4a81-9e9e-e11c852bd64c`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`), clon de "Reagendar turno" (`ffX2QZ5G98mx0J4U`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: Reagendar turno (nombre real del nodo en n8n, no el genérico "When Executed by Another Workflow")
- **Grupo funcional**: Punto de entrada del sub-workflow de reagendado (lado dentista)
- **Estado**: Productivo, activo desde el 2026-08-10.

- **Descripción**:
  Recibe el `turno_id` a reagendar, el `dentista_id` de quien lo pide, y la
  nueva fecha/hora.

- **Rol en el sistema**:
  Frontera de entrada — misma función que el trigger de "Cancelar turno
  (dentista)", pero con 2 campos más (`nueva_fecha`, `nueva_hora_inicio`).

- **Credenciales**: N/A.

- **Entradas**:
  - `{ dentista_id: number, turno_id: number, nueva_fecha: string, nueva_hora_inicio: string }`.
  - Viene de: `Call 'Reagendar turno (dentista)'` en "Asesor dentista".

- **Parámetros técnicos**:
  - Workflow Inputs → Values, 4 campos: `dentista_id` (Number), `turno_id`
    (Number), `nueva_fecha` (String), `nueva_hora_inicio` (String).

- **Expresiones clave**: N/A.

- **Comportamiento**: Pasa los 4 campos tal cual. Va a: `Traer turno`.

- **Salidas**: `{ dentista_id, turno_id, nueva_fecha, nueva_hora_inicio }`. Va a: `Traer turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Traer turno`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El nodo conserva el nombre visible "Reagendar turno" (heredado del
    clonado del workflow original) en vez del genérico "When Executed by
    Another Workflow" — varios nodos internos del workflow lo referencian
    por ese nombre (`$('Reagendar turno').item.json...`), así que renombrarlo
    rompería esas expresiones.
  - Único cambio de inputs respecto al original: `dentista_id` en vez de
    `cliente_id`.

- **Historial de cambios**:
  - 2026-08-09: workflow clonado y adaptado, pinned data de prueba del
    original quitado, validado con `n8n_validate_workflow` sin errores.
  - 2026-08-10: activado.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt 2026-09-16T22:54:36.622Z); renumerada de 21 a 01; sin cambios de contenido.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
