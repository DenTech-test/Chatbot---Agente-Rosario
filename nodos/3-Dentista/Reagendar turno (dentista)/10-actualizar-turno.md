# Nodo 10: Actualizar turno

- **ID en n8n**: `83e4e970-a92b-4e95-a661-85251f322fdc`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `operation: update`)
- **Nombre visible**: Actualizar turno
- **Grupo funcional**: Persistencia del reagendado
- **Estado**: Productivo.

- **Descripción**:
  Actualiza `fecha`, `hora_inicio` y `hora_fin` del turno con los valores
  nuevos.

- **Rol en el sistema**:
  Es la escritura real que efectiviza el reagendado en `turnos`.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ nueva_hora_inicio, nueva_hora_fin }`. Viene de: `Calcular nueva_hora_fin`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - `schema`: `public`; `table`: `turnos`; `operation`: `update`.
  - `columns.mappingMode`: `defineBelow`; `matchingColumns`: ["id"].
  - `columns.value` completo:

```json
{
  "id": "={{ $('Reagendar turno').item.json.turno_id }}",
  "hora_inicio": "={{ $json.nueva_hora_inicio }}",
  "fecha": "={{ $('Reagendar turno').item.json.nueva_fecha }}",
  "hora_fin": "={{ $json.nueva_hora_fin }}",
  "modificado_por": "dentista"
}
```

  - Entrada de `modificado_por` en `columns.schema`:

```json
{
  "id": "modificado_por",
  "displayName": "modificado_por",
  "required": false,
  "defaultMatch": false,
  "display": true,
  "type": "string",
  "canBeUsedToMatch": true,
  "removed": false
}
```

  - La columna se incluye en el esquema guardado y en el mapeo para que n8n la reconozca al escribir.
  - `attemptToConvertTypes`: `false`; `convertFieldsToString`: `false`; `options`: `{}`.

- **Expresiones clave**:
  - `{{ $('Reagendar turno').item.json.turno_id }}` / `.nueva_fecha` →
    referencia directa al trigger.
  - `{{ $json.nueva_hora_inicio }}` / `.nueva_hora_fin` → del ítem actual
    (salida de `Calcular nueva_hora_fin`).

- **Comportamiento**: Actualiza las 3 columnas de fecha/hora del turno y `modificado_por`.

- **Salidas**: `{ success: true }`. Va a: `Call 'Sincronizar turno con Calendar'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Calcular nueva_hora_fin`.
  - Nodo(s) siguiente(s): `Call 'Sincronizar turno con Calendar'`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - `modificado_por = 'dentista'`: atribuye el reagendado a quien lo pidió (dentista).

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:54:36.622Z); renumerada de 30 a 10; corregida la sección
    "Salidas"/"Conexiones" (la nota vieja decía que iba a "Actualizar
    evento", que ya no existe — reemplazado por `Call 'Sincronizar turno con
    Calendar'`); agregado el gotcha de `modificado_por`.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.
