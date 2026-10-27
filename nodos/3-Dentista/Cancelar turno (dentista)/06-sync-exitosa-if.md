# Nodo 06: ¿Sync exitosa?

- **ID en n8n**: `74296567-5083-459c-9025-eaf2cb706345`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Sync exitosa?
- **Grupo funcional**: 3-Dentista — Cancelar turno (dentista).
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Decide si puede preparar el aviso al paciente o debe avisar primero del fallo de Calendar por Telegram.

- **Rol en el sistema**: Decide si puede preparar el aviso al paciente o debe avisar primero del fallo de Calendar por Telegram.

- **Credenciales**: N/A.

- **Entradas**: `Call 'Sincronizar turno con Calendar'` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "strict",
      "version": 3
    },
    "conditions": [
      {
        "id": "0d5e433d-aa75-4f84-96dd-356def8afd8e",
        "leftValue": "={{ $json.sync_exitosa }}",
        "rightValue": "",
        "operator": {
          "type": "boolean",
          "operation": "true",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Decide si puede preparar el aviso al paciente o debe avisar primero del fallo de Calendar por Telegram.

- **Salidas**: Salida 0: Preparar mensaje de cancelación; salida 1: Send a text message.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Sync exitosa?` | `main` / 0 | `Preparar mensaje de cancelación` / 0 |
| `¿Sync exitosa?` | `main` / 1 | `Send a text message` / 0 |
| `Call 'Sincronizar turno con Calendar'` | `main` / 0 | `¿Sync exitosa?` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**: N/A

- **Historial de cambios**:

- 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W6 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:02:01.640Z`.
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:51.241Z`.
