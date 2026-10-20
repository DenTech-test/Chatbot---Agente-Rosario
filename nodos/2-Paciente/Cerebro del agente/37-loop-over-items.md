# Nodo 37: Loop Over Items

- **ID en n8n**: `8410c075-b1a2-494f-84d6-6f31c453ffa0`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Split In Batches (`n8n-nodes-base.splitInBatches`, v3)
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: Envío de la respuesta por WhatsApp
- **Estado**: Productivo

- **Descripción**:
  Procesa los mensajes divididos de a uno, en loop, para mandarlos por
  WhatsApp con una pausa entre cada uno (simula que una persona escribe
  varios mensajes seguidos, no un párrafo pegado).

- **Rol en el sistema**:
  Es el mecanismo estándar de n8n para iterar ítem por ítem cuando hace
  falta una acción entre cada uno (acá, `Esperar 2 segundos` +
  `HTTP Request`).

- **Credenciales**: N/A.

- **Entradas**: N ítems `{ mensaje, conversationId, accountId }` de
  `Limpiar mensajes` en la primera pasada; en las siguientes recibe la
  respuesta de `HTTP Request`, que habilita avanzar al próximo mensaje.

- **Parámetros técnicos**:
  - `options: {}` (tamaño de batch por defecto: 1 ítem por vuelta).

- **Expresiones clave**: N/A.

- **Comportamiento**: En cada vuelta, saca un ítem del lote y lo manda por
  el output "loop"; cuando ya no quedan ítems, emite por el output "done"
  (sin conexión, no se usa).

- **Salidas**: un ítem por vez (output "loop") hasta agotar el lote.

- **Conexiones**:
  - Nodo(s) anterior(es): `Limpiar mensajes` (main, output 0 → input 0),
    `HTTP Request` (main, output 0 → input 0).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | done (output 0) | lote agotado | (sin conexión) |
    | loop (output 1) | quedan ítems | `Esperar 2 segundos` (main, input 0) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El retorno del loop sale de `HTTP Request`, después del envío. Así cada
    mensaje espera 2 segundos y se envía antes de pedir el siguiente; el
    orden no depende de la posición de los nodos en el lienzo.
  - El output "done" queda sin conectar a propósito — el workflow no
    necesita hacer nada más una vez enviados todos los mensajes, cada envío
    ya ocurrió dentro del loop (vía `HTTP Request`, nodo 39).

- **Historial de cambios**:
  - 2026-10-08 (tanda 3, tema 28; publicado el 09/10): el retorno pasa de
    `Esperar 2 segundos` a `HTTP Request`. Parámetros sin cambios. Verificado
    el 2026-10-19 con n8n-nativo: publicado = borrador, `updatedAt`
    `2026-10-18T19:29:03.895Z`; conexiones comprobadas una por una.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
