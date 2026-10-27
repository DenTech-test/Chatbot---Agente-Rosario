# Nodo 13: Responder éxito

- **ID en n8n**: `c58605c5-e30e-4750-bc23-955960a37a5e`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Responder éxito
- **Grupo funcional**: 3-Dentista — Reagendar turno (dentista).
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Devuelve la confirmación del turno reagendado después de intentar el aviso al paciente.

- **Rol en el sistema**: Devuelve la confirmación del turno reagendado después de intentar el aviso al paciente.

- **Credenciales**: N/A.

- **Entradas**: `Call 'Avisar al paciente'` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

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



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Devuelve la confirmación del turno reagendado después de intentar el aviso al paciente.

- **Salidas**: `{ disponible: true, mensaje: "Turno reagendado con éxito" }`.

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

- **Notas / gotchas**: No inspecciona `enviado`; la confirmación no garantiza que el paciente haya recibido el aviso.

- **Historial de cambios**:

- 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.

- 2026-10-12: conexiones de la tanda-renegociacion verificadas contra publicado (`updatedAt` 2026-10-11T22:30:40.784Z). Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.
  - 2026-10-25: documentado W4 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:44.963Z`.
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.
