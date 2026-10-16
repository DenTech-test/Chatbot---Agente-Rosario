# Nodo 02: Buscar contacto en Chatwoot

- **ID en n8n**: `c52b61a3-f8c5-449b-ad23-0d931e644d0f`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Buscar contacto en Chatwoot.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Busca el contacto de Chatwoot por el teléfono recibido.

- **Rol en el sistema**: Obtiene el contacto necesario para consultar sus conversaciones.

- **Credenciales**:
  - `Header Auth - Agente (chatwoot admin)` (ID `Go0HhtlskCjSC2sV`, tipo `httpHeaderAuth`).

- **Entradas**: `telefono` del trigger.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "method": "GET",
  "url": "=<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ encodeURIComponent($json.telefono) }}",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "options": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
=<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ encodeURIComponent($json.telefono) }}
```

- **Comportamiento**: Busca el contacto de Chatwoot por el teléfono recibido. Si hay varios contactos, la cadena siguiente usa `payload[0]`; no crea contactos. Con fallo HTTP continúa hacia la guarda.

- **Salidas**: Respuesta HTTP con `payload` (lista de contactos), o error por salida normal.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `When Executed by Another Workflow` | `main` / 0 | `Buscar contacto en Chatwoot` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar contacto en Chatwoot` | `main` / 0 | `¿Encontró contacto?` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`.
  - `alwaysOutputData`: true.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - Si hay varios contactos, la cadena siguiente usa `payload[0]`; no crea contactos. Con fallo HTTP continúa hacia la guarda.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

