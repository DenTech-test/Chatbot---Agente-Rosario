# Nodo 20: Cerrar renegociación si corresponde

- **ID en n8n**: `c4bae241-4fa4-4e8f-a23c-555c053d13cb`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.6.
- **Nombre visible**: Cerrar renegociación si corresponde
- **Grupo funcional**: 3-Dentista — Reagendar turno (dentista).
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Marca resuelta la renegociación pendiente después de Calendar y antes de preparar el aviso al paciente.

- **Rol en el sistema**: Marca resuelta la renegociación pendiente después de Calendar y antes de preparar el aviso al paciente.

- **Credenciales**: `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: `¿Sync exitosa?` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Reagendar turno').item.json.turno_id] }}"
  }
}
```

`query` completo:

```sql
UPDATE renegociaciones_activas
SET estado = 'resuelta', updated_at = now()
WHERE turno_id = $1 AND estado = 'pendiente'
```

- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Marca resuelta la renegociación pendiente después de Calendar y antes de preparar el aviso al paciente.

- **Salidas**: Resultado del UPDATE o `{}` con 0 filas; continúa a Preparar mensaje de reagendado.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Sync exitosa?` | `main` / 0 | `Cerrar renegociación si corresponde` / 0 |
| `Cerrar renegociación si corresponde` | `main` / 0 | `Preparar mensaje de reagendado` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `"continueRegularOutput"`.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: `true`.
  - `executeOnce`: no configurado.

- **Notas / gotchas**: Sin RETURNING; alwaysOutputData y continueRegularOutput preservan la cadena aunque no haya renegociación o falle el cierre.

- **Historial de cambios**:

- 2026-10-12: tanda-renegociacion; Tras la sincronización exitosa, marca resuelta la renegociación pendiente del turno; después salen la respuesta al Asesor y el aviso al paciente. Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:40.784Z`.
  - 2026-10-25: documentado W4 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:44.963Z`.
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.
