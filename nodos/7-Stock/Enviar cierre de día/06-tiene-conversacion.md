# Nodo 06: ¿Tiene conversación?

- **ID en n8n**: `75a4e6bd-642c-46be-8e07-1dbb329d197e`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Tiene conversación?
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Chequea que el dentista tenga una conversación de Chatwoot registrada, para poder escribirle.

- **Rol en el sistema**:
  Sin `conversation_id` no hay adónde mandar el mensaje. La rama false avisa por Telegram en vez de fallar en silencio.

- **Credenciales**: N/A.

- **Entradas**: El ítem que trae la rama anterior; la condición lee de `Loop Over Items`, no del ítem entrante.

- **Parámetros técnicos**:
  - `typeValidation: strict`, `caseSensitive: true`, `combinator: and`, versión de condiciones 3.
  - Condición (id `42b9e58b-0f98-4135-ad0e-0cd3b641938f`): `leftValue` `={{ $('Loop Over Items').item.json.conversation_id }}`, `rightValue` vacío, operador string `notEmpty` (`singleValue: true`).

- **Expresiones clave**: `={{ $('Loop Over Items').item.json.conversation_id }}` → la última conversación del dentista.

- **Comportamiento**: Si la `conversation_id` no está vacía, sigue con el armado del mensaje; si está vacía o es `NULL`, avisa por Telegram.

- **Salidas**: El ítem entrante, sin cambios.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tiene pendientes?` (Output 0).

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `conversation_id` no vacío | `Armar mensaje de cierre` |
    | Output 1 (false) | sin conversación registrada | `Avisar gap por telegram` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Es el punto donde se detecta el hueco "dentista sin conversación": pasa si el dentista nunca le escribió al bot (no hay fila en `mensajes_historial` con su teléfono).

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
