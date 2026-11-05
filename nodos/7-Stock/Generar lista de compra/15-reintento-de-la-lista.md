# Nodo 15: Reintento de la lista

- **ID en n8n**: `05b81432-3b11-4854-b39b-b7eaf0c9554b`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.scheduleTrigger` (v1.4).
- **Nombre visible**: Reintento de la lista
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Vuelve a consultar a las 13:00 y 17:00 los consultorios que compran mañana. Las marcas de entrega evitan reenviar a los que ya recibieron.
- **Rol en el sistema**: Da una segunda y tercera oportunidad en el mismo día sin que nadie intervenga.
- **Credenciales**: N/A.
- **Entradas**: None (trigger o subnodo de IA).

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "rule": {
    "interval": [
      {
        "field": "days",
        "daysInterval": 1,
        "triggerAtHour": 13,
        "triggerAtMinute": 0
      },
      {
        "field": "days",
        "daysInterval": 1,
        "triggerAtHour": 17,
        "triggerAtMinute": 0
      }
    ]
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Vuelve a consultar a las 13:00 y 17:00 los consultorios que compran mañana. Las marcas de entrega evitan reenviar a los que ya recibieron.
- **Salidas**: Ítem temporal del Schedule Trigger; los destinos consultan la base según sus parámetros.

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger o subnodo de IA).
  - Nodo(s) siguiente(s):
  - `Consultorios que compran mañana` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
