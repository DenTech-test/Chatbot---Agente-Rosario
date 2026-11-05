# Nodo 02: Dentistas a revisar

- **ID en n8n**: `06fbec18-57e5-4ec2-b4ff-b71393542bba`
- **Workflow / archivo**: "Barrido de turnos sin confirmar" (`E4G8z2LvH7jl2XnI`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Dentistas a revisar
- **Grupo funcional**: Barrido de turnos sin confirmar, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:43.175Z`.

- **Descripción**: Consulta los dentistas habilitados para el proceso. Sin filas, no tiene alwaysOutputData y el flujo se corta antes del loop.
- **Rol en el sistema**: Define a quién se le aplica el barrido: solo dentistas de consultorios con `hora_cierre_dia` configurada.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `Schedule Trigger` (main, salida 0 → entrada 0)

## Parámetros técnicos

`query` literal:

```sql
SELECT d.id::int AS dentista_id
FROM clientes d
JOIN consultorios c ON c.id = d.consultorio_id
WHERE d.rol = 'dentista'
  AND c.hora_cierre_dia IS NOT NULL
ORDER BY d.id
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Consulta los dentistas habilitados para el proceso. Sin filas, no tiene alwaysOutputData y el flujo se corta antes del loop.
- **Salidas**: Un ítem `{dentista_id}` por dentista, hacia `Loop Over Items`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Schedule Trigger` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Loop Over Items` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`
- **Notas / gotchas**: Sin `alwaysOutputData`: si devuelve cero filas, no se ejecutan los destinos; un sub-workflow que termina aquí no responde.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
