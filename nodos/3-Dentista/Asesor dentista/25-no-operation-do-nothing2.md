# Nodo 25: No Operation, do nothing2

- **ID en n8n**: `36323a68-d435-4865-bc66-41d1c538f6f9`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: NoOp (`n8n-nodes-base.noOp`, v1)
- **Nombre visible**: No Operation, do nothing2
- **Grupo funcional**: Nodo terminal del camino directo a Stock (escalón 4)
- **Estado**: Productivo desde el 2026-09-29.

- **Descripción**:
  No hace nada: es el final del camino en el que Stock contestó el mensaje.

- **Rol en el sistema**:
  Deja el `{ output }` de Stock como respuesta del workflow, que es lo que
  lee `Filtrar cierre1` en "Cerebro del agente". Sin un nodo en la rama
  `false` del `If`, el workflow no devolvería respuesta (mismo bug que se
  corrigió con `No Operation, do nothing`, nota 18).

- **Credenciales**: N/A.

- **Entradas**: `{ output }` — rama `false` de `If: ¿Stock lo devuelve?`.

- **Parámetros técnicos**: ninguno.

- **Expresiones clave**: N/A.

- **Comportamiento**: pasa el ítem tal cual.

- **Salidas**: `{ output: <respuesta de Stock o NO_RESPONDER> }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Stock lo devuelve?` (rama `false`).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: ninguna.

- **Historial de cambios**:
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
