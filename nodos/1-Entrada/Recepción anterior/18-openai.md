# Nodo 18: OpenAI

- **ID en n8n**: `610b4025-1253-4920-a0b9-f47accc89e95`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: OpenAI — recurso Audio (`@n8n/n8n-nodes-langchain.openAi`, v1.8)
- **Nombre visible**: OpenAI
- **Grupo funcional**: Procesamiento de audio (transcripción)
- **Estado**: Productivo

- **Descripción**:
  Transcribe a texto el audio descargado en el nodo anterior, usando el modelo de transcripción de audio de OpenAI (Whisper).

- **Rol en el sistema**:
  Permite que un mensaje de voz del cliente termine tratándose exactamente igual que un mensaje de texto en el resto del flujo (se une con los demás mensajes del buffer y se manda al cerebro del bot como texto plano).

- **Credenciales**:
  - `OpenAI Agente rosario` (OpenAI API, id `nZcUK9PRsR8ZtkKf`).

- **Entradas**:
  - Binario de audio.
  - Viene de: `Descarga Audio`.

- **Parámetros técnicos**:
  - Resource: `audio`.
  - Operation: `transcribe`.
  - Sin opciones adicionales configuradas (`options: {}`).

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Envía el binario a la API de OpenAI y devuelve la transcripción en `$json.text`.

- **Salidas**:
  - `text`: transcripción del audio.
  - Va a: `Mensaje Audio1`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Descarga Audio`.
  - Nodo(s) siguiente(s): `Mensaje Audio1`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "se pone 'data' porque el input que le llega se llama así" — referencia a cómo el nodo espera el campo binario de entrada (`data`) proveniente de `Descarga Audio`.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n. **Discrepancia**: la nota anterior decía que la credencial era "n8n free OpenAI API credits"; la real en n8n es "OpenAi account" (id `zo6bVOy7danTBQuk`) — anotado en "Discrepancias" de `project status/node-list-sistema.md`. Movida a `nodos/1-Entrada/Recepción anterior/`.
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 0): credencial cambiada de `OpenAi account` (`zo6bVOy7danTBQuk`) a `OpenAI Agente rosario`.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-09-29T17:47:46.865Z); el resto del nodo sin cambios.
