# Nodo 10: Sanitizar formato

- **ID en n8n**: `9857062d-fa31-4cfe-8964-989f0b5d3b37`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Sanitizar formato
- **Grupo funcional**: Cola de salida propia (Fase 3, decisión 5 del plan)
- **Estado**: Productivo.

- **Descripción**:
  Convierte el markdown que puede devolver el modelo a formato WhatsApp (negrita, viñetas, signos de apertura) y relaja tildes seguras — con selección de reglas según el idioma.

- **Rol en el sistema**:
  Este workflow tiene su propia cola de salida completa (decisión 5 del plan) porque, cuando arranca la charla llamado desde "Detectar turnos afectados", no existe ningún "Cerebro del agente" en el medio que pueda hacerse cargo del envío.

- **Credenciales**: N/A.

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `0195bc19-c911-410e-8015-e374f25137d4`; `updatedAt: 2026-11-09T17:43:35.066Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

```json
{}
```

**`jsCode` literal:**

```javascript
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

const idioma = $('Contexto temporal').first().json.idioma;
const base = texto
  .replace(/\*\*(.+?)\*\*/g, '*$1*')   // **negrita** -> *negrita*
  .replace(/^- /gm, '• ');              // "- " al inicio de línea -> "• "
// Las reglas de tildes y de ¿/¡ son del español: en portugués no se aplican.
const sanitizado = idioma === 'pt-BR'
  ? base
  : relajarTildesSeguras(base.replace(/[¿¡]/g, ''));

return [{ json: { output: sanitizado } }];
```

- **Expresiones clave**:

N/A.

- **Comportamiento**: Determinístico sobre `$input.first().json.output`.

Siempre convierte negrita y viñetas. Solo en español elimina signos de apertura y relaja tildes. En pt-BR conserva signos y tildes; lee el idioma de Contexto temporal.

- **Salidas**: `{ output: string }` (texto sanitizado) → `Dividir respuestas`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Filtrar cierre` (nota 09; antes `AI Agent` directo).
  - Nodo(s) siguiente(s): `Dividir respuestas`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-08-11: nodo creado (paso 4 del plan), clon del código de "Cerebro del agente".
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 16 a 10, predecesor corregido a `Filtrar cierre` (nota 09).
