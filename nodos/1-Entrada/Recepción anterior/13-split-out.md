# Nodo 13: Split Out

- **ID en n8n**: `25243b30-38e8-4a25-bb0e-120ec86e05a7`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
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
  - Viene de: `Recuperar mensajes` (que copia el `message` de `Borrar buffer`).

- **Parámetros técnicos**:
  - Field to split out: `message`.

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Genera un item por cada elemento del array `message`, cada uno con `message` ahora como valor individual (string JSON) en vez de array.

- **Salidas**:
  - N items, cada uno con `{ message: "<json string de un mensaje>" }`.
  - Va a: `Parsear mensaje`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Recuperar mensajes`.
  - Nodo(s) siguiente(s): `Parsear mensaje`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  N/A.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n; movida a `nodos/1-Entrada/Recepción anterior/`.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-09-29T17:47:46.865Z); la entrada ya no viene de `Borrar buffer` sino de `Recuperar mensajes` (escalón 2). El campo `message` llega igual.
