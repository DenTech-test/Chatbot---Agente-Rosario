# Nodo 11: ¿Se marcó?

- **ID en n8n**: `3b4d1602-4f3c-46fb-9028-d6d9e82f6092`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Se marcó?
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Comprueba Boolean($json.id). True cancela el turno; false vuelve al loop sin cancelar ni avisar.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - N/A.

- **Entradas**: `{ id }` o `{}` desde Marcar renegociación vencida (alwaysOutputData activo).

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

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
        "id": "se-marco",
        "leftValue": "={{ Boolean($json.id) }}",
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

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ Boolean($json.id) }}
```

- **Comportamiento**: Comprueba Boolean($json.id). True cancela el turno; false vuelve al loop sin cancelar ni avisar.

- **Salidas**: Output 0: condición verdadera. Output 1: condición falsa; conserva el ítem evaluado. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Marcar renegociación vencida` | `main` / 0 | `¿Se marcó?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Se marcó?` | `main` / 0 | `Call 'Cancelar turno'` / 0 |
  | `¿Se marcó?` | `main` / 1 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Comprueba Boolean($json.id). True cancela el turno; false vuelve al loop sin cancelar ni avisar. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
