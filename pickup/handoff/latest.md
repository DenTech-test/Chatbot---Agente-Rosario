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
>
> **(19/10) OpenAI con crédito de nuevo** (se había cortado el 18/10, Cerebro
> 15570). La bandeja del plan de horarios se terminó el 19/10. Las pruebas gratis por compartir datos quedaron descartadas: la
> cuenta es elegible, pero el cupo no cubre Terra
> (`futuras mejoras/pruebas-gratis-openai.md`).
>
> **De Dueño (sin fecha):** activar la recarga automática y revisar el tope de gasto de OpenAI (hoy US$20/mes,
> alertas 3/11/20; con pacientes reales cortaría el bot a mitad de mes,
> estimación ~US$80-135/mes; ajustarlo con la primera semana de producción,
> escalón 0 de `today's plan/reduccion-tokens-openai.md`); en Chatwoot,
> sacar las etiquetas `prueba` y `necesita-dentista` de las conversaciones
> 136 y 7. Tema **45** abierto en `hallazgos-documentacion.md`. Para gastar
> menos en pruebas: una sola sentada por tanda (el caché de OpenAI dura 30 min).
>
> **(20/10) Ideas de reuniones clasificadas y priorizadas:** 23 temas en
> tres cubos (bloquea la salida / la venta / después).
> `today's plan/ideas-de-reuniones.md`, `## Tabla resumen` y `## Pendientes
> de la discusión`. Sigue: cubo 1, empezando por la parte de servidor y
> credenciales del #5 (seguridad) y después la pasada de avisos del #15.
>
> **Prioridad 2 — NO se borra, queda para el domingo o la semana que viene:**
> - ✅ **Tanda 3 + Ronda 1 CERRADA (19/10):** documentada por Codex (8
>   notas/index/node-list, publicados hoy Cerebro v41 y Asesor v29), temas
>   25, 28, 34, 35 y 37 ✅, patrón 37 nuevo (el 33 ya estaba). Plan en
>   `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`.
>   Sin cruzar: Codex subió el Cerebro de 41 a 42 nodos en
>   `node-list-sistema.md` (dice que lo leyó de n8n).
> - **Revisar si falta documentar "no atiendo ese día"** (la memoria dice
>   que faltaban notas de nodo, index y node-list; el handoff no lo nombra):
>   `today's plan/no-atiendo-ese-dia-cascada.md`, `## Próximos pasos`.
> - Tanda 4, crons de Stock (temas 21, 19, resto del 18, 14, mitades
>   pendientes del 16 y del 17): solo hace falta antes de prenderlos (paso 46
>   de `control-de-stock.md`).
> - Segunda clínica: temas 15, 32 y 14 (con el pase a producción).
> - Tema 38 (`modificado_por` mal escrito): con el panel web, opción b.
> - Pospuestos y baja prioridad: tema 3 (grounding, después del 15/10), 4
>   (con el plan de tokens), 30 (webhook viejo), 8 (preguntas sueltas a, b,
>   c, d, e, g), 13 de auditoría final (menores) y lo menor de `unaccent` del 31.
> - Caso 8 de los audios (`respuesta-rapida-dentista.md`, bloque de abajo).
> - **✅ Auditoría en la nube LISTA (19/10):** rutina a mano "Auditoría de n8n
>   (a mano)" (claude.ai/code/routines/trig_01RnJzZZxxJ8dMMfriVubVeo, botón
>   "Ejecutar ahora", en pausa y sin conectores). Primera corrida: US$6,
>   hallazgos 50-53 en `hallazgos-documentacion.md` (el **50** es el que
>   importa antes de la salida). Crédito: US$94, vence el 5/11; después gasta
>   el plan. Falta confirmar en el primer uso que el botón anda con la rutina
>   en pausa. Plan `today's plan/auditoria-nocturna.md`, escalones 5 y 6 de
>   `## Etapa 2: correr en la nube`. En el mismo archivo, sección
>   `## Que lo nuevo no rompa lo viejo` (regresión completa, casos
>   inestables, orden de publicación, aviso de tanda): pasado al ciclo el 18/10;
>   queda abierto solo el DEV (punto 3).
> - Plan B si OpenAI no responde (capas 2 y 3, prioridad baja: mensaje fijo
>   + aviso, y Sonnet de respaldo): `today's plan/pase-a-produccion.md`,
>   decisión 8, Monitoreo, bloque "Si OpenAI no responde".
> - **⚠️ Importante (19/10): cambiar la contraseña de `claude_pruebas`**
>   (Supabase + `config/pruebas.local.json`). El 19/10 la cadena de conexión
>   entera, con la contraseña, quedó impresa en una conversación de Claude.
>   Dueño lo dejó para después. Al cambiarla, Claude prueba que `db.py` y
>   `probar.py` sigan conectando.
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
>   ✅ Cerrados (detalle en cada plan archivado): Stock 42/43, Recordatorios,
>   tema 48, tema 46 + nombre del asistente y Precios (18/10, tabla vacía
>   hasta la C2; carga en el paso 2.11 del manual;
>   `Archivo/cerebro del agente/planes/2026-10-18-precios.md`).
>   4. **Horario por dentista — Probar y Monitorear ✅ (H7 ✅ 20/10), falta
>      cerrar.** Plan `today's plan/horario-por-dentista.md`: final de
>      `## Resultados de Probar (18/10)` (H7 del 20/10). Sigue el paso 5 de
>      `## Próximos pasos`: Cambio G (borrar las columnas viejas de
>      `clientes`, **con OK de Dueño, pedido el 20/10, sin contestar**),
>      casos H a `casos.md`, patrón nuevo de la Ronda 1, documentación por
>      Codex y archivo.
>   5. **Aviso de derivación por Chatwoot — Probar ✅ (R corrida el 20/10:
>      `casos.md` entero, todo ✅), los 3 workflows PUBLICADOS.** Dueño ya
>      resolvió las charlas de prueba. Plan
>      `today's plan/aviso-derivacion-chatwoot.md`, paso 4 (R) y paso 5:
>      Monitorear (Codex) y Cerrar (casos nuevos a `casos.md`, documentos,
>      documentación de nodos por Codex, archivar en
>      `Archivo/derivación/planes/`). Después, el caso 8 de
>      `respuesta-rapida-dentista.md`. **Menor (20/10):** B5 falló 2 veces
>      por DNS del VPS hacia Chatwoot (ejec. 16453/16459, `EAI_AGAIN`): el
>      nodo `HTTP Request` de envío del Cerebro no reintenta; va con lo de la
>      red del VPS de abajo.
>   ✅ **Tema 49 CERRADO (19/10):** R5 final sin errores de conexión (494
>      ejecuciones), patrón 36, documentado y archivado en
>      `Archivo/base de datos/planes/2026-10-19-reintentos-postgres.md`. Queda
>      de Dueño: archivar `ZZ Prueba reintento` (`JrclguBIqG5NFYWB`) en la UI
>      y mirar la red del VPS en Hostinger/Easypanel (cada conexión nueva a
>      Supabase tarda ~4 s).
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
> | Auditoría: en la nube y a mano (19/10, lista); la versión de la laptop queda en pausa | `today's plan/auditoria-nocturna.md`, `## Etapa 2: correr en la nube` (escalones 5 y 6) |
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
> en qué ficha está. **⚠️ Desde el 18/10 su número volvió a la ficha 13
> (paciente)**: Dueño le escribe al bot como paciente. La 9 (Dentista A) y
> la 10 (Dentista B) siguen con números falsos (`sin-numero-…`), así los
> avisos de Stock 42/43 no les llegan a los dentistas reales; tampoco a
> Dueño. (Del 13/10 al 18/10 su número estuvo en la 9.)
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
