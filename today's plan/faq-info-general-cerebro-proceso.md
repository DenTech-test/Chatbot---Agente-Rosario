# Proceso de investigación — 2026-09-07

### 1. Regla de ruteo explícita arriba, no un parche mínimo en pipeline 2

Fuente:
- `prompt de agentes/cerebro/prompt-cerebro.md` v28 — lectura completa. El
  pipeline 6 ("Info general sin herramienta", líneas ~854-866) ya cubre
  "horarios, tratamientos, ubicación, dudas generales" y el pipeline 2 paso 1
  exige "tratamiento → dentista → fecha, en ese orden". No hay ninguna sección
  de ruteo/desambiguación previa a los pipelines: el modelo elige pipeline por
  el "disparador" de cada uno, y "qué horario/turnos el jueves" cae en el
  disparador del pipeline 2 ("el paciente quiere sacar un turno nuevo") por la
  colisión de la palabra "horario/turno".
- `AGENTS.md`, tabla del Paso 2 de "Prompt Handling" — la tarea clasifica
  entre "Ajuste sobre algo existente" (Task + Constraints) y "Construcción
  nueva" (la subsección de ruteo no existía). Se trató como ajuste con una
  sección nueva acotada.
- Decisión de profundidad tomada con Dueño por `AskUserQuestion` (2026-09-07):
  eligió "regla de ruteo explícita arriba" (~+80-120 tok declarados; el costo
  real con la ampliación del pipeline 6 quedó en ~+240 tok sobre v28) por
  sobre "mínimo: solo el caso reportado" (~+40 tok).
- Cruce con el plan activo de tokens: `pickup/handoff/latest.md` (entrada
  2026-09-07, palanca 4) — v28 recortó ~5,6 % en el Cerebro; este cambio come
  parte de eso, asumido a propósito.

### 2. "Horario / hora / turnos" + un día NO es por sí solo un pedido de turno

Fuente:
- `prompt de agentes/cerebro/prompt-cerebro.md` v28 — "Ejemplos de estilo" ya
  tenía `"hasta qué hora atienden" → "Atendemos martes, miercoles y jueves de
  {{HORARIO}}"`, o sea el horario de atención como respuesta directa sin
  herramienta ya era el comportamiento buscado; faltaba blindarlo para la
  variante con día puntual.
- `pickup/handoff/latest.md` — patrón repetido de "grounding" del Cerebro
  (ejecs. `4666`/`4670`/`6239`, changelog v20/v26): el modelo tiende a
  responder disponibilidad sin llamar a la herramienta. La regla de ruteo
  refuerza el lado opuesto (no tratar una consulta de info fija como
  disponibilidad), consistente con la "Regla dura" ya existente.

### 3. Pipeline 6 responde el horario por día, no solo el rango completo

Fuente:
- `prompt de agentes/cerebro/prompt-cerebro.md` v28 — "Datos de la clínica":
  `Horarios: {{HORARIO}}.` Dato suficiente para
  responder a nivel día; no hace falta tocar esa sección.
- `today's plan/llenar-datos-consultorio.md` + `futuras mejoras/
  horario-de-atencion-configurable.md` — confirmado que el horario por dentista
  no es real todavía (los 4 comparten el de Dentista A, hardcodeado en `Calcular
  slots libres` de `O0HPAy2gzbT3uveh`). Por eso el paso nuevo responde el
  horario de la clínica, no promete un horario por dentista.

### 4. "Qué dentistas hay" se responde con los nombres; nada de especialidades inventadas

Fuente:
- `prompt de agentes/cerebro/prompt-cerebro.md` v28 — "Datos de la clínica"
  ya lista `Dentistas: Dentista A, Dentista B, Dentista C, Dentista D.` y la tabla
  de restricciones (conducto: no Dentista A/Dentista B, sí Dentista C/Dentista D).
- `today's plan/llenar-datos-consultorio.md`, sección "Datos de dentistas" y
  "2026-08-13 (segunda parte)" — "nombre completo, email, especialidad
  exclusiva de cada uno siguen pendientes"; nunca llegaron. Además la nota de
  2026-07-06 sobre endodoncias ("no nosotros, sino mi hermano") deja abierto
  si hay una 5ª persona.
- Decisión de Dueño por `AskUserQuestion` (2026-09-07): "esa pregunta la
  dejamos para después" → no se construye respuesta por-especialidad, solo la
  guarda anti-invención + fallback genérico.
- MCPs chequeados al inicio de la sesión: n8n ✅ (PROD
  `<N8N_HOST>`), Supabase ✅, Context7 ✅. Se confirmó
  contra Supabase (`list_tables`) que `clientes` tiene 26 filas; no se
  consultó el detalle de especialidad porque no existe esa columna en el
  esquema conocido (`numero, nombre, rol, documento`).
