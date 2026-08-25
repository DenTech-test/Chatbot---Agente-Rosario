# Nodo 17: Descarga Audio

- **ID en n8n**: `dbd8a2a3-13e4-41f3-9459-41a9f44bcffb`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.2)
- **Nombre visible**: Descarga Audio
- **Grupo funcional**: Procesamiento de audio (transcripción)
- **Estado**: Productivo

- **Descripción**:
  Descarga el archivo de audio del mensaje (adjunto de Chatwoot) para poder pasárselo al nodo de transcripción de OpenAI.

- **Rol en el sistema**:
  El nodo de OpenAI necesita el binario del audio, no solo la URL — este nodo hace el fetch autenticado contra la URL del adjunto.

- **Credenciales**:
  - `Header Auth account` (Header Auth genérico).

- **Entradas**:
  - Objeto del mensaje de audio, con `attachment_url`.
  - Viene de: `Switch1` (rama `Audio`).

- **Parámetros técnicos**:
  - URL: `{{ $json.attachment_url }}`.
  - Autenticación: `genericCredentialType` → `httpHeaderAuth`.
  - Método: no especificado explícitamente (default GET de n8n).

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
  - Depende de que `attachment_url` (armado en `Edit Fields`, nodo 07) sea una URL accesible con el header configurado en la credencial `Header Auth account` — si Chatwoot cambia el esquema de auth de sus adjuntos, esta credencial hay que actualizarla.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
