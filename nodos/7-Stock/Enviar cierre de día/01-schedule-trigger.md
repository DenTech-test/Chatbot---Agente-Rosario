# Nodo 01: Schedule Trigger

- **ID en n8n**: `9874ce06-4414-4817-974c-0b259ee3ac4b`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: Schedule Trigger (`n8n-nodes-base.scheduleTrigger`, v1.4)
- **Nombre visible**: Schedule Trigger
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Dispara el workflow una vez por día a las 20:00.

- **Rol en el sistema**:
  Es el reloj del cierre de día: sin él nadie le preguntaría al dentista por los turnos que quedaron sin marcar. El workflow está apagado (`active: false`), así que hoy no dispara.

- **Credenciales**: N/A.

- **Entradas**: Ninguna: es el inicio del flujo.

- **Parámetros técnicos**:
  - `rule.interval`: `[{ "triggerAtHour": 20 }]`.
  - Zona: `settings.timezone` del workflow = `America/Argentina/Buenos_Aires`, o sea las 20:00 son hora de {{CIUDAD}} y no de Nueva York.

- **Expresiones clave**: N/A.

- **Comportamiento**: Cada día a las 20:00 (hora de {{CIUDAD}}) arranca la corrida, sin datos propios.

- **Salidas**: Un ítem vacío por corrida, a `Dentistas a revisar` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (nodo de inicio).
  - Nodo(s) siguiente(s): `Dentistas a revisar` (Output 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Apagado a propósito**: `active: false`, `activeVersionId: null`, `triggerCount: 1`. Se prende en el paso 46 (paso a datos reales). El 2026-09-20 y 21 estuvo activo por error y mandó un WhatsApp real a un dentista dos noches seguidas (20:00 de {{CIUDAD}}), porque su consulta filtraba por otra cosa; Dueño lo apagó y la guarda `hora_cierre_dia IS NOT NULL` quedó en la nota 02.
  - **Horario fijo**: la hora (20:00) está en el trigger; la columna `consultorios.hora_cierre_dia` solo se usa como interruptor (`IS NOT NULL`), no como horario. ⚠️ a confirmar con Dueño: ¿el cron debería leer la hora de esa columna cuando haya más de una clínica?
  - Ajustes del workflow: `callerPolicy: workflowsFromSameOwner`, `availableInMCP: false`, `timeSavedMode: fixed`. **Sin `settings.errorWorkflow`** (ver "A confirmar" del node-list).

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
