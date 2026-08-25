# Nodo 19: Mensaje Audio1

- **ID en n8n**: `909026a9-3081-4621-b7af-52512bfe1889`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Mensaje Audio1
- **Grupo funcional**: Normalización de mensajes (rama audio)
- **Estado**: Productivo

- **Descripción**:
  Normaliza el resultado de la transcripción a la misma forma `{ content, timestamp }` que usan los mensajes de texto.

- **Rol en el sistema**:
  Es la contraparte de `Datos texto` (nodo 16) para la rama de audio — asegura que, sin importar si el mensaje original era texto o audio, ambos lleguen a `Unir mensajes` con la misma forma.

- **Credenciales**: N/A.

- **Entradas**:
  - `text` (transcripción) + acceso al item original de `Parsear mensaje`.
  - Viene de: `OpenAI`.

- **Parámetros técnicos**:
  - `content` = `{{ $json.text }}` (string) → texto transcripto.
  - `timestamp` = `{{ $('Parsear mensaje').item.json.created_at }}` (string) → timestamp del mensaje original (no el de la transcripción).

- **Expresiones clave**:
  - `{{ $json.text }}` → transcripción devuelta por OpenAI.
  - `{{ $('Parsear mensaje').item.json.created_at }}` → recupera el `created_at` original saltando por encima de `Descarga Audio` y `OpenAI`, que no lo propagan.

- **Comportamiento**:
  Mapeo directo, sin condiciones.

- **Salidas**:
  - `{ content, timestamp }`.
  - Va a: `Unir mensajes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `OpenAI`.
  - Nodo(s) siguiente(s): `Unir mensajes`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Usa `$('Parsear mensaje').item...` en vez de `$json...` para el timestamp porque los nodos intermedios (`Descarga Audio`, `OpenAI`) no conservan ese campo en su salida.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
