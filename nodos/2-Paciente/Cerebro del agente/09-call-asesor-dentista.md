# Nodo 09: Call 'Asesor dentista'

- **ID en n8n**: `6fe41e2b-d33d-4ab6-97f4-e0fcf74a1556`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3) — **no** un `toolWorkflow`, es una ejecución directa, no una tool del `AI Agent`.
- **Nombre visible**: Call 'Asesor dentista'
- **Grupo funcional**: Enrutamiento cliente/dentista
- **Estado**: Productivo, verificado contra n8n el 2026-08-10.

- **Descripción**:
  Llama directo al workflow "Asesor dentista", como alternativa completa a
  entrar al `AI Agent` de pacientes, cuando `If: ¿es dentista?` resolvió que
  quien escribe es un dentista.

- **Rol en el sistema**:
  Es el puente real entre "Cerebro del agente" (que resuelve identidad,
  guarda mensajes, y al final formatea/envía la respuesta) y "Asesor
  dentista" (que genera la respuesta en sí). Existe como ejecución directa
  (no tool) porque no es una acción más que decide un `AI Agent` — es la
  bifurcación completa de qué agente responde.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: ítem con todos los campos que arma `Preparar entrada`. Viene de: `If: ¿es dentista?` (rama true).

- **Parámetros técnicos**:
  - Source: Database → workflow "Asesor dentista" (`ATCmt3cnHKezcwZw`).
  - Workflow Inputs (mapeados individualmente, `mappingMode: defineBelow`):
    - `dentista_id`: `={{ $('Preparar entrada').item.json.clienteId.toNumber() }}`
    - `nombre`: `={{ $('Preparar entrada').item.json.nombre }}`
    - `chatInput`: `={{ $('Preparar entrada').item.json.chatInput }}`
    - `conversationId`: `={{ $('Preparar entrada').item.json.conversationId.toString() }}`
    - `contextoTemporal`: `={{ $('Preparar entrada').item.json.contextoTemporal }}`
    - `idioma`: `={{ $('Preparar entrada').item.json.idioma }}` (schema string, `required: false`).
    - `rol`: `={{ $('Preparar entrada').item.json.rol }}` — sin uso todavía
      en Fase 1 (el `systemMessage` del `AI Agent` de "Asesor dentista" no
      lo lee), se pasa para que la Fase 2 (rol admin) no necesite tocar el
      trigger ni el enrutamiento si algún día se retoma.

- **Expresiones clave**:
  - `{{ $('Preparar entrada').item.json.clienteId.toNumber() }}` → el
    `cliente_id` interno de `clientes` (compartido entre pacientes y
    dentistas en la misma tabla) se reusa como `dentista_id` — es la misma
    fila, solo cambia cómo se llama el campo del lado dentista.
  - `.toString()` en `conversationId` → asegura que llegue como string al
    `sessionKey` de `Postgres Chat Memory` de "Asesor dentista", que espera
    string.

- **Comportamiento**: Ejecuta "Asesor dentista" con los 7 inputs mapeados y
  espera su respuesta `{ output: <texto> }`.

- **Salidas**:
  - `{ output: string }` — mismo shape que produce el `AI Agent` de
    pacientes, para que el resto del pipeline (`Sanitizar formato`,
    `Execute a SQL query`) no necesite ningún cambio.
  - Va a: `Filtrar cierre1` (ver nota abajo — ya no es un fan-out directo a
    `Sanitizar formato`/`Execute a SQL query`).

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿es dentista?` (rama true).
  - Nodo(s) siguiente(s): `Filtrar cierre1`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug encontrado y corregido durante la verificación del 2026-08-10**:
    en la primera pasada, este nodo había quedado sin conexión de salida —
    ejecutaba "Asesor dentista" pero el resultado no llegaba a ningún lado
    (ni se enviaba por WhatsApp ni se guardaba). Dueño lo corrigió
    conectándolo a `Sanitizar formato` y `Execute a SQL query`.
  - **Actualización 2026-09-24**: hoy la salida pasa primero por
    `Filtrar cierre1` (nodo 10, duplicado homónimo de `Filtrar cierre` con
    la misma condición `output != 'NO_RESPONDER'`), y recién desde ahí sigue
    a `Sanitizar formato`/`Execute a SQL query`. No hay registro en los
    planes del repo de cuándo se agregó ese nodo intermedio — no se inventa
    la fecha, ver "A confirmar con Dueño".
  - Este nodo **no pasa** por `Filtrar cierre` (el nodo 32, el mismo `Filter`
    que corta la respuesta cuando el `AI Agent` de pacientes devuelve
    `NO_RESPONDER`) — pasa por su propio duplicado `Filtrar cierre1`, con la
    misma lógica pero instanciado aparte para la rama dentista.

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): Suma input `idioma` y su schema string sin cambiar el destino ni el resto del mapeo. Publicado `5bedaa38-8674-45d1-9bf5-7c258da01516` = borrador; `updatedAt: 2026-11-10T11:24:34.753Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-10T02:21:58.090Z);
    corregida la conexión de salida (pasa por `Filtrar cierre1`, nodo nuevo
    no documentado antes) y renumerada de 37 a 09 según el orden real del
    flujo.
  - 2026-08-10: nodo creado; conexión de salida faltante corregida el mismo
    día tras detectarla en la verificación contra n8n.
  - 2026-08-11: **bug real encontrado y corregido durante la prueba end-to-end
    del paso 10** (primera vez que este nodo se ejecutó de punta a punta por
    el pipeline real de WhatsApp, no suelto): `dentista_id` llegaba como
    string (`clienteId` viene de una columna `bigint` de Supabase, que el
    driver de Postgres siempre devuelve como texto) contra un campo del
    schema tipado `Number`, con `attemptToConvertTypes: false` — el nodo
    `n8n-nodes-base.executeWorkflow` valida estrictamente contra el schema
    (a diferencia de `@n8n/n8n-nodes-langchain.toolWorkflow`, que usan las
    tools de pacientes como `Call 'Agendar turno'` y es más tolerante),
    tirando `ExpressionError: Invalid input for 'dentista_id'` (ejecución
    n8n `2922`). Fix: `.toNumber()` en `dentista_id`. Acto seguido apareció
    un segundo mismatch en sentido inverso: `conversationId` llega como
    número desde `Preparar entrada` contra un campo tipado `String` — fix:
    `.toString()`. Se evaluó activar `attemptToConvertTypes: true` como
    alternativa, mismo efecto, pero se descartó a favor de los casteos
    explícitos por trazabilidad (queda visible en el propio campo qué
    conversión se hace y por qué, en vez de una conversión automática y
    silenciosa para cualquier campo futuro). Diagnóstico completo con
    ejecuciones de n8n en `asesor-dentista-proceso.md`, sección "2026-08-11
    (paso 10, prueba con número real)".
