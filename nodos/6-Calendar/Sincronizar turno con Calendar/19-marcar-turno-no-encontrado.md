# Nodo 19: Marcar turno no encontrado

- **ID en n8n**: `d538647e-e1ce-4c69-be12-5b3e62457468`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Marcar turno no encontrado
- **Grupo funcional**: Respuesta de sincronización sin turno
- **Estado**: Productivo.

- **Descripción**: Devuelve una respuesta explícita cuando la consulta no encontró el turno.

- **Rol en el sistema**: Cierra la rama vacía sin ejecutar operaciones de Google Calendar.

- **Credenciales**: N/A.

- **Entradas**: `{}` desde la rama false de `¿Turno encontrado?`.
  Viene de `¿Turno encontrado?` (main, Output 1, entrada 0).

- **Parámetros técnicos**:

```json
{
  "mode": "manual",
  "assignments": {
    "assignments": [
      {
        "id": "field-0",
        "name": "sync_exitosa",
        "type": "boolean",
        "value": false
      },
      {
        "id": "field-1",
        "name": "motivo",
        "type": "string",
        "value": "turno_no_encontrado"
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```

- **Expresiones clave**: N/A.

- **Comportamiento**: Reemplaza el ítem por `sync_exitosa: false` y `motivo: "turno_no_encontrado"`.

- **Salidas**: `{ sync_exitosa: false, motivo: "turno_no_encontrado" }`.
  Nodo terminal: devuelve al workflow llamador.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Turno encontrado?` (main, Output 1, entrada 0).
  - Nodo(s) siguiente(s): `None` (nodo terminal; devuelve al llamador).

- **Manejo de errores (configuración)**: N/A (detiene el workflow si falla).
  Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**: No lleva campo `mensaje` y no conserva otros campos. No modifica la base.

- **Historial de cambios**:
  - 2026-10-06 (tanda 1): nodo nuevo. Documentado contra la versión publicada
    `34736c88-4847-4c4e-8d81-5c52860ab4d7` (updatedAt 2026-10-06T22:18:22.282Z).
