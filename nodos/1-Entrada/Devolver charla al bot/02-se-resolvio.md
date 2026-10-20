# Nodo 02: ¿Se resolvió?

- **ID en n8n**: `cc862311-fa2b-4325-84da-4432cfd4e114`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Se resolvió?
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Filtra event=conversation_status_changed y status=resolved, combinador and.
- **Rol en el sistema**: Otros eventos y estados terminan sin modificar Redis ni Chatwoot.
- **Credenciales**: N/A.
- **Entradas**: `Al resolver en Chatwoot` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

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
        "leftValue": "={{ $json.body.event }}",
        "rightValue": "conversation_status_changed",
        "operator": {
          "type": "string",
          "operation": "equals"
        }
      },
      {
        "leftValue": "={{ $json.body.status }}",
        "rightValue": "resolved",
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

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Filtra event=conversation_status_changed y status=resolved, combinador and.
- **Salidas**: True (0) a Datos de la charla; false (1) sin conexión.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Al resolver en Chatwoot` | main / 0 | `¿Se resolvió?` / 0 |
| `¿Se resolvió?` | main / 0 | `Datos de la charla` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: Otros eventos y estados terminan sin modificar Redis ni Chatwoot.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Filtra event=conversation_status_changed y status=resolved, combinador and.
