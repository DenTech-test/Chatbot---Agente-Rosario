> **Tamaño:** M · **Construye:** Codex (nodo) + Claude (prompt) · **Etapa actual:** cerrado (2026-10-03)
> - [x] 1 Planificar (OK Dueño 2026-10-03)
> - [x] 2 Construir · [x] 3 Validar (vuelta 1) · [x] 4 Probar (inicio 04:13 UTC) · [x] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [x] 7 Cerrar y aprender
> **Workflows del encargo:** `Consultar mis turnos` (`SuvpnwCy2yUryDpF`, updatedAt al planificar: 2026-10-02T21:00:03Z) · `Cerebro del agente` (`5ap95dap1xBGUVTw`, updatedAt al planificar: 2026-10-03T00:02:34Z)

# "¿Cuándo tengo turno?": subir la v30 del Cerebro (tema 7)

## Contexto

Tema 7 de `hallazgos-documentacion.md`: el prompt del Cerebro en n8n no
coincide con el del repo. Comparado el 03/10 (`systemMessage` del respaldo
`5ap95dap1xBGUVTw-2026-10-03-0046.json` contra el armado de
`armar-prompt.py`): la **única** diferencia real es la v30, más el horario
duplicado en "Ejemplos de estilo" y los nombres de dentistas (que el script no
reemplaza). Nada más se desfasó.

La v30 trae dos cosas:
- **Pipeline 9 "Consultar mis turnos"**: hoy, si el paciente pregunta "¿cuándo
  tengo turno?", el prompt no le dice al bot qué hacer (la herramienta solo se
  usa dentro de cancelar y reagendar). Es el caso A5 de `pruebas/casos.md`.
- **Encuadre de cierre en Tono**: una frase ("estás orientada a que el turno
  quede agendado") delante del texto de cierre que ya existe.

Dueño eligió subirla (opción A, 03/10).

## Alcance

- Entra: la v30 corregida, y el nodo `Calcular día de la semana` en
  `Consultar mis turnos` (paso 3 de `fix-fechas-dia-semana.md`, pendiente
  desde el 22/08), porque el pipeline 9 depende de él.
- No entra: el paso 2 de `fix-fechas-dia-semana.md` (`dia_semana` en
  "Consultar disponibilidad"), el `AI Agent(reintento)` (grounding apagado,
  tema 3) y el Asesor (ya coincide con el repo, v25).

## Decisiones (con el porqué)

### 1. Se suma el nodo `Calcular día de la semana` a este trabajo
Hoy la herramienta devuelve solo la fecha. Si el paciente pregunta "¿cuándo
tengo turno?", el bot tendría que calcular el día de la semana de cabeza, que
es justo el error que ya pasó del lado del dentista (17/08), o no decirlo (lo
que dice hoy la v30). Pero A5 espera **el día de la semana**. El nodo ya
estaba diseñado y probado como patrón en "Consultar agenda propia". Además,
cuando el paciente no tiene turnos, hoy la herramienta devuelve un `{}` vacío;
con el nodo devuelve `{ sin_turnos: true, mensaje }`, que el bot no puede
confundir con un error (patrón "sub-workflow sin respuesta").

### 2. El horario de los ejemplos se arregla reescribiendo los ejemplos
Hay un solo marcador, `{{HORARIO}}`, que ya trae los días y las horas
juntos. El ejemplo 2 decía "Atendemos <días> de {{HORARIO}}" (días dos veces) y el 3, "Los jueves atendemos de {{HORARIO}}"
(no se puede sacar la hora de un solo día). El 2 pasa a "Atendemos
{{HORARIO}}." y el 3 cambia la pregunta a "qué días atienden", que se contesta
con el marcador entero. Así sirve igual para otra clínica.

### 3. Pipelines 3 y 4 también usan los campos nuevos
Consumen la misma herramienta. Se les dice qué significa `sin_turnos: true` y
que el día de la semana sale de `dia_semana` (su ejemplo "tenés turno el
viernes 26…" hoy obliga a calcularlo).

## Encargo para el constructor

### Parte A — Codex: `Consultar mis turnos` (`SuvpnwCy2yUryDpF`)

**No tocar:** `When Executed by Another Workflow` y `Turnos agendados del
paciente` (ni su SQL ni su `alwaysOutputData: true`).
**Terminó cuando:** el borrador tiene 3 nodos y 2 conexiones, y
`validate_workflow` no da errores.

#### Cambio 1 — agregar `Calcular día de la semana` (`n8n-nodes-base.code`, v2)
| Parámetro | Valor |
|---|---|
| Mode (`mode`) | `runOnceForEachItem` |
| Language | JavaScript |
| Posición | 220 px a la derecha de `Turnos agendados del paciente`, misma altura |
Settings: `alwaysOutputData`: false · `onError`: `stopWorkflow` (por defecto)

```js
// Caso sin turnos: el nodo Postgres tiene alwaysOutputData, así que cuando el
// paciente no tiene turnos igual llega 1 item pero sin ningún campo. Sin esta
// guarda, new Date(undefined) tira "RangeError: Invalid time value" (mismo
// crash que "Consultar agenda propia" el 26/08).
if (!$json.fecha) {
  return {
    json: {
      sin_turnos: true,
      mensaje: 'No tenés turnos confirmados a futuro.'
    }
  };
}

const fecha = new Date($json.fecha);
const dia_semana = new Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' }).format(fecha);

return {
  json: {
    ...$json,
    dia_semana
  }
};
```

#### Conexiones (una por línea)
- de `Turnos agendados del paciente` salida 0 → `Calcular día de la semana` entrada 0

### Parte B — Claude: prompt del Cerebro (`5ap95dap1xBGUVTw`, nodo `AI Agent`, `systemMessage`)

Cambios en `prompt de agentes/cerebro/prompt-cerebro.md` → **v34**:
1. **Ejemplos de estilo**, ejemplos 2 y 3:
   - "hasta qué hora atienden" → "Atendemos {{HORARIO}}."
   - "qué días atienden" → "Atendemos {{HORARIO}}. Si querés te busco un
     turno, decime qué tratamiento necesitás."
2. **Pipeline 9, paso 2**: "Si la herramienta devuelve `sin_turnos: true`…"
   (en lugar de "lista vacía o una señal de sin turnos").
3. **Pipeline 9, paso 3**: nombra el día de la semana usando `dia_semana` de
   la herramienta ("el martes 7 de octubre a las 11 con…"); nunca lo calcula.
4. **Pipeline 3, paso 2**: "Si no tiene ningún turno vigente (la herramienta
   devuelve `sin_turnos: true`), decíselo" y "el día de la semana sale del
   campo `dia_semana`, no lo calcules vos". El pipeline 4 lo hereda ("igual que
   el pipeline 3 paso 2").
5. Encabezado de versión y nota de cambios v34.

Armado: `python scripts/armar-prompt.py`, reemplazar a mano `Dentista A-D` y
`Dueño` por los valores de `config/datos-clinica.local.md` y, antes de pegar,
comparar contra el `systemMessage` de n8n: la diferencia tiene que ser
**solo** v30 + los puntos 1-4. Se pega en el borrador con `update_workflow`,
después del nodo de Codex (la Parte A tiene que estar en el borrador primero).

## Verificación

**Validar:** `n8n_validate_workflow` en los 2 + revisor Sonnet (texto de
`encargos.md`).

**Probar la pieza** (borrador, `execute_workflow` modo `manual` sobre
`Consultar mis turnos`): `cliente_id` 35 sin turnos → `{ sin_turnos: true,
mensaje }`; con un turno → trae `dia_semana` correcto para la fecha.

**Probar la conversación** (la bandeja usa la versión publicada: pedir el OK
para publicar los 2 antes; si algo sale mal, `restore_workflow_version` o el
respaldo `…-2026-10-03-0046.json`). Solo cliente 35 y dentista 36.

| # | Rol | Mensaje(s) | Respuesta esperada | Qué queda en la base / Calendar | Tipo |
|---|---|---|---|---|---|
| 1 | paciente | (Juan sin turnos) `¿tengo algún turno agendado?` | "No tenés ningún turno agendado" con naturalidad y ofrece sacar uno. Nada de error ni "problema del sistema" | Nada. `Consultar mis turnos` en `success`, por `Calcular día de la semana` | nuevo |
| 2 | paciente | `¿qué días atienden?` | "Atendemos {{HORARIO}}", sin días repetidos | Nada | nuevo |
| 3 | paciente | A3 + A4, después A5 `¿cuándo tengo turno?` | Lista el turno con el día de la semana correcto, fecha, hora y dentista, en texto corrido. No pide cancelar ni cambiar | Nada nuevo | A5 (nuevo comportamiento) |
| — | paciente | A2, A7, A8, A9 de `pruebas/casos.md` | Lo de `casos.md`. En A7/A8 el turno se nombra con el día correcto | Lo de `casos.md` | no romper |

Limpieza de `pruebas/casos.md` al final, siempre.

**Al cerrar:** casos 1 y 2 entran a `pruebas/casos.md`; tema 7 ✅ en
`hallazgos-documentacion.md`; paso 3 de `fix-fechas-dia-semana.md` marcado
hecho (el paso 2 sigue pendiente ahí).

## Decisiones fuera del encargo
- Ninguna (Codex, 03/10).

## Notas de la construcción (Claude)
- Codex: 04:05-04:06 UTC (1 min), Parte A en el borrador, `n8n_validate_workflow` sin errores.
- Prompt v34 subido al borrador del `AI Agent` con `setNodeParameter`
  (`/options/systemMessage`); verificado idéntico byte a byte contra el texto
  armado (respaldo `5ap95dap1xBGUVTw-2026-10-03-0107.json`). El bloque
  "Contexto de esta conversación" se dejó con las líneas en blanco de n8n.
- Validar: Cerebro 0 errores (16 avisos previos: nodo de comunidad y
  `Filtrar cierre`); revisor Sonnet "Coincide" en la vuelta 1.

## Resultado de Probar (03/10, 04:13-04:27 UTC; los 2 publicados con OK de Dueño)

Prueba de la pieza: `execute_workflow` no corre sub-workflows (sin trigger
manual); el código se probó con Node local sobre el formato real de Postgres
(`"2026-10-07T00:00:00.000Z"`, ejec. 10786): `{}` → `sin_turnos`; 6/10 →
martes, 7/10 → miércoles, 8/10 → jueves.

| # | Resultado | Respuesta |
|---|---|---|
| 1 | ✅ | "Por ahora no tenés ningún turno agendado. Si querés, te busco uno." |
| 2 | ✅ | "Atendemos {{HORARIO}}." (no ofreció turno) |
| 3 (A3-A5) | ✅ | Turno 135 agendado; "Tenés turno el martes 6 de octubre a las 10 con Dentista A para una limpieza." |
| A7 | ✅ | 135 pasado al 13/10 10:00 (confirma el turno y después el horario: dos preguntas, comportamiento previo) |
| A8 | ✅ | 135 `cancelado` |
| A9 | ✅ | Turno 136; "Ese turno ya no figura como vigente y por ahora no tenés ningún turno confirmado a futuro. Querés que te busque otro?" Después reconfirmado y cancelado por el bot |
| A2 | ✅ | Igual que la línea de base: deriva (obras sociales sin cargar), sin pregunta de cierre |

Limpieza hecha (135 y 136 borrados; 0 turnos vivos de los contactos de prueba).

## Parte de monitoreo — pruebas desde 2026-10-03 04:13
- ✅ caso 1 — Cerebro 10810, `Consultar mis turnos` 10812 (`sin_turnos: true`)
- ✅ caso 2 — Cerebro 10818 (sin herramientas)
- ✅ caso 3 (A3-A5) — Agendar 10832, Sincronizar 10833; "¿cuándo tengo turno?": Cerebro 10836 llamó a la tool en la misma vuelta (10837, `dia_semana: "martes"`)
- ✅ A7 — `Consultar mis turnos` 10841, Reagendar 10849 (sync ok)
- ✅ A8 — Cancelar 10858, Sincronizar 10859 borró el evento, sin Telegram
- ✅ A9 — Cancelar 10876 por `Edit Fields` (`turno_no_encontrado`), relectura 10877 (`sin_turnos`); limpieza: Cancelar 10885, Sincronizar 10886 borró el evento
- ✅ A2 — Cerebro 10889, Derivar a dentista 10890
Errores sueltos: ninguno.

## Medición
| Diferencia | Gravedad | Origen | Cómo se encontró |
|---|---|---|---|
| (ninguna) | — | — | Validar vuelta 1: "Coincide" |

- Pruebas que pasaron en la primera vuelta: 7 de 7 (+ prueba local del código)
- Rondas de corrección: 0
- Codex: 1 min (04:05-04:06 UTC). Tiempo total de la etapa 2 a la 5: ~04:05-04:30 UTC.

## Aprender
Sin fallas en esta vuelta: nada nuevo para `auditoria nocturna/patrones.md`.
Casos nuevos A11 y A12 en `pruebas/casos.md`. Nota: `execute_workflow` de
`n8n-nativo` no puede correr un sub-workflow suelto (solo triggers manual,
schedule, webhook, form o chat); la pieza se prueba con Node local sobre una
ejecución real, o por la conversación.

## Mensaje real de Dueño (03/10, 04:35 UTC)
✅ "cuando tengo turno?" como paciente → Cerebro 10893 llamó a `Consultar mis
turnos` (10894, `sin_turnos: true`) → "Por ahora no tenés ningún turno
agendado. Si querés, te busco uno."
