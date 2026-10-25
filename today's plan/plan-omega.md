# Plan Omega: cerrar los planes viejos de `today's plan/`

## Contexto

`today's plan/` tiene ~30 planes con contenido y 9 pares de archivos vacíos.
Muchos están terminados y nunca se archivaron, otros ya los reemplazó otro plan,
y a otros les falta solo una prueba. Este plan los junta todos en un solo lugar
para cerrarlos por partes.

**Cómo se usa**: el Omega es un índice. Cada ítem dice para qué sirve el plan,
qué le falta y dónde está el detalle. Para trabajar un ítem, **abrir el plan
original en la sección indicada**, no trabajar desde este resumen. Cuando un
ítem se cierra, se marca ✅ acá y el plan original se archiva siguiendo el paso
7 de `AGENTS.md`.

**Estados** (fecha de corte: 2026-09-23):
- 🗄️ **Archivar ya**: no le falta nada propio, o lo reemplazó otro plan.
- 🧪 **Solo pruebas**: está construido y aplicado, falta probarlo.
- 🔧 **Falta aplicar**: diseñado, falta armarlo en n8n o en la base.
- ❓ **Verificar**: el plan no dice con certeza si se aplicó; se mira en n8n.
- ⏳ **Espera datos**: depende de lo que contesten los dentistas.
- 🚧 **En curso**: activo de verdad, sigue su propio plan (no se cierra acá).
- 📦 **Backlog**: es una feature nueva, no un cierre; pasa a `futuras mejoras/`.

## Resumen: los 30 planes en una tabla

| Plan | Para qué sirve | Estado | Fase |
|---|---|---|---|
| `demo-secretaria.md` | Qué faltaba antes de la primera demo a los dentistas | 🗄️ absorbido por `pruebas-restantes.md` y `llenar-datos-consultorio.md` | 1 |
| `reorganizacion-prompt-cerebro.md` | Pasar el prompt del Cerebro a índice + pipelines (v19) | 🗄️ reemplazado por las versiones siguientes | 1 |
| `reorganizacion-prompt-asesor-dentista.md` | Lo mismo para el Asesor (v4) | 🗄️ reemplazado: en n8n ya está la v22 | 1 |
| `cambio-prompt-agente.md` | Que el Cerebro no confirme turnos que no se agendaron | 🗄️ reemplazado por `futuras mejoras/plan-verificar-grounding.md`; sus pruebas pasan a la tanda T3 | 1 |
| `modelo-por-agente.md` | Elegir el modelo de IA de cada agente | ❓ el effort final de cada agente; después 🗄️ | 0 → 1 |
| `investigacion-n8n-chat-histories.md` | Investigar la tabla de memoria del Cerebro | 🗄️ investigación cerrada; lo que falta decidir ya vive en `futuras mejoras/` | 1 |
| `fix-enrutamiento-renegociacion.md` | Que una renegociación vieja no secuestre mensajes nuevos | 🗄️ la decisión 1 la revirtió el ruteo multiturno; se archiva junto con la tanda T1 | 3 → 5 |
| `agenda-dentista-y-preview-afectados.md` | Que el aviso de bloqueo muestre bien a quién afecta | 🧪 probado 6/6 el 16/09; falta solo documentar | 4 |
| `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` | "No atiendo ese día" → bloqueo + aviso a pacientes | 🧪 probado 6/6 el 16/09; falta solo documentar | 4 |
| `plan maestro de mejora/cobertura-parcial-bloqueo.md` | Bloqueo que pisa en parte otro bloqueo ya existente | 🧪 aplicado el 11/09; sus 7 casos propios no constan probados | 3 (T2) |
| `notificacion-acciones-dentista.md` | Avisar al paciente cuando el dentista le agenda, cancela o mueve un turno | 🧪 construido el 12/09; solo se probó el reagendar | 3 (T2) |
| `aviso-al-paciente-no-rompe-respuesta.md` | Que un fallo al avisar no haga decir "no se pudo" | 🔧 no aplicado | 2 |
| `corrección de duplicados en db.md` | Reintentar un turno fallido sin duplicar filas | 🧪 construido; faltan 4 pruebas | 3 (T4) |
| `pruebas-restantes.md` | Checklist de pruebas de 6 planes ya archivados | 🧪 checklist largo | 3 (T2-T4) |
| `fix-fechas-dia-semana.md` | Que el bot no se equivoque de día de la semana | ❓/🔧 prompts pegados; al 06/09 faltaban 2 nodos | 0 → 2 |
| `faq-info-general-cerebro.md` | "Qué horario tienen el jueves" sin pedir tratamiento | ❓ ¿está pegado el Cerebro v29+? Después 🧪 | 0 → 3 (T3) |
| `optimizacion-tokens-palanca-4.md` | Achicar los prompts para gastar menos | ❓ lo mismo; más una medición de costo | 0 → 3 |
| `defensa-de-seguridad.md` | Que un paciente no pueda "romper" al bot con un mensaje | 🧪 guardrails pegados; faltan pruebas y una decisión | 3 (T3) |
| `historial-de-turnos.md` | Guardar la historia de cada turno para estadísticas | 🔧 falta completar `modificado_por` en n8n | 2 |
| `latest.md` (duración custom de turnos) | Turnos más largos o más cortos que lo estándar | ❓ no consta nada aplicado; la segunda mitad ⏳ | 0 |
| `llenar-datos-consultorio.md` | Datos reales de la clínica y de los dentistas | ⏳ lo que falta está repetido en el doc 3; se funde con él | 1 |
| `registro-y-archivo.md` | Documentar todo el sistema y ordenar los planes | ✅ 2026-09-25 (salvo Stock, L10) — hecha con documentacion-flujos.md | 4 |
| `plan maestro de mejora/1-fixes-de-prompt.md` | 4 fixes de prompt (A-D) | ❓ A y C ya están en n8n; B y D del Cerebro, a verificar. Después 🧪 | 0 → 3 |
| `plan maestro de mejora/2-revision-de-sistema.md` | Registro de 8 huecos que necesitan n8n | 📦 G, K y F ya resueltos; E, H, I y J son features nuevas | 1 |
| `plan maestro de mejora/3-info-necesaria-del-dueno.md` | Lo que hay que preguntarles a los dentistas | ⏳ | aparte |
| `plan maestro de mejora/4-cancelar-desde-renegociacion.md` (+ `-pruebas`) | Que Renegociación pueda cancelar de verdad | 🧪 → tanda T1 | 3 (T1) |
| `plan maestro de mejora/renegociacion-vencida.md` | Vencer renegociaciones abandonadas a las 72 h | 🧪 + un bug a medio arreglar → tanda T1 | 2 → 3 (T1) |
| `plan maestro de mejora/retest-renegociacion-pendientes.md` | Guía paso a paso del retest de renegociación | 🧪 es la tanda T1 | 3 (T1) |
| `control-de-stock.md` | Control de stock de insumos | 🚧 pasos 42 y 47 + el paso a datos reales | aparte |
| `idioma-portugues-switch.md` | Que el bot pueda hablar portugués | 🚧 próxima sesión, desde el escalón 2b | aparte |
| `Archivo/Reagendar turno/planes/2026-09-28.md` (nuevo, 23/09) | Que los crons y las consultas usen hora {{CIUDAD}}, no Nueva York ni UTC | ✅ Cerrado y archivado el 28/09 (5 consultas corregidas; crons con zona a mano; variables de la instancia van al servidor nuevo) | 2 (2.5) |

**Archivos vacíos (0 bytes)**, para borrar en la Fase 1: `agendar-turno-nuevo-dentista`,
`asesor-dentista`, `bloqueos-dentista`, `fin-de-conversacion`,
`manejo-de-errores-en-el-agente`, `nuevo-plan`, `prompt-cerebro`,
`renegociacion-turnos` (cada uno con su `-proceso.md`) y `limpieza-historial.md`,
cuyo `limpieza-historial-proceso.md` se archiva con él.

---

## Fase 0: verificar por MCP lo que no se sabe (Claude, en modo lectura, ~30 min)

Hay varios planes que no dicen con certeza si lo último se aplicó. Se mira en
n8n antes de decidir nada, así ningún plan se cierra ni se reabre a ciegas.

| # | Qué se mira | Qué destraba |
|---|---|---|
| 0.1 | ¿El `systemMessage` real del Cerebro (`5ap95dap1xBGUVTw`) coincide con `prompt-cerebro.md`? ¿Qué versión tiene: v29 (FAQ), v30 (fixes B y D), v31 (renegociación)? Es el mismo chequeo que el escalón 2b de portugués: se hace una sola vez y sirve para los dos | `faq-info-general-cerebro`, `optimizacion-tokens-palanca-4`, doc 1 (B y D), `fix-fechas` paso 4 |
| 0.2 | `Calcular slots libres` (`O0HPAy2gzbT3uveh`) ¿devuelve `dia_semana`? `Consultar mis turnos` (`SuvpnwCy2yUryDpF`) ¿tiene el Code con la guarda `if (!$json.fecha)`? | `fix-fechas-dia-semana.md` pasos 2 y 3 |
| 0.3 | ¿`Agendar turno` y `Reagendar turno (dentista)` tienen el input `duracion_minutos`? ¿Existe el workflow "Detectar próximo turno en riesgo"? | `latest.md` |
| 0.4 | Modelo y `reasoningEffort` de los 4 `OpenAI Chat Model` (Cerebro, Asesor, Renegociación, Stock) | `modelo-por-agente.md` y palancas 1-2 de la optimización |
| 0.5 | ¿El prompt de Renegociación sigue usando el prefijo `[SISTEMA]` o ya lee el input `es_inicio` del trigger? | Decisión 5 de `defensa-de-seguridad.md` |
| 0.6 | ¿`AI Agent(reintento)` y `Verificar grounding` del Cerebro siguen desconectados? | `cambio-prompt-agente.md` y el pendiente del paso 5 de `renegociacion-vencida.md` |
| 0.7 | Preguntarle a Dueño: ¿se mandó la tanda única a los dentistas? ¿Llegaron respuestas en la demo del 23/09? | Todo lo que está en ⏳ |

Con los resultados, cada ❓ de la tabla pasa a 🗄️, 🔧 o 🧪, y se actualiza acá.

---

## Fase 1: archivar lo que no tiene trabajo propio (Claude, sin tocar n8n)

Antes de mover nada, **Dueño revisa la lista** (misma regla que la Parte 2 de
`registro-y-archivo.md`). Por cada plan: dejar una línea al principio con
"Cerrado el AAAA-MM-DD: <motivo> → <a dónde fue lo que faltaba>", y archivar
según el paso 7 de `AGENTS.md` (con su `-proceso.md` si existe).

- **`demo-secretaria.md`**: lo que faltaba ya vive en `pruebas-restantes.md`
  (sección `### De "Alcance demo secretaria" (demo-secretaria.md)`) y en
  `llenar-datos-consultorio.md`. Memoria `project_demo_secretaria_absorbido`.
- **`reorganizacion-prompt-cerebro.md`** y **`reorganizacion-prompt-asesor-dentista.md`**:
  la reorganización está en n8n desde hace muchas versiones. Sus "próximos
  pasos" (probar en Testing, confirmar `gpt-4.1-mini`) quedaron viejos. El único
  caso que vale conservar ("2+ horas puntuales no disponibles") pasa a la tanda
  T3.
- **`cambio-prompt-agente.md`**: el seguimiento vive en
  `futuras mejoras/plan-verificar-grounding.md`. Sus pruebas (confirmar un turno
  con "sí" sin que se llame a `Agendar turno`) pasan a la tanda T3.
- **`modelo-por-agente.md`**: con el dato de 0.4 se anota el estado final
  (Renegociación ya está en `terra`/`low` desde el 16/09) y se archiva. La
  batería de fechas de su `## Verificación` queda cubierta por la tanda T3.
- **`investigacion-n8n-chat-histories.md`**: la investigación terminó
  (`## 4. Hallazgos`). Lo que falta decidir ya está en
  `futuras mejoras/limpieza-n8n-chat-histories.md` y
  `futuras mejoras/rls-deshabilitado-n8n-chat-histories.md`.
- **`llenar-datos-consultorio.md`**: los datos que faltan (números de WhatsApp,
  teléfono, horarios por dentista, 5ª dentista) están repetidos en
  `plan maestro de mejora/3-info-necesaria-del-dueno.md`, `## 1. Datos duros pendientes`.
  Antes de archivar, mover al doc 3 lo único que no está ahí: **alta de los
  dentistas como agentes de Chatwoot** (sección `### Alta de dentistas como agentes de Chatwoot`)
  y la **preferencia de horario para cirugías** (primera hora de la mañana o de
  la tarde; nunca se decidió cómo implementarla).
- **`plan maestro de mejora/2-revision-de-sistema.md`**: G (avisar al paciente)
  quedó hecho con `notificacion-acciones-dentista.md`, K con
  `renegociacion-vencida.md`, y F quedó resuelto por la decisión 2 de ese mismo
  plan (aviso simple, sin renegociación). **E (obra social), H (el bot retoma el
  control), I (horario por dentista del lado del paciente) y J (FAQ)** son
  features nuevas: pasan a `futuras mejoras/` (I ya tiene
  `horario-de-atencion-configurable.md` y H `derivacion-a-dentistas.md`; E y J
  necesitan archivo nuevo, y J sigue bloqueado por el doc 3). Pendiente suelto
  de ese doc: suavizar el punto 2 de Renegociación en
  `resultados esperados/Comportamiento esperado del bot.md` (decisión del
  item K).
- **Borrar los archivos vacíos** listados arriba.
- Actualizar `plan maestro de mejora/_LEEME.md` con lo que se movió.

---

## Fase 2: aplicar lo chico que falta (Dueño en n8n, modo profesor)

- **2.1 `aviso-al-paciente-no-rompe-respuesta.md`**: poner On Error → Continue
  en los nodos de aviso e historial de los 3 flujos "(dentista)". Es el
  requisito de la tanda T2. Detalle: `## Nodos, parámetros, credenciales y servicios definidos`.
- **2.2 `fix-fechas-dia-semana.md`** (si 0.2 confirma que falta): `dia_semana` en
  `Calcular slots libres` y el Code nuevo en `Consultar mis turnos`. Detalle:
  `## Nodos, parámetros y servicios definidos`. Después, actualizar el paso 3
  del pipeline 9 del Cerebro para que diga el día de la semana (ver
  `## Próximos pasos`, paso 3).
- **2.3 `historial-de-turnos.md`**: completar `modificado_por` en cada workflow
  que escribe en `turnos`. Conviene antes del primer turno real: lo que entre
  antes queda sin saber quién lo hizo. Detalle: `## Cambio en n8n: completar \`modificado_por\``
  (Claude arma primero la lista exacta de nodos por MCP). Suma la nota en
  `REFERENCES.md` (paso 5 del plan).
- **2.4 Barrido `Vencer renegociaciones`, bug 2**: se corrige solo si el caso V8
  de la tanda T1 muestra que va a la rama equivocada. Detalle:
  `plan maestro de mejora/retest-renegociacion-pendientes.md`,
  `### Bug 2 — \`¿Tiene conversación?\``.
- **2.5 `Archivo/Reagendar turno/planes/2026-09-28.md`** (✅ cerrado el 28/09): las 5 consultas que comparan turnos contra
  "ahora" sin pasar a hora {{CIUDAD}} (hoy fallan), y después las 2 variables de
  Easypanel. `Consultar mis turnos` es el mismo workflow que el 2.2: hacerlos
  juntos. Detalle: `## Nodos, parámetros, credenciales y servicios definidos`.

---

## Fase 3: tandas de prueba por WhatsApp (Dueño prueba, Claude cruza ejecuciones)

Agrupadas por tema para que cada tanda sea una sola sentada y use el mismo
escenario. En cada una: Dueño manda "listo caso X" y Claude cruza
`n8n_executions` y Supabase.

- **T1: Renegociación.** Cierra el doc 4, `renegociacion-vencida.md` y
  `fix-enrutamiento-renegociacion.md`. Guía completa y ordenada:
  `plan maestro de mejora/retest-renegociacion-pendientes.md`,
  `## 7. Pruebas que faltan (paso a paso)` (bloques 1 a 4). Lo ya probado está en
  `## 4. Ya probado (NO repetir)`.
- **T2: Acciones del dentista.** `notificacion-acciones-dentista.md`
  (`## Verificación`), `cobertura-parcial-bloqueo.md` (`## Verificación`, casos
  1, 2, 4 y 5), el lado dentista de `historial-de-turnos.md` (`## Verificación`,
  "Después del paso 4") y las secciones de `pruebas-restantes.md`
  `### De "Habilitar que el dentista agende turnos nuevos"` y
  `### De "Bloqueos del dentista: consulta + prevención de duplicados"`.
  Requisito: 2.1 aplicado.
- **T3: Paciente.** `faq-info-general-cerebro.md` (`## Verificación`),
  `fix-fechas-dia-semana.md` (`## Verificación`), `1-fixes-de-prompt.md`
  (`## Verificación`, B y D), `defensa-de-seguridad.md` (`## Verificación`), el
  lado paciente de `historial-de-turnos.md`, las pruebas heredadas de
  `cambio-prompt-agente.md` y `reorganizacion-prompt-cerebro.md`, y
  `pruebas-restantes.md` `### De "Manejo de errores de herramientas en el agente" (confirmaciones falsas)`.
  Requisito: el resultado de 0.1 (si el Cerebro no tiene la última versión
  pegada, se pega primero).
- **T4: Fallos de Google Calendar.** Hace falta desconectar la credencial a
  propósito, así que va en una sola sentada. `corrección de duplicados en db.md`
  (`## Verificación`) y `pruebas-restantes.md`
  `### De "Retry + manejo de error de sincronización Calendar/DB"` y
  `### De "Integridad Calendar/DB + fixes urgentes detectados en producción"`.

Si una prueba falla, se abre el debugging normal de `AGENTS.md` y el plan queda
abierto. Nunca se archiva con una prueba en rojo.

**Decisión pendiente, sale de T1-T3**: `defensa-de-seguridad.md`, decisión 5
(prefijo `[SISTEMA]`): hacer el fix de datos ahora o después, según lo que diga
0.5.

---

## Fase 4: documentación, una sola tanda (Claude por MCP en modo lectura)

> ✅ 2026-09-28: hecha con documentacion-flujos.md (Stock, L10a-L10c, cerrado el 2026-09-28; falta solo la puesta al día L11).

> **2026-09-24**: esta fase se ejecuta con `today's plan/documentacion-flujos.md`
> (Sonnet, un lote por sesión). Los workflows y las fuentes de abajo ya están
> repartidos en sus lotes. Ya no depende de la lista de carpetas de n8n: se
> agrupa por función.

Casi todos los planes terminan en "notas de nodo + index + node-list, recién ahí
archivar". En vez de hacerlo plan por plan, se hace una sola vez con la
estructura de `registro-y-archivo.md`, `## Parte 1 — Estructura de documentación`
(le falta un dato de Dueño: la lista de carpetas de n8n y qué workflow va en
cada una).

Workflows que los planes piden documentar (se suman a la lista de la Parte 1):
- Bloqueo: `Consultar turnos afectados por bloqueo`, los nodos nuevos del Asesor
  (`Traer agenda del dentista`, `Edit Fields`, `If: ¿deriva a stock?`,
  `Call 'Stock'`, `No Operation`) y los de `Bloquear horario` (`Calcular tramos sin cubrir`,
  `Responder resultado del bloqueo` y compañía). Fuente:
  `agenda-dentista-y-preview-afectados.md` paso 7,
  `cobertura-parcial-bloqueo.md` paso 6 y `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` paso 7.
- Los 3 flujos "(dentista)" con su cadena de aviso
  (`notificacion-acciones-dentista.md`, paso 7).
- Renegociación: el wrapper `Cancelar turno (renegociación)`, el barrido
  `Vencer renegociaciones`, `Guardar conversation_id` y las notas 12 y 13
  desactualizadas (`retest-renegociacion-pendientes.md`, `## Al terminar`).
- Stock completo, que es el paso 27 de `control-de-stock.md` (Stock, Consultar
  y Ajustar stock, cierre de día, barrido, recuento, planilla y lista de
  compra). Se puede dejar para cuando stock termine.

---

## Fase 5: archivar

Con la tanda de un plan en verde y su documentación hecha: archivar según el
paso 7 de `AGENTS.md` (o `Archivo/planes/`, si `registro-y-archivo.md` ya
definió esa carpeta para los planes que tocan varios flujos). Marcar ✅ en la
tabla de arriba. Al final, `today's plan/` queda solo con stock, portugués,
`latest.md` si sigue vivo, el doc 3 y este Omega. El Omega se archiva último.

---

## Aparte: activos y en espera (no se cierran en el Omega)

- **Stock** (`control-de-stock.md`): paso 42 (mandar la lista de compra y
  confirmar la compra; sin diseñar, ver la segunda `### Escalón 3 — listas de compra`),
  paso 47 (agregar insumo + mínimo; diseñado, ver
  `### Diseño — paso 47 (2026-09-23, sesión 25): agregar insumo nuevo + mínimo a tener`),
  el paso a datos reales y el encendido de los crons (pasos 45-46, ver
  `### Preparación y corte (decisión 28)`), después la pausa de uso real (37) y
  los eventos de calendario (39b). En el corte también va
  `DELETE FROM turnos_eventos` (de `historial-de-turnos.md`). Falta además el
  `consultorio_id` de Dentista C (doc 3).
- **Portugués** (`idioma-portugues-switch.md`): próxima sesión, desde
  `**2b — Refrescar la auditoría.` en `## Escalones`. La verificación 0.1 es la
  misma que pide el 2b: hacerla una sola vez.
- **Datos de los dentistas** (`plan maestro de mejora/3-info-necesaria-del-dueno.md`,
  `## 5. Tanda única — todo lo que hay que preguntarles, de una sola vez (2026-09-20)`):
  destraba el paso a datos reales de stock, las FAQ, la obra social y el horario
  real de cada dentista.
- **`latest.md`** (duración custom), según lo que dé 0.3: la función A
  (duración distinta a la estándar) se aplica y se prueba como cualquier 🔧. La
  función B (reacomodar los turnos siguientes) espera la charla con los
  dentistas: `## Opciones válidas para la decisión 4 (a resolver con los dentistas reales)`.
- **Sueltos, sin plan**: el plan padre de la optimización está huérfano en
  `.claude/plans/ya-est-puesto-el-shiny-candy.md`; regularizarlo o descartarlo
  al cerrar `optimizacion-tokens-palanca-4.md`. Sacar la columna vestigial
  `en_espera_primera_respuesta` de `renegociaciones_activas` (limpieza trivial,
  sin apuro).

## Verificación del Omega

- Cada archivo con contenido de `today's plan/` (y de `plan maestro de mejora/`)
  aparece una vez en la tabla de resumen.
- Cada sección citada existe en su archivo (se busca por el título).
- Al terminar la Fase 5, `today's plan/` no tiene archivos vacíos ni planes
  terminados sin archivar.
