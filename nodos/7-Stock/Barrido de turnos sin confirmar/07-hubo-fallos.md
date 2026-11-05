# Nodo 07: ¿Hubo fallos?

- **ID en n8n**: `3ec91a0b-12a5-4e08-b203-ab0f0e23793e`
- **Workflow / archivo**: "Barrido de turnos sin confirmar" (`E4G8z2LvH7jl2XnI`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Hubo fallos?
- **Grupo funcional**: Barrido de turnos sin confirmar, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:43.175Z`.

- **Descripción**: True manda un resumen por Telegram; false termina sin aviso. No vuelve a ejecutar cierres.
- **Rol en el sistema**: Evita avisar cuando el barrido salió bien.
- **Credenciales**: N/A.
- **Entradas**: `Resumir barrido` (main, salida 0 → entrada 0)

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
        "id": "tanda3-hubo-fallos",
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
- **Comportamiento**: True manda un resumen por Telegram; false termina sin aviso. No vuelve a ejecutar cierres.
- **Salidas**: El ítem entrante sin transformar: true por salida 0, false por salida 1; solo se ejecuta la rama que cumple la condición.

- **Conexiones**:
  - Nodo(s) anterior(es): `Resumir barrido` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Avisar fallas del barrido por telegram` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
