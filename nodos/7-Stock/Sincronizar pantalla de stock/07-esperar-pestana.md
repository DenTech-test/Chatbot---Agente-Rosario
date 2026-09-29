# Nodo 07: Esperar pestaña

- **ID en n8n**: `5b1d8d8e-8819-46eb-8ef9-443ec58336d7`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: Merge (`n8n-nodes-base.merge`, v3.2)
- **Nombre visible**: Esperar pestaña
- **Grupo funcional**: Historial de movimientos por mes (pestañas "Movimientos ...")
- **Estado**: Productivo

- **Descripción**:
  Espera a que `Create sheet` termine y deja pasar los ítems de `Meses a
  sincronizar` (uno por mes, bien ligados a su mes).

- **Rol en el sistema**:
  Sincroniza dos ramas: la pestaña tiene que estar creada antes de vaciarla,
  pero lo que sigue necesita los ítems de `Meses a sincronizar` y no la salida
  irregular de `Create sheet` (0, 1 o 2 ítems o un error). Sin este nodo, los
  nodos siguientes, que leen `$('Meses a sincronizar').item`, fallarían el
  día 1.

- **Credenciales**: N/A.

- **Entradas**:
  - Entrada 0 (Input 1): la salida de `Create sheet`.
  - Entrada 1 (Input 2): los ítems de `Meses a sincronizar`.

- **Parámetros técnicos**:
  - `mode`: `chooseBranch`; `useDataOfInput`: `2`. (El tipo de salida no está
    seteado: queda el valor por defecto del nodo, "esperar a los dos
    inputs".)

- **Expresiones clave**: N/A.

- **Comportamiento**: no arranca hasta que llegan los dos inputs; entonces
  emite los datos del Input 2 (los ítems de `Meses a sincronizar`).

- **Salidas**: 1 o 2 ítems `{ consultorio_id, mes, pestana }`, a `Vaciar
  pestaña del mes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Create sheet` (entrada 0) y `Meses a sincronizar`
    (entrada 1).
  - Nodo(s) siguiente(s): `Vaciar pestaña del mes` (Output 0).

- **Manejo de errores (configuración)**: sin `onError`, sin `retryOnFail`,
  sin `alwaysOutputData`.

- **Notas / gotchas**:
  - Depende de que `Create sheet` tenga `alwaysOutputData` (nota 06): si no
    sale ningún ítem por la entrada 0, el Merge se quedaría esperando.
  - Es el parche de la ejecución 9163 del 2026-09-23 (`today's plan/control-de-stock.md`,
    paso 39c, nodo 6b).

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado
    (nodo 6b del diseño).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
