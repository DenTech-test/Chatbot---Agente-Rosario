# Nodo 04: Crear cliente nuevo

- **ID en n8n**: `4ef5e454-0fbb-4f03-9cd5-e2f36b94bf42`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Crear cliente nuevo
- **Grupo funcional**: Resolución de identidad del cliente (rama lateral: cliente nuevo)
- **Estado**: Productivo

- **Descripción**:
  Crea el registro en `clientes` para un teléfono que todavía no existía,
  con rol por defecto `cliente`.

- **Rol en el sistema**:
  Rama lateral de `Cliente existe` (false) — resuelve, dentro del mismo
  flujo, el caso de un paciente que escribe por primera vez, sin necesitar
  un paso manual ni una herramienta aparte del `AI Agent`.

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: `{}` (sin fila previa) de `Cliente existe` (rama false); lee
  `telefono`/`nombre` de `Llamada de recepción`. Viene de: `Cliente existe`
  (rama false).

- **Parámetros técnicos**:
  - Operation: `executeQuery`.
  - Query:
    ```sql
    INSERT INTO clientes (numero, nombre, rol)
    VALUES ($1, $2, 'cliente')
    RETURNING id, nombre, nombre_completo, rol, idioma
    ```
  - Query Replacement: `={{ [ $('Llamada de recepción').item.json.telefono, $('Llamada de recepción').item.json.nombre ]}}`

- **Expresiones clave**:
  - `$('Llamada de recepción').item.json.telefono` / `.nombre` →
    referencia directa al trigger, no al ítem actual (que en esta rama
    llega vacío `{}`).

- **Comportamiento**: Inserta el cliente nuevo con `rol = 'cliente'` fijo
  (nunca `dentista` — los dentistas se dan de alta manualmente) y devuelve
  la fila creada con `idioma` de la base (el INSERT no lo fija). En la prueba del 4b el cliente nuevo devolvió `es-AR`.

- **Salidas**: `{ id, nombre, nombre_completo: null, rol: 'cliente', idioma }`. Va
  a: `Traer historial de conversacion`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Cliente existe` (rama false).
  - Nodo(s) siguiente(s): `Traer historial de conversacion`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `rol` queda fijo en `'cliente'` — nunca crea un dentista por esta vía.
  - `Preparar entrada` (nodo 06) intenta leer primero de este nodo
    (`$('Crear cliente nuevo').first().json`) dentro de un `try/catch`, y si
    falla (porque esta rama no corrió) cae a `Buscar cliente por telefono`
    — ver ese nodo.

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): RETURNING suma `idioma`; el alta conserva el default de la base. Publicado `5bedaa38-8674-45d1-9bf5-7c258da01516` = borrador; `updatedAt: 2026-11-10T11:24:34.753Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
