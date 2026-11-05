# Nodo 03: Loop Over Items

- **ID en n8n**: `3ed09907-e817-4d73-ad7c-620311e5879b`
- **Workflow / archivo**: "Barrido de turnos sin confirmar" (`E4G8z2LvH7jl2XnI`).
- **Tipo**: `n8n-nodes-base.splitInBatches` (v3).
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: Barrido de turnos sin confirmar, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:43.175Z`.

- **Descripción**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
- **Rol en el sistema**: Procesa a cada dentista por separado, para que la falla de uno no frene a los demás.
- **Credenciales**: N/A.
- **Entradas**: `Dentistas a revisar` (main, salida 0 → entrada 0); `Marcar resultado del dentista` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
- **Salidas**: Salida 1 (`loop`): un dentista por vuelta. Salida 0 (`done`): los resultados de todas las vueltas, hacia `Resumir barrido`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Dentistas a revisar` (main, salida 0 → entrada 0); `Marcar resultado del dentista` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Resumir barrido` (main, salida 0 → entrada 0).
  - `Call 'Registrar cierre de día'` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
