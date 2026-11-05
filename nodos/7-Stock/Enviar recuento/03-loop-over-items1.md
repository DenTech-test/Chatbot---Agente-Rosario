# Nodo 03: Loop Over Items1

- **ID en n8n**: `b8683871-4ca4-4c44-98fe-dcdca25414fa`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: `n8n-nodes-base.splitInBatches` (v3).
- **Nombre visible**: Loop Over Items1
- **Grupo funcional**: Enviar recuento, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:39:09.003Z`.

- **Descripción**: Procesa un dentista por vuelta. La rama loop consulta insumos; las ramas sin insumos, de error y de envío terminan volviendo al loop. done no tiene destino.
- **Rol en el sistema**: Cada dentista tiene su propia conversación; el loop evita mezclar datos. Todas las ramas terminan volviendo acá.
- **Credenciales**: N/A.
- **Entradas**: `Dentistas a revisar` (main, salida 0 → entrada 0); `Avisar gap por telegram` (main, salida 0 → entrada 0); `Avisar falla de envío por telegram` (main, salida 0 → entrada 0); `Guardar recuento en el historial` (main, salida 0 → entrada 0); `¿Hay insumos?` (main, salida 1 → entrada 0); `Avisar falla de insumos por telegram` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Procesa un dentista por vuelta. La rama loop consulta insumos; las ramas sin insumos, de error y de envío terminan volviendo al loop. done no tiene destino.
- **Salidas**: Salida 1 (`loop`): un dentista por vuelta. Salida 0 (`done`): sin destino.

- **Conexiones**:
  - Nodo(s) anterior(es): `Dentistas a revisar` (main, salida 0 → entrada 0); `Avisar gap por telegram` (main, salida 0 → entrada 0); `Avisar falla de envío por telegram` (main, salida 0 → entrada 0); `Guardar recuento en el historial` (main, salida 0 → entrada 0); `¿Hay insumos?` (main, salida 1 → entrada 0); `Avisar falla de insumos por telegram` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Insumos a recortar` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: Se llama `Loop Over Items1` (con `1`) por venir de un duplicado; en este workflow no hay otro `Loop Over Items`. Un error no capturado dentro del ciclo tira la corrida entera.

## Historial de cambios

- 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
