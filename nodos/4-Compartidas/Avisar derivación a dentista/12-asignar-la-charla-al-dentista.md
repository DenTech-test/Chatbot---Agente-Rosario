# Nodo 12: Asignar la charla al dentista

- **ID en n8n**: `bc64d58a-a1a7-4408-9db5-da95e4da0236`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Asignar la charla al dentista
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.
- **Descripción**: Asigna la charla del paciente al usuario de Chatwoot del dentista elegido.
- **Rol en el sistema**: URL y assignee_id leen Armar avisos por item: la entrada inmediata contiene las etiquetas, no los datos originales.
- **Credenciales**: Header Auth - Agente (chatwoot admin) (`Go0HhtlskCjSC2sV`, httpHeaderAuth).
- **Entradas**: `¿Tiene la etiqueta de derivación?` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "method": "POST",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Armar avisos').item.json.account_id }}/conversations/{{ $('Armar avisos').item.json.paciente_conversation_id }}/assignments",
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
  "jsonBody": "={{ { assignee_id: $('Armar avisos').item.json.chatwoot_agent_id } }}",
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Asigna la charla del paciente al usuario de Chatwoot del dentista elegido.
- **Salidas**: Respuesta HTTP en output 0, sin continuación; error en output 1.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Tiene la etiqueta de derivación?` | main / 0 | `Asignar la charla al dentista` / 0 |
| `Asignar la charla al dentista` | main / 1 | `Avisar asignación pendiente` / 0 |

- **Manejo de errores (configuración)**: `onError=continueErrorOutput`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`.
- **Notas / gotchas**: URL y assignee_id leen Armar avisos por item: la entrada inmediata contiene las etiquetas, no los datos originales.
- **Versión consultada**: `updatedAt=2026-10-19T15:54:12.670Z`; `activeVersionId=9f06d430-5814-4086-9b3b-e072c28d0e38`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Asigna la charla del paciente al usuario de Chatwoot del dentista elegido.
