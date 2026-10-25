# Nodo 13: Responder error de sincronización

- **ID en n8n**: `a88d8851-c791-4bb8-8a9d-754edea12ec8`

- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)

- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)

- **Nombre visible**: Responder error de sincronización

- **Grupo funcional**: Respuesta al agente — manejo de error

- **Estado**: Productivo

- **Descripción**:

  Arma la respuesta de error para "Cerebro del agente" cuando falló la
  sincronización con Calendar.

- **Rol en el sistema**:

  Es el mensaje que el agente usa para avisarle al paciente que el turno
  no quedó agendado, sin exponer detalle técnico.

- **Credenciales**:

  N/A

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

  - Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W1 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:19.238Z`.
