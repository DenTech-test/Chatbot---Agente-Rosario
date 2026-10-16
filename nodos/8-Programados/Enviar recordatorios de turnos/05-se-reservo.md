# Nodo 05: ¿Se reservó?

- **ID en n8n**: `577f1cbb-a91c-4a85-977a-dabe81109a66`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.if`, v2.2.
- **Nombre visible**: ¿Se reservó?.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Envía solo si la reserva devolvió id.

- **Rol en el sistema**: No manda un aviso repetido ni uno cuyo turno cambió antes de reservar.

- **Credenciales**:
  - N/A.

- **Entradas**: `{ id }` o ítem vacío de Reservar aviso.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "strict",
      "version": 2
    },
    "conditions": [
      {
        "leftValue": "={{ Boolean($json.id) }}",
        "rightValue": true,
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

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
={{ Boolean($json.id) }}
```

- **Comportamiento**: Envía solo si la reserva devolvió id. Boolean($json.id) evita mandar cuando ON CONFLICT o la relectura del turno devuelve 0 filas.

- **Salidas**: Ítem original: true (0) hacia Armar recordatorio; false (1) vuelve al loop.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Reservar aviso` | `main` / 0 | `¿Se reservó?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Se reservó?` | `main` / 0 | `Armar recordatorio` / 0 |
  | `¿Se reservó?` | `main` / 1 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - Boolean($json.id) evita mandar cuando ON CONFLICT o la relectura del turno devuelve 0 filas.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

