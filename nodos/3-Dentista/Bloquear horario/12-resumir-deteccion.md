# Nodo 12: Resumir detección

- **ID en n8n**: `b10441d0-b738-4602-b5be-c81ea25a4550`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Resumir detección
- **Grupo funcional**: 3-Dentista — Bloquear horario.
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Cuenta los ítems que contienen `error` y devuelve un único resumen de detección.

- **Rol en el sistema**: Cuenta los ítems que contienen `error` y devuelve un único resumen de detección.

- **Credenciales**: N/A.

- **Entradas**: `Call 'Detectar turnos afectados'` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{
  "mode": "runOnceForAllItems"
}
```

`jsCode` completo:

```js
const items = $input.all().map(i => i.json);
const fallidos = items.filter(j => j.error !== undefined).length;
return [{ json: { fallo: fallidos > 0, fallidos, total: items.length } }];
```

- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Cuenta los ítems que contienen `error` y devuelve un único resumen de detección.

- **Salidas**: `{ fallo: boolean, fallidos: number, total: number }` para el If.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Call 'Detectar turnos afectados'` | `main` / 0 | `Resumir detección` / 0 |
| `Resumir detección` | `main` / 0 | `If: ¿Falló la detección?` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**: `total` cuenta ítems recibidos, no consulta los tramos originales. Un `{}` no cuenta como fallo; no comprueba entrega a pacientes.

- **Historial de cambios**:


  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:29:28.909Z`.
