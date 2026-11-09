# Índice del flujo: Stock

## Visión global

Es el asistente de control de stock de insumos por WhatsApp para el
dentista. Lo invoca "Asesor dentista": desde el escalón 4 de
`today's plan/reduccion-tokens-openai.md` (2026-09-29), directo cuando su
`Clasificador` dice "stock" (`Call 'Stock'2`), y como respaldo cuando el
`AI Agent` del Asesor contesta `DERIVAR_STOCK` (`Call 'Stock'`). Llega acá
cuando el dentista pregunta por insumos, corrige el stock, cuenta lo que tiene, agrega
un insumo nuevo o contesta el cierre de día / la pregunta por un turno
terminado, consulta listas pendientes o confirma una compra. Es un `AI Agent` con memoria y 8 tools; devuelve texto (o los
sentinels `NO_RESPONDER` y `DERIVAR_ASESOR`, este último si el mensaje no
era de stock) a "Asesor dentista", que lo devuelve a "Cerebro del
agente". Es un agente aparte para no inflar el prompt del Asesor (decisión 14
de `today's plan/control-de-stock.md`).

## Nodos principales

**Entrada**
- `01-when-executed-by-another-workflow.md` → recibe `dentista_id`, `nombre`,
  `chatInput`, `conversationId`, `contextoTemporal`.

- [13-preparar-idioma.md](<../../nodos/7-Stock/Stock/13-preparar-idioma.md>) → Preparar idioma: prepara el idioma sin perder los campos del pedido.

**Agente**
- `02-ai-agent.md` → genera la respuesta con 10 pipelines (prompt v16).
- `03-openai-chat-model.md` → modelo `gpt-5.6-terra`, `reasoningEffort: low`,
  `promptCacheKey: stock`.
- `04-postgres-chat-memory.md` → memoria de 15 mensajes por `conversationId`.

**Tools (8, todas `ai_tool` del `AI Agent`)**
- `05-call-consultar-stock.md` → listado o búsqueda de insumos.
- `06-call-ajustar-stock.md` → ajuste con signo de un insumo.
- `07-call-consultar-turnos-pendientes-de-cierre.md` → turnos terminados sin
  marcar.
- `08-call-registrar-cierre-de-dia.md` → atendidos/ausentes y descuento por
  receta.
- `09-call-registrar-recuento.md` → recuento físico.
- `10-call-agregar-insumo.md` → alta de un insumo nuevo.
- `11-call-consultar-listas-de-compra.md` → listas pendientes y compras recientes.
- `12-call-registrar-compra.md` → confirma listas y excepciones sin duplicar stock.


## Conexiones y lógica

### Entrada

- **`When Executed by Another Workflow` → `Preparar idioma`** (`main`, output 0 → input 0).
  - **Razón**: elegir el idioma antes de generar o enviar la respuesta.
  - **Lógica**: el trigger entrega también `idioma`; Preparar idioma normaliza a `pt-BR` o `es-AR` y agrega el diccionario `L`.

### Preparar idioma

- **`Preparar idioma` → `AI Agent`** (`main`, output 0 → input 0).
  - **Razón**: entregar el texto y los campos necesarios al siguiente nodo.
  - **Lógica**: conserva los demás campos; el agente interpola `L.identidad`, `L.tono` y `L.capa` en el prompt; memoria y tools conservan los mismos campos y conexiones.

### Recursos del agente

- **`OpenAI Chat Model` → `AI Agent`** (ai_languageModel, índice 0)
  - **Razón**: el modelo que decide el pipeline y las tools.
  - **Lógica**: `gpt-5.6-terra` con `reasoningEffort: low`.

- **`Postgres Chat Memory` → `AI Agent`** (ai_memory, índice 0)
  - **Razón**: los pipelines de varios turnos (confirmar antes de ajustar o
    agregar) y el pipeline 7 (cierre de conversación) necesitan ver el
    mensaje anterior.
  - **Lógica**: `sessionKey = {{ $json.conversationId }}`, ventana 15.

### Tools

Cada una es una conexión `ai_tool` (índice 0) al `AI Agent`; ninguna tiene
nodo siguiente. El prompt decide cuándo llamarlas.

- **`Call 'Consultar stock'` → `AI Agent`**
  - **Razón**: única fuente de `insumo_id` y cantidades (regla dura).
  - **Lógica**: `insumo_nombre` opcional; sin coincidencia devuelve el
    listado completo con `coincide_nombre: false`.
  - Sub-workflow: `nodos/7-Stock/Consultar stock/workflow.md`.

- **`Call 'Ajustar stock'` → `AI Agent`**
  - **Razón**: pipeline 2 (cambio con motivo).
  - **Lógica**: `insumo_id` + `delta` con signo. Aplica directamente si el
    ajuste es claro; pregunta ante nombre ambiguo, cantidad faltante o
    confusa, stock negativo o valor final con motivo (pipeline 2, paso 3).
    Sub-workflow: `index/7-Stock/Ajustar stock.md`.

- **`Call 'Consultar turnos pendientes de cierre'` → `AI Agent`**
  - **Razón**: primer paso del pipeline 3 (cierre de día).
  - **Lógica**: trae pendientes y las banderas `esperando_cierre` y
    `turnos_preguntados`. Sub-workflow:
    `nodos/7-Stock/Consultar turnos pendientes de cierre/workflow.md`.

- **`Call 'Registrar cierre de día'` → `AI Agent`**
  - **Razón**: paso 6 del pipeline 3.
  - **Lógica**: `ausentes`, `ajustes` y `turno_ids` como texto JSON;
    `confirmado` fijo en `true`. Sub-workflow:
    `nodos/7-Stock/Registrar cierre de día/workflow.md`.

- **`Call 'Registrar recuento'` → `AI Agent`**
  - **Razón**: pipeline 4 (recuento sin motivo, sin confirmación previa).
  - **Lógica**: `conteos` como texto JSON. Sub-workflow:
    `nodos/7-Stock/Registrar recuento/workflow.md`.

- **`Call 'Agregar insumo'` → `AI Agent`**
  - **Razón**: pipeline 8 (alta de insumo nuevo).
  - **Lógica**: `nombre`, `unidad`, `stock_inicial`, `stock_minimo`.
    Sub-workflow: `nodos/7-Stock/Agregar insumo/workflow.md`.

- **`Call 'Consultar listas de compra'` → `AI Agent`** (ai_tool, output 0, entrada 0)
  - **Razón**: pipeline 10, obtener lista_id e item_id del consultorio.
  - **Lógica**: dentista_id automático; cantidad 0 no es fallo.
- **`Call 'Registrar compra'` → `AI Agent`** (ai_tool, output 0, entrada 0)
  - **Razón**: pipeline 10, cerrar la compra una sola vez.
  - **Lógica**: lista_ids y excepciones JSON; distingue compradas, ya cargadas, no encontradas y excepciones inválidas.

## Estado actual del flujo

- **Implementados**: 13 nodos publicados; 12 conexiones contrastadas una por una. Publicado = borrador; `updatedAt: 2026-11-09T17:43:44.292Z`.
- **En desarrollo**: N/A; listas y críticos documentados en sus workflows.
- **Pendientes**: los "A confirmar con Dueño" de "Stock" del node-list
  (`NO_RESPONDER` sin filtro, rama `no_encontrado` de "Ajustar stock",
  filtro por consultorio en "Registrar recuento", `consultorio_id` fijo en
  1, tipos de "Consultar stock").

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Consultar stock'` | Consultar stock (`BcSkTYcF7NFZAuyK`) | Leer insumos del consultorio |
| `Call 'Ajustar stock'` | Ajustar stock (`EDgQdsBlFBtw5kWW`) | Ajuste manual con signo |
| `Call 'Consultar turnos pendientes de cierre'` | Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`) | Turnos terminados sin marcar |
| `Call 'Registrar cierre de día'` | Registrar cierre de día (`fsXcGxrDrZO6IbQS`) | Cerrar turnos y descontar por receta |
| `Call 'Registrar recuento'` | Registrar recuento (`dMjF0o2XoLA8Ykgn`) | Fijar stock por conteo físico |
| `Call 'Agregar insumo'` | Agregar insumo (`8vA87uY3ucUcZoJ7`) | Alta de insumo nuevo |
| `Call 'Consultar listas de compra'` | Consultar listas de compra (`27GBsHNEeRAzJe98`) | Consultar listas por consultorio |
| `Call 'Registrar compra'` | Registrar compra (`nYSR0XPXOvnZEz0b`) | Confirmar listas y excepciones sin duplicar stock |

## Historial de cambios

- 2026-09-15/16 (`today's plan/control-de-stock.md`, paso 16): workflow
  creado con Consultar/Ajustar stock.
- 2026-09-20/23: se suman cierre de día, recuento y pregunta por turno
  terminado (prompts v2 a v6).
- 2026-09-23 (paso 34d, paso 47): elegir insumo por lista (v7), agregar
  insumo con mínimo (v8).
- 2026-09-28: prompt v9 y v10.
- 2026-09-28 (L10a): índice nuevo, escrito contra n8n (updatedAt
  2026-09-28T21:57:36.800Z).
- 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalones 0, 1 y 4): credencial `OpenAI Agente rosario`, `promptCacheKey: stock`, prompt v11 (pipeline 9, `DERIVAR_ASESOR`).
- 2026-10-01: revisado contra n8n (updatedAt 2026-09-29T19:58:01.276Z): mismos 10 nodos y conexiones; notas 02 y 03 actualizadas.

- 2026-10-03 (Ronda 1 de `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`): contrato de
  entrada con `contextoTemporal` y prompt v13; leído en la versión publicada
  con `n8n-nativo`. Mismos 10 nodos y 9 conexiones (1 main + 8 IA),
  verificados origen por origen; `updatedAt: 2026-10-03T21:16:53.065Z`.

- 2026-10-15: mantenimiento de stock-lista-y-criticos: prompt v15, 2 tools nuevas y 2 conexiones ai_tool verificadas contra n8n-nativo.
- 2026-11-09: idioma portugués (4a/4a-2): `When Executed by Another Workflow` salida 0 → `Preparar idioma` entrada 0; `Preparar idioma` salida 0 → `AI Agent` entrada 0. Llamadas a otros workflows sin cambios.
