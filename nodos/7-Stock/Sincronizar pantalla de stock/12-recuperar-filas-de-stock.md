# Nodo 12: Recuperar filas de stock

- **ID en n8n**: `7cab6f4e-7d33-41ad-bc99-cb89654a94d4`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Recuperar filas de stock
- **Grupo funcional**: Recuperación de filas después del borrado
- **Estado**: Productivo.

- **Descripción**: Recupera todos los resultados del SELECT después de vaciar la pestaña Stock.

- **Rol en el sistema**: Evita perder las filas al pasar por `Clear sheet` con `executeOnce`.

- **Credenciales**: N/A.

- **Entradas**: Salida regular de `Clear sheet`; el código lee las filas de `Consultar stock de planilla` por nombre.
  Viene de `Clear sheet` (main, Output 0, entrada 0).

- **Parámetros técnicos**:
  - `mode`: `runOnceForAllItems`; `language`: `javaScript`.

```javascript
// Filas que trajo "Consultar stock de planilla" (antes de borrar la planilla).
// alwaysOutputData manda 1 ítem vacío ({}) si no hay insumos activos.
const filas = $('Consultar stock de planilla').all()
  .map(i => i.json)
  .filter(f => f.insumo);

if (filas.length === 0) {
  return [{ json: { insumo: 'Sin insumos activos', stock: '', dias_dura: null,
    fecha_agotamiento: '', estado: '', proveedor: '', ultimo_movimiento: '' } }];
}

return filas.map(f => ({ json: f }));
```

- **Expresiones clave**: N/A.

- **Comportamiento**: Lee todos los ítems del SELECT, toma `json` y filtra por `insumo`. Si no hay filas válidas, arma la fila «Sin insumos activos»; si hay, devuelve un ítem por fila.

- **Salidas**: Un ítem por insumo; sin filas: `{ insumo: "Sin insumos activos", stock: "", dias_dura: null, fecha_agotamiento: "", estado: "", proveedor: "", ultimo_movimiento: "" }`.
  Va a `Escribir filas` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Clear sheet` (main, Output 0, entrada 0).
  - Nodo(s) siguiente(s): `Escribir filas` (Output 0, entrada 0).

- **Manejo de errores (configuración)**: N/A (detiene el workflow si falla).
  Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**: `runOnceForAllItems` recupera el conjunto entero y descarta el `{}` emitido por `alwaysOutputData`. Garantiza una fila para que `Escribir filas` y el historial puedan continuar.

- **Historial de cambios**:
  - 2026-10-06 (tanda 1): nodo nuevo. Documentado contra la versión publicada
    `65469fb5-951c-4630-9849-da8658c58262` (updatedAt 2026-10-06T22:18:24.526Z).
