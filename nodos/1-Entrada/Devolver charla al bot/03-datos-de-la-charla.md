# Nodo 03: Datos de la charla

- **ID en n8n**: `30dbe23a-2a8c-4368-a325-8c54ea6a55c6`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Datos de la charla
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Extrae cuenta, conversación, presencia de asignado y etiquetas del evento.
- **Rol en el sistema**: includeOtherFields=false. etiquetas es informativo; la eliminación usa una lectura HTTP actual.
- **Credenciales**: N/A.
- **Entradas**: `¿Se resolvió?` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "mode": "manual",
  "assignments": {
    "assignments": [
      {
        "id": "datos-0",
        "name": "account_id",
        "type": "number",
        "value": "={{ $json.body.account?.id ?? $json.body.account_id }}"
      },
      {
        "id": "datos-1",
        "name": "conversation_id",
        "type": "number",
        "value": "={{ $json.body.id }}"
      },
      {
        "id": "datos-2",
        "name": "tiene_asignado",
        "type": "boolean",
        "value": "={{ !!$json.body.meta?.assignee }}"
      },
      {
        "id": "datos-3",
        "name": "etiquetas",
        "type": "array",
        "value": "={{ $json.body.labels || [] }}"
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Extrae cuenta, conversación, presencia de asignado y etiquetas del evento.
- **Salidas**: {account_id:number,conversation_id:number,tiene_asignado:boolean,etiquetas:array}.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Se resolvió?` | main / 0 | `Datos de la charla` / 0 |
| `Datos de la charla` | main / 0 | `Borrar silencio del bot` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: includeOtherFields=false. etiquetas es informativo; la eliminación usa una lectura HTTP actual.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Extrae cuenta, conversación, presencia de asignado y etiquetas del evento.
