# Nodo 21: Unir mensajes

- **ID en n8n**: `633a6a78-9b7b-46ad-85ab-d59a2884f9ab`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Unir mensajes
- **Grupo funcional**: Buffer de Redis (procesamiento del lote acumulado)
- **Estado**: Productivo

- **Descripción**:
  Junta en un solo texto todos los mensajes individuales del lote (que llegan como items separados desde `Merge`), y arma el payload final con los metadatos de la conversación.

- **Rol en el sistema**:
  Convierte de vuelta N items (uno por mensaje del buffer) en un solo item con todo el contenido concatenado — es lo que finalmente se manda a contar en Postgres y de ahí al cerebro del bot.

- **Credenciales**: N/A.

- **Entradas**:
  - N items, cada uno `{ content, timestamp }`.
  - Viene de: `Merge`.

- **Parámetros técnicos**:
  - Modo: `runOnceForAllItems` (usa `$input.all()`, corre una sola vez sobre todos los items).
  - Lenguaje: JavaScript.
  - Código completo (< 30 líneas, se copia entero):
    ```js
    // Junta los N mensajes del buffer (uno por item) en un solo texto.
    // Cada item llega desde "Datos texto" o "Mensaje Audio1" con { content, timestamp }.
    const items = $input.all();

    // Ordenamos por timestamp real del mensaje, no por orden de llegada al nodo.
    const ordenados = [...items].sort((a, b) =>
      new Date(a.json.timestamp) - new Date(b.json.timestamp)
    );

    const textoUnido = ordenados
      .map(i => i.json.content)
      .filter(c => c !== null && c !== undefined && String(c).trim() !== '')
      .join('\n');

    const meta = $('Edit Fields').first().json;

    return [{
      json: {
        content: textoUnido,
        conversation_id: meta.conversation_id,
        telefono: meta['Número de teléfono'],
        nombre: meta.Nombre,
        account_id: meta.account_id,
      },
    }];
    ```

- **Expresiones clave**: N/A (código JS, no expresiones n8n).

- **Comportamiento**:
  Sin condicionales: siempre concatena y arma el objeto final igual.

- **Salidas**:
  - `{ content: "<texto unido>", conversation_id, telefono, nombre, account_id }` (un solo item).
  - Va a: `Contar Mensajes Previos`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Merge`.
  - Nodo(s) siguiente(s): `Contar Mensajes Previos`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Usa `$('Edit Fields').first().json` para los metadatos — asume que todos los mensajes del buffer pertenecen a la misma ejecución/conversación; si el buffer llegara a mezclar mensajes de conversaciones distintas (no debería pasar por cómo está armada la key), los metadatos tomados serían incorrectos.
  - **Bug corregido (2026-07-21)**: antes, `Datos texto` y `Mensaje Audio1` conectaban directo al input de este nodo. Como ambas ramas apuntaban al mismo input, n8n disparaba una ejecución de `Unir mensajes` por cada conexión entrante (incluso cuando una rama no tenía items), en vez de esperarlas y combinarlas. Resultado: el nodo corría 2 veces por lote, mandando 2 llamadas separadas a `Cerebro del agente` y duplicando la respuesta del bot. Se agregó el nodo `Merge` (modo Append, espera a todas las ramas en curso) entre `Datos texto`/`Mensaje Audio1` y `Unir mensajes`, que ahora es el único nodo conectado a su input. Confirmado funcionando en n8n.
  - **Bug corregido (2026-07-22)**: al mandar dos audios seguidos, el texto unido salía en orden invertido (el segundo audio aparecía antes que el primero). Causa: el buffer de Redis (`Guardar en buffer`) usa `LPUSH` (inserta al inicio de la lista) a propósito, porque `Verificar debounce` depende de que `.first()` del array sea siempre el mensaje más reciente para decidir si esta ejecución sigue vigente o quedó superada por un mensaje más nuevo. Como ese orden (más nuevo primero) es necesario para el debounce, no se puede tocar el push sin romperlo. El fix se hizo acá en `Unir mensajes` en su lugar: se ordenan los items por `timestamp` antes de concatenar el contenido, en vez de confiar en el orden de llegada del array. Confirmado funcionando en n8n.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-07-21: Se agregó nodo `Merge` como entrada única para evitar doble ejecución (ver "Notas / gotchas"). Actualizado workflow de referencia a "Recepción de mensajes".
  - 2026-07-22: Se agregó ordenamiento por `timestamp` antes de concatenar, para corregir el orden invertido de mensajes consecutivos (ver "Notas / gotchas").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z). **Discrepancia**: el ID documentado hasta ahora (`f116a949-57aa-4131-a342-29b82ed37153`) no coincide con el real en n8n (`633a6a78-9b7b-46ad-85ab-d59a2884f9ab`), a pesar de que la entrada del 2026-07-21 decía haberlo corregido — anotado en "Discrepancias" de `project status/node-list-sistema.md`. Código y comportamiento sin cambios (verificado literal contra n8n). Movida a `nodos/1-Entrada/Recepción anterior/`.
