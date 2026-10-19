# Nodo 06: Purgar mensajes viejos

- **ID en n8n**: `0b4b66e6-8f11-43b5-8c6b-90a2a0d75bbc`
- **Workflow / archivo**: "Limpieza - Purgar memoria n8n_chat_histories" (`JEBhk4uylKdWfKNZ`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, Execute Query)
- **Nombre visible**: Purgar mensajes viejos
- **Grupo funcional**: forma parte de la limpieza periódica de memoria del AI Agent
- **Estado**: Productivo

- **Descripción**:
  Borra de `n8n_chat_histories` todo mensaje anterior al punto de corte
  seguro calculado para la sesión actual.

- **Rol en el sistema**:
  Es el paso que efectivamente reduce el tamaño de la sesión, manteniéndola
  por debajo del umbral de riesgo (25 mensajes, igual al
  `contextWindowLength` del nodo `Postgres Chat Memory`) sin dejar la
  memoria en un estado inconsistente para el `AI Agent`.

- **Credenciales**:
  - Postgres account (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ session_id, id_corte }` desde `Calcular corte seguro`. Si ese nodo no
    devuelve ningún ítem (nada que purgar esa vuelta), este nodo no se
    ejecuta — y al no ejecutarse, tampoco llega ningún ítem de vuelta a
    `Loop sesiones`: la corrida termina ahí mismo, sin seguir con la sesión
    siguiente (`today's plan/hallazgos-auditoria-final.md`, tema 13a).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query:
    ```sql
    DELETE FROM n8n_chat_histories
    WHERE session_id = $1 AND id < $2;
    ```
  - Query Parameters (`queryReplacement`): `={{ [ $json.session_id, $json.id_corte ] }}`

- **Expresiones clave**:
  - `{{ [ $json.session_id, $json.id_corte ] }}` → arma el array de
    parámetros posicionales de la query (`session_id`, `id_corte`).

- **Comportamiento**:
  Borra todas las filas de la sesión con `id` menor al `id_corte`
  calculado. No se genera ningún resumen de lo purgado (a diferencia de
  "Limpieza - Resumir y purgar mensajes_historial") — `n8n_chat_histories`
  solo alimenta la ventana de contexto corta del `AI Agent`, no es el
  registro histórico de la conversación (ese rol ya lo cumple
  `mensajes_historial`, que sí se resume y archiva antes de purgarse).

- **Salidas**:
  - Sin datos relevantes de salida (DELETE).
  - Vuelve a `Loop sesiones`, para procesar la siguiente sesión.

- **Conexiones**:
  - Nodo(s) anterior(es): `Calcular corte seguro`.
  - Nodo(s) siguiente(s): `Loop sesiones` (cierra el loop, mismo patrón que
    `Purgar mensajes crudos` en "Limpieza - Resumir y purgar
    mensajes_historial").

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  No resuelve el caso límite de una sesión que supera el umbral *entre* dos
  corridas del `Schedule Trigger` (hoy cada 1 hora, ver nota 01) — el
  enfoque periódico reduce mucho el riesgo pero no lo elimina al 100%. Si el
  error 400 volviera a aparecer en producción con esta protección activa, la
  alternativa más robusta (purgar en el momento, enganchado al final de cada
  turno de "Cerebro del agente") queda para una iteración futura.
  - **La corrida corta en vez de seguir con la sesión siguiente**: si
    `Calcular corte seguro` no encuentra un corte seguro (`return []`), este
    nodo no corre, no vuelve nada a `Loop sesiones`, y toda la corrida
    termina ahí — las sesiones que quedaban después en la lista de
    `Sesiones a purgar` no se purgan esa vez. Es un caso raro, pero si pasa
    se repite en cada corrida con la misma sesión atascada primero en la
    fila. Arreglo pendiente: que el loop siga con la sesión siguiente en vez
    de cortar (`today's plan/hallazgos-auditoria-final.md`, tema 13a).

- **Historial de cambios**:
  - 2026-08-07: Creación del nodo, activo desde entonces.
  - 2026-09-24: primera documentación (L8); revisada contra n8n (updatedAt
    del workflow 2026-08-29T15:13:21.797Z), sin cambios de contenido salvo
    formato del campo "Workflow / archivo" y de la credencial.
  - 2026-09-25 (L9b): corregido "Entradas" y agregado el gotcha de que, sin
    ítem de `Calcular corte seguro`, la corrida entera termina ahí (no sigue
    con la sesión siguiente como decía la nota anterior).
