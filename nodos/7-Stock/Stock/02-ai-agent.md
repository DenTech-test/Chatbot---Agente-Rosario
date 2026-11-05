# Nodo 02: AI Agent

- **ID en n8n**: `230adbee-aeb3-4be3-a138-b9ebdf0c328c`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: AI Agent (`@n8n/n8n-nodes-langchain.agent`, v3.1)
- **Nombre visible**: AI Agent
- **Grupo funcional**: Generación de la respuesta del asistente de Stock
- **Estado**: Productivo

- **Descripción**:
  Es el asistente de control de stock: recibe el mensaje del dentista y,
  según los 10 pipelines de su `systemMessage`, consulta o ajusta stock,
  cierra el día (marca atendidos/ausentes y descuenta insumos por receta),
  registra un recuento, agrega un insumo nuevo o responde que el pedido no
  está cubierto. Devuelve texto.

- **Rol en el sistema**:
  Existe como agente separado de "Asesor dentista" para no inflar el prompt
  de ese agente con pipelines de stock ni arriesgar que confunda agenda con
  stock (decisión 14 de `today's plan/control-de-stock.md`). El Asesor solo
  detecta la intención y deriva.

- **Credenciales**: N/A directamente (usa la del `OpenAI Chat Model`).

- **Entradas**:
  - Main (de `When Executed by Another Workflow`):
    `{ dentista_id, nombre, chatInput, conversationId, contextoTemporal }`.
  - `OpenAI Chat Model` (`ai_languageModel`), `Postgres Chat Memory`
    (`ai_memory`) y 8 tools (`ai_tool`).

- **Parámetros técnicos**:
  - `promptType`: `define`.
  - `text`: `={{ $json.chatInput }}`.
  - `options.systemMessage`: ver bloque "Configuración de IA".

- **Expresiones clave**:
  - `{{ $json.chatInput }}` → mensaje actual del dentista.
  - Dentro del `systemMessage` (bloque final "Contexto de esta
    conversación", puesto al final a propósito para no romper el prompt
    caching): `{{ $json.nombre }}`, `{{ $json.contextoTemporal }}` y
    `{{ $json.chatInput }}`. La línea temporal es literal:
    `Fecha y hora: {{ $json.contextoTemporal }}`.
  - `dentista_id` no entra al prompt: cada tool lo completa sola con
    `={{ $json.dentista_id }}` (ver notas 05-12).

- **Comportamiento**:
  Sin lógica condicional en n8n: toda la lógica vive en el prompt (10
  pipelines: 1 Consultar stock, 2 Ajustar stock, 3 Cierre de día, 4
  Recuento periódico, 5 Pedido no cubierto, 6 Mensaje no entendido, 7
  Cierre de conversación, 8 Agregar insumo, 9 Mensaje que no es de stock, 10 Confirmar compra) y
  en las tools. Puede devolver dos sentinels: `NO_RESPONDER` (pipeline 7)
  cuando el dentista solo agradece después de un cierre, y `DERIVAR_ASESOR`
  (pipeline 9) cuando el mensaje es de agenda y no de stock.
  - **Uso y pendientes del día (v13)**: el pipeline 3 consulta siempre los
    pendientes. Si devuelve `error: true`, informa el fallo y no sigue,
    tampoco al pipeline 2. Para un uso sin información de asistencia, busca
    los pendientes del día mencionado (si no nombra día, hoy según
    `contextoTemporal`, comparado con `fecha`) o el turno que nombra por
    paciente, tratamiento u hora. Si no hay ninguno, aunque haya pendientes
    de otros días, un uso general pasa al pipeline 2 desde el paso 2 como
    salida suelta (`delta` negativo, `nota: "uso del día"`), sin mostrar
    pendientes de otros días ni decir que no quedan turnos por marcar.
    Si nombra un turno concreto que no está pendiente, pregunta si el uso
    fue adicional a lo ya descontado por receta y ajusta solo si lo confirma.
    Si hay pendientes del día y no dijo cuál, pregunta en cuál de esos turnos
    lo usó o si fue aparte; si fue aparte, pasa al pipeline 2. Si nombró un
    turno pendiente, sigue el cierre con ese turno y su ajuste de consumo.
    Si informa asistencia y `cantidad: 0`, responde que no quedan turnos por
    marcar y no escribe nada.
  - **Ajuste claro (v12)**: consulta siempre el stock y resuelve el insumo
    con la regla 11. Pregunta antes de aplicar solo si el nombre es ambiguo,
    falta la cantidad o no se entiende, la salida dejaría stock negativo,
    o recibió un valor final con motivo (confirma el delta calculado).
    Revisa esas condiciones de nuevo tras cada respuesta. Si ninguna
    aplica, ajusta directamente y transmite el mensaje de la herramienta
    con "Si no era así, decime y lo corrijo." Una corrección posterior es
    un ajuste nuevo por la diferencia. Un valor final sin motivo sigue
    siendo recuento (pipeline 4).

- **Salidas**:
  - `output`: texto de respuesta (o `NO_RESPONDER` / `DERIVAR_ASESOR`). Es
    lo que devuelve el workflow "Stock" a `Call 'Stock'2` o `Call 'Stock'`
    en "Asesor dentista"; allí un `If` mira si es `DERIVAR_ASESOR` (notas
    24 y 29 de `nodos/3-Dentista/Asesor dentista/`).
  - No tiene nodo siguiente: es el último nodo.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow` (main),
    `OpenAI Chat Model` (ai_languageModel), `Postgres Chat Memory`
    (ai_memory), `Call 'Consultar stock'`, `Call 'Ajustar stock'`,
    `Call 'Consultar turnos pendientes de cierre'`,
    `Call 'Registrar cierre de día'`, `Call 'Registrar recuento'`,
    `Call 'Agregar insumo'`, `Call 'Consultar listas de compra'`,
    `Call 'Registrar compra'` (ai_tool, todas al índice 0).
  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**: N/A (sin `onError`, sin reintentos).

- **Notas / gotchas**:
  - **`NO_RESPONDER` no se filtra acá**: "Stock" devuelve el sentinel tal
    cual a "Asesor dentista" (`Call 'Stock'`), que a su vez lo devuelve a
    "Cerebro del agente". Ver `Filtrar cierre1` en la nota 10 de
    `nodos/2-Paciente/Cerebro del agente/` y "A confirmar con Dueño".
  - **Tipos de las tools**: 3 tools de cierre/recuento y la nueva Registrar compra reciben listas (`ausentes`, `ajustes`,
    `turno_ids`, `conteos`) como texto JSON y hacen `JSON.parse(... || '[]')`
    porque `$fromAI` con tipo `json` no acepta listas vacías (gotcha de la
    sección 5 del plan de documentación). Ver notas 08 y 09.
  - **Regla dura del prompt**: "Respuesta vacía de herramienta ≠ error";
    solo `error: true` o `resultado: "error"` son fallo técnico.
  - **`DERIVAR_ASESOR` es la red de seguridad del clasificador** (escalón 4
    de `today's plan/reduccion-tokens-openai.md`): desde el 29/09 los
    mensajes del dentista llegan acá directo cuando el `Clasificador` del
    Asesor dice "stock". Si se equivoca, este agente devuelve
    `DERIVAR_ASESOR` y el Asesor contesta. Probado el 01/10 (ejec. 10006).
    El sentinel queda guardado en la memoria compartida; el Postgres
    `Último mensaje del bot` del Asesor lo excluye al buscar el último
    mensaje real del bot.
  - **Memoria compartida por `conversationId`**: el `sessionKey` es el mismo
    `conversationId` que le pasa "Asesor dentista" (ver nota 04).

- **Historial de cambios**:
  - 2026-10-16 (tema 46 + nombre del asistente): prompt v16. Reconoce {{NOMBRE_ASISTENTE}} como su nombre cuando el dentista lo usa, para que pueda dirigirse al asistente como a una persona; no hace falta repetirlo ni firmar. Verificado el `systemMessage` con n8n-nativo: publicado = borrador; `updatedAt` `2026-10-16T20:23:46.156Z`.
  - 2026-10-03 (Ronda 1 de `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`): prompt v13,
    fecha y hora desde `contextoTemporal` y uso suelto cuando los pendientes
    son de otro día. Documentado contra `get_workflow_details` de
    `n8n-nativo`: versión publicada `f6d90694-de7a-4860-8e5b-b02c04d9ea6b`,
    igual al borrador; `updatedAt: 2026-10-03T21:16:53.065Z`.
  - 2026-10-03 (`Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`, sin rondas): prompt v12,
    uso sin pendientes como ajuste suelto y ajuste claro sin confirmación
    previa. Documentado contra `get_workflow_details` de `n8n-nativo`:
    versión publicada `11347405-0dd2-4b6d-85a3-f7d7645ff377`, igual al
    borrador; `updatedAt: 2026-10-03T20:10:47.633Z`.
  - 2026-09-15/16 (`today's plan/control-de-stock.md`, paso 16): agente
    creado (v1 del prompt, 2026-09-15) con Consultar/Ajustar stock.
  - 2026-09-20: v2, pipeline nuevo "Cierre de día" (paso 34).
  - 2026-09-21: v3, el dentista puede confirmar un turno suelto durante el
    día.
  - 2026-09-22: v4 (recuento periódico, paso 36) y v5 (fix del choque entre
    pipeline 2 y 4).
  - 2026-09-23: v6 (contestar la pregunta del turno terminado, paso 34c), v7
    (elegir insumo por lista, paso 34d) y v8 (agregar insumo + mínimo, paso
    47).
  - 2026-09-28: v9 (insumo no cargado sin lista) y v10 (avisar en el mínimo,
    no solo por debajo), según el encabezado de `prompt-stock.md`.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 4): v11,
    pipeline 9 "Mensaje que no es de stock" → `DERIVAR_ASESOR`.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-09-29T19:58:01.276Z);
    `systemMessage` en v11, comparado línea por línea (ver "Configuración de
    IA").

---

## Pipeline 10: Confirmar compra (v15)

Consulta listas pendientes antes de escribir. Sin pendientes y con compra concreta nueva pasa al pipeline 2; usa compras recientes para detectar duplicados. Si el mensaje solo dice listo o una excepción suelta pregunta si compró lo demás tal cual. Si compró todo y hay varias listas, toma todas; con una lista concreta solo esa. Las excepciones usan item_id de la consulta, en unidades de compra (0 si no consiguió). Mensaje claro: registra sin confirmación adicional. Si recibe excepcion_invalida vuelve a consultar y reintenta una sola vez; no_encontradas obliga a consultar otra vez y no afirmar que se cargó. Distingue ok, ya_cargada, sin_pendientes, sin_consultorio y error. No afirma que avisó al resto.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:00:01.479Z`. Productivo; versión publicada `fae7237f-4f72-407a-934e-6bff14a755cd`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

## Configuración de IA

- **Modelo**: `gpt-5.6-terra` (vía `OpenAI Chat Model`, ver
  `03-openai-chat-model.md`).
- **Temperature / parámetros de generación**: `options.reasoningEffort: "low"`
  y `options.promptCacheKey: "stock"` (en el `OpenAI Chat Model`); sin
  temperature.
- **System prompt**: puntero a `prompt de agentes/stock/prompt-stock.md`
  (no se copia acá por su extensión). Versión publicada actual: **v18**.
  - **Cambio v14 (2026-10-05, respuesta-rapida-dentista, Ronda 1)**: el pipeline 4 pregunta antes de registrar continuaciones de otro mensaje o cantidades menores que la mitad/mayores que el doble del stock actual (exceptúa stock 0 y estados); los demás insumos se registran normalmente. Verificado con `get_workflow_details` de `n8n-nativo`, publicado igual al borrador (`54156a99-8729-42d4-a8fa-773d2553dad6`); `updatedAt` de `n8n_list_workflows`: `2026-10-05T05:18:52.823Z`.
  - **Verificación v13 contra n8n (2026-10-03, Ronda 1)**: leído el
    `systemMessage` publicado con `get_workflow_details` de `n8n-nativo`.
    El pipeline 3, paso 2, filtra por día o turno nombrado, ofrece "¿o fue
    aparte de los turnos?" y deriva el uso general sin pendientes de ese día
    al pipeline 2. El ejemplo con pendientes del miércoles 30 y jueves 1,
    y uso del sábado 3, aplica un ajuste suelto sin mostrar los turnos viejos.
    El bloque final incluye `Fecha y hora: {{ $json.contextoTemporal }}`.
  - **Verificación v12 contra n8n (2026-10-03, antes de Ronda 1)**: leído el `systemMessage`
    publicado con `get_workflow_details` de `n8n-nativo`. Se verificaron
    las reglas v12 en la regla dura 3 y los pipelines 2 y 3, y los ejemplos
    actualizados de los pipelines 2, 4 y 9. La descripción de
    `Call 'Ajustar stock'` remite al paso 3 del pipeline 2 (nota 06).
    Además, en la etapa Validar el `systemMessage` del borrador (luego
    publicado sin cambios) se comparó **carácter por carácter** contra
    `prompt de agentes/_para-pegar/prompt-stock-systemMessage.txt` (el
    armado de la v12 desde `## Índice`): idénticos.
  - **Comparación con el archivo de referencia (2026-10-01)**: el archivo
    (v11) armado con `python scripts/armar-prompt.py` y el `systemMessage`
    real (leído por la API de n8n) se compararon **línea por línea desde
    `## Índice`**: 515 líneas cada uno, 0 diferencias. n8n tenía la **v11**.
  - Comparación anterior (2026-09-28, versión v10 según su
    encabezado; armado con
    `python scripts/armar-prompt.py "prompt de agentes/stock/prompt-stock.md"`
    para sustituir los marcadores por los valores reales antes de comparar;
    los espacios y saltos de línea se normalizaron):
    - las primeras ~13 líneas (el bloque `## Índice`, con los 8 pipelines) y
      las últimas ~10 (el bloque `## Contexto de esta conversación` con
      `{{ $json.nombre }}` y `{{ $json.chatInput }}`) coinciden
      **exactamente**, carácter a carácter;
    - el bloque `## Identidad y rol` coincide, incluido el corte de líneas;
    - la novedad de la v10 (pipeline 1, pasos 3 y 4: "menor o igual" en vez
      de "por debajo" del `stock_minimo`) está en el `systemMessage` real;
    - las novedades de la v9 y v8 (regla dura 11 con los tres ejemplos,
      pipeline 8 con `ok` / `ya_existe` / `sin_consultorio` o `error`, y el
      ofrecimiento de agregar en el pipeline 4, paso 4) también;
    - se contrastaron además 8 frases largas del cuerpo elegidas al azar
      (pipelines 3, 4, 7 y 8): las 8 coinciden. **No se comparó el prompt
      completo línea por línea**: no hay diferencias conocidas.
    - Conclusión de esa revisión: n8n tenía la **v10**, igual que el repo.
- **Cambio v15 (13/10)**: agrega pipeline 10 Confirmar compra y dos tools de listas/registro; el nombre de Dueño se resuelve al armar el prompt para n8n.
- **Tools adjuntas** (puerto `ai_tool`; ver la nota de cada una):
  - `Call 'Consultar stock'` → "Consultar stock" (`BcSkTYcF7NFZAuyK`):
    listado o búsqueda de insumos del consultorio.
  - `Call 'Ajustar stock'` → "Ajustar stock" (`EDgQdsBlFBtw5kWW`): movimiento
    de ajuste con signo sobre un insumo.
  - `Call 'Consultar turnos pendientes de cierre'` → "Consultar turnos
    pendientes de cierre" (`JJPA73cGR1wTesUs`): turnos terminados sin marcar.
  - `Call 'Registrar cierre de día'` → "Registrar cierre de día"
    (`fsXcGxrDrZO6IbQS`): marca atendidos/ausentes y descuenta por receta.
  - `Call 'Registrar recuento'` → "Registrar recuento" (`dMjF0o2XoLA8Ykgn`):
    fija `stock_actual` según un conteo físico.
  - `Call 'Agregar insumo'` → "Agregar insumo" (`8vA87uY3ucUcZoJ7`): alta de
    un insumo nuevo.
  - `Call 'Consultar listas de compra'` → Consultar listas de compra (`27GBsHNEeRAzJe98`): listas pendientes y compras recientes.
  - `Call 'Registrar compra'` → Registrar compra (`nYSR0XPXOvnZEz0b`): confirmación idempotente con excepciones.
- **Memoria / contexto**: `Postgres Chat Memory`, ventana de 15 mensajes,
  `sessionKey = {{ $json.conversationId }}` (ver `04-postgres-chat-memory.md`).

### Historia anterior conservada

- 2026-10-03 (Ronda 1 de `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`): prompt v13,
    fecha y hora desde `contextoTemporal` y uso suelto cuando los pendientes
    son de otro día. Documentado contra `get_workflow_details` de
    `n8n-nativo`: versión publicada `f6d90694-de7a-4860-8e5b-b02c04d9ea6b`,
    igual al borrador; `updatedAt: 2026-10-03T21:16:53.065Z`.
  - 2026-10-03 (`Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`, sin rondas): prompt v12,
    uso sin pendientes como ajuste suelto y ajuste claro sin confirmación
    previa. Documentado contra `get_workflow_details` de `n8n-nativo`:
    versión publicada `11347405-0dd2-4b6d-85a3-f7d7645ff377`, igual al
    borrador; `updatedAt: 2026-10-03T20:10:47.633Z`.
  - 2026-09-15/16 (`today's plan/control-de-stock.md`, paso 16): agente
    creado (v1 del prompt, 2026-09-15) con Consultar/Ajustar stock.
  - 2026-09-20: v2, pipeline nuevo "Cierre de día" (paso 34).
  - 2026-09-21: v3, el dentista puede confirmar un turno suelto durante el
    día.
  - 2026-09-22: v4 (recuento periódico, paso 36) y v5 (fix del choque entre
    pipeline 2 y 4).
  - 2026-09-23: v6 (contestar la pregunta del turno terminado, paso 34c), v7
    (elegir insumo por lista, paso 34d) y v8 (agregar insumo + mínimo, paso
    47).
  - 2026-09-28: v9 (insumo no cargado sin lista) y v10 (avisar en el mínimo,
    no solo por debajo), según el encabezado de `prompt-stock.md`.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 4): v11,
    pipeline 9 "Mensaje que no es de stock" → `DERIVAR_ASESOR`.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-09-29T19:58:01.276Z);
    `systemMessage` en v11, comparado línea por línea (ver "Configuración de
    IA").

## Tanda 4: Partes 2 y Ronda 1 (publicado)

- **Fuente**: `n8n-nativo.get_workflow_details`; `updatedAt: 2026-11-03T23:16:12.001Z`; publicado = borrador. Solo mantenimiento del AI Agent y las dos descripciones de tools afectadas; no es una auditoría del modelo o memoria.
- **System prompt**: `prompt de agentes/stock/prompt-stock.md`, v18; en n8n se carga desde `=## Índice`, sin la metadata del archivo.
- **Consulta (v17)**: informa `estado: "Comprar ya"` con esas palabras, además de los criterios existentes.
- **Recuento (v17)**: informa qué insumos no pudo registrar cuando `insumos_valor_invalido` no está vacío y pide el número; no confirma esos insumos como anotados.
- **Confirmación de estados (v18)**: para insumos que se cuentan (`unidad_consumo != 'uso'` y `consumo_diario_estimado` con valor), calcula el estado con `consumo_por_compra` × 1 / 0,5 / 0,2 / 0. Si deja menos de la mitad o más del doble del stock actual, muestra el número y pide confirmación. No aplica con stock actual 0. Los insumos por envase (`uso` o consumo diario nulo) mantienen el recuento por estado sin esa pregunta.
- Si no hay `consumo_por_compra`, no calcula y sigue al registro para que la herramienta informe el inválido. Una cantidad de cajas/paquetes sigue pidiéndose en unidad de consumo.
- Con confirmación registra el número aceptado como `valor`, no el estado. Si el dentista rechaza sin dar otro número, no registra ese insumo. Antes de registrar vuelve a consultar stock en ese mismo mensaje para recuperar los IDs actuales.
- **Historial**: 2026-11-03, documentados prompt v18 y descripciones de Consultar stock / Registrar recuento contra lo publicado; sin cambios de conexiones.
