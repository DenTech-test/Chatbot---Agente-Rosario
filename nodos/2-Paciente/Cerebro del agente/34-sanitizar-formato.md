# Nodo 34: Sanitizar formato

- **ID en n8n**: `a8ebca89-f2ec-43b2-9c9a-a0c35f0f1911`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Sanitizar formato
- **Grupo funcional**: Envío de la respuesta por WhatsApp
- **Estado**: Productivo

- **Descripción**:
  Convierte el markdown que devuelve el LLM a un formato legible en
  WhatsApp: negrita `**texto**` → `*texto*`, viñetas `- ` → `• `, y saca
  los signos de apertura `¿`/`¡` solo en español (informal para WhatsApp). También relaja
  algunas tildes seguras solo en español; en portugués conserva signos y tildes.

- **Rol en el sistema**:
  Sin esta conversión, el paciente vería literalmente `**palabra**` en vez
  de negrita — WhatsApp usa un solo asterisco, no dos.

- **Credenciales**: N/A.

- **Entradas**: `{ output: string }` de `Filtrar cierre1` o `Filtrar
  cierre` (fan-in). Viene de: `Filtrar cierre1`, `Filtrar cierre`.

- **Parámetros técnicos**: código completo (corto):
  ```js
  // === NODO: Sanitizar Formato ===
  // Convierte el markdown que devuelve el LLM a formato WhatsApp.

  const texto = $input.first().json.output;

  function relajarTildesSeguras(str) {
    // Solo palabras donde sacar la tilde nunca cambia el significado
    // (a diferencia de más/mas, sí/si, tú/tu, él/el, cuándo/cuando,
    // que sí lo cambian y quedan a criterio del modelo, no se tocan acá).
    const mapa = { 'qué': 'que', 'cómo': 'como', 'acá': 'aca' };
    return str.replace(/\b(qué|cómo|acá)\b/gi, (match) => {
      const reemplazo = mapa[match.toLowerCase()];
      if (match === match.toUpperCase()) return reemplazo.toUpperCase();
      if (match[0] === match[0].toUpperCase()) {
        return reemplazo[0].toUpperCase() + reemplazo.slice(1);
      }
      return reemplazo;
    });
  }

  const idioma = $('Preparar entrada').first().json.idioma;
  const base = texto
    .replace(/\*\*(.+?)\*\*/g, '*$1*')   // **negrita** -> *negrita*
    .replace(/^- /gm, '• ');              // "- " al inicio de línea -> "• "
  // Las reglas de tildes y de ¿/¡ son del español: en portugués no se aplican.
  const sanitizado = idioma === 'pt-BR'
    ? base
    : relajarTildesSeguras(base.replace(/[¿¡]/g, ''));

  return [{ json: { output: sanitizado } }];
  ```

- **Expresiones clave**: N/A (Code node).

- **Comportamiento**: Lee `idioma` de `$('Preparar entrada').first().json.idioma`. Ambos idiomas convierten negrita y viñetas. Solo si no es `pt-BR` quita `¿`/`¡` y aplica `relajarTildesSeguras`, conservando el español previo. También formatea las respuestas del Asesor con el idioma del dentista.
  ⚠️ `relajarTildesSeguras` usa `\b`, que en JavaScript no toma "é"/"á" como letra: en la práctica solo relaja "cómo"; "qué" y "acá" quedan con tilde (`today's plan/hallazgos-documentacion.md`, tema 56).

- **Salidas**: `{ output: string }` (sanitizado). Va a: `Dividir
  respuestas`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Filtrar cierre1`, `Filtrar cierre`.
  - Nodo(s) siguiente(s): `Dividir respuestas`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Solo relaja tildes donde nunca cambia el significado (`qué`, `cómo`,
    `acá`) — deliberadamente **no** toca pares como `más`/`mas`, `sí`/`si`,
    `tú`/`tu`, `él`/`el`, `cuándo`/`cuando`, que sí cambian de significado
    y quedan a criterio del modelo.
  - Recibe el mismo `output` que también llega sin sanitizar a `Execute a
    SQL query` (nodo 33) — ver gotcha de esa nota.

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): Lee `idioma`; portugués aplica solo negrita y viñetas, sin quitar tildes ni signos. Publicado `5bedaa38-8674-45d1-9bf5-7c258da01516` = borrador; `updatedAt: 2026-11-10T11:24:34.753Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
