# Proceso de investigación — 2026-11-15

Bitácora de `dentistas-desde-la-base.md`. No se lee por defecto: solo si
Dueño pregunta el porqué de una decisión.

Lecturas comunes a todas las decisiones:
- `ideas-de-reuniones.md`, tema 11 (propuesta y "Decidido (Dueño, 14/11)").
- `manual-instalacion.md`, 3.1 (paso 7 lista los lugares escritos a mano) y 3.2.
- n8n por la API (GET, misma llamada que `scripts/respaldar_n8n.py`, guardado
  en el scratchpad, no en el repo), el 15/11: `Cerebro del agente`
  (updatedAt 2026-11-12T03:39:04.768Z; `versionId` ≠ `activeVersionId`;
  `Preparar entrada` igual en borrador y publicado), `Consultar
  disponibilidad`, `Agendar turno`, `Reagendar turno`, `Asesor dentista` y
  `Renegociación de turno`.
- Supabase en solo lectura (MCP): columnas de `clientes`, `tratamientos`,
  `horarios_atencion(_texto)`, `obras_sociales`, `precios_tratamientos`; lista
  de tablas; dentistas (5: cuatro visibles y el 36 de prueba sin consultorio
  ni visibilidad); 9 tratamientos, ids 1-9.

### 1. Tabla de lo que hace cada dentista, no de lo que no hace
Fuente: no existe tabla dentista↔tratamiento (lista de tablas). La única
restricción real es la de conductos (`I18N.tablas` de `Preparar entrada` y
`prompt-cerebro.md`, "Tablas de referencia"). El criterio de que falle del
lado seguro sale de la regla de la casa
(`feedback_reglas_si_no_al_codigo`) y del orden del alta en el manual 3.1
(cargar apagado, verificar, prender).

### 2. Especialidad: columna nueva, sin texto por defecto en la base
Fuente: `clientes` no tiene columna de especialidad. Pipeline 6 paso 5 del
`systemMessage` borrador dice hoy "todos hacen odontología general". El
manual 3.1 nombra B5 (especialidad) y B6 (restricciones) del cuestionario.

### 3. Los datos entran por `Preparar entrada`, en el mismo lugar del prompt
Fuente: el `systemMessage` borrador interpola `{{ $('Preparar entrada').item.json.L.datos }}{{ …L.tablas }}`
en la parte fija (línea ~76), antes de los pipelines; "Contexto de esta
conversación" es lo único variable, al final, por el caché. `Preparar
entrada` (Code v2) lee solo por nombre (`$('Llamada de recepción')`,
`$('Crear cliente nuevo')`, `$('Buscar cliente por telefono')`); no usa
`$json` ni `$input` (grep: 0). Conexión real: `Traer historial de
conversacion` → `Preparar entrada` → `Guardar mensaje del usuario`. `Traer
historial` tiene `LIMIT 10` y `alwaysOutputData: true`: hasta 10 items, de
ahí `executeOnce`. Precedente del mismo patrón: `Traer horarios de atención`
(nota 41, consulta agregada con `COALESCE`, `retryOnFail` 3 × 3000 ms), del
plan archivado `Archivo/Consultar disponibilidad/planes/2026-10-20.md`
(prompt v41).

### 4. La tabla de restricciones se arma en el mismo formato de hoy
Fuente: textos reales `I18N['es-AR'].tablas` y `I18N['pt-BR'].tablas`
(encabezados, separadores y línea en blanco del pt-BR copiados tal cual a
`TXT`). Pipeline 2 paso 1 menciona la columna "Sí lo hacen". La `capa` pt-BR
dice que los resultados de herramientas llegan en castellano y se traducen.

### 5. Freno en las herramientas, con el mismo patrón que la obra social
Fuente: `Consultar disponibilidad` (7 nodos): `Horario de atención` →
`Quién toma su obra social` (`alwaysOutputData`, `continueRegularOutput`) →
`Calcular slots libres`, que arma `otrosCompatibles` y
`no_toman_su_obra_social`. `Agendar turno`: trigger → `¿Toma su obra social?`
→ `¿Comprobó la obra social?` → `¿Dentista compatible?` → (true) `Revalidar
slot libre`; rechazo con Set `Responder no toma su obra social` (`disponible`,
`motivo`, `mensaje`). `Reagendar turno`: `¿Cambia de dentista?` → `Call
'Agendar turno'` → `¿Agendó?` → (false) `Responder no se pudo pasar`, que copia
`motivo` y `mensaje` de `Agendar turno`. Pregunta a Dueño con
`AskUserQuestion` el 15/11: eligió sumar el freno en este plan.

### 6. El freno nunca bloquea al Asesor ni a un tratamiento inexistente
Fuente: `Asesor dentista` tiene `Call 'Consultar disponibilidad'`; el 36 tiene
`mostrar_a_pacientes = false` y es el dentista de las pruebas B de
`casos.md`. `Agendar turno` ya maneja el id inexistente con `Duración del
tratamiento` → `¿Tratamiento existe?` → `Responder tratamiento no
encontrado`. La migración da filas también al 36 (cross join con todos los
`rol = 'dentista'`).

### 7. Si la consulta falla, el mensaje falla
Fuente: `Traer horarios de atención` y `Revalidar slot libre` usan `onError`
por defecto con `retryOnFail`; `Quién toma su obra social` usa
`continueRegularOutput` + `alwaysOutputData`. Patrón conocido de memoria:
`project_patron_error_no_capturado_tira_respuesta` (vale para avisos
"best-effort", no para un dato sin el que no se puede responder).

### 8. Prompt v47: se arma sobre v46, después de la prueba general
Fuente: encabezado de `prompt-cerebro.md` (v46 y v45 en borrador);
`pruebas/orden-prueba-general.md` (pasada única que publica v45+v46);
memoria `project_cargar_prompt_largo_en_n8n` (aplicar solo los tramos tocados
con `setNodeParameter`). Textos exactos tomados del `systemMessage` borrador:
pipeline 2 paso 1 (líneas ~143-144), pipeline 6 paso 5 (~399-403), reglas 4-5
de "Regla dura".

### 9. Tamaño L
Fuente: AGENTS.md, "Tamaño y entrada" (L = cambios en la base o 3+
workflows; "si hay duda, el más grande"). Se lo avisé a la sesión que pasó el
encargo el 15/11.

## Revisión del plan por Codex (15/11, `gpt-6.1-sol`, `high`, solo lectura)

Confirmó los tres `updatedAt`, los nombres, tipos y conexiones, y que el JS
de 2 y 9b compila. Los 12 hallazgos y qué se cambió:

1. El freno de `Consultar disponibilidad` dejaba al Asesor sin horarios si el
   dentista no tenía la fila (patrón 12) → el principal se frena solo con
   `cliente_id` (el Asesor no lo pasa; el Cerebro sí). Decisión 6, cambio 2a, T6.
2. `lo_hacen_ids` no cruzaba la obra social → ahora sí (`loHacenOfrecibles`).
   Decisión 6, cambio 2a/2b, T2b.
3. Seguir de largo si falla `Quién hace el tratamiento` ofrecía horarios sin
   comprobar (patrón 39) → corta con `onError` por defecto. Decisión 7, cambio 1.
4. "Nadie lo hace" + pipeline 5 ("si pidió turno, seguí con el pipeline 2")
   hacía una vuelta → 10a dice que no retome ese tratamiento.
5. Permisos de `claude_pruebas` incompletos (falta `select` en tablas nuevas,
   tope, modo producción) → lista explícita en el cambio 0.
6. `db.py deshacer` necesita columna `id` para insert/update → `id` identity
   y `unique (dentista_id, tratamiento_id)`.
7. Reaplicar la migración volvía a cargar lo que la clínica sacó → semilla
   solo si 0004 no está registrada y la tabla está vacía.
8. Casos faltantes → T0b (cero dentistas, sin filas, nadie lo hace, texto con
   `|`), T2b (obra social + tratamiento), T7 (reagendar a incompatible), N5
   rehecho como alta con la carga olvidada.
9. El ahorro de crédito permitía cerrar sin los N → para cerrar, todos los N
   y la regresión entera.
10. Reemplazos no literales (indentación, "regla 5" partido por un salto) →
    se ubican por comienzo y final y se exige una sola coincidencia.
11. `n8n_validate_workflow` es de `n8n-mcp`, que Codex no tiene → lo corre
    Claude al recibir el trabajo.
12. Texto libre con `|` o saltos rompía la tabla → función `celda` en 9b.
