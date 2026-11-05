# Nodo 01: Schedule Trigger

- **ID en n8n**: `761b5b29-199c-4005-a329-7a9da925177b`
- **Workflow / archivo**: "Barrido de turnos sin confirmar" (`E4G8z2LvH7jl2XnI`).
- **Tipo**: `n8n-nodes-base.scheduleTrigger` (v1.4).
- **Nombre visible**: Schedule Trigger
- **Grupo funcional**: Barrido de turnos sin confirmar, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:43.175Z`.

- **Descripción**: Dispara según las reglas horarias literales. El cron sigue sin publicar y apagado hasta el paso 46.
- **Rol en el sistema**: Es el reloj del cierre automático de los turnos que ningún dentista confirmó.
- **Credenciales**: N/A.
- **Entradas**: None (trigger o subnodo de IA).

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "rule": {
    "interval": [
      {
        "triggerAtHour": 6
      }
    ]
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Dispara según las reglas horarias literales. El cron sigue sin publicar y apagado hasta el paso 46.
- **Salidas**: Ítem temporal del Schedule Trigger; los destinos consultan la base según sus parámetros.

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger o subnodo de IA).
  - Nodo(s) siguiente(s):
  - `Dentistas a revisar` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
