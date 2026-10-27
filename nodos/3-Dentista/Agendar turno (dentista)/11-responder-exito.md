# Nodo 11: Responder éxito

- **ID en n8n**: `0737912f-64de-4fd9-8c33-3d577ffad7f1`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Responder éxito
- **Grupo funcional**: 3-Dentista — Agendar turno (dentista).
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Confirma el turno y distingue el fallo del aviso al paciente sin deshacer el agendado.

- **Rol en el sistema**: Confirma el turno y distingue el fallo del aviso al paciente sin deshacer el agendado.

- **Credenciales**: N/A.

- **Entradas**: `Call 'Avisar al paciente'` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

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
        "value": "={{ ($json.enviado === false || $json.error !== undefined) ? 'Turno agendado con éxito, pero no se pudo avisar al paciente. Decile al dentista que el turno quedó agendado y que avise él al paciente.' : 'Turno agendado con éxito.' }}",
        "type": "string"
      }
    ]
  },
  "options": {}
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Confirma el turno y distingue el fallo del aviso al paciente sin deshacer el agendado.

- **Salidas**: `disponible: true`; `mensaje` de éxito normal o éxito con aviso manual pendiente.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Call 'Avisar al paciente'` | `main` / 0 | `Responder éxito` / 0 |

Nodo terminal: devuelve su resultado al llamador.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**: `enviado === false` o presencia de `error` activa la advertencia; `ok_sin_memoria` conserva éxito porque el mensaje sí se envió.

- **Historial de cambios**:

- 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-06 (tanda 1): Actualizada la nota del aviso: la protección incluye los seis nodos. Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
  - 2026-10-25: documentado W2 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:27:52.226Z`.
