# Nodo 16: Guardar respuesta del agente

- **ID en n8n**: (confirmar en n8n si hace falta exactitud total — nodo agregado 2026-07-25)
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Guardar respuesta del agente
- **Grupo funcional**: Persistencia — historial de conversación
- **Estado**: Productivo

- **Descripción**:
  Guarda en `mensajes_historial` la respuesta que generó el `AI Agent`, con `rol = 'assistant'`.

- **Rol en el sistema**:
  Sin este nodo, `mensajes_historial` solo tenía los mensajes del usuario — el historial que arma `Preparar entrada` para el `AI Agent` era de un solo lado (nunca incluía lo que el propio bot había dicho antes). Esto hacía que el agente no tuviera memoria de sus propias respuestas anteriores: podía repetirse, contradecirse, o no recordar compromisos que él mismo había asumido en la conversación. Con este nodo, el historial queda completo de los dos lados.

- **Credenciales**:
  - `Postgres account` (Postgres, id `4ITzgBXmID6eug6l`).

- **Entradas**:
  - `{ output, ... }` (salida del `AI Agent`, un único item).
  - Viene de: `AI Agent` (rama en paralelo a `Sanitizar formato`).

- **Parámetros técnicos**:
  - Operación: `executeQuery`.
  - Query: `INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido) VALUES ($1, $2, 'assistant', $3)`.
  - Query replacement (fix 2026-07-27, ver Notas/gotchas): `{{ [ $('Llamada de recepción').item.json.conversation_id, $('Llamada de recepción').item.json.telefono, $json.output ] }}` — array real, ya no string con comas.
  - Se guarda el texto **crudo** del `AI Agent` (`$json.output`, antes de `Sanitizar formato`/`Dividir respuestas`), una sola fila por respuesta lógica — no una fila por cada mensaje corto en que se divide la respuesta para WhatsApp. Así el historial que se le vuelve a pasar al LLM queda como una conversación limpia, sin el ruido de cómo se fragmentó visualmente en el chat.

- **Expresiones clave**:
  - `{{ $('Llamada de recepción').item.json.conversation_id }}` / `.telefono` → identidad de la conversación, tomada del trigger.
  - `{{ $json.output }}` → texto de respuesta del `AI Agent`, tal cual lo generó el modelo.

- **Comportamiento**:
  Inserta una fila con `rol` fijo `'assistant'` y el `output` crudo del agente.

- **Salidas**:
  - Sin uso downstream (rama de logging).
  - Va a: nada (nodo hoja).

- **Conexiones**:
  - Nodo(s) anterior(es): `AI Agent`.
  - Nodo(s) siguiente(s): ninguno.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - No necesita `Always Output Data` ni `Execute Once`: solo recibe 1 item (la salida del `AI Agent`, que ya viene consolidada) y nada lee su salida después, así que no importa si el INSERT no devuelve filas.
  - **Bug corregido (2026-07-27):** mismo problema que en `06-guardar-mensaje-del-usuario.md` — el `Query Replacement` armado como string con comas literales truncaba `$json.output` (texto libre del agente, con comas normales) en la primera coma. Fix: array real (`{{ [a, b, c] }}`) en vez de string concatenado.
  - **Nombre real en n8n vs. esta nota**: el nodo aparece en n8n como `Execute a SQL query`, no como `Guardar respuesta del agente` — el nombre no se corrigió en el canvas al momento de este fix (2026-07-27), solo se ajustó la lógica. Renombrar en n8n si se quiere mantener consistencia con esta documentación.
  - **Ya no es la única fuente de memoria del agente**: desde el 2026-07-27 el `AI Agent` tiene un nodo `Postgres Chat Memory` nativo conectado (ver `09-ai-agent.md`), que persiste el historial en su propia tabla (`n8n_chat_histories`). Este nodo (`mensajes_historial`) se mantiene como log/auditoría, ya no como fuente de contexto para el LLM.

- **Historial de cambios**:
  - 2026-07-25: Nodo agregado (faltaba en el diseño original — ver plan `today's plan/cerebro-del-agente.md`, discusión sobre por qué hace falta guardar también la respuesta del agente).
  - 2026-07-25: Bug detectado en producción — la query quedó con un carácter `-` de más al final (`VALUES ($1, $2, 'assistant', $3)\n-`), rompiendo el INSERT con `Syntax error at line 3 near "-"` en cada respuesta del agente (3 ejecuciones fallidas seguidas: n8n #1416, #1420, #1424). Detectado al revisar los avisos reales que disparó el nuevo Error Workflow (ver `nodos/nodos-notificación-de-errores/`). Corregido quitando el `-`; confirmado sin errores en la ejecución #1429.
  - 2026-07-27: Fix de `Query Replacement` (string con comas → array real). Pasó a ser un nodo de logging/auditoría, no la fuente de memoria del agente (reemplazada por `Postgres Chat Memory`).
