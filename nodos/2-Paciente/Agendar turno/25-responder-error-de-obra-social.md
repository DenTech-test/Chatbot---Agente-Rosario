# Nodo 25: Responder error de obra social

- **ID en n8n**: `170f8866-8982-404d-acc3-fddd5800c784`
- **Workflow / archivo**: "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder error de obra social
- **Grupo funcional**: Respuesta al agente por obra social
- **Estado**: Productivo

- **Descripción**:
  Devuelve al agente que no se pudo comprobar la obra social del paciente y que no se agendó nada.

- **Rol en el sistema**:
  Evita agendar a ciegas cuando la consulta de obra social falla: el agente le pide al paciente que pruebe de nuevo en un momento.

- **Credenciales**: N/A.

- **Entradas**:
  - Ítem de error desde la rama false de `¿Comprobó la obra social?` (`main`, output 1 → input 0).

- **Parámetros técnicos**:

```json
{
  "mode": "manual",
  "assignments": {
    "assignments": [
      {
        "id": "disponible",
        "name": "disponible",
        "type": "boolean",
        "value": false
      },
      {
        "id": "motivo",
        "name": "motivo",
        "type": "string",
        "value": "error_obra_social"
      },
      {
        "id": "mensaje",
        "name": "mensaje",
        "type": "string",
        "value": "No pude comprobar la obra social del paciente. No se agendó nada. Probá de nuevo en un momento."
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**:
  Reemplaza el ítem por los tres campos configurados (`includeOtherFields: false`). No inserta turnos ni llama a Calendar.

- **Salidas**:
  - `{ disponible: false, motivo: "error_obra_social", mensaje: "No pude comprobar la obra social del paciente. No se agendó nada. Probá de nuevo en un momento." }`
  - Nodo terminal: devuelve este objeto al workflow que lo invocó.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Comprobó la obra social?` (`main`, output 1 → input 0).
  - Nodo(s) siguiente(s): `None` (nodo terminal).

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n). Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**:
  El `mensaje` está dirigido al agente. Solo se llega acá si `¿Toma su obra social?` falló y continuó por `onError: continueRegularOutput`. El prompt del Cerebro (`prompt de agentes/cerebro/prompt-cerebro.md`) tiene una regla propia para `motivo: error_obra_social`.

- **Historial de cambios**:
  - 2026-11-11: nodo documentado por primera vez, cotejado con n8n-nativo (versión `1a17130e-644e-4dce-b275-ae81dacc5f9c` "Obra social ronda 1: comprobar antes de agendar", `updatedAt` `2026-11-01T18:33:59.603Z`, publicado = borrador). Nodo agregado en esa versión.
