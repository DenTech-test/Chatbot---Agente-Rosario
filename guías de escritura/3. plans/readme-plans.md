# Template para `today's plan/latest.md`

## Qué es esto

Plantilla de escritura para cualquier plan de este proyecto — no solo los que
construyen una feature nueva en n8n. Reemplaza la plantilla vieja de 4
secciones fijas (Instrucción original / Buenas prácticas / Nodos / Checklist)
por un formato basado en el que usa Claude Code para sus propios planes
nativos, adaptado a las convenciones de este proyecto.

Cada sección:

- **Contexto** — narrativa de qué problema/necesidad dispara el plan y qué se
  busca lograr. No es una transcripción literal del pedido de Dueño, es una
  interpretación en prosa que da marco para leer el resto del plan.
- **Alcance** — **condicional**. Se incluye solo si la tarea clasifica como
  "Construcción nueva" o "Decisión/diseño" en la tabla del Paso 2 de "Prompt
  Handling" de `AGENTS.md`. En tareas puntuales/mecánicas o ajustes menores no
  hay trade-off de alcance que valga la pena registrar — omitirla ahí evita
  ruido.
- **Decisiones (con el porqué)** — cada decisión relevante tiene su propio
  subtítulo `###` y termina con un **Por qué**. Este "por qué" es la
  justificación en sí (qué se ganó, qué se evitó), **nunca** menciona qué
  skill, herramienta MCP o archivo del proyecto se consultó para llegar ahí —
  ese detalle de investigación vive aparte, en el archivo hermano
  `latest-proceso.md`.
- **Nodos, parámetros, credenciales y servicios definidos** — **condicional**.
  Solo si la tarea involucra construir o modificar nodos en n8n. Mismo formato
  de tabla + bloques de código de siempre.
- **Próximos pasos** — lista ordenada de qué ejecutar.
- **Verificación** — separada de los pasos: casos de prueba concretos para
  confirmar que lo hecho funciona (no un simple "tildar el paso").

## Cómo usarla

- Archivo: `today's plan/latest.md` (nombre y ubicación no cambian).
- Archivo hermano: `today's plan/latest-proceso.md`, mismo formato de siempre
  (un ítem por cada decisión de la sección "Decisiones", mismo título corto
  para poder cruzarlos). No se lee por defecto — solo cuando Dueño pregunta
  explícitamente el porqué de una decisión.
- Si una sección condicional (Alcance, Nodos/parámetros/credenciales) no
  aplica a la tarea, se omite directamente del documento — no se deja vacía
  ni con "N/A".
- Se escribe/actualiza en la etapa 1 (Planificar) del "Ciclo de trabajo" de
  `AGENTS.md`, y se archiva junto con su `-proceso.md` en la etapa 7 (Cerrar).

---

## PLANTILLA

```markdown
# [Título corto del plan]

## Contexto
[Narrativa: qué problema/necesidad dispara el plan, qué se busca lograr.]

## Alcance
*(sección condicional — solo si la tarea clasifica como "Construcción nueva"
o "Decisión/diseño" en la tabla del Paso 2 de Prompt Handling de AGENTS.md)*

**Incluido:**
- ...

**Explícitamente fuera de esta etapa:**
- [qué queda afuera y por qué]

## Decisiones (con el porqué)

### 1. [Título corto de la decisión]
[Texto de la decisión.]

**Por qué**: [razón — sin mencionar qué skill/MCP/archivo se consultó, eso va
en `latest-proceso.md`]

(repetir `###` por cada decisión)

## Nodos, parámetros, credenciales y servicios definidos
*(sección condicional — solo si la tarea involucra construir/modificar nodos
en n8n)*

### Nodo: [Nombre del nodo] (`tipo técnico n8n`, v[X])

[Párrafo introductorio: el "por qué" de este nodo — para qué sirve dentro
del flujo, qué problema resuelve.]

**Ubicación en n8n:** [pestaña/caja principal del nodo, ej. "Parameters"]

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| [nombre del campo] | [valor] |

**Parámetros extensos:** *(omitir esta subsección si el nodo no tiene)*

**Campo: [nombre]** (ubicación: [pestaña/caja en n8n])
\`\`\`sql / js / json
[contenido completo]
\`\`\`

**Credencial/servicio:** [nombre de credencial o "ninguna"]
**Conecta a:** [siguiente nodo(s) y, si hace falta, por qué puerto]

(repetir la sección `###` por cada nodo del flujo)

## Próximos pasos
1. [paso en orden]
2. ...

## Verificación
- [caso de prueba concreto, cómo confirmar que lo hecho funciona]
```

## Plantilla de `today's plan/latest-proceso.md`

Archivo hermano de `today's plan/latest.md`, mismo nombre base con sufijo
`-proceso`. No se lee por defecto — solo cuando Dueño pregunta el porqué de
una decisión de la sección "Decisiones" del plan principal.

```markdown
# Proceso de investigación — [fecha]

[Un ítem por cada decisión de la sección "Decisiones" del plan principal,
mismo orden y título corto, para poder cruzarlos.]

### [Título corto de la decisión, igual al del plan principal]
Fuente: [skill / herramienta MCP / archivo del proyecto consultado, con el
detalle técnico relevante — ej. typeVersion confirmado, nombre exacto del
nodo, ruta del archivo revisado]
```

---

## Secciones del ciclo de trabajo (desde 2026-10-02)

Todo plan de tamaño **M** o **L** suma estas piezas (AGENTS.md, "Ciclo de
trabajo"). Un plan **S** solo lleva el encabezado y 5 líneas: qué nodo, qué
cambio, qué caso se prueba.

- **Encabezado de estado:** va primero, arriba del título.
- **Encargo para el constructor:** reemplaza la sección "Nodos, parámetros,
  credenciales y servicios definidos".
- **Casos de prueba:** van dentro de "Verificación".
- **Rondas y medición:** se agregan al final, a medida que pasan.

### Encabezado de estado

Lo actualiza quien cambia de etapa. Una sesión nueva lee solo esto para saber
dónde seguir.

```markdown
> **Tamaño:** M · **Construye:** Codex · **Etapa actual:** 3. Validar (vuelta 1)
> - [x] 1 Planificar (OK Dueño AAAA-MM-DD)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Nombre` (`id`, updatedAt al planificar: AAAA-MM-DDTHH:MM)
```

### Encargo para el constructor

Es lo que Codex (o Claude en S) ejecuta **sin pensar el diseño**. Si algo no
está escrito acá, el constructor no lo inventa en silencio: lo anota en
"Decisiones fuera del encargo". Va con marcadores; los valores reales están en
`config/datos-clinica.local.md`.

```markdown
## Encargo para el constructor

**Workflow:** `Nombre` (`id`). **No tocar:** [nodos o ramas que quedan igual]
**Terminó cuando:** [condición verificable, ej. "`n8n_validate_workflow` sin
errores y el nodo X devuelve { ok, motivo }"]

### Cambio 1 — [agregar / modificar / borrar] `Nombre del nodo` (`tipo n8n`, v[X])
| Parámetro | Valor (explícito, nunca "el de por defecto") |
|---|---|
| ... | ... |
Settings: `alwaysOutputData`: [true/false] · `onError`: [valor]

**Código / SQL / prompt completo** (si aplica):
\`\`\`js
...
\`\`\`

### Conexiones (una por línea)
- de `Nodo A` salida 0 → `Nodo B` entrada 0
- de `Nodo B` salida 1 (false) → `Nodo C` entrada 0
- **sacar**: de `Nodo A` salida 0 → `Nodo D`
```

### Casos de prueba (dentro de "Verificación")

```markdown
| # | Rol | Mensaje(s) | Respuesta esperada | Qué queda en la base / Calendar | Tipo |
|---|---|---|---|---|---|
| 1 | paciente | "quiero cancelar mi turno del martes" | Dice que no encuentra ese turno y ofrece ver los turnos | Nada cambia en `turnos` | nuevo |
| 2 | paciente | "quiero un turno el jueves a las 10" | Agenda y confirma día y hora | Fila en `turnos` + evento | no romper |
```

"No romper" = casos de `pruebas/casos.md` del agente tocado.

### Decisiones fuera del encargo (las entrega el constructor)

```markdown
## Decisiones fuera del encargo
- [qué decidí] — [por qué: qué faltaba en el encargo]
(o "Ninguna")
```

### Parte de monitoreo (etapa 5)

```markdown
## Parte de monitoreo — pruebas desde AAAA-MM-DD HH:MM
- ✅ caso 1 — ejec. 7012
- ❌ caso 2 — ejec. 7015, nodo `Buscar turno`: devolvió 0 filas y el agente dijo "error del sistema"
```

### Ronda N (etapa 6)

```markdown
## Ronda 2 — [falla en una línea]
**Causa:** [qué pasó, con la ejecución que lo muestra]
**Encargo:** [mismo formato de arriba, solo lo que cambia]
**Pruebas a repetir:** casos #… + regresión del agente
```

### Registro de diferencias (cuando construye Codex)

Desde el cierre del piloto (2026-10-03) se anota solo la tabla y las pruebas
en la primera vuelta; la cuota ya no se mide por trabajo (ccusage da totales
por día, no por tarea).

```markdown
## Medición
| Diferencia | Gravedad | Origen | Cómo se encontró |
|---|---|---|---|
| [qué difiere del encargo] | grave / menor | hueco del encargo / error de lectura | Validar vuelta 1 / Probar / Monitorear |

- Pruebas que pasaron en la primera vuelta: X de Y
- Rondas de corrección: N (construcción: a · diseño: b)
- Tiempo de Codex: ...
```

- **Grave:** cambia lo que hace el flujo. **Menor:** nombre, posición o algo
  cosmético.
- **Hueco del encargo:** el plan no lo decía. **Error de lectura:** el plan lo
  decía y el constructor hizo otra cosa.
