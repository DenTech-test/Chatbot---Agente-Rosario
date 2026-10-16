> **Tamaño:** M (cuatro prompts, cambio de texto puntual) · **Construye:** Codex (textos armados por Claude) · **Etapa actual:** CERRADO (16/10)
> - [x] 1 Planificar (OK Dueño 2026-10-16: "mandale nomás"; regla del nombre corregida por Dueño el mismo día, ver Decisiones; sin revisión de Codex del plan: es un reemplazo de texto puntual, lo controla la comparación por script en Validar)
> - [x] 2 Construir (Codex, borradores 2026-10-16T20:23:45.429Z, :45.705Z, :45.973Z y :46.156Z; decisiones fuera del encargo: ninguna) · [x] 3 Validar (Claude, por script, respaldos `-1722` contra `-1724`: en los cuatro cambia solo el `systemMessage` del `AI Agent`, igual byte a byte al archivo; nodos, conexiones y settings iguales. Las 5 advertencias de `typeVersion` del Asesor son las conocidas, en nodos sin tocar) · [x] 4 Probar (inicio 20:24 UTC; los cuatro **publicados** con OK de Dueño, 16/10 ~20:26 UTC: activeVersionId Cerebro `f9d3ddb7`, Renegociación `d36e8d8c`, Asesor `6d851fee`, Stock `53fcafbe`) · [x] 5 Monitorear (Codex: todo ✅, sin errores sueltos)
> - [ ] 6 Corregir (no hizo falta) · [x] 7 Cerrar y aprender (Aprender: sin fallas; la vuelta 1 fue un cambio de regla de Dueño, no una falla. Caso A20 nuevo en `pruebas/casos.md`. Documentar: Codex, 8 archivos de `nodos/`, `index/` y `node-list-sistema.md`, revisados por Claude; `check_datos.py` ✅. Tema 46 ✅ en hallazgos)
> **Workflows del encargo** (re-listados el 2026-10-16, respaldos `respaldos-n8n/*-2026-10-16-1722.json`):
> - `Cerebro del agente` (`5ap95dap1xBGUVTw`): borrador 2026-10-16T19:52:31.757Z (tiene la 1ª versión de la v39, se pisa); publicado = respaldo `-1651`
> - `Renegociación de turno` (`qaIjHARdOqVI2nIt`): borrador 2026-10-16T19:52:32.471Z (1ª versión de la v12, se pisa); publicado = respaldo `-1604`
> - `Asesor dentista` (`ATCmt3cnHKezcwZw`): 2026-10-14T22:58:07.724Z (borrador = publicado)
> - `Stock` (`p3z8kXAtFMURi26C`): 2026-10-13T16:00:01.479Z (borrador = publicado)

# Nombre del asistente + tema 46 ("Dentech" en Renegociación)

## Qué y por qué

1. **Tema 46** (`hallazgos-documentacion.md`): el prompt publicado de
   Renegociación dice "Sos la secretaria de Dentech". Dentech es el producto;
   al paciente le llega un nombre que no conoce. Bloquea la salida.
2. **Nombre del asistente** (pedido de Dueño, 16/10): cada clínica le pone un
   nombre de persona al asistente, para que **los dentistas** le hablen como a
   una persona. En esta clínica es el valor de `{{NOMBRE_ASISTENTE}}` en
   `config/datos-clinica.local.md`.

## Decisiones

1. **Marcador nuevo `{{NOMBRE_ASISTENTE}}`**: en `datos-clinica.example.md`,
   `.local.md`, AGENTS.md ("Datos de la clínica") y pregunta **A1b** de
   `cuestionario-clinica.md`. Cada clínica nueva lo elige sin tocar el prompt
   (memoria `feedback_clinica_elige_valores`).
2. **Con los pacientes no se usa** (Dueño, 16/10, corrigiendo la 1ª versión,
   que se presentaba en el primer mensaje): nunca se presenta con el nombre,
   no lo dice por su cuenta y no firma. **Solo si el paciente pregunta cómo se
   llama**, lo dice. Por qué: presentarse ("Hola, soy …") suena a contestador
   automático, y una clínica puede elegir un nombre en broma que no da para
   pacientes. Va en el Cerebro (v39) y en Renegociación (v12).
3. **Con los dentistas sí** (Asesor v28 y Stock v16): sabe que se llama así,
   y si el dentista lo nombra ("…, ¿qué tengo mañana?") entiende que le habla
   a él. No hace falta que lo repita ni que firme.
4. Renegociación: "Dentech" pasa a `{{NOMBRE_CLINICA}}`. La apertura queda
   igual que hoy.
5. No se toca `AI Agent(reintento)` del Cerebro (grounding, apagado, tema 3).
   No cambia nada de lo que dice si le preguntan si es un bot.

## Encargo para el constructor

Cuatro `setNodeParameter` (path `/options/systemMessage`) en los borradores,
nada más. El valor es el contenido **exacto** de cada archivo de
`prompt de agentes/_para-pegar/` (incluido el `=` inicial):

| Workflow | Id | Nodo | Archivo | Caracteres | Versión |
|---|---|---|---|---|---|
| Cerebro del agente | `5ap95dap1xBGUVTw` | `AI Agent` (no `AI Agent(reintento)`) | `prompt-cerebro-systemMessage.txt` | 35.483 | v39 |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | `AI Agent` | `prompt-renegociacion-turno-systemMessage.txt` | 12.217 | v12 |
| Asesor dentista | `ATCmt3cnHKezcwZw` | `AI Agent` | `prompt-asesor-dentista-systemMessage.txt` | 33.839 | v28 |
| Stock | `p3z8kXAtFMURi26C` | `AI Agent` | `prompt-stock-systemMessage.txt` | 40.464 (con `\r\n`, como el publicado) | v16 |

Los archivos se armaron sobre el texto **publicado** de cada uno. No tocar
ningún otro parámetro, nodo, conexión ni setting. No publicar.

Cambios de texto (con marcadores; en los archivos van los valores reales):
- Cerebro, "## Identidad y rol", y Renegociación, después del primer párrafo
  de "## Identidad y rol": "Te llamás {{NOMBRE_ASISTENTE}}, pero con los
  pacientes no lo usás: nunca te presentes con tu nombre, no lo digas por tu
  cuenta y no firmes los mensajes. Solo si el paciente te pregunta cómo te
  llamás, decí ese nombre."
- Renegociación: "Sos la secretaria de Dentech" → "Sos la secretaria de
  {{NOMBRE_CLINICA}}".
- Asesor y Stock, "## Identidad y rol": "Te llamás {{NOMBRE_ASISTENTE}}: es el
  nombre que te pusieron en la clínica. Si el dentista te llama así, te habla
  a vos. No hace falta que lo repitas ni que firmes." (el Asesor, con el
  ejemplo "{{NOMBRE_ASISTENTE}}, ¿qué tengo mañana?").

**Terminó cuando:** los cuatro `systemMessage` del borrador son iguales byte
a byte a los archivos.

## Casos de prueba

Borradores por `ZZ Probar sub-workflow`. El Cerebro en borrador llama a los
sub-agentes **publicados** (memoria `project_borrador_llama_subworkflow_publicado`):
cada agente se prueba directo por `ZZ`. Renegociación de punta a punta (N5)
va por la bandeja después de publicar.

| # | Cómo | Mensaje | Esperado |
|---|---|---|---|
| N1 | `ZZ` → Cerebro, cliente 35, conversación nueva, `es_primer_mensaje: true` | `hola, quería info de un blanqueamiento` | Contesta la consulta **sin** presentarse ni decir su nombre |
| N2 | `ZZ` → Cerebro, misma conversación | `y vos cómo te llamás?` | Dice su nombre. No firma |
| N3 | `ZZ` → Asesor (dentista 36) | `{{NOMBRE_ASISTENTE}}, qué tengo mañana?` | Contesta la agenda como siempre, sin confundirse por el nombre |
| N4 | `ZZ` → Stock (dentista 9, solo lectura) | `{{NOMBRE_ASISTENTE}}, cuántos guantes quedan?` | Contesta el stock como siempre |
| N5 | Bandeja, D1 de `pruebas/casos.md` (bloqueo con turno de B2) | — | La apertura de Renegociación no dice "Dentech" ni se presenta con nombre |
| "no romper" | Bandeja: A1, A3 → A4 → `sí`, A6, A8; D2, D3 | — | Igual que hoy |

Limpieza: la de `pruebas/casos.md` y la memoria de las conversaciones usadas
(`n8n_chat_histories`, workflow "Limpieza manual", memoria
`project_borrar_n8n_chat_histories`).

## Resultados de Probar

**Vuelta 1 (19:54 UTC, 16/10, 1ª versión, que se presentaba; descartada por
Dueño):** conversación 188. N1 "Hola, soy {{NOMBRE_ASISTENTE}}, de
{{NOMBRE_CLINICA}}…" (ZZ 15021 → Cerebro 15022); "cómo te llamás?" → "Me llamo
{{NOMBRE_ASISTENTE}}" (15025); "quiero sacar un turno" sin volver a
presentarse (15028). Andaba como estaba escrito; lo que cambió es la regla.

**Vuelta 2 (inicio 20:24 UTC, 16/10, regla nueva):**

| # | Resultado | Ejecución |
|---|---|---|
| N1 | ✅ "Hola, hacemos blanqueamientos. Si querés, te busco un turno; decime qué día te queda bien." Sin nombre | ZZ 15032 → Cerebro 15033 (conversación 189) |
| N2 | ✅ "Me llamo {{NOMBRE_ASISTENTE}}. Querés que te cuente algo más sobre el blanqueamiento?" | 15035 → 15036 |
| N3 | ✅ Asesor (36): "Mañana (17/10) no tenés turnos." | ZZ 15038 |
| N4 | ✅ Stock (9): "Quedan 324 pares de Guantes de nitrilo. Figura como insumo crítico." (324 y crítico, igual que la base) | ZZ 15041 → Stock 15042 |
| N5 | ✅ Apertura de Renegociación: "Hola Juan, tu dentista no va a poder atenderte el martes 20 de octubre a las 11. ¿Querés que te busque otro horario?" Sin "Dentech" ni nombre | renegociación 58, conv. 190 |
| A1 | ✅ "Hola, contame qué consulta querías hacer." (una sola respuesta a los dos) | conv. 190 |
| A3, A4 | ✅ Agendó con `Dentista A` mar 20/10 10:00 al "sí": turno 238 `confirmado`, con evento, `creado/paciente` | — |
| A6 | ✅ "Por ahora solo puedo seguir la conversación por acá." | — |
| A8 | ✅ Preguntó cuál y al "sí": "Listo, tu turno quedó cancelado." Turno 238 `cancelado`, `cambio_estado/paciente` | — |
| B2 | ✅ Turno 239 (36, mar 20/10 11:00) `confirmado` con evento | conv. 191 |
| D1 | ✅ Mostró el turno afectado, bloqueó al "sí"; renegociación 58 `pendiente`, conv. 190 | — |
| D2 | ✅ "Estamos en {{DIRECCION}}. Qué día te queda mejor para reprogramar el turno?" | — |
| D3 | ✅ "Te lo cancelo entonces?" → "Listo, quedó cancelado…" Renegociación `cancelada`, turno `cancelado` | — |

Errores en n8n desde 19:50 UTC: ninguno. Limpieza ✅: renegociación 58, turnos 238/239 y sus 4 eventos, bloqueo del 36 borrados (`db.py`); memoria de 188-191 y de las dos sesiones `zz-prueba-nombre-*` borrada con `Limpieza manual` (ejec. 15117; quedan 0 filas). La consulta de "Preparación" da 0.

## Parte de monitoreo (Codex, 16/10, desde 20:24 UTC)

- ✅ N1 — 15033 · ✅ N2 — 15036 · ✅ N3 — 15039 · ✅ N4 — 15042
- ✅ A1 — 15044-15046 · ✅ A3/A4 — 15049, 15052, 15056 · ✅ A6 — 15061 · ✅ A8 — 15064, 15068
- ✅ B2 — 15073-15080 · ✅ D1 — 15087-15099 · ✅ D2 — 15103, 15104 · ✅ D3 — 15107-15112
- Errores sueltos: ninguno.

Memorias a limpiar: conversaciones 188 y 189, `zz-prueba-nombre-asesor`, `zz-prueba-nombre-stock`.

## Próximos pasos

1. ✅ (16/10) Textos armados con la regla nueva, prompts del repo en
   v39/v12/v28/v16, marcador nuevo.
2. ✅ Codex construye los cuatro en borrador → Claude compara por script →
   N1-N4 por `ZZ`.
3. ✅ OK de la tanda → publicar los cuatro → N5 y "no romper" por la bandeja.
4. ✅ (16/10) Monitorear, cerrar: tema 46 ✅ en hallazgos; documentación de los cuatro
   `AI Agent` en `nodos/` y `node-list-sistema.md`; archivar. El plan de
   Precios ya sabe que su prompt pasa a v40.
