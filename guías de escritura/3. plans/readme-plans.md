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
- Se escribe/actualiza en el paso 4 del flujo "construir una feature nueva"
  de `AGENTS.md`, y se archiva junto con su `-proceso.md` en el paso 7 del
  mismo flujo (sin cambios en ese procedimiento).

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
