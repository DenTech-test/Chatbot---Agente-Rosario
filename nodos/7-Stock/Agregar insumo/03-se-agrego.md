# Nodo 03: ¿Se agregó?

- **ID en n8n**: `f7d03e34-4cf7-40a2-a18e-75abebcf3ebb`
- **Workflow / archivo**: "Agregar insumo" (`8vA87uY3ucUcZoJ7`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Se agregó?
- **Grupo funcional**: Agregar insumo, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-11-01T01:39:15.830Z`.

- **Descripción**: Evalúa resultado.resultado igual a ok. Solo true sincroniza la pantalla; false entrega Respuesta directamente, sin llamar a Sincronizar.
- **Rol en el sistema**: Evita sincronizar la planilla cuando no se agregó nada.
- **Credenciales**: N/A.
- **Entradas**: `Agregar insumo a la base` (main, salida 0 → entrada 0)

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
        "id": "tanda3-se-agrego",
        "leftValue": "={{ $json.resultado.resultado }}",
        "rightValue": "ok",
        "operator": {
          "type": "string",
          "operation": "equals"
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Evalúa resultado.resultado igual a ok. Solo true sincroniza la pantalla; false entrega Respuesta directamente, sin llamar a Sincronizar.
- **Salidas**: El ítem entrante sin transformar: true por salida 0, false por salida 1; solo se ejecuta la rama que cumple la condición.

- **Conexiones**:
  - Nodo(s) anterior(es): `Agregar insumo a la base` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Call 'Sincronizar pantalla de stock'` (main, salida 0 → entrada 0).
  - `Respuesta` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
