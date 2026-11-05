# RETOMAR AQUÍ — planes previos a la salida (estado al 2026-10-20)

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
> **🟢 (03/11, sonnet2) Clave de OpenAI nueva cargada (service account): el
> bot vuelve a contestar** (Clasificador sin 401, ejec. 19860-19864).
>
> **🟡 (05/11, Opus) Tanda 4 de stock: documentación revisada y plan archivado;
> solo falta 1 mensaje real de Dueño por WhatsApp.** Todo commiteado.
> Hecho: Dueño decidió que "barbijos media caja" pregunte si el cambio es grande;
> `Consultar stock` y `Stock` v18 publicados (versiones anteriores `7eb6d03b` y
> `073d4009`); E1-E14, N1, C14 y C15 ✅ y base limpia; monitoreo ✅; hallazgos,
> triage, casos y paso 46 marcados. E15 pasó a la prueba general. Saldo de OpenAI
> antes de las pruebas: US$4,70, y se mandaron 20 mensajes. **04/11:** las notas y
> filas coinciden con n8n; Codex había borrado roles y advertencias en 52 notas, ya
> reparadas (no hace falta retomar a Codex). **05/11:** muestra revisada sin
> problemas y lección de Codex sumada a `encargos.md` y a la skill `ciclo`. **Sigue:**
> Dueño manda un mensaje real (ej. `cuántos guantes hay?`) y lo reviso con `/revisa`.
> Plan
> `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`, `### Próximos pasos de
> la Parte 2`, paso 7, bloque `**Cierre del 05/11`. Los 6 crons siguen en borrador y
> apagados.
>
> **📋 (05/11, Opus) Cambio del handoff decidido con Dueño, sin empezar:** un solo
> `latest.md` con pendientes en una o dos líneas, historia por día en
> `pickup/handoff/archivo/` y tope real en `/cerrar`, en vez de un handoff por día.
> Va en una conversación nueva, después de cerrar la tanda 4 y en este orden:
> inventario de cada entrada sin editar, revisión de Dueño, diseño sin editar, cambios.
> Regla: lo que esté escrito solo en el handoff pasa primero a su plan. El detalle
> está en este bloque porque todavía no tiene plan: se escribe al arrancar.
>
> **🟢 (31/10-01/11, Opus) Tanda 1 del triage (turnos) PUBLICADA.** 🟡 18,
> 19, 12, 13 y 🟠 5 (texto vacío) arreglados en `Cancelar turno`,
> `Cancelar turno (renegociación)`, `Detectar turnos afectados` y `Buscar
> paciente por nombre`: Codex construyó, el revisor Sonnet dio "Coincide",
> la parte A sin OpenAI y A11-A12 (Vencer) quedaron todas ✅, y se publicó
> con OK de Dueño. La sospecha de recordatorios en Reagendar se descartó
> (decisión 5). La tanda ya no está abierta. **Sigue:** etapa 7 (patrones,
> documentación por Codex, archivar el plan); la parte B quedó en
> `pruebas/casos.md` `## Prueba general pendiente`. Plan
> `today's plan/turnos-antes-de-salida.md`: encabezado y `## Próximos pasos`.
>
> **🧹 (29/10, Sonnet) Triage de pendientes hecho y limpieza de documentos.**
> Cruzó el plan maestro, la auditoría del 26/10, `hallazgos-documentacion.md`
> y `futuras mejoras/`, y repartió lo que no tenía dueño en 5 tandas (turnos,
> fotos/audio, paso 46 de stock, 2ª clínica, `google-oauth-produccion`).
> **Sigue:** planificar cada tanda en una conversación nueva (decisión de
> Dueño); la primera es la de turnos (🟡 18, 19, 12, 13 y 🟠 5 con texto
> vacío). Ojo: los temas 16 al 19 y 21 de hallazgos están arreglados **solo
> en el borrador**, no en producción. Detalle:
> `today's plan/triage-pendientes-2026-10-29.md`, `## Próximos pasos`. De
> paso, `/pasar` se usó en vivo: dos encargos (a `sonnet-prueba` y a `opus`)
> llegaron por `SendMessage`; falta que Dueño confirme que las dos sesiones
> los resumieron y esperaron el OK (`plan-mods.md`, Mod 11).
>
> **🟢 (03/11, sonnet1) Obra social, Ronda 1: PUBLICADA.** El filtro "quién
> toma la obra social" quedó activo en `Consultar disponibilidad`
> (`fcabb10f`) y `Agendar turno` (`1a17130e`), con OK de Dueño y sin esperar
> la clave de OpenAI. Sin ejecuciones en error después de publicar. Cerebro
> sin tocar (prompt v44 sin cargar); `mismo_dentista` y `pide` siguen
> apagados, así que el bot se comporta igual. Para volver atrás: versiones
> `c4c5bba8` y `88cfcdce`. **Sigue:** parte B con OpenAI (que el Cerebro
> pase `cliente_id` y `como_particular`, y el prompt v44 con `pide`), con la
> clave nueva. Plan `today's plan/obra-social.md`: `#### Resultado de la
> ronda 1` y `## Próximos pasos` paso 4. Además, reconfirmar la obra social
> pasa a cada 180 días por defecto (tabla de la reunión, O6, y "Valores por
> defecto sugeridos").
>
> **🟠 (31/10, opus3) Reagendar con otro dentista: plan listo, falta OK al
> encargo.** Revisado por Codex (14 puntos incorporados). Ya se publicó la
> Ronda 1 de obra social (03/11) y la tanda 1 de turnos; falta que estén
> publicados el 🟠 4 y el resto de la tanda de obra social. Plan
> `today's plan/reagendar-con-otro-dentista.md`: encabezado, `## Secuencia`
> y `## Próximos pasos`.
>
> **(29/10, Opus) Historia de la tanda de obra social:** construida y validada, parte A ✅. La función queda apagada para esta clínica:
> el bot hace lo de hoy y se prende después, cargando valores. Pasos 2-5
> hechos por Codex en borrador, sin publicar:
> - workflow nuevo `Guardar obra social`;
> - 4 sub-workflows;
> - Cerebro con prompt v43 (módulos por clínica en `armar-prompt.py`).
>
> **Tanda abierta:** no editar en n8n esos 6 workflows. ✅ (29/10) Parte A
> de `## Verificación` hecha sin OpenAI, todo en verde y limpieza hecha.
> Dueño reconectó la credencial de Google Calendar, que había vencido y
> rompía también el bot publicado. Pendientes antes de prender
> `mismo_dentista` o `pide`: `obra-social.md`, `## Próximos pasos` paso 4.
> `asignar-dentista.md` apunta ahí. **Pregunta abierta para Dueño:** el
> prompt lleva su nombre completo en una nota interna (antes, solo el
> nombre de pila); el script lo toma de la ficha.
>
> **💡 (28/10) Idea anotada, sin trabajo pendiente:** avisar al dentista del
> paciente **y a los de su mismo sillón** (hoy se avisa a uno o, si el paciente
> no tuvo turnos, a todos). Dueño: no hace falta para la clínica actual.
> Detalle y por qué no se filtra por consultorio a un paciente sin turno:
> `futuras mejoras/derivacion-a-dentistas.md`, `## Pendiente de diseñar
> (2026-10-28): avisar al sillón del dentista, no solo a él`. Se reabre junto
> con `today's plan/asignar-dentista.md` (M1) o con una clínica de varios
> sillones. Aclaración para el cuestionario: el aviso de derivación lo manda el
> bot desde la línea de la clínica (el paciente nunca ve el número del
> dentista); el texto de `cuestionario-clinica.md` (sección D, "Cómo funciona…")
> se puede precisar así si Dueño quiere.
>
> **🔍 (28/10, Sonnet) Relevamiento BSUID (pacientes sin teléfono) hecho en
> solo lectura.** Hoy un paciente solo-BSUID rompería `Crear cliente nuevo` y
> el insert a `mensajes_historial.telefono` (NOT NULL); el rol cae en
> "cliente". Nada cambiado en n8n ni en la base. **Falta:** versión real de
> Chatwoot y en cuál quedó el arreglo (la mira Dueño en el panel), leer los
> nodos no revisados y probar en DEV un webhook solo-BSUID; con eso se decide
> la columna de id alternativo. Resultado y lista de nodos:
> `today's plan/lecciones-agentkit.md`, `**Resultado del relevamiento (28/10,
> Claude, solo lectura)**` (dentro de la decisión 5); pendientes:
> `## Próximos pasos`, ítem 1. También abierto: `n8n_chat_histories` sin RLS
> (aviso de Supabase, sin tocar).
>
> **🟡 (28/10) Mod 11 `/pasar`:** uso 1 **construido** (Sonnet, esfuerzo
> medio; Dueño eligió el comando slash) en `~/.claude/mods/sala-equipo/` v0.2.0:
> `/pasar <sesión> <tema>` hace que Claude arme y mande un encargo con punteros
> a la otra sesión, que resume y espera el OK. Validación, tipos y 8 tests ✅.
> **Sigue:** prueba real con dos sesiones con `/rename` (carga al reiniciar);
> después, si anda y se usa seguido, el uso 2 ("terminé, commiteá vos", roces
> con candado y `/cerrar`), sin construir. Detalle: `plan-mods.md`,
> `### Mod 11 — /pasar (encargo de contexto)`.
>
> **🧪 (27/10) Banco de modelos baratos (Cerebro con `gpt-6-luna`):**
> **Luna pasa** (27/10): 129 respuestas (28 casos + 10 difíciles, repetidos),
> 0 errores graves. **Decisión de Dueño:** las pruebas del Cerebro van con Luna;
> si falla un caso importante, se evalúa 6.1 Terra; 5.6 Terra no se usa más.
> ✅ Luna ya está en el **borrador** del Cerebro (junto con v42, sin publicar;
> validado y probado con 1 mensaje). Sale con la prueba general (`casos.md`,
> fila "Cerebro con gpt-6-luna"). Plan `today's plan/banco-modelos-baratos.md`,
> `## Próximos pasos`, paso 7.
>
> **☁️ (27/10) Las RUTINAS gastan el plan, no el crédito de la nube.** Las 3
> corridas de la madrugada (prueba del entorno, auditoría de 27 workflows,
> orden de la prueba general) fueron por rutina y se llevaron ~7 % del uso
> semanal de Dueño; el crédito quedó en US$94 (vence el 5/11). **Nada de
> rutinas:** lo que corra en la nube va como sesión común en el entorno
> `auditoria`, probando antes con algo chico. Las 3 rutinas están apagadas y
> no corren solas; Dueño las borra a mano (desde una sesión no se puede).
> Detalle y resultados: `today's plan/auditoria-nocturna.md`, `## Etapa 2`,
> escalón 6 (⚠️ 27/10). ✅ (27/10) Reporte de la auditoría (🟠 8 · 🟡 13 ·
> 🟢 6) y orden de la prueba general leídos y traídos a master
> (`auditoria nocturna/reportes/2026-10-26.md`, `pruebas/orden-prueba-general.md`);
> filas 4 y 5 de `reunion-y-salida.md` anotadas. ✅ (27/10, Opus) 🟠 1 y 7
> **no hacían falta** (1 ya arreglado el 26/10, ejec. 18874; 7 no pasa, ejec.
> 18183). 🟠 3 y 4 (más Agendar/Reagendar del dentista, decisión de Dueño):
> **construidos por Codex y validados ("Coincide"), en borrador sin publicar**.
> **Sigue:** etapa 4, 16 casos sin OpenAI un día hábil entre 10 y 19 hs →
> OK de Dueño para publicar. Plan `today's plan/arreglos-auditoria-26-10.md`
> (encabezado + `## Verificación`). Tanda abierta: no editar en n8n Agendar,
> Reagendar, Agendar/Reagendar/Cancelar (dentista). El 2 y el 6 antes de la
> salida; recargar ~US$5-10 de OpenAI antes de la sentada. Los 🟡/🟢 sin
> repartir todavía. **🟠 2 (28/10, madrugada, Opus): plan escrito**, con una
> decisión de Dueño: el bot **entiende las fotos** (rama de imagen en
> `Recepción anterior` con `gpt-4.1-mini`; salud → deriva, contexto → lo
> suma, pregunta → contesta; precio de otra clínica → solo el nuestro;
> comprobantes → "la clínica lo revisa"). Otros adjuntos y comprobantes
> confirmados solos, a `futuras mejoras/otros-adjuntos-y-comprobantes.md`.
> ✅ (29/10, Opus) Revisión de Codex (1-10) incorporada; `probar.py`
> tiene `--juntos` (texto y archivo en el mismo mensaje). **Sigue: OK de
> Dueño** → etapa 2. La etapa 4 va en dos partes: A con datos fijos por
> `test_workflow`, sin crédito; B publicada, por la bandeja, ~US$1-1,5. Plan `today's plan/fotos-en-recepcion.md`
> (encabezado + `## Próximos pasos`). **🟠 6 (28/10, Opus): plan escrito** y
> revisado por Codex (12 puntos incorporados): la marca va después del envío,
> reintento solo a las 13 y 17, y se suma el 🟡 16. OK de Dueño, construido
> por Codex y validado ("Coincide") el 28/10, en borrador. **✅ Etapa 4
> (29/10, Sonnet):** L1-L4 y R1-R2 pasaron, R3 leído; base limpia (detalle en
> `### Resultado` del plan; L5 sin probar, anotado en `casos.md` `## Prueba
> general pendiente`). **Sigue:** etapa 5 (Monitorear) y la 7, donde se marcan
> ✅ el 🟠 6 y el 🟡 16 del reporte del 26/10 y se anota en el paso 46 de
> `control-de-stock.md` que la lista se reintenta sola. No editar ese workflow en
> la pantalla de n8n. Plan `today's plan/lista-de-compra-marca-tarde.md`
> (encabezado + `## Próximos pasos`). Crons de stock apagados: no apura.
>
> **🗓️ (26/10) PRIORIDAD: reunión con los dentistas el mié 28/10 a la noche.**
> Plan `today's plan/reunion-y-salida.md`, `## Partes` (0-7, parte por parte,
> cada una arranca con su pregunta a Dueño). ✅ Partes 0 y 1 (push). 🟡 Parte 2:
> documento para los dentistas en borrador, falta la revisión de Dueño (link en
> el plan). ✅ (27/10) Documento revisado contra la auditoría (no promete nada
> roto) y con el plazo nuevo ("dos a tres semanas desde línea + llamada +
> cuestionario"); el formato del cuestionario lo arma Dueño en otra
> conversación; precio definido (memoria del abono). Lo que se promete para
> la salida: `reunion-y-salida.md`, `## Para la reunión y lo que se promete
> para la salida`. **Nuevo (26/10): parte 8**, cuatro funciones que pasan a la salida
> (obra social, turnos cada 30 min, "estoy demorado", derivar a otro dentista);
> la salida se corre. (26/10) Dueño repartió: una conversación hace la parte
> 3 (WhatsApp) y otra la 8. **Parte 8:** (b) turnos cada 30 min **pospuesta**
> (hoy ya son cada 15; se pregunta en la reunión, D12 del cuestionario); (c)
> "estoy demorado" **construida, validada y probada sin OpenAI** (workflow
> nuevo `Avisar demora a pacientes` `Yjdh37M8CtBZx34R` + Asesor v31, en
> borrador; lo que pide al bot va a la prueba general):
> `today's plan/estoy-demorado.md`. ✅ (26/10, Opus) (a) obra social y (d)
> derivar **diseñadas con opciones** para la reunión:
> `today's plan/obra-social.md` (O1-O6 = A7-A8) y
> `today's plan/asignar-dentista.md` (M1-M3 = D14 nueva del cuestionario);
> las preguntas ya están en el documento de los dentistas. Sin respuesta, las
> dos quedan en "lo de hoy". (29/10, Opus) La reunión no dejó valores: **se
> construyen igual**, apagadas para esta clínica (obra social decisión 9,
> asignar decisión 7); agente aparte de obras sociales descartado. Revisión
> de Codex hecha (18 puntos, incorporados en `obra-social.md`, `## Revisión
> de Codex (29/10)`; tanda conjunta L, prompt con módulos por clínica).
> ✅ (29/10) Encargo conjunto escrito: `obra-social.md`, `## Encargo
> conjunto` (6 workflows; `Agendar turno (dentista)` lo cubre un trigger) y
> `## Verificación`. ✅ OK de Dueño y migración 0002 aplicada (29/10).
> Permisos de `claude_pruebas` aplicados (29/10). **Sigue:** construir los pasos 2-5 encima
> del borrador actual del Cerebro (v42 + Luna). Los valores
> se cargan cuando la clínica conteste. (29/10) Problema viejo encontrado:
> al reagendar, el bot ofrece otro dentista pero `Reagendar turno` no puede
> cambiarlo. En esta tanda el bot deja de ofrecerlo; el arreglo completo
> tiene plan propio, `today's plan/reagendar-con-otro-dentista.md` (sacar el
> nuevo y cancelar el viejo dentro de `Reagendar turno`), para después.
> **Parte 3 (26/10):** ✅ WhatsApp anda de nuevo (Evolution reconectada,
> verificado con un mensaje de Dueño). **Sigue:** arrancar la cuenta del
> integrador (Meta tarda días): leer `integrador-whatsapp.md`, `## Próximos
> pasos`, y `pase-a-produccion.md`, `### 2. WhatsApp oficial…`; la última
> traba era que Twilio confirme por escrito los cargos de Meta. ✅ (26/10)
> Textos para Twilio y 360dialog listos (`integrador-whatsapp.md`, `## Mensajes
> para pedir las confirmaciones`); **falta que Dueño los mande** y anotar la
> respuesta en `### Respuestas`.
>
> **▶️ (26/10) Orden de Dueño para lo que no lo involucra:** 1) ✅ parte
> 2(c) (ya estaba cubierta en el documento de los dentistas); 2) ✅ textos
> para el integrador; 3) ✅ (26/10) lote de Codex de los hallazgos 45/52/53 y la documentación
> desfasada: publicado, documentado y archivado en `Archivo/asesor dentista/planes/
> 2026-10-26-lote-hallazgos-45-52-53.md`; la excepción del prompt del Asesor ya
> está en el borrador v31 (sale con v31 en la prueba general, `casos.md`,
> `## Prueba general pendiente`). **Le quedan a Dueño 3 limpiezas manuales:**
> insumos 20-21 (SQL Editor), eventos de Calendar del dentista de prueba 36, y
> la memoria de la charla 355; 4) ✅ (26/10) dejar diseñadas (a) obra social y (d) derivar, con opciones, para que la
> reunión solo cambie valores (`reunion-y-salida.md`, parte 8); 5) hallazgo
> de `armar-prompt.py` ✅ (26/10, reemplaza "Dentista A-D" y "Dueño"; `reduccion-tokens-openai.md`, `#### Escalón 5`,
> `**Hallazgo aparte**`). Tema 6/16 pospuesto a `futuras mejoras/`.
> El 4 conviene hacerlo con Opus (pide criterio de diseño), antes de la
> reunión del miércoles 28/10.
>
> **💳 (25/10) Crédito de OpenAI: Dueño cargó ~US$6,5, sin recarga automática.**
> (26/10) Saldo: US$5,61.
> El 25/10 se gastaron ~25 mensajes (temas 50/54). Antes de cada sentada con el
> bot, preguntarle a Dueño el saldo (platform.openai.com → Usage); si queda
> menos de US$1,5, no arrancar un bloque nuevo. Pruebas gratis descartadas
> (`futuras mejoras/pruebas-gratis-openai.md`).
>
> **🧪 (25/10) Decisión de Dueño: prueba general al final.** Con crédito se
> prueba solo lo que traba otra construcción; el resto se junta en una sola
> prueba general antes de la salida, cuando esté construido lo que falta.
> Lista y detalle por plan: `pruebas/casos.md`, `## Prueba general pendiente`.
>
> **Para revisar Dueño (22/10):** dentistas por Telegram (pacientes siguen
> por WhatsApp), evaluada y sin decidir:
> `futuras mejoras/telegram-para-dentistas.md`, `## Qué falta decidir`.
> Reservas por web tipo Calendly: **decidido NO ahora**, se sigue con el bot;
> queda como posible "plan económico" para clínicas que lo quieran:
> `futuras mejoras/plan-economico-reservas-web.md`.
>
> **▶️ (22/10, noche) Recuperar pacientes y consultas perdidas (temas 4 y
> 20 de ideas de reuniones): etapa 4 (Probar) a medias.** ✅ Construido
> y validado (22/10). ✅ **(23/10) Todos los casos sin OpenAI en verde y
> limpieza hecha**: `## Resultado de las pruebas sin OpenAI (23/10, …)` del
> plan. Ahí también queda anotado un cambio de la ronda 1 que no se había
> registrado: `Decidir si espera` mira solo la charla más reciente. **Falta,
> con crédito:** B8, B9, P1-P7, D1, X14-X16 y `casos.md`, en la misma
> sentada que los temas 50/54 → **pasó a la prueba general (25/10)**. ZZ nueva `ZZ Chatwoot API`
> (`Rx7W5fGHHtpDZn53`, para las etiquetas) que se borra en la etapa 7. Memoria
> del chat de estas pruebas ya borrada (y las 4 de `zz-prueba-e1b`).
> Lo de abajo es la historia de las etapas 1-3. Plan nuevo
> `today's plan/recuperar-pacientes.md`. ✅ Dueño contestó todas las
> preguntas; ✅ (22/10 noche) diseño completo escrito (L: migración, 6
> workflows nuevos, Cerebro v42 y Asesor v30; detalle en `## Encargo para el
> constructor` y `## Verificación`). ✅ R-1 contestada (b). ✅ Revisión de Codex incorporada (22
> hallazgos, `## Revisión de Codex`). ✅ OK de Dueño (22/10): construir ya;
> publicar Cerebro/Asesor y probar por la bandeja recién con 50/54 cerrados
> y crédito. ✅ Migración aplicada por Claude (con OK, Dueño fuera de casa)
> y verificada. ✅ Etapa 2: Codex construyó R1-R6 y K/L en borrador;
> prompts v42 (Cerebro) y v30 (Asesor) pegados y verificados. ✅ Etapa 3
> (Sonnet: coincide). **Tanda abierta: no editar en n8n
> el Cerebro ni el Asesor** hasta que se publiquen. Respaldos
> `respaldos-n8n/<id>-2026-10-22-1955.json`. Se construye antes de la salida (decisión de Dueño).
> D10 y D11 nuevas en `cuestionario-clinica.md` (para los dentistas).
>
> **De Dueño (sin fecha):** activar la recarga automática y revisar el tope de gasto de OpenAI (hoy US$20/mes,
> alertas 3/11/20; con pacientes reales cortaría el bot a mitad de mes,
> estimación ~US$80-135/mes; ajustarlo con la primera semana de producción,
> escalón 0 de `today's plan/reduccion-tokens-openai.md`); en Chatwoot,
> sacar las etiquetas `prueba` y `necesita-dentista` de la conversación 136
> (la 7 quedó resuelta el 20/10; si tiene `prueba`, sacarla). Tema **45** abierto en `hallazgos-documentacion.md`. Para gastar
> menos en pruebas: una sola sentada por tanda (el caché de OpenAI dura 30 min).
>
> **🆕 (25/10) Tema 22 (actualizar clínicas): plan con OK.**
> `today's plan/actualizar-clinicas.md`. **Requisito nuevo de la salida
> (Dueño):** armar DEV y la clínica de ensayo antes de que salga la clínica
> actual (la salida se corre unos días si hace falta). En paralelo,
> sin tocar n8n: ✅ (25/10) tanda A hecha (tablas de versión aplicadas en la
> base actual, A1-A3 en verde; A4 espera a DEV). Los scripts (tanda B)
> van después de la salida, solo en DEV. **Orden de Dueño (25/10):** primero
> terminar lo que falta del tema 22, cada cosa en una conversación nueva;
> recién después los temas 19, 11 y 6/16 de `ideas-de-reuniones.md`.
>
> **✅ (25/10, sin OpenAI) Tema 19, lista para vender: borrador hecho.**
> `Mapa de proyecto/acciones-para-vender.md` (funciona hoy / se prende en la
> salida / en prueba final / no prometer). **Falta de Dueño:** revisar el
> recuadro de arriba del archivo y pasárselo al socio, que elige el orden y
> los argumentos (si quiere, Claude lo publica como página con link).
> `ideas-de-reuniones.md`, `## Próximos pasos` paso 5.
>
> **✅ (25/10, sin OpenAI) Tema 11, dentista nuevo: procedimiento escrito.**
> `manual-instalacion.md`, `## Parte 3 — Cambios en una clínica que ya está
> andando` (3.1 alta; 3.2 baja, sin diseñar). Los workflows ya leen a los
> dentistas de la base; solo el prompt del Cerebro los tiene escritos a mano.
> **Falta de Dueño:** decidir la propuesta de sacarlos del prompt y, con la
> clínica, la baja (`ideas-de-reuniones.md`, `## Próximos pasos` paso 6).
> (26/10) Tema 6/16 (HighLevel y Hostinger Agent) **pospuesto por Dueño** a
> `futuras mejoras/highlevel-y-hostinger-agent.md`.
>
> **⏸ (25/10, noche) Plan de DEV + ensayo: ✅ OK de Dueño y bloque 2
> hecho; EN PAUSA hasta poco antes de la salida** (Dueño: el KVM 4 no se
> compra todavía, para no pagar un servidor sin uso; se retoma 1-2 semanas
> antes de la fecha, `## Próximos pasos` paso 3 del plan). Con esto el tema 22
> queda en espera y, por el orden de Dueño, **siguen los temas 19 (✅
> borrador), 11 y 6/16** de `ideas-de-reuniones.md`. `today's plan/armar-dev-y-ensayo.md` (L), etapa 2. Opción C: el VPS
> de 4 GB de hoy queda como DEV sin tocarlo y un KVM 4 nuevo va solo para
> producción; dominio para después (`### Pasar al dominio`). ✅ Bloque 2
> (Claude, validado por Codex): `probar.py`/`db.py --config <ruta>`, las dos
> `crypto` de la firma en la plantilla, `db.py` ya no muestra la contraseña en
> errores de conexión, y la semilla `config/semilla-ensayo.local.sql` (fuera
> de git). Detalle y nombres inventados de los dentistas en `#### Resultado
> del bloque 2`. Hallazgo: la migración de recuperar pacientes no está en
> `esquema-base.sql` ni numerada (V6 va a mostrar esa diferencia; al cerrar
> ese plan sale como `0002`). **Al retomar (cerca de la salida):** volver a
> armar la semilla, bloque 0 (Dueño: KVM 4 + snapshot de DEV) y el bloque 1
> en una sesión de paneles. Ojo aparte: la
> salida necesita el integrador de WhatsApp (Meta tarda días) y hoy no hay
> cuenta.
>
> **✅ (25/10) Temas 50 y 54 CERRADOS** (los 6 workflows de turnos responden
> siempre con su `Responder…` al final y Agendar/Reagendar del paciente miran el
> horario). 3ª sentada por la bandeja todo ✅, monitoreo de Codex ✅, docs por
> Codex, limpieza hecha. A13-A15 van a la prueba general. Plan archivado:
> `Archivo/Agendar turno/planes/2026-10-25-respuesta-y-horario.md`. ✅ (26/10)
> WhatsApp anda de nuevo (Evolution reconectada; el mensaje de Dueño llegó,
> ejec. 18914/18915). El mensaje real de sacar y cancelar un turno pasó a la
> prueba general (`casos.md`).
> **✅ (25/10, noche, sin OpenAI) Lo que destrababan 50/54: construido,
> probado por ZZ y PUBLICADO con OK de Dueño.** (1) Avisos de cambios de turno:
> los 6 workflows (`avisos-cambios-de-turno.md`, `## Etapas 2-4 de los 6
> workflows`; ronda 1: la fecha anterior salía un día antes). (2) Firma, paso
> B "bloquear" (`firma-webhook-entrada.md`, `### Paso B publicado`; R5-R5c ✅;
> R6 ✅ 25/10, ejecuciones 18783 y 18792 con firma válida). (3) Arreglos chicos de seguridad,
> hallazgos 1 y 3 (`defensa-de-seguridad.md`, `## Arreglos chicos de turnos`;
> el 2 se cierra con la tanda 4 de stock, el menor del SQL ya lo cubría el tema
> 54). Lo que pide al bot, a la prueba general (`casos.md`). Los tres siguen en
> la etapa 4 hasta esa prueba; después 5-7. **De Dueño:** borrar 4 eventos
> "Bloqueado" del calendario de pruebas del 36 (2/11 10-11 y 15-16, 3/11 desde
> las 9, 4/11 hasta las 9:30).
>
> **▶️ Firma del webhook de entrada (riesgo 4), sin OpenAI (22/10):** plan
> `today's plan/firma-webhook-entrada.md` (M, Codex construye), etapa 1 con
> la revisión de Codex incorporada; ✅ OK de Dueño (22/10). ✅ (23/10)
> credencial `ZZ firma prueba` y `ZZ Probar firma webhook` (`Q3DKIBb4Zzylsfdv`,
> publicada): casos Z1-Z13 en verde (`## Resultado de la prueba suelta`).
> ✅ Claves de Integraciones → Webhooks en 2 credenciales. ✅ **Paso A
> ("solo mirar") construido por Codex, validado (Sonnet: coincide) y
> PUBLICADO en `Recepción anterior` y `Devolver charla al bot` (23/10,
> 18:52 UTC).** R1-R3 ✅: con mensajes reales de Chatwoot la firma da bien en
> los dos (las claves son las correctas). ✅ (25/10) R4 sin OpenAI (V1, V5,
> V5c, V8, 1ª mitad de V10; `### R4 sin OpenAI` del plan). **Falta, con
> crédito:** V6, V7, V8b, V9, 2ª mitad de V10, V11, V12 y el audio de R4b → **prueba general**. ✅ (25/10) R4b por la bandeja (firma true en paciente y dentista): **el paso
> B ("bloquear") quedó publicado el 25/10 (R6 ✅)**. Si llega un Telegram "no viene firmado" de
> esos dos workflows, revisar antes de seguir. La `ZZ` sigue publicada (se
> borra en la etapa 7 con su credencial). Dato clave: Chatwoot ya firma todo lo que llega (1.756 de 1.756).
> Hecho el 22/10 sin
> OpenAI: S6 de la tanda 4 ✅, costo por clínica provisorio (escalón 4) y
> lectura del SQL de todos los workflows.
>
> **▶️ Seguridad (cubo 1, #5), en paralelo: etapa A casi cerrada (21-22/10,
> noche).** Hecho: contraseñas propias + 2FA (Google, Hostinger, Easypanel,
> n8n, Supabase, Chatwoot), Bitwarden, snapshot, backups semanales, **SSH
> solo con clave**, **firewall 22/80/443** (3000 cerrado), Chatwoot con
> registro cerrado y claves de cifrado, clave de n8n en Bitwarden; todo
> probado desde afuera. Detalle en `today's plan/defensa-de-seguridad.md`,
> `## Etapa A — avance`. **Falta (Dueño retoma el 22/10):** paso 7
> (re-exportar Bitwarden cifrado al pendrive y borrar el export viejo y el de
> Descargas), mirar logs de `chatwoot-sidekiq`, 4b (actualizaciones de
> Ubuntu, a una hora sin pacientes) y **4c** (23/10: fijar la versión de
> Chatwoot, hoy en `:latest`, en el mismo momento que el 4b; mismo archivo,
> `Próximos pasos de la etapa A`). ✅ (23/10) Aviso de Hostinger por PHP:
> no aplica (sin PHP en el servidor ni en los contenedores). Después, etapa B (firma del webhook,
> pruebas de prompt injection, tope de OpenAI).
> Ojo: la terminal web de Hostinger rompe los comandos **pegados**
> (`^[[200~`). ✅ (22/10) SQL de todos los workflows leído: sin inyección y
> con los datos ajenos protegidos; un menor nuevo (`dentista_id` sin chequear
> en Agendar paciente). Detalle en `## Lectura del SQL de todos los
> workflows (22/10)` del mismo plan. Hallazgos 1 y 3:
> publicados el 25/10; el 2 va con la tanda 4 de stock.
>
> **(20/10) Ideas de reuniones clasificadas y priorizadas:** 23 temas en
> tres cubos (bloquea la salida / la venta / después).
> `today's plan/ideas-de-reuniones.md`, `## Tabla resumen` y `## Pendientes
> de la discusión`. ✅ (21/10) Pasada de avisos del #15 hecha, solo lectura
> (`## Pasada de avisos`): 5 huecos. Dueño eligió la opción b (avisar al
> dentista solo si el turno es dentro de 24 h; renegociación siempre). Huecos
> 1, 2 y 3 en plan nuevo `today's plan/avisos-cambios-de-turno.md` (L, etapa
> 1 ✅ con OK de Dueño 21/10, revisión de Codex incorporada; sigue la etapa 2).
> ✅ **(21/10 noche) Adelanto sin OpenAI hecho y publicado:** migración
> `clientes.aviso_cambios_horas` aplicada, workflow nuevo `Avisar cambio al
> dentista` (`30sSU3xC2lEeiRWb`, S1-S14 ✅ por ZZ) y `Detectar turnos
> afectados` ya no se corta con un paciente sin charla (Telegram para
> avisarle a mano). Detalle en el plan, `### Adelanto parcial`. **El resto (los
> 6 workflows): publicado el 25/10** (ver el bloque de 50/54). El
> caso 10 del plan, con crédito, va a la prueba general.
> **Seguridad etapa A (21/10 noche):** Dueño dice que "ya está quedando"; al
> retomar, preguntarle qué quedó hecho (backups de Hostinger → firewall
> 22/80/443 → Chatwoot) y verificar desde la PC (puerto 3000 cerrado, n8n y
> Chatwoot arriba). SSH con clave y lo que depende de él, solo con la laptop.
>
> **Prioridad 2 — NO se borra, queda para el domingo o la semana que viene:**
> - ✅ (25/10) "No atiendo ese día": documentación revisada contra n8n (ya
>   estaba; 4 datos corregidos) y plan archivado en
>   `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`
>   (`## Próximos pasos`, paso 7).
> - **Tanda 4, crons de Stock:** subs publicados el 01/11 junto con la
>   Parte 2 (ver la entrada del 31/10-01/11 arriba).
> - Segunda clínica: temas 15, 32 y 14 (con el pase a producción).
> - Tema 38 (`modificado_por` mal escrito): con el panel web, opción b.
> - Pospuestos y baja prioridad: tema 3 (grounding, después del 15/10), 4
>   (con el plan de tokens), 30 (webhook viejo), 8 (preguntas sueltas a, b,
>   c, d, e, g), 13 de auditoría final (menores) y lo menor de `unaccent` del 31.
> - Caso 8 de los audios (`respuesta-rapida-dentista.md`, bloque de abajo).
> - Auditoría en la nube (lista desde el 19/10, a mano): hallazgos 50-53 en
>   `hallazgos-documentacion.md` (el **50** va antes de la salida); falta
>   confirmar que el botón anda con la rutina en pausa. Plan
>   `today's plan/auditoria-nocturna.md`, escalones 5 y 6 de `## Etapa 2`.
> - Plan B si OpenAI no responde (capas 2 y 3, prioridad baja: mensaje fijo
>   + aviso, y Sonnet de respaldo): `today's plan/pase-a-produccion.md`,
>   decisión 8, Monitoreo, bloque "Si OpenAI no responde".
> - **⚠️ Importante (19/10): cambiar la contraseña de `claude_pruebas`**
>   (Supabase + `config/pruebas.local.json`). El 19/10 la cadena de conexión
>   entera, con la contraseña, quedó impresa en una conversación de Claude.
>   Dueño lo dejó para después. **Volvió a quedar impresa el 25/10** (Claude
>   leyó `config/pruebas.local.json` sin tapar el campo `db`). Al cambiarla,
>   Claude prueba que `db.py` y `probar.py` sigan conectando.
> - **Mods de Claude Code (26/10): 1-4a y 6-9 ✅ con prueba real** (6, 7, 8 y
>   9-principal probados el 26/10). **No se le dedican más sesiones:** lo que
>   queda sale en el uso diario: aviso de caché del 4b, casos (b)-(d) del
>   candado (5) y el piloto del 10 (subagentes `lector`/`revisor` con 3 tareas
>   reales de mucha lectura, medido con `/costos`; prueba también los
>   subagentes del 9). Con eso se archiva el plan. Detalle en `plan-mods.md`,
>   `## Próximos pasos` paso 15. Guía de uso para Dueño: `guia-mods.md` (no
>   se lee sola, no gasta contexto). (26/10, noche) Mod 8: aclarado que pasarse
>   tareas entre sesiones (`@nombre`) viene de fábrica y no se construye; la
>   cadena de roles del PDF no entra (`guia-mods.md`, `## Sesiones que se
>   pasan tareas`). ✅ `/standup` ya no espera a una sesión ocupada: contesta
>   su mod al instante con una línea ⏳ (prueba real OK). Sin probar todavía:
>   la parte del tablero en esa línea (`plan-mods.md`, paso 15, último ítem).
> - (22/10) Guía "Captain" evaluada: descartada; fila en
>   `nutrición/bandeja.md`, `## Evaluadas`. Nada pendiente.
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
>   ✅ Cerrados (detalle en cada plan archivado; lo superado, en
>   `archivo/handoff-hasta-2026-10-20.md`): Stock 42/43, Recordatorios, temas
>   46, 48 y 49, Precios, **Horario por dentista y Aviso de derivación (20/10,
>   con prueba real de Dueño por WhatsApp ✅)**. Temas nuevos 54 y 55 en
>   `hallazgos-documentacion.md`. De Dueño: archivar `ZZ Prueba reintento`
>   (`JrclguBIqG5NFYWB`) y mirar la red del VPS (conexiones a Supabase de ~4 s
>   y fallas de DNS, tema 55).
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
> | Banco del Asesor `low` contra `high` (planificado, nada armado) y escalón 6 (banco de modelos baratos para el Cerebro; sumar Haiku 5.5 como candidato para Stock y Asesor) | `today's plan/modelo-por-agente.md`, `## Banco del Asesor: low contra high (planificado 2026-09-29, nada armado)`; `reduccion-tokens-openai.md`, `#### Escalón 6 — Banco de modelos baratos para el Cerebro (sumado 2026-10-01)` |
> | Auditoría: en la nube y a mano (19/10, lista); la versión de la laptop queda en pausa | `today's plan/auditoria-nocturna.md`, `## Etapa 2: correr en la nube` (escalones 5 y 6) |
> | Pase a producción: trámites, integrador (falta que Twilio confirme por escrito los cargos de Meta), lecciones de agentkit (BSUID primero), piezas previas del manual | `today's plan/pase-a-produccion.md` (`## Próximos pasos`); `integrador-whatsapp.md` (`## Próximos pasos`); `lecciones-agentkit.md` (`## Próximos pasos`); `manual-instalacion.md` (`## Parte 0 — Lo que tiene que existir antes de la primera instalación`) |
> | ~~Mensaje para los dentistas del 26/09~~: **no mandar**, lo reemplaza el cuestionario (12/10) | `today's plan/cuestionario-clinica.md` |
> | Stock: paso 42 sin diseñar; retest de la lista de compra con datos reales | `today's plan/control-de-stock.md`, `### Escalón 3 — listas de compra` (Etapa 2) y bloque `🟡 Pendiente (2026-09-28)` de `### Diseño de nodos — paso 41` |
> | Skills del proyecto: sigue la etapa B (Dueño cuenta su flujo) | `today's plan/skills-del-proyecto.md`, `### Hoja de ruta del resto del plan (Dueño, 2026-09-28)` |
> | Portugués: arrancar por el escalón 2b | `today's plan/idioma-portugues-switch.md`, `## Escalones` |
> | Costo de OpenAI por clínica: escalones 1 y 2 ✅ (21/10: costo calibrado por tipo de mensaje, US$0,02-0,10). Escalón 4 provisorio (22/10): con 15 pacientes por día y supuestos míos da ~US$60-80 por mes (US$125 sin caché), tope sugerido US$150; se rehace cuando la clínica dé B7 y A9 | `today's plan/costo-por-clinica.md`, `## Resultado del escalón 4 (22/10, provisorio, con supuestos)` y `## Próximos pasos` |
> | Plan Omega (cerrar planes viejos) | `today's plan/plan-omega.md`, `## Fase 0` |
> | Plan de seguridad del sistema entero (tabla de riesgos hecha 21/10; sigue etapa A) | `today's plan/defensa-de-seguridad.md`, `## Tabla de riesgo × probabilidad (propuesta, nada aplicado)` |
>
> **Pendientes de Dueño (sueltos):** (15/10) generar una clave de API de n8n
> nueva y reemplazarla en `~/.codex/config.toml` (`n8n-mcp`) y donde la use
> Claude: la de `n8n-mcp` quedó a la vista en una conversación al revisar la
> config de Codex; mail a license@n8n.io (antes de la
> clínica 2, texto en `manual-instalacion.md`); ver el disco del VPS en
> Easypanel/Hostinger; borrar `ZZ Sub prueba` en n8n (sus 4 filas de memoria
> `zz-prueba-e1b` ya las borró Claude el 23/10); decidir el push a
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
> en qué ficha está. **⚠️ Desde el 18/10 su número volvió a la ficha 13
> (paciente)**: Dueño le escribe al bot como paciente. La 9 (Dentista A) y
> la 10 (Dentista B) siguen con números falsos (`sin-numero-…`), así los
> avisos de Stock 42/43 no les llegan a los dentistas reales; tampoco a
> Dueño. (Del 13/10 al 18/10 su número estuvo en la 9.)
> Para volver atrás: `config/revertir-numeros-dentistas.local.md`. El turno 114 (cliente 7) es de antes: no tocarlo.
> `ritmo_tratamientos` tiene una semilla de prueba y `proxima_compra` está en
> NULL. `chatwoot_agent_id`: solo el 36 (= usuario de Dueño). El último
> turno de la ficha 13 es con el 9: para probar una derivación real con
> asignación, cargarle al 9 `chatwoot_agent_id = 1` con `db.py` y deshacerlo
> al final (así se hizo el 20/10).
>
> **Cómo se mantiene este archivo (desde el 09/10):** el bloque "SEGUIR POR
> ACÁ" se **reescribe**, no se apila. Lo que queda superado va a
> `pickup/handoff/archivo/` el mismo día, no se deja marcado como
> "(Anterior)". Tope: ~150 líneas. Historial en
> `archivo/handoff-hasta-2026-10-08.md`, `-2026-10-12.md`, `-2026-10-13.md` y `-2026-10-20.md`
> (no se leen por defecto).
>
> **Si hay varias conversaciones en paralelo:** cada una agrega su propio
> bloque y vuelve a leer el archivo justo antes de editarlo. Nunca reescribir
> el archivo entero sin releerlo.
