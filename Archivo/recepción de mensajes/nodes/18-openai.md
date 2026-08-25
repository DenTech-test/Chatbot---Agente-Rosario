# Nodo 18: OpenAI

- **ID en n8n**: `2ef35cb2-0f38-4891-a15e-fde37d34acb2`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: OpenAI — recurso Audio (`@n8n/n8n-nodes-langchain.openAi`, v1.8)
- **Nombre visible**: OpenAI
- **Grupo funcional**: Procesamiento de audio (transcripción)
- **Estado**: Productivo

- **Descripción**:
  Transcribe a texto el audio descargado en el nodo anterior, usando el modelo de transcripción de audio de OpenAI (Whisper).

- **Rol en el sistema**:
  Permite que un mensaje de voz del cliente termine tratándose exactamente igual que un mensaje de texto en el resto del flujo (se une con los demás mensajes del buffer y se manda al cerebro del bot como texto plano).

- **Credenciales**:
  - `n8n free OpenAI API credits` (OpenAI API).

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
  - Usa una credencial de créditos gratuitos de OpenAI (`n8n free OpenAI API credits`) — si se agota o expira, la transcripción de audio deja de funcionar hasta reemplazar la credencial.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
