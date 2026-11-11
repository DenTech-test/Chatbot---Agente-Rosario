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
        "value": "={{ ($json.enviado === false || $json.error !== undefined) ? 'Turno reagendado con éxito, pero no se pudo avisar al paciente. Decile al dentista que el turno quedó reagendado y que avise él al paciente.' : 'Turno reagendado con éxito' }}",
        "type": "string"
      }
    ]
  },
  "options": {}
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo. `$json` es la salida de `Call 'Avisar al paciente'`: `enviado` (true/false) o `error` si el Call falló.

- **Comportamiento**: Devuelve la confirmación del turno reagendado después de intentar el aviso al paciente. Si `enviado === false` o el Call devolvió `error`, el `mensaje` aclara que el turno quedó reagendado pero no se pudo avisar al paciente y que el dentista debe avisarle él.

- **Salidas**: `{ disponible: true, mensaje: "Turno reagendado con éxito" }` cuando el aviso salió; `{ disponible: true, mensaje: "Turno reagendado con éxito, pero no se pudo avisar al paciente. Decile al dentista que el turno quedó reagendado y que avise él al paciente." }` cuando no.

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

- **Notas / gotchas**: Desde el 2026-11-09 sí inspecciona `enviado` y `error` (🟠 3): ya no confirma a ciegas, pero `enviado: true` solo significa que el sub-workflow compartido lo registró como enviado; no garantiza que el paciente lo haya leído. `disponible` queda en `true` en los dos casos (el turno sí se movió). Antes de ese cambio no inspeccionaba `enviado` y siempre decía "Turno reagendado con éxito".

- **Historial de cambios**:

- 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.

- 2026-10-12: conexiones de la tanda-renegociacion verificadas contra publicado (`updatedAt` 2026-10-11T22:30:40.784Z). Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.
  - 2026-10-25: documentado W4 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:44.963Z`.
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.
  - 2026-11-09 (🟠 3 de `today's plan/arreglos-auditoria-26-10.md`): `mensaje` pasa a expresión que avisa si el paciente no recibió el aviso (`enviado === false` o `error`). Publicado el 09/11 con OK de Dueño (según el plan, versión `d2041147`); la versión publicada que lee n8n hoy es `593334e9-65c7-473a-abd6-5d3a9007091d` (única en su historial) y ya trae este cambio; cotejado con n8n-nativo, publicado = borrador, `updatedAt` `2026-11-09T19:32:34.996Z`. `disponible`, conexiones y settings sin cambios.
