# Nodo 07: Leer etiquetas actuales

- **ID en n8n**: `f37968da-957a-42e4-8a1b-479f7e197a78`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Leer etiquetas actuales
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Lee las etiquetas vigentes de Chatwoot después de quitar o descartar la asignación.
- **Rol en el sistema**: Evita reescribir con las etiquetas viejas del webhook.
- **Credenciales**: Header Auth - Agente (chatwoot admin) (`Go0HhtlskCjSC2sV`, httpHeaderAuth).
- **Entradas**: `¿Tiene asignado?` (main, output 1 → input 0); `Sacar asignación` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "method": "GET",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Datos de la charla').item.json.account_id }}/conversations/{{ $('Datos de la charla').item.json.conversation_id }}/labels",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "sendHeaders": false,
  "sendBody": false,
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Lee las etiquetas vigentes de Chatwoot después de quitar o descartar la asignación.
- **Salidas**: {payload:array}; éxito (0) a ¿Tiene la etiqueta?; error (1) a Avisar falla al devolver.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Tiene asignado?` | main / 1 | `Leer etiquetas actuales` / 0 |
| `Sacar asignación` | main / 0 | `Leer etiquetas actuales` / 0 |
| `Leer etiquetas actuales` | main / 0 | `¿Tiene la etiqueta?` / 0 |
| `Leer etiquetas actuales` | main / 1 | `Avisar falla al devolver` / 0 |

- **Manejo de errores (configuración)**: `onError=continueErrorOutput`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`.
- **Notas / gotchas**: Evita reescribir con las etiquetas viejas del webhook.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Lee las etiquetas vigentes de Chatwoot después de quitar o descartar la asignación.
