# Proceso — Switch de idioma ES ⇄ PT-BR

Bitácora de investigación de `idioma-portugues-switch.md`. **No se lee por
defecto**: solo cuando Dueño pregunta el porqué de una decisión puntual.

Mismo orden de títulos que el plan, para poder cruzarlos.

---

## Qué ya existía

- `Mapa de proyecto/planes/cambiar-idioma-a-portugues.md`: encontrado con un
  grep de `portugu|brasil|traduc|i18n|idioma` sobre todos los `.md` del
  proyecto. Dio 9 archivos con hits; 8 eran falsos positivos ("traduce" en
  sentido figurado, "hablan idiomas distintos" en el plan de stock). El único
  real tenía 78 coincidencias.
- No hay nada en `futuras mejoras/` (listado completo de la carpeta) ni en
  `today's plan/`.

## Correcciones a ese documento

| Fila | De dónde salió |
|---|---|
| 1 (clon vs. switch) | `estrategia-entornos-dev-prod.md` + `evaluacion-arquitectura-2026-09-06.md`: decisión reconfirmada 2026-09-05 pero **diferida**. `pickup/handoff/latest.md` (2026-09-16) sigue hablando de una sola instancia |
| 2 (4 prompts) | Lectura directa de los 4 archivos de `prompt de agentes/`. Conteos con `wc -l`: cerebro 1075 (changelog 1-468), asesor 910 (changelog 1-408), renegociación 217 (**100% changelog**), stock 236 (changelog 1-53) |
| 3 (~26 workflows) | `n8n_list_workflows` → 55 workflows, 26 activos. El inventario de `project status/inventario-flujos-2026-09-06.md` lista 20 y no incluye los de stock ni `Consultar turnos afectados por bloqueo` |
| 4 (`gpt-5.6-terra`) | `pickup/handoff/latest.md`, sesión 2026-09-16: Dueño cambió de `gpt-5.6-luna` a `gpt-5.6-terra` |
| 5 (`HORARIO_ATENCION`) | `futuras mejoras/horario-de-atencion-configurable.md`, actualización 2026-09-07 + columnas confirmadas en `information_schema` vía Supabase MCP |
| 6 (dos AI Agent) | `n8n_get_workflow` mode=structure sobre `5ap95dap1xBGUVTw` |
| 7 (`Verificar grounding`) | `n8n_get_workflow` mode=filtered. El regex se leyó textual. **Está desconectado**: en el grafo de conexiones, `AI Agent` va directo a `Filtrar cierre`; solo `AI Agent(reintento)` alimenta `Verificar grounding`, y nada alimenta a ese reintento desde el agente principal — es un ciclo huérfano |
| 8 (`Armar mensaje de fallback`) | Mismo `filtered`. Los 3 mensajes se leyeron textuales |
| 9 (Asesor hereda contexto) | `filtered` sobre `ATCmt3cnHKezcwZw`: el `executeWorkflowTrigger` declara `contextoTemporal` como input y `Edit Fields` lo remapea desde el trigger. No hay Code node de fecha en ese workflow |
| 10 (prompt faltante) | `Read` del archivo: termina en `---` (línea 217) sin cuerpo. Grep de `## ` devuelve solo esa línea |
| 11 (`Sanitizar formato`) | Export `flujos afectados/checkpoint-2026-09-06/`. El nodo es idéntico en Cerebro y Renegociación |
| 12 (`flows/` vacía) | Listado de la carpeta |

## Decisiones

**1. Capa de idioma.** Presentada a Dueño con `AskUserQuestion` junto a
"prompt completo duplicado" y "traducir sin vuelta atrás". Eligió la capa.
El fundamento técnico es la asimetría entre instrucción y ejemplo: un LLM
sigue una instrucción en español respondiendo en portugués sin degradarse,
pero **imita literalmente** los ejemplos de salida. Por eso la frontera no es
"prosa vs. estructura" sino "lo que el modelo lee vs. lo que el modelo copia".

**2. Constante en Code nodes.** Se evaluaron tres alternativas:
- **`$vars` de n8n**: descartada, es licencia Enterprise.
- **`$env`**: funciona, pero cambiar la variable en Easypanel obliga a
  reiniciar el contenedor de n8n entero y el valor no se ve desde el canvas.
- **Columna en Supabase**: la tabla `consultorios` ya existe (2 filas,
  confirmado vía MCP) y sería el lugar natural. Se difirió porque agrega una
  consulta en el camino crítico y cableado por ~26 workflows para un valor que
  hoy es único. `futuras mejoras/horario-de-atencion-configurable.md` muestra
  el precedente del proyecto: columnas en tabla existente, no tabla de config.

Dueño eligió la constante.

**3. Traducir tratamientos.** Dueño eligió esta opción por sobre "dejarlos en
español". Los 9 nombres se leyeron con `execute_sql` sobre `tratamientos`. Las
columnas `id` y `duracion_minutos` se confirmaron en `information_schema`; los
prompts referencian `tratamiento_id`, así que el UPDATE de `nombre` no rompe
ninguna query.

**4. Tres agentes.** Dueño eligió incluir al Asesor dentista. El 4º prompt
(stock) apareció durante la exploración: la carpeta `prompt de agentes/stock/`
está sin trackear en git y su workflow `Stock` (`p3z8kXAtFMURi26C`) ya está
activo.

**5. Español bit a bit igual.** Criterio propio, no consultado: la instancia
es única y atiende WhatsApp real. De ahí sale el escalón 4.

## Diseño

- Que el `systemMessage` **ya acepta expresiones** se confirmó leyendo el nodo
  `AI Agent` de `qaIjHARdOqVI2nIt`: el campo arranca con `=` y usa
  `{{ $json.nombre }}`, `{{ $json.contextoTemporal }}`, `{{ $json.content }}`.
- El bloque final "Contexto de esta conversación" lleva un comentario explícito
  sobre **prompt caching de OpenAI** ("todo lo de arriba queda fijo para que
  OpenAI lo cachee"). Las variables de idioma no lo rompen: su valor es
  constante dentro de un mismo idioma, así que el prefijo sigue siendo estable.
  El cache se invalida una sola vez, al girar la perilla.
- Cerebro usa `{{ $('Preparar entrada').item.json.campo }}` y el asesor
  `{{ $json.campo }}`. La diferencia es deliberada (bug documentado en el
  changelog del cerebro) — no unificarla.
- `America/Sao_Paulo` = UTC-3 sin horario de verano desde 2019, igual que
  Argentina. Por eso la prueba no corre ningún horario.

## Escalón 2 — auditoría

Se leyeron vía `n8n_get_workflow` los 6 workflows que no tienen export en el
repo. Modo `full` para los de 2-3 nodos, `structure` + `filtered` para
`Bloquear horario` (11) y `Sincronizar turno con Calendar` (17), para no traer
los SQL largos al contexto.

El offset `-03:00` hardcodeado apareció ahí: no estaba en el documento viejo ni
en ninguna nota de nodo. Es inocuo para São Paulo y bloqueante para Manaus.

## Lo que no se pudo verificar

- El `systemMessage` completo del Cerebro (887 líneas) **no se leyó desde
  n8n** — se trabajó sobre la copia `prompt-cerebro.md`, que git marca como
  modificada sin commitear. Antes del escalón 4 conviene confirmar que la
  copia y n8n coinciden.
- Los workflows de stock (`Stock`, `Consultar stock`, `Ajustar stock`) no se
  auditaron: quedan fuera del escalón. **→ Actualizado 2026-09-23: entra
  Stock (decisión 6). Se audita en el escalón 2b.**

## Decisiones 6 a 10 (2026-09-23)

Sesión de planificación, sin cambios en n8n ni en Supabase (solo lecturas).

- **Qué cambió desde el 20/09**: `n8n_list_workflows` (activos) muestra 34.
  Los nuevos son los de stock: `Stock`, `Consultar stock`, `Ajustar stock`,
  `Registrar recuento`, `Registrar cierre de día`, `Consultar turnos
  pendientes de cierre`, `Sincronizar pantalla de stock` y `Generar lista de
  compras`. Por fecha de `updatedAt`: el **Cerebro** no se toca desde el
  10/09, **Renegociación** desde el 17/09 y **Recepción anterior** desde el
  17/08, así que la auditoría del escalón 2 sigue valiendo para ellos. El
  **Asesor** cambió el 23/09, así que va de nuevo al 2b.
- **Decisión 6**: la eligió Dueño por `AskUserQuestion` entre "solo la
  conversación", "stock completo" y "stock afuera". Los crons (`Enviar cierre
  de día` `1nqFcnLYryrgBMPw`, `Enviar recuento`, `Barrido de turnos sin
  confirmar`, `Generar listas de compra`) **no aparecen** en la lista de
  activos del 23/09: están apagados. La estructura de `Stock` salió de
  `n8n_get_workflow` modo `structure`: trigger + `AI Agent` + 5 tools, sin
  ningún Code node, así que hay que agregar uno. El prompt v8
  (`prompt de agentes/stock/prompt-stock.md`) tiene el tono en "## Tono" y
  los ejemplos que el modelo copia en la regla dura 11 y en los pipelines 4,
  7 y 8.
- **Decisión 7**: Dueño eligió "{{NOMBRE_CLINICA}}, pero en portugués" entre la clínica
  ficticia brasileña, {{NOMBRE_CLINICA}} en portugués y que lo defina el socio.
- **Decisión 8**: técnica, sin trade-off. El prompt de Stock v8 documenta que
  el trigger de Stock recibe `dentista_id`, `nombre`, `chatInput` y
  `conversationId`, y que el Asesor hereda `contextoTemporal` del Cerebro
  (escalón 2). El Asesor y Stock siempre se ejecutan desde el Cerebro, así
  que el idioma puede bajar como input.
- **Decisión 9**: técnica. El prompt de Stock ya le pide al modelo
  "relayar" el `mensaje` de las herramientas, y con 10+ workflows que arman
  textos en español, traducir en origen multiplica lo que hay que revertir.
  `unidad_consumo` queda afuera porque el recuento la usa en su lógica
  (`uso`, `envase`: ver decisión 26 de `control-de-stock.md`).
- **Decisión 10**: Dueño respondió en texto: los dos prueban los dos roles;
  él revisa lo técnico y el socio el portugués. Esquema de `clientes` leído
  vía `information_schema.columns`: el rol está atado a `numero` (no hay
  columna `telefono`). Hay 4 dentistas (ids 9-12). Dentista A (9) y Dentista B
  (10) son del consultorio 1, que es el que tiene los 10 insumos. Se eligió
  Dentista A por ser el primero de los dos. Si Dueño prefiere Dentista B (o
  prestar otro), el procedimiento es el mismo.
- **Insumos**: `select id, nombre, unidad_consumo, consultorio_id from
  insumos`. Hay 10 filas, todas del consultorio 1. La SQL de vuelta usa esos
  nombres literales.
- **Aparte**: `list_tables` de Supabase avisó que `n8n_chat_histories` tiene
  RLS desactivado. Se le informó a Dueño y no se tocó.

## 2026-11-07 — Replanteo: idioma por número (decisiones 11-13)

- **Origen**: Dueño propuso, en vez del switch global, que solo el socio vaya
  "por otro lado". Se evaluaron dos formas: (a) copias de los flujos en
  portugués al lado de los originales, (b) mismo flujo con bloques por idioma
  elegidos según el número. Se eligió (b) con OK de Dueño.
- **Qué se leyó para decidir**: este plan, `AGENTS.md` (Ciclo de trabajo, Mapa,
  Pickup/Handoff), `pickup/handoff/latest.md` (la regla de no editar los prompts
  del Cerebro y del Asesor hasta la prueba general → decisión 13), el doc de
  agosto (preguntas al socio, voseo → você) y el encabezado de
  `prompt-renegociacion-turno.md` (ya tiene el cuerpo v13 → escalón 1 en los
  hechos). No se abrió n8n ni Supabase: eso es el 2b.
- **Por qué (b)**: el Cerebro (~600 líneas, dos nodos) se sigue cambiando; las
  copias se desfasan. Los bloques pt-BR se reusan en la instalación de Brasil.
- **Consecuencias**: salen las SQL de `tratamientos` e `insumos` (tablas
  compartidas con la clínica argentina) y el procedimiento de ida y vuelta.
  Whisper no se fija en `'pt'` para todos.
