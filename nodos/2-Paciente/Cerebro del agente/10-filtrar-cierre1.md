# Nodo 10: Filtrar cierre1

- **ID en n8n**: `7077cc94-5b25-4c60-a879-e20792241359`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Filter (`n8n-nodes-base.filter`, v2.3)
- **Nombre visible**: Filtrar cierre1
- **Grupo funcional**: Detección de fin de conversación (rama dentista)
- **Estado**: Productivo — ⚠️ ver "A confirmar con Dueño" en
  `project status/node-list-sistema.md`.

- **Descripción**:
  Corta la salida de "Asesor dentista" cuando devuelve el texto exacto
  `NO_RESPONDER`, con la misma condición que `Filtrar cierre` (nodo 32) del
  lado paciente. Deja pasar cualquier otro output sin modificarlo.

- **Rol en el sistema**:
  Es un duplicado homónimo de `Filtrar cierre` (nodo 32), instanciado aparte
  para la rama dentista — hoy la respuesta de "Asesor dentista" también
  puede cortarse en un cierre de cortesía, igual que la de pacientes.

- **Credenciales**: N/A.

- **Entradas**: `{ output: string }` de `Call 'Asesor dentista'`. Viene de:
  `Call 'Asesor dentista'`.

- **Parámetros técnicos**:
  - Una sola condición, combinador `and`:
    - Campo: `{{ $json.output }}`
    - Operador: `notEquals` (string, case sensitive)
    - Valor: `NO_RESPONDER`

- **Expresiones clave**:
  - `{{ $json.output }}` → el texto que devolvió "Asesor dentista".

- **Comportamiento**: idéntico a `Filtrar cierre` (nodo 32): si `output` no
  es `NO_RESPONDER`, pasa; si lo es, se descarta sin rama de error.

- **Salidas**: `{ output: string }` sin modificar, cuando pasa el filtro.
  Va a: `Sanitizar formato` **y** `Execute a SQL query` (fan-out).

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Asesor dentista'`.
  - Nodo(s) siguiente(s): `Sanitizar formato`, `Execute a SQL query`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **No hay registro en los planes del repo de cuándo se agregó este
    nodo** para la rama dentista. El índice archivado
    `index/index-Cerebro del agente.md` (borrador previo a este lote) solo
    documentaba el `Filtrar cierre` original (nodo 32) y decía
    explícitamente que "Call 'Asesor dentista' no pasa por Filtrar cierre,
    a propósito" — eso contradice lo que hay hoy en n8n: la rama dentista
    sí pasa por un filtro de cierre propio. Ver "A confirmar con Dueño" en
    `project status/node-list-sistema.md`.
  - Mismo nombre visible que `Filtrar cierre` (nodo 32) salvo por el sufijo
    `1` — no confundir: son dos nodos distintos con la misma condición, en
    ramas distintas del mismo workflow.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z). Fecha real
    de creación del nodo desconocida — no documentada en ningún plan del
    repo (ver "Notas / gotchas").
