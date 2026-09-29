# Nodo 03: Loop Over Items

- **ID en n8n**: `582a4348-e00e-4490-ab70-4e59928ccb6f`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: Split In Batches (`n8n-nodes-base.splitInBatches`, v3)
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: Cron de la pregunta por turno terminado (cada 15 min): pregunta al dentista 15 minutos después de que termina un turno
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Recorre los dentistas de a uno.

- **Rol en el sistema**:
  Cada dentista tiene su propio mensaje y su propia conversación; el loop evita mezclar datos entre ellos. Todas las ramas terminan volviendo acá (ver conexiones).

- **Credenciales**: N/A.

- **Entradas**: Los ítems de `Dentistas a revisar`, y luego lo que le devuelve cada rama al terminar un dentista.

- **Parámetros técnicos**:
  - `options`: `{}` (tamaño de lote por defecto, 1).

- **Expresiones clave**: Los demás nodos lo leen con `$('Loop Over Items').item.json.<campo>`.

- **Comportamiento**: Entrega un dentista por vuelta por Output 1 (`loop`); cuando no quedan, sale por Output 0 (`done`), que no tiene nada conectado y termina la corrida.

- **Salidas**: Output 1 (`loop`): el dentista actual, a `Call 'Consultar turnos pendientes de cierre'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Dentistas a revisar`, y las ramas que vuelven: `¿Tiene pendientes?` (false), `Guardar pregunta en el historial`, `Avisar gap por telegram`, `Avisar falla de envío por telegram`.

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (`done`) | ya no quedan dentistas | ninguno (fin de la corrida) |
    | Output 1 (`loop`) | hay un dentista por procesar | `Call 'Consultar turnos pendientes de cierre'` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Un error no capturado en cualquier nodo del ciclo tira la corrida entera y los dentistas que faltaban no se procesan.
  - Es un loop, pero no una rama de decisión (If/Switch).

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
