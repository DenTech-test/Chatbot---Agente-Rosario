# Nodo 11: Responder éxito

- **ID en n8n**: `daa6c942-c852-4373-a6e6-c0673edb694c`
- **Workflow / archivo**: "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Responder éxito
- **Grupo funcional**: 2-Paciente — Agendar turno.
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Devuelve la confirmación del turno después de lanzar el aviso asíncrono al dentista.

- **Rol en el sistema**: Devuelve la confirmación del turno después de lanzar el aviso asíncrono al dentista.

- **Credenciales**: N/A.

- **Entradas**: `Call 'Avisar cambio al dentista'` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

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



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Devuelve la confirmación del turno después de lanzar el aviso asíncrono al dentista.

- **Salidas**: `{ disponible: true, mensaje: "Turno agendado con éxito." }`.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Call 'Avisar cambio al dentista'` | `main` / 0 | `Responder éxito` / 0 |

Nodo terminal: devuelve su resultado al llamador.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**: No espera el resultado del envío al dentista; el Call anterior usa waitForSubWorkflow false.

- **Historial de cambios**:

- Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T23:57:13.094Z`.
