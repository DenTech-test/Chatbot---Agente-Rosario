# Nodo 20: Unir mensajes

- **ID en n8n**: `f116a949-57aa-4131-a342-29b82ed37153`
- **Workflow / archivo**: `flows/Recepción de mensajes/Recepción anterior(1).json`
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Unir mensajes
- **Grupo funcional**: Buffer de Redis (procesamiento del lote acumulado)
- **Estado**: Productivo

- **Descripción**:
  Junta en un solo texto todos los mensajes individuales del lote (que llegan como items separados desde `Datos texto` o `Mensaje Audio1`), y arma el payload final con los metadatos de la conversación.

- **Rol en el sistema**:
  Convierte de vuelta N items (uno por mensaje del buffer) en un solo item con todo el contenido concatenado — es lo que finalmente se manda a contar en Postgres y de ahí al cerebro del bot.

- **Credenciales**: N/A.

- **Entradas**:
  - N items, cada uno `{ content, timestamp }`.
  - Viene de: nodo `Merge` (modo Append, 2 inputs), que a su vez recibe de `Datos texto` (input 1) y `Mensaje Audio1` (input 2).

- **Parámetros técnicos**:
  - Modo: `runOnceForAllItems` (usa `$input.all()`, corre una sola vez sobre todos los items).
  - Lenguaje: JavaScript.
  - Resumen del script:
    1. Toma todos los items con `$input.all()`.
    2. Los ordena por `timestamp` ascendente (orden cronológico real de los mensajes, no el orden en que llegan al nodo — ver "Bug corregido (2026-07-22)").
    3. Concatena el `content` de cada uno (filtrando vacíos/null) con salto de línea, ya en orden cronológico.
    4. Toma los metadatos de conversación (`conversation_id`, teléfono, nombre, account_id) de `$('Edit Fields').first().json` — son iguales para todos los mensajes del lote porque pertenecen a la misma conversación.
    5. Devuelve un único item con `{ content, conversation_id, telefono, nombre, account_id }`.

- **Expresiones clave**: N/A (código JS, no expresiones n8n).

- **Comportamiento**:
  Sin condicionales: siempre concatena y arma el objeto final igual.

- **Salidas**:
  - `{ content: "<texto unido>", conversation_id, telefono, nombre, account_id }` (un solo item).
  - Va a: `Contar Mensajes Previos`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Merge` (que recibe de `Datos texto` y `Mensaje Audio1`).
  - Nodo(s) siguiente(s): `Contar Mensajes Previos`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Usa `$('Edit Fields').first().json` para los metadatos — asume que todos los mensajes del buffer pertenecen a la misma ejecución/conversación; si el buffer llegara a mezclar mensajes de conversaciones distintas (no debería pasar por cómo está armada la key), los metadatos tomados serían incorrectos.
  - **Bug corregido (2026-07-21)**: antes, `Datos texto` y `Mensaje Audio1` conectaban directo al input de este nodo. Como ambas ramas apuntaban al mismo input, n8n disparaba una ejecución de `Unir mensajes` por cada conexión entrante (incluso cuando una rama no tenía items), en vez de esperarlas y combinarlas. Resultado: el nodo corría 2 veces por lote, mandando 2 llamadas separadas a `Cerebro del agente` y duplicando la respuesta del bot. Se agregó el nodo `Merge` (modo Append, espera a todas las ramas en curso) entre `Datos texto`/`Mensaje Audio1` y `Unir mensajes`, que ahora es el único nodo conectado a su input. Confirmado funcionando en n8n.
  - **Bug corregido (2026-07-22)**: al mandar dos audios seguidos, el texto unido salía en orden invertido (el segundo audio aparecía antes que el primero). Causa: el buffer de Redis (`Guardar en buffer`) usa `LPUSH` (inserta al inicio de la lista) a propósito, porque `Verificar debounce` depende de que `.first()` del array sea siempre el mensaje más reciente para decidir si esta ejecución sigue vigente o quedó superada por un mensaje más nuevo. Como ese orden (más nuevo primero) es necesario para el debounce, no se puede tocar el push sin romperlo. El fix se hizo acá en `Unir mensajes` en su lugar: se ordenan los items por `timestamp` antes de concatenar el contenido, en vez de confiar en el orden de llegada del array. Confirmado funcionando en n8n — mejoró la respuesta del agente.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
  - 2026-07-21: Se agregó nodo `Merge` como entrada única para evitar doble ejecución (ver "Notas / gotchas"). Actualizado workflow de referencia a "Recepción de mensajes".
  - 2026-07-22: Se agregó ordenamiento por `timestamp` antes de concatenar, para corregir el orden invertido de mensajes consecutivos (ver "Notas / gotchas").
