# Nodo 06: Sacar asignación

- **ID en n8n**: `e0f7cde4-3583-4787-8021-0b0cf4dd98d9`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Sacar asignación
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Envía assignee_id:null a Chatwoot para desasignar la charla.
- **Rol en el sistema**: Si falla, no sigue a quitar necesita-dentista; evita dejar un asignado sin esa excepción del gate.
- **Credenciales**: Header Auth - Agente (chatwoot admin) (`Go0HhtlskCjSC2sV`, httpHeaderAuth).
- **Entradas**: `¿Tiene asignado?` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "method": "POST",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Datos de la charla').item.json.account_id }}/conversations/{{ $('Datos de la charla').item.json.conversation_id }}/assignments",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "sendHeaders": true,
  "headerParameters": {
    "parameters": [
      {
        "name": "Content-Type",
        "value": "application/json"
      }
    ]
  },
  "sendBody": true,
  "contentType": "json",
  "specifyBody": "json",
  "jsonBody": "={{ { assignee_id: null } }}",
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Envía assignee_id:null a Chatwoot para desasignar la charla.
- **Salidas**: Éxito (0) a Leer etiquetas actuales; error (1) a Avisar falla al devolver.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Tiene asignado?` | main / 0 | `Sacar asignación` / 0 |
| `Sacar asignación` | main / 0 | `Leer etiquetas actuales` / 0 |
| `Sacar asignación` | main / 1 | `Avisar falla al devolver` / 0 |

- **Manejo de errores (configuración)**: `onError=continueErrorOutput`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`.
- **Notas / gotchas**: Si falla, no sigue a quitar necesita-dentista; evita dejar un asignado sin esa excepción del gate.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Envía assignee_id:null a Chatwoot para desasignar la charla.
