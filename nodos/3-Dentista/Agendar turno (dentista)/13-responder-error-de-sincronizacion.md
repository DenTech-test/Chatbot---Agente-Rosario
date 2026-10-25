# Nodo 13: Responder error de sincronización

- **ID en n8n**: `10c637ff-a4ba-4c77-a73b-8708c38d7d6b`

- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).

- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)

- **Nombre visible**: Responder error de sincronización

- **Grupo funcional**: Respuesta de error al agente

- **Estado**: Productivo.

- **Descripción**:

  Arma la respuesta de error que recibe el `AI Agent` cuando falló la
  sincronización con Calendar.

- **Rol en el sistema**:

  Le da al dentista un mensaje claro para reintentar, en vez de que el
  sub-workflow termine en un error técnico sin explicación.

- **Credenciales**: N/A.

- **Entradas**:

  - Ítem de `Send a text message` → `Responder error de sincronización` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "5df8076a-b3e8-4729-a8dc-3bd2fac266da",
        "name": "disponible",
        "value": false,
        "type": "boolean"
      },
      {
        "id": "98495b45-9a33-4ab7-ad9d-6114bb738cb6",
        "name": "mensaje",
        "value": "Tuve un problema para confirmar el turno en el calendario, no quedó agendado. Probá de nuevo en un momento.",
        "type": "string"
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave**:

  N/A (valores fijos).

- **Comportamiento**:

  - Reemplaza el ítem entrante por los campos configurados. Es la respuesta final de negocio, después de completar la cadena que lo precede.

- **Salidas**:

```json
{
  "disponible": false,
  "mensaje": "Tuve un problema para confirmar el turno en el calendario, no quedó agendado. Probá de nuevo en un momento."
}
```

  - Nodo terminal; devuelve este objeto al workflow que lo invocó.

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Send a text message` | `main` / 0 | `Responder error de sincronización` / 0 |

  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - La respuesta queda después del aviso o su historial; el resultado del último servicio ya no reemplaza el objeto que recibe el agente.

- **Historial de cambios**:

  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W2 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
