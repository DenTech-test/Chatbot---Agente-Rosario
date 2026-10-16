# Nodo 04: Buscar conversaciones

- **ID en n8n**: `2ce6712c-a0cd-4768-8e53-d4958772c352`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Buscar conversaciones.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Consulta las conversaciones del primer contacto encontrado.

- **Rol en el sistema**: Permite responder en un hilo ya existente.

- **Credenciales**:
  - `Header Auth - Agente (chatwoot admin)` (ID `Go0HhtlskCjSC2sV`, tipo `httpHeaderAuth`).

- **Entradas**: Primer `payload[0].id` de Buscar contacto en Chatwoot.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "method": "GET",
  "url": "=<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ $('Buscar contacto en Chatwoot').item.json.payload[0].id }}/conversations",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "options": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
=<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ $('Buscar contacto en Chatwoot').item.json.payload[0].id }}/conversations
```

- **Comportamiento**: Consulta las conversaciones del primer contacto encontrado. No filtra bandeja ni estado; ante error Elegir conversación usa una lista vacía.

- **Salidas**: Respuesta HTTP con `payload` (conversaciones), o error por salida normal.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Encontró contacto?` | `main` / 0 | `Buscar conversaciones` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar conversaciones` | `main` / 0 | `Elegir conversación` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`.
  - `alwaysOutputData`: true.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - No filtra bandeja ni estado; ante error Elegir conversación usa una lista vacía.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

