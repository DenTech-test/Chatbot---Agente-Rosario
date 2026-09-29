# Nodo 01: Schedule Trigger

- **ID en n8n**: `a9fc97ca-0c07-4723-8586-4a70f414724d`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: Schedule Trigger (`n8n-nodes-base.scheduleTrigger`, v1.4)
- **Nombre visible**: Schedule Trigger
- **Grupo funcional**: Cron del recuento de stock (07:00): pide al dentista que cuente los insumos cuando el recuento está vencido
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Dispara el workflow una vez por día a las 07:00.

- **Rol en el sistema**:
  Es el reloj del recuento. Corre todos los días, pero solo escribe a los dentistas de consultorios cuyo recuento está vencido (ver nota 02): si ya hay un recuento reciente, la consulta no devuelve filas.

- **Credenciales**: N/A.

- **Entradas**: Ninguna: es el inicio del flujo.

- **Parámetros técnicos**:
  - `rule.interval`: `[{ "triggerAtHour": 7 }]`.
  - Zona: `settings.timezone` = `America/Argentina/Buenos_Aires`.

- **Expresiones clave**: N/A.

- **Comportamiento**: Cada día a las 07:00 (hora de {{CIUDAD}}) arranca la corrida.

- **Salidas**: Un ítem vacío por corrida, a `Dentistas a revisar` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (nodo de inicio).
  - Nodo(s) siguiente(s): `Dentistas a revisar` (Output 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Apagado a propósito**: `active: false`, `activeVersionId: null`, `triggerCount: 0`. Se prende en el paso 46.
  - Ajustes: `callerPolicy: workflowsFromSameOwner`, `availableInMCP: false`, `timeSavedMode: fixed`. **Sin `settings.errorWorkflow`** (ver "A confirmar").

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
