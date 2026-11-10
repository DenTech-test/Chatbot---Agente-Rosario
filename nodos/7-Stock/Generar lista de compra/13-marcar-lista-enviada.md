# Nodo 13: Marcar lista enviada

- **ID en n8n**: `498aa444-433f-4ff1-9ca0-90effe0a1bfa`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Marcar lista enviada
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Marca lista_enviada_para después de una entrega; exige que proxima_compra siga siendo mañana.
- **Rol en el sistema**: Evita reenviar la lista el mismo día de compra, y se escribe recién después de entregarla.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `¿Le llegó la lista a alguien?` (main, salida 0 → entrada 0)

## Parámetros técnicos

`query` literal:

```sql
UPDATE consultorios
SET lista_enviada_para = proxima_compra
WHERE id = $1
  AND proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryBatching": "independently",
    "queryReplacement": "={{ [$('Armar mensaje de lista').item.json.consultorio_id] }}"
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Marca lista_enviada_para después de una entrega; exige que proxima_compra siga siendo mañana.
- **Salidas**: Sin `RETURNING`: `{success: true}`; el nodo termina la rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Le llegó la lista a alguien?` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - None (nodo final).

- **Manejo de errores (configuración)**: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`
- **Notas / gotchas**: Sin `alwaysOutputData`: si devuelve cero filas, no se ejecutan los destinos; un sub-workflow que termina aquí no responde.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Agrega la marca de entrega por consultorio después del envío, con reintentos.

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
