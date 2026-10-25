# Nodo 06: ¿Sync exitosa? (Cancelar turno (dentista))

- **ID en n8n**: `74296567-5083-459c-9025-eaf2cb706345`

- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).

- **Tipo**: If (`n8n-nodes-base.if`, v2.3)

- **Nombre visible**: ¿Sync exitosa?

- **Grupo funcional**: Bifurcación según resultado de la sincronización con Calendar

- **Estado**: Productivo.

- **Descripción**:

  Evalúa si `Call 'Sincronizar turno con Calendar'` borró bien el evento.

- **Rol en el sistema**:

  A diferencia de "Agendar"/"Reagendar" (dentista), acá **ambas** ramas
  confirman la cancelación al dentista — la única diferencia es si además se
  avisa a Dueño por Telegram del fallo de borrado (decisión 3 de
  `notificacion-acciones-dentista.md`: la cancelación en base ya es
  irreversible en este punto).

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
        "id": "0d5e433d-aa75-4f84-96dd-356def8afd8e",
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

  - Output 0 (true): sigue a `Buscar contacto en Chatwoot (cancelar dentista)`.
  - Output 1 (false): sigue a `Send a text message`.
  - Ambas rutas llegan a la cadena de aviso al paciente; la falsa pasa antes por Telegram. La respuesta de cancelación va al final del historial.

- **Salidas**:

  - El mismo ítem de entrada, dirigido a la rama correspondiente.
  - Sigue por `¿Sync exitosa?` → `Buscar contacto en Chatwoot (cancelar dentista)` (`main`, output 0 → input 0).
  - Sigue por `¿Sync exitosa?` → `Send a text message` (`main`, output 1 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Sincronizar turno con Calendar'` | `main` / 0 | `¿Sync exitosa?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 0 | `Buscar contacto en Chatwoot (cancelar dentista)` / 0 |
  | `¿Sync exitosa?` | `main` / 1 | `Send a text message` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - La conexión de cada salida está en la tabla; no hay respuesta en paralelo con la cadena de aviso.

- **Historial de cambios**:

  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W6 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:02:01.640Z`.
