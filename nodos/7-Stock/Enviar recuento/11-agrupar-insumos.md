# Nodo 11: Agrupar insumos

- **ID en n8n**: `5d2c7a1b-8b0d-4137-918e-96f19a2c4297`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Agrupar insumos
- **Grupo funcional**: Enviar recuento, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:39:09.003Z`.

- **Descripción**: Reduce todos los ítems a uno por dentista: fallo, total, numeros y estados. Si algún ítem contiene error, fallo es true y no se arma una lista parcial.
- **Rol en el sistema**: Junta los insumos en un ítem por dentista: evita un aviso por insumo y un mensaje vacío si no hay ninguno.
- **Credenciales**: N/A.
- **Entradas**: `Insumos a recortar` (main, salida 0 → entrada 0)

## Parámetros técnicos

`jsCode` literal:

```js
const all = $input.all().map(i => i.json);
const fallo = all.some(r => r && r.error);
const rows = fallo ? [] : all.filter(r => r && r.insumo_id);
return [{ json: {
  fallo,
  total: rows.length,
  numeros: rows.filter(r => r.tipo === 'numero').map(r => `- ${r.nombre} (${r.unidad_consumo})`),
  estados: rows.filter(r => r.tipo === 'estado').map(r => `- ${r.nombre}`)
} }];
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "mode": "runOnceForAllItems"
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Reduce todos los ítems a uno por dentista: fallo, total, numeros y estados. Si algún ítem contiene error, fallo es true y no se arma una lista parcial.
- **Salidas**: `{fallo: boolean, total: number, numeros: string[], estados: string[]}` (siempre un ítem por dentista).

- **Conexiones**:
  - Nodo(s) anterior(es): `Insumos a recortar` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `¿Falló la consulta de insumos?` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
