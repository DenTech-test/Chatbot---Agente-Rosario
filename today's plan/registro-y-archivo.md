# Plan: registrar toda la documentación del sistema + archivar planificaciones

> 2026-09-25: Partes 1 y 3 ejecutadas por documentacion-flujos.md (L0-L9). Stock pendiente en el L10. Parte 2 sigue abierta en plan-omega.md.

> **2026-09-24**: las Partes 1 y 3 ya no se ejecutan desde acá, sino desde
> `today's plan/documentacion-flujos.md` (lotes L0-L10). Hubo un cambio
> respecto de 1.1: las carpetas se agrupan **por función**, no copiando las de
> n8n (decisión de Dueño), así que el input pendiente ya no hace falta. La
> Parte 2 sigue abierta en `plan-omega.md`.

> Meta-plan (proceso, no feature). Se archiva apenas se completa. Decisiones ya
> tomadas con Dueño el 2026-09-06 vía `AskUserQuestion`; queda 1 input suyo
> pendiente (estructura de carpetas de n8n).

## Contexto

- `nodos/` / `index/` / `project status/` cubren ~6 workflows de 24. Diez sin
  nada, seis parciales. Detalle: `project status/inventario-flujos-2026-09-06.md`.
- `today's plan/` acumuló ~14 planes no vacíos en estados mezclados (activos,
  bloqueados, hechos-sin-archivar, superseded, absorbidos) + ~9 pares de
  archivos de 0 bytes. Dueño ya no puede navegarlos: depende de que Claude los
  lea por él cada sesión.
- **Objetivo**: dejar TODO el sistema registrado con una estructura navegable,
  y `today's plan/` con solo lo activo + un índice. De ahí en más, solo
  mantenimiento incremental (pasar lo nuevo y las correcciones a la doc del
  workflow que se tocó).

---

## Parte 1 — Estructura de documentación

### 1.1 Carpetas: espejo de las carpetas de n8n

`nodos/<carpeta-n8n>/<nombre-del-workflow>/` — **una subcarpeta por
workflow**, agrupadas en carpetas padre que **replican cómo Dueño agrupó los
workflows en n8n** (n8n tiene carpetas que alojan varios flujos "de lo
mismo"). Así, al entrar a `nodos/` no están los 24 tirados sueltos.

- **INPUT PENDIENTE DE BRUNO**: la lista de carpetas de n8n y qué workflow va
  en cada una. El MCP `n8n-mcp` no expone las carpetas (`folders`) de n8n,
  solo `tags` — hay que pasarlo a mano una vez.
- Tools compartidas (ej. `Consultar disponibilidad`, la usan Cerebro / Asesor
  / Renegociación): van en la carpeta de n8n donde Dueño las tenga. Si están
  sueltas en n8n → `nodos/compartidas/`.
- `index/` sigue el mismo espejo: un `index/<carpeta-n8n>.md` por carpeta
  (visión de esa carpeta: qué workflows tiene, cómo se conectan entre sí y con
  el resto).
- `project status/`: un único `node-list-sistema.md` maestro como checklist de
  avance de la documentación (reemplaza los `node-list-<iniciativa>.md`
  sueltos, que se pliegan adentro).

### 1.2 Profundidad: escalonada

- Workflow de **≤4 nodos y sin ramas** (If / Switch / Filter): **1 nota de
  workflow** — plantilla nueva `guías de escritura/1. nodes/readme-workflow-simple.md`
  (propósito · inputs del trigger · query/lógica central · shape del output ·
  credencial · quién lo llama).
- Workflow **grande o con ramas**: **nota por nodo**, plantilla actual
  `guías de escritura/1. nodes/readme-nodes-2.md`.

### 1.3 Quién produce el contenido

Claude, leyendo cada workflow por MCP en modo lectura (`n8n_get_workflow`).

### 1.4 Orden de escritura

1. **Recepción anterior** (`v0AU0ExcDt4flZK9`, 32 nodos, cero doc) — es la
   entrada; sin esto el mapa arranca por el medio.
2. **Cerebro del agente** (`5ap95dap1xBGUVTw`, 40, 1/40).
3. **Sincronizar turno con Calendar** (`EiYAShjmkhLNSSpj`, 17) — crítico y
   compartido; ya tiene carpeta `nodos-Calendario/` vacía esperándolo.
4. Tools del Cerebro sin doc: `Agendar turno` (`mzjO31ZGj9opz0d4`),
   `Cancelar turno` (`PG4C3sSwatVgIMjx`), `Consultar mis turnos`
   (`SuvpnwCy2yUryDpF`), `Guardar nombre completo` (`2aHYnB21hGXWIoKQ`).
5. Tools del Asesor sueltas: `Consultar bloqueos propios` (`939oGHOgnuYil45K`),
   `Buscar paciente por nombre` (`Tg36zktXWXiLjkjT`), internals de
   `Consultar agenda propia` (`OiYh8KSPIoyxcnIX`), completar
   `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`).
6. Completar parciales: `Bloquear horario` (falta el `Set` "Bloqueo ya
   existente"), `Derivar a dentista` (`z976901fyjbuhaBy`), `Reagendar turno`
   (`ffX2QZ5G98mx0J4U`).
7. Programados: `Limpieza - Purgar memoria n8n_chat_histories`
   (`JEBhk4uylKdWfKNZ`), `Notificación de error` (`GauPCQRT2vpzfG9C`).

Los ya completos (`Asesor dentista`, `Detectar turnos afectados`,
`Renegociación de turno`, `Limpieza - Resumir`, `Cancelar/Reagendar turno
(dentista)`) se **migran** a la estructura nueva sin reescribir el contenido.

### 1.5 Regla "de acá en adelante" (va a AGENTS.md)

Después de cualquier cambio en un workflow (nodo nuevo, cambio de parámetro,
recableado): actualizar `nodos/<carpeta>/<workflow>/`, la fila en
`project status/node-list-sistema.md`, y el `index/` de esa carpeta si
cambiaron conexiones. Reemplaza los pasos 6-7 del "Flujo de trabajo" de
AGENTS.md, que hoy asumen "carpeta por iniciativa".

---

## Parte 2 — Archivar planificaciones

### 2.1 Triage (Claude lee cada plan y lo clasifica)

Estados: **Activo** (queda en `today's plan/`) · **Hecho** · **Superseded**
(lo reemplazó otro plan) · **Absorbido** (su contenido pasó a otro doc).

Clasificación preliminar (los marcados "confirmar" hay que leerlos):

| Plan | Preliminar |
|---|---|
| `latest.md` (Duración custom + gancho cascada) | Activo |
| `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` | Activo |
| `renegociacion-vencida.md` | Activo (aprobado, sin implementar) |
| `fix-enrutamiento-renegociacion.md` | Activo (bloqueado, dependencia de no-atiendo) |
| `fix-fechas-dia-semana.md` | Activo (prompts hechos, nodos + test pendientes) |
| `pruebas-restantes.md` | Activo (checklist) |
| `reorganizacion-prompt-asesor-dentista.md` | Activo (falta que Dueño suba v4 a n8n y pruebe) |
| `reorganizacion-prompt-cerebro.md` | Activo (falta que Dueño suba v19 a n8n y pruebe) |
| `llenar-datos-consultorio.md` | Confirmar (probable activo/parcial) |
| `cambio-prompt-agente.md` | Superseded → `futuras mejoras/plan-verificar-grounding.md` |
| `demo-secretaria.md` | Absorbido (memoria `demo-secretaria absorbido`) |
| `corrección de duplicados en db.md` | Confirmar |
| `defensa-de-seguridad.md` | Confirmar (probable Hecho) |
| `investigacion-n8n-chat-histories.md` | Confirmar (probable Hecho/investigación cerrada) |

**Dueño revisa el triage final antes de que Claude mueva o distribuya nada.**

### 2.2 Antes de archivar un plan multi-flujo: distribuir su contenido

Para cada plan que se archiva y que tocó **varios** workflows: Claude extrae
qué se hizo / decidió por cada workflow y lo refleja en la doc de ESE workflow
(`nodos/<carpeta>/<workflow>/` + `index/`). Recién después se mueve el archivo
del plan.

Ejemplo (palabras de Dueño): un plan que tocó el nodo del flujo 1, el del
flujo 5 y el del flujo 3 no se asocia a ninguno — pero los cambios del flujo 1
quedan en el archivo del flujo 1, los del 3 en el del 3, los del 5 en el del
5, y el plan va a `Archivo/planes/`.

### 2.3 Dónde se archiva cada plan

- Plan de **un solo flujo**, ya terminado → `Archivo/<flujo>/planes/<AAAA-MM-DD>.md`
  (como hoy).
- Plan **multi-flujo o sin flujo claro** → **`Archivo/planes/<AAAA-MM-DD>-<nombre>.md`**
  (carpeta nueva a nivel proyecto).
- El `-proceso.md` sibling viaja con su plan.

### 2.4 Índice de planes activos

Crear **`today's plan/ESTADO.md`**: una línea por plan activo — nombre ·
estado (activo / bloqueado-en-qué) · workflows que toca · próximo paso. Es lo
que Dueño lee para orientarse sin abrir cada plan. Se actualiza al abrir o
cerrar un plan.

### 2.5 Limpieza

Borrar los ~9 pares de archivos de plan de 0 bytes (`asesor-dentista.md`,
`bloqueos-dentista.md`, `fin-de-conversacion.md`, `nuevo-plan.md`,
`prompt-cerebro.md`, `agendar-turno-nuevo-dentista.md`,
`manejo-de-errores-en-el-agente.md`, `renegociacion-turnos.md`,
`limpieza-historial.md` — y sus `-proceso.md`).

---

## Parte 3 — AGENTS.md

Actualizar "Mapa de carpetas" y pasos 6-7 del "Flujo de trabajo":
- `nodos/` = carpeta por workflow, agrupadas espejando las carpetas de n8n.
- Plantilla escalonada (simple vs. por nodo).
- `project status/node-list-sistema.md` maestro.
- `Archivo/planes/` para planes multi-flujo; regla de distribuir contenido
  antes de archivar.
- `today's plan/ESTADO.md` como índice de planes activos.

---

## Reparto

- **Claude solo** (MCP lectura + archivos): toda la Parte 1; triage y
  distribución de Parte 2; `ESTADO.md`; borrar vacíos; editar AGENTS.md.
- **Dueño**: (1) pasar la lista de carpetas de n8n y sus workflows; (2)
  revisar el triage antes de archivar nada; (3) confirmar los planes marcados
  "confirmar".

## Próximos pasos

1. Dueño pasa la estructura de carpetas de n8n.
2. Claude: plantilla `readme-workflow-simple.md` + esqueleto `nodos/<carpeta>/`.
3. Claude: escribe la doc en el orden 1.4 + migra las existentes.
4. Claude: lee los planes sin clasificar → triage completo → Dueño lo revisa.
5. Claude: distribuye contenido de los planes a archivar → los mueve.
6. Claude: `ESTADO.md`, borra vacíos, actualiza AGENTS.md.
7. Se archiva este plan (a `Archivo/planes/`).

## Verificación

- Todo workflow activo tiene carpeta en `nodos/` con al menos su nota de
  workflow y fila en `node-list-sistema.md`.
- `today's plan/` tiene solo planes activos + `ESTADO.md` (sin archivos de 0
  bytes).
- `Archivo/planes/` tiene los planes multi-flujo; cada cambio de esos está
  reflejado en la carpeta del workflow correspondiente.
- AGENTS.md coherente con la estructura nueva.
