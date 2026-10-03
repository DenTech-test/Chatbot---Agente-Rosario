# Nodo 31: No Operation, do nothing1

- **ID en n8n**: `fd5d8955-0ea5-463b-871f-7a32e794af28`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: NoOp (`n8n-nodes-base.noOp`, v1)
- **Nombre visible**: No Operation, do nothing1
- **Grupo funcional**: Nodo terminal del camino Asesor → Stock
- **Estado**: Productivo desde el 2026-09-29.

- **Descripción**:
  No hace nada: es el final del camino en el que el Asesor derivó y Stock
  contestó el mensaje.

- **Rol en el sistema**:
  Deja el `{ output }` de Stock como respuesta del workflow. Antes del
  escalón 4 ese papel lo hacía `Call 'Stock'` (era el nodo final); ahora
  después de `Call 'Stock'` hay un `If`, y su rama `false` necesita un nodo
  para que el workflow devuelva respuesta.

- **Credenciales**: N/A.

- **Entradas**: `{ output }` — rama `false` de `If: ¿Stock lo devuelve?1`.

- **Parámetros técnicos**: ninguno.

- **Expresiones clave**: N/A.

- **Comportamiento**: pasa el ítem tal cual.

- **Salidas**: `{ output: <respuesta de Stock o NO_RESPONDER> }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Stock lo devuelve?1` (rama `false`).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: ninguna.

- **Historial de cambios**:
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
