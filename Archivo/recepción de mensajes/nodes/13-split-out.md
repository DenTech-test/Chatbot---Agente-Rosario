# Nodo 13: Split Out

- **ID en n8n**: `4d1ba227-657d-4a26-b6b0-89ae91a1f42a`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: Split Out (`n8n-nodes-base.splitOut`, v1)
- **Nombre visible**: Split Out
- **Grupo funcional**: Buffer de Redis (procesamiento del lote acumulado)
- **Estado**: Productivo

- **Descripción**:
  Separa el array `message` (los N mensajes acumulados en el buffer) en N items individuales, uno por mensaje, para poder procesarlos por separado en los nodos siguientes.

- **Rol en el sistema**:
  El buffer de Redis devuelve todos los mensajes acumulados como un único array dentro de un solo item. Este nodo es el que convierte ese array en items independientes, habilitando que `Parsear mensaje` corra "una vez por item" sobre cada mensaje del lote.

- **Credenciales**: N/A.

- **Entradas**:
  - Un item con el campo `message` (array de strings JSON).
  - Viene de: `Borrar buffer`.

- **Parámetros técnicos**:
  - Field to split out: `message`.

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Genera un item por cada elemento del array `message`, cada uno con `message` ahora como valor individual (string JSON) en vez de array.

- **Salidas**:
  - N items, cada uno con `{ message: "<json string de un mensaje>" }`.
  - Va a: `Parsear mensaje`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Borrar buffer`.
  - Nodo(s) siguiente(s): `Parsear mensaje`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  N/A.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
