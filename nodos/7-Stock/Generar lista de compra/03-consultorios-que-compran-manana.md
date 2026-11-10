# Nodo 03: Consultorios que compran mañana

- **ID en n8n**: `3f23e312-8ccd-43c1-a5cb-9ab9aa9f7b0d`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Consultorios que compran mañana
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Selecciona consultorios con compra mañana, avisos activos e intervalo configurado cuya lista no se marcó como enviada. Ya no reserva lista_enviada_para antes de enviar.
- **Rol en el sistema**: Elige a quién le toca recibir la lista. La marca se escribe recién después de entregarla (`Marcar lista enviada`), para que un envío fallido se pueda reintentar.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `Avanzar fechas de compra` (main, salida 0 → entrada 0); `Reintento de la lista` (main, salida 0 → entrada 0)

## Parámetros técnicos

`query` literal:

```sql
SELECT id::int AS consultorio_id
FROM consultorios
WHERE proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
  AND dias_entre_compras IS NOT NULL
  AND avisos_stock_activos
  AND lista_enviada_para IS DISTINCT FROM proxima_compra
ORDER BY id
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Selecciona consultorios con compra mañana, avisos activos e intervalo configurado cuya lista no se marcó como enviada. Ya no reserva lista_enviada_para antes de enviar.
- **Salidas**: `{consultorio_id: number}`; sin filas se corta esa rama antes de llamar al generador.

- **Conexiones**:
  - Nodo(s) anterior(es): `Avanzar fechas de compra` (main, salida 0 → entrada 0); `Reintento de la lista` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Call 'Generar lista de compras'` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`, `executeOnce: true`
- **Notas / gotchas**: Sin `alwaysOutputData`: si devuelve cero filas, no se ejecutan los destinos; un sub-workflow que termina aquí no responde.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Solo selecciona consultorios sin marca de entrega; agrega reintentos de lectura.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
