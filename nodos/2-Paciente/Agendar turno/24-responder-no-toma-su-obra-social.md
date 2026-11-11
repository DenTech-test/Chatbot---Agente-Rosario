# Nodo 24: Responder no toma su obra social

- **ID en n8n**: `0ac956d0-8dfb-46f9-a753-423cae60a4b3`
- **Workflow / archivo**: "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder no toma su obra social
- **Grupo funcional**: Respuesta al agente por obra social
- **Estado**: Productivo

- **Descripción**:
  Devuelve al agente que el dentista elegido no atiende la obra social del paciente y que no se agendó nada.

- **Rol en el sistema**:
  Es el mensaje con el que el agente ofrece otro dentista o venir como particular, sin inventar una disponibilidad.

- **Credenciales**: N/A.

- **Entradas**:
  - Ítem desde la rama false de `¿Dentista compatible?` (`main`, output 1 → input 0).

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
        "value": "no_toma_obra_social"
      },
      {
        "id": "mensaje",
        "name": "mensaje",
        "type": "string",
        "value": "Ese dentista no atiende la obra social del paciente. No se agendó nada. Ofrecé un dentista que la tome o venir como particular."
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**:
  Reemplaza el ítem por los tres campos configurados (`includeOtherFields: false`). No inserta turnos, no reactiva filas `error`, no llama a Calendar ni avisa al dentista.

- **Salidas**:
  - `{ disponible: false, motivo: "no_toma_obra_social", mensaje: "Ese dentista no atiende la obra social del paciente. No se agendó nada. Ofrecé un dentista que la tome o venir como particular." }`
  - Nodo terminal: devuelve este objeto al workflow que lo invocó.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Dentista compatible?` (`main`, output 1 → input 0).
  - Nodo(s) siguiente(s): `None` (nodo terminal).

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n). Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**:
  El `mensaje` está dirigido al agente, no al paciente. El prompt del Cerebro (`prompt de agentes/cerebro/prompt-cerebro.md`) trata `motivo: no_toma_obra_social` como "no es que el horario se ocupó" y sigue su regla de obra social.

- **Historial de cambios**:
  - 2026-11-11: nodo documentado por primera vez, cotejado con n8n-nativo (versión `1a17130e-644e-4dce-b275-ae81dacc5f9c` "Obra social ronda 1: comprobar antes de agendar", `updatedAt` `2026-11-01T18:33:59.603Z`, publicado = borrador). Nodo agregado en esa versión.
