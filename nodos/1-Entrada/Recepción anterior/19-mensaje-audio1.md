# Nodo 19: Mensaje Audio1

- **ID en n8n**: `88e50422-1d3b-44ac-891a-91cae0a7a7cf`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Mensaje Audio1
- **Grupo funcional**: Normalización de mensajes (rama audio)
- **Estado**: Productivo

- **Descripción**:
  Normaliza el resultado de la transcripción a la misma forma `{ content, timestamp }` que usan los mensajes de texto.

- **Rol en el sistema**:
  Es la contraparte de `Datos texto` (nodo 16) para la rama de audio — asegura que, sin importar si el mensaje original era texto o audio, ambos lleguen a `Unir mensajes` (vía `Merge`) con la misma forma.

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
  - Va a: `Merge` (input 2).

- **Conexiones**:
  - Nodo(s) anterior(es): `OpenAI`.
  - Nodo(s) siguiente(s): `Merge` (input 2).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Usa `$('Parsear mensaje').item...` en vez de `$json...` para el timestamp porque los nodos intermedios (`Descarga Audio`, `OpenAI`) no conservan ese campo en su salida.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y el nodo siguiente en Conexiones (`Unir mensajes` → `Merge`, input 2); movida a `nodos/1-Entrada/Recepción anterior/`.
