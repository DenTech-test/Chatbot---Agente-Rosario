# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `10dfd633-3c64-48fb-986f-1b26adc86f62`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Entrada del refresco de la planilla de stock
- **Estado**: Productivo (workflow activo)

- **Descripción**:
  Recibe el `consultorio_id` del consultorio cuya planilla hay que refrescar.

- **Rol en el sistema**:
  Es la única entrada del workflow. Lo llaman 4 workflows de conversación
  (después de cada cambio de stock) y un cron diario. n8n no admite un trigger
  sin campos, y se aprovechó esa obligación para que el consultorio sea un
  input y no un número fijo dentro de las queries (paso 38/39 de
  `today's plan/control-de-stock.md`).

- **Credenciales**: N/A.

- **Entradas**:
  - Un ítem `{ "consultorio_id": <number> }`. Ejemplo real (`pinData`):
    `{ "consultorio_id": 1 }`.
  - Quién lo llama (los 5 llamadores conocidos al 2026-09-28):

    | Workflow que lo llama (ID) | Nodo que lo llama |
    |---|---|
    | Ajustar stock (`EDgQdsBlFBtw5kWW`) | `Call 'Sincronizar pantalla de stock'` (nota 07) |
    | Registrar cierre de día (`fsXcGxrDrZO6IbQS`) | `Call 'Sincronizar pantalla de stock'` (nota 3 del `workflow.md`) |
    | Registrar recuento (`dMjF0o2XoLA8Ykgn`) | `Call 'Sincronizar pantalla de stock'` (nota 3 del `workflow.md`) |
    | Agregar insumo (`8vA87uY3ucUcZoJ7`) | `Call 'Sincronizar pantalla de stock'` (nota 3 del `workflow.md`) |
    | Actualizar planilla de stock (`Dr5qi021lbslILWt`, cron de las 07:00, inactivo) | `Call 'Sincronizar pantalla de stock'` |

- **Parámetros técnicos**:
  - `workflowInputs.values`: `consultorio_id` (tipo `number`).
  - `pinData`: `{ "consultorio_id": 1 }`.

- **Expresiones clave**: N/A.

- **Comportamiento**: entrega el input tal cual al nodo siguiente. El nodo
  `Meses a sincronizar` lo vuelve a leer por nombre de nodo
  (`$('When Executed by Another Workflow').first().json.consultorio_id`).

- **Salidas**: `{ consultorio_id }`, a `Consultar stock de planilla`.

- **Conexiones**:
  - Nodo(s) anterior(es): None (nodo de inicio).
  - Nodo(s) siguiente(s): `Consultar stock de planilla` (Output 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Los llamadores mandan `consultorio_id` fijo en `1` (decisión 24 de
    `today's plan/control-de-stock.md`); ver "A confirmar" del node-list.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, pasos 38/39): trigger con
    un solo input `consultorio_id`.
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
  - 2026-10-06 (tanda 1): La primera conexión va al SELECT, antes de borrar Stock. Verificado contra la versión publicada
    `65469fb5-951c-4630-9849-da8658c58262` (updatedAt 2026-10-06T22:18:24.526Z).
