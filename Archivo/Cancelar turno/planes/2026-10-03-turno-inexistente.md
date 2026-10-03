> **Tamaño:** M · **Construye:** Codex (workflows) + Claude (prompts) · **Etapa actual:** ✅ cerrado 2026-10-03 (ver "Prompt del Cerebro desfasado")
> - [x] 1 Planificar (OK Dueño 2026-10-02)
> - [x] 2 Construir (4 sub-workflows + Asesor v25 + Cerebro v33) · [x] 3 Validar (vuelta 1, "Coincide") · [x] 4 Probar (inicio 00:10 UTC del 03/10) · [x] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [x] 7 Cerrar y aprender (03/10)
> **Workflows del encargo** (updatedAt al planificar, 02/10):
> `Cancelar turno` (`PG4C3sSwatVgIMjx`, 2026-10-02T21:00) ·
> `Reagendar turno` (`ffX2QZ5G98mx0J4U`, 2026-10-02T21:00) ·
> `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`, 2026-10-02T20:59) ·
> `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-10-02T20:59) ·
> `Cerebro del agente` (`5ap95dap1xBGUVTw`, 2026-10-02T21:00) ·
> `Asesor dentista` (`ATCmt3cnHKezcwZw`, 2026-10-02T20:59)

# Turno que ya no está vigente → "problema del sistema" (tema 1, piloto del escalón 7)

## Contexto

Si el paciente (o el dentista) confirma cancelar o reagendar un turno que
**dejó de estar vigente** entre que el bot se lo mostró y que dijo "sí", el bot
contesta "No pude… por un problema del sistema". Reproducido hoy (ejecución
**10349**, tema 1 de `hallazgos-documentacion.md`): `Traer turno` devuelve 0
filas y el workflow termina ahí. Las 4 piezas (Cancelar y Reagendar, del
paciente y del dentista) son iguales en esto.

Lo que se busca: que en ese caso el bot diga con naturalidad que ese turno ya
no figura como vigente, mire de nuevo los turnos y ofrezca seguir, sin hablar
de errores ni de "reintentar en un rato".

Es el piloto del escalón 7 de `ciclo-de-trabajo.md`: construye Codex y se
mide.

## Decisiones (con el porqué)

1. **`alwaysOutputData: true` en `Traer turno`, en los 4 workflows.** Es el
   arreglo estándar del patrón "sub-workflow sin respuesta" (ya aplicado 5
   veces). Con 0 filas, el nodo pasa un ítem vacío y el `If` que ya existe lo
   manda a su rama "no disponible", que hoy nunca se alcanza.
2. **El `If` no se toca.** Ya pregunta si `dentista_id` vino cargado: con el
   ítem vacío da falso, y con un turno real sigue dando verdadero (el camino
   feliz se probó hoy, ejecución 10357). Cambiarlo agrega riesgo sin ganancia.
3. **La rama "no disponible" (`Edit Fields`) suma `motivo:
   "turno_no_encontrado"` y un mensaje más claro.** Por qué: en Reagendar del
   paciente, el prompt dice "si responde que el horario ya no está
   disponible, ofrecé otro horario", y el mensaje actual ("Ese turno ya no
   está disponible para reagendar", con `disponible: false`) se confunde con
   eso. El `motivo` le da al agente una señal que no se puede confundir.
4. **Prompts: una regla corta en cada agente** para ese `motivo`: no es un
   error ni se reintenta; se vuelve a consultar la lista de turnos y se le
   cuenta lo que sí hay. En el Cerebro va junto a la regla 4 de la sección de
   éxito/fallo (que hoy dice "ofrecele reintentar en un rato", justo lo que no
   queremos acá). En el Asesor, en los pipelines 4 y 5. Versiones: Cerebro
   **v33**, Asesor **v25**.
5. **Tamaño M**, como fijó el escalón 7, aunque son 4 workflows: el cambio es
   el mismo en los 4 y no toca conexiones ni la base.
6. **Quién construye:** Codex hace los 4 workflows (lo que mide el piloto).
   Los prompts los sube Claude con `scripts/armar-prompt.py` (decisión 11 del
   ciclo).

## Encargo para el constructor (Codex)

Herramienta: `n8n-nativo` → `update_workflow` sobre el **borrador**. No
publicar ni ejecutar. Valores con marcadores; nada real.

**No tocar** (en los 4): el `If` que sigue a `Traer turno`, la SQL de `Traer
turno`, las conexiones, y todo lo que está después de la rama verdadera.

**Terminó cuando:** en los 4, `Traer turno` tiene `alwaysOutputData: true`,
el `Edit Fields` tiene los 3 campos de abajo, y `n8n_validate_workflow` no da
errores nuevos.

### Cambio 1 — `Traer turno` (`n8n-nodes-base.postgres`, v2.6), en los 4

| Workflow | id del nodo |
|---|---|
| `Cancelar turno` | `64c8a54b-1910-46ad-b2bb-0f6c3e2c285d` |
| `Reagendar turno` | `af16a2ed-83f0-4a35-bb77-ba8c78c33a9c` |
| `Cancelar turno (dentista)` | `31fd18cd-596e-4c94-be00-ec352add4500` |
| `Reagendar turno (dentista)` | `839cd87f-2182-4ae3-9083-f4bcd76fcbaf` |

Settings: `alwaysOutputData`: **true** · `onError`: sin cambio. Parámetros: sin
cambio.

### Cambio 2 — `Edit Fields` (`n8n-nodes-base.set`, v3.4), en los 4

Mantener los campos que ya tiene y sus ids. Cambiar el valor de `mensaje` y
agregar `motivo`:

| Workflow (id del nodo) | `mensaje` (string) | campo que se mantiene | `motivo` (string, nuevo) |
|---|---|---|---|
| `Cancelar turno` (`dbd2b438-9caa-44f6-8488-c38fe9b50e19`) | `No encontré ese turno como vigente: puede que ya se haya cancelado o movido.` | `cancelado`: false (boolean) | `turno_no_encontrado` |
| `Reagendar turno` (`378d06cb-729a-48e8-97b8-bcc8cf27f8a4`) | `No encontré ese turno como vigente: puede que ya se haya cancelado o movido.` | `disponible`: false (boolean) | `turno_no_encontrado` |
| `Cancelar turno (dentista)` (`5713055f-99dc-4d78-aac5-b95cf5883fa1`) | `No encontré ese turno como vigente en tu agenda: puede que ya se haya cancelado o movido.` | `cancelado`: false (boolean) | `turno_no_encontrado` |
| `Reagendar turno (dentista)` (`41c57ba4-609e-403b-9f3d-4d4e8425b02f`) | `No encontré ese turno como vigente en tu agenda: puede que ya se haya cancelado o movido.` | `disponible`: false (boolean) | `turno_no_encontrado` |

### Conexiones
Ninguna cambia.

## Cambio de prompts (Claude)

Antes: comparar el `systemMessage` actual de n8n con la copia del repo (tema 7,
prompts desfasados). Si difieren en algo más que los marcadores, frenar y
avisar.

- **Cerebro** (`prompt de agentes/cerebro/prompt-cerebro.md`), después de la
  regla 4 de éxito/fallo (línea ~526), regla nueva:
  > 5. Si "Cancelar turno" o "Reagendar turno" devuelve `motivo:
  > "turno_no_encontrado"`, no es un error ni hay que reintentar: ese turno
  > dejó de estar vigente. Volvé a llamar a "Consultar mis turnos" y contale
  > al paciente, con naturalidad, que ese turno ya no figura y qué turnos
  > tiene ahora (o que no tiene ninguno), y preguntale cómo quiere seguir.
- **Asesor** (`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`),
  paso nuevo al final de los pipelines 4 y 5:
  > Si la herramienta devuelve `motivo: "turno_no_encontrado"`, no es un
  > error: ese turno ya no está vigente. Volvé a llamar a "Consultar agenda
  > propia" y decile al dentista qué hay ahora para ese paciente.
- Encabezado de versión y nota de cambios en cada archivo (v33 / v25).
- `python scripts/armar-prompt.py "<prompt>.md"`, revisar "Dentista A-D" y
  "Dueño" a mano (no los reemplaza), y pegar en el borrador de cada agente.

## Verificación

**Validar:** `n8n_validate_workflow` en los 4 + revisor Sonnet con el texto de
`encargos.md`.

**Probar** (la bandeja usa la versión publicada: pedir el OK para publicar los
6 workflows antes de las conversaciones; si algo sale mal, se vuelve con
`restore_workflow_version` o el respaldo). Método para provocar el caso, el
mismo que lo reprodujo hoy: el bot pide confirmación → el turno se pasa a
`cancelado` con `db.py` → se manda el "sí".

| # | Rol | Mensaje(s) | Respuesta esperada | Qué queda en la base / Calendar | Tipo |
|---|---|---|---|---|---|
| 1 | paciente | agenda turno `<M>` → "quiero cancelar ese turno" → (`db.py` lo cancela) → "sí" | Dice que ese turno ya no figura y que no tiene turnos vigentes. Nada de "problema del sistema" ni "reintentar" | Ejecución de `Cancelar turno` en `success`, pasando por `Edit Fields` | nuevo |
| 2 | paciente | agenda turno `<M>` → "pasalo al `<M+1 semana>` misma hora" → (`db.py` lo cancela) → "sí" | Igual que el 1. No ofrece otro horario como si fuera falta de lugar | Ejecución de `Reagendar turno` en `success`, por `Edit Fields` | nuevo |
| 3 | dentista | B2 (agenda a Juan) → "cancelá el turno de Juan del `<M>`" → (`db.py` lo cancela) → "sí" | Dice que ese turno ya no figura en su agenda | `Cancelar turno (dentista)` en `success`, por `Edit Fields`; a Juan no le llega aviso | nuevo |
| 4 | dentista | B2 → "pasá el turno de Juan al `<M+1 semana>` a las 11" → (`db.py` lo cancela) → "sí" | Igual que el 3 | `Reagendar turno (dentista)` en `success`, por `Edit Fields` | nuevo |
| 5 | dentista | B2 → "cancelá el turno de Juan del `<M>`" → "sí" (sin tocar la base) | Cancela y confirma | Turno `cancelado`, evento borrado | no romper (camino feliz del dentista) |
| — | paciente | A4, A7, A8 de `pruebas/casos.md` | Lo de `casos.md` | Lo de `casos.md` | no romper |
| — | dentista | B1, B3, B8 de `pruebas/casos.md` | Lo de `casos.md` | Lo de `casos.md` | no romper |

Limpieza de `pruebas/casos.md` al final, siempre. Los turnos que queden
`confirmado` con un dentista real se cancelan por el bot (para borrar su
evento de Calendar) antes del `delete`.

**Al cerrar:** casos 1-4 entran a `pruebas/casos.md` (reemplazan A9 y B8, que
hoy no provocan el bug), y el tema 1 de `hallazgos-documentacion.md` se marca
✅. El patrón ya existe en `auditoria nocturna/patrones.md`; se suma este caso.

## Decisiones fuera del encargo (Codex, 02/10)
- Usé `motivo-turno-no-encontrado` como `id` del nuevo campo `motivo` — el
  encargo no especificaba id para ese assignment nuevo.

## Notas de la construcción (Claude)
- **Asesor v25:** el `systemMessage` de n8n coincidía con el repo antes del
  cambio; subido al borrador y verificado idéntico (respaldo `ATCmt3cnHKezcwZw-2026-10-02-2057.json`).
- **`AI Agent(reintento)` del Cerebro:** tiene su propio prompt, sin copia en el
  repo, y hoy no corre (grounding apagado, tema 3). Queda afuera.
- **Prompt del Cerebro desfasado:** el de n8n NO coincide con el repo. El repo
  tiene cosas que nunca se subieron (pipeline 9 "Consultar mis turnos" y el
  encuadre de cierre en Tono, de v30) y un error al armar el horario ("jueves
  de martes, miércoles y jueves de 8:30…", líneas ~745-747). **Decisión de
  Dueño (02/10): solo la regla.** Se agregó la regla 5 (y "(salvo el caso de
  la regla 5)" en la regla 4, para que no se contradigan) sobre el texto
  publicado; verificado idéntico (respaldo `5ap95dap1xBGUVTw-2026-10-02-2102.json`).
  La v30 y el horario duplicado pasan al tema 7 de `hallazgos-documentacion.md`.

## Resultado de Probar (03/10, 00:10-01:32 UTC; 6 workflows publicados con OK de Dueño)
| # | Resultado | Respuesta del bot |
|---|---|---|
| 1 | ✅ | "Ese turno ya no figura como vigente y ahora no tenés ningún turno agendado. Querés que te busque otro para la limpieza?" |
| 2 | ✅ | Igual que el 1; no ofreció otro horario |
| 3 | ✅ | "Ese turno ya no figura como vigente en tu agenda. Actualmente no tenés turnos confirmados a futuro." |
| 4 | ✅ | "El turno de Juan ya no figura como vigente en la agenda, así que no se puede reprogramar. Si querés, puedo agendarle uno nuevo…" |
| 5 | ✅ | Canceló y confirmó |
| A4, A7, A8 | ✅ | Agendó; movió del 6 al 13 con evento; canceló |
| B1, B2, B3, B8 | ✅ | |

Nota: en A8 ("cancelalo por favor" con el turno ya nombrado) el bot canceló sin
volver a preguntar. Ya pasaba antes; no es de este cambio.
Turnos usados: 122, 123, 124 (borrados en la limpieza).

## Parte de monitoreo — pruebas desde 2026-10-03 00:10 UTC
- ✅ caso 1 — ejec. 10379 (`Cancelar turno` → `Edit Fields`, motivo
  `turno_no_encontrado`); Cerebro 10378 volvió a llamar a "Consultar mis turnos"
- ✅ caso 2 — ejec. 10404 (`Reagendar turno` → `Edit Fields`)
- ✅ caso 3 — ejec. 10460 (`Cancelar turno (dentista)` → `Edit Fields`; no corrió el aviso al paciente)
- ✅ caso 4 (por comportamiento) — el Asesor, al recibir el "sí", vuelve a llamar a
  "Consultar agenda propia" (ejec. 10473 y, repetido en conversación nueva, 10515),
  ve que el turno no está y lo dice bien, **sin llamar** a `Reagendar turno
  (dentista)`. La rama "no encontrado" de ese sub-workflow no se puede provocar
  por chat; queda cubierta por lectura (revisor) y porque es el mismo cambio que
  se verificó ejecutando en los otros 3. Camino feliz del mismo sub-workflow:
  ejec. 10528 ✅ (turno 125 movido del 6 al 13).
- ✅ caso 5 — ejec. 10484 (cancelación, `sync_exitosa` true, aviso al paciente enviado)
- ✅ A8 10385 · A7 10416 · A4/B2 sin errores
- Errores sueltos: ninguno en la ventana.
- Visto de paso: el aviso al paciente del caso 5 lleva la fecha cruda ("Tue Oct
  06 2026 00:00:00 GMT…"). Ya está anotado como tema 29 (R5) de `hallazgos-documentacion.md`.

## Medición
- Pruebas que pasaron en la primera vuelta: 5 de 5 nuevas + 7 de 7 "no romper".
- Codex: lanzado 23:54 UTC, terminó 23:57 UTC (~102 mil tokens de Codex).
- `n8n_validate_workflow` de Codex: los 2 del paciente sin errores; los 2 del
  dentista con 5 errores de `typeVersion` en nodos fuera del encargo (falso
  positivo conocido).
- Validar vuelta 1 (revisor Sonnet): **Coincide**, sin cambios fuera del
  encargo. Diferencias: 0 graves, 0 menores. La única decisión fuera del
  encargo (id del campo `motivo`) no cambia nada.
- Riesgo preexistente que vio el revisor (no lo introdujo este cambio): en los
  2 del dentista, la cadena de aviso por Chatwoot e historial no tiene
  `onError` (patrón 4).
- Rondas de corrección: 0 (construcción: 0 · diseño: 0).
- Diferencias en Validar: 0 graves, 0 menores. Decisiones fuera del encargo: 1,
  inocua (id del campo `motivo`).
- Tiempo: Codex 3 min; ciclo completo (plan → monitoreo) ~2 h, la mayor parte
  en pruebas por chat (~25 s por mensaje) y un corte de conexión del script.
- Cuota: no medida con `ccusage` en esta vuelta (queda para los 2 trabajos M que siguen).
- Lectura para la decisión 7 del ciclo: 1 de 3 trabajos M del piloto, sin
  errores de lectura de Codex. El encargo era chico y muy explícito (ids de
  nodo y valores exactos); no prueba todavía encargos con conexiones nuevas.
