# Nodo 26: Preparar Asesor

- **ID en n8n**: `3255e842-0f6e-4e16-b8ea-314fbad6afd4`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Preparar Asesor
- **Grupo funcional**: Entrada al `AI Agent` del Asesor (escalón 4)
- **Estado**: Productivo; probado el 2026-10-01 (prueba 12, ejec. 10006: marcó `vino_de_stock: true`).

- **Descripción**:
  Rearma el ítem de 10 campos de `Edit Fields` y le suma `vino_de_stock`,
  que dice si el mensaje ya pasó por Stock antes de llegar al Asesor.

- **Rol en el sistema**:
  El `AI Agent` lee todo de `$json` (el `systemMessage` usa
  `{{ $json.nombre }}`, `{{ $json.cierre_pendiente }}`, etc.). Desde el
  escalón 4, el ítem que le llega ya no es el de `Edit Fields` sino la
  salida del `Clasificador` o de Stock, así que hay que rearmarlo.
  `vino_de_stock` lo usa `If: ¿Ya pasó por stock?` para que el mensaje no
  vuelva a Stock.

- **Credenciales**: N/A.

- **Entradas**: llega por dos caminos:
  - rama `false` de `If: ¿Es stock?` → `{ text }` del `Clasificador`;
  - rama `true` de `If: ¿Stock lo devuelve?` → `{ output: "DERIVAR_ASESOR" }`.

- **Parámetros técnicos**:
  - Modo: Run Once for All Items (por defecto).
  - Código:
    ```js
    const base = $('Edit Fields').first().json;
    const vinoDeStock = ($input.first().json.output || '').trim() === 'DERIVAR_ASESOR';
    return [{ json: { ...base, vino_de_stock: vinoDeStock }, pairedItem: 0 }];
    ```

- **Expresiones clave**:
  - `$('Edit Fields').first().json` → los 10 campos originales.
  - `($input.first().json.output || '').trim() === 'DERIVAR_ASESOR'` → si
    viene del clasificador no hay `output` (es `text`), así que da `false`;
    si viene de Stock con `DERIVAR_ASESOR`, da `true`.

- **Comportamiento**: devuelve un solo ítem con 11 campos.

- **Salidas**:
  - `{ dentista_id, nombre, chatInput, conversationId, contextoTemporal, rol, dias_atencion, hora_atencion_inicio, hora_atencion_fin, cierre_pendiente, vino_de_stock }`.
  - Va a: `AI Agent`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Es stock?` (rama `false`),
    `If: ¿Stock lo devuelve?` (rama `true`).
  - Nodo(s) siguiente(s): `AI Agent` (main, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `pairedItem: 0` deja enganchado el ítem con el anterior, para que
    `$('Preparar Asesor').item` funcione más adelante, en
    `If: ¿Ya pasó por stock?`.

- **Historial de cambios**:
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
