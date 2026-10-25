# Nodo 13: Call 'Buscar paciente por nombre'

- **ID en n8n**: `764cdc5e-5bd2-4daf-a6f2-c2e028fde105`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Buscar paciente por nombre'
- **Grupo funcional**: Tool del `AI Agent` — primer paso del pipeline 6 (agendar un turno nuevo)
- **Estado**: Productivo

- **Descripción**:
  Le permite al `AI Agent` resolver el `cliente_id` de un paciente a partir
  del nombre que le da el dentista, invocando el sub-workflow `Buscar
  paciente por nombre`.

- **Rol en el sistema**:
  Es el paso obligatorio antes de agendar un turno nuevo por este canal: el
  dentista solo tiene el nombre del paciente, no su id interno, y el
  sistema nunca debe inventar ni crear un paciente nuevo por su cuenta.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: `nombre_buscado` decidido por el modelo, a partir de lo que
  dijo el dentista.

- **Parámetros técnicos**:
  - `description`: "Busca pacientes por nombre (coincidencia parcial).
    Devuelve id, nombre, nombre_completo y fecha de última consulta de cada
    coincidencia. Si hay un solo resultado, seguí con ese cliente_id. Si hay
    varios, mostrale al dentista el nombre completo (o la fecha de última
    consulta si falta) de cada uno y pedí que confirme."
  - `workflowId`: `Tg36zktXWXiLjkjT` ("Buscar paciente por nombre").
  - `workflowInputs` → `nombre_buscado`: `$fromAI('nombre_buscado', ``, 'string')`.

- **Expresiones clave**:
  - `$fromAI('nombre_buscado', ``, 'string')` → único campo, decidido
    enteramente por el modelo.

- **Comportamiento**: Se dispara en el pipeline 6, paso 1, siempre antes de
  pedir tratamiento y fecha/hora.

- **Salidas**: `{ cantidad: number, encontrados: [{ id, nombre,
  nombre_completo, numero, ultima_fecha }, ...] }` — `cantidad: 0` es la
  respuesta normal cuando no hay ningún paciente con ese nombre, no un
  error.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Es la misma tool y el mismo sub-workflow que ya usaba una versión previa
    del prompt (`Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`, paso 2 "v12"),
    donde ya se había reforzado que `cantidad: 0` no es un error del
    sistema — ese refuerzo hoy vive en la regla dura 6 del `systemMessage`
    (respuesta vacía de herramienta ≠ error), no repetido en la
    `description` de esta tool en particular.

- **Historial de cambios**:
  - 2026-09-06 (`Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`, "v12"): tool
    ya existía con esta `description`, usada en ese momento por otro
    pipeline del prompt anterior a la reescritura de 6 reglas a 10
    pipelines.
  - 2026-09-16 (`today's plan/control-de-stock.md`, paso 16, mención
    indirecta — sub-workflow `Buscar paciente por nombre` reusado sin
    cambios): reconfirmada como tool del pipeline 6 nuevo ("Agendar un turno
    nuevo").
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T15:05:14.818Z).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-09-28: corrección post-auditoría (L11b): la línea de revisión contra n8n estaba al final de "Sub-workflow invocado"; movida acá.

## Sub-workflow invocado

- **Workflow invocado**: `Buscar paciente por nombre` (`Tg36zktXWXiLjkjT`).
- **Tools que expone**: N/A — sub-workflow simple (Postgres + Code).
- **Input que espera**: `{ nombre_buscado: string }`.
- **Output que devuelve**: `{ cantidad: number, encontrados: [...] }`.
