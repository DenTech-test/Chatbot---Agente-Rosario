# Nodo 14: ¿Falló la consulta de insumos?

- **ID en n8n**: `9965f39d-8aaf-4ca8-aff7-a752e3157c77`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Falló la consulta de insumos?
- **Grupo funcional**: Enviar recuento, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:39:09.003Z`.

- **Descripción**: Evalúa fallo después de Agrupar insumos. True manda un solo aviso de consulta y vuelve al loop; false revisa si hay insumos.
- **Rol en el sistema**: Distingue "falló la consulta" de "no hay insumos", que sin esto se verían iguales.
- **Credenciales**: N/A.
- **Entradas**: `Agrupar insumos` (main, salida 0 → entrada 0)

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
        "id": "tanda3-fallo-consulta-insumos",
        "leftValue": "={{ $json.fallo }}",
        "rightValue": "",
        "operator": {
          "type": "boolean",
          "operation": "true",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Evalúa fallo después de Agrupar insumos. True manda un solo aviso de consulta y vuelve al loop; false revisa si hay insumos.
- **Salidas**: El ítem entrante sin transformar: true por salida 0, false por salida 1; solo se ejecuta la rama que cumple la condición.

- **Conexiones**:
  - Nodo(s) anterior(es): `Agrupar insumos` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Avisar falla de insumos por telegram` (main, salida 0 → entrada 0).
  - `¿Hay insumos?` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
