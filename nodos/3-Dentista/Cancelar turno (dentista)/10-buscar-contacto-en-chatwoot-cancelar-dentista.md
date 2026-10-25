# Nodo 10: Buscar contacto en Chatwoot (cancelar dentista)

- **ID en n8n**: `d102096d-0dd7-4c34-acf3-78b779495d61`

- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).

- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, GET)

- **Nombre visible**: Buscar contacto en Chatwoot (cancelar dentista)

- **Grupo funcional**: Aviso al paciente — búsqueda de contacto en Chatwoot

- **Estado**: Productivo.

- **Descripción**:

  Busca el contacto de Chatwoot del paciente por su teléfono.

- **Rol en el sistema**:

  Inicia la cadena que avisa al paciente de la cancelación realizada por el dentista; corre después de Calendar y antes del historial y la confirmación.

- **Credenciales**:

  - `Header Auth - Agente (chatwoot admin)` (id `Go0HhtlskCjSC2sV`).

- **Entradas**:

  - Ítem de `¿Sync exitosa?` → `Buscar contacto en Chatwoot (cancelar dentista)` (`main`, output 0 → input 0).
  - Ítem de `Send a text message` → `Buscar contacto en Chatwoot (cancelar dentista)` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ $('Traer turno').item.json.telefono_paciente }}",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "options": {}
}
```

- **Expresiones clave**:

```text
=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ $('Traer turno').item.json.telefono_paciente }}
```

- **Comportamiento**:

  - Busca el contacto de Chatwoot por `telefono_paciente` de `Traer turno`, después del resultado de Calendar (y de Telegram si falló). Inicia el aviso al paciente en serie.

- **Salidas**:

  - Respuesta de búsqueda de Chatwoot (`payload`, lista de contactos) o error por la salida regular.
  - Sigue por `Buscar contacto en Chatwoot (cancelar dentista)` → `Buscar conversación vigente (cancelar dentista)` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 0 | `Buscar contacto en Chatwoot (cancelar dentista)` / 0 |
  | `Send a text message` | `main` / 0 | `Buscar contacto en Chatwoot (cancelar dentista)` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar contacto en Chatwoot (cancelar dentista)` | `main` / 0 | `Buscar conversación vigente (cancelar dentista)` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - El host se documenta como `<CHATWOOT_HOST>`; `account_id` está fijo en `1`. El teléfono se lee de `Traer turno`, sin depender del ítem recibido de Telegram o Calendar.

- **Historial de cambios**:

  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: publicado `onError: continueRegularOutput` para la búsqueda del aviso al paciente.

- 2026-10-12: conexiones de la tanda-renegociacion verificadas contra publicado (`updatedAt` 2026-10-11T22:30:41.586Z). Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno.
  - 2026-10-25: documentado W6 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:02:01.640Z`.
