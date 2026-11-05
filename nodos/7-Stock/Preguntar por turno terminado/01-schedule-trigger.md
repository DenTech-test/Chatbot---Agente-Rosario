# Nodo 01: Schedule Trigger

- **ID en n8n**: `9870c780-a405-40b6-8c99-25ebd21c13cf`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: `n8n-nodes-base.scheduleTrigger` (v1.4).
- **Nombre visible**: Schedule Trigger
- **Grupo funcional**: Preguntar por turno terminado, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:32.255Z`.

- **Descripción**: Dispara según las reglas horarias literales. El cron sigue sin publicar y apagado hasta el paso 46.
- **Rol en el sistema**: Es el reloj de la pregunta por turno terminado. Corre seguido para poder preguntar 15 minutos después de que termina cada turno, sin depender de una hora fija (decisión 32). Se saltea las 20:00 en punto.
- **Credenciales**: N/A.
- **Entradas**: None (trigger o subnodo de IA).

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "rule": {
    "interval": [
      {
        "field": "cronExpression",
        "expression": "*/15 8-19,21 * * *"
      },
      {
        "field": "cronExpression",
        "expression": "15,30,45 20 * * *"
      }
    ]
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Cada 15 minutos de 8 a 19:45, a las 20:15, 20:30 y 20:45, y de 21 a 21:45, en hora de {{CIUDAD}}; arranca una corrida sin datos propios.
- **Salidas**: Ítem temporal del Schedule Trigger; los destinos consultan la base según sus parámetros.

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger o subnodo de IA).
  - Nodo(s) siguiente(s):
  - `Dentistas a revisar` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: Apagado a propósito: `active: false`, `activeVersionId: null`. Se prende en el paso 46. Zona horaria: el cron se evalúa en la zona del workflow, no en la de la instancia (Nueva York). Al duplicar desde `Enviar cierre de día` se había perdido `settings.timezone`; se corrigió antes de probar (paso 34c) y hoy está puesto. `saveDataSuccessExecution: none` para no llenar la base con corridas cada 15 minutos.

## Historial de cambios

- 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
