# Nodo 03: Loop sesiones

- **ID en n8n**: `c6e08c7a-daef-4ffe-ad32-343cd3047934`
- **Workflow / archivo**: "Limpieza - Purgar memoria n8n_chat_histories" (`JEBhk4uylKdWfKNZ`)
- **Tipo**: Split In Batches (`n8n-nodes-base.splitInBatches`, v3)
- **Nombre visible**: Loop sesiones
- **Grupo funcional**: forma parte de la limpieza periódica de memoria del AI Agent
- **Estado**: Productivo

- **Descripción**:
  Procesa una sesión a purgar por vez, mismo patrón de loop que `Loop
  conversaciones` en "Limpieza - Resumir y purgar mensajes_historial".

- **Rol en el sistema**:
  Evita procesar todas las sesiones a purgar en paralelo o en un solo query
  masivo — cada sesión pasa individualmente por el cálculo de corte seguro
  antes de borrarse.

- **Credenciales**: N/A.

- **Entradas**:
  - Items de `Sesiones a purgar`: `{ session_id, cantidad }` por sesión.
  - En vueltas siguientes del loop, recibe de vuelta el flujo desde `Purgar
    mensajes viejos`.

- **Parámetros técnicos**:
  - Batch Size: 1 (default, sin opciones adicionales seteadas).

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Toma una sesión a la vez de la lista recibida. Mientras queden sesiones
  sin procesar, envía el item actual por la salida 1 (item actual). Cuando
  se terminan todas, la salida 0 (loop done) queda sin conexión — el
  workflow simplemente termina ahí.

- **Salidas**:

  | Rama / output | Condición | Nodo destino |
  |---|---|---|
  | Output 0 (loop done) | ya no quedan sesiones sin procesar | sin conexión (fin del workflow) |
  | Output 1 (item actual) | queda al menos una sesión sin procesar | `Traer mensajes de la sesión` |

- **Conexiones**:
  - Nodo(s) anterior(es): `Sesiones a purgar` (primera vuelta), `Purgar
    mensajes viejos` (cierra el loop).
  - Nodo(s) siguiente(s): ver tabla arriba.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  Si una sesión no tiene corte seguro esa vuelta (ver `Calcular corte
  seguro`), no llega ningún ítem a `Purgar mensajes viejos` — y como ese
  nodo tampoco corre, no vuelve nada acá: la corrida entera termina ahí, no
  avanza a la sesión siguiente (corregido en el L9b; ver `06-purgar-mensajes-viejos.md`
  y `today's plan/hallazgos-auditoria-final.md`, tema 13a).

- **Historial de cambios**:
  - 2026-08-07: Creación del nodo, activo desde entonces.
  - 2026-09-24: primera documentación (L8); revisada contra n8n (updatedAt
    del workflow 2026-08-29T15:13:21.797Z), sin cambios de contenido salvo
    formato del campo "Workflow / archivo".
  - 2026-09-25 (L9b): corregido el gotcha — decía que el loop "no se traba"
    y avanzaba igual a la sesión siguiente; en realidad, sin ítem de vuelta
    desde `Purgar mensajes viejos` la corrida entera termina ahí. Corrección
    de consistencia con `06-purgar-mensajes-viejos.md` (no era una de las 8
    correcciones listadas del lote, pero quedaba contradictoria con ella).
