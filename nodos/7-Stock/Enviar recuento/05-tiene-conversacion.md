# Nodo 05: ¿Tiene conversación?

- **ID en n8n**: `233cecfd-f25b-4a32-a4ef-b02f7675b7c7`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Tiene conversación?
- **Grupo funcional**: Cron del recuento de stock (07:00): pide al dentista que cuente los insumos cuando el recuento está vencido
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Chequea que el dentista tenga una conversación de Chatwoot registrada, para poder escribirle.

- **Rol en el sistema**:
  Sin `conversation_id` no hay adónde mandar el mensaje. La rama false avisa por Telegram en vez de fallar en silencio.

- **Credenciales**: N/A.

- **Entradas**: El ítem que trae la rama anterior; la condición lee de `Loop Over Items1`, no del ítem entrante.

- **Parámetros técnicos**:
  - `typeValidation: strict`, `caseSensitive: true`, `combinator: and`, versión de condiciones 3.
  - Condición (id `42b9e58b-0f98-4135-ad0e-0cd3b641938f`): `leftValue` `={{ $('Loop Over Items1').item.json.conversation_id }}`, `rightValue` vacío, operador string `notEmpty` (`singleValue: true`).

- **Expresiones clave**: `={{ $('Loop Over Items1').item.json.conversation_id }}` → la última conversación del dentista.

- **Comportamiento**: Si la `conversation_id` no está vacía, sigue con el armado del mensaje; si está vacía o es `NULL`, avisa por Telegram.

- **Salidas**: El ítem entrante, sin cambios.

- **Conexiones**:
  - Nodo(s) anterior(es): `Insumos a recortar`.

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `conversation_id` no vacío | `Armar mensaje de recuento` |
    | Output 1 (false) | sin conversación registrada | `Avisar gap por telegram` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Es el punto donde se detecta el hueco "dentista sin conversación": pasa si el dentista nunca le escribió al bot (no hay fila en `mensajes_historial` con su teléfono).
  - **Corre por ítem**: recibe un ítem por insumo. Con conversación, los ítems pasan juntos a `Armar mensaje de recuento`. Sin conversación, cada insumo dispara `Avisar gap por telegram` por separado: llegan tantos avisos como insumos activos (⚠️ a confirmar con Dueño).

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
