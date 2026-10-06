# Nodo 25: Responder tratamiento no encontrado

- **ID en n8n**: `1078691d-403e-41cc-810a-f7e0e64a2ae6`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Responder tratamiento no encontrado
- **Grupo funcional**: Respuesta por tratamiento inexistente
- **Estado**: Productivo.

- **Descripción**: Devuelve una respuesta de negocio para un ID de tratamiento inexistente.

- **Rol en el sistema**: Permite al Asesor corregir el tratamiento sin afirmar que hubo un error temporal.

- **Credenciales**: N/A.

- **Entradas**: `{}` desde la rama false de `¿Tratamiento existe?`.
  Viene de `¿Tratamiento existe?` (main, Output 1, entrada 0).

- **Parámetros técnicos**:

```json
{
  "mode": "manual",
  "assignments": {
    "assignments": [
      {
        "id": "field-0",
        "name": "disponible",
        "type": "boolean",
        "value": false
      },
      {
        "id": "field-1",
        "name": "motivo",
        "type": "string",
        "value": "tratamiento_no_encontrado"
      },
      {
        "id": "field-2",
        "name": "mensaje",
        "type": "string",
        "value": "No existe un tratamiento con ese id. No se agendó nada. Volvé a mirar la lista de tratamientos de la clínica y usá el id correcto; no le digas que reintente más tarde."
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```

- **Expresiones clave**: N/A.

- **Comportamiento**: Reemplaza el ítem por los tres campos configurados. No agenda ni avisa al paciente.

- **Salidas**: `{ disponible: false, motivo: "tratamiento_no_encontrado", mensaje: string }`.
  Nodo terminal: devuelve al workflow llamador.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tratamiento existe?` (main, Output 1, entrada 0).
  - Nodo(s) siguiente(s): `None` (nodo terminal; devuelve al llamador).

- **Manejo de errores (configuración)**: N/A (detiene el workflow si falla).
  Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**: El `mensaje` está dirigido al agente. No conserva otros campos.

- **Historial de cambios**:
  - 2026-10-06 (tanda 1): nodo nuevo. Documentado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
