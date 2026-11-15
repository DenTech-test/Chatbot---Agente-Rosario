# Nodo 15: Switch1

- **ID en n8n**: `0a212ad9-22bd-4e84-9abb-28154738789f`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Switch (`n8n-nodes-base.switch`, v3.4)
- **Nombre visible**: Switch1
- **Grupo funcional**: Enrutamiento de tipo de mensaje (texto/audio)
- **Estado**: Productivo

- **Descripción**:
  Enruta cada mensaje individual según su tipo: texto plano, audio (tipo MIME que empieza con `audio/`), o ningún otro tipo reconocido.

- **Rol en el sistema**:
  El bot necesita tratar distinto un mensaje de texto (va directo a unirse con los demás) de uno de audio (necesita descargarse y transcribirse antes de poder unirse como texto).

- **Credenciales**: N/A.

- **Entradas**:
  - Objeto normalizado del mensaje (con `file_type`, `attachment_content_type`, etc.).
  - Viene de: `Parsear mensaje`.

- **Parámetros técnicos**:
  - Regla 1 (`Texto`): condición (string, `empty`, singleValue) `{{ $json.file_type }}` vacío.
  - Regla 2 (`Audio`): condición (string, `startsWith`) `={{ $json.attachment_content_type }}` empieza con `audio/`; `caseSensitive: true`, `typeValidation: strict`.
  - Fallback: `none` (sin salida de fallback nombrada).

- **Expresiones clave**:
  - `{{ $json.file_type }}` → vacío si el mensaje no tiene adjunto (es texto plano).
  - `{{ $json.attachment_content_type }}` → tipo MIME del adjunto; la regla de audio acepta el prefijo `audio/` (por ejemplo, `audio/ogg` o `audio/opus`).

- **Comportamiento**:
  - Si `file_type` está vacío → rama `Texto` → va a `Datos texto`.
  - Si `attachment_content_type` empieza con `audio/` → rama `Audio` → va a `Descarga Audio`.
  - Cualquier otro caso (otro tipo de adjunto no contemplado) → fallback `none`, sin conexión → el mensaje se descarta silenciosamente.

- **Salidas**:
  - Mismo objeto de entrada, sin modificar, según la rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `Parsear mensaje`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Texto | `file_type` vacío | `Datos texto` |
    | Audio | `attachment_content_type` empieza con `audio/` | `Descarga Audio` |
    | Fallback (none) | ningún adjunto reconocido | (sin conectar — se descarta) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "El ? se usa para consultar si existe un escalón antes de seguir bajando por la indentación. Esto se usa porque cuando es texto, el escalón 'attachments' no existe."
  - Acepta los tipos MIME que empiezan con `audio/`; video, imágenes y PDFs no tienen rama propia todavía y caen en el fallback sin procesar.
  - La ejecución 20496 mostró el motivo del cambio: el adjunto llegó como `audio/ogg` y la igualdad exacta con `audio/opus` dejó `Switch1` sin ninguna rama (evidencia registrada en la Ronda 1 de `today's plan/reconexion-evolution-passkey.md`).

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n; movida a `nodos/1-Entrada/Recepción anterior/`.
  - 2026-11-15: Documentado el cambio publicado de la regla 2 (`Audio`): de igualdad con `audio/opus` a `startsWith` con `audio/`, por la ejecución 20496. Verificado contra el workflow real (updatedAt 2026-11-09T16:11:27.403Z, versión publicada igual al borrador); salidas sin cambios: output 0 → `Datos texto`, output 1 → `Descarga Audio`, ambas al input 0.
