# Nodo 19: Responder tratamiento no encontrado

- **ID en n8n**: `9ec62d1b-b8cd-411b-901f-b0eec29c0b8c`
- **Workflow / archivo**: "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Responder tratamiento no encontrado
- **Grupo funcional**: Respuesta por tratamiento inexistente
- **Estado**: Productivo.

- **Descripción**: Devuelve una respuesta de negocio para un ID de tratamiento inexistente.

- **Rol en el sistema**: Permite corregir el ID consultando la lista de tratamientos, sin sugerir reintentar más tarde.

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

- **Comportamiento**: Reemplaza el ítem por los tres campos configurados. No inserta turnos ni llama a Calendar.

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
    `8ab19472-3cc1-48eb-a8bd-fc61981d2eea` (updatedAt 2026-10-06T22:18:23.328Z).
