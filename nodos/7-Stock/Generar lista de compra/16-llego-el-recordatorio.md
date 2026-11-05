# Nodo 16: ¿Llegó el recordatorio?

- **ID en n8n**: `d8ca6a77-4234-4333-b34f-d53288607999`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Llegó el recordatorio?
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Con enviados mayor que 0 marca recordada_at; si nadie recibió avisa por Telegram sin marcar.
- **Rol en el sistema**: Es la condición que separa "recordatorio entregado" de "volver a intentar".
- **Credenciales**: N/A.
- **Entradas**: `Call 'Avisar a dentistas del consultorio'1` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "looseTypeValidation": true,
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "loose",
      "version": 3
    },
    "conditions": [
      {
        "id": "condition-0",
        "leftValue": "={{ $json.enviados }}",
        "rightValue": 0,
        "operator": {
          "type": "number",
          "operation": "gt"
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Con enviados mayor que 0 marca recordada_at; si nadie recibió avisa por Telegram sin marcar.
- **Salidas**: El ítem entrante sin transformar: true por salida 0, false por salida 1; solo se ejecuta la rama que cumple la condición.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Avisar a dentistas del consultorio'1` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Marcar recordatorio enviado` (main, salida 0 → entrada 0).
  - `Avisar recordatorio sin entregar por telegram` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
