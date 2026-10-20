# Nodo 10: Leer etiquetas de la charla

- **ID en n8n**: `368a413a-2843-419f-a0e0-020434643b23`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Leer etiquetas de la charla
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.
- **Descripción**: Consulta las etiquetas actuales de la charla del paciente antes de asignarla.
- **Rol en el sistema**: La decisión usa una lectura actual, para no asignar una charla cuya derivación ya se resolvió.
- **Credenciales**: Header Auth - Agente (chatwoot admin) (`Go0HhtlskCjSC2sV`, httpHeaderAuth).
- **Entradas**: `¿Qué hacer con la asignación?` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "method": "GET",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.paciente_conversation_id }}/labels",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "sendHeaders": false,
  "sendBody": false,
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Consulta las etiquetas actuales de la charla del paciente antes de asignarla.
- **Salidas**: Respuesta de Chatwoot { payload: array de etiquetas }; error por output 1.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Qué hacer con la asignación?` | main / 0 | `Leer etiquetas de la charla` / 0 |
| `Leer etiquetas de la charla` | main / 0 | `¿Tiene la etiqueta de derivación?` / 0 |
| `Leer etiquetas de la charla` | main / 1 | `Avisar asignación pendiente` / 0 |

- **Manejo de errores (configuración)**: `onError=continueErrorOutput`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`.
- **Notas / gotchas**: La decisión usa una lectura actual, para no asignar una charla cuya derivación ya se resolvió.
- **Versión consultada**: `updatedAt=2026-10-19T15:54:12.670Z`; `activeVersionId=9f06d430-5814-4086-9b3b-e072c28d0e38`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Consulta las etiquetas actuales de la charla del paciente antes de asignarla.
