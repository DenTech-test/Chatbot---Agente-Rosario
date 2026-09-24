# Nodo 14: Loop Over Items

- **ID en n8n**: `43abc2ae-149c-4d4c-9a98-8c1493abf397`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Split In Batches (`n8n-nodes-base.splitInBatches`, v3)
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: Cola de salida propia (Fase 3, decisión 5 del plan)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Procesa los mensajes divididos de a uno, con una espera entre cada envío — clon del nodo homónimo de "Cerebro del agente".

- **Rol en el sistema**:
  Permite mandar varios mensajes cortos con un ritmo natural (con pausa) en vez de todos de una vez.

- **Credenciales**: N/A.

- **Parámetros técnicos**: `options: {}` (batch size por defecto, 1 item por vuelta).

- **Expresiones clave**: N/A.

- **Comportamiento**: Output 0 (done) sin conexión. Output 1 (loop) entrega el mensaje actual a `Esperar 2 segundos`, que a su vez vuelve a este nodo para el siguiente mensaje (y en paralelo dispara el envío del mensaje actual).

- **Salidas**: ítem actual del lote, o nada si ya se procesaron todos.

- **Conexiones**:
  - Nodo(s) anterior(es): `Limpiar mensajes`; también recibe la vuelta desde `Esperar 2 segundos`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (done) | no quedan más mensajes por enviar | (ninguno, fin del workflow) |
    | Output 1 (loop) | queda al menos un mensaje | `Esperar 2 segundos` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 19 a 14, sin cambios de contenido.
