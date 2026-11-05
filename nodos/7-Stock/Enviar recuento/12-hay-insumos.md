# Nodo 12: ¿Hay insumos?

- **ID en n8n**: `0d12eab7-eb0b-4846-bbfd-abae28fdda51`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Hay insumos?
- **Grupo funcional**: Enviar recuento, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:39:09.003Z`.

- **Descripción**: Con total mayor que 0 verifica conversación. Con total 0 vuelve al loop sin mandar recuento ni aviso de falta de conversación.
- **Rol en el sistema**: Evita mandar un recuento vacío a un consultorio sin insumos activos.
- **Credenciales**: N/A.
- **Entradas**: `¿Falló la consulta de insumos?` (main, salida 1 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "strict",
      "version": 3
    },
    "conditions": [
      {
        "id": "tanda4-hay-insumos",
        "leftValue": "={{ $json.total }}",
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
- **Comportamiento**: Con total mayor que 0 verifica conversación. Con total 0 vuelve al loop sin mandar recuento ni aviso de falta de conversación.
- **Salidas**: El ítem entrante sin transformar: true por salida 0, false por salida 1; solo se ejecuta la rama que cumple la condición.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Falló la consulta de insumos?` (main, salida 1 → entrada 0)
  - Nodo(s) siguiente(s):
  - `¿Tiene conversación?` (main, salida 0 → entrada 0).
  - `Loop Over Items1` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
