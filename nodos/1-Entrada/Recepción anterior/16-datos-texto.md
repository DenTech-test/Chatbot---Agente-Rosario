# Nodo 16: Datos texto

- **ID en n8n**: `f9f5ffc7-c9cb-4faf-ab49-ff539e5f5293`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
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
  - Va a: `Merge` (input 1).

- **Conexiones**:
  - Nodo(s) anterior(es): `Switch1` (rama `Texto`).
  - Nodo(s) siguiente(s): `Merge` (input 1).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Su contraparte en la rama de audio es `Mensaje Audio1` — ambos deben mantener exactamente los mismos nombres de campo (`content`, `timestamp`) porque `Unir mensajes` los procesa juntos sin distinguir de qué rama vinieron.
  - Desde el fix del 2026-07-21, ya no conecta directo a `Unir mensajes`: pasa primero por el nodo `Merge` (20) — ver ese nodo para el porqué.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y el nodo siguiente en Conexiones (`Unir mensajes` → `Merge`, input 1); movida a `nodos/1-Entrada/Recepción anterior/`.
