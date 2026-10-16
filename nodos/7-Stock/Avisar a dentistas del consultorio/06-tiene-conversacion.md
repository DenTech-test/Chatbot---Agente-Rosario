# Nodo 06: ¿Tiene conversación?

- **ID en n8n**: `2a85d7cc-19b7-48c2-b7b4-d6dee4eddf59`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Tiene conversación?
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:39:34.986Z`. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Comprueba conversation_id como texto. Si existe envía por Chatwoot; si no, informa por Telegram cómo iniciar el chat.
- **Rol en el sistema**: Comprueba conversation_id como texto. Si existe envía por Chatwoot; si no, informa por Telegram cómo iniciar el chat.
- **Credenciales**: N/A.
- **Entradas**: `Loop Over Items` (main, output 1 → entrada 0)

## Parámetros técnicos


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
        "id": "condition-0",
        "leftValue": "={{ $('Loop Over Items').item.json.conversation_id }}",
        "rightValue": "",
        "operator": {
          "type": "string",
          "operation": "notEmpty",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

## Expresiones clave

**`conditions.conditions[0].leftValue`**:

```text
={{ $('Loop Over Items').item.json.conversation_id }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Comprueba conversation_id como texto. Si existe envía por Chatwoot; si no, informa por Telegram cómo iniciar el chat.

## Salidas

Conserva la ficha del dentista. True (0) envía; false (1) avisa que falta conversación.

`Enviar al dentista` (main, output 0 → entrada 0); `Avisar sin conversación` (main, output 1 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Loop Over Items` (main, output 1 → entrada 0)
- **Nodo(s) siguiente(s)**: `Enviar al dentista` (main, output 0 → entrada 0); `Avisar sin conversación` (main, output 1 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
