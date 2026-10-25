# Nodo 06: ¿Sync exitosa?

- **ID en n8n**: `3729f604-15f2-4f0b-80f2-151e5d719781`

- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)

- **Tipo**: If (`n8n-nodes-base.if`, v2.3)

- **Nombre visible**: ¿Sync exitosa?

- **Grupo funcional**: Sincronización con Google Calendar

- **Estado**: Productivo

- **Descripción**:

  Bifurca según si el borrado del evento en Google Calendar salió bien.

- **Rol en el sistema**:

  Decide si solo se responde éxito, o si además hay que avisarle a Dueño
  por Telegram que el evento no se pudo borrar.

- **Credenciales**:

  N/A

- **Entradas**:

  - Ítem de `Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?` (`main`, output 0 → input 0).
  - Recibe `{ sync_exitosa: boolean }` del sub-workflow de Calendar.

- **Parámetros técnicos**:

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "strict",
      "version": 3
    },
    "conditions": [
      {
        "id": "455b130e-726f-48b0-ae5e-7f9725e46841",
        "leftValue": "={{ $json.sync_exitosa }}",
        "rightValue": "",
        "operator": {
          "type": "boolean",
          "operation": "true",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**:

```text
={{ $json.sync_exitosa }}
```

- **Comportamiento**:

  - Output 0 (true): sigue a `Responder cancelación confirmada`.
  - Output 1 (false): sigue a `Avisar fallo de borrado en Calendar`.
  - Si Calendar falla, primero intenta avisar por Telegram y después confirma la cancelación.

- **Salidas**:

  - El mismo ítem de entrada, dirigido a la rama correspondiente.
  - Sigue por `¿Sync exitosa?` → `Responder cancelación confirmada` (`main`, output 0 → input 0).
  - Sigue por `¿Sync exitosa?` → `Avisar fallo de borrado en Calendar` (`main`, output 1 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Sincronizar turno con Calendar'` | `main` / 0 | `¿Sync exitosa?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 0 | `Responder cancelación confirmada` / 0 |
  | `¿Sync exitosa?` | `main` / 1 | `Avisar fallo de borrado en Calendar` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - La conexión de cada salida está en la tabla; no hay respuesta en paralelo con la cadena de aviso.

- **Historial de cambios**:

  - Fecha no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W5 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:52.025Z`.
