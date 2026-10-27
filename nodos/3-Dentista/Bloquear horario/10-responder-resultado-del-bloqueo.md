# Nodo 10: Responder resultado del bloqueo

- **ID en n8n**: `136e9fc0-bc14-4c38-baf0-ca6bc4acc623`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Responder resultado del bloqueo
- **Grupo funcional**: 3-Dentista — Bloquear horario.
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Junta los tramos creados y consulta el resumen; si falló la detección, informa que el bloqueo está guardado y requiere revisión.

- **Rol en el sistema**: Junta los tramos creados y consulta el resumen; si falló la detección, informa que el bloqueo está guardado y requiere revisión.

- **Credenciales**: N/A.

- **Entradas**: `If: ¿Falló la detección?` (`main`, salida 1 → entrada 0), `Avisar falla de detección por Telegram` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{}
```

`jsCode` completo:

```js
const tramos = $('Calcular tramos sin cubrir').all().map(item => item.json);
const bloqueoParcial = tramos.some(t => t.hubo_bloqueo_previo === true);
const resumen = $('Resumir detección').first().json;

const respuesta = {
  bloqueo_nuevo: true,
  bloqueo_parcial: bloqueoParcial,
  tramos_bloqueados: tramos.map(t => ({
    fecha: t.fecha,
    hora_inicio: t.hora_inicio,
    hora_fin: t.hora_fin,
  })),
};

if (resumen.fallo) {
  respuesta.aviso_pacientes_fallo = true;
  respuesta.mensaje_para_el_dentista = 'El bloqueo quedó guardado, pero falló la búsqueda de los pacientes con turno en esa franja y no puedo confirmar que todos hayan sido avisados. Esto necesita revisión del administrador. Decile al dentista que el bloqueo está hecho y que no lo repita; no le digas que los pacientes ya están siendo contactados.';
}

return [{ json: respuesta }];
```

- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Junta los tramos creados y consulta el resumen; si falló la detección, informa que el bloqueo está guardado y requiere revisión.

- **Salidas**: Un ítem con `bloqueo_nuevo`, `bloqueo_parcial`, `tramos_bloqueados`; solo con fallo agrega `aviso_pacientes_fallo` y `mensaje_para_el_dentista`.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `If: ¿Falló la detección?` | `main` / 1 | `Responder resultado del bloqueo` / 0 |
| `Avisar falla de detección por Telegram` | `main` / 0 | `Responder resultado del bloqueo` / 0 |

Nodo terminal: devuelve su resultado al llamador.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**: Lee `.all()` de Calcular tramos sin cubrir y `.first()` de Resumir detección, también después de Telegram; no deshace el bloqueo.

- **Historial de cambios**:

- 2026-09-2x (`plan maestro de mejora/cobertura-parcial-bloqueo.md`, paso
    2e): nodo creado, agregado después de `Call 'Detectar turnos afectados'`.
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-11T23:19:35.699Z).
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:29:28.909Z`.
