# Nodo 06: Resumir barrido

- **ID en n8n**: `66a57d2a-00c6-4d82-8006-e112ee00e37c`
- **Workflow / archivo**: "Barrido de turnos sin confirmar" (`E4G8z2LvH7jl2XnI`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Resumir barrido
- **Grupo funcional**: Barrido de turnos sin confirmar, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:43.175Z`.

- **Descripción**: Al terminar el loop agrega total, fallo, fallidos y detalle. Permite emitir un único aviso con todos los dentistas que fallaron.
- **Rol en el sistema**: Junta los resultados para que llegue un solo aviso por corrida y no uno por dentista.
- **Credenciales**: N/A.
- **Entradas**: `Loop Over Items` (main, salida 0 → entrada 0)

## Parámetros técnicos

`jsCode` literal:

```js
const items = $input.all().map(i => i.json);
const fallidos = items.filter(r => r.fallo);
return [{ json: {
  total: items.length,
  fallo: fallidos.length > 0,
  fallidos: fallidos.map(r => r.dentista_id),
  detalle: fallidos.map(r => `${r.dentista_id}: ${r.error}`).join('\n')
} }];
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "mode": "runOnceForAllItems"
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Al terminar el loop agrega total, fallo, fallidos y detalle. Permite emitir un único aviso con todos los dentistas que fallaron.
- **Salidas**: `{total: number, fallo: boolean, fallidos: number[], detalle: string}`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `¿Hubo fallos?` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
