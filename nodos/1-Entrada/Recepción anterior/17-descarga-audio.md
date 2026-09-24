# Nodo 17: Descarga Audio

- **ID en n8n**: `22869153-638e-415b-959c-b9958bf608f7`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.2)
- **Nombre visible**: Descarga Audio
- **Grupo funcional**: Procesamiento de audio (transcripción)
- **Estado**: Productivo

- **Descripción**:
  Descarga el archivo de audio del mensaje (adjunto de Chatwoot) para poder pasárselo al nodo de transcripción de OpenAI.

- **Rol en el sistema**:
  El nodo de OpenAI necesita el binario del audio, no solo la URL — este nodo hace el fetch autenticado contra la URL del adjunto.

- **Credenciales**:
  - `Header Auth  (descargar audio)` (Header Auth genérico, id `D2cQn1QsIcdtU2RM`).

- **Entradas**:
  - Objeto del mensaje de audio, con `attachment_url`.
  - Viene de: `Switch1` (rama `Audio`).

- **Parámetros técnicos**:
  - URL: `{{ $json.attachment_url }}`.
  - Autenticación: `genericCredentialType` → `httpHeaderAuth`.
  - Método: no especificado explícitamente (default GET de n8n).
  - Sin opciones adicionales configuradas (`options: {}`).

- **Expresiones clave**:
  - `{{ $json.attachment_url }}` → URL del adjunto de audio, tal como llegó de `Edit Fields` (nodo 07).

- **Comportamiento**:
  Hace la request HTTP con el header de autenticación configurado y devuelve el binario descargado.

- **Salidas**:
  - Binario del archivo de audio (adjunto en el item de salida).
  - Va a: `OpenAI`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Switch1` (rama `Audio`).
  - Nodo(s) siguiente(s): `OpenAI`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Depende de que `attachment_url` (armado en `Edit Fields`, nodo 07) sea una URL accesible con el header configurado en la credencial `Header Auth  (descargar audio)` — si Chatwoot cambia el esquema de auth de sus adjuntos, esta credencial hay que actualizarla.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n. **Discrepancia**: el nombre de la credencial documentado antes era "Header Auth account"; el real en n8n es "Header Auth  (descargar audio)" (id `D2cQn1QsIcdtU2RM`) — anotado en "Discrepancias" de `project status/node-list-sistema.md`. Movida a `nodos/1-Entrada/Recepción anterior/`.
