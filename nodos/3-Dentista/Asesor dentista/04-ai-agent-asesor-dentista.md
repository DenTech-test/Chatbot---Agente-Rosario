# Nodo 04: AI Agent (Asesor dentista)

- **ID en n8n**: `dd0b62c2-a241-4f9c-a436-923b89d42e1c`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: AI Agent (`@n8n/n8n-nodes-langchain.agent`, v3.1)
- **Nombre visible**: AI Agent
- **Grupo funcional**: Generación de la respuesta del agente dentista
- **Estado**: Productivo

- **Descripción**:
  Es el "cerebro" del lado dentista: recibe el mensaje del dentista, su
  nombre, la fecha/hora actual, sus días/horario de atención y si tiene
  turnos terminados sin marcar, y genera la respuesta de texto —
  consultar agenda/bloqueos, bloquear horario, cancelar/reagendar/agendar
  turnos de sus pacientes, o derivar a Stock.

- **Rol en el sistema**:
  Es el único nodo que decide qué le contesta el bot al dentista. Existe
  como agente separado (no una rama dentro del agente de pacientes) porque
  las acciones que expone son privilegiadas — autorizadas por `dentista_id`,
  nunca por `cliente_id` — y mezclarlas en el mismo prompt que el de
  pacientes aumentaba el riesgo de que esa distinción se perdiera (decisión
  1 de `asesor-dentista.md`).

- **Credenciales**: N/A directamente (usa la credencial del `OpenAI Chat Model` conectado).

- **Entradas**:
  - `{ dentista_id, nombre, chatInput, conversationId, contextoTemporal, rol, horario_atencion, cierre_pendiente, lista_pendiente, idioma, vino_de_stock, L }`
    (main, de `Preparar Asesor`, que rearma el ítem de `Edit Fields`) + `OpenAI Chat Model` (`ai_languageModel`) +
    `Postgres Chat Memory` (`ai_memory`) + 9 tools (`ai_tool`, ver "Tools
    adjuntas").

- **Parámetros técnicos**:
  - `promptType`: `define`.
  - `text`: `={{ $json.chatInput }}`.
  - `options.systemMessage`: ver bloque "Configuración de IA" abajo.

- **Expresiones clave**:
  - `{{ $json.chatInput }}` → mensaje actual del dentista (campo `text`).
  - Dentro del `systemMessage`: `{{ $json.nombre }}`, `{{ $json.contextoTemporal }}`,
    `{{ $json.horario_atencion }}`, `{{ $json.cierre_pendiente ? 'sí' : 'no' }}`,
    `{{ $json.chatInput }}` — todas referencian el ítem actual (`$json`), que
    en este punto es la salida de `Preparar Asesor` (los 10 campos de
    `Edit Fields` más `vino_de_stock` y `L`, que el prompt no usa).


**Interpolaciones publicadas del escalón 4b:**

```text
{{ $json.L.identidad }}
{{ $json.L.tablas }}
{{ $json.L.fechas }}
{{ $json.L.tono }}
{{ $json.L.capa }}
```

`L.capa` se inserta inmediatamente antes de `## Contexto de esta conversación`. Solo `pt-BR` activa la capa portuguesa: traduce resultados y ejemplos sin alterar nombres de herramientas ni sentinels; `es-AR` conserva el texto español y su capa vacía. El parámetro `text` no cambia. Los bloques completos viven en `26-preparar-asesor.md`.

Las cuatro secciones variables son identidad, tablas, fechas y tono; `idioma` y `L` llegan desde `Preparar Asesor`.

- **Comportamiento**:
  En la tanda 3 (v26), el `turno_id` para cancelar/reagendar se toma de
  `Consultar agenda propia` llamada en el mismo mensaje del "sí" (regla
  dura 7, pipelines 4/5), aunque el turno lo haya agendado este agente. Si
  ya no aparece, informa la agenda actual sin actuar sobre un id viejo.
  Antes de confirmar un bloqueo consulta afectados y bloqueos propios;
  pide una sola confirmación y con el "sí" llama a `Bloquear horario`.
  Si el rango ya está enteramente bloqueado, lo informa con los datos
  recién consultados. Un aviso de asistencia sin turnos pendientes se
  responde explicando que no queda nada por marcar, sin derivar a Stock;
  los pedidos no cubiertos mantienen el voseo, nunca el trato de usted.

  La Ronda 1 (v27) suma dos reglas: ante una franja sin horas consulta el
  día completo solo para saber si está bloqueado; si lo está, informa sin
  preguntar horas, y si no, pide las horas sin mostrar afectados ni ofrecer
  bloquear todo el día, y vuelve a consultar con el rango exacto. Al
  consultar agenda filtra por el día o período pedido; si ese rango está
  vacío pero hay turnos futuros, informa el próximo con el `dia_semana`
  devuelto por la tool, sin listar el resto. Agenda totalmente vacía usa
  el mensaje de la herramienta; sin período pedido muestra todos.

  Genera una respuesta en texto siguiendo el `systemMessage` (identidad,
  seguridad, tablas de referencia, resolución de fechas, tono, 10 pipelines
  de acción). No tiene lógica condicional propia en n8n — toda la lógica de
  negocio vive en el prompt + las tools.

- **Salidas**:
  - `output`: texto de respuesta generado por el modelo — el texto normal, o
    uno de los dos sentinels `DERIVAR_STOCK` (pipeline 7) / `NO_RESPONDER`
    (pipeline 10).
  - Va a: `If: ¿deriva a stock?`.
  - Desde el escalón 4 este nodo **no corre** para los mensajes que el
    `Clasificador` manda a Stock y Stock contesta.

- **Conexiones**:
  - Nodo(s) anterior(es): `Preparar Asesor` (main), `OpenAI Chat Model`
    (ai_languageModel), `Postgres Chat Memory` (ai_memory), 9 tools
    (ai_tool: `Call 'Consultar agenda propia'`, `Call 'Bloquear horario'`,
    `Call 'Cancelar turno (dentista)'`, `Call 'Reagendar turno (dentista)'`,
    `Call 'Consultar disponibilidad'`, `Call 'Consultar bloqueos propios'`,
    `Call 'Buscar paciente por nombre'`, `Call 'Agendar turno (dentista)'`,
    `Call 'Consultar turnos afectados por bloqueo'`).
  - Nodo(s) siguiente(s): `If: ¿deriva a stock?` (main).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Ya no es el último nodo del workflow.** Hasta el 2026-09-16 lo era (su
    `output` iba directo a `Call 'Asesor dentista'` en "Cerebro del agente");
    desde el paso 16 de `today's plan/control-de-stock.md` pasa por `If:
    ¿deriva a stock?` antes de terminar (ver esa nota y `18-no-operation-do-nothing.md`
    para el bug real que salió ahí: la rama `false` del `If` quedó sin nodo
    terminal en la primera versión y tiraba "The workflow did not return a
    response").
  - **3 bugs de configuración encontrados y corregidos el 2026-08-10** (no
    eran del diseño del plan, sino de cómo quedó cargado el nodo en n8n —
    detalle completo en `asesor-dentista-proceso.md`, sección "2026-08-10"):
    1. `Postgres Chat Memory` → `sessionKey` roto.
    2. `Postgres Chat Memory` → `contextWindowLength` en 5 en vez de 25 (el
       valor de diseño de esa fecha; hoy el valor real es 15, ver
       `06-postgres-chat-memory-asesor-dentista.md`).
    3. Faltaba la tabla de `tratamiento_id` en el `systemMessage` — sin ella,
       `Call 'Consultar disponibilidad'` rompía con "The workflow did not
       return a response" (ejecución `2696`).
  - **2 refuerzos de prompt, no bugs de configuración** (2026-08-10): el
    agente eligió un turno por su cuenta ante ambigüedad en vez de preguntar
    (reforzado en la "Regla dura" 2); y confió en memoria vieja de la
    conversación en vez de re-consultar la agenda antes de cancelar/reagendar
    (reforzado en los pipelines 4 y 5: siempre volver a llamar a "Consultar
    agenda propia").
  - **Bug real 2026-08-11 (paso 10, prueba con dentista+paciente reales)**:
    la `description` de `Call 'Bloquear horario'` era ambigua sobre qué
    campo (`hora_inicio`/`hora_fin`) ata a qué extremo del rango — ver
    `08-call-bloquear-horario.md`.
  - **Gap de `hora_deseada` en "Consultar disponibilidad" (Asesor), detectado
    2026-08-11 — CERRADO**: a la fecha de la nota anterior (L0) esta tool no
    mandaba `hora_deseada`/`hora_deseada_disponible`. Confirmado el 24/09
    contra n8n real: el gap ya no existe, la tool sí mapea `hora_deseada` —
    ver `11-call-consultar-disponibilidad-asesor-dentista.md`.
  - **`reasoningEffort` en `low` es a propósito** (confirmado por Dueño el
    29/09, decisión 7 de `today's plan/modelo-por-agente.md`); ver
    `05-openai-chat-model-asesor-dentista.md`.
  - **Desde el escalón 4 el Asesor es el segundo en hablar** en los mensajes
    de stock que el `Clasificador` reconoce: esos van directo a Stock. El
    Asesor recibe los de agenda y los que Stock devuelve con
    `DERIVAR_ASESOR`. Si en ese segundo caso el Asesor contesta
    `DERIVAR_STOCK`, no se vuelve a Stock (`If: ¿Ya pasó por stock?`,
    nota 27).

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): SystemMessage interpola secciones `L` y `L.capa`; herramientas, conexiones y entrada de texto sin cambios. Publicado `bdb52fa4-763f-44f4-8369-1ea7d5b4ee86` = borrador; `updatedAt: 2026-11-10T11:24:11.450Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-10-20: Horario propio en horario_atencion desde horarios_atencion_texto (base horarios_atencion). Sustituye dias_atencion/hora_atencion_inicio/hora_atencion_fin. Acota fechas y bloqueos a días de atención; separa tramos no consecutivos. Sin horario cargado no agenda. Publicado v29; horario variable y sin {{HORARIO}}. Actualización documental, sin modificar prompt.
  - 2026-10-08 (tanda 3; publicado el 09/10): v26. Regla dura 7 y
    pipelines 4/5 exigen agenda en el mensaje de confirmación; pipeline 3
    reúne chequeos antes de una sola pregunta de bloqueo; pipelines 7/8
    explican la ausencia de turnos por marcar y mantienen el voseo.
    También cambia la descripción de `Call 'Consultar agenda propia'`
    (nota 07), sin cambiar su contrato ni conexiones.
  - 2026-10-09 (Ronda 1): v27. Pipeline 3 consulta si el día entero ya
    está bloqueado antes de pedir horas de una franja; pipeline 1 filtra
    agenda por día/período y, si ese rango está vacío, informa el próximo
    turno. Leído el publicado el 2026-10-19 con n8n-nativo: prompt **v29**,
    publicado = borrador, `updatedAt` `2026-10-18T19:24:54.858Z`. Versión
    identificada por cotejo del cuerpo con el texto armado local; el
    encabezado de versión no se carga en n8n. Documentación limitada a la
    tanda 3 y la Ronda 1; cambios posteriores con cierre propio.
  - 2026-10-16 (tema 46 + nombre del asistente): prompt v28. Reconoce {{NOMBRE_ASISTENTE}} como su nombre cuando el dentista lo usa, para que pueda dirigirse al asistente como a una persona; no hace falta repetirlo ni firmar. Verificado el `systemMessage` con n8n-nativo: publicado = borrador; `updatedAt` `2026-10-16T20:23:45.973Z`.
  - 2026-08-09/10: nodo creado (paso 6.1-6.2), `systemMessage` real cargado.
  - 2026-08-10: corregidos los 3 bugs de configuración y reforzadas las
    reglas 3/4 (ver "Notas / gotchas").
  - 2026-08-11: `description` de `Call 'Bloquear horario'` reescrita; TONO
    reescrito tras la prueba end-to-end del paso 10 (frases menos
    "amigueras"); publicación corregida después de un desfasaje
    borrador/publicado.
  - 2026-09-06 (`today's plan/modelo-por-agente.md`): modelo cambiado de
    `gpt-4.1-mini` a `gpt-5.6-terra`, `reasoningEffort` agregado.
  - 2026-09-16 (`today's plan/agenda-dentista-y-preview-afectados.md`, paso
    4, y `today's plan/control-de-stock.md`, paso 16): agregados `Traer
    agenda del dentista` + `Edit Fields` antes del `AI Agent` (3 campos
    nuevos: `dias_atencion`, `hora_atencion_inicio`, `hora_atencion_fin`);
    agregadas las tools `Call 'Consultar bloqueos propios'`, `Call 'Buscar
    paciente por nombre'`, `Call 'Agendar turno (dentista)'`, `Call
    'Consultar turnos afectados por bloqueo'`; agregados `If: ¿deriva a
    stock?` + `Call 'Stock'` después del `AI Agent`; `systemMessage`
    reescrito de 6 reglas a 10 pipelines (índice, regla dura, seguridad,
    tabla de tratamientos con duración, resolución de fechas ambiguas,
    tono, pipelines 1-10).
  - 2026-09-2x (`today's plan/control-de-stock.md`, paso 34/34b): se sumó
    `cierre_pendiente` al contexto y el segundo disparador del pipeline 7
    (derivar avisos sueltos de asistencia, no solo respuestas al cierre de
    las 20:00).
  - 2026-09-2x (`today's plan/plan maestro de mejora/cobertura-parcial-bloqueo.md`):
    pipeline 3, pasos 6-7 reescritos para los 3 resultados posibles de
    "Bloquear horario" (`ya_bloqueado` / `bloqueo_nuevo` + `bloqueo_parcial`).
  - 2026-09-23 (`control-de-stock.md`, decisión 36, v23 del prompt): pipeline
    7 paso 1 suma "o quiere agregar un insumo nuevo al stock" — **según el
    propio archivo, todavía sin pegar en n8n** al escribir esta nota; ver
    "Discrepancias" en `project status/node-list-sistema.md`.
  - 2026-09-24 (L5, operación `documentacion-flujos.md`): nota reescrita
    completa (workflow pasó de 12 a 18 nodos desde el L0). Verificado contra
    n8n (updatedAt 2026-09-23T15:05:14.818Z).
  - 2026-09-28 (L11): revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); `systemMessage` ahora en v23 (pipeline 7 con "agregar un insumo nuevo", pegada en n8n después del 2026-09-24); nodo sin otros cambios (mismos 10 campos de entrada, mismos 9 tools).
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 4): la entrada pasa a venir de `Preparar Asesor` (antes `Edit Fields`); delante quedan `Último mensaje del bot`, `Clasificador` e `If: ¿Es stock?`.
  - 2026-10-01: v24 del prompt (pipeline 7 deriva solo avisos explícitos; paso 2 "No derives"), pegada por Dueño tras las pruebas 9960 y 9918. Revisada contra n8n (updatedAt 2026-10-01T17:45:56.401Z): prompt comparado línea por línea, 9 tools sin cambios.
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): v25 del prompt (paso nuevo al final de los pipelines 4 y 5 para `motivo: "turno_no_encontrado"`). Revisada contra n8n (updatedAt 2026-10-02T23:57:31.455Z); 9 tools y conexiones sin cambios.


---

## Configuración de IA

- **Modelo**: `gpt-5.6-terra` (vía `OpenAI Chat Model`, ver
  `05-openai-chat-model-asesor-dentista.md`).
- **Temperature / parámetros de generación**: `options.reasoningEffort: "low"`
  y `options.promptCacheKey: "asesor"` (en `05-openai-chat-model-asesor-dentista.md`).
- **System prompt**: El publicado del 4b usa las interpolaciones `L` documentadas arriba, con bloques completos en `26-preparar-asesor.md`. Referencia del cuerpo anterior: puntero a
  `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (no se
  copia acá completo). Versión publicada actual: **v29**, leída el 2026-10-19.
  - **Comparación con el archivo de referencia (2026-10-01)**: el archivo
    (v24) armado con `python scripts/armar-prompt.py` y el `systemMessage`
    real (leído por la API de n8n) se compararon **línea por línea desde
    `## Índice`**: 537 líneas cada uno, 0 diferencias. n8n tiene la **v24**
    (pipeline 7 deriva solo lo explícito; paso 2 "No derives").
  - Comparación anterior (2026-09-28, contra el
    `systemMessage` real leído de n8n; el archivo se armó con
    `python scripts/armar-prompt.py "prompt de agentes/asesor de dentista/prompt-asesor-dentista.md"`
    para sustituir los marcadores antes de comparar): el encabezado del
    archivo declara "v23" (+ v22 … v15). El cuerpo del prompt (desde
    `## Índice`, ~768 líneas) coincide con el `systemMessage` real en las
    primeras ~10 líneas (`## Índice` y la lista de pipelines 1-10) y en las
    últimas ~10 (bloque `## Contexto de esta conversación`, hasta
    `Mensaje actual: {{ $json.chatInput }}`). Además se verificaron 10
    frases largas del medio (Regla dura 1 y 3, regla de "HOY" de fechas
    ambiguas, pipeline 3 paso 2, pipeline 7 paso 1 —incluye "o quiere agregar
    un insumo nuevo al stock" (v23) y la Excepción del "sí"—, ejemplo del
    pipeline 10, línea de `cierre_pendiente`, Identidad y Tono): todas
    idénticas. **Repo v23 = n8n**: la v23 ya está pegada en n8n (el 2026-09-24
    el nodo tenía la v22). No se comparó el prompt línea por línea completo.
  - **Cambio del 2026-10-02 (v25, `Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`)**:
    paso nuevo al final de los pipelines 4 (paso 6, cancelar) y 5 (paso 9,
    reagendar): si "Cancelar turno (dentista)" o "Reagendar turno
    (dentista)" devuelve `motivo: "turno_no_encontrado"`, no es un error del
    sistema ni se reintenta; vuelve a llamar a "Consultar agenda propia" y le
    dice al dentista que ese turno ya no figura y qué hay ahora para ese
    paciente. Verificado contra n8n (updatedAt 2026-10-02T23:57:31.455Z):
    ambos pasos están en el `systemMessage` publicado. En la práctica el
    Asesor consulta la agenda antes de actuar, así que suele detectar el
    turno faltante sin llegar a llamar a la herramienta.
- **Tools adjuntas** (conectadas al puerto `ai_tool`; ver nota propia de cada una):  - `Call 'Consultar agenda propia'` → sub-workflow `Consultar agenda propia`
    (`OiYh8KSPIoyxcnIX`).
  - `Call 'Bloquear horario'` → sub-workflow `Bloquear horario` (`pysarHA4RAN2DVit`).
  - `Call 'Cancelar turno (dentista)'` → sub-workflow `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`).
  - `Call 'Reagendar turno (dentista)'` → sub-workflow `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`).
  - `Call 'Consultar disponibilidad'` → sub-workflow `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`), reusado del agente de pacientes.
  - `Call 'Consultar bloqueos propios'` → sub-workflow `Consultar bloqueos propios` (`939oGHOgnuYil45K`).
  - `Call 'Buscar paciente por nombre'` → sub-workflow `Buscar paciente por nombre` (`Tg36zktXWXiLjkjT`).
  - `Call 'Agendar turno (dentista)'` → sub-workflow `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`).
  - `Call 'Consultar turnos afectados por bloqueo'` → sub-workflow `Consultar turnos afectados por bloqueo` (`PNAjDFEmBDfemoZP`).
- **Memoria / contexto**: `Postgres Chat Memory`, `sessionKey = {{ $json.conversationId }}`, `contextWindowLength = 15` (ver `06-postgres-chat-memory-asesor-dentista.md`).

## Horario por dentista — publicado v29

Horario propio en horario_atencion desde horarios_atencion_texto (base horarios_atencion). Sustituye dias_atencion/hora_atencion_inicio/hora_atencion_fin. Acota fechas y bloqueos a días de atención; separa tramos no consecutivos. Sin horario cargado no agenda. El horario está en el bloque variable final, `Contexto de esta conversación`; `{{HORARIO}}` salió del cuerpo publicado. La ausencia de ese marcador se comprobó en el `systemMessage` real.

Línea literal del bloque variable:

```text
Horario de atención de este dentista: {{ $json.horario_atencion }}. Usá esto para acotar los bloqueos de rango (pipeline 3): nunca bloquees ni preguntes por días en los que no atiende.
```

- **Referencia del prompt**: `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (v29). n8n no incluye el encabezado de versión; la identificación se cruza con el contenido del publicado y la referencia. El cuerpo coincide con la copia local preparada en _para-pegar (comparación de checksum del texto completo, sin modificarla).
- **Lectura**: n8n-nativo, 2026-10-20; `updatedAt` `2026-10-18T19:24:54.858Z`; `activeVersionId` `f8bc3048-f8b3-49fa-b744-ff5517e31a3b`; publicado = borrador.
- **Contexto**: Traer agenda del dentista → Edit Fields → recorrido existente → Preparar Asesor copia `...base` y entrega horario_atencion al AI Agent; memoria conserva conversationId.
