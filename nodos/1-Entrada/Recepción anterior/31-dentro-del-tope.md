# Nodo 31: ¿Dentro del tope?

- **ID en n8n**: `9e368b58-211c-4c1f-a49b-546f872c9f83`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Dentro del tope?
- **Grupo funcional**: Tope de 40 respuestas por hora (escalón 2)
- **Estado**: Productivo desde el 2026-09-29.

- **Descripción**:
  Deja seguir el mensaje si la conversación lleva 40 respuestas o menos en
  esta hora.

- **Rol en el sistema**:
  Es el corte del tope: por la rama `false` el mensaje no llega al Cerebro y
  el bot no contesta.

- **Credenciales**: N/A.

- **Entradas**: `{ "<key>": <número> }` de `Incrementar tope`.

- **Parámetros técnicos**:
  - Condición (number `lte`, `typeValidation: strict`):
    - Izquierda: `={{ Object.values($json)[0] }}`
    - Derecha: `40`.

- **Expresiones clave**:
  - `Object.values($json)[0]` → el valor del contador, sin importar cómo se
    llame el campo.

- **Comportamiento**: `true` si el contador es ≤ 40.

- **Salidas**: el mismo ítem, sin cambios.

- **Conexiones**:
  - Nodo(s) anterior(es): `Incrementar tope`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | contador ≤ 40 | `Recuperar mensajes` |
    | Output 1 (false) | contador > 40 | `¿Recién pasó?` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Para probar el tope se baja el 40 a un número chico y se vuelve a 40;
    también hay que cambiar el 41 de `¿Recién pasó?`.

- **Historial de cambios**:
  - 2026-09-29 (escalón 2): nodo creado por Dueño; publicado con 40.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-09-29T17:47:46.865Z).
