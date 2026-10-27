# Nodo 10: ¿Sync exitosa?

- **ID en n8n**: `beaebb2d-3d07-421a-8f64-b124be67a81b`
- **Workflow / archivo**: "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Sync exitosa?
- **Grupo funcional**: 2-Paciente — Agendar turno.
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Con Calendar sincronizado solicita el aviso al dentista; si falló, marca el turno con error.

- **Rol en el sistema**: Con Calendar sincronizado solicita el aviso al dentista; si falló, marca el turno con error.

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
        "id": "6a6fb7cd-0437-4f56-8cad-5c41f8ac0e48",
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

- **Comportamiento**: Con Calendar sincronizado solicita el aviso al dentista; si falló, marca el turno con error.

- **Salidas**: Salida 0: Call Avisar cambio al dentista; salida 1: Marcar turno con error de sync.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Call 'Sincronizar turno con Calendar'` | `main` / 0 | `¿Sync exitosa?` / 0 |
| `¿Sync exitosa?` | `main` / 0 | `Call 'Avisar cambio al dentista'` / 0 |
| `¿Sync exitosa?` | `main` / 1 | `Marcar turno con error de sync` / 0 |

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

- Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T23:57:13.094Z`.
