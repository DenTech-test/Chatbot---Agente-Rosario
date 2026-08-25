# Nodo 16: Datos texto

- **ID en n8n**: `1226d328-26c9-49ba-81c7-6a2de6646155`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Datos texto
- **Grupo funcional**: Normalización de mensajes (rama texto)
- **Estado**: Productivo

- **Descripción**:
  Normaliza un mensaje de texto a la forma común `{ content, timestamp }` que espera el nodo de unión de mensajes.

- **Rol en el sistema**:
  Tanto los mensajes de texto como los de audio (ya transcriptos) deben converger a la misma forma antes de `Unir mensajes`, para poder concatenarlos sin importar de qué rama vinieron.

- **Credenciales**: N/A.

- **Entradas**:
  - Objeto del mensaje de texto (con `Contenido`, `created_at`, etc.).
  - Viene de: `Switch1` (rama `Texto`).

- **Parámetros técnicos**:
  - `content` = `{{ $json.Contenido }}` (string).
  - `timestamp` = `{{ $json.created_at }}` (string).

- **Expresiones clave**:
  - `{{ $json.Contenido }}` → texto del mensaje.
  - `{{ $json.created_at }}` → fecha/hora ISO del mensaje.

- **Comportamiento**:
  Mapeo directo, sin condiciones.

- **Salidas**:
  - `{ content, timestamp }`.
  - Va a: `Unir mensajes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Switch1` (rama `Texto`).
  - Nodo(s) siguiente(s): `Unir mensajes`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Su contraparte en la rama de audio es `Mensaje Audio1` — ambos deben mantener exactamente los mismos nombres de campo (`content`, `timestamp`) porque `Unir mensajes` los procesa juntos sin distinguir de qué rama vinieron.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
