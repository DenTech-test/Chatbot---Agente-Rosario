# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `8579e3cb-8345-40ef-a056-bd356f89ef97`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Entrada del ajuste manual de stock
- **Estado**: Productivo

- **Descripción**:
  Recibe los 4 datos del ajuste desde la tool `Call 'Ajustar stock'` del
  agente de Stock.

- **Rol en el sistema**:
  Punto de entrada del workflow; sin él el agente no podría invocarlo.

- **Credenciales**: N/A.

- **Entradas**:
  - `dentista_id` (number), `insumo_id` (number), `delta` (number), `nota`
    (sin tipo).
  - Viene de `Call 'Ajustar stock'` (`Stock`, `p3z8kXAtFMURi26C`, nota 06).
  - `pinData` (de una prueba vieja): `{ "dentista_id": 9, "insumo_nombre": "a", "delta": -1, "nota": "prueba" }`.

- **Parámetros técnicos**:
  - `workflowInputs.values`: `dentista_id` (number), `insumo_id` (number),
    `delta` (number), `nota`.

- **Expresiones clave**: N/A.

- **Comportamiento**: solo recibe y reenvía.

- **Salidas**: el ítem con los 4 campos, a `Buscar insumo`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Buscar insumo` (Output 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El `pinData` quedó desactualizado: trae `insumo_nombre` (input que ya no
    existe desde el paso 34d) y no trae `insumo_id`. Solo afecta pruebas
    manuales desde el editor.

- **Historial de cambios**:
  - 2026-09-15 (`today's plan/control-de-stock.md`): workflow creado.
  - 2026-09-23 (paso 34d): input `insumo_nombre` reemplazado por `insumo_id`.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
