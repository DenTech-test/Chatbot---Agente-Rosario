# Nodo 32: Recuperar mensajes

- **ID en n8n**: `da35e58b-1c68-4a10-9e26-495c3ae6197d`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Edit Fields / Set (`n8n-nodes-base.set`, v3.5)
- **Nombre visible**: Recuperar mensajes
- **Grupo funcional**: Tope de 40 respuestas por hora (escalón 2)
- **Estado**: Productivo desde el 2026-09-29.

- **Descripción**:
  Vuelve a poner en el ítem la lista de mensajes del buffer, que se perdió
  en `Incrementar tope`.

- **Rol en el sistema**:
  `Split Out` parte el campo `message`. Como el `incr` de Redis devuelve
  solo el contador, sin este nodo `Split Out` no tendría nada que partir.

- **Credenciales**: N/A.

- **Entradas**: rama `true` de `¿Dentro del tope?` (`{ "<key>": <número> }`).

- **Parámetros técnicos**:
  - 1 assignment: `message` (array) = `={{ $('Borrar buffer').item.json.message }}`
  - `options`: `{}` (no conserva el contador).

- **Expresiones clave**:
  - `$('Borrar buffer').item.json.message` → la lista de mensajes
    acumulados por el debounce, tal como la tenía `Borrar buffer`.

- **Comportamiento**: reemplaza el ítem por `{ message }`.

- **Salidas**:
  - `{ message: [...] }`, el mismo formato que antes recibía `Split Out`
    directo de `Borrar buffer`.
  - Va a: `Split Out`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Dentro del tope?` (rama `true`).
  - Nodo(s) siguiente(s): `Split Out` (main, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - No estaba en el diseño original del escalón 2: salió al armarlo
    (`today's plan/reduccion-tokens-openai.md`, escalón 2, paso 2).

- **Historial de cambios**:
  - 2026-09-29 (escalón 2): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-09-29T17:47:46.865Z).
