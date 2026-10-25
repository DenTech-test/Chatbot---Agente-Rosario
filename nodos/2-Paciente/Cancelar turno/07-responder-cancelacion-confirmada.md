# Nodo 07: Responder cancelación confirmada

- **ID en n8n**: `6201d733-e560-4497-8467-a27c349eb52b`

- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)

- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)

- **Nombre visible**: Responder cancelación confirmada

- **Grupo funcional**: Respuesta al agente

- **Estado**: Productivo

- **Descripción**:

  Arma la respuesta de éxito para "Cerebro del agente" — el turno quedó
  cancelado en base de datos, haya salido bien o mal el borrado en
  Calendar.

- **Rol en el sistema**:

  Es el mensaje que recibe el paciente confirmando la cancelación.

- **Credenciales**:

  N/A

- **Entradas**:

  - Ítem de `¿Sync exitosa?` → `Responder cancelación confirmada` (`main`, output 0 → input 0).
  - Ítem de `Avisar fallo de borrado en Calendar` → `Responder cancelación confirmada` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "de518ed4-cab9-4876-8d0e-8fdf87fa07e1",
        "name": "cancelado",
        "value": true,
        "type": "boolean"
      },
      {
        "id": "c0528e7d-4879-4d54-aace-ecb3cc2430a0",
        "name": "mensaje",
        "value": "Listo, tu turno quedó cancelado.",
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
  "cancelado": true,
  "mensaje": "Listo, tu turno quedó cancelado."
}
```

  - Nodo terminal; devuelve este objeto al workflow que lo invocó.

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 0 | `Responder cancelación confirmada` / 0 |
  | `Avisar fallo de borrado en Calendar` | `main` / 0 | `Responder cancelación confirmada` / 0 |

  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - Confirma la cancelación aunque falle Calendar: el turno ya está cancelado en la base.

- **Historial de cambios**:

  - Fecha no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W5 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:52.025Z`.
