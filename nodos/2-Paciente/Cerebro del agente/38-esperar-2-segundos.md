# Nodo 38: Esperar 2 segundos

- **ID en n8n**: `dc24b0fe-b8e8-4167-be1a-35aa17271d58`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Wait (`n8n-nodes-base.wait`, v1.1)
- **Nombre visible**: Esperar 2 segundos
- **Grupo funcional**: Envío de la respuesta por WhatsApp
- **Estado**: Productivo

- **Descripción**:
  Pausa 2 segundos antes de enviar cada mensaje del lote dividido, para que
  los mensajes lleguen espaciados y no todos pegados de una vez.

- **Rol en el sistema**:
  Refuerza la simulación de "persona escribiendo" que arma `Dividir
  respuestas` — sin esta pausa, los mensajes divididos llegarían a
  WhatsApp casi instantáneos entre sí.

- **Credenciales**: N/A.

- **Entradas**: `{ mensaje, conversationId, accountId }` de `Loop Over
  Items` (rama loop). Viene de: `Loop Over Items`.

- **Parámetros técnicos**:
  - `amount`: `2` (segundos).

- **Expresiones clave**: N/A.

- **Comportamiento**: Pausa fija de 2 segundos, sin condición.

- **Salidas**: mismo ítem, sin transformar. Va solo a `HTTP Request`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (main, output 1 → input 0).
  - Nodo(s) siguiente(s): `HTTP Request` (main, output 0 → input 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: no vuelve directamente al loop. La secuencia es
  `Esperar 2 segundos` → `HTTP Request` → `Loop Over Items`: primero espera,
  después envía y recién entonces pide el siguiente mensaje. Evita que los
  envíos salgan juntos o invertidos por el orden de ejecución de las ramas.

- **Historial de cambios**:
  - 2026-10-08 (tanda 3, tema 28; publicado el 09/10): retirada la conexión
    directa al loop; queda solo el envío HTTP. `amount: 2` sin cambios.
    Verificado el 2026-10-19 con n8n-nativo: publicado = borrador, `updatedAt`
    `2026-10-18T19:29:03.895Z`.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
