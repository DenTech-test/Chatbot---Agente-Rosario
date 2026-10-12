# Nodo 05: ¿Tiene conversación?

- **ID en n8n**: `bdee4d68-acc3-434e-a920-1195edf2addd`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Tiene conversación?
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.

- **Descripción**: Envía por WhatsApp solo si tipo == whatsapp. sin_conversacion y sin_dentistas van a Telegram.

- **Rol en el sistema**: Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram.

- **Credenciales**:
  - N/A.

- **Entradas**: `{ tipo, mensaje, dentista_nombre, telefono, conversation_id, account_id, motivo }` desde Armar avisos; sin dentistas, `{ tipo: "sin_dentistas", motivo }`.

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
        "id": "tipo-whatsapp",
        "leftValue": "={{ $json.tipo }}",
        "rightValue": "whatsapp",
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

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ $json.tipo }}
```

- **Comportamiento**: Envía por WhatsApp solo si tipo == whatsapp. sin_conversacion y sin_dentistas van a Telegram.

- **Salidas**: Output 0: condición verdadera. Output 1: condición falsa; conserva el ítem evaluado. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Armar avisos` | `main` / 0 | `¿Tiene conversación?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Tiene conversación?` | `main` / 0 | `Enviar aviso al dentista` / 0 |
  | `¿Tiene conversación?` | `main` / 1 | `Avisar por telegram` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Workflow asíncrono con `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error); el llamador no espera su resultado. Sin turnos del paciente, el aviso puede llegar a todos los dentistas.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Envía por WhatsApp solo si tipo == whatsapp. sin_conversacion y sin_dentistas van a Telegram. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
