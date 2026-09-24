# Nodo 14: Parsear mensaje

- **ID en n8n**: `65fd899d-42c7-4452-911c-1ca85dc94a6f`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Parsear mensaje
- **Grupo funcional**: Buffer de Redis (procesamiento del lote acumulado)
- **Estado**: Productivo

- **Descripción**:
  Convierte cada mensaje (que llega como string JSON) de vuelta a un objeto, y normaliza `file_type` a `null` si no existía.

- **Rol en el sistema**:
  Redis solo guarda strings, así que los mensajes viajaron serializados desde `Guardar en buffer` hasta acá. Este nodo los deserializa para que el `Switch1` (enrutamiento texto/audio) y los nodos siguientes puedan leer los campos directo como `$json.file_type`, `$json.Contenido`, etc.

- **Credenciales**: N/A.

- **Entradas**:
  - Item con `message` (string JSON de un mensaje individual).
  - Viene de: `Split Out`.

- **Parámetros técnicos**:
  - Modo: `runOnceForEachItem`.
  - Lenguaje: JavaScript.
  - Código completo (< 30 líneas, se copia entero):
    ```js
    // Cada item trae "message" como texto JSON (así lo guardó Redis).
    // Lo parseamos a objeto para que el Switch y los nodos siguientes
    // puedan leer los campos directo como $json.file_type, $json.Contenido, etc.
    const parsed = JSON.parse($json.message);

    // Normalizamos file_type: si no existe, lo dejamos en null.
    parsed.file_type = parsed.file_type ?? null;

    return { json: parsed };
    ```

- **Expresiones clave**: N/A (código JS, no expresiones n8n).

- **Comportamiento**:
  Por cada item, parsea el JSON y devuelve el objeto ya normalizado como `json` del item.

- **Salidas**:
  - Objeto plano con los mismos campos que salían de `Edit Fields` (Contenido, account_id, conversation_id, Número de teléfono, created_at, Nombre, sender.identifier, source_id, content_type, body.id, file_type, attachment_url, attachment_extension, attachment_content_type), uno por item.
  - Va a: `Switch1`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Split Out`.
  - Nodo(s) siguiente(s): `Switch1`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Si `Edit Fields` cambia sus nombres de campo, este nodo no necesita tocarse (solo pasa el objeto entero) pero cualquier nodo que dependa de `file_type` sí depende de la normalización que hace acá.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n; movida a `nodos/1-Entrada/Recepción anterior/`. Código sin cambios.
