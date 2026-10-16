# Nodo 05: Elegir conversación

- **ID en n8n**: `485797cd-171b-4d5b-a62d-b82f368c2cf6`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Elegir conversación.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Elige la conversación con mayor last_activity_at.

- **Rol en el sistema**: Usa el hilo con actividad más reciente, como se decidió en el plan.

- **Credenciales**:
  - N/A.

- **Entradas**: Lista `payload` de Buscar conversaciones.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "mode": "runOnceForAllItems",
  "language": "javaScript"
}
```

`jsCode` completo:

```javascript
const lista = $input.first().json.payload || [];
const ordenadas = [...lista].sort((a, b) => (b.last_activity_at || 0) - (a.last_activity_at || 0));
const id = ordenadas.length ? ordenadas[0].id : null;
return [{ json: { conversation_id: id ? String(id) : null } }];
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
  - N/A.

- **Comportamiento**: Elige la conversación con mayor last_activity_at. Ordena una copia descendente; falta de last_activity_at vale 0. Resultados de Probar (c): con varias conversaciones puede elegir otra que la fijada en probar.py.

- **Salidas**: `{ conversation_id: string | null }`.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar conversaciones` | `main` / 0 | `Elegir conversación` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Elegir conversación` | `main` / 0 | `¿Tiene conversación?` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - Ordena una copia descendente; falta de last_activity_at vale 0. Resultados de Probar (c): con varias conversaciones puede elegir otra que la fijada en probar.py.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

