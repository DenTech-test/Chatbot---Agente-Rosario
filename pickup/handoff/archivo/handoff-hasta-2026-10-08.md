# RETOMAR AQUÍ — control de stock (estado al cierre del 2026-09-23, sesiones 14 a 24)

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
> **✅ (09/10) Dueño cargó crédito en OpenAI** (se había quedado sin crédito
> el 08/10 a las 23:21 UTC). Antes de seguir con la tanda 3, comprobarlo con
> una ejecución que use el modelo.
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
> 1. **Tanda 3** (temas 25, 35, 37, 28, 34): terminar las pruebas en borrador,
>    publicar y hacer una prueba real por WhatsApp → `today's plan/tanda-3-prompts.md`,
>    sección "Corrida en borrador" (y punto 3 de abajo).
> 2. **Decisiones de Dueño + arreglo:** tema 41 (`Derivar a dentista` no avisa
>    a nadie: a quién y por dónde) y tema 38 (valor mal escrito en
>    `modificado_por`: rechazar el cambio o guardar sin ese dato y avisar).
> 3. **Tanda de Renegociación:** temas 39 (= tema 10 de auditoría final), 40,
>    11 (auditoría final) y la doble confirmación de Renegociación (D5, D6,
>    nota del tema 28).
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
> - Tanda 4, crons de Stock (temas 21, 19, resto del 18, 14, mitades
>   pendientes del 16 y del 17): solo hace falta antes de prenderlos (paso 46
>   de `control-de-stock.md`).
> - Segunda clínica: temas 15, 32 y 14 (con el pase a producción).
> - Pospuestos y baja prioridad: tema 3 (grounding, después del 15/10), 4
>   (con el plan de tokens), 30 (webhook viejo), 8 (preguntas sueltas a, b,
>   c, d, e, g), 13 de auditoría final (menores) y lo menor de `unaccent` del 31.
> - Caso 8 de los audios (`respuesta-rapida-dentista.md`, bloque de abajo).
> - Dueño: cambiar la contraseña de `claude_pruebas` (Supabase +
>   `config/pruebas.local.json`).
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
>    (Probar), corrida en borrador CORTADA el 08/10 23:21 UTC porque OpenAI se
>    quedó sin crédito** (afecta también al bot publicado). Cuando Dueño cargue
>    crédito: seguir por la sección "Corrida en borrador" del plan (qué pasó,
>    qué falta, ids y stock a devolver). Borradores del Cerebro (v35 + envío
>    en serie) y del Asesor (v26) construidos y validados, **sin publicar**.
>    Ojo: el borrador del Cerebro llama al Asesor **publicado**; el Asesor en
>    borrador se prueba llamándolo directo por ZZ. Leer la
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
> **(Anterior) ▶️▶️▶️▶️▶️▶️ (05/10, 4ª sesión, ~05:40 UTC) caso 8 (audios por WhatsApp) y cerrar el plan — POSPUESTO por Dueño el 06/10.**
> Plan: `today's plan/respuesta-rapida-dentista.md`, encabezado de estado
> (etapa 7) y fila **8** de la tabla de `## Verificación`.
> 1. **Primero, apenas se abra la sesión:** Dueño manda por WhatsApp, como
>    dentista, **dos audios seguidos** y anota la hora de llegada de cada
>    uno. Claude mira las ejecuciones de `Recepción anterior`
>    (`v0AU0ExcDt4flZK9`): `Buscar rol` → `dentista`, `Wait` ~6 s en cada una;
>    si llegaron a más de 6 s, dos respuestas correctas; si a menos, una sola
>    que responde a los dos. Ojo: el número de Dueño hoy está en la ficha
>    **paciente** 13; para esta prueba tiene que estar en una ficha dentista
>    (preguntarle en cuál antes).
> 2. Después: ✅ documentación de Codex (88.509 tokens) ya revisada por
>    Claude (`git diff` + `check_datos.py` OK, 05/10): nota nueva `08b-buscar-rol.md`,
>    notas 08-11 de `Recepción anterior`, `02-ai-agent.md` de Stock, índice y
>    node-list. Falta archivar el plan en
>    `Archivo/recepción de mensajes/planes/2026-10-05.md` (no tiene
>    `-proceso.md`); commit con OK de Dueño.
> **Hecho el 05/10 (4ª sesión):** `Recepción anterior` publicado (`Buscar
> rol` + `Wait` 6/10 s + tema 26 ✅); falla en la franja ciega ("y un par de
> guantes" dejó los guantes en 1) → ronda 1: **Stock v14** publicado
> (pregunta antes de un recuento raro o de un fragmento "y…"), R1-R5 ✅.
> Monitoreo de Codex sin errores en las dos tandas. Casos nuevos A13-A14 y
> C12-C15 en `pruebas/casos.md`; tema 26 ✅ en `hallazgos-documentacion.md`;
> lado dentista en `Comportamiento esperado del bot.md`. Base limpia.
> **Pendiente de Dueño:** se imprimió por error en la sesión la cadena de
> conexión de `claude_pruebas` (con contraseña); conviene cambiarla en
> Supabase y en `config/pruebas.local.json`.
> ✅ Commit de lo del 05/10 (4ª sesión) hecho con OK de Dueño, sin push. El
> plan sigue en `today's plan/` hasta el caso 8.
>
> **(Anterior) ▶️▶️▶️▶️▶️ (05/10, 3ª sesión) SEGUIR POR ACÁ: espera del dentista + tema 26.**
> Plan: `today's plan/respuesta-rapida-dentista.md`. El encabezado de estado
> dice la etapa: **1 Planificar ✅ (OK de Dueño), sigue 2 Construir** (Codex,
> M), con la skill `ciclo`. Encargo de 4 cambios en `Recepción anterior`
> (`v0AU0ExcDt4flZK9`, updatedAt 2026-10-02T21:00:22Z): `Buscar rol`, `Wait`
> 6/10 s, clave de `Leef buffer` y **tema 26** (`Verificar debounce` compara
> `body.id`: en la bandeja `source_id` llega `null` y el debounce no frenaba
> a nadie; ejec. 10127). Revisión de Codex del plan ya incorporada. Dueño
> dijo que me deja trabajando en el plan: seguir solo hasta donde haga falta
> su OK (**publicar**, que es necesario para los casos por bandeja; pedírselo
> después de probar el borrador con el caso 0). Commit de lo del 05/10 hecho
> (`7447ed8`); el plan y este handoff, sin commitear.
>
> **▶️▶️▶️▶️ (05/10, sesión corta; actualizado al cerrar la 2ª sesión del 05/10) SEGUIR POR ACÁ:**
> Próximo trabajo: **Dueño elige al abrir la sesión siguiente** (lo dijo el
> 05/10). Candidato: la espera del dentista (punto 4).
> 1. **Temas 20 + 22: ✅ CERRADOS (05/10).** Documentado (Codex, 80.599
>    tokens reales) y plan archivado con OK de Dueño en
>    `Archivo/Agendar turno/planes/2026-10-04-revalidar-superposicion.md`
>    (ruta puesta en los temas 20 y 22 de `hallazgos-documentacion.md` y en
>    `pruebas/casos.md`). No tenía `-proceso.md`.
>    Hecho el 05/10: monitor de Codex 6/6 ✅, 0 errores, sin uso real
>    ("Parte de monitoreo" del plan); "Decisión intencional" en
>    `auditoria nocturna/patrones.md`; R1/R2 → casos **D5/D6** de
>    `pruebas/casos.md` + nota de A3-A8 con el dentista real id 9 + corrida
>    del 04/10; temas 20 y 22 ✅ en hallazgos. Encabezado del plan al día.
>    Workflows del encargo: `Agendar turno` (`mzjO31ZGj9opz0d4`), `Agendar
>    turno (dentista)` (`2LPXRyLlHfLdU4lH`), `Reagendar turno`
>    (`ffX2QZ5G98mx0J4U`), `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`).
>    Base limpia.
>    **Consumo (05/10):** el monitor de Codex gastó ~77 mil tokens (medido,
>    en su log). Para documentar se estimó ~100-200 mil de Codex (leyendo
>    solo el nodo `Revalidar slot libre` de cada flujo, no el flujo entero) y
>    ~10-20 mil de Claude (revisar `git diff` + `check_datos.py`); hacerlo
>    Claude costaría ~60-100 mil de Claude. Por eso documenta Codex. Al
>    terminar, **anotar en el plan los tokens reales** que reporta Codex
>    (`tokens used` al final del log) para tener la medida.
> 1b. ✅ (05/10) Escalón 5 de tokens (`Consultar disponibilidad` con
>    `otros_dentistas_ids`, publicado 01/10) documentado por Codex (124.444
>    tokens). Revisados los 41 workflows contra n8n: no queda nada más sin
>    documentar. Sigue abierto el "Hallazgo aparte" de `armar-prompt.py`
>    (escalón 5 de `reduccion-tokens-openai.md`).
> 2. **Credencial de Google Calendar:** el 04/10 estaba desconectada ("needs
>    to be reconnected"): nadie podía agendar ni mover turnos. Dueño la
>    reconectó ~19:10 UTC y anduvo bien después. Es la OAuth en modo Testing
>    (vence sola); el arreglo de fondo va con el pase a producción.
> 3. **Tema 36 nuevo** (menor) en `hallazgos-documentacion.md`: tratamiento
>    inexistente → `Duración del tratamiento` sin filas → "error del sistema".
> 4. Después de documentar 20/22: la espera del dentista (punto 5 del bloque de
>    abajo, `respuesta-rapida-dentista.md`), tema 21 antes de prender crons,
>    tema 34. Verificado 04/10: anestesia (insumo 5) volvió a 79 ✅.
>    `ZZ Sub prueba` sigue en n8n (lo borra Dueño).
> 5. ✅ Commit hecho (05/10, OK de Dueño): documentación de 20/22, plan
>    archivado y este handoff. Sin push.
>
> **▶️▶️▶️ (04/10 ~00:45 UTC, cierre de sesión) bloque anterior (punto 5):**
> 1. ✅ **Tema 24 CERRADO (ronda 1).** Stock v13 + `contextoTemporal` desde
>    `Asesor dentista`, publicados juntos el 03/10 21:26 UTC (Stock
>    `f6d90694-…`, Asesor `0adcbe59-…`). R1-R5 ✅ (R5 "por diseño": sin turnos
>    por marcar, "vino Juan" va a agenda; el texto flojo quedó como tema 34),
>    monitoreo de Codex 9/9 ✅, documentación de Codex revisada, patrón 31,
>    casos C10-C11. Plan archivado:
>    `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`. Base limpia.
>    **Mensaje real de Dueño ✅** (22:47 UTC, `Stock` ejec. 11229): "hoy use
>    1 anestesia" con 94-96 pendientes → descontó directo (mov. 357, anestesia
>    79 → 78). Ese −1 queda (es un uso real de Dueño, no de prueba; si no lo
>    era, que lo diga y se devuelve por el bot). 94-96 siguen pendientes: decide
>    Dueño. De `respuesta-rapida-dentista.md`
>    queda solo la parte del `Wait` de 10 s.
> 2. ✅ **(04/10 ~00:35 UTC) E1b hecho: los sub-workflows ya se prueban en
>    borrador.** `ZZ Probar sub-workflow` (`nnW5koHzNnL3h356`, nunca se
>    publica) en `manual` corre el **borrador** del sub-workflow (verificado).
>    Probado con `Consultar stock` y el agente `Stock`. Reglas al día
>    (AGENTS.md "Escribir en n8n", skill `ciclo` etapa 4). Detalle y lo que
>    falta (Dueño borra `ZZ Sub prueba`; 4 filas de memoria `zz-prueba-e1b`
>    que `db.py` no puede borrar): `today's plan/pruebas-automaticas.md`,
>    `### E1b`, "Resultado". **Siguiente: la espera de 10 s del dentista**
>    (`respuesta-rapida-dentista.md`).
> 3. **Tema 30 (webhook viejo): hay que hacerlo, pero Dueño lo bajó de
>    prioridad (03/10):** primero otras cosas más importantes. No arrancar por
>    acá. Cuando toque: prueba de 3 pasos en `hallazgos-documentacion.md`,
>    tema 30, "Retomar aquí (03/10, noche)".
> 4. Todo commiteado al cierre del 04/10 (E1b, tema 35, handoff). Sin push.
> 5. **Al retomar: seguir con la espera de 10 s del dentista** (Dueño ya
>    eligió el orden: E1b ✅ y después esto). **(04/10) Decisión cambiada:
>    el dentista espera 6 s (no 0), el paciente 10 s; un solo `Wait` con
>    duración calculada, sin `If`.** Siguiente: paso 1 (verificar teléfono y
>    `$json`) y construir (M, Codex). Plan completo con nodos y
>    pruebas: `today's plan/respuesta-rapida-dentista.md` (lo pendiente es lo
>    del `Wait`; Stock v12/v13 ya está). Toca `Recepción anterior` (trigger
>    Webhook): se prueba en borrador con `execute_workflow` `manual`, no hace
>    falta `ZZ Probar sub-workflow`. Después: tema 34 (texto del Asesor,
>    menor); el tema 30 sigue con prioridad baja.
>    **Dato corregido:** el dentista de prueba 36 **no tiene consultorio**
>    (`consultorio_id` null): cualquier prueba de stock con él devuelve 0
>    insumos. Para lecturas de stock se usó el 9; para pruebas que escriben,
>    preguntarle a Dueño (o asignarle consultorio al 36 con `db.py`, con OK).
>    ✅ Turnos 94-96 marcados `atendido` (04/10, `db.py`, a pedido de Dueño;
>    sin consumo de stock). **Pendiente: devolver el −1 de anestesia (Dueño
>    decidió que no era uso real).** `db.py` no puede: `claude_pruebas` no
>    tiene permiso en `insumos` (se intentó, se deshizo con auditoría 1028).
>    El WhatsApp de Dueño (00:59 UTC) no lo hizo: su número está en la ficha
>    paciente 13 y contestó el Cerebro, que **inventó** "ya quedó anotada la
>    corrección" → **tema 35 nuevo** de `hallazgos-documentacion.md`. Dueño
>    lo corrige a mano en el SQL Editor (borrar mov. 357 + `stock_actual` 79);
>    al retomar, verificar que el insumo 5 esté en 79. Dueño borra
>    `ZZ Sub prueba` en n8n.
>
> **▶️▶️ AL ABRIR LA PRÓXIMA SESIÓN (cierre 03/10 ~03:35 UTC, tema 29 cerrado):**
> 1. ✅ **Limpieza hecha (revisado 03/10):** Dueño canceló el turno 131 por
>    WhatsApp (03:38 UTC). Ejec. 10728 de `Cancelar turno (dentista)` sin
>    errores: `sync_exitosa: true` (evento borrado del calendario), sin
>    Telegram "borralo a mano", y el aviso (`mensajes_historial` 2370) dice
>    "Dentista A tuvo que cancelar tu turno del miércoles 7 de octubre a las
>    11:00". Tema 29 verificado de punta a punta. Al cancelar quedaron
>    `modificado_por` en null y `updated_at` sin cambiar en `turnos`: es lo
>    que ya estaba pendiente en la memoria del panel ("completar
>    `modificado_por` en n8n"), no algo nuevo. Sigue vigente el turno 114
>    (cliente 7, dentista 9, mar 6/10 9:00): ya estaba de antes, no tocarlo.
> 2. **Fichas cruzadas (NO tocar, las maneja Dueño con su propia query):** el
>    número de Dueño está en el dentista id 9 ("Dentista A") y el paciente con el nombre de Dueño
>    (cliente 13) tiene el número real de Dentista A. **Nunca agendar ni avisar al
>    cliente 13 en pruebas**: el 03/10 un aviso de prueba le llegó a Dentista A.
>    Para pruebas, solo cliente 35 y dentista 36. **Actualizado 03/10 04:35
>    UTC:** el número de Dueño ahora entra como paciente (ficha 13); antes de
>    cualquier prueba con el número real, preguntarle en qué ficha está.
> 3. ✅ **(03/10, ~04:30 UTC) Tema 7 CERRADO** (Dueño eligió la opción A).
>    Cerebro v34 publicado: la v30 (pipeline 9 "Consultar mis turnos" +
>    encuadre de cierre) con el horario de los ejemplos corregido, y nodo
>    nuevo `Calcular día de la semana` en `Consultar mis turnos` (devuelve
>    `dia_semana` o `{ sin_turnos, mensaje }`; era el paso 3 pendiente de
>    `fix-fechas-dia-semana.md`). Repo y n8n vuelven a coincidir. Tamaño M,
>    Codex 1 min, revisor "Coincide" en la vuelta 1, 7/7 pruebas, 0 rondas;
>    casos nuevos A11 y A12 en `pruebas/casos.md`. Plan archivado en
>    `Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md`
>    (secciones "Medición" y "Aprender"). Mensaje real de Dueño por WhatsApp
>    como paciente ✅ (ejec. 10893/10894, 04:35 UTC: "cuando tengo turno?" →
>    `sin_turnos` → "Por ahora no tenés ningún turno agendado…"). Para esa
>    prueba Dueño pasó su número de la ficha dentista 9 a la ficha paciente
>    13 (a las 04:13 todavía era la 9 y fue bien ruteado al Asesor, ejec.
>    10814: no era un bug).
> 4. ✅ **(03/10, ~05:00 UTC) Decisión 7 aplicada con Dueño: Codex sigue
>    construyendo y suma etapas.** Ahora Codex: revisa el plan también en M,
>    valida lo que construye Claude, monitorea y documenta (Sonnet valida lo
>    de Codex y queda de reemplazo). Modelo de Codex `gpt-6.1-sol` (en
>    `~/.codex/config.toml`, respaldo `config.toml.bak-2026-10-03`; `gpt-5.5`
>    sale de Codex el 14/10), esfuerzo y sandbox por etapa en
>    `.claude/skills/ciclo/encargos.md`, "Cómo se lanza a Codex" (probado).
>    Al día: AGENTS.md ("Ciclo de trabajo" + historial), skill `ciclo`,
>    `readme-plans.md` (medición liviana) y `today's plan/ciclo-de-trabajo.md`,
>    decisión 7 ("Resultado" y "Ampliación").
>    **Siguiente trabajo:** el próximo tema real con los papeles nuevos
>    (candidato tema 24 de `hallazgos-documentacion.md`), comparando monitor y
>    documentación de Codex contra los de Sonnet (punto 7 de `## Próximos
>    pasos` de `ciclo-de-trabajo.md`).
> 5. ✅ **Commit hecho (03/10, ~05:10 UTC):** todo lo del 02/10 y 03/10
>    (ciclo de trabajo, skill `ciclo`, pruebas, auditoría nocturna, temas 1,
>    29, 31, 33 y 7, decisión 7). **Sin push:** el repo sigue adelante de
>    GitHub; el push lo decide Dueño.
> 6. **Estado al cortar (03/10, ~05:10 UTC):** n8n con todo publicado (Cerebro
>    v34, `Consultar mis turnos` con 3 nodos); base de prueba limpia (0 turnos
>    vivos de cliente 35 / dentista 36; queda el 114 de cliente 7, de antes).
>    El número de Dueño quedó en la ficha paciente 13. Pendientes de Dueño
>    sin cambios: mail a license@n8n.io, captura de Easypanel (RAM/CPU),
>    reconectar la credencial de Google Sheets (tema 27).
>
> **✅ (2026-10-03, ~04:00 UTC) Servidor medido y revisado.** Con las capturas
> de Easypanel: KVM 4 confirmado, tope de 1,5 GB por n8n, ~5 clínicas + DEV y
> después KVM 8 (`manual-instalacion.md`, `### 1.2 VPS + Easypanel` y `### 2.4`;
> decisión 6 de `pase-a-produccion.md`). Revisión de errores → temas 30-33 de
> `hallazgos-documentacion.md`, `## Agregado 2026-10-03: revisión del servidor`:
> - 30 (webhook del flujo viejo): **▶️ sigue mañana por acá.** Dueño borró una
>   dirección pero el registro sigue mostrándolo. El bot DenTech de Chatwoot
>   apunta a otro n8n (nube), no es la causa pero conviene borrarlo. La prueba
>   de 3 pasos para ubicar al que llama está en el tema 30, bloque
>   "Retomar aquí (03/10, noche)".
> - 31 ✅ permisos de las funciones de trigger (L, construyó Dueño, 5/5),
>   plan archivado en `Archivo/base de datos/planes/2026-10-03-permisos-funciones.md`.
> - 32 (índices) → va al esquema base (pieza 0.1 del manual).
> - 33 ✅ `If: ¿turno existe?` de Reagendar (dentista) convierte tipos (S, probado).
> - Tema 27: Dueño estaba reconectando la credencial de Google Sheets.
> Retención de ejecuciones decidida: 16 días (`EXECUTIONS_DATA_MAX_AGE=384`,
> en horas). Evolution sigue: Dueño lo usa para probar WhatsApp hasta el
> integrador. **Falta de Dueño:** el disco (Easypanel lo cobra; ver `df -h /`
> desde la terminal de un contenedor o el panel de Hostinger).
> Base de prueba limpia. Nada commiteado.
>
> **✅ (2026-10-02, noche) Escritura con borrador CERRADA.** Prueba repetida
> con borrador y publicada; `n8n-mcp` sin escritura (Claude y Codex); AGENTS.md,
> REFERENCES.md y el escalón 4 del plan al día (detalle en
> `today's plan/ciclo-de-trabajo.md`, "Repetido con borrador"). Dueño ya
> activó "MCP access" en todos los workflows, borró `ZZ Prueba Codex` y
> reinició Claude Code y Codex.
>
> **✅ (2026-10-02, noche) Escalón 5 del ciclo de trabajo CERRADO.**
> `pruebas/casos.md` armado (25 casos) y corrido como línea de base: 23 ✅ y
> 2 ❌, con la base limpia al terminar. Bloqueo de `n8n-mcp` confirmado (sin
> herramientas de escritura) y `n8n-nativo` lista los 68 workflows. Detalle
> debajo del punto 5 de `today's plan/ciclo-de-trabajo.md`, `## Próximos pasos`.
> Salieron 7 hallazgos: temas 23 a 29 de `today's plan/hallazgos-documentacion.md`,
> `## Agregado 2026-10-02: primera corrida de pruebas/casos.md`.
>
> **✅ Escalón 6 también cerrado:** skill `ciclo` en `.claude/skills/ciclo/`
> (detalle debajo del punto 6 del plan).
>
> **✅ (2026-10-03, madrugada) Piloto 1 de 3 CERRADO: tema 1** (turno que ya
> no está vigente → "problema del sistema"). Reproducido (ejec. 10349),
> arreglado en los 4 sub-workflows de Cancelar/Reagendar (construyó Codex),
> Cerebro v33 y Asesor v25, publicado con OK de Dueño, 12/12 pruebas, 0
> rondas. Plan archivado en `Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`
> (sección "Medición"). El Cerebro quedó **desfasado a propósito**: en n8n no
> está la v30 del repo y el `{{HORARIO}}` sale duplicado al armarlo (tema 7 de
> `hallazgos-documentacion.md`).
>
> **✅ (2026-10-03, ~03:00 UTC) Piloto 2 de 3 CERRADO: tema 29** (fecha cruda
> en los avisos). Tamaño L (4 workflows), construyó Codex en 2 min, revisor
> "Coincide" en la vuelta 1, 12/12 pruebas, 0 rondas. Publicados los 4 con OK
> de Dueño. Avisos ahora: "el martes 6 de octubre a las 11:00". De paso:
> "Responder turno ya pasado" (dentista y paciente) ya no da error, y la
> cadena de aviso del dentista tiene `onError` (no tira la respuesta). Plan
> archivado en `Archivo/asesor dentista/planes/2026-10-03-fecha-en-avisos.md`
> (sección "Medición"); patrón 27 nuevo en `auditoria nocturna/patrones.md`.
> Mensaje real de Dueño por WhatsApp como dentista ✅ (ejec. 10716, aviso
> "Hola Juan, Dentista A te agendó un turno para el miércoles 7 de octubre a las
> 11:00"). **Falta:** cancelar por el bot el turno 131 (Juan, dentista id 9,
> mié 7/10 11:00, con evento en el calendario de la ficha id 9) — Dueño lo
> cancela por WhatsApp. Ojo fichas: el número de Dueño está en el dentista
> id 9 ("Dentista A") y el paciente con el nombre de Dueño (cliente 13) tiene el número real de
> Dentista A → no usar cliente 13 en pruebas (un aviso le llegó a Dentista A el 03/10).
> Dueño las cambia con su propia query; no tocarlas.
>
> **✅ (2026-10-03) Alojamiento multi-clínica DECIDIDO + manual de
> instalación en borrador.** Dueño adoptó **"C con puertas"** después de
> pasarlo por el consejo (Taleb, Torvalds, Munger; unánime):
> - un VPS, **un n8n y un proyecto Supabase por clínica**;
> - Chatwoot y Redis compartidos, separados por cuenta y por base numerada;
> - se descartó el "todo compartido": en el sistema actual mezclaría datos
>   (memoria del chat por número de conversación, "Buscar paciente por nombre",
>   `turno_id` desde `$fromAI`, buffer de Redis por teléfono);
> - la decisión 9 (multi-clínica) **sale del plan del 15/10** y queda como
>   plan B ("A endurecida", con RLS + `SET LOCAL`).
>
> Detalle: `today's plan/pase-a-produccion.md`, `### 1. Un servidor, una
> instancia por clínica ("C con puertas")`. Fuentes y consejo:
> `pase-a-produccion-proceso.md`, `### 1. Un solo sistema compartido`.
>
> | Qué falta | Dónde leerlo |
> |---|---|
> | Dueño: mandar el mail a license@n8n.io (puerta antes de la clínica 2) | `manual-instalacion.md`, `### Texto del mail de la pieza 0.6 (lo manda Dueño desde la cuenta del producto)` |
> | ✅ (03/10) Captura de Easypanel recibida: KVM 4, tope de 1,5 GB por n8n | `manual-instalacion.md`, `### 1.2 VPS + Easypanel` |
> | Construir las piezas previas: esquema base SQL (no existe: está repartido entre planes), plantilla de credenciales con los mismos IDs, export de workflows | `today's plan/manual-instalacion.md`, `## Parte 0 — Lo que tiene que existir antes de la primera instalación` |
> | Confirmar los pasos ⚠ (importación por CLI de credenciales y workflows, límite de memoria, retención de ejecuciones) | `manual-instalacion.md`, `## Parte 2 — Alta de una clínica (se repite con cada una)` |
> | Validar el manual dando de alta la clínica actual (semana 3) | `pase-a-produccion.md`, `**Semana 3 (11/10 – ~15/10)` |
>
> **▶️ POR DÓNDE SEGUIR (03/10, ~05:00 UTC): temas 29 y 7 cerrados y decisión
> 7 aplicada; sigue el próximo tema con los papeles nuevos de Codex (punto 4
> del bloque de arriba).**
> **Antes (pedido de Dueño para el 04/10): cerrar el tema 30** (webhook viejo),
> con la prueba de 3 pasos de `hallazgos-documentacion.md`, tema 30, bloque
> "Retomar aquí (03/10, noche)".
> 1. ✅ **Fecha cruda en los avisos al paciente** (tema 29) — cerrado el 03/10
>    como piloto 2; plan en `Archivo/asesor dentista/planes/2026-10-03-fecha-en-avisos.md`.
> 2. ✅ (03/10, v34 publicada; ver punto 3 de arriba) **Prompt del Cerebro desfasado** → tema 7 de `hallazgos-documentacion.md`
>    (agregado del 02/10). En n8n está v29+v31+v32+v33; el repo tiene además la
>    v30 (pipeline 9 "Consultar mis turnos" + encuadre de cierre en Tono), nunca
>    subida, y al armarlo el `{{HORARIO}}` sale duplicado en "Ejemplos de
>    estilo" (líneas ~745-747 de `prompt de agentes/cerebro/prompt-cerebro.md`).
>    Decisión pendiente con Dueño: subir la v30 (corrigiendo el horario) o
>    sacarla del repo. Si se sube, es un cambio de prompt (M) con casos de
>    "Consultar mis turnos" (A5 de `pruebas/casos.md`). Cómo subir un prompt y
>    verificarlo: ver "Notas de la construcción" del plan archivado
>    `Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`.
> 3. Después: piloto 3 (candidato: tema 24, "hoy usé 2 anestesias" tomado
>    como cierre del día). Tras 3 trabajos M, aplicar la regla de la decisión 7
>    de `ciclo-de-trabajo.md`.
>
> **Estado al cerrar (03/10, ~02:15 UTC):** los 6 workflows del tema 1
> publicados; base de prueba limpia (0 turnos confirmados de los contactos de
> prueba); mensaje real por WhatsApp de Dueño OK (ejec. 10546-10548; quedó la
> pregunta "¿es ese el que querés cancelar?" de un turno del martes 6 a las 9,
> **no confirmar**). Nada commiteado (el repo sigue con lo del 02/10 sin
> commitear y 37+ commits adelante de GitHub).
>
> **(Historial 02/10)** escalón 7 (piloto) del mismo plan, con `/ciclo`.
> El tema 1 entra por la etapa 6: **antes hay que reproducir el bug**, porque
> en la corrida no apareció (ver la nota del escalón 5). Si no se reproduce,
> el piloto puede tomar el tema 23 (S) o el 24 (M) de `hallazgos-documentacion.md`.
> **Estado al cerrar la sesión del 02/10:** el escalón 7 **no arrancó**. No hay
> plan, no se tocó n8n y la base quedó limpia. Para reproducir el bug: dejarle
> a Juan (cliente 35) un turno vigente y pedirle al bot que cancele o reagende
> otro que no existe (paciente y dentista). Si aparece "error del sistema",
> mirar la ejecución de `Traer turno` (tema 1, sección "Dónde").
> **Dueño:** 1) reconectar la credencial de Google Sheets
> ("Google Sheets account - Agente {{CIUDAD}}") en n8n (tema 27); 2) el workflow `ZZ Prueba Codex (descartable)`
> sigue apareciendo **activo** en n8n (el 02/10 a las 21:00): borrarlo o
> archivarlo.
>
> **Pendientes:** push a GitHub más tarde (Dueño lo decide; repo 37+ commits
> adelante y lo del 02/10 sin commitear). El bloque de abajo queda como historial.
>
> **(Historial) AL REABRIR (2026-10-02, tarde): escritura con borrador.** Dueño
> pidió borrador también en DEV: `n8n-mcp` publica cada cambio al instante
> (desde n8n 2.39, y las llaves con permisos acotados son de Enterprise).
> Se pasa la escritura al **MCP propio de n8n** (`n8n-nativo`):
> `update_workflow` edita el borrador, `execute_workflow` en modo `manual`
> lo prueba y `publish_workflow` publica.
> - ✅ Activado en n8n; `ZZ Prueba Codex (descartable)` expuesto ("Workflows
>   exposed"; auto-expose apagado).
> - ✅ Claude Code: `n8n-nativo` en scope local (token fuera del repo), conectado.
>   En `.claude/settings.local.json`: deny para archivar, despublicar, data
>   tables y carpetas; ask para publish, execute y restore.
> - ✅ Codex: `[mcp_servers.n8n-nativo]` con `enabled_tools` (solo leer,
>   construir y validar); ve los workflows expuestos.
> - **Falta, Dueño:** en `~/.codex/config.toml`, `approval_mode = "approve"`
>   para `n8n-nativo` → `update_workflow` y `create_workflow_from_code`.
>   (El clasificador de permisos no me deja escribirlo a mí.)
> - **Falta, Claude, en orden:** 1) repetir la prueba del escalón 4 con
>   borrador: Codex edita, Claude prueba en `manual`, mira que la versión
>   publicada no cambió, publica con OK de Dueño; 2) sacar la escritura de
>   `n8n-mcp` (`DISABLED_TOOLS` en `.mcp.json` y en Codex; borrar los
>   `approve` de `n8n-mcp` en Codex) y dejarlo para leer/validar;
>   3) actualizar AGENTS.md ("Escribir en n8n", "Construir"), REFERENCES.md
>   y el escalón 4 del plan.
> - Primer token expuesto en el chat → reiniciado; el actual no lo está.
> - Respaldo de workflows en git: NO existe (está en `pase-a-produccion.md`,
>   lista de backups). Repo local 37 commits adelante de GitHub: preguntarle
>   a Dueño si se hace push.
>
> **▶️▶️ PRIMERO (2026-10-02): ciclo de trabajo.** Claude escribe en n8n
> por el MCP y todo trabajo sigue el "Ciclo de trabajo" de AGENTS.md (7
> etapas, tamaños S/M/L, Codex construye en M/L). Plan:
> `today's plan/ciclo-de-trabajo.md`, `## Próximos pasos`. **Hechos los
> escalones 0 a 4 (el 4 el 02/10: Codex lee y escribe en n8n; resultados
> debajo del escalón 4 del plan); sigue el 5.** Dueño: borrar a mano el
> workflow `ZZ Prueba Codex (descartable)`. Al arrancar:
> 1. Confirmar que el MCP de n8n expone `n8n_update_partial_workflow` y
>    `n8n_test_workflow`. Dueño ya editó `~/.claude.json` (verificado 02/10).
> 2. ✅ (02/10) `~/.codex/config.toml`: bloque `[mcp_servers.n8n-mcp]`
>    completo (URL y clave iguales a las de Claude, verificado sin
>    mostrarlas) y `codex mcp list` lo muestra `enabled`. Falta la prueba
>    real de lectura/escritura (escalón 4).
> 3. Escalón 4 (prueba de lectura + cambio chico de Codex), después 5
>    (`pruebas/casos.md` + corrida de base), 6 (skill `ciclo`), 7 (piloto) y
>    8 (monitoreo de producción).
> Nada de esto está commiteado todavía.
>
> **▶️ PRÓXIMA CONVERSACIÓN (actualizado el 2026-10-01): escalón 4 del plan
> de tokens ✅** (clasificador luna + Stock v11 + Asesor v24, 12 pruebas
> pasadas). Detalle al principio de `#### Escalón 4` en
> `today's plan/reduccion-tokens-openai.md`. En este orden:
> 0. ✅ (01/10) `If: ¿Es stock?` verificado por API: expresión original,
>    publicada (versión activa de las 17:45 UTC).
> 1. ✅ (01/10) Escalón 1b: acierto 31,4 % (el 01/10 no es una medida
>    limpia: hubo cambios de prompt y tandas de pruebas separadas). Escalón
>    1c ✅: la serie 5.6 solo permite caché de 30 min, no hay nada que
>    cambiar. Detalle debajo de `#### Escalón 1b` y `#### Escalón 1c` del
>    plan. **Sigue el escalón 5.**
> 2. ✅ (01/10) Documentación en `nodos/` de los escalones 0-4 (lote L12 de
>    `project status/node-list-sistema.md`). De paso: `Aviso tope` ya estaba
>    renombrado, y los prompts Asesor v24 y Stock v11 son iguales a n8n.
> 3. ✅ (01/10) Insumo de prueba "Implantes" borrado (insumo 15 y su único
>    movimiento).
> 4. ✅ (02/10) **Escalón 5 cerrado**: las 4 pruebas pasaron (las corrió
>    Claude por la bandeja de pruebas), los turnos 115-117 están borrados y
>    el 118 se canceló por el bot, con su evento de Calendar. Detalle al
>    principio de `#### Escalón 5`.
>    **Falta la documentación en `nodos/`** (5 notas + node-list) y decidir
>    el hallazgo de `armar-prompt.py` (no reemplaza "Dentista A-D"): bloques
>    `**Pendiente (02/10)**` y `**Hallazgo aparte**` del mismo escalón.
>
> **Nuevo (2026-10-01): respuesta rápida al dentista, plan listo, sin
> aplicar.** El dentista saltea la espera de 10 s de Recepción, y Stock v12
> aplica los ajustes claros sin preguntar "¿te resto…?". Agregar insumo y
> las acciones de agenda siguen confirmando. Plan:
> `today's plan/respuesta-rapida-dentista.md`, `## Próximos pasos` (el paso 1
> es de Claude: verificar el formato del teléfono en n8n).
>
> **Nuevo (2026-10-02): pruebas automáticas.** Claude prueba el bot sin
> WhatsApp (`scripts/probar.py`) y escribe en Supabase solo con
> `scripts/db.py` (auditado, tope 20 filas). Sigue: lista de casos y DEV.
> Plan: `today's plan/pruebas-automaticas.md`, sección `## Estado`.
> Después: banco del Asesor (low contra high), escalón 6.
>
> **Nuevo (2026-10-02): auditoría nocturna de n8n, armada, sin programar.**
> Lunes, miércoles y viernes a las 3:00 en la laptop. El script saca una foto
> de n8n, Opus y Codex la leen por separado, un verificador cruza los dos
> reportes, y el resultado llega a `auditoria nocturna/reportes/` con aviso a
> @auditorias_claudia_bot. Prueba rápida y Telegram ✅; Codex actualizado a
> 0.160 con `gpt-6-astra`. **Pendiente**: corrida real con Opus de día (el
> comando está ahí) y registrar la tarea programada. Plan: `today's
> plan/auditoria-nocturna.md`, sección `## Estado (2026-10-02)`. Sin
> commitear.
>
> **Nuevo (2026-10-01): Graphify + Obsidian evaluados, no se aplican.** Se
> queda la documentación actual (`nodos/` + `index/` + mapa de AGENTS.md):
> sin código en el proyecto, todo pasaría por IA, y sería una segunda fuente
> de verdad sin verificar. Sin pendientes; el porqué está en la memoria
> `project_graphify_obsidian_descartado`.
>
> **Nuevo (2026-10-01): Gentle AI + OpenRouter evaluados, no se aplican**
> (`today's plan/reduccion-tokens-openai.md`,
> `## Evaluación de Gentle AI (2026-10-01)`). Salieron dos pasos nuevos
> **antes del escalón 4**, en el plan de aplicación:
> `#### Escalón 1b — Medir el caché después del escalón 1 (sumado 2026-10-01)`
> (Dueño, en el panel de OpenAI) y
> `#### Escalón 1c — Investigar la retención larga del caché (sumado 2026-10-01)`
> (Claude). Si el 1b da un acierto cerca del 41 %, el 1c va antes del 4.
> También se sumó `#### Escalón 6 — Banco de modelos baratos para el Cerebro (sumado 2026-10-01)`
> (DeepSeek pago y otros contra Terra; primero se revisa la privacidad), va
> después del 4.
>
> **Estado anterior (2026-09-29), superado por el bloque de arriba: aplicar el plan
> de tokens.** Dueño decidió hacerlo ya, antes de seguir probando, para que
> las pruebas salgan más baratas. Detalle completo en
> `today's plan/reduccion-tokens-openai.md`,
> `## Plan de aplicación (revisado en modo plan, 2026-09-29)`, escalones 0 a
> 5 en modo profesor. **Escalones 0 a 3 ✅ (29/09); sigue el 4** (el Asesor
> deja de hacer de cartero). Estado de cada uno al principio de esa sección.
> El clasificador ganador es `gpt-5.6-luna` low (86/86): ver
> `today's plan/banco-clasificador-casos.md`, `## Resultados`. **Ojo para el
> escalón 4:** el clasificador necesita recibir `cierre_pendiente` además del
> último mensaje del bot (ver el cambio anotado al principio del escalón 3), y
> el prompt a usar es el de `## Workflow de prueba` de ese archivo.
> **Pendientes chicos:** 1) ✅ (01/10) documentar en `nodos/` los cambios de 0-2
> (credencial nueva en 6 nodos, `promptCacheKey` en 4, 5 nodos nuevos del
> tope en `Recepción anterior`) según la regla "Documentación de workflows" de
> AGENTS.md; 2) ✅ renombrar `Send a text message` → `Aviso tope` en
> `Recepción anterior` (Dueño); 3) ✅ (29/09) Dueño confirmó Asesor y
> Renegociación en `low` (`modelo-por-agente.md`, decisión 7). **Nuevo:
> banco del Asesor `low` contra `high`**, planificado y sin armar, va
> después del escalón 4: `today's plan/modelo-por-agente.md`,
> `## Banco del Asesor: low contra high (planificado 2026-09-29, nada armado)`,
> `### Pasos`. **Escalón 4 ✅ (01/10)**, ver el bloque de arriba. Lo de "Skills del
> proyecto" (debajo) queda para después: la etapa E (Jev) ya está aclarada y
> sigue la etapa B.
>
> **Estado anterior (al cierre del 2026-09-28):**
> "Skills del proyecto" quedó al día: la primera lista de Dueño (4) ya se
> evaluó el 28/09 (1 instalada, 2 descartadas, Headroom a la tanda de
> consumo). **Dueño decidió seguir por acá**, en 5 etapas: A) tanda de
> seguridad y reducción de tokens (con Headroom como servicio, no como
> skill); B) Dueño cuenta su flujo de trabajo; C) quién hace cada paso,
> Claude o Codex, con qué modelo y por qué; D) qué skill va en cada paso;
> E) cómo se integra "jev" (⚠️ confirmar qué es).
> - Detalle: `today's plan/skills-del-proyecto.md`,
>   `### Hoja de ruta del resto del plan (Dueño, 2026-09-28)`. **Etapa A,
>   parte de consumo, ✅ (28/09)**: lista de 20 evaluada, ninguna instalada,
>   5 de 6 mejoras sin instalar aplicadas (AGENTS.md, `## Ahorro de
>   contexto`); la mejora 2 queda pendiente. Detalle en
>   `### Etapa A — tanda de consumo evaluada (2026-09-28)`. **Seguridad de
>   la etapa A ✅ (29/09)**: Strix no se instala, queda en espera hasta DEV y
>   el panel web (`skills.md`, "Strix: por qué en espera"). Dueño pidió un
>   **plan de seguridad del sistema entero**, anotado sin diseñar en
>   `today's plan/defensa-de-seguridad.md`,
>   `## Ampliación pedida (2026-09-29): plan de seguridad del sistema entero`.
>   Sigue la etapa B. Cada skill sigue la regla de `skills.md` (evaluar → auditar
>   leyéndola entera fuera del repo → instalar solo la carpeta) y el
>   criterio de Dueño: **se instala solo lo que tenga un beneficio real para
>   este sistema**. Lo ya averiguado de Headroom está en `skills.md`,
>   `## Candidatas para evaluar (paso 7 del plan)`.
> - Etapa E ✅ (29/09): Jev es un clasificador para n8n, no una skill. Evaluado
>   en `today's plan/reduccion-tokens-openai.md`,
>   `## Jev como clasificador (evaluado 2026-09-29)`: no reemplaza al Cerebro;
>   es candidato para el clasificador de la palanca 1, con una prueba en
>   español antes de usarlo.
> - Si Dueño no quiere seguir con skills → volver al **orden de trabajo** de
>   acá abajo: el paso 2 (zona horaria) quedó **✅ cerrado el 28/09 a la
>   noche**; el siguiente es el **paso 3, reducir el gasto de OpenAI**.
>
> Desde esta sesión hay skills nuevas que se usan solas según el tema
> (`n8n-error-handling`, `n8n-subworkflows`, `n8n-agents`,
> `n8n-binary-and-data`, `supabase`, `supabase-postgres-best-practices`,
> `claude-automation-recommender`).
> **Antes de seguir una de estas skills, leer en `skills.md` la sección
> `### Lo que no se aplica de estas skills (manda el proyecto)`**: están
> escritas para editar n8n con el MCP, y acá el MCP es de solo lectura y se
> trabaja en modo profesor.
>
> **📌 ORDEN DE TRABAJO (decidido por Dueño el 2026-09-26) — manda sobre
> cualquier otro "próximo paso" de este archivo.** Se hace en este orden:
>
> | # | Qué | Dónde leerlo |
> |---|---|---|
> | 1 | **Stock, paso 47** (agregar insumo nuevo por WhatsApp + `stock_minimo`) — **✅ COMPLETO (28/09)**: los 7 cambios aplicados y publicados, prompt Stock llegó a **v10** (v9 de Opus tras la prueba 1; v10 tras un hallazgo real de Dueño en la prueba 2: el mínimo usaba "por debajo" en vez de "menor o igual", corregido en el prompt y en las 2 queries de n8n), las 5 pruebas pasaron y la base quedó restaurada. Sigue el **paso 2 de este orden** (zona horaria) | `today's plan/control-de-stock.md`, decisión **36**, `### Diseño — paso 47` y `##### ✅ Pruebas 2 a 5 CERRADAS (2026-09-28)` (al final de `#### Pruebas del paso 47`, tiene el detalle completo de las 5 pruebas y el hallazgo del mínimo) |
> | 2 | **Zona horaria — ✅ CERRADA Y ARCHIVADA (28/09)**: la prueba de bloqueos pasó a las 22:44 (ejec. 9729, con la base ya en el 29/09 apareció el bloqueo del 28/09); notas de los 5 nodos actualizadas; plan archivado. Lo único que queda (las variables `GENERIC_TIMEZONE`/`TZ` de la instancia) pasó al servidor nuevo del pase a producción. Sigue el **paso 3** | `Archivo/Reagendar turno/planes/2026-09-28.md`, `## Próximos pasos` |
> | 3 | **Reducir el gasto de OpenAI — PLAN APROBADO el 29/09, se aplica YA (antes de seguir probando).** Medido: ~34 mil tokens de entrada por mensaje de stock y caché al 41 %. 6 escalones: 0) tope de gasto en OpenAI y cuenta de OpenRouter (Dueño); 1) `promptCacheKey` por agente; 2) tope de 40 respuestas por hora; 3) banco de 4 clasificadores; 4) el Asesor deja de hacer de cartero; 5) disponibilidad de varios dentistas en una llamada. Regla de Dueño: primero el resultado, después el costo. **Arrancar por el escalón 0** | `today's plan/reduccion-tokens-openai.md`, `## Palancas recomendadas, en orden` y `## Próximos pasos (si Dueño aprueba)` |
> | 4 | **Juntar en un solo mensaje todo lo que hay que preguntarles a los dentistas**, para mandarlo **el 26 o el 27/09** y tener las respuestas la semana del 28/09. Con eso se piensa el pase a producción | **Hecho el 26/09, falta que Dueño lo mande**: en `today's plan/plan maestro de mejora/3-info-necesaria-del-dueno.md`, `## 6. Versión final para mandar`, que es el único lugar con todo lo que hay que preguntarles o pedirles (decisión de Dueño). Tiene tres mensajes: stock; clínica, preguntas frecuentes y cirugías; y lo que tienen que hacer para el pase a producción (línea nueva, contrato de datos, Chatwoot; los trámites de Meta no, van por el integrador). Además, un anexo con una fila por pregunta para armar un cuestionario con Claude Design (próximo paso posible). Cuando lleguen las respuestas, se cargan (sección `## Próximos pasos` de ese archivo) y se usan para el pase a producción |
>
> El paso 42 de stock, los hallazgos, el portugués y el ciclo automático
> quedan **después** de estos 4. (El L10 de documentación ya está hecho, 28/09.)
>
> **🚀 PASE A PRODUCCIÓN — meta ~15/10 (planificado 2026-09-25, nada
> aplicado).** Al ~15/10: sistema preparado para varias clínicas **y la
> clínica actual en producción** con pacientes reales. Después, cada clínica
> nueva en 2 semanas como máximo. **Lo más urgente**: que la clínica actual
> saque la línea nueva y que nosotros abramos la cuenta del integrador. Desde
> el 26/09 la clínica **no hace trámites de Meta**: los hacemos nosotros con
> el integrador, que pagamos nosotros.
>
> | Qué falta | Dónde leerlo | Archivos extra |
> |---|---|---|
> | Trámites de la clínica actual + trámites del producto (el primero es el dominio) + arreglos bloqueantes | `today's plan/pase-a-produccion.md`, secciones `## Etapas (clínica actual en producción al ~15/10)` y `## Próximos pasos` | Bitácora: `pase-a-produccion-proceso.md` |
> | **Integrador de WhatsApp** (2026-09-26): está decidido usar un integrador que pagamos nosotros, y la decisión 2 del pase a producción ya está corregida. Falta elegir cuál: la recomendación es Twilio para arrancar y 360dialog desde 7 sillas. Resuelto el 26/09: la cuenta de Meta es de cada clínica, que la crea en una llamada de 15 minutos con nosotros, y la factura nos llega a nosotros. Falta que Twilio confirme por escrito que los cargos de Meta no van a la clínica y qué ve la clínica en el panel de Meta | `today's plan/integrador-whatsapp.md`, `## Recomendación`, `## Qué cambia en otros documentos` y `## Próximos pasos` | Bitácora: `integrador-whatsapp-proceso.md`; tabla comparativa en `Mapa de proyecto/comparacion-integradores-whatsapp.md` |
> | **Lecciones del repo `whatsapp-agentkit`** (2026-09-29, **para que Dueño lo revise**, nada aplicado). No se enchufa el repo: se replican en n8n 7 cosas que hace mejor. Antes del 15/10: (1) relevar los pacientes sin teléfono (BSUID), que es solo lectura y va primero porque puede cambiar prioridades; (2) firma del webhook + descartar repetidos + liberar si falla el envío; (3) aviso al paciente si falla el modelo. Zernio queda de reserva en integradores | `today's plan/lecciones-agentkit.md`, `## Alcance`, `## Decisiones (con el porqué)` y `## Próximos pasos`; BSUID en `### 5. Relevar el impacto de los pacientes sin teléfono (BSUID)`; firma en `today's plan/pase-a-produccion.md`, `### 8. Seguridad` | Bitácora: `lecciones-agentkit-proceso.md` |
>
> **Plan (fuente de verdad):** `today's plan/control-de-stock.md`
>
> | Qué falta | Dónde leerlo en el plan | Archivos extra |
> |---|---|---|
> | **Paso 42** (enviar la lista de compra y confirmar la compra), todavía sin diseñar | Sección `### Escalón 3 — listas de compra` de la **Etapa 2** (la segunda vez que aparece; la primera es del plan viejo). Ya anotado para el 42: correr `proxima_compra` al confirmar y decidir qué pasa si nadie confirma (al final de la sección del paso 41) | — |
> | **Retest de "Generar lista de compras" con datos reales** (2026-09-28): Dueño la corrió con `consultorio_id = 1` sin nada cargado y no trajo lista — no es bug, `proxima_compra`/`dias_entre_compras` del Consultorio 1 siguen en `NULL`, así que no hay nada que comprar. Ya está cerrada la prueba con datos sintéticos (23/09); falta correrla con un día de compra real y el inventario real, o sea que depende del corte a datos reales (Fase B) | Bloque `🟡 Pendiente (2026-09-28)` justo debajo del cierre `✅ CERRADO (2026-09-23, sesión 24)` de la sección `### Diseño de nodos — paso 41` | — |
>
> **Paso 47 ✅ completo (28/09)**, ver la fila 1 del orden de trabajo arriba.
>
> No queda ninguna otra tanda independiente de stock pendiente de esta
> cascada — ver los cierres de sesión 24 más abajo.
>
> **Cerrado (sesión 24, 2026-09-23): paso 41 (lista de compra) y paso 39c
> prueba 5 (caso del día 1)** — los dos probados y verificados. Detalle en la
> entrada de sesión más abajo. Nada pendiente de ninguno de los dos.
>
> **Cerrado (sesión 22, 2026-09-23): paso 34d, elegir el insumo por lista, no
> por texto** — 5/5 probado por WhatsApp. Detalle en la entrada de sesión más
> abajo. Nada pendiente de esto.
>
> **Cerrado (sesión 23, 2026-09-23): paso 40b, prueba extra con
> `proxima_compra` real** — rojo, naranja real y gris confirmados por Dueño
> en la planilla. Detalle en `today's plan/control-de-stock.md`, sección
> `### Diseño — paso 40b`, bloque "✅ CERRADO (2026-09-23, sesión 23)". Nada
> pendiente de esto.
>
> **Skills del proyecto (abierto 2026-09-28) — Dueño pidió seguir con esto
> en la próxima conversación.** Sumar skills al proyecto y ordenar cuándo se
> usa cada una. Hecho el 28/09: Council of High Intelligence elegido,
> auditado, instalado en `.claude/skills/council/` + `.claude/agents/`
> (se llama con `/council` o "pasalo por el consejo"), Codex arreglado
> (`gpt-5.5`) y primera prueba real OK.
>
> | Qué falta | Dónde leerlo | Archivos extra |
> |---|---|---|
> | **Por dónde seguir:** pasos 5 y 6 ✅ (28/09: modos del consejo en la decisión 6; `skills.md` creado). Paso 7 en curso: 7 skills auditadas e instaladas el 28/09 (4 de n8n + 2 de Supabase, sin sus hooks ni MCP, + Claude Code Setup de la lista de Dueño); claude-mem y Task Observer descartadas. Sigue la hoja de ruta A a E (A: tanda de seguridad y consumo, con Headroom) | `today's plan/skills-del-proyecto.md`, `### Hoja de ruta del resto del plan (Dueño, 2026-09-28)`; qué no aplica de las skills nuevas en `skills.md`, `### Lo que no se aplica de estas skills (manda el proyecto)` | Bitácora: `today's plan/skills-del-proyecto-proceso.md` |
> | Pregunta abierta para Dueño: ¿arma la planilla de tiempo y cuota por nodo que sugirió el consejo? | `today's plan/skills-del-proyecto.md`, `### Prueba real del consejo (2026-09-28)` | — | Bitácora: `today's plan/skills-del-proyecto-proceso.md` |
>
> **Forma de trabajo — DECIDIDO (2026-09-28): manual hasta tener DEV.**
> Dueño adoptó el veredicto del consejo: se sigue en modo manual (MCP de n8n
> en solo lectura) y el ciclo automático arranca recién cuando exista el
> entorno DEV, con el piloto sobre DEV. Nada que hacer hasta entonces.
>
> | Qué falta | Dónde leerlo | Archivos extra |
> |---|---|---|
> | Cuando exista DEV: contestar las 3 preguntas y hacer E1 a E3 sobre DEV | `futuras mejoras/ciclo-automatico-de-trabajo.md`, secciones `## Decisión de Dueño (2026-09-28)`, `## Decisiones que quedan para Dueño` y `## Escalones de adopción` | Veredicto del consejo: `today's plan/skills-del-proyecto.md`, `### Prueba real del consejo (2026-09-28)` |
>
> **Portugués (era la próxima sesión del 24/09; el orden del 26/09 lo deja
> después).** Switch de idioma. Plan actualizado el 23/09 con stock ya terminado (decisiones 6 a 10:
> Stock entra solo en la conversación, {{NOMBRE_CLINICA}} habla portugués, 2 perillas en
> vez de 4, pruebas con el socio en los dos roles).
>
> | Qué falta | Dónde leerlo | Archivos extra |
> |---|---|---|
> | **Arrancar por el escalón 2b** (refrescar la auditoría del Asesor y Stock, y comparar `prompt-cerebro.md` con n8n), y seguir sin pausa con el 3 (bloques PT-BR de los 4 agentes) y el 4 (aplicar en `es-AR`) | `today's plan/idioma-portugues-switch.md`, sección `## Escalones`, desde `**2b — Refrescar la auditoría.` | Decisiones en `### Decisiones nuevas (2026-09-23, sesión de planificación con stock ya terminado)`; SQL de insumos en `### Base de datos`; bitácora en `idioma-portugues-switch-proceso.md`, `## Decisiones 6 a 10 (2026-09-23)` |
>
> **Documentar todos los flujos — ✅ OPERACIÓN CERRADA (2026-09-28).**
> Todos los workflows vivos están documentados, Stock incluido (L10a/b/c,
> 15 workflows, decisión de Dueño del 28/09: sin esperar el paso 42). El L11
> puso al día 6 workflows que habían cambiado (Asesor v23, zona horaria del
> 26/09). Auditoría de Opus: "pasa con correcciones", aplicadas en el L11b. De
> acá en adelante es solo mantenimiento (regla de AGENTS.md, "Documentación de
> workflows"): lo que construya el paso 42 se documenta al cerrarlo. Registro en
> `project status/node-list-sistema.md`; mapa en `index/_sistema.md`.
>
> **Hallazgos del sistema real (2026-09-24 y 2026-09-28, nada aplicado):** al
> documentar aparecieron problemas de producción. **Urgente: cancelar o
> reagendar del lado paciente y dentista contestan "error del sistema" si el
> turno no existe** (tema 1). **Nuevo del 28/09, corto y antes del primer turno
> real: `Reagendar turno` (paciente) perdió el cruce por consultorio compartido**
> (tema 20). **Antes de prender los crons de Stock (paso 46)**: `Enviar recuento`
> falla siempre por un nombre de nodo equivocado (tema 21) y ningún cron avisa
> si falla (tema 19). También: Stock para varias clínicas (temas 14-15),
> planilla y `Ajustar stock` (16-17), grounding del Cerebro apagado,
> `reasoningEffort`, `modificado_por`, prompts y 8 preguntas cortas.
>
> | Qué falta | Dónde leerlo | Archivos extra |
> |---|---|---|
> | Tema 20 (+22) primero; después tema 1 (incluye los 2 clones del dentista) y 2 (mismo patrón, modo profesor); decisiones de los temas 3 y 7 y las preguntas del 8; temas 14-19 y 21 según `5b` | `today's plan/hallazgos-documentacion.md`, secciones `## Temas, por urgencia`, `## Agregado 2026-09-28: Stock (lotes L10a, L10b y L10c)`, `## Agregado 2026-09-28: puesta al día (lote L11)`, `## Agregado 2026-09-28: auditoría de Opus de L10-L11` y `## Próximos pasos` | Temas 4-6 viven en `reduccion-tokens-openai.md`, `historial-de-turnos.md` y la zona horaria (tema 6, ✅ cerrado el 28/09); evidencia por nodo en "A confirmar con Dueño" del node-list |
>
> **Hallazgos de la auditoría final (2026-09-25, nada aplicado):** plan propio,
> continuación del anterior. "Vencer renegociaciones" puede dejar renegociaciones
> vencidas sin avisar al paciente (va **después** del tema 1 de arriba). La tool
> de reagendar de Renegociación tiene la descripción del Cerebro. Los cron no
> avisan si fallan. Menores: el hook de pre-commit tiene huecos (se refuerza y se
> tapan 4 archivos viejos) y hay 2 pruebas de renegociación sin correr (V8 y
> 2.C). Frase: *"leé el handoff y arranquemos con los hallazgos de la auditoría
> final"*. No es para la sesión siguiente: se hace cuando Dueño lo elija.
>
> | Qué falta | Dónde leerlo | Archivos extra |
> |---|---|---|
> | Temas 10 a 13, en el orden de `## Próximos pasos` (el 9 va con el tema 1 de `hallazgos-documentacion.md`) | `today's plan/hallazgos-auditoria-final.md`, secciones `## Temas, por urgencia`, `## Próximos pasos` y `## Verificación` | Pruebas V8 y 2.C en `today's plan/plan maestro de mejora/retest-renegociacion-pendientes.md`; bitácora en `hallazgos-auditoria-final-proceso.md` |
>
> **Datos de la clínica como marcadores (2026-09-24, hecho y subido):** el repo
> ya no tiene datos reales (personas, clínica, hosts): se limpió también el
> historial de git y se hizo push forzado. Reglas en AGENTS.md, sección
> `## Datos de la clínica (nunca valores reales en el repo)`; valores reales solo
> en `config/datos-clinica.local.md` (fuera de git); hook de pre-commit activo;
> prompts para pegar en n8n con `python scripts/armar-prompt.py "<prompt>.md"`.
> Pendiente del dueño: re-clonar el repo en cualquier otra copia (otra PC, cloud)
> y cargar `SUPABASE_PROJECT_REF` en el environment de la nube. El MCP de
> Supabase local sigue con timeout (ya pasaba antes); usar el conector de
> claude.ai.
>
> **Plan Omega (cerrar planes viejos, 2026-09-23):** inventario de todo lo
> abierto en `today's plan/` con qué le falta a cada plan y dónde está el
> detalle. Se retoma desde `today's plan/plan-omega.md`, sección `## Fase 0`.
> La verificación 0.1 del Omega es la misma que el escalón 2b de portugués:
> se hace una sola vez.
>
> **Zona horaria ✅ cerrada y archivada (2026-09-28).** Ver la fila 2 del
> orden de trabajo arriba. Plan en
> `Archivo/Reagendar turno/planes/2026-09-28.md`.
>
> Aparte, sin decidir: Supabase avisa que `n8n_chat_histories` tiene RLS
> desactivado. Dueño está avisado y no se tocó.
>
> **Reducir el gasto de OpenAI (2026-09-24, evaluación aprobada, nada
> aplicado).** Va **último** en el orden que eligió Dueño: documentación →
> zona horaria → paso 47 de stock → esto. Lo más importante: no hace falta un
> enrutador con IA para pacientes, porque ya se rutea por código. El gasto
> está en que cada mensaje de stock pasa por el Asesor, que solo contesta
> `DERIVAR_STOCK`, y además el Cerebro sigue sin `reasoningEffort: low`.
>
> | Qué falta | Dónde leerlo | Archivos extra |
> |---|---|---|
> | ✅ Números de Usage pasados (29/09). La palanca 2 quedó descartada. **Reemplazado por el plan aprobado del 29/09**: escalones 0 a 5 | `today's plan/reduccion-tokens-openai.md`, `## Plan de aplicación (revisado en modo plan, 2026-09-29)` | Antecedente: `optimizacion-tokens-palanca-4.md` (recorte de prompts del 07/09, dio 2-6 %) |
>
> **Otros temas (no stock):** el portugués ya no se retoma desde el handoff
> archivado: se retoma desde el plan (fila de arriba). El archivado
> (`pickup/handoff/archivo/handoff-hasta-2026-09-20.md`, entrada "sesión 2")
> queda como historial.
> *"leé el handoff para el historial de turnos"* → el plan
> `today's plan/historial-de-turnos.md`.
>
> Las entradas de sesión de más abajo son historial. Solo hace falta
> abrirlas si se pregunta explícitamente por el detalle de una.
>
> **Estado de la base de prueba** (no está en el plan, se usa para probar):
> turnos 97-101 con fecha 2026-09-21, sirven para cierre y barrido hasta el
> 24/09; después hay que re-fecharlos con `UPDATE`. `ritmo_tratamientos`
> tiene una semilla de prueba (20 tratamientos por semana) y
> `proxima_compra` está en NULL.
>
> **Si hay varias conversaciones en paralelo** (pasó el 2026-09-23, sesiones
> 15 a 17): cada una agrega **su propia fila** a la tabla y **su propio
> bloque** abajo, y vuelve a leer el archivo justo antes de editarlo. Nunca
> reescribir el archivo entero ni renumerar decisiones o pasos sin antes
> buscar el número más alto en el plan.

## Nuevo (2026-09-23): zona horaria de los flujos — plan `zona-horaria.md`

**Plan (archivado el 28/09):** `Archivo/Reagendar turno/planes/2026-09-28.md`
y su `-proceso.md`.

Qué pasó: Dueño preguntó si había que pasar los flujos de Nueva York a Buenos
Aires. Se revisaron los 39 workflows del sistema activo. Dos problemas: (1) la
instancia de n8n está en Nueva York (confirmado con la ejecución 9346, hora
`-04:00`), lo que correría 1-2 horas los 3 crons que hoy están apagados; (2)
la base está en UTC y 5 consultas comparan turnos contra "ahora" sin pasar a
hora {{CIUDAD}} — esto sí falla hoy. Dueño eligió cambiar la zona de toda la
instancia (Easypanel) en vez de workflow por workflow. El plan tuvo una
segunda pasada de revisión que corrigió 7 errores de la primera versión
(listados al final del plan). Nada tocado en n8n ni en la base (solo
lecturas).

## Cerrado (2026-09-23, sesión 24): paso 41 (lista de compra) y paso 39c prueba 5 (caso del día 1)

**Paso 41** (sección `### Diseño de nodos — paso 41` en el plan): Dueño armó
el sub-workflow `Generar lista de compra` y el cron `Generar listas de
compra`. Prueba: `proxima_compra` = mañana y `dias_entre_compras = 7` en el
consultorio 1, guantes en 30, silano en 0. Dueño corrió primero el
sub-workflow suelto y después el cron completo — la segunda corrida venció
las listas de la primera y generó las definitivas, que es el comportamiento
esperado del diseño (no un bug). Resultado verificado contra la base: lista
con proveedor 1 → 1 caja de guantes; lista sin proveedor → 1 frasco de
adhesivo y 1 de silano, igual que la cuenta a mano. Base restaurada.

**Paso 39c, prueba 5** (sección `### Diseño de nodos — paso 39c`, bloque
`#### Pruebas del paso 39c`): se forzó el caso del día 1 cambiando a mano
`Meses a sincronizar` para que siempre sincronice el mes actual y el
anterior, y se disparó el sub-workflow `Sincronizar pantalla de stock` dos
veces seguidas (ejec. 9294 y 9295, revisadas nodo por nodo). Las dos
corridas dieron 2 ítems en `Esperar pestaña` y `Escribir hoja del mes`, la
pestaña nueva (agosto) se creó sin pisar la existente (septiembre, con sus
movimientos reales), y la segunda corrida quedó idéntica a la primera.
Dueño revirtió el código y publicó el workflow (seguía sin publicar desde el
23/09 16:29). **Paso 39c queda 5/5, completo.**

Ninguno de los dos pasos dejó nada pendiente propio. El único pendiente de
la cascada de stock sigue siendo el paso 42, sin diseñar (ver tabla de
arriba).

## Nuevo (2026-09-23, sesión 21): el bot no reconoce "anestesias" — decisión 35, paso 34d

**Plan:** `today's plan/control-de-stock.md` → decisión **35** (qué y por
qué) y sección `### Diseño — paso 34d (2026-09-23, sesión 21): elegir el
insumo por lista, no por texto` (qué arma Dueño en n8n, el texto del prompt
v7 y cómo se prueba). Bitácora: `today's plan/control-de-stock-proceso.md`,
`## Decisión 35 / paso 34d`.

Qué pasó: en la ejec. 9185, "vinieron todos, pero en la extracción usé 2
anestesias" terminó en "No encontré ningún insumo cargado como
'anestesias'": la búsqueda compara texto y el insumo se llama `Anestesia
(carpule)`. Dueño pidió un fix de raíz (que el dentista escriba como habla,
en plural o con sinónimos) diseñado por Opus, para que lo implemente con
Sonnet. Decisión: el agente elige el insumo mirando la lista del consultorio
(como ya hace el recuento) y las herramientas que escriben reciben siempre
`insumo_id`. Descartados: sacar la S final y la búsqueda por parecido de
letras. Nada tocado en n8n ni en la base (solo lecturas y una consulta de
prueba sin escritura).

## Cerrado (2026-09-23, sesión 22): 39c pruebas 1-4 y 34d completo (5/5), dos fixes de prompt en el camino

**39c**: Dueño armó los nodos 5-10 y el Merge `Esperar pestaña` (nodo 6b,
diseñado para el caso del día 1). Se encontraron y corrigieron 2 bugs reales
de pegado antes de probar (query duplicada en `Consultar movimientos del
mes`, body mal armado en `Escribir hoja del mes`) y un hueco de diseño real
(`Create sheet` con *On Error → Continue* sale con 0 ítems cuando la pestaña
ya existe, cortando el sub-workflow sin avisar — de ahí salió el Merge).
Pruebas 1 a 4 del plan, todas ✅. **Falta la prueba 5** (caso del día 1), ver
tabla de arriba.

**34d** (decisión 35, diseño de Opus): se armaron los 3 cambios (`Consultar
stock`, `Ajustar stock`, prompt v7) — 2 bugs reales de pegado en `Ajustar
stock` corregidos antes de probar (texto de más en `Buscar insumo`, código
viejo sin reemplazar en `Evaluar coincidencias`). Las 5 pruebas ✅, pero dos
necesitaron un ajuste del prompt en el camino: el modelo no seguía la regla
11 tal como estaba escrita (con "fresas" pidió el nombre exacto en vez de
mostrar la lista; con dos insumos parecidos eligió uno sin preguntar). Se
agregaron dos ejemplos concretos a la regla 11 (mismo patrón que ya tenía el
pipeline 4) y ahí sí funcionó a la primera en el reintento. Prompt sigue en
v7 (los ejemplos se sumaron dentro de la misma versión). Detalle completo en
el plan, al final de `#### Pruebas del paso 34d`.

Base de prueba restaurada después de cada prueba de las dos tandas
(movimientos, `stock_actual`, estado de turnos 97-101, insumo temporal
`[PRUEBA] Anestesia tópica` borrado). La planilla de Sheets quedó
desactualizada por el borrado del ajuste de la última prueba del 34d —
se corrige solo con la próxima sincronización real, o disparando el
sub-workflow `Sincronizar pantalla de stock` a mano.

## Cerrado (2026-09-23, sesión 20): 34c probado 5/5 por WhatsApp — dos bugs reales encontrados y corregidos

**Plan:** `today's plan/control-de-stock.md` → paso **34c** (buscar `**34c.`,
dentro del paso 34), bloque "✅ CERRADO (2026-09-23, sesión 20)".

Qué pasó: Dueño armó los 4 cambios en n8n (query + Code de "Consultar turnos
pendientes de cierre", workflow nuevo "Preguntar por turno terminado",
prompts Stock v6 y Asesor v22); Claude los revisó contra el diseño sin
diferencias, y se corrieron las 5 pruebas por WhatsApp con Dentista A. Todas
pasaron. Dos hallazgos reales en el camino, ninguno del prompt:
- El workflow nuevo quedó sin el `timezone` del workflow (Buenos Aires) al
  duplicarlo — corregido a mano por Dueño en Settings antes de probar.
- "Consultar turnos pendientes de cierre" quedó con el cambio guardado pero
  **sin publicar** (mismo patrón que la sesión 13) — hizo fallar la prueba 3
  la primera vez; Dueño publicó y se reintentó con éxito.

Base de prueba restaurada (turnos 97-101 a su estado y fecha original,
`hora_cierre_dia` en NULL, sin movimientos ni mensajes de la prueba).

## Nuevo (2026-09-23, sesión 19): paso 40b aplicado, NO cerrado — falta una prueba extra

**Plan:** `today's plan/control-de-stock.md` → sección `### Diseño — paso 40b
(2026-09-23, sesión 16): estado de compra en la planilla`, bloque "🟡
Aplicado por Dueño" al final de esa sección.

Qué pasó: Dueño aplicó los 3 cambios (query, mapeo, formato condicional) en
n8n y Sheets. En el camino apareció un bug real: el formato condicional
apuntaba a la columna E, pero la planilla real tiene una columna A vacía
antes de "Insumo" que corre todo un lugar — `Estado` quedó en F. Corregido.
Probado el caso base (sin `proxima_compra` cargada en ningún consultorio):
adhesivo en naranja, silano en gris, resto sin color — correcto.

**No está cerrado**: falta la prueba con `proxima_compra` real (rojo y el
naranja "de verdad", el que compara contra la fecha de compra en vez de
`dias_alerta`). Dueño prefirió dejarlo pendiente por ahora en vez de cargar
datos de prueba en el momento. Cuando se retome: Claude carga
`proxima_compra` + stock bajo en algún insumo, Dueño ejecuta el sub-workflow
de nuevo, se confirman los 3 colores, y Claude restaura la base.

## Cerrado (2026-09-23, sesión 18): guarda de los dos crons

**Plan:** `today's plan/control-de-stock.md` → sección `### Guarda de los
crons de cierre y barrido (sesión 14, 2026-09-22)`, bloque "✅ CERRADO
(2026-09-23)" al final de esa sección.

Probada y cerrada. Base de prueba restaurada. No queda nada pendiente de esto.

## Nuevo (2026-09-23, sesión 17): historial de movimientos por mes — decisión 34, paso 39c

**Plan:** `today's plan/control-de-stock.md` → decisión **34** (qué y por
qué) y sección `### Diseño de nodos — paso 39c (2026-09-23, sesión 17):
historial de movimientos por mes` (qué arma Dueño en n8n y cómo se prueba).
Bitácora de la investigación: `today's plan/control-de-stock-proceso.md`,
`## Decisión 34 / paso 39c`.

Qué pasó: idea de Dueño. "Último movimiento" solo dice cuándo cambió un
insumo, y él quiere ver quién se equivocó cuando una cuenta no da. Se
descartó un Google Docs por mes y se definió una pestaña por mes en la misma
planilla, agrupada por día. Claude escribió la consulta y la probó con datos
simulados, sin escribir en la base. Nada tocado en n8n. Toca el mismo
sub-workflow que el 40b (`Sincronizar pantalla de stock`), pero en otra
parte, así que se pueden armar en cualquier orden.

## Nuevo (2026-09-23, sesión 16): estado de compra en la planilla — decisión 33, paso 40b

**Plan:** `today's plan/control-de-stock.md` → decisión **33** (qué y por
qué) y sección `### Diseño — paso 40b (2026-09-23, sesión 16): estado de
compra en la planilla` (qué arma Dueño en n8n y Sheets, y cómo se prueba).
Bitácora de la investigación: `today's plan/control-de-stock-proceso.md`,
`## Decisión 33 / paso 40b`.

Qué pasó: idea de Dueño, se discutió y se definió un semáforo sin verde
(rojo "Comprar ya", naranja "Sumar a la próxima compra", gris "Sin datos")
que reemplaza la columna `En alerta`. Claude escribió la SQL y la verificó
en la base. Nada tocado en n8n. Reemplaza el pendiente "Planilla lee la
vista" de la sesión 14.

## Nuevo (2026-09-23, sesión 15): pregunta por cada turno terminado — decisión 32, paso 34c

**Plan:** `today's plan/control-de-stock.md` → decisión **32** (qué y por
qué) y paso **34c**, dentro del paso 34 y después del 34b (qué arma Dueño en
n8n, en qué orden, y las 5 pruebas más la del "sí" a un bloqueo). Prompts ya
escritos: `prompt de agentes/stock/prompt-stock.md` (**v6**) y
`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (**v22**).
Bitácora de la investigación: `today's plan/control-de-stock-proceso.md`,
`## Decisión 32 / paso 34c`.

Qué pasó: idea de Dueño y su socio. 15 min después de que termina un turno
sin marcar, el bot le pregunta al dentista "¿todo en orden con el turno de
las 9:00 (Juan, limpieza)?". Si no contesta, la pregunta siguiente junta
todos los pendientes. El cierre de las 20:00 sigue como repaso. Reemplaza el
"no preguntar después de cada turno" de la decisión 29. SQL probada en la
base y prompts escritos. Nada tocado en n8n.

## Nuevo (2026-09-22, sesión 14): consumo por tratamiento y lista de compra — decisión 31, pasos 40 y 41

**Plan:** `today's plan/control-de-stock.md` → decisión **31** (qué y por
qué), secciones `### Diseño — paso 40 (2026-09-22, sesión 14)` (vistas, ya
aplicadas), `### Diseño de nodos — paso 41 (2026-09-22, sesión 14)` (qué
arma Dueño y cómo se prueba) y `### Guarda de los crons de cierre y barrido
(sesión 14, 2026-09-22)`. El corte actualizado está en **Procedimiento de
corte** (dentro de la decisión 28). Tanda para los dentistas:
`today's plan/plan maestro de mejora/3-info-necesaria-del-dueno.md`, sección
3 ("Segunda vuelta"), preguntas 6 y 7 y aviso final. Bitácora de la
investigación: `today's plan/control-de-stock-proceso.md`, `### Diseño de
nodos — paso 40 (2026-09-22, sesión 14)`, que incluye el diseño descartado y
por qué.

Qué pasó: se planificó con Dueño. El consumo futuro se predice **por
tratamiento** (idea de Dueño), con el estimado de los dentistas como piso el
primer mes, el corte justo después de una compra, las pérdidas fuera del
promedio y la compra con `proxima_compra` + `dias_entre_compras` en lugar de
`dia_compras`. Dueño manda la tanda **esta semana**. Al arrancar se encontró
que este handoff seguía diciendo "38/39 sin probar" aunque el plan ya tenía
las pruebas de la sesión 13 cerradas (la sesión 13 no llegó a actualizarlo).
Se corrigió.

**Ya hecho por Claude (base, verificado):**
- Migración `stock_prediccion_por_tratamiento`: columnas nuevas en
  `consultorios` (`fecha_inicio_stock`, `proxima_compra`,
  `dias_entre_compras`; `dia_compras` eliminada), tabla `ritmo_tratamientos`
  (con semilla de prueba), CHECK de `listas_compra.motivo` →
  `'programada','critico'`, y las vistas `ritmo_tratamientos_esperado` y
  `consumo_diario_insumos`. Verificadas contra la cuenta a mano en las tres
  situaciones (estimado, agenda, histórico).
- SQL del paso 41 escrita y verificada (dos corridas, vence la lista vieja
  sin chocar con el índice único). Base restaurada.
- Turnos 97-101 re-fechados a **2026-09-21**: sirven para pruebas de cierre y
  barrido hasta el 24/09 inclusive.
- Tanda para los dentistas actualizada (preguntas 6 y 7 + aviso final).
  **Dueño la manda esta semana.**

Lo que quedó para Dueño está en la tabla de arriba: guarda de los dos crons
y paso 41. El pendiente "planilla lee la vista" de esta sesión lo reemplazó
el paso 40b (sesión 16). Paso 27 (documentación) sigue postergado.

### Qué se armó hoy (sesión 12) — 3 bugs reales encontrados y corregidos

Sub-workflow nuevo `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`,
inactivo) + cron `Actualizar planilla de stock` (`Dr5qi021lbslILWt`, inactivo
hasta el paso 46) + enganche en los 3 workflows que ya escriben
`movimientos_stock` (`Ajustar stock`, `Registrar cierre de día`, `Registrar
recuento`). Detalle completo, con el porqué de cada fix, en
`control-de-stock.md` → sección "Diseño de nodos — pasos 38 y 39" y su
`-proceso.md`.

1. **El trigger del sub-workflow no podía tener cero inputs** (n8n lo exige:
   "At least 1 field is required"). Se resolvió agregando `consultorio_id`
   como el único input, sacando el `1` hardcodeado que tenía la query —
   mejora de paso, no solo un parche.
2. **El enganche no podía ir en rama paralela** (diseño original
   equivocado): el nodo `toolWorkflow` que llama a estos 3 sub-workflows
   documenta que devuelve al agente lo que haya en el **último nodo**
   ejecutado — con dos ramas terminales no hay garantía de cuál gana. Se
   corrigió a cadena lineal: `<nodo Postgres real>` → `Call 'Sincronizar
   pantalla de stock'` (On Error → Continue) → `<nodo de respuesta real>`,
   con las referencias `$json`/`$input` de los nodos de respuesta reescritas
   a `$('nombre del nodo')` para no depender del nodo inmediato anterior.
3. **En `Registrar recuento`, el nodo Postgres se había renombrado** a
   `Query` sin actualizar la referencia `$('Execute a SQL query')` en
   `Armar respuesta` — corregido a `$('Query')`.

También: Dueño tocó sin querer "Insertar tabla" en Google Sheets (le puso
tipo "selección" a dos columnas y dejó una fila sin nombre en un sync) —
resuelto con "Convertir en rango" y volviendo a sincronizar. Confirmado
arreglado.

### Fragilidad anotada, sin resolver — no bloquea el cierre de esta etapa

**Actualización (2026-09-23, sesión 21):** diseñado el fix de raíz, que
reemplaza la idea de trigramas de abajo. Ver decisión **35** y paso **34d**
en el plan (entrada de la sesión 21, arriba).


`Buscar insumo` (en `Ajustar stock`) y `Consultar stock` matchean por
`ILIKE '%texto%'`, sensible a plural/singular exacto — "anestesias" no
matchea "Anestesia (carpule)". Funciona la mayoría de las veces porque el
modelo suele normalizar al buscar, pero no siempre (variabilidad del
modelo, no del código). Mejora futura posible: `similarity()`/trigramas en
vez de `ILIKE` puro. Dueño no dijo si le interesa priorizarlo — no está en
ningún plan todavía, solo anotado acá.

## (Histórico) Diseño y prueba del paso 38/39 (sesiones 12-13)

**Sesión 12 (diseño y construcción)**: sub-workflow `Sincronizar planilla de
stock`, cron `Actualizar planilla stock` (ambos inactivos) y el enganche en
los 3 workflows que escriben `movimientos_stock`, con 3 bugs reales
encontrados y corregidos (trigger sin inputs, enganche en rama paralela en
vez de serie, referencia a nodo renombrado en `Registrar recuento`). Detalle
completo en `control-de-stock.md` → "Diseño de nodos — pasos 38 y 39" y su
`-proceso.md`.

**Sesión 13 (pruebas) — ✅ CERRADO end-to-end**: se probaron los 3 caminos que
escriben `movimientos_stock` (WhatsApp con Dentista A retomado, `Registrar
recuento`, y el fix de zona horaria de "Último movimiento") y se encontraron
2 bugs reales más: (a) un sub-workflow publicado en n8n pero no re-publicado
tras el último cambio, que n8n sigue sirviendo en su versión vieja hasta
publicar; (b) `created_at` formateado en UTC en vez de hora {{CIUDAD}} en la
query de la planilla. Ambos corregidos y reprobados. Base de prueba
restaurada. Detalle completo, con números de ejecución, en
`control-de-stock.md` → "Pruebas del paso 38/39 (sesión 13)".

**Pendiente que sigue igual**: paso 27 (documentación, postergado), paso 39b
(eventos de calendario, espera el corte del paso 46), el filtro real de
`Dentistas a revisar` en `Enviar cierre de día` (antes del paso 46),
re-fechar los turnos 97-101, y la tanda única a los dentistas (Dueño todavía
no la mandó).

## (Histórico) Próximo paso anterior: paso 37 (pausa de uso real)

Pasos 32 a 36 **todos cerrados y probados end-to-end** (sesiones 8 a 11,
2026-09-22, ver esas entradas más abajo). El escalón 2 completo (descuento
automático) está terminado: cierre de día, barrido de sin confirmar y
recuento periódico, los tres construidos y probados contra la semilla de
prueba. **Paso 37 es la única pausa real de la cascada** (dejarlo correr unos
días con uso real antes de seguir) — pero depende del corte a datos reales
(Fase B, pasos 44-46), que sigue esperando la tanda única a los dentistas. Si
Dueño prefiere seguir construyendo mientras tanto, el siguiente sin depender
del corte es el **paso 38** (planilla espejo de Google Sheets, escalón 3).

**Tres cosas a tener en cuenta antes de seguir**:
- El cron `Enviar cierre de día` (`1nqFcnLYryrgBMPw`) **está desactivado a
  propósito** desde la sesión 8. Estaba activo por error desde el 09-20 y le
  mandó WhatsApp reales a Dentista A dos noches con datos de prueba. **Sesión 14**:
  el SQL corregido de `Dentistas a revisar` (con `hora_cierre_dia IS NOT
  NULL`) está listo en `control-de-stock.md`, para este cron y para
  `Barrido`, pero **falta que Dueño lo pegue**. Una vez aplicado, disparados
  a mano no hacen nada hasta el corte. Para probarlos hay que cargar
  `hora_cierre_dia` durante la prueba.
- Los turnos 97 a 101 quedaron con fecha **2026-09-21** (sesión 14): siguen
  dentro de la ventana de "últimos 3 días" hasta el 24/09. Después hay que
  re-fecharlos con `UPDATE` antes de otra prueba que los use.
- **`turnos` tiene un trigger desde el 2026-09-21** (plan
  `today's plan/historial-de-turnos.md`): cada creación, cambio de estado o
  reprogramación queda en `turnos_eventos`, con quién lo hizo según
  `turnos.modificado_por`. Funciona y no rompió nada (46 eventos de las pruebas
  de los pasos 34b-36). Pendiente:
  1. **Completar `modificado_por`** (`paciente` / `dentista` / `sistema`) en
     los workflows que escriben `turnos`. **Hoy no lo hace ninguno**, tampoco
     `Registrar cierre de día`. Conviene antes del primer turno real: sin eso
     no se distingue "vino" de "se asumió que vino", ni quién canceló.
  2. Ver un agendar/reprogramar/cancelar del lado paciente con el trigger
     activo (bajo riesgo, misma credencial Postgres).
  3. **En el corte (paso 45)**: `DELETE FROM turnos_eventos;` junto con la purga
     de `movimientos_stock` — son todos eventos de prueba.
  Cualquier workflow nuevo que escriba en `turnos` (y el panel central, a
  futuro) tiene que completar `modificado_por`.

## El camino a producción son dos fases, NO dos sistemas

Los workflows que se construyen ahora (paso 32 en adelante) **son los de
producción**: misma instancia de n8n, mismas tablas. No se rehace nada después.
Lo único "de prueba" son los **datos** y que los **crons están apagados**.

- **Fase A — construir sobre datos de prueba (ahora, pasos 32 a 43).** Datos de
  prueba: los 8 insumos de la semilla (ids 1-8), `[PRUEBA] Adhesivo (usos)`
  (id 9, grupo 2), `[PRUEBA] Silano (hay/falta)` (id 10, grupo 3), una receta
  del adhesivo y 5 turnos de prueba (ids 97 a 101, fecha 2026-09-19, dentista
  9). Los crons no le escriben a nadie porque `consultorios.hora_cierre_dia`
  está en `NULL`. Se prueba disparando los flujos a mano.
- **Fase B — corte a datos reales (cuando los dentistas contesten, pasos 45 y
  46).** Es un cambio de datos, no de flujos: purgar `movimientos_stock` y
  `listas_compra` de prueba, `UPDATE` de los insumos originales con lo real,
  altas de los demás, baja lógica de los `[PRUEBA]`, recetas reales, cargar
  `hora_cierre_dia` / `dia_compras` / `frecuencia_recuento` /
  `dias_colchon_compra`, y **recién ahí prender los crons**.
- **Fase C — pausa de uso real (paso 37).** Dejarlo correr unos días con datos
  reales antes de seguir con lo que falte de listas de compra.

**Igual hay que consultar a los dentistas** (Dueño): es lo que habilita la
Fase B. El mensaje está escrito y listo en
`today's plan/plan maestro de mejora/3-info-necesaria-del-dueno.md`, secciones 3
("Segunda vuelta") y 5 ("Tanda única"). **Dueño todavía no lo mandó.**

## Ya hecho (todo verificado en la base)

Lista real cruzada (48 insumos) · decisiones 26 (tres grupos: contable / en
usos / hay-falta), 27 (chequeo puntual del cierre de día), 28 (construir sobre
prueba y cortar al final) · migración del paso 31 aplicada · paso 44 hecho ·
mensaje único para los dentistas escrito · plan y memoria actualizados.

## Dónde leer en `today's plan/control-de-stock.md` (Etapa 2, desde la línea 758)

Leer **solo** esto, no el archivo entero (los números de línea quedaron viejos
con las decisiones 29 y 30 — buscar por título): decisiones 19, 25, 26, 27, 28
y las nuevas **29** (confirmar un turno apenas termina) y **30** (eventos de
calendario); pasos 32 a 36 —**el 34 incluye ahora el 34b**— y la sección
"Preparación y corte". **No hace falta** la sección "Lista real de los
dentistas" salvo que se necesite un dato de la lista.

## Paso 32 ✅ CERRADO (2026-09-20, sesión 4) — los dos sub-workflows armados y probados

`Consultar turnos pendientes de cierre` (`JJPA73cGR1wTesUs`) y `Registrar cierre
de día` (`fsXcGxrDrZO6IbQS`), ambos inactivos, probados end-to-end. Detalle
completo en `control-de-stock.md`, paso 32. La base quedó limpia: turnos 97 a
101 en `confirmado`, stock original (335, 200, 300, 250, 80, 150, 30, 1000, 4,
1) y 3 movimientos. **Regla de tipos nueva:** en todo `SELECT` de un nodo
Postgres, ids `::int` y cantidades `::float8` (el driver devuelve bigint y
numeric como texto). *(Ya cerrado, ver el bloque "Paso 33" más abajo; la guarda pasó a ser el
workflow inactivo, no `hora_cierre_dia`. Lo que decía acá:)* **paso 33**, el cron de cierre de día (manda a
cada dentista la lista de sus turnos pendientes; el que no tuvo turnos no
recibe nada; la guarda es `hora_cierre_dia IS NOT NULL`), y el paso 34, el
prompt de Stock v2, que traduce "faltó José" a `turno_id` y llama a los dos
sub-workflows. Sigue pendiente la documentación de nodos (paso 27). Los turnos
97 a 101 hay que re-fecharlos con `UPDATE` pasado el 22/09.

## Paso 33 ✅ CERRADO (2026-09-20, sesión 4) — `Enviar cierre de día` armado y probado

Workflow `1nqFcnLYryrgBMPw`, **inactivo** (la guarda hasta el paso 46), sin pin.
Probado: envío real a Dentista A (fila en `mensajes_historial`), dentista sin
pendientes (no recibe nada), sin `conversation_id` (Telegram, ejec. 8719) y envío
fallido (404 → salida de error → Telegram, sin fila en el historial, ejec. 8723).
Detalle y aprendizajes en `control-de-stock.md`, paso 33. **Credencial de envío:
Agent Bot**, no chatwoot admin. **Siguiente: paso 34**, el prompt de Stock v2:
interpretar la respuesta del dentista ("vinieron todos" / "faltó José"), traducir
el nombre a `turno_id` con "Consultar turnos pendientes de cierre" y llamar a
"Registrar cierre de día". **Al arrancar el 34, verificar primero** que la
respuesta del dentista llegue al agente de Stock (ruteo del Cerebro,
`If ¿deriva a stock?`): el mensaje de cierre queda en el historial pero nada
garantiza aún que la contestación se derive. Sigue pendiente la documentación de
nodos (paso 27) y apagar "Append n8n Attribution" en los dos Telegram del flujo.

## Historial de turnos (2026-09-21, sesión 7) — migración APLICADA y probada en la base

> **Actualización al cierre de la sesión 7**: Dueño dio el OK. Migración
> aplicada (`turnos_historial_de_eventos` + `turnos_historial_restaurar_execute_funcion`),
> probada 4/4 sobre el turno 97 y el turno restaurado idéntico. `turnos_eventos`
> arranca vacía. **Revisado el 09-22**: las pruebas de los pasos 34b-36 ya
> dejaron 46 eventos, así que n8n escribe bien con el trigger. **Pendientes que
> siguen**: (a) completar `modificado_por` en n8n — **ningún workflow lo hace
> todavía**, tampoco `Registrar cierre de día` (el 34b se cerró sin eso); (b) ver
> un agendar/cancelar del lado paciente con el trigger activo (bajo riesgo);
> (c) en el corte, `DELETE FROM turnos_eventos` (son todos de prueba). Lo de
> abajo es el texto original de la entrada.

Plan nuevo, aparte del de stock: `today's plan/historial-de-turnos.md` (+
`-proceso.md`). Hoy `turnos` no guarda historia: reagendar pisa la fila (0
turnos en `reagendado`, 7 confirmados modificados) y no se sabe quién canceló.
Se agrega `turnos_eventos` + columna `turnos.modificado_por`, registrados por un
trigger `BEFORE` sobre `turnos` que nunca puede romper un turno. Va **ahora**
porque todos los turnos son de prueba. Las estadísticas en sí quedan para el
panel central (`futuras mejoras/panel-central.md`, visión nueva de Dueño).

**Pendiente**: (1) Dueño da el OK y Claude aplica la migración (toca la tabla
que el bot real escribe a diario; rollback en el plan); (2) prueba sobre el
turno 97 y por WhatsApp; (3) Dueño completa `modificado_por` en los workflows
que escriben `turnos` — el de `Registrar cierre de día` entra en el paso 34b —,
idealmente antes del primer turno real.

## Pasos nuevos 34b y 39b (2026-09-20, sesión 6) — planificados, nada construido

Salieron de dos preguntas de Dueño en conversación. **Sesión de planificación
pura**: solo se editaron `control-de-stock.md` y su `-proceso.md`.

- **Decisión 29 → paso 34b: el dentista puede confirmar un turno apenas
  termina**, no solo a la noche. ⚠️ **Se ejecuta DENTRO del paso 34, antes de
  que Dueño suba nada a n8n** — toca las mismas tres cosas que el 34 ya lo
  obliga a tocar (query de `Traer agenda del dentista`, campo
  `cierre_pendiente`, los dos prompts), así que es un solo viaje a n8n. Tres
  cambios: (a) `cierre_pendiente` deja de exigir el mensaje de cierre en las
  últimas 72 h y pasa a significar "hay turnos terminados sin marcar"; (b)
  `Registrar cierre de día` acepta `turno_ids[]` opcional para acotar el
  universo y no marcar `atendido` al resto; (c) los prompts pasan a v3
  (Stock) y v21 (Asesor). **Los prompts no se escribieron todavía** — se
  escriben al ejecutar el 34, para no dejar dos versiones sin aplicar.
- **Decisión 30 → paso 39b: eventos en el calendario del consultorio** para
  los días de compra y de recuento. Compras: evento recurrente de día
  completo, creado **una sola vez** (inmune a que la credencial de Google
  caduque cada 7 días). Recuento: evento puntual creado como cola del flujo
  del paso 36, con fecha `último + frecuencia_recuento`. Va después de la
  planilla y se activa con el corte (paso 46).
- **Verificado en el repo, importa para el 39b**: ni `Consultar
  disponibilidad` ni `Revalidar slot libre` leen Google Calendar (son 100%
  Postgres), así que un evento manual **no** bloquea horarios ni se confunde
  con un turno. El `google_calendar_id` vive en `clientes`, no en
  `consultorios`, y Dentista A y Dentista B comparten el mismo valor → hace falta
  `DISTINCT`. Las escrituras van por `HTTP Request` con la credencial
  `Google Calendar - Clínica {{CIUDAD}}` (`PlZ11gRe5Yc83HUJ`); el nodo nativo
  tira 400.

**Siguiente sigue siendo el paso 34** (con el 34b plegado adentro).

## Paso 34 ✅ CERRADO (2026-09-21) — subido a n8n y probado (4 casos); SIGUE el 34b

**Estado real, que reemplaza a lo que dice el bloque "Pasos nuevos 34b y 39b" de
arriba**: el 34 (prompts Stock v2 y Asesor v20 + las 2 tools nuevas + la variable
`cierre_pendiente`) **ya está en n8n y probado por WhatsApp**: "vinieron todos",
"faltó Dueño" (nombre repetido → pregunta cuál → "los 3"), "usé 2 anestesias en
la extracción" (ajuste que reemplaza la receta) y "faltó santiago" (no existe →
no registra). Base restaurada: turnos 97-101 en `confirmado`, stock original,
0 movimientos. El 34b **no** se pudo plegar adentro como se planeó: se hace como
**segunda pasada** sobre las mismas tres piezas (query de `Traer agenda del
dentista`, `Registrar cierre de día` con `turno_ids[]`, prompts Stock v3 y
Asesor v21). Detalle y aprendizaje del `$fromAI` con listas vacías en
`control-de-stock.md`, paso 34.

**34b — ✅ CERRADO (2026-09-22, sesión 8): publicado y probado 5/5 por WhatsApp.**
Detalle completo, con hallazgos y fix de un bug real, en la entrada "sesión 8"
más abajo y en `control-de-stock.md` → paso 34b → "Resultado real de las 5
pruebas". Antes de publicar se encontró y corrigió un paréntesis sin cerrar en
`Registrar cierre` y una descripción vieja de tool en Stock. Orden de
publicación real: `Consultar` → `Registrar` → `Asesor` → `Stock` (el orden
Asesor-antes-que-Stock invierte lo recomendado en el plan; no tuvo consecuencia
porque no hubo tráfico real en esa ventana). Lo de abajo es el
texto anterior de esta entrada:
**34b (2026-09-21): prompts y SQL escritos y probados en la base, falta que
Dueño los aplique en n8n.** Prompts `Stock` v3 y `Asesor` v21 en sus archivos;
los 5 cambios de n8n, con el SQL exacto y las pruebas, están en
`control-de-stock.md` → paso 34b → "implementación". Hueco que se resolvió: el
agente no sabía si el dentista contestaba al cierre de las 20:00 o avisaba algo
suelto → campo nuevo `esperando_cierre` (bot mandó "ya cerró el día" en las
últimas 14 h), devuelto por "Consultar turnos pendientes de cierre". `Call
'Stock'` no cambia. `historial-de-turnos.md` (`modificado_por`) **no** se
incluyó: su migración sigue sin aplicar. Dueño dijo que todavía no puede hablar
con los dentistas → se sigue con la Fase A sobre datos de prueba. Sigue
pendiente la documentación de nodos (paso 27) y apagar "Append n8n Attribution"
en los dos Telegram del cron.

### (Registro original de la sesión 5, antes de subir nada a n8n)

## Paso 34 🟡 (2026-09-20, sesión 5) — prompts escritos, falta subirlos a n8n y probar

**El "verificar primero" del paso 33 resultó ser un hueco real**: la respuesta del
dentista al cierre entra por "Asesor dentista", que no ve el mensaje de cierre
(otra tabla) y no derivaba "vinieron todos" / "faltó José". Se resolvió con una
variable `cierre_pendiente` (datos, no tabla de sesión). Escrito: `prompt-stock.md`
v2 (pipeline 3 "Cierre de día", reglas 6 a 8) y `prompt-asesor-dentista.md` v20
(pipeline 7 con segundo disparador). **Nada tocado en n8n.** Lo que hace Dueño,
en este orden:
1. Asesor (`ATCmt3cnHKezcwZw`): ampliar la query de `Traer agenda del dentista`
   (`queryReplacement` pasa a `[dentista_id, conversationId]`), agregar el campo
   `cierre_pendiente` (boolean) en `Edit Fields`, y pegar el prompt v20.
2. Stock (`p3z8kXAtFMURi26C`): colgar las dos tools nuevas del `AI Agent` (tabla en
   el encabezado de `prompt-stock.md`) y pegar el prompt v2.
3. Probar por WhatsApp con Dentista A (dentista 9, turnos 97-101 en `confirmado`): los
   4 casos del paso 32 más "vinieron todos". **Después de cada prueba real, dejar
   la base como estaba** (turnos 97-101 en `confirmado`, stock original, sin
   movimientos de prueba nuevos). Riesgo a mirar: arrays de `ausentes`/`ajustes`
   como texto (ver plan, paso 34).

## (Histórico) Próximo paso que había — paso 32, modo profesor

Armar los dos sub-workflows de soporte, con envelope explícito
(`alwaysOutputData` + Code node con item explícito). Empezar por **"Consultar
turnos pendientes de cierre"**. Convenciones que hay que respetar (ya rompieron
cosas antes): explicar cada nodo para que Dueño lo arme en la UI de n8n y no
darle JSON para pegar; agrupar nodos ya definidos en la misma respuesta;
guarda `if (!$json.campo)` antes de parsear fechas; en cadenas de aviso o
historial, `On Error → Continue`; las tablas nuevas necesitan `GRANT USAGE,
SELECT ON SEQUENCE ... TO n8n_app`.

**Reglas de esta etapa a respetar en el diseño**:

- **Ventana de cierre**: solo turnos de los últimos 3 días (`fecha >= hoy - 3`)
  en el paso 32 y en el barrido del paso 35. Hoy hay 18 turnos viejos en
  `confirmado` que, sin ese límite, se listarían en el primer cierre.
- **Detalle a resolver al arrancar**: el cierre corre a la noche del mismo día,
  así que los turnos **de hoy** ya ocurridos deberían contar. Definir si el
  filtro incluye `fecha = hoy` (con `hora_fin` pasada) o solo días anteriores.
- **Todos los turnos de la base son de prueba** (lo dijo Dueño): se puede
  modificar o romper lo que haga falta al probar. Ver memoria
  `project_turnos_son_de_prueba`. Esto cambia cuando entre el primer turno real.
- Los turnos 97 a 101 tienen fecha fija (2026-09-19): pasados 3 días, hay que
  **re-fecharlos con `UPDATE`** para que sigan dentro de la ventana.

## Herramientas

- Supabase: usar el conector de claude.ai con `project_id`
  `<SUPABASE_PROJECT_REF>` (funcionó; el servidor `supabase` propio da
  `CONNECT_TIMEOUT`). n8n: PROD, `<N8N_HOST>`, MCP de solo
  lectura (no se puede escribir el flujo, Dueño lo arma).
- El plan de portugués está aparte; el orden acordado es: stock primero, pero
  como stock queda esperando a los dentistas en la Fase B, portugués se puede
  arrancar en paralelo en otra conversación.

---

# Handoff — 2026-09-22 (sesión 8 — stock: paso 34b cerrado y probado 5/5; un bug real encontrado y corregido; cron desactivado)

## Contexto

Dueño pidió retomar stock leyendo el handoff. El handoff decía que el 34b
estaba "aplicado, publicado por Dueño y probado en otra conversación" — al
revisar `n8n_executions` no había ningún registro de esas 5 pruebas. Dueño
mandó capturas de WhatsApp para contrastar: al cruzar sus horarios contra los
timestamps de las ejecuciones, las 4 capturas resultaron ser del paso 34
original (3 del 09-20, 1 del 09-21 antes de publicar el 34b), no las 5 nuevas.
Se corrieron las 5 en esta sesión.

## Hecho

- **Encontrado y apagado por Dueño**: el cron `Enviar cierre de día`
  (`1nqFcnLYryrgBMPw`) estaba **activo** desde el 09-20 (debía seguir inactivo
  hasta el paso 46) y le mandó un WhatsApp real a Dentista A dos noches seguidas
  (09-20 y 09-21, 20:00 {{CIUDAD}}) con la lista de los turnos de prueba. Causa:
  el nodo `Dentistas a revisar` nunca filtró por `hora_cierre_dia IS NOT NULL`
  como dice la documentación — filtra por "el consultorio tiene insumos
  activos", que es `true` desde que existen insumos de prueba. **Pendiente**:
  corregir ese filtro antes de reactivar el cron en el paso 46.
- **Bug real encontrado y corregido**: el Code node `Armar respuesta` de
  `Consultar turnos pendientes de cierre` (`JJPA73cGR1wTesUs`) devolvía
  `esperando_cierre: false` siempre a nivel raíz (el campo que lee la tool),
  aunque cada turno de `pendientes` trajera el valor correcto. Nunca se había
  ejercitado el caso "debería dar `true`" hasta la prueba 3. Causa exacta no
  determinada con las herramientas de solo lectura disponibles. Fix aplicado
  y publicado por Dueño: leer `esperando_cierre` desde `pendientes[0]` (ya
  construido) en vez de un `filas[0]` indexado aparte. Detalle completo de la
  investigación en `control-de-stock-proceso.md`, sección "Pruebas del paso
  34b".
- **Las 5 pruebas del 34b, todas ✅** (detalle y números de ejecución en
  `control-de-stock.md`, paso 34b): suelto con un turno puntual, suelto con
  ausente y nombre repetido, modo cierre (contestando el mensaje real de las
  20:00 — la que expuso el bug), "vinieron todos", y turno futuro (se creó y
  borró un turno de prueba, id 102, para el 23/09).
- Base de prueba restaurada al estado original (turnos 97-101 `confirmado`,
  stock original, 3 movimientos viejos, mensaje de cierre del 09-21 con su
  `created_at` original).
- `control-de-stock.md` y `control-de-stock-proceso.md` actualizados con el
  resultado real y la investigación.

## Pendiente

1. **Paso 35** (barrido diario de turnos sin confirmar) — siguiente paso, ver
   bloque "RETOMAR AQUÍ" arriba.
2. Corregir el filtro real de `Dentistas a revisar` en `Enviar cierre de día`
   para que coincida con `hora_cierre_dia IS NOT NULL`, antes del paso 46.
3. Re-fechar los turnos 97-101 (quedaron fuera de la ventana de 3 días a
   partir del 22/09).
4. Paso 27 (documentación de nodo/index/node-list): sigue postergado.
5. La tanda única para los dentistas: Dueño todavía no la mandó (bloquea la
   Fase B).

## Decisiones abiertas

Ninguna nueva esta sesión — fue debugging y prueba, no diseño.

---

# Handoff — 2026-09-22 (sesión 9 — stock: paso 35 diseñado, construido y probado)

## Contexto

Continuación directa de la sesión 8 (34b cerrado), misma conversación. Paso 35
= barrido diario de turnos sin confirmar (decisión 8).

## Hecho

- **Hallazgo clave al diseñar**: no hacía falta SQL nuevo. `Registrar cierre de
  día` ya soportaba el camino `confirmado: false` desde el paso 32 (probado
  entonces). El paso 35 quedó reducido a un cron nuevo que lo llama solo.
- **Workflow nuevo `Barrido de turnos sin confirmar`** (`E4G8z2LvH7jl2XnI`,
  inactivo): `Schedule Trigger` (06:00 {{CIUDAD}}) → `Dentistas a revisar`
  (Postgres, dentistas con insumos activos) → `Loop Over Items` → `Call
  'Registrar cierre de día'` (`confirmado: false`, resto vacío, `Continue On
  Fail`). Horario y "sin mensaje al dentista" decididos sin preguntar — el
  porqué está en `control-de-stock.md` y `-proceso.md`.
- **Bug encontrado al validar**: `ausentes`/`ajustes`/`turno_ids` quedaron
  como texto literal `[]` en vez de la expresión `={{ [] }}` — rompía
  `jsonb_array_length` en el SQL. Corregido por Dueño antes de probar.
- **Probado disparándolo a mano**: turnos 97-101 (re-fechados dentro de la
  ventana de 3 días) → los 5 `atendido`, 25 movimientos `confirmado: false`
  con la nota "Descuento sin confirmar (barrido)". Dentista B (dentista 10,
  sin turnos en la ventana) sin cambios. Base restaurada después.
- `control-de-stock.md` actualizado, paso 35 marcado ✅ CERRADO.

## Pendiente

1. **Paso 36** (cron de recuento) — siguiente paso, ver "RETOMAR AQUÍ" arriba.
2. Corregir el filtro real de `Dentistas a revisar` en `Enviar cierre de día`
   antes del paso 46 (arrastrado de la sesión 8).
3. Paso 27 (documentación de nodo/index/node-list): sigue postergado.
4. La tanda única para los dentistas: Dueño todavía no la mandó.

---

# Handoff — 2026-09-22 (sesiones 10-11 — stock: paso 36 (recuento periódico) diseñado, construido y probado 4/4; escalón 2 completo)

## Contexto

Continuación directa de las sesiones 8-9, misma conversación. Paso 36 = cron
de recuento periódico (decisión 21), la última pieza del escalón 2.

## Hecho

- **Hueco de diseño resuelto**: la decisión 26 pedía que los grupos 2 y 3
  contesten el recuento con un estado (lleno/mitad/casi vacío/vacío) pero
  nunca decía a qué número de `stock_actual` corresponde cada uno. Se resolvió
  reutilizando `insumos.consumo_por_compra` como referencia: lleno=100%,
  mitad=50%, casi_vacio=20%, vacio=0%. Confirmado contra los 10 insumos
  reales qué columna distingue cada grupo sin agregar ninguna nueva
  (`unidad_consumo='uso'` → grupo 2; `consumo_diario_estimado IS NULL` →
  grupo 3).
- **Sub-workflow nuevo `Registrar recuento`** (`dMjF0o2XoLA8Ykgn`): una sola
  SQL atómica, recibe `{dentista_id, conteos[]}`, cada `conteo` es
  `{insumo_id, valor}` (número o estado como texto), `confirmado: true`
  siempre. Construido, 1 error real corregido al validar (typo mínimo, ver
  detalle en el plan).
- **Cron nuevo `Enviar recuento`** (`edqoK2zhxq12Gl84`, inactivo hasta el
  corte): mismo esqueleto que `Enviar cierre de día`. Se manda a **los dos**
  dentistas del consultorio (el stock es del consultorio, no de uno). 4 bugs
  reales encontrados y corregidos al construirlo (nodos sobrantes de copiar
  el otro workflow, una expresión sin `$`, textos de alerta desactualizados)
  — ninguno lo agarró el validador de n8n, se encontraron leyendo el workflow
  nodo por nodo. Detalle completo en `control-de-stock.md`.
- **Hueco de ruteo del Asesor, revisado y descartado**: a diferencia del
  cierre de día, una respuesta de recuento siempre nombra insumos por texto,
  así que ya matchea el pipeline 7 existente sin tocar nada.
- **Pipeline nuevo en `prompt-stock.md`**, v4 → **v5 tras la primera prueba
  real**: v4 chocaba con el pipeline 2 (Ajustar stock), que todavía tenía "un
  recuento dio distinto" entre sus propios disparadores — las dos primeras
  pruebas se fueron por ahí (con confirmación, `tipo: ajuste`) en vez del
  pipeline nuevo. v5 corrigió la distinción ("hay motivo → pipeline 2, no hay
  motivo → pipeline 4") y sumó 4 ejemplos.
- **Probado 4/4 ✅** tras v5 + activar `Registrar recuento` (había quedado
  inactivo, causó un error de prueba, resuelto): números varios insumos,
  estado un solo insumo, insumo inexistente, estado ambiguo. Todos con los
  valores exactos esperados. Base restaurada después de cada uno.
- **Escalón 2 (descuento automático) queda completo**: cierre de día (34,
  34b), barrido de sin confirmar (35) y recuento periódico (36), los tres
  construidos y probados contra la semilla de prueba.

## Pendiente

1. **Paso 37** (pausa de uso real) espera el corte a datos reales — no se
   puede avanzar sin las respuestas de los dentistas.
2. Si se sigue construyendo mientras tanto: **paso 38** (planilla espejo,
   escalón 3) no depende del corte.
3. Corregir el filtro real de `Dentistas a revisar` en `Enviar cierre de día`
   antes del paso 46 (arrastrado de la sesión 8).
4. Paso 27 (documentación de nodo/index/node-list): sigue postergado — ahora
   con 3 workflows nuevos más (`Barrido de turnos sin confirmar`, `Registrar
   recuento`, `Enviar recuento`).
5. La tanda única para los dentistas: Dueño todavía no la mandó.

---

> Entradas de sesiones anteriores archivadas — no se leen por defecto:
> - 2026-07-26 al 2026-09-16 → `pickup/handoff/archivo/handoff-hasta-2026-09-19.md`
> - 2026-09-20 (sesiones 2 y 3, y la de planificación pura de Etapa 2) →
>   `pickup/handoff/archivo/handoff-hasta-2026-09-20.md`
