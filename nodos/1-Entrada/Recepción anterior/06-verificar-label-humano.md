# Nodo 06: Verificar label humano

- **ID en n8n**: `9fc1df10-ffbc-4023-9c40-a64fcbf6123b`
- **Workflow / archivo**: "Recepción anterior" (`v0AU0ExcDt4flZK9`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: Verificar label humano
- **Grupo funcional**: 1-Entrada — Recepción anterior.
- **Estado**: Productivo.
- **Descripción**: Permite seguir si no hay asignado O la charla tiene necesita-dentista, Y no hay flag de silencio en Redis.
- **Rol en el sistema**: La asignación de una derivación no silencia al bot por sí sola; cuando el humano escribe, Redis lo silencia. La nota interna publicada del nodo todavía describe la condición anterior sin la excepción de etiqueta: está desactualizada.
- **Credenciales**: N/A.
- **Entradas**: `Leer flag humano` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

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
        "id": "beed43a6-b82e-44cc-a858-409243df9c6a",
        "leftValue": "={{ !$('Webhook').item.json.body.conversation.meta.assignee || ($('Webhook').item.json.body.conversation.labels || []).includes('necesita-dentista') }}",
        "rightValue": "",
        "operator": {
          "type": "boolean",
          "operation": "true",
          "singleValue": true
        }
      },
      {
        "id": "c7f1a2b3-0002-4000-8000-000000000002",
        "leftValue": "={{ $('Leer flag humano').item.json.flag_humano }}",
        "rightValue": "",
        "operator": {
          "type": "string",
          "operation": "empty",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Permite seguir si no hay asignado O la charla tiene necesita-dentista, Y no hay flag de silencio en Redis.
- **Salidas**: Mismo ítem; true (0) a Edit Fields, false (1) sin conexión: el bot calla.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Leer flag humano` | main / 0 | `Verificar label humano` / 0 |
| `Verificar label humano` | main / 0 | `Edit Fields` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: La asignación de una derivación no silencia al bot por sí sola; cuando el humano escribe, Redis lo silencia. La nota interna publicada del nodo todavía describe la condición anterior sin la excepción de etiqueta: está desactualizada.
- **Versión consultada**: `updatedAt=2026-10-19T15:21:30.383Z`; `activeVersionId=ec46a592-81f2-42cc-a0e5-18f85eb2baa5`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Permite seguir si no hay asignado O la charla tiene necesita-dentista, Y no hay flag de silencio en Redis.

### Historial anterior
- 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y la referencia `Webhook1` → `Webhook`; movida a `nodos/1-Entrada/Recepción anterior/`.
