# Plan maestro de mejora — índice

> **Estado al 29/10 (la tabla de abajo es del 10/09 y está vieja).** Casi
> toda la carpeta quedó superada por lo construido: los items G, H, I, K y el
> bloqueo con cascada del documento 2 están hechos (temas 52, 41 y 39, plan
> "Horario por dentista", `Calcular tramos sin cubrir` en n8n); E pasó a
> `obra-social.md`; J sigue sin plan. El documento 3 lo reemplazó
> `cuestionario-clinica.md`. Falta confirmar si se cerró el retest de
> renegociación (`retest-renegociacion-pendientes.md`, `4-cancelar-desde-
> renegociacion-pruebas.md`); `Vencer renegociaciones` está activo desde el
> 09/09 y su tema 39 se cerró el 12/10. La carpeta **no se mueve a `Archivo/`
> todavía**: unos 48 archivos (notas de nodo, prompts, índices) la nombran, y
> moverla es trabajo del Plan Omega (`today's plan/plan-omega.md`, Fase 0).
> Estado completo: `today's plan/triage-pendientes-2026-10-29.md`.

Cruce de `resultados esperados/Comportamiento esperado del bot.md` (la foto del
"debería ser" completo del bot) contra los 3 prompts vivos (Cerebro, Asesor,
Renegociación). Los gaps que salieron se parten en 4 documentos hermanos, que
se trabajan **de a uno**: se cierra y confirma un documento antes de pasar al
siguiente. (Los documentos 1-3 nacieron del cruce spec ↔ prompt; el 4 se sumó
después, de un bug destapado probando.)

| # | Archivo | Qué contiene | Estado |
|---|---|---|---|
| 1 | `1-fixes-de-prompt.md` | Fixes que se resuelven solo con texto de prompt: A (Asesor, tratamiento en la agenda), B (Cerebro, pipeline "Consultar mis turnos"), C (Renegociación, dinámica de negociación), D (transversal, encuadre de cierre) | ✅ los 4 aplicados en las copias `.md` (08/09): C + D(Reneg) en Reneg. v5; A en Asesor v17; B + D(Cerebro) en Cerebro v30. Ninguno pegado en n8n todavía |
| 2 | `2-revision-de-sistema.md` | Registro de los 8 gaps que necesitan trabajo en n8n. Cada item se abre como plan separado. Orden de ataque **sin definir** (Dueño prioriza al cerrar los 3 docs); item K **decidido** (se acepta el vencimiento + suavizar la spec) | 🟡 escrito y ajustado (repaso 07/09) — a confirmar |
| 3 | `3-info-necesaria-del-dueno.md` | Lo que falta conseguir de Dueño y de los dentistas para desbloquear items del doc 2: datos duros pendientes (horarios por dentista, teléfonos, WhatsApp, especialidades, obra social), lista tentativa de FAQ (borrador de Claude), y confirmar completitud de la spec | 🟡 escrito — a confirmar; Dueño lleva las secciones 1 y 3 a los dentistas |
| 4 | `4-cancelar-desde-renegociacion.md` (+ `-proceso.md`) | El agente de Renegociación afirmaba "queda cancelado" sin poder cancelar (bug del 2026-09-08). Herramienta nueva `Call 'Cancelar turno (renegociación)'` + wrapper de 4 nodos + estado `cancelada` en `renegociaciones_activas` + guardrail de prompt (v6). Punteros al fix de enrutamiento (`fix-enrutamiento-renegociacion.md` / `renegociacion-vencida.md`), que no se rediseña acá | ✅ build (09/09): migración + wrapper `D13joDImr3hO0bnL` + tool en `qaIjHARdOqVI2nIt` + prompt v6, todo validado por MCP. Solo queda el retest → `4-cancelar-desde-renegociacion-pruebas.md` |
| 4· | `4-cancelar-desde-renegociacion-pruebas.md` | Los 7 casos de retest del doc 4, sacados a archivo aparte (2026-09-09) para correrlos en tanda con las pruebas de `renegociacion-vencida.md`. Casos 1-3 y 5 corribles ya; el 4 cruza con el barrido; el 6 ya está resuelto | ⬜ pendiente de correr (Dueño, por WhatsApp/Supabase) |

**Además, co-ubicados en esta carpeta (no son parte de los 4 documentos):**

- `renegociacion-vencida.md` (+ `-proceso.md`) — plan del **item K** del doc 2
  ("Vencimiento automático de renegociaciones abandonadas"). Movido acá el
  2026-09-09 para tener juntos los planes que tocan el cerebro de Renegociación;
  se trabaja por separado, con su propio ciclo. **Estado:** build **completo**
  (Parte A + Parte B + `fix-enrutamiento-renegociacion.md` aplicados el 08/09,
  validados por MCP; workflow `Vencer renegociaciones` `Lrwhqj6rgUkI7zDc`
  **activado** el 09/09). El espejo en `AI Agent(reintento)` del Cerebro **no
  aplica**: esa cadena de reintento está desconectada del flujo vivo. Solo queda
  el retest (2 tandas, dentro del propio archivo) y el cierre (notas + índice +
  archivar). **El retest se sigue desde `retest-renegociacion-pendientes.md`.**

- `retest-renegociacion-pendientes.md` — archivo de continuidad (2026-09-10).
  Guía paso a paso consolidada del retest que queda de renegociación: doc 4
  pruebas (`4-cancelar-desde-renegociacion-pruebas.md`) + `renegociacion-vencida.md`
  ("Verificación" del barrido V1–V9 + "Retest — Parte B"). Incluye lo ya probado
  el 09/10 (ruteo multi-turno + reagendo + cancelación end-to-end), cómo "cruzar
  ejecuciones", y **2 bugs del barrido `Vencer renegociaciones`** que Dueño
  encontró y arregló el 09/10: (1) `turno_id`/`cliente_id` string en
  `Call 'Cancelar turno'` → envuelto en `Number()` — arreglado; (2) operador del
  IF `¿Tiene conversación?` (era `boolean`, pasó a `Number()` + `number/notEmpty`)
  → **arreglado a medias, falta probar el caso `conversation_id` NULL** (V8) para
  ver si sigue yendo a la rama Telegram. Más el Calendar OAuth (bug conocido,
  aparte). **Estado:** falta casi todo el barrido, el guardrail del doc 4 (D2), y
  confirmar los casos de ruteo `vencida`/`cancelada`/off-topic. Se sigue de acá.

- `ruteo-renegociacion-multiturno.md` — **✅ CERRADO Y ARCHIVADO (2026-09-10)**
  en `Archivo/Renegociación de turno/planes/2026-09-10.md` (+ `-proceso.md`). Plan
  Opción B: revirtió la guardia de un solo pase del `If: ¿tiene renegociación
  activa?` del Cerebro (borró `Marcar renegociación como notificada`, dejó una
  sola condición `estado === 'pendiente'`) + prompt de Renegociación v7 (regla 9).
  Aplicado y verificado por MCP el 2026-09-09; **retest end-to-end de 8 escenarios
  OK el 2026-09-10**. Docs actualizados: notas de nodo 24/25 + nota 27 (nodo
  borrado), `index/index-Renegociación de turno.md`, `node-list-Renegociación de
  turno.md`. Con esto quedó desbloqueado (y en buena parte ya cubierto) el retest
  end-to-end del doc 4 sin trucos de SQL, y la Parte B de `renegociacion-vencida.md`.
  De rebote salió el bug del nodo `¿Tiene conversación?` del barrido
  `Vencer renegociaciones` (corregido por Dueño el mismo día) — pendiente formal
  del retest de `renegociacion-vencida.md`.

- `cobertura-parcial-bloqueo.md` (+ `-proceso.md`) — bug destapado el
  2026-09-11 probando la cascada "no atiendo este día": `Bloquear horario`
  (`pysarHA4RAN2DVit`) trata cualquier solapamiento parcial con un bloqueo
  existente como "ya bloqueado" y no inserta ni cascadea la parte del rango
  que sí estaba libre (caso real: Dentista A, bloqueo previo 00:00–09:00 del
  17/09, pidió el día completo, el turno de José a las 09:00 nunca se
  detectó). Fix: nodo de resta de intervalos (`Calcular tramos sin cubrir`)
  + `Insertar bloqueo` por tramo en vez de `generate_series` + contrato de
  respuesta explícito (`bloqueo_nuevo`/`bloqueo_parcial`) + prompt v18
  (pipeline 3, pasos 6-7). Sin relación con los 4 documentos originales, se
  co-ubica acá igual que `renegociacion-vencida.md`. **Estado:** plan escrito
  (2026-09-11), prompt v18 escrito en el repo; falta que Dueño aplique los
  nodos en n8n (modo profesor) y el retest.

## Origen

Ver el análisis completo de cobertura (spec → prompt, comportamiento por
comportamiento) en la conversación del 2026-09-07 que abrió esta carpeta.
Disparador puntual: Dueño probó "qué horario atienden los jueves y viernes" y
el bot pidió tratamiento/turno en vez de contestar el horario — ese caso ya
está resuelto aparte en el Cerebro v29 (`today's plan/faq-info-general-cerebro.md`).

El **documento 4** no salió de ese cruce sino del debugging del 2026-09-08: Dueño
le pidió al bot cancelar un turno, el bot dijo que sí y no canceló nada (una
renegociación `pendiente` vieja del retest de `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`
estaba secuestrando sus mensajes hacia el agente de Renegociación, que no tiene
herramienta de cancelación).
