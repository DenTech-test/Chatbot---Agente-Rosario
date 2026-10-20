# Nodo 01: Al resolver en Chatwoot

- **ID en n8n**: `824a78ce-0dc5-448b-96c1-86f03e636616`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.webhook`, v2.
- **Nombre visible**: Al resolver en Chatwoot
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Recibe el webhook POST de Chatwoot cuando cambia el estado de una charla.
- **Rol en el sistema**: Solo procesa cambios a resolved tras el If; path documentado como <WEBHOOK_PATH>.
- **Credenciales**: N/A.
- **Entradas**: None; evento externo de Chatwoot en body. Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "httpMethod": "POST",
  "path": "<WEBHOOK_PATH>",
  "responseMode": "onReceived",
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo. N/A: sin expresiones.
- **Comportamiento**: Recibe el webhook POST de Chatwoot cuando cambia el estado de una charla.
- **Salidas**: Payload en body; respuesta inmediata onReceived.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Al resolver en Chatwoot` | main / 0 | `¿Se resolvió?` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: Solo procesa cambios a resolved tras el If; path documentado como <WEBHOOK_PATH>.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Recibe el webhook POST de Chatwoot cuando cambia el estado de una charla.
