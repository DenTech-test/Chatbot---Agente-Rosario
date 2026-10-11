# RETOMAR AQUÍ — hallazgos por tandas (estado al 2026-10-09)

> ## ⚠️ Cómo retomar — leer esto primero
>
> Cuando Dueño dice *"leé el handoff y sigamos"* (o *"sigamos con lo que
> falta"*), **este handoff es solo el índice**: dice qué falta y **dónde está
> el detalle completo**. Antes de proponer o explicar nada, **abrir el plan y
> leer las secciones indicadas abajo**. Ahí están los pasos exactos, la SQL
> probada, el código de los nodos y las pruebas. No trabajar con el resumen
> de este archivo. Dueño no va a nombrar el plan: lo tiene que encontrar el
> agente desde acá.
>
> **✅ (09/10) Crédito de OpenAI comprobado** (ejec. 12748, 20:31 UTC).
>
> **🎯 PRIORIDADES ACORDADAS EL 09/10 (fin de semana 10-11/10)** — Dueño quiere
> cerrar la etapa de arreglos y pasar a otras cosas (dashboard, guía de
> instalación, sistema ICM personal). Revisión del 09/10: de 41 temas, solo 2
> fueron roturas por cambios (20 y 21); el resto ya existía y salió al
> documentar, probar o revisar. El detalle de cada tema está en
> `today's plan/hallazgos-documentacion.md` (y del 10 al 13 en
> `hallazgos-auditoria-final.md`).
>
> **Prioridad 1 — lo que un paciente real puede ver (sábado):**
> 1. ✅ **Tanda 3** (temas 25, 35, 37, 28, 34) **+ Ronda 1 (P1, P2, P3, P5):**
>    publicadas y probadas (09/10). Ronda 1: Asesor v27 + Cerebro v36
>    publicados ~23:10 UTC con OK de Dueño; borrador 15/15, bandeja 16/16,
>    monitoreo de Codex 32 ✅; prueba real de Dueño por WhatsApp ✅. **La
>    documentación y el archivo del plan pasaron a prioridad 2 (pedido de
>    Dueño, 09/10).** Los cambios del repo de la tanda siguen **sin commit**
>    (commit con OK de Dueño). P4 va con el punto 3. Temas nuevos **42** y
>    **43** en `hallazgos-documentacion.md`.
> 2. **Tema 41 — decidido (11/10), falta el arreglo (M):** `Derivar a
>    dentista` avisa al dentista del paciente por WhatsApp con nombre y
>    motivo, y guarda el motivo en la conversación. El **tema 38** bajó a
>    prioridad 2 (decisión de Dueño, 11/10): se hace con el panel web, con la
>    opción b (detalle en el tema 38 de `hallazgos-documentacion.md`).
> 3. **▶️ (11/10) EN CURSO: plan `today's plan/tanda-renegociacion.md`
>    (L, con el tema 41 adentro), etapa 4 Probar: construido (Codex) y
>    validado (Sonnet) el 11/10; T1-T8c ✅ en borrador (T5c no
>    reproducible, anotado); el workflow nuevo `Avisar derivación a
>    dentista` ya está publicado solo; los otros 7 siguen en borrador.
>    Sigue T9-T11 → un OK para publicar los 7 → bandeja.** Leer el
>    encabezado del plan, "Resultados en borrador" y `## Próximos pasos`
>    (paso 4, con la preparación). D5/D6 ya no tenían doble confirmación (ejec.
>    12305-12341). Detalle de lo que entra:
>    **Tanda de Renegociación:** temas 39 (= tema 10 de auditoría final), 40,
>    11 (auditoría final) y la doble confirmación de Renegociación (D5, D6,
>    nota del tema 28), más P4 de la tanda 3 (promete
>    "te confirmo la dirección en un rato"), **más el tema 44 (🔴, nuevo
>    11/10): el aviso al paciente sale sin fecha ni hora porque el `content`
>    de `Call 'Renegociación de turno'` no es una expresión válida** (detalle
>    y arreglo en `hallazgos-documentacion.md`, tema 44).
> 4. **Dueño, antes del 15/10: subir el tope de gasto de OpenAI.** Hoy está en
>    US$20/mes con alertas en 3, 11 y 20 (escalón 0 de
>    `today's plan/reduccion-tokens-openai.md`, 29/09). Sirve para pruebas,
>    pero con pacientes reales cortaría el bot a mitad de mes (estimación del
>    plan: ~US$80-135/mes para esta clínica, sin medir con tráfico real).
>    Ajustar el tope con lo que se mida la primera semana de producción.
>
> **Gasto de OpenAI en pruebas (estimado 09/10):** ~US$3-4 para la prioridad 1
> (tanda 3, tema 41, Renegociación). Para gastar menos, correr las pruebas de
> cada tanda en una sola sentada, sin cortes de más de 30 min (el caché de
> OpenAI dura 30 min y ~90 % del gasto de pruebas es escribirlo).
>
> **Prioridad 2 — NO se borra, queda para el domingo o la semana que viene:**
> - **Documentar y archivar la tanda 3 + Ronda 1** (baja prioridad, pedido
>   de Dueño el 09/10). Codex, `workspace-write`, con el texto de
>   `encargos.md`, "Documentar": paso 6 de `## Próximos pasos` de
>   `today's plan/tanda-3-prompts.md` (notas de los dos `AI Agent`, `Esperar 2
>   segundos`, `HTTP Request`, `Loop Over Items`, `Call 'Consultar agenda
>   propia'`; `index/2-Paciente/Cerebro del agente.md`; filas de
>   `node-list-sistema.md`) **más la Ronda 1**: prompts v27/v36, `updatedAt`
>   publicados Asesor 2026-10-09T22:59:39.123Z y Cerebro
>   2026-10-09T22:59:40.249Z. Después: Claude revisa el `git diff`, corre
>   `check_datos.py`, marca ✅ los temas 25, 28, 34, 35 y 37 en hallazgos, suma
>   los dos patrones del paso 5 a `auditoria nocturna/patrones.md` y archiva
>   el plan en `Archivo/<flujo>/planes/`.
> - Tanda 4, crons de Stock (temas 21, 19, resto del 18, 14, mitades
>   pendientes del 16 y del 17): solo hace falta antes de prenderlos (paso 46
>   de `control-de-stock.md`).
> - Segunda clínica: temas 15, 32 y 14 (con el pase a producción).
> - Tema 38 (`modificado_por` mal escrito): con el panel web, opción b.
> - Pospuestos y baja prioridad: tema 3 (grounding, después del 15/10), 4
>   (con el plan de tokens), 30 (webhook viejo), 8 (preguntas sueltas a, b,
>   c, d, e, g), 13 de auditoría final (menores) y lo menor de `unaccent` del 31.
> - Caso 8 de los audios (`respuesta-rapida-dentista.md`, bloque de abajo).
> - Dueño: cambiar la contraseña de `claude_pruebas` (Supabase +
>   `config/pruebas.local.json`).
> - **Mods de Claude Code (al 11/10):** 1, 2, 3 y 4a ✅ con prueba real; 4b
>   (fila naranja "Claude Code:" con gasto, límite de 5 h en tiempo y reloj
>   del caché de Claude con aviso a los 5 min) construido, **falta la prueba
>   real tras reiniciar**; Dueño iba a mandar captura de un "caché: none" que
>   ve en pantalla (no sale del mod ni de ccstatusline). Sigue el mod 5. Todo
>   en `plan-mods.md` (raíz), `## Próximos pasos` pasos 8-9.
>
> **Después de la prioridad 1, lo que Dueño quiere encarar:** guía de
> instalación (**sí o sí este fin de semana**, plan `today's plan/manual-instalacion.md`),
> dashboard (panel web, memoria "panel central y estadísticas") y, por su
> cuenta, el sistema ICM personal (fuera de este proyecto).
>
> **▶️▶️▶️▶️▶️▶️▶️ (06/10, actualizado 08/10 noche) SEGUIR POR ACÁ: resolver los hallazgos abiertos, por tandas. Tandas 1 y 2 ✅; la 3 está en Probar (cortada por el crédito).**
> Dueño pidió (06/10) atacar los pendientes de `hallazgos-documentacion.md`
> antes que el caso 8 de los audios (que queda para más tarde, ver el bloque
> de abajo). Orden acordado, una tanda tras otra:
> 1. ✅ **Tanda 1 CERRADA (06/10, ~23:00 UTC)** — temas 23, 2, 36 ✅; 16 y 17
>    en parte (lo que falta va a la tanda 4). 6 workflows publicados con OK de
>    Dueño; borrador 11/11 + bandeja 10/10; monitoreo de Codex sin errores;
>    documentado y plan archivado en
>    `Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md`.
>    **Hallazgo nuevo, tema 37** (`hallazgos-documentacion.md`): el Asesor le
>    pasó a `Reagendar turno (dentista)` un `turno_id` inventado (282 en vez
>    de 150); va con la tanda 3, caso B11. Tema 27 confirmado (Sheets anda).
>    Base limpia (anestesia 79, guantes 324). Mensaje real de Dueño ✅ (23:44 UTC, como
>    paciente: agendó y canceló el turno 152, evento creado y borrado).
>    ✅ Commit hecho con OK de Dueño (06/10), sin push.
> 2. ✅ **Tanda 2 CERRADA (08/10, ~03:30 UTC)** — `modificado_por` en los 13
>    nodos que escriben `turnos` (8 workflows publicados con OK de Dueño);
>    tema 6 ya estaba arreglado; Ronda 1: el If `¿existe turno error previo?`
>    de los dos Agendar se caía con un turno `error` previo (preexistente,
>    arreglado). Borrador 13/13 + bandeja 16/16, monitoreo de Codex sin
>    errores, documentado, plan archivado en
>    `Archivo/Agendar turno/planes/2026-10-08-tanda-2-turnos-reales.md`.
>    Temas nuevos **38** (CHECK de `modificado_por` no frena nada; decisión
>    de Dueño + SQL), **39** (cron `Vencer renegociaciones` sin reintento) y
>    **40** (aviso del cron con fecha cruda) en `hallazgos-documentacion.md`.
>    Base limpia, stock igual al de partida. ✅ Commit hecho con OK de Dueño
>    (08/10), sin push.
>    ✅ Mensaje real de Dueño por WhatsApp (08/10, 22:06-22:10 UTC): turno
>    169 agendado y cancelado; eventos `creado` y `cambio_estado`→`cancelado`
>    con `origen = 'paciente'`, `modificado_por` vacío, ejecuciones en
>    `success`. Anotado en el plan archivado y en `pruebas/casos.md`.
>    De paso: el cron `Vencer renegociaciones` ya se puede probar con
>    `execute_workflow` manual (`pruebas/casos.md`, "Fuera de la corrida
>    automática"). Permisos: `mcp__n8n-nativo` permitido entero en
>    `.claude/settings.local.json`; solo `restore_workflow_version` pregunta.
> 3. **▶️ SIGUE: Tanda 3 — prompts. `today's plan/tanda-3-prompts.md`, etapa 4
>    (Probar). Borrador ✅ completo (08/10 + 09/10; T4e pasó 1 de 2, mensaje
>    ambiguo, anotado sin corregir). Cerebro v35 (+ envío en serie) y Asesor
>    v26 PUBLICADOS el 09/10 ~21:05 UTC con OK de Dueño.** Base limpia y stock
>    en 324/250/296/300; el dentista 36 quedó en el consultorio 1 para los
>    casos C. **Bandeja ✅ (09/10, base limpia, dentista 36 otra vez sin
>    consultorio). Falta:** monitoreo de Codex, prueba real de Dueño por WhatsApp, documentar
>    (próximo paso 6 del plan) y cerrar. Leer la
>    tabla "Contexto": al buscar las ejecuciones cambió el diagnóstico del 35
>    (sí derivó; lo que estuvo mal fue la respuesta), del 37 (la memoria del
>    chat perdió el resultado de la agenda) y del 28 (el orden de los mensajes
>    es del flujo del Cerebro y también afecta al paciente). Tema 41 nuevo en
>    hallazgos (`Derivar a dentista` solo pone una etiqueta; espera una
>    decisión de Dueño). Datos de prueba: cliente 35 y dentista 36; el número
>    de Dueño está en la **ficha paciente 13**.
> 4. Tanda 4 — crons de Stock: 21 + 19 + resto del 18, 14, y la otra mitad
>    del 17 (escritura en dos pasos).
> Después, con el pase a otras clínicas: 15 y 32; el 4 va con el plan de
> tokens; 30 sigue con prioridad baja; 8g fuera de la tanda 1.
> **Decisiones de Dueño (06/10):** publicar con un OK **por tanda** (se
> prueba todo en borrador, se muestran los resultados juntos y se publica
> junto). Tema 3 (grounding): queda apagado hasta después del 15/10,
> **pendiente de revisión** (`futuras mejoras/plan-verificar-grounding.md`,
> "Estado al 2026-10-06"). Tema 8f: sin problema (única credencial de
> Calendar). Tema 27: Dueño reconectó Google Sheets. Tema 9 de
> `hallazgos-auditoria-final.md` marcado ✅ (era parte del tema 1).
>
> **Otros pendientes vivos (rescatados del historial el 09/10; el detalle de
> cada uno está en el plan que se nombra, no acá):**
>
> | Qué falta | Dónde leerlo |
> |---|---|
> | Caso 8 (dos audios seguidos como dentista) y archivar el plan en `Archivo/recepción de mensajes/planes/2026-10-05.md` | `today's plan/respuesta-rapida-dentista.md`, fila **8** de `## Verificación` |
> | Hallazgo aparte de `armar-prompt.py` (no reemplaza "Dentista A-D") | `today's plan/reduccion-tokens-openai.md`, `#### Escalón 5`, bloque `**Hallazgo aparte**` |
> | Banco del Asesor `low` contra `high` (planificado, nada armado) y escalón 6 (banco de modelos baratos para el Cerebro; sumar Haiku 5.5 como candidato para Stock y Asesor) | `today's plan/modelo-por-agente.md`, `## Banco del Asesor: low contra high (planificado 2026-09-29, nada armado)`; `reduccion-tokens-openai.md`, `#### Escalón 6 — Banco de modelos baratos para el Cerebro (sumado 2026-10-01)` |
> | Auditoría nocturna: corrida real con Opus de día y registrar la tarea programada | `today's plan/auditoria-nocturna.md`, `## Estado (2026-10-02)` |
> | Pase a producción: trámites, integrador (falta que Twilio confirme por escrito los cargos de Meta), lecciones de agentkit (BSUID primero), piezas previas del manual | `today's plan/pase-a-produccion.md` (`## Próximos pasos`); `integrador-whatsapp.md` (`## Próximos pasos`); `lecciones-agentkit.md` (`## Próximos pasos`); `manual-instalacion.md` (`## Parte 0 — Lo que tiene que existir antes de la primera instalación`) |
> | Mensaje para los dentistas (hecho el 26/09; falta que Dueño lo mande) | `today's plan/plan maestro de mejora/3-info-necesaria-del-dueno.md`, `## 6. Versión final para mandar` |
> | Stock: paso 42 sin diseñar; retest de la lista de compra con datos reales | `today's plan/control-de-stock.md`, `### Escalón 3 — listas de compra` (Etapa 2) y bloque `🟡 Pendiente (2026-09-28)` de `### Diseño de nodos — paso 41` |
> | Skills del proyecto: sigue la etapa B (Dueño cuenta su flujo) | `today's plan/skills-del-proyecto.md`, `### Hoja de ruta del resto del plan (Dueño, 2026-09-28)` |
> | Portugués: arrancar por el escalón 2b | `today's plan/idioma-portugues-switch.md`, `## Escalones` |
> | Plan Omega (cerrar planes viejos) | `today's plan/plan-omega.md`, `## Fase 0` |
> | Plan de seguridad del sistema entero (anotado, sin diseñar) | `today's plan/defensa-de-seguridad.md`, `## Ampliación pedida (2026-09-29): plan de seguridad del sistema entero` |
>
> **Pendientes de Dueño (sueltos):** mail a license@n8n.io (antes de la
> clínica 2, texto en `manual-instalacion.md`); ver el disco del VPS en
> Easypanel/Hostinger; borrar `ZZ Sub prueba` en n8n (quedan además 4 filas de
> memoria `zz-prueba-e1b` que `db.py` no puede borrar); decidir el push a
> GitHub; re-clonar el repo en otras copias y cargar `SUPABASE_PROJECT_REF` en
> la nube; RLS desactivado en `n8n_chat_histories` (avisado, sin decidir). La
> credencial OAuth de Google Calendar está en modo Testing y vence sola: el
> arreglo de fondo va con el pase a producción.
>
> **Datos de prueba:** solo cliente 35 y dentista 36. El 36 **no tiene
> consultorio** (stock devuelve 0 insumos; para leer stock usar el 9; para
> escribir, preguntarle a Dueño). El número de Dueño está en la ficha
> **paciente 13**: antes de cualquier prueba con su número real, preguntarle
> en qué ficha está. El turno 114 (cliente 7) es de antes: no tocarlo.
> `ritmo_tratamientos` tiene una semilla de prueba y `proxima_compra` está en
> NULL.
>
> **Cómo se mantiene este archivo (desde el 09/10):** el bloque "SEGUIR POR
> ACÁ" se **reescribe**, no se apila. Lo que queda superado va a
> `pickup/handoff/archivo/` el mismo día, no se deja marcado como
> "(Anterior)". Tope: ~150 líneas. Historial completo hasta el 08/10 en
> `archivo/handoff-hasta-2026-10-08.md` (no se lee por defecto).
>
> **Si hay varias conversaciones en paralelo:** cada una agrega su propio
> bloque y vuelve a leer el archivo justo antes de editarlo. Nunca reescribir
> el archivo entero sin releerlo.
