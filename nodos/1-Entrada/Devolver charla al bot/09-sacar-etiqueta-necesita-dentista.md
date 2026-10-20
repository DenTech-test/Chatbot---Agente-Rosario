# Nodo 09: Sacar etiqueta necesita-dentista

- **ID en n8n**: `95aef5df-4fcb-4c3f-b309-e7861c6cff32`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Sacar etiqueta necesita-dentista
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Reescribe las etiquetas actuales quitando solo necesita-dentista.
- **Rol en el sistema**: Conserva las otras etiquetas que devolvió Leer etiquetas actuales.
- **Credenciales**: Header Auth - Agente (chatwoot admin) (`Go0HhtlskCjSC2sV`, httpHeaderAuth).
- **Entradas**: `¿Tiene la etiqueta?` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "method": "POST",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Datos de la charla').item.json.account_id }}/conversations/{{ $('Datos de la charla').item.json.conversation_id }}/labels",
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
  "jsonBody": "={{ { labels: ($('Leer etiquetas actuales').item.json.payload || []).filter(e => e !== 'necesita-dentista') } }}",
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Reescribe las etiquetas actuales quitando solo necesita-dentista.
- **Salidas**: Éxito (0) termina; error (1) a Avisar falla al devolver.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Tiene la etiqueta?` | main / 0 | `Sacar etiqueta necesita-dentista` / 0 |
| `Sacar etiqueta necesita-dentista` | main / 1 | `Avisar falla al devolver` / 0 |

- **Manejo de errores (configuración)**: `onError=continueErrorOutput`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`.
- **Notas / gotchas**: Conserva las otras etiquetas que devolvió Leer etiquetas actuales.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Reescribe las etiquetas actuales quitando solo necesita-dentista.
