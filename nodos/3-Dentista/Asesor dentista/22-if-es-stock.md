# Nodo 22: If: ¿Es stock?

- **ID en n8n**: `00fe74b6-1299-4e9a-a098-a666af8260d3`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿Es stock?
- **Grupo funcional**: Clasificación stock/agenda (escalón 4)
- **Estado**: Productivo. Publicado con la expresión original el
  2026-10-01 17:45 UTC, después de la prueba 12 (ver "Historial").

- **Descripción**:
  Manda el mensaje directo a Stock si el `Clasificador` dijo "stock"; si no,
  al `AI Agent` del Asesor (por `Preparar Asesor`).

- **Rol en el sistema**:
  Es la bifurcación que hace que un mensaje de stock no pase por el Asesor.

- **Credenciales**: N/A.

- **Entradas**: `{ text }` — salida del `Clasificador`.

- **Parámetros técnicos**:
  - Condición (string `equals`, `caseSensitive: true`,
    `typeValidation: strict`):
    - Izquierda: `={{ String($json.text).toLowerCase().replace(/[^a-z]/g,'') }}`
    - Derecha: `stock` (texto común).

- **Expresiones clave**:
  - `String($json.text).toLowerCase().replace(/[^a-z]/g,'')` → pasa la
    respuesta a minúsculas y le saca todo lo que no sea una letra a-z
    (espacios, puntos, saltos de línea), por si el modelo contesta
    "Stock." o " stock\n".

- **Comportamiento**: rama `true` solo si lo que queda es exactamente
  `stock`. Cualquier otra cosa (incluido "agenda" o una respuesta rara) va
  por `false`.

- **Salidas**: el mismo ítem `{ text }`, sin cambios.

- **Conexiones**:
  - Nodo(s) anterior(es): `Clasificador`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | el texto normalizado es `stock` | `Call 'Stock'2` |
    | Output 1 (false) | cualquier otra respuesta | `Preparar Asesor` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El `.replace(/[^a-z]/g,'')` también borraría letras con tilde; no
    importa porque las dos palabras posibles no llevan.
  - Para probar la red de seguridad (prueba 12), Dueño forzó la izquierda a
    `{{'stock'}}`: con eso todo mensaje del dentista pasa primero por Stock.
    Si se vuelve a hacer, hay que deshacerlo y publicar.

- **Historial de cambios**:
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: forzado a `{{'stock'}}` para la prueba 12 (ejec. 10006) y
    vuelto a la expresión original; publicado a las 17:45 UTC (verificado
    por API en la versión activa). Nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
