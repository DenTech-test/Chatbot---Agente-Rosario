# Handoff: bloque de tandas 1-3 (06/10 al 09/10), sacado de latest.md el 2026-10-12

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
