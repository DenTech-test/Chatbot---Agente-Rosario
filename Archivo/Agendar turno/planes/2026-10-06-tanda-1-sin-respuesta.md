> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** ✅ Cerrado (2026-10-06)
> - [x] 1 Planificar (OK Dueño 2026-10-06; revisión de Codex incorporada)
> - [x] 2 Construir (Codex, 06/10 22:16-22:18 UTC, 92.933 tokens; respaldos previos `respaldos-n8n/<id>-2026-10-06-1916.json`; borradores updatedAt 2026-10-06T22:18:21.984Z / 22:18:22.282Z / 22:18:23.328Z / 22:18:23.817Z / 22:18:24.161Z / 22:18:24.526Z en el orden de abajo; validación: solo falsos positivos de typeVersion, el error previo `Incorrect error output configuration` de `Marcar turno con error de sync` y el aviso esperado de `executeOnce`; decisiones fuera del encargo: solo posiciones e ids de los nodos nuevos) · [x] 3 Validar (vuelta 1: revisor Sonnet "Coincide", por diff de versiones; patrones 1, 2, 3, 9, 21 y 28 cubiertos) · [x] 4 Probar (inicio 22:20:18 UTC; borrador 11/11 + 6b ✅; publicado con OK de Dueño; bandeja 10/10, con el tema 37 nuevo visto en el camino; limpieza ✅) · [x] 5 Monitorear (Codex, 85.333 tokens: todo ✅ salvo el 1er intento de reagendar del dentista, ya diagnosticado como tema 37 (del modelo, fuera de la tanda); errores sueltos: ninguno)
> - [x] 6 Corregir (no hizo falta: 0 rondas) · [x] 7 Cerrar y aprender (casos B11 + corrida en `pruebas/casos.md`; tema 37 nuevo; documentación de Codex, 165.560 tokens, revisada por Claude con `git diff` + `check_datos.py`; temas 2, 23, 36 ✅ y 16, 17 en parte)
> **Workflows del encargo:**
> - `Bloquear horario` (`pysarHA4RAN2DVit`, updatedAt al planificar: 2026-10-02T20:59:46.986Z)
> - `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`, updatedAt: 2026-10-02T21:00:03.333Z)
> - `Agendar turno` (`mzjO31ZGj9opz0d4`, updatedAt: 2026-10-04T18:31:48.382Z)
> - `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, updatedAt: 2026-10-04T18:31:58.434Z)
> - `Ajustar stock` (`EDgQdsBlFBtw5kWW`, updatedAt: 2026-10-02T20:59:44.271Z)
> - `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`, updatedAt: 2026-10-02T20:59:44.271Z)

# Tanda 1 de hallazgos: "el bot dice que falló cuando no falló"

## Contexto

Cinco temas de `hallazgos-documentacion.md` con el mismo patrón (patrón 1 de
`auditoria nocturna/patrones.md`, "sub-workflow sin respuesta"): un nodo
devuelve 0 ítems, el sub-workflow se corta sin devolver nada y el agente
recibe "The workflow did not return a response" → contesta "error del
sistema" o "no se pudo", aunque a veces la acción sí se hizo.

| Tema | Workflow | Qué pasa hoy |
|---|---|---|
| 23 | `Bloquear horario` | Sin turnos afectados, `Call 'Detectar turnos afectados'` devuelve 0 ítems y `Responder resultado del bloqueo` no corre. **Pasa hoy** (caso B6, ejec. 10224): el bloqueo se guarda y el bot dice "no se pudo" |
| 2 | `Sincronizar turno con Calendar` | `Traer turno completo` con 0 filas → nada sigue, el que llama no recibe `sync_exitosa` |
| 36 | `Agendar turno` y `Agendar turno (dentista)` | `Duración del tratamiento` con un `tratamiento_id` que no existe → 0 filas → sin respuesta |
| 17 | `Ajustar stock` | La salida false de `If: ¿insumo resuelto?` no tiene nada conectado → sin respuesta |
| 16 | `Sincronizar pantalla de stock` | `Clear sheet` borra la planilla **antes** de consultar la base: si la consulta falla, la planilla queda vacía. Con 0 insumos, `Consultar stock de planilla` corta el flujo |

Patrón 1 sumado en esta tanda: 7 veces (contando el tema 1).

## Alcance

**Entra:** los 5 temas de arriba, con el arreglo estándar del patrón.

**No entra (y por qué):**
- **`Reagendar turno` y `Reagendar turno (dentista)` para el tema 36:** ahí el
  `tratamiento_id` sale del turno guardado, y `turnos.tratamiento_id` tiene
  clave foránea a `tratamientos` (tema 32 la lista). No puede no existir.
- **La otra mitad del tema 17** (movimiento y saldo en dos pasos, sin
  transacción; `confirmado`): es un cambio de escritura en la base, va con la
  tanda 4 (Stock).
- **Tema 8g** (`Bloquear horario` guarda un `google_event_id` vacío si falla
  Calendar): necesita decidir qué se le dice al dentista; queda para después.
- Ningún prompt cambia: los agentes ya leen `mensaje` / `resultado` /
  `sync_exitosa` de estas respuestas.

## Decisiones (con el porqué)

### 1. Arreglo estándar del patrón 1, no un rediseño
`alwaysOutputData` en el nodo que puede dar 0 filas + una rama explícita con
una respuesta clara. **Por qué:** es el arreglo probado las 6 veces
anteriores, y deja la misma forma de respuesta que cada agente ya entiende.

### 2. Tema 36: misma forma que "horario no disponible", con el `mensaje` dirigido al agente
`{ disponible: false, motivo: "tratamiento_no_encontrado", mensaje }`.
**Por qué:** el Cerebro y el Asesor ya saben leer `disponible: false` +
`mensaje`. Pero (revisión de Codex) la regla dura 4 del Cerebro manda, ante
`disponible: false`, ofrecer "reintentar en un rato", y eso no sirve para un
tratamiento que no existe. En vez de tocar dos prompts por un caso que casi
no pasa (el agente elige el tratamiento de la lista real), el `mensaje` le
dice al agente qué hacer: volver a mirar la lista y usar el id correcto, sin
pedirle al paciente que reintente más tarde. Si en las pruebas el agente no lo
sigue, se pasa a un cambio de prompt en la tanda 3.

### 3. Tema 2: devolver `sync_exitosa: false` con motivo
**Por qué:** los **6** que llaman (`Agendar`, `Reagendar` y `Cancelar`, cada
uno con su clon del dentista) leen `sync_exitosa` como booleano y ya tienen
la rama de falla. Ninguno distingue el `motivo`, y no hace falta: el que llama
acaba de escribir ese turno, así que "turno no encontrado" no pasa en la
práctica (Dueño, 24/09: "no estaría mal reforzarlo por las dudas"). Lo que
importa es que la pieza siempre devuelva algo.

### 4. Tema 16: consultar primero, borrar después (solo la pestaña Stock)
`Consultar stock de planilla` pasa adelante de `Clear sheet`; `Clear sheet`
corre una sola vez (`executeOnce`), y un Code nuevo recupera las filas de la
consulta para `Escribir filas`. Con 0 insumos escribe una fila "Sin insumos
activos" en vez de cortar. **Por qué:** si la consulta falla, el flujo se
corta **antes** de borrar y la pestaña **Stock** queda con los datos
anteriores. **Queda igual** (revisión de Codex): las pestañas mensuales
(`Vaciar pestaña del mes` → `Consultar movimientos del mes`) tienen el mismo
orden; si esa consulta falla, la pestaña del mes queda vacía hasta la próxima
sincronización. Es menos grave (es historial, no el stock que mira el
dentista) y la cadena es por mes; se anota en el tema 16 para la tanda 4. Los
5 que llaman a esta pieza tienen `On Error → Continue` y arman su respuesta
desde otros nodos: no cambia nada para ellos.

### 5. Tema 23 (y patrón 4) en `Agendar turno (dentista)`: blindar la cadena de aviso
La revisión de Codex encontró que, en `Agendar turno (dentista)`, los nodos
del aviso al paciente (`Traer datos de contacto`, `Buscar contacto en
Chatwoot (agendar dentista)`, `Buscar conversación vigente (agendar
dentista)`) no tienen `onError`. Si uno falla, la tool falla después de
haber guardado y sincronizado el turno: es justo "el bot dice que falló
cuando no falló" (patrón 4). Se suman a esta tanda con `onError:
continueRegularOutput`, igual que el resto de la cadena.

## Encargo para el constructor

Valores reales: ninguno nuevo (no hay IDs, teléfonos ni nombres en estos
cambios). **No tocar** nada que no esté listado. **Terminó cuando:**
`n8n_validate_workflow` sin errores nuevos en los 6 workflows y los cambios
están en el **borrador** (nadie publica).

### Workflow `Bloquear horario` (`pysarHA4RAN2DVit`) — tema 23

#### Cambio 1 — modificar `Call 'Detectar turnos afectados'` (`n8n-nodes-base.executeWorkflow`, v1.3)
Settings: `alwaysOutputData`: **true**. Nada más cambia (parámetros, `mode:
each` y conexiones iguales). `Responder resultado del bloqueo` ya arma la
respuesta desde `Calcular tramos sin cubrir`, no desde lo que devuelve la
llamada.

### Workflow `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`) — tema 2

#### Cambio 2 — modificar `Traer turno completo` (`n8n-nodes-base.postgres`, v2.6)
Settings: `alwaysOutputData`: **true**. SQL igual.

#### Cambio 3 — agregar `¿Turno encontrado?` (`n8n-nodes-base.if`, v2.3)
| Parámetro | Valor |
|---|---|
| conditions.options | `caseSensitive: true`, `typeValidation: "loose"`, `version: 3` |
| condición única | leftValue `={{ $json.id }}`, operador `number` → `exists` (`singleValue: true`) |
| combinator | `and` |
| `looseTypeValidation` (raíz de parámetros) | `true` (patrón 28) |
| options | `{}` |
Posición: entre `Traer turno completo` y `¿estado = 'cancelado'?` (correr los demás si hace falta, sin cambiar nada más).

#### Cambio 4 — agregar `Marcar turno no encontrado` (`n8n-nodes-base.set`, v3.4)
| Campo | Tipo | Valor |
|---|---|---|
| `sync_exitosa` | boolean | `false` |
| `motivo` | string | `turno_no_encontrado` |
`includeOtherFields`: false. options `{}`.

#### Conexiones
- **sacar**: de `Traer turno completo` salida 0 → `¿estado = 'cancelado'?` entrada 0
- de `Traer turno completo` salida 0 → `¿Turno encontrado?` entrada 0
- de `¿Turno encontrado?` salida 0 (true) → `¿estado = 'cancelado'?` entrada 0
- de `¿Turno encontrado?` salida 1 (false) → `Marcar turno no encontrado` entrada 0

### Workflows `Agendar turno` (`mzjO31ZGj9opz0d4`) y `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`) — tema 36

Los mismos 3 cambios en **los dos** workflows (los nombres de nodo coinciden).

#### Cambio 5 — modificar `Duración del tratamiento` (`n8n-nodes-base.postgres`, v2.6)
Settings: `alwaysOutputData`: **true**. SQL igual.

#### Cambio 6 — agregar `¿Tratamiento existe?` (`n8n-nodes-base.if`, v2.3)
| Parámetro | Valor |
|---|---|
| conditions.options | `caseSensitive: true`, `typeValidation: "loose"`, `version: 3` |
| condición única | leftValue `={{ $json.duracion_minutos }}`, operador `number` → `exists` (`singleValue: true`) |
| combinator | `and` |
| `looseTypeValidation` (raíz de parámetros) | `true` (patrón 28) |
| options | `{}` |

#### Cambio 7 — agregar `Responder tratamiento no encontrado` (`n8n-nodes-base.set`, v3.4)
| Campo | Tipo | Valor |
|---|---|---|
| `disponible` | boolean | `false` |
| `motivo` | string | `tratamiento_no_encontrado` |
| `mensaje` | string | `No existe un tratamiento con ese id. No se agendó nada. Volvé a mirar la lista de tratamientos de la clínica y usá el id correcto; no le digas que reintente más tarde.` |
`includeOtherFields`: false. options `{}`.

#### Conexiones (en cada uno de los dos)
- **sacar**: de `Duración del tratamiento` salida 0 → `Calcular hora_fin` entrada 0
- de `Duración del tratamiento` salida 0 → `¿Tratamiento existe?` entrada 0
- de `¿Tratamiento existe?` salida 0 (true) → `Calcular hora_fin` entrada 0
- de `¿Tratamiento existe?` salida 1 (false) → `Responder tratamiento no encontrado` entrada 0

Ojo: `Calcular hora_fin` lee `$json.duracion_minutos`; después del If el
`$json` es el mismo, no hay que tocarlo.

#### Cambio 12 — solo en `Agendar turno (dentista)`: `onError` en la cadena de aviso (patrón 4)
Settings: `onError`: **`continueRegularOutput`** en estos 3 nodos, sin cambiar
sus parámetros ni conexiones:
- `Traer datos de contacto` (`n8n-nodes-base.postgres`, v2.7)
- `Buscar contacto en Chatwoot (agendar dentista)` (`n8n-nodes-base.httpRequest`, v4.5)
- `Buscar conversación vigente (agendar dentista)` (`n8n-nodes-base.httpRequest`, v4.5)

(Los otros 3 de la cadena ya lo tienen.)

### Workflow `Ajustar stock` (`EDgQdsBlFBtw5kWW`) — tema 17

#### Cambio 8 — agregar `Respuesta no encontrado` (`n8n-nodes-base.set`, v3.5)
| Campo | Tipo | Valor |
|---|---|---|
| `resultado` | string | `no_encontrado` |
| `mensaje` | string | `={{ $json.mensaje }}` |
`includeOtherFields`: false. options `{}`. (El `mensaje` ya lo arma
`Evaluar coincidencias`: "Ese insumo no está cargado en tu consultorio.")

#### Conexiones
- de `If: ¿insumo resuelto?` salida 1 (false) → `Respuesta no encontrado` entrada 0

### Workflow `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`) — tema 16

#### Cambio 9 — modificar `Consultar stock de planilla` (`n8n-nodes-base.postgres`, v2.7)
Settings: `alwaysOutputData`: **true**. SQL igual. `queryReplacement` pasa a
`={{ [$('When Executed by Another Workflow').first().json.consultorio_id] }}`
(ya no viene detrás de `Clear sheet`, pero conviene no depender del `$json`).

#### Cambio 10 — modificar `Clear sheet` (`n8n-nodes-base.googleSheets`, v4.7)
Settings: `executeOnce`: **true**. Parámetros iguales.

#### Cambio 11 — agregar `Recuperar filas de stock` (`n8n-nodes-base.code`, v2, "Run Once for All Items")
```js
// Filas que trajo "Consultar stock de planilla" (antes de borrar la planilla).
// alwaysOutputData manda 1 ítem vacío ({}) si no hay insumos activos.
const filas = $('Consultar stock de planilla').all()
  .map(i => i.json)
  .filter(f => f.insumo);

if (filas.length === 0) {
  return [{ json: { insumo: 'Sin insumos activos', stock: '', dias_dura: null,
    fecha_agotamiento: '', estado: '', proveedor: '', ultimo_movimiento: '' } }];
}

return filas.map(f => ({ json: f }));
```

#### Conexiones
- **sacar**: de `When Executed by Another Workflow` salida 0 → `Clear sheet` entrada 0
- **sacar**: de `Clear sheet` salida 0 → `Consultar stock de planilla` entrada 0
- **sacar**: de `Consultar stock de planilla` salida 0 → `Escribir filas` entrada 0
- de `When Executed by Another Workflow` salida 0 → `Consultar stock de planilla` entrada 0
- de `Consultar stock de planilla` salida 0 → `Clear sheet` entrada 0
- de `Clear sheet` salida 0 → `Recuperar filas de stock` entrada 0
- de `Recuperar filas de stock` salida 0 → `Escribir filas` entrada 0

`Escribir filas` no cambia: sigue leyendo `$json.insumo`, `$json.stock`, etc.

## Verificación

Se prueban los borradores con `ZZ Probar sub-workflow` (`nnW5koHzNnL3h356`)
antes de publicar. Datos de prueba: dentista 36, cliente 35 (nunca el 13).
Limpieza al final de `pruebas/casos.md`, siempre.

| # | Pieza | Entrada | Respuesta esperada | Qué queda en la base / Calendar / planilla | Tipo |
|---|---|---|---|---|---|
| 1 | `Bloquear horario` | dentista 36, un día futuro sin turnos, todo el día | `{ bloqueo_nuevo: true, bloqueo_parcial: false, tramos_bloqueados }` con **1** tramo `{ fecha: ese día, hora_inicio: "00:00:00", hora_fin: "23:59:59" }` | 1 fila en `bloqueos_agenda` con `google_event_id`. Limpieza: borrar fila + evento | nuevo (tema 23) |
| 2 | `Bloquear horario` | lo mismo otra vez | `ya_bloqueado: true` | Nada nuevo | no romper |
| 2b | `Bloquear horario` | con el bloqueo del 1 puesto: el mismo día + el siguiente, todo el día | `bloqueo_parcial: true`, 1 tramo (solo el día siguiente) | 1 fila nueva (el día siguiente) con evento. Limpieza de las dos | no romper (rango con varios días) |
| 3 | `Sincronizar turno con Calendar` | `turno_id` 999999 | `{ sync_exitosa: false, motivo: "turno_no_encontrado" }` | Nada | nuevo (tema 2) |
| 4 | `Agendar turno` | cliente 35, dentista 36, `tratamiento_id` 999999, fecha/hora libres | `{ disponible: false, motivo: "tratamiento_no_encontrado", mensaje }` | Nada en `turnos` | nuevo (tema 36) |
| 5 | `Agendar turno (dentista)` | igual que el 4 | igual que el 4 | Nada en `turnos` ni aviso al paciente | nuevo (tema 36) |
| 6 | `Agendar turno` | igual, con un tratamiento real | Éxito, como siempre | Fila en `turnos` + evento (sigue por `Sincronizar` publicado). Limpieza | no romper |
| 7 | `Ajustar stock` | dentista 36 (con consultorio 1, preparación bloque C), `insumo_id` 999999, delta −1 | `{ resultado: "no_encontrado", mensaje: "Ese insumo no está cargado…" }` | Ningún movimiento | nuevo (tema 17) |
| 8 | `Ajustar stock` | insumo real, delta +1 y después −1 | `resultado: ok` con el stock | 2 movimientos, saldo igual al de antes; planilla actualizada (por `Sincronizar` publicado) | no romper |
| 9 | `Sincronizar pantalla de stock` | `consultorio_id` 1 | Planilla con todos los insumos, ordenada como antes; pestaña del mes al día | Planilla | no romper (tema 16) |
| 10 | `Sincronizar pantalla de stock` | `consultorio_id` 999 (sin insumos) | Planilla con una fila "Sin insumos activos"; no corta | Volver a correr el 9 al terminar | nuevo (tema 16) |

**Por la bandeja, después de publicar (con el OK de la tanda):**
- B6 y D1 (bloqueo sin y con turno afectado; D1 confirma que la cascada de
  renegociación sigue).
- A3-A4, A7, A8 (agendar, reagendar y cancelar del paciente: los 3 pasan por
  `Sincronizar`).
- B2 + reagendar y cancelar del dentista del bloque B (agendado del dentista
  con evento y aviso legible al paciente; los otros dos clones que llaman a
  `Sincronizar`).
- C3 (ajuste directo → `Ajustar stock` + planilla) y C8 (recuento → también
  llama a `Sincronizar pantalla de stock`).
Son los "no romper" de `pruebas/casos.md` de los agentes tocados, y la prueba
de integración: los casos 1-10 prueban cada pieza en borrador, estos prueban
lo publicado de punta a punta.

**Sin caso, a propósito:**
- Que el agente maneje bien `tratamiento_no_encontrado` o un `no_encontrado`
  de stock **dentro de una conversación**: no se puede forzar por la bandeja
  (el agente elige ids reales). Lo cubre el `mensaje` (decisión 2) y, para
  Stock, el pipeline 2 paso 5 del prompt, que ya maneja `no_encontrado`
  (verificado por Codex).
- Que una consulta que falla deje intacta la pestaña Stock: forzar un error
  de Postgres pide cambiar el workflow. Se verifica leyendo el orden de los
  nodos en Validar.

## Resultados de las pruebas en borrador (06/10, desde 22:20:18 UTC)

Todas por `ZZ Probar sub-workflow` sobre los borradores. Fecha de bloqueo:
20 y 21/10; turno del caso 6: 13/10 10:00, tratamiento 1.

| # | Resultado | Ejecución (ZZ → sub) | Nota |
|---|---|---|---|
| 1 | ✅ | 11757 → 11758 | 1 tramo 00:00-23:59:59, bloqueo 57 con evento |
| 2 | ✅ | 11768 → 11769 | `ya_bloqueado: true` |
| 2b | ✅ | 11776 → 11777 | 1 tramo (solo el 21), bloqueo 58 con evento. `bloqueo_parcial: false` es correcto: solo es `true` si un tramo corta un día ya bloqueado en parte (lo esperado en la tabla estaba mal) |
| 3 | ✅ | 11760 → 11761 | `{ sync_exitosa: false, motivo: "turno_no_encontrado" }` |
| 4 | ✅ | 11762 → 11763 | `tratamiento_no_encontrado` con el mensaje al agente |
| 5 | ✅ | 11764 → 11765 | Igual que el 4, sin aviso al paciente |
| 6 | ✅ | 11770 → 11771 | "Turno agendado con éxito.", turno 148 con evento |
| 6b | ✅ | 11788 → 11789 | Extra: turno 148 cancelado por `db.py` → borrador de `Sincronizar` → `sync_exitosa: true` (camino de borrado intacto) |
| 7 | ✅ | 11766 → 11767 | `{ resultado: "no_encontrado", mensaje }` |
| 8 | ✅ | 11772 → 11773, 11779 → 11780 | Guantes 324 → 325 → 324; la planilla se actualizó (sub 11781): **tema 27 confirmado** |
| 9 | ✅ | 11782 → 11783 | `Clear sheet` corrió 1 sola vez; filas recuperadas y escritas; pestaña del mes al día |
| 10 | ✅ | 11784 → 11785 | Sin insumos: no se corta, llega hasta la pestaña del mes. Restaurado con el 9 (11786) |

**Publicado con OK de Dueño (06/10, ~22:31 UTC)**, los 6 juntos: activeVersionId
`018529e4…` (Bloquear), `34736c88…` (Sincronizar Calendar), `8ab19472…`
(Agendar), `1238d9a0…` (Agendar dentista), `e05f410f…` (Ajustar stock),
`65469fb5…` (Sincronizar pantalla).

### Por la bandeja (desde 22:31:35 UTC, `<M>` = mié 14/10)

| Caso | Resultado | Nota |
|---|---|---|
| A3-A4 | ✅ | Turno 149 con Dentista A (id 9), 14/10 10:00, con evento. Conv. 68 |
| A7 | ✅ | 149 → 21/10 10:00, con evento. Pidió confirmación dos veces (Cerebro; no es de esta tanda) |
| A8 | ✅ | 149 `cancelado` (borrado del evento: lo confirma el monitor) |
| B2 | ✅ | Turno 150, aviso a Juan "el miércoles 14 de octubre a las 11:00". Conv. 69 |
| Reagendar dentista | ⚠️ → ✅ | 1er "sí": el Asesor llamó a `Reagendar turno (dentista)` con `turno_id` **282** (no existe; la agenda le había dado 150, ejec. 11841) → ejec. 11847 por `Edit Fields` (`turno_no_encontrado`) → "No se pudo reprogramar". **No es de esta tanda** (ese flujo no se tocó): el modelo inventó el id → **tema 37 nuevo**. 2º intento ✅: 150 → 15/10 11:00 |
| Cancelar dentista | ✅ | 150 `cancelado` |
| B6 | ✅ | **Tema 23 arreglado de punta a punta:** bloqueo 59 (22/10) con evento y "Quedó bloqueado…" (antes: "No se pudo registrar el bloqueo"). Conv. 70 |
| D1 | ✅ | Turno 151 (14/10 11:00) → bloqueo 60 + renegociación 32 `pendiente`, conv. 68. Mensajes desordenados y doble confirmación: tema 28, ya anotado |
| C3 | ✅ | "hoy usé 2 anestesias" → 77, planilla al día. Conv. 71 |
| C8 | ✅ | "me quedan 324 pares de guantes" → recuento. Conv. 72 |

Limpieza ✅ (renegociación 32 enseguida de D1; +2 anestesias por el bot → 79;
movimientos, turnos 149-151, bloqueos 59-60, consultorio del 36 a null).
Evento del turno 151 y de los bloqueos: calendario de pruebas (descartable).

Limpieza de las pruebas en borrador ✅ (movimientos, turno 148, bloqueos 57-58, consultorio del 36 a
null). Stock final igual al de partida (guantes 324, anestesia 79). Los
eventos de los bloqueos quedan en el calendario de pruebas (descartable).

## Mensaje real de Dueño por WhatsApp ✅ (06/10, 23:44-23:47 UTC)

Como paciente (ficha 13): agendó una limpieza con Dentista A el jue 15/10 10:00
(turno 152) y la canceló. Respuestas como se esperaban, sin errores.
`Sincronizar turno con Calendar` 11949 (pasa por `¿Turno encontrado?` →
crea el evento, `sync_exitosa: true`) y 11958 (→ borra el evento,
`sync_exitosa: true`). Ninguna ejecución en error.

## Parte de monitoreo — pruebas desde 2026-10-06 22:20:18 UTC

Codex (`gpt-6.1-sol`, `medium`), 85.333 tokens.
- ✅ Borrador 1-10, 2b, 6b y restaurar — ZZ 11757-11788 (sub 11758-11789)
- ✅ A3-A4 (11798), A7 (11811), A8 (11820: `sync_exitosa: true`, evento borrado del calendario real, sin Telegram "borralo a mano")
- ✅ B2 (11831), reagendar dentista 2º intento (11851), cancelar dentista (11863), B6 (11876), D1 (11908)
- ✅ C3 (11916), C8 (11925), limpieza +2 anestesias (11933)
- ❌ reagendar dentista 1er intento — ejec. 11847, `Edit Fields`: `turno_id: 282` en vez de 150 (tema 37, del modelo; fuera de la tanda)
- Errores sueltos: ninguno.

## Aprender (etapa 7, 06/10)

- **El Asesor inventó un `turno_id`** (solo se ve ejecutando) → tema 37 de
  `hallazgos-documentacion.md` (va con la tanda 3) y caso **B11** en
  `pruebas/casos.md`.
- **B6 pasa a ✅ esperado** (tema 23 arreglado): se saca la marca de falla.
- **Lo esperado del caso 2b estaba mal escrito** (`bloqueo_parcial` solo es
  `true` si un tramo corta un día ya bloqueado en parte). Error del plan, no
  del flujo: no es patrón ni caso.
- **Medición:** Codex revisó el plan (1 vuelta), construyó 12 cambios en 6
  workflows en 2 min (92.933 tokens), revisor Sonnet "Coincide" en la vuelta 1
  (63.986 tokens), monitoreo 85.333. 0 rondas de corrección.

## Próximos pasos

1. Codex revisa este plan (solo lectura). Se incorpora lo que encuentre.
2. OK de Dueño → Construir (Codex), con updatedAt re-listado y respaldo de
   los 6 workflows.
3. Validar (revisor Sonnet), Probar (casos 1-10 en borrador), OK de Dueño
   para publicar los 6 juntos, casos por la bandeja, Monitorear (Codex),
   Cerrar.
