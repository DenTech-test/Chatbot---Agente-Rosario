# RETOMAR AQUÍ — planes previos a la salida (estado al 2026-10-16)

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
>
> **De Dueño (sin fecha):** revisar el tope de gasto de OpenAI (hoy US$20/mes,
> alertas 3/11/20; con pacientes reales cortaría el bot a mitad de mes,
> estimación ~US$80-135/mes; ajustarlo con la primera semana de producción,
> escalón 0 de `today's plan/reduccion-tokens-openai.md`); en Chatwoot,
> sacar las etiquetas `prueba` y `necesita-dentista` de las conversaciones
> 136 y 7. Tema **45** abierto en `hallazgos-documentacion.md`. Para gastar
> menos en pruebas: una sola sentada por tanda (el caché de OpenAI dura 30 min).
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
>   ✅ Cerrados (detalle en `archivo/handoff-hasta-2026-10-16.md` y en cada
>   plan archivado): Stock 42/43, Recordatorios, tema 48 y **tema 46 + nombre
>   del asistente** (`Archivo/cerebro del agente/planes/2026-10-16-nombre-asistente-tema-46.md`).
>   3. Precios: **plan escrito (13/10)** en `today's plan/precio-tratamientos.md`
>      (L, etapa 1: tabla `precios_tratamientos` + sub-workflow `Consultar
>      precios` + prompt del Cerebro v38). Nada construido. Decisiones de
>      Dueño: precio solo si preguntan, rango si cambia según el dentista,
>      aclaración solo en "desde". Revisión de Codex (13/10) incorporada
>      (13 hallazgos). Sigue: OK de Dueño (todavía no lo dio) →
>      construir. Ver `## Próximos pasos` del plan. **Ojo (16/10):** su
>      prompt pasa a ser **v40**, sobre la v39 del tema 46 (aviso arriba del plan).
>   4. Horario por dentista desde la base (hoy copiado en 5 lugares):
>      `futuras mejoras/horario-de-atencion-configurable.md`, "Actualización
>      2026-10-12".
>   5. Aviso de derivación por Chatwoot (asignar la charla y texto "contestale
>      desde la app"): `today's plan/pase-a-produccion.md`, decisión 5, bloque
>      🟡 del 12/10.
>   8. **Tema 49 — reintento PUBLICADO (16/10, ~21:05 UTC), faltan pruebas
>      y cierre.** Plan `today's plan/tema-49-reintentos-postgres.md`
>      (encabezado y `## Próximos pasos`). 87 nodos Postgres con 3 intentos
>      y 3 s de espera: 77 en los 31 activos (publicados) y 10 en los 5
>      crons apagados (en borrador, se publican al prenderlos).
>      `connectionTimeout` se descartó (Ronda 1: impedía conectar).
>      **Pendiente, por pedido de Dueño no se corrió:** R2 (A3→A4→sí, A6,
>      A8), R3 (B1-B3, C1, D1→D5) por la bandeja, R4 (cron `Vencer
>      renegociaciones` en verde) y R5 (monitoreo de 48 h desde
>      2026-10-16T21:05Z: errores con `ECONNRESET`/`TLS`/`socket` y nodos
>      Postgres verdes de ≥ 3 s). Después cerrar: documentar los settings
>      en `nodos/` y `node-list-sistema.md` (Codex), patrón "nodo Postgres
>      sin reintento" en `auditoria nocturna/patrones.md`, tema 49 ✅,
>      archivar `ZZ Prueba reintento` (`JrclguBIqG5NFYWB`) en n8n y el plan.
>      Aparte, con Dueño: cada conexión nueva a Supabase tarda ~4 s (red del
>      VPS lenta, además de los cortes): mirarlo en Hostinger/Easypanel.
>   ✅ Decidido (16/10): si el paciente pide un turno con todos los datos
>   (tratamiento, dentista, día y hora), el bot lo agenda sin pedir "sí".
>   Dueño lo quiere así (caso A15 de `pruebas/casos.md`, actualizado).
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
