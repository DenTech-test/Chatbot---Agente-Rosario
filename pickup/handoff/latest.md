# RETOMAR AQUÍ — planes previos a la salida (estado al 2026-10-15)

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
> **Prioridad 1 — lo que un paciente real puede ver:** puntos 1-3 ✅
> (tanda 3 + Ronda 1, tema 41, tanda de Renegociación; detalle en
> `archivo/handoff-hasta-2026-10-13.md`). Queda de Dueño, en Chatwoot: sacar
> las etiquetas `prueba` (conversación equivocada y la 136) y
> `necesita-dentista` (la 136 y la 7). Tema **45** abierto en
> `hallazgos-documentacion.md`. Sigue vivo:
> 4. **⚠️ (13/10, 22:31 UTC) OpenAI se quedó SIN CRÉDITO** a mitad de las
>    pruebas de Stock (ejec. 14168: "You have no credits remaining").
>    ✅ **14/10: Dueño cargó crédito** (el bot volvió a contestar). Queda
>    revisar el tope de gasto. Hoy está en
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
> **▶️ SIGUE (12/10, tarde): guía de instalación en marcha.** La prioridad 1
> de arreglos está cerrada (salvo el punto 4, que es de Dueño).
> - ✅ Instalación en dos guías (`manual-instalacion.md` técnico,
>   `guia-instalacion-cliente.md` clínica) y piezas 0.1, 0.2, 0.3 y 0.7
>   (detalle en `archivo/handoff-hasta-2026-10-13.md`). Falta: correr
>   `config/esquema-base.sql` en un proyecto vacío (DEV o simulacro);
>   importar el paquete de `scripts/exportar_workflows.py` en el simulacro;
>   sección "Instancia" en la ficha local; pieza **0.2b** (Google por
>   cuenta de servicio, M, después de 1.6). Principio: lo que la clínica elige
>   ya está construido (memoria `feedback_clinica_elige_valores`).
> - **▶️ SIGUE: crear los planes que salieron del cuestionario, cada uno en
>   una conversación nueva** (pedido de Dueño, para no mezclar contextos).
>   Todos van antes de la salida. En orden:
>   1. ✅ **Stock pasos 42 y 43 — CERRADO (15/10)**. Plan archivado en
>      `Archivo/Stock/planes/2026-10-15-lista-y-criticos.md` (P1-P3,
>      monitoreo y documentación de Codex). El cron `Generar lista de compra`
>      sigue en borrador a propósito: prenderlo es el paso 46 de
>      `control-de-stock.md`. **Las fichas 9, 10 y 13 se quedan con los
>      números cambiados** (decisión de Dueño, 15/10) hasta terminar las
>      pruebas. Errores sueltos del monitoreo (cortes n8n → Supabase en dos
>      crons): punto 4.6c del plan archivado.
>   2. ✅ **Recordatorios configurables — CERRADO (16/10)**. Plan archivado
>      en `Archivo/Recordatorios/planes/2026-10-16.md` (probado, monitoreado,
>      documentado por Codex). `Avisar al paciente` publicado; `Enviar
>      recordatorios de turnos` en borrador y apagado a propósito (publicarlo
>      lo prende: va en la salida, ver `pase-a-produccion.md`, bloque del
>      16/10). Queda de Dueño: archivar en n8n `Recordatorios de Turnos
>      (Polling 24h y 2h)` (carpeta "Agente Calendario CC"). La memoria de
>      prueba ya se borró (16/10, con `Limpieza manual -
>      n8n_chat_histories`: es la vía para borrar esa tabla, el SQL Editor
>      no puede porque la tabla es de n8n).
>      Salió el **tema 48 🔴** (punto 7 de esta lista).
>   3. Precios: **plan escrito (13/10)** en `today's plan/precio-tratamientos.md`
>      (L, etapa 1: tabla `precios_tratamientos` + sub-workflow `Consultar
>      precios` + prompt del Cerebro v38). Nada construido. Decisiones de
>      Dueño: precio solo si preguntan, rango si cambia según el dentista,
>      aclaración solo en "desde". Revisión de Codex (13/10) incorporada
>      (13 hallazgos). Sigue: OK de Dueño (todavía no lo dio) →
>      construir. Ver `## Próximos pasos` del plan.
>   4. Horario por dentista desde la base (hoy copiado en 5 lugares):
>      `futuras mejoras/horario-de-atencion-configurable.md`, "Actualización
>      2026-10-12".
>   5. Aviso de derivación por Chatwoot (asignar la charla y texto "contestale
>      desde la app"): `today's plan/pase-a-produccion.md`, decisión 5, bloque
>      🟡 del 12/10.
>   6. Tema **46** (Renegociación dice "Dentech", tamaño S, bloquea la
>      salida): `today's plan/hallazgos-documentacion.md`.
>   7. Tema **48 🔴** (16/10): el paciente no puede reagendar un turno que
>      no sacó en esa conversación (`Consultar mis turnos` no da
>      `dentista_id` ni `tratamiento_id`; el bot deriva). Pega en el "lo
>      movemos" del recordatorio: **bloquea la salida**. Tamaño M
>      (sub-workflow + prompt del Cerebro), plan nuevo:
>      `today's plan/hallazgos-documentacion.md`, tema 48; caso A7b de
>      `pruebas/casos.md`.
>   En paralelo, de Dueño: leer y aprobar `cuestionario-clinica.md`. Después:
>   herramienta del formulario y contrato de datos
>   (`pase-a-produccion.md`, `## Próximos pasos`, punto 6).
> - Después: dashboard (panel web, memoria "panel central y estadísticas") y,
>   por su cuenta, el sistema ICM personal (fuera de este proyecto).
>
> **Decisiones de Dueño vigentes (06/10):** publicar con un OK **por tanda**;
> tema 3 (grounding) apagado hasta después del 15/10
> (`futuras mejoras/plan-verificar-grounding.md`, "Estado al 2026-10-06").
> Detalle de las tandas 1-3 en `archivo/handoff-hasta-2026-10-12.md`.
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
> | ~~Mensaje para los dentistas del 26/09~~: **no mandar**, lo reemplaza el cuestionario (12/10) | `today's plan/cuestionario-clinica.md` |
> | Stock: paso 42 sin diseñar; retest de la lista de compra con datos reales | `today's plan/control-de-stock.md`, `### Escalón 3 — listas de compra` (Etapa 2) y bloque `🟡 Pendiente (2026-09-28)` de `### Diseño de nodos — paso 41` |
> | Skills del proyecto: sigue la etapa B (Dueño cuenta su flujo) | `today's plan/skills-del-proyecto.md`, `### Hoja de ruta del resto del plan (Dueño, 2026-09-28)` |
> | Portugués: arrancar por el escalón 2b | `today's plan/idioma-portugues-switch.md`, `## Escalones` |
> | Plan Omega (cerrar planes viejos) | `today's plan/plan-omega.md`, `## Fase 0` |
> | Plan de seguridad del sistema entero (anotado, sin diseñar) | `today's plan/defensa-de-seguridad.md`, `## Ampliación pedida (2026-09-29): plan de seguridad del sistema entero` |
>
> **Pendientes de Dueño (sueltos):** (15/10) generar una clave de API de n8n
> nueva y reemplazarla en `~/.codex/config.toml` (`n8n-mcp`) y donde la use
> Claude: la de `n8n-mcp` quedó a la vista en una conversación al revisar la
> config de Codex; mail a license@n8n.io (antes de la
> clínica 2, texto en `manual-instalacion.md`); ver el disco del VPS en
> Easypanel/Hostinger; borrar `ZZ Sub prueba` en n8n (quedan además 4 filas de
> memoria `zz-prueba-e1b` que `db.py` no puede borrar); decidir el push a
> GitHub; re-clonar el repo en otras copias y cargar `SUPABASE_PROJECT_REF` en
> la nube; RLS desactivado en `n8n_chat_histories` (avisado, sin decidir; en
> el esquema base de las clínicas nuevas ya va prendido). La
> credencial OAuth de Google Calendar está en modo Testing y vence sola: el
> arreglo de fondo va con el pase a producción.
>
> **Datos de prueba:** solo cliente 35 y dentista 36. El 36 **no tiene
> consultorio** (stock devuelve 0 insumos; para leer stock usar el 9; para
> escribir, preguntarle a Dueño). El número de Dueño está en la ficha
> **paciente 13**: antes de cualquier prueba con su número real, preguntarle
> en qué ficha está. **⚠️ Desde el 13/10 su número está en la ficha 9
> (Dentista A, consultorio 1)**; la 10 (Dentista B) y la 13 tienen
> números falsos. Así los avisos de Stock 42/43 no les llegan a los
> dentistas reales. Mientras dure, Dueño le escribe al bot como dentista.
> Para volver atrás: `config/revertir-numeros-dentistas.local.md`. El turno 114 (cliente 7) es de antes: no tocarlo.
> `ritmo_tratamientos` tiene una semilla de prueba y `proxima_compra` está en
> NULL.
>
> **Cómo se mantiene este archivo (desde el 09/10):** el bloque "SEGUIR POR
> ACÁ" se **reescribe**, no se apila. Lo que queda superado va a
> `pickup/handoff/archivo/` el mismo día, no se deja marcado como
> "(Anterior)". Tope: ~150 líneas. Historial en
> `archivo/handoff-hasta-2026-10-08.md`, `-2026-10-12.md` y `-2026-10-13.md`
> (no se leen por defecto).
>
> **Si hay varias conversaciones en paralelo:** cada una agrega su propio
> bloque y vuelve a leer el archivo justo antes de editarlo. Nunca reescribir
> el archivo entero sin releerlo.
