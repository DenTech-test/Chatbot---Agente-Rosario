# RETOMAR AQUÍ — hallazgos por tandas (estado al 2026-10-12)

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
>    Dueño, 09/10).** Commit hecho (c3b4d90). P4 se cerró con el punto 3.
>    Temas nuevos **42** y **43** en `hallazgos-documentacion.md`.
> 2. ✅ **Tema 41** — hecho dentro del punto 3. El **tema 38** sigue en
>    prioridad 2 (con el panel web, opción b).
> 3. ✅ **(12/10) Tanda de Renegociación CERRADA** (temas 44, 39 = 10 de
>    auditoría, 40 parte del cron, 11 de auditoría, 41 y P4): los 7 workflows
>    publicados con OK de Dueño (~01:32 UTC) + `Avisar derivación a dentista`
>    (11/10); borrador T1-T11 ✅ (T5c no reproducible), bandeja ✅, monitoreo
>    de Codex 23/23 ✅, documentado (Codex, 54 archivos) y plan archivado en
>    `Archivo/Renegociación de turno/planes/2026-10-12.md`. Base limpia.
>    Commit hecho (`3f865fe`). **Prueba real de Dueño ✅ (12/10, 05:07 UTC)**:
>    dirección sin derivar, consulta y reclamo derivados con aviso solo al
>    36 (resultado al final del plan archivado; limpieza hecha). Dueño:
>    sacar en Chatwoot las etiquetas `prueba` (en la conversación equivocada
>    y en la 136), `necesita-dentista` de la 136 y `necesita-dentista` de su
>    conversación (la 7, la puso esta prueba). **Tema nuevo 45** en
>    `hallazgos-documentacion.md` (si falla `Detectar turnos afectados`, el
>    bloqueo queda pero el dentista oye "no pude"; no es de la tanda, a
>    decidir).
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
> **▶️ SIGUE (12/10, tarde): guía de instalación en marcha.** La prioridad 1
> de arreglos está cerrada (salvo el punto 4, que es de Dueño).
> - ✅ Instalación partida en **dos guías** (pedido de Dueño): la del técnico
>   es `today's plan/manual-instalacion.md` (línea de tiempo del alta, paso
>   2.0, candado del contrato, líneas "Espera al cliente: Cn") y la de la
>   clínica es `today's plan/guia-instalacion-cliente.md` (C1-C7, sin jerga).
>   Decisiones de Dueño: el stock inicial lo cuenta la clínica, el aviso a
>   pacientes lo publica la clínica con nuestro texto, emails de Google.
> - ✅ Pieza 0.1 en borrador: `config/esquema-base.sql` (columnas comparadas
>   contra la base: iguales; con los 17 índices del tema 32; RLS prendido en
>   `n8n_chat_histories`, que Dueño puede revertir). **Falta correrlo en un
>   proyecto vacío** (DEV o simulacro; Docker Desktop estaba cerrado).
> - ✅ Pieza 0.2 en borrador: `config/credenciales-plantilla.json` (las 9
>   credenciales que usan los workflows activos y los crons de Stock, con
>   marcadores). Salió la **0.2b** (pasar 9 nodos de Google de OAuth a
>   cuenta de servicio, tamaño M, después de 1.6). Dos valores ⚠ a copiar de
>   DEV la primera vez (`ssl` de Postgres y el header de `descargar audio`).
> - ✅ Pieza 0.3: `scripts/exportar_workflows.py` (42 workflows de
>   `node-list-sistema.md`, versión publicada, `--destino <ficha>` cambia los
>   valores de la clínica; paquete en `exportes-n8n/`, fuera de git).
>   Probado con ficha falsa; falta importarlo en el simulacro. A la ficha
>   local le falta la sección "Instancia" (la fila "Cuenta de Chatwoot (id)"
>   hace que el script cambie `/accounts/<n>/` solo).
> - ✅ (12/10) Pieza 0.7, **contenido del cuestionario** en borrador:
>   `today's plan/cuestionario-clinica.md` (bloques A-F, precargado para la
>   clínica actual; reemplaza la sección 6 de `3-info-necesaria-del-dueno.md`).
>   Decisiones de Dueño: formulario (la herramienta se elige con el contenido
>   cerrado), el dentista contesta derivaciones desde Chatwoot, el bot da
>   precios, recordatorios configurables. **Principio nuevo:** lo que la
>   clínica elige ya está construido con parámetros; su respuesta solo cambia
>   valores (memoria `feedback_clinica_elige_valores`).
> - **▶️ SIGUE: crear los planes que salieron del cuestionario, cada uno en
>   una conversación nueva** (pedido de Dueño, para no mezclar contextos).
>   Todos van antes de la salida. En orden:
>   1. **Stock pasos 42 y 43 — YA** (Dueño: "nos ponemos YA"): **plan
>      escrito (12/10)** en `today's plan/stock-lista-y-criticos.md` (L,
>      etapa 1). Nada construido (pedido de Dueño). Sigue: Dueño lo lee →
>      revisión de Codex → OK → construir. Ver `## Próximos pasos` del plan.
>   2. Recordatorios configurables: **plan escrito (12/10)** en
>      `today's plan/recordatorios-configurables.md` (L, etapa 1, no depende
>      de Stock). Nada construido. Sigue: Dueño lo lee → revisión de Codex →
>      OK → construir. Ver `## Próximos pasos` del plan. Salió el **tema 47**
>      (el bot no ve los avisos que se le mandan al paciente) en
>      `hallazgos-documentacion.md`.
>   3. Precios: `futuras mejoras/precio-tratamientos.md`, "Decisión 2026-10-12".
>   4. Horario por dentista desde la base (hoy copiado en 5 lugares):
>      `futuras mejoras/horario-de-atencion-configurable.md`, "Actualización
>      2026-10-12".
>   5. Aviso de derivación por Chatwoot (asignar la charla y texto "contestale
>      desde la app"): `today's plan/pase-a-produccion.md`, decisión 5, bloque
>      🟡 del 12/10.
>   6. Tema **46** (Renegociación dice "Dentech", tamaño S, bloquea la
>      salida): `today's plan/hallazgos-documentacion.md`.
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
> **Pendientes de Dueño (sueltos):** mail a license@n8n.io (antes de la
> clínica 2, texto en `manual-instalacion.md`); ver el disco del VPS en
> Easypanel/Hostinger; borrar `ZZ Sub prueba` en n8n (quedan además 4 filas de
> memoria `zz-prueba-e1b` que `db.py` no puede borrar); decidir el push a
> GitHub; re-clonar el repo en otras copias y cargar `SUPABASE_PROJECT_REF` en
> la nube; RLS desactivado en `n8n_chat_histories` (avisado, sin decidir; en
el esquema base de las clínicas nuevas ya va prendido). La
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
> "(Anterior)". Tope: ~150 líneas. Historial en
> `archivo/handoff-hasta-2026-10-08.md` y `archivo/handoff-hasta-2026-10-12.md`
> (no se leen por defecto).
>
> **Si hay varias conversaciones en paralelo:** cada una agrega su propio
> bloque y vuelve a leer el archivo justo antes de editarlo. Nunca reescribir
> el archivo entero sin releerlo.
