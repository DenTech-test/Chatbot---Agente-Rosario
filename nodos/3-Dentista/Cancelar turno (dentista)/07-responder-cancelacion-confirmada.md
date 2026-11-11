# Nodo 07: Responder cancelación confirmada

- **ID en n8n**: `5ed10600-0917-4c58-ae22-f0767dec2158`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Responder cancelación confirmada
- **Grupo funcional**: 3-Dentista — Cancelar turno (dentista).
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Devuelve la respuesta de cancelación después de intentar el aviso al paciente.

- **Rol en el sistema**: Devuelve la respuesta de cancelación después de intentar el aviso al paciente.

- **Credenciales**: N/A.

- **Entradas**: `Call 'Avisar al paciente'` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "ffeb56b6-5a97-43d2-9109-93aed9bb8efc",
        "name": "cancelado",
        "value": true,
        "type": "boolean"
      },
      {
        "id": "47cbd186-2fe2-45b6-bfae-692fb2558ba7",
        "name": "mensaje",
        "value": "={{ ($json.enviado === false || $json.error !== undefined) ? 'Turno cancelado, pero no se pudo avisar al paciente. Decile al dentista que el turno quedó cancelado y que avise él al paciente.' : ' Listo, tu turno quedó cancelado.' }}",
        "type": "string"
      }
    ]
  },
  "options": {}
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Devuelve la respuesta de cancelación después de intentar el aviso al paciente.

- **Salidas**: `{ cancelado: true, mensaje }`; respuesta terminal. `mensaje` es `" Listo, tu turno quedó cancelado."` (con espacio inicial, tal cual está en n8n) si el aviso salió, o `"Turno cancelado, pero no se pudo avisar al paciente. Decile al dentista que el turno quedó cancelado y que avise él al paciente."` si `Call 'Avisar al paciente'` devolvió `enviado === false` o un ítem con `error`.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Call 'Avisar al paciente'` | `main` / 0 | `Responder cancelación confirmada` / 0 |

Nodo terminal: devuelve su resultado al llamador.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**: Desde el 2026-11-09 (🟠 3 de `today's plan/arreglos-auditoria-26-10.md`) **sí** inspecciona el resultado del aviso: si `enviado === false` o hay `error`, el mensaje avisa que el turno quedó cancelado pero no se pudo avisar al paciente, para que el dentista avise él. La cancelación se informa siempre como hecha (`cancelado: true`); solo cambia el texto. `$json` es la salida directa de `Call 'Avisar al paciente'` (`onError: continueRegularOutput`).

- **Historial de cambios**:

- 2026-08-09: nodo clonado tal cual del original "Cancelar turno" (como
    `Edit Fields`, antes de que la sincronización pasara al sub-workflow).
  - 2026-09-12/16 (aprox.): recableado para recibir ambas ramas de `¿Sync exitosa?`.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W6 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:02:01.640Z`.
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:51.241Z`.
  - 2026-11-09: 🟠 3 de `today's plan/arreglos-auditoria-26-10.md`: `mensaje` pasa de texto fijo a expresión que distingue aviso enviado de aviso fallido. Contrastado con n8n-nativo; publicado = borrador, versión `49f5a56f-5cfd-44e9-a1d4-30987974fa5f`, `updatedAt` `2026-11-09T19:32:34.722Z`.
