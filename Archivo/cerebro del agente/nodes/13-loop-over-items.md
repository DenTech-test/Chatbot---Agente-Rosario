# Nodo 13: Loop Over Items

- **ID en n8n**: `e1ae4874-17bc-4c1d-9f26-e582136a6791`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Split In Batches (`n8n-nodes-base.splitInBatches`, v3)
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: Envío de la respuesta (patrón multi-mensaje humanizado)
- **Estado**: Productivo

- **Descripción**:
  Procesa los mensajes divididos de a uno por vez, para poder esperar entre cada envío y simular que una persona está tipeando varios mensajes seguidos.

- **Rol en el sistema**:
  Sin este loop, todos los mensajes se mandarían de una — el `Esperar 2 segundos` que sigue solo tiene sentido si hay un ciclo que vuelve acá por cada item.

- **Credenciales**: N/A.

- **Entradas**:
  - N items `{ mensaje, conversationId, accountId }` (primera vuelta) o el mismo item re-entrando desde `Esperar 2 segundos` (vueltas siguientes).
  - Viene de: `Limpiar mensajes` (primera vuelta), `Esperar 2 segundos` (vueltas siguientes, ciclo).

- **Parámetros técnicos**:
  - Batch size: default (1 item por vuelta, comportamiento estándar de `Split In Batches` sin tamaño de lote configurado explícitamente — `options: {}`).

- **Expresiones clave**: N/A.

- **Comportamiento**:
  - Output 0 ("done", todos los items ya procesados): sin conexión — no hace nada al terminar el loop.
  - Output 1 ("loop", siguiente item pendiente): va a `Esperar 2 segundos`.

- **Salidas**:
  - Output 0 (done): sin conexión.
  - Output 1 (loop): un item por vez, hacia `Esperar 2 segundos`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Limpiar mensajes`, `Esperar 2 segundos` (ciclo).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (done) | ya no quedan items | (sin conectar) |
    | Output 1 (loop) | queda al menos un item | `Esperar 2 segundos` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Que el output "done" no esté conectado significa que no hay ninguna acción de cierre después de mandar todos los mensajes (ej. no hay un log final ni una notificación) — es intencional dado el estado actual del flujo, pero a tener en cuenta si más adelante se necesita hacer algo al terminar de enviar toda la respuesta.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
