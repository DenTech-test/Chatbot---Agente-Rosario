# Nodo 10: ¿Sync exitosa?

- **ID en n8n**: `4c839ffc-35b8-43b1-8930-04eeb980ced9`

- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).

- **Tipo**: If (`n8n-nodes-base.if`, v2.3)

- **Nombre visible**: ¿Sync exitosa?

- **Grupo funcional**: Bifurcación según resultado de la sincronización con Calendar

- **Estado**: Productivo.

- **Descripción**:

  Evalúa si `Call 'Sincronizar turno con Calendar'` sincronizó bien el evento.

- **Rol en el sistema**:

  Punto donde se decide si el agendado se confirma (turno + Calendar en
  sintonía) o se revierte a `error` — no se le confirma al dentista/paciente
  un turno que en los hechos no quedó reflejado en Calendar.

- **Credenciales**: N/A.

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
        "id": "6a6fb7cd-0437-4f56-8cad-5c41f8ac0e48",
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

  - Output 0 (true): sigue a `Traer datos de contacto`.
  - Output 1 (false): sigue a `Marcar turno con error de sync`.
  - Solo la ruta de sincronización exitosa avisa al paciente y termina en `Responder éxito`; la otra marca error, intenta Telegram y devuelve el error.

- **Salidas**:

  - El mismo ítem de entrada, dirigido a la rama correspondiente.
  - Sigue por `¿Sync exitosa?` → `Traer datos de contacto` (`main`, output 0 → input 0).
  - Sigue por `¿Sync exitosa?` → `Marcar turno con error de sync` (`main`, output 1 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Sincronizar turno con Calendar'` | `main` / 0 | `¿Sync exitosa?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 0 | `Traer datos de contacto` / 0 |
  | `¿Sync exitosa?` | `main` / 1 | `Marcar turno con error de sync` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - La conexión de cada salida está en la tabla; no hay respuesta en paralelo con la cadena de aviso.

- **Historial de cambios**:

  - 2026-09-12: nodo clonado del original y recableado para además disparar
    la cadena de aviso al paciente en la rama `true`.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W2 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
