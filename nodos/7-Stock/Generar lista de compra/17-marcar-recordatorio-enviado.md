# Nodo 17: Marcar recordatorio enviado

- **ID en n8n**: `cf6c8e31-e509-4a4f-9e85-0b7a7df2574a`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Marcar recordatorio enviado
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Marca recordada_at para los lista_ids recibidos, solo si todavía es nulo; ocurre después de una entrega.
- **Rol en el sistema**: Garantiza que el recordatorio se mande una sola vez, y solo cuenta si se entregó.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `¿Llegó el recordatorio?` (main, salida 0 → entrada 0)

## Parámetros técnicos

`query` literal:

```sql
UPDATE listas_compra
SET recordada_at = now()
WHERE id = ANY(string_to_array($1, ',')::int[])
  AND recordada_at IS NULL
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryBatching": "independently",
    "queryReplacement": "={{ [$('Armar recordatorio').item.json.lista_ids] }}"
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Marca recordada_at para los lista_ids recibidos, solo si todavía es nulo; ocurre después de una entrega.
- **Salidas**: Sin `RETURNING`: `{success: true}`; el nodo termina la rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Llegó el recordatorio?` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - None (nodo final).

- **Manejo de errores (configuración)**: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`
- **Notas / gotchas**: Sin `alwaysOutputData`: si devuelve cero filas, no se ejecutan los destinos; un sub-workflow que termina aquí no responde.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Agrega recordada_at para lista_ids después de entregar, con reintentos.

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
