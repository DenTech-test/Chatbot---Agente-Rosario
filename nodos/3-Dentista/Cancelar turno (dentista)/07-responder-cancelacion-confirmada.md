# Nodo 07: Responder cancelación confirmada

- **ID en n8n**: `5ed10600-0917-4c58-ae22-f0767dec2158`

- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).

- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)

- **Nombre visible**: Responder cancelación confirmada

- **Grupo funcional**: Respuesta de éxito al agente

- **Estado**: Productivo.

- **Descripción**:

  Arma la respuesta que recibe el `AI Agent` de "Asesor dentista" confirmando
  la cancelación — sin importar si la sincronización con Calendar salió bien
  o mal.

- **Rol en el sistema**:

  Es lo que el `AI Agent` usa para confirmarle al dentista que el turno
  quedó cancelado.

- **Credenciales**: N/A.

- **Entradas**:

  - Ítem de `Guardar aviso en historial (cancelar dentista)` → `Responder cancelación confirmada` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "ffeb56b6-5a97-43d2-9109-93aed9bb8efc",
        "name": "cancelado",
        "value": true,
        "type": "boolean"
      },
      {
        "id": "47cbd186-2fe2-45b6-bfae-692fb2558ba7",
        "name": "mensaje",
        "value": " Listo, tu turno quedó cancelado.",
        "type": "string"
      }
    ]
  },
  "options": {}
}
```

  - Posición en el lienzo: `[1888,432]`, después del historial.

- **Expresiones clave**:

  N/A (valores fijos).

- **Comportamiento**:

  - Reemplaza el ítem entrante por los campos configurados. Es la respuesta final de negocio, después de completar la cadena que lo precede.

- **Salidas**:

```json
{
  "cancelado": true,
  "mensaje": " Listo, tu turno quedó cancelado."
}
```

  - Nodo terminal; devuelve este objeto al workflow que lo invocó.

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar aviso en historial (cancelar dentista)` | `main` / 0 | `Responder cancelación confirmada` / 0 |

  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - Confirma la cancelación aunque falle Calendar: el turno ya está cancelado en la base. Se conserva el espacio inicial del mensaje, tal como está publicado.

- **Historial de cambios**:

  - 2026-08-09: nodo clonado tal cual del original "Cancelar turno" (como
    `Edit Fields`, antes de que la sincronización pasara al sub-workflow).
  - 2026-09-12/16 (aprox.): recableado para recibir ambas ramas de `¿Sync exitosa?`.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W6 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:02:01.640Z`.
