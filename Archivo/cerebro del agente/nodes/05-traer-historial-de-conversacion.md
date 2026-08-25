# Nodo 05: Traer historial de conversacion

- **ID en n8n**: `76eea193-7e2f-4ede-b702-35819f110e18`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer historial de conversacion
- **Grupo funcional**: Persistencia — historial de conversación
- **Estado**: Productivo (con TODO pendiente, ver Notas)

- **Descripción**:
  Trae los últimos mensajes guardados de esta conversación en `mensajes_historial`, para dárselos de contexto al `AI Agent`.

- **Rol en el sistema**:
  Sin este nodo el AI Agent no tendría memoria de la conversación — cada mensaje se respondería como si fuera el primero. Es el mecanismo de "memoria" del Cerebro (no usa el nodo de memoria nativo de LangChain, sino un query directo a Postgres).

- **Credenciales**:
  - `Postgres account` (Postgres, id `4ITzgBXmID6eug6l`).

- **Entradas**:
  - `{ id, nombre, rol }` (de `Buscar cliente por telefono` o `Crear cliente nuevo`).
  - Viene de: `Cliente existe` (rama TRUE) o `Crear cliente nuevo`.

- **Parámetros técnicos**:
  - Operación: `executeQuery`.
  - Query: `SELECT contenido, rol FROM mensajes_historial WHERE conversation_id = $1 ORDER BY created_at DESC LIMIT 10` (N=10 confirmado 2026-07-25; se sacó el comentario SQL viejo que decía "falta definir N").
  - Query replacement: `{{ $('Llamada de recepción').item.json.conversation_id }}` (parámetro `$1`).

- **Expresiones clave**:
  - `{{ $('Llamada de recepción').item.json.conversation_id }}` → id de conversación, tomado del trigger (no de `Cliente existe`, que no lo trae).

- **Comportamiento**:
  Devuelve hasta 10 filas `{ contenido, rol }`, ordenadas de más nuevo a más viejo (`DESC`). El orden se invierte más adelante en `Preparar entrada` para que quede cronológico.

- **Salidas**:
  - N items (hasta 10), cada uno `{ contenido, rol }`.
  - Va a: `Preparar entrada`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Cliente existe` (rama TRUE), `Crear cliente nuevo`.
  - Nodo(s) siguiente(s): `Preparar entrada`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Depende de que `mensajes_historial` ya tenga filas — para una conversación nueva, esta query devuelve 0 items, y `Preparar entrada` arma un `historial` vacío. Por eso tiene `Always Output Data` activado: sin él, 0 filas cortaría la cadena y `Preparar entrada` no recibiría nada.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
  - 2026-07-25: Reordenado el flujo — este nodo ahora conecta directo a `Preparar entrada` (antes iba a `Guardar mensaje del usuario`, que quedó reubicado después de `Preparar entrada` para evitar que corriera una vez por cada fila del historial, ver `06-guardar-mensaje-del-usuario.md`).
