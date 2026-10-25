# Nodo 13: Responder éxito (Reagendar turno (dentista))

- **ID en n8n**: `c58605c5-e30e-4750-bc23-955960a37a5e`

- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).

- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)

- **Nombre visible**: Responder éxito

- **Grupo funcional**: Respuesta de éxito al agente

- **Estado**: Productivo.

- **Descripción**:

  Arma la respuesta que recibe el `AI Agent` de "Asesor dentista" cuando el
  turno se reagendó y sincronizó bien.

- **Rol en el sistema**:

  Es lo que el `AI Agent` usa para confirmarle al dentista que el turno
  quedó reagendado.

- **Credenciales**: N/A.

- **Entradas**:

  - Ítem de `Guardar aviso en historial (reagendar dentista)` → `Responder éxito` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "e0a86f66-1615-43b0-80b7-f7e0aaf8b45b",
        "name": "disponible",
        "value": true,
        "type": "boolean"
      },
      {
        "id": "4712f307-cb51-4a2e-b72a-8a04b5fb0cc5",
        "name": "mensaje",
        "value": "Turno reagendado con éxito",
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
  "mensaje": "Turno reagendado con éxito"
}
```

  - Nodo terminal; devuelve este objeto al workflow que lo invocó.

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar aviso en historial (reagendar dentista)` | `main` / 0 | `Responder éxito` / 0 |

  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - La respuesta queda después del aviso o su historial; el resultado del último servicio ya no reemplaza el objeto que recibe el agente.

- **Historial de cambios**:

  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.

- 2026-10-12: conexiones de la tanda-renegociacion verificadas contra publicado (`updatedAt` 2026-10-11T22:30:40.784Z). Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.
  - 2026-10-25: documentado W4 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:44.963Z`.
