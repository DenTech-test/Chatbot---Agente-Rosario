# Nodo 15: Duración del tratamiento (Agendar turno (dentista))

- **ID en n8n**: `a14ca25e-b826-46e2-aa5b-253c33a4e763`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Duración del tratamiento
- **Grupo funcional**: Cálculo de `hora_fin`
- **Estado**: Productivo.

- **Descripción**:
  Trae la duración en minutos y el nombre del tratamiento pedido.

- **Rol en el sistema**:
  El trigger solo recibe `hora_inicio`; hace falta la duración del
  tratamiento para calcular `hora_fin` antes de insertar el turno.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ tratamiento_id }` (del trigger, vía `¿existe turno error
  previo?` rama false). Viene de: `¿existe turno error previo?`.

- **Parámetros técnicos**:
  - Query: `SELECT duracion_minutos, nombre FROM tratamientos WHERE id = $1`.
  - Query Replacement: `={{$('Agendar turno').item.json.tratamiento_id}}`.

- **Expresiones clave**:
  - `$('Agendar turno').item.json.tratamiento_id` → referencia directa al trigger.

- **Comportamiento**: Devuelve `{ duracion_minutos, nombre }` del tratamiento.

- **Salidas**: `{ duracion_minutos: number, nombre: string }`. Va a: `Calcular hora_fin`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿existe turno error previo?` (rama false).
  - Nodo(s) siguiente(s): `Calcular hora_fin`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: A diferencia de su equivalente en "Reagendar turno
  (dentista)" (que solo trae `duracion_minutos`), este también trae `nombre`
  del tratamiento — dato que en este flujo no se usa en ningún nodo
  posterior (ni en el mensaje de aviso al paciente, que no menciona el
  tratamiento).

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
