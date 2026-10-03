# Nodo 33: ¿Recién pasó?

- **ID en n8n**: `6b06f6cf-78bc-400f-a021-d4b0e2b4a2f0`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Recién pasó?
- **Grupo funcional**: Tope de 40 respuestas por hora (escalón 2)
- **Estado**: Productivo desde el 2026-09-29.

- **Descripción**:
  Cuando la conversación ya pasó el tope, mira si este es justo el primer
  mensaje que lo pasó (el 41), para avisar una sola vez.

- **Rol en el sistema**:
  Evita mandar un aviso por Telegram por cada mensaje después del tope.

- **Credenciales**: N/A.

- **Entradas**: rama `false` de `¿Dentro del tope?`.

- **Parámetros técnicos**:
  - Condición (number `equals`, `typeValidation: strict`):
    - Izquierda: `={{ Object.values($('Incrementar tope').item.json)[0] }}`
    - Derecha: `41`.

- **Expresiones clave**:
  - `Object.values($('Incrementar tope').item.json)[0]` → el contador, leído
    por nombre de nodo.

- **Comportamiento**: `true` solo si el contador es exactamente 41.

- **Salidas**: el mismo ítem, sin cambios.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Dentro del tope?` (rama `false`).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | contador == 41 | `Aviso tope` |
    | Output 1 (false) | contador > 41 | ninguno (el flujo termina sin hacer nada) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - La rama `false` queda sin conectar a propósito. Este workflow lo dispara
    un webhook de Chatwoot, no otro workflow, así que no hace falta devolver
    nada.

- **Historial de cambios**:
  - 2026-09-29 (escalón 2): nodo creado por Dueño. El aviso se probó aparte
    con este valor en 7, y llegó. Publicado con 41.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-09-29T17:47:46.865Z).
