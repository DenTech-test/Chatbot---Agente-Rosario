# Nodo 03: Loop Over Items1

- **ID en n8n**: `b8683871-4ca4-4c44-98fe-dcdca25414fa`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: Split In Batches (`n8n-nodes-base.splitInBatches`, v3)
- **Nombre visible**: Loop Over Items1
- **Grupo funcional**: Cron del recuento de stock (07:00): pide al dentista que cuente los insumos cuando el recuento está vencido
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Recorre los dentistas de a uno.

- **Rol en el sistema**:
  Cada dentista tiene su propia conversación; el loop evita mezclar datos. Todas las ramas terminan volviendo acá.

- **Credenciales**: N/A.

- **Entradas**: Los ítems de `Dentistas a revisar`, y luego lo que le devuelve cada rama al terminar un dentista.

- **Parámetros técnicos**:
  - `options`: `{}` (tamaño de lote 1).

- **Expresiones clave**: Los demás nodos lo leen con `$('Loop Over Items1').item.json.<campo>` (`dentista_nombre`, `telefono`, `conversation_id`, `consultorio_id`).

- **Comportamiento**: Entrega un dentista por vuelta por Output 1 (`loop`); cuando no quedan, sale por Output 0 (`done`), sin nada conectado.

- **Salidas**: Output 1 (`loop`): el dentista actual, a `Insumos a recortar`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Dentistas a revisar`, y las ramas que vuelven: `Guardar recuento en el historial`, `Avisar gap por telegram`, `Avisar falla de envío por telegram`.

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (`done`) | ya no quedan dentistas | ninguno (fin de la corrida) |
    | Output 1 (`loop`) | hay un dentista por procesar | `Insumos a recortar` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Se llama `Loop Over Items1` (con `1`) por venir de un duplicado; en este workflow no hay otro `Loop Over Items`.
  - Un error no capturado dentro del ciclo tira la corrida entera.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
