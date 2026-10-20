# Nodo 09: ¿Qué hacer con la asignación?

- **ID en n8n**: `5d2fd497-94c6-4ad9-821f-922f22c944d3`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.switch`, v3.2.
- **Nombre visible**: ¿Qué hacer con la asignación?
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.
- **Descripción**: Separa los ítems según asignacion con tres reglas string equals, sensibles a mayúsculas.
- **Rol en el sistema**: fallbackOutput=none. La salida no no asigna charlas de pacientes sin dentista propio.
- **Credenciales**: N/A.
- **Entradas**: `Armar avisos` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "mode": "rules",
  "rules": {
    "values": [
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
              "leftValue": "={{ $json.asignacion }}",
              "rightValue": "asignar",
              "operator": {
                "type": "string",
                "operation": "equals"
              }
            }
          ],
          "combinator": "and"
        },
        "renameOutput": true,
        "outputKey": "asignar"
      },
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
              "leftValue": "={{ $json.asignacion }}",
              "rightValue": "falta_agente",
              "operator": {
                "type": "string",
                "operation": "equals"
              }
            }
          ],
          "combinator": "and"
        },
        "renameOutput": true,
        "outputKey": "falta_agente"
      },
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
              "leftValue": "={{ $json.asignacion }}",
              "rightValue": "no",
              "operator": {
                "type": "string",
                "operation": "equals"
              }
            }
          ],
          "combinator": "and"
        },
        "renameOutput": true,
        "outputKey": "no"
      }
    ]
  },
  "options": {
    "fallbackOutput": "none"
  }
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Separa los ítems según asignacion con tres reglas string equals, sensibles a mayúsculas.
- **Salidas**: Output 0 asignar; output 1 falta_agente; output 2 no termina sin conexión.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Armar avisos` | main / 0 | `¿Qué hacer con la asignación?` / 0 |
| `¿Qué hacer con la asignación?` | main / 0 | `Leer etiquetas de la charla` / 0 |
| `¿Qué hacer con la asignación?` | main / 1 | `Avisar asignación pendiente` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: fallbackOutput=none. La salida no no asigna charlas de pacientes sin dentista propio.
- **Versión consultada**: `updatedAt=2026-10-19T15:54:12.670Z`; `activeVersionId=9f06d430-5814-4086-9b3b-e072c28d0e38`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Separa los ítems según asignacion con tres reglas string equals, sensibles a mayúsculas.
