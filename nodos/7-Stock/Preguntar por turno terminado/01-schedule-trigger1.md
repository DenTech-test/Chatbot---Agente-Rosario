# Nodo 01: Schedule Trigger1

- **ID en n8n**: `9870c780-a405-40b6-8c99-25ebd21c13cf`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: Schedule Trigger (`n8n-nodes-base.scheduleTrigger`, v1.4)
- **Nombre visible**: Schedule Trigger1
- **Grupo funcional**: Cron de la pregunta por turno terminado (cada 15 min): pregunta al dentista 15 minutos después de que termina un turno
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Dispara el workflow cada 15 minutos entre las 8 y las 21 horas.

- **Rol en el sistema**:
  Es el reloj de la pregunta por turno terminado. Corre seguido para poder preguntar 15 minutos después de que termina cada turno, sin depender de una hora fija (decisión 32).

- **Credenciales**: N/A.

- **Entradas**: Ninguna: es el inicio del flujo.

- **Parámetros técnicos**:
  - `rule.interval`: `[{ "field": "cronExpression", "expression": "*/15 8-21 * * *" }]`.
  - Zona: `settings.timezone` = `America/Argentina/Buenos_Aires`.

- **Expresiones clave**: `*/15 8-21 * * *` → minutos 0, 15, 30 y 45 de cada hora entre las 8 y las 21, todos los días.

- **Comportamiento**: Cada 15 minutos, en horario de atención, arranca una corrida sin datos propios.

- **Salidas**: Un ítem vacío por corrida, a `Dentistas a revisar` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (nodo de inicio).
  - Nodo(s) siguiente(s): `Dentistas a revisar` (Output 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Apagado a propósito**: `active: false`, `activeVersionId: null`, `triggerCount: 0`. Se prende en el paso 46.
  - **Zona horaria**: el cron se evalúa en la zona del workflow, no en la de la instancia (Nueva York). Al duplicar el workflow desde `Enviar cierre de día` se había perdido `settings.timezone`; Dueño lo corrigió a mano antes de probar (paso 34c). Hoy está puesto.
  - **Nombre**: se llama `Schedule Trigger1` por venir de un duplicado.
  - Ajustes: `saveDataSuccessExecution: none` (no guarda las ejecuciones exitosas, para no llenar la base con corridas cada 15 min), `callerPolicy: workflowsFromSameOwner`, `availableInMCP: false`, `timeSavedMode: fixed`. **Sin `settings.errorWorkflow`** (ver "A confirmar").

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
