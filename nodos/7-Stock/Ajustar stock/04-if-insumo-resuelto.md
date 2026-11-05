# Nodo 04: If: ¿insumo resuelto?

- **ID en n8n**: `a3d500de-1d35-4480-bc68-01503a2f6392`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: If: ¿insumo resuelto?
- **Grupo funcional**: Ajustar stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-10-22T03:22:13.327Z`.

- **Descripción**: Si resultado es ok, pasa directamente a Actualizar stock_actual. En false devuelve Respuesta no encontrado sin escribir.
- **Rol en el sistema**: Evita registrar un movimiento y tocar `stock_actual` cuando el insumo no existe o no es del consultorio.
- **Credenciales**: N/A.
- **Entradas**: `Evaluar coincidencias` (main, salida 0 → entrada 0)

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
        "id": "1bcadef7-eb21-4457-ba49-e712afd6e1e0",
        "leftValue": "={{$json.resultado}}",
        "rightValue": "ok",
        "operator": {
          "type": "string",
          "operation": "equals",
          "name": "filter.operator.equals"
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Si resultado es ok, pasa directamente a Actualizar stock_actual. En false devuelve Respuesta no encontrado sin escribir.
- **Salidas**: El ítem entrante sin transformar: true por salida 0, false por salida 1; solo se ejecuta la rama que cumple la condición.

- **Conexiones**:
  - Nodo(s) anterior(es): `Evaluar coincidencias` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Actualizar stock_actual` (main, salida 0 → entrada 0).
  - `Respuesta no encontrado` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: La rama false (salida 1) termina en `Respuesta no encontrado`: conserva el mensaje de `Evaluar coincidencias` y devuelve `{ resultado: "no_encontrado", mensaje }` sin registrar movimientos ni cambiar el saldo.

## Historial de cambios

- 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
  - 2026-10-06 (tanda 1): Conectada la rama false a `Respuesta no encontrado`. Verificado contra la versión publicada
    `e05f410f-417f-40e6-8f8c-a6811badf131` (updatedAt 2026-10-06T22:18:24.161Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
