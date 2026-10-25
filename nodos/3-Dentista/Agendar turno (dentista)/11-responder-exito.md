# Nodo 11: Responder éxito

- **ID en n8n**: `0737912f-64de-4fd9-8c33-3d577ffad7f1`

- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).

- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)

- **Nombre visible**: Responder éxito

- **Grupo funcional**: Respuesta de éxito al agente

- **Estado**: Productivo.

- **Descripción**:

  Arma la respuesta que recibe el `AI Agent` de "Asesor dentista" cuando el
  turno se agendó y sincronizó bien.

- **Rol en el sistema**:

  Es lo que el `AI Agent` usa para confirmarle al dentista que el turno quedó
  agendado.

- **Credenciales**: N/A.

- **Entradas**:

  - Ítem de `Guardar aviso en historial (agendar dentista)` → `Responder éxito` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "bfb9b201-7ec2-4441-9438-248aec7ab48e",
        "name": "disponible",
        "value": true,
        "type": "boolean"
      },
      {
        "id": "53db47ec-7144-4720-b734-459a4a7deeb0",
        "name": "mensaje",
        "value": "Turno agendado con éxito.",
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
  "disponible": true,
  "mensaje": "Turno agendado con éxito."
}
```

  - Nodo terminal; devuelve este objeto al workflow que lo invocó.

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar aviso en historial (agendar dentista)` | `main` / 0 | `Responder éxito` / 0 |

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
  - 2026-10-06 (tanda 1): Actualizada la nota del aviso: la protección incluye los seis nodos. Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
  - 2026-10-25: documentado W2 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
