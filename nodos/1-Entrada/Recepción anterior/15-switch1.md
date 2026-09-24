# Nodo 15: Switch1

- **ID en n8n**: `0a212ad9-22bd-4e84-9abb-28154738789f`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Switch (`n8n-nodes-base.switch`, v3.4)
- **Nombre visible**: Switch1
- **Grupo funcional**: Enrutamiento de tipo de mensaje (texto/audio)
- **Estado**: Productivo

- **Descripción**:
  Enruta cada mensaje individual según su tipo: texto plano, audio (`audio/opus`), o ningún otro tipo reconocido.

- **Rol en el sistema**:
  El bot necesita tratar distinto un mensaje de texto (va directo a unirse con los demás) de uno de audio (necesita descargarse y transcribirse antes de poder unirse como texto).

- **Credenciales**: N/A.

- **Entradas**:
  - Objeto normalizado del mensaje (con `file_type`, `attachment_content_type`, etc.).
  - Viene de: `Parsear mensaje`.

- **Parámetros técnicos**:
  - Regla 1 (`Texto`): condición (string, `empty`, singleValue) `{{ $json.file_type }}` vacío.
  - Regla 2 (`Audio`): condición (string, `equals`) `{{ $json.attachment_content_type }}` == `audio/opus`.
  - Fallback: `none` (sin salida de fallback nombrada).

- **Expresiones clave**:
  - `{{ $json.file_type }}` → vacío si el mensaje no tiene adjunto (es texto plano).
  - `{{ $json.attachment_content_type }}` → `audio/opus` si el adjunto es un audio de WhatsApp/Chatwoot.

- **Comportamiento**:
  - Si `file_type` está vacío → rama `Texto` → va a `Datos texto`.
  - Si `attachment_content_type === "audio/opus"` → rama `Audio` → va a `Descarga Audio`.
  - Cualquier otro caso (otro tipo de adjunto no contemplado) → fallback `none`, sin conexión → el mensaje se descarta silenciosamente.

- **Salidas**:
  - Mismo objeto de entrada, sin modificar, según la rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `Parsear mensaje`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Texto | `file_type` vacío | `Datos texto` |
    | Audio | `attachment_content_type == "audio/opus"` | `Descarga Audio` |
    | Fallback (none) | ningún adjunto reconocido | (sin conectar — se descarta) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "El ? se usa para consultar si existe un escalón antes de seguir bajando por la indentación. Esto se usa porque cuando es texto, el escalón 'attachments' no existe."
  - Solo reconoce `audio/opus` como tipo de audio — otros formatos de audio (o video, imágenes, PDFs) no tienen rama propia todavía y caen en el fallback sin procesar.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n; movida a `nodos/1-Entrada/Recepción anterior/`.
