# Nodo 12: ¿Se canceló?

- **ID en n8n**: `a04c85d1-48d2-4220-b50f-e249852c371b`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Se canceló?
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Solo continúa al aviso al paciente cuando cancelado === true. Si no, avisa por Telegram que el turno no estaba vigente y conserva vencida.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - N/A.

- **Entradas**: Resultado regular de Cancelar turno, con `cancelado` booleano y motivo en el caso no vigente.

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
        "id": "se-cancelo",
        "leftValue": "={{ $json.cancelado === true }}",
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
={{ $json.cancelado === true }}
```

- **Comportamiento**: Solo continúa al aviso al paciente cuando cancelado === true. Si no, avisa por Telegram que el turno no estaba vigente y conserva vencida.

- **Salidas**: Output 0: condición verdadera. Output 1: condición falsa; conserva el ítem evaluado. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Cancelar turno'` | `main` / 0 | `¿Se canceló?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Se canceló?` | `main` / 0 | `¿Tiene conversación?` / 0 |
  | `¿Se canceló?` | `main` / 1 | `Avisar turno no vigente por telegram` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Solo continúa al aviso al paciente cuando cancelado === true. Si no, avisa por Telegram que el turno no estaba vigente y conserva vencida. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
