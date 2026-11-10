# Nodo 30: Mensaje fijo1

- **ID en n8n**: `7fe278ab-e6df-4d34-848c-f49e27608f30`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Edit Fields / Set (`n8n-nodes-base.set`, v3.5)
- **Nombre visible**: Mensaje fijo1
- **Grupo funcional**: Salida cuando ningún agente toma el mensaje (escalón 4)
- **Estado**: Productivo desde el 2026-09-29; se usó en las pruebas del 01/10 (ejec. 9918 y 9960, con el Asesor v23).

- **Descripción**:
  Igual que `Mensaje fijo` (nota 28), pero en el camino Asesor → Stock:
  devuelve un texto fijo pidiéndole al dentista que reformule.

- **Rol en el sistema**:
  Cierra el camino Asesor → Stock → (Asesor otra vez) sin una cuarta
  llamada.

- **Credenciales**: N/A.

- **Entradas**: rama `true` de `If: ¿Stock lo devuelve?1`.

- **Parámetros técnicos**:
  - 1 assignment: `output` (string) = `={{ $('Edit Fields').first().json.idioma === 'pt-BR' ? 'Não entendi bem. Você pode dizer de outra forma?' : 'No te entendí bien, ¿me lo decís de otra forma?' }}`
  - `options`: `{}` (no conserva los otros campos del ítem).

- **Expresiones clave**: `$('Edit Fields').first().json.idioma === 'pt-BR'` selecciona el texto portugués; el resto conserva el español.

- **Comportamiento**: reemplaza el ítem por `{ output }`.

- **Salidas**: `{ output: "Não entendi bem. Você pode dizer de outra forma?" }` para `pt-BR`; `{ output: "No te entendí bien, ¿me lo decís de otra forma?" }` para el resto.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Stock lo devuelve?1` (rama `true`).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Mismo assignment `id` que `Mensaje fijo` (`9e577dd5-…`): Dueño copió el
    nodo. No causa problemas, cada nodo es independiente.

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): El mensaje para reformular se selecciona según `Edit Fields.idioma`, con español por defecto. Publicado `bdb52fa4-763f-44f4-8369-1ea7d5b4ee86` = borrador; `updatedAt: 2026-11-10T11:24:11.450Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
