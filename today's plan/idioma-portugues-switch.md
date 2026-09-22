# Switch de idioma ES ⇄ PT-BR (escalón 1: que el agente conteste en portugués)

## Contexto

Dueño quiere empezar a vender el sistema en Brasil. Para eso el bot tiene que
contestar en portugués. Pero la misma instancia sigue atendiendo a la clínica
de {{CIUDAD}} todos los días, así que **el cambio tiene que ser reversible en
minutos**: probar en portugués, volver a español, y recién cuando exista la
instancia brasileña dejar cada una fija en su idioma.

Alcance de este escalón: **solo el idioma en que habla el agente**. Interfaces,
datos reales de una clínica brasileña, número de WhatsApp propio e
infraestructura nueva quedan fuera — son otro escalón.

### Qué ya existía y en qué estado está

Existe `Mapa de proyecto/planes/cambiar-idioma-a-portugues.md` (2026-08-24,
~400 líneas). Es una **investigación de alcance** para clonar el sistema entero
a Brasil. Sigue siendo válido y no hay que rehacerlo en cuatro puntos:

- El análisis **Evolution API vs. API oficial / BSP** (ventana de 24hs,
  plantillas HSM, y los dos únicos flujos donde el bot escribe primero).
- Las **5 preguntas abiertas para el socio** (ciudad, número, quién aporta
  frases reales, datos de la clínica, proveedor de WhatsApp).
- La advertencia de que **el afinado de grounding hay que volver a correrlo**
  en portugués, no se hereda del español.
- El punto de que el **tono regional necesita un hablante nativo**, no se
  genera solo.

Pero su supuesto central ya no aplica, y tiene datos vencidos. Correcciones:

| # | Dice el doc | Realidad hoy |
|---|---|---|
| 1 | Clon completo en instancia nueva | Dueño quiere **switch reversible sobre la instancia única**. DEV/PROD sigue diferido (`estrategia-entornos-dev-prod.md`) |
| 2 | 3 prompts, ~1.530 líneas | Son **4** (apareció `prompt de agentes/stock/`). Y las 1.530 incluyen changelog, que nunca se pega en n8n. Cuerpo real: cerebro 605, asesor 500, renegociación ~157, stock 181 |
| 3 | 9 workflows | Hoy hay **~26 activos** |
| 4 | Modelo `gpt-4.1-mini` | Hoy es **`gpt-5.6-terra`** |
| 5 | `HORARIO_ATENCION` hardcodeado | Parcialmente resuelto: ya hay `dias_atencion` / `hora_atencion_inicio` / `hora_atencion_fin` por dentista en `clientes` |
| 6 | — | **El Cerebro tiene DOS nodos AI Agent** (`AI Agent` y `AI Agent(reintento)`) con el prompt duplicado. Todo cambio va dos veces |
| 7 | — | **`Verificar grounding`** (Code, Cerebro) detecta alucinaciones con regex en español (`/(qued[oó]\|ya est[aá]) (agendad\|reservad\|confirmad)/`, `['disponible','no hay','ocupad',…]`). Hoy está **desconectado** del agente principal, pero si se reconecta en portugués deja de detectar nada, en silencio |
| 8 | — | **`Armar mensaje de fallback`** (Code, Cerebro) tiene 3 mensajes fijos al paciente en español |
| 9 | — | **El Asesor no calcula su `contextoTemporal`**: lo recibe del Cerebro por el trigger. El Cerebro y Renegociación sí lo calculan, cada uno en su Code node |
| 10 | — | `prompt-renegociacion-turno.md` **no tiene el cuerpo del prompt**, solo changelog. El texto real solo existe en n8n |
| 11 | — | **`Sanitizar formato`** (Code, en Cerebro **y** Renegociación) aplica ortografía española al texto final que ve el paciente: relaja tildes (`{'qué':'que','cómo':'como','acá':'aca'}`) y borra `¿` / `¡`. En portugués ese mapa **corrompe** palabras (`quê`, `você`) — no alcanza con traducirlo, hay que condicionarlo |
| 12 | — | `flows/` está **vacía**. Los exports viven en `flujos afectados/checkpoint-2026-09-06/` y `Archivo/*/`. Varios workflows activos no tienen export ni notas, así que la auditoría por archivos es un piso, no un techo |

## Decisiones (con el porqué)

**1. Capa de idioma, no traducción completa.** La lógica (Regla dura,
Seguridad, pipelines, Límites) queda en español; se traduce solo lo que el
modelo **copia**: tono, ejemplos de frases, tabla de fechas y nombres de
tratamientos. *Por qué*: los modelos siguen instrucciones en un idioma y
responden en otro sin problema, pero imitan literalmente los ejemplos. Así el
switch es una constante y no duplicás el mantenimiento de los pipelines que
costaron un mes de afinado.

**2. La perilla es una constante en el Code node de cada agente.** Cero
infraestructura nueva y se ve en el canvas. *Por qué no Supabase todavía*:
agrega una consulta en el camino crítico y cableado por todos los flujos para
algo que hoy tiene un solo valor. Cuando haya clínicas reales con idiomas
distintos, esta misma estructura se alimenta de una columna `consultorios.idioma`
sin rehacer nada.

**3. Los nombres de tratamientos se traducen en la base.** *Por qué importa el
detalle*: la tabla `tratamientos` es **compartida con Argentina**, así que este
es el único cambio que sale de n8n. Va con su SQL de rollback y es lo primero
que se revierte.

**4. Entran los tres agentes** (Cerebro, Renegociación, Asesor dentista).
*Nota*: existe un cuarto prompt, `stock/prompt-stock.md`, cuyo workflow `Stock`
ya está activo en n8n. Queda fuera de este escalón; se anota como deuda.

**5. Español = bit a bit igual a hoy.** En modo `es-AR` las variables devuelven
exactamente el texto actual. *Por qué*: la instancia atiende pacientes reales
todos los días; el modo español no puede tener ni un carácter distinto.

## Diseño

Cada agente recibe un Code node que define **una sola constante** y expone los
bloques de texto que el prompt consume como variables `{{ }}`:

```js
const IDIOMA = 'es-AR';   // ← ÚNICA PERILLA: 'es-AR' | 'pt-BR'

const I18N = {
  'es-AR': {
    locale: 'es-AR', tz: 'America/Argentina/Buenos_Aires', ciudad: '{{CIUDAD}}, Argentina',
    salida: '',                    // vacío: el prompt ya está en español
    tono: `…texto actual, sin tocar…`,
    fechas: `…tabla actual, sin tocar…`,
    ejemplos: `…texto actual, sin tocar…`,
    tratamientos: `…tabla actual, sin tocar…`,
  },
  'pt-BR': {
    locale: 'pt-BR', tz: 'America/Sao_Paulo', ciudad: '…',
    salida: 'Responda SEMPRE em português do Brasil…',
    tono: `…`, fechas: `…`, ejemplos: `…`, tratamientos: `…`,
  },
};
const L = I18N[IDIOMA];
```

`America/Sao_Paulo` es UTC-3, igual que Argentina y sin horario de verano desde
2019 — durante la prueba **no se corre ningún horario**. Eso es lo que hace
seguro probar sobre la instancia viva.

En el `systemMessage` (ya es expresión, arranca con `=`), las secciones
dependientes de idioma se reemplazan por la variable correspondiente. El resto
del prompt no se toca.

### Dónde va cada cosa

| Workflow | ID | Nodo | Qué se hace |
|---|---|---|---|
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Preparar entrada` (Code) | Constante + bloques. Ya genera `contextoTemporal` con `'es-AR'` y el literal `(hora {{CIUDAD}}, Argentina)` |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `AI Agent` **y** `AI Agent(reintento)` | Variabilizar Tono, Ejemplos de estilo, Resolución de fechas, Tablas de referencia. **Los dos nodos** |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Armar mensaje de fallback` (Code) | 3 mensajes fijos al paciente → por idioma |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Preparar reintento` (Code) | Etiquetas `Paciente:` / `Vos:` y la corrección interna |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Edit Fields` (Set) | `notaRenegociacionPendiente` / `notaRenegociacionVencida`: notas internas que entran al prompt |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | `Contexto temporal` (Code) + `AI Agent` | Su propia constante (también se dispara desde `Detectar turnos afectados`, sin Cerebro) |
| Asesor dentista | `ATCmt3cnHKezcwZw` | Code nuevo + `AI Agent` | **Hereda `contextoTemporal` del Cerebro** vía trigger. Su tono es *formal*, distinto al del Cerebro: bloques propios, no copiados |
| Cerebro **y** Renegociación | — | `Sanitizar formato` (Code) | Relaja tildes y borra `¿`/`¡` sobre el texto final. El mapa español **rompe** palabras portuguesas: condicionar por idioma, no traducir |
| Recepción anterior | `v0AU0ExcDt4flZK9` | nodo de transcripción | Fijar `language: 'pt'` en Whisper (hoy sin idioma, autodetección) |
| Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | `Call 'Renegociación de turno'` | El `content` semilla `"[SISTEMA] Se bloqueó tu turno del…"` que dispara el mensaje proactivo |
| Agendar / Cancelar / Reagendar turno (+ mirrors dentista) | varios | nodos `Set` de respuesta | Mensajes de tool que el LLM parafrasea muy de cerca: `"Ese horario ya no está disponible"`, `"Ese turno ya no está disponible para cancelar/reagendar"` |

Las tres constantes tienen que coincidir. Es el punto frágil del diseño: va
una Sticky Note al lado de cada una con los otros dos nodos listados.

### Base de datos

```sql
-- IDA
UPDATE tratamientos SET nombre = CASE id
  WHEN 1 THEN 'Limpezas'                  WHEN 2 THEN 'Restaurações'
  WHEN 3 THEN 'Clareamentos'              WHEN 4 THEN 'Extrações'
  WHEN 5 THEN 'Extrações de siso'         WHEN 6 THEN 'Coroas e incrustações'
  WHEN 7 THEN 'Próteses'                  WHEN 8 THEN 'Tratamentos de canal'
  WHEN 9 THEN 'Placas de bruxismo' END
WHERE id BETWEEN 1 AND 9;

-- VUELTA
UPDATE tratamientos SET nombre = CASE id
  WHEN 1 THEN 'Limpiezas'                 WHEN 2 THEN 'Restauraciones (arreglos)'
  WHEN 3 THEN 'Blanqueamientos'           WHEN 4 THEN 'Extracciones'
  WHEN 5 THEN 'Extracciones muela de juicio' WHEN 6 THEN 'Coronas e incrustaciones'
  WHEN 7 THEN 'Prótesis'                  WHEN 8 THEN 'Tratamientos de conducto'
  WHEN 9 THEN 'Placas bruxismo' END
WHERE id BETWEEN 1 AND 9;
```

`id` y `duracion_minutos` no se tocan — los prompts referencian el ID, no el
nombre.

## Escalones

Se encadenan: cada uno deja el sistema en un estado probable y el siguiente
depende del anterior.

**1 — Recuperar el prompt de Renegociación.** Traer el `systemMessage` real
desde n8n y volcarlo a `prompt-renegociacion-turno.md`, que hoy solo tiene
changelog. Sin esto no se puede variabilizar ese agente. *(Ya lo leí en esta
sesión; es copiar y pegar con su encabezado de metadata.)*

**2 — Auditoría de textos que quedan en español. ✅ CERRADA (2026-09-20).**
Hecha sobre los archivos del repo (filas 11-12 de la tabla de correcciones y
la tabla "Dónde va cada cosa") **más los 6 workflows sin export, leídos vía
MCP contra n8n en vivo**:

| Workflow | Resultado |
|---|---|
| `Consultar agenda propia` `OiYh8KSPIoyxcnIX` | `Intl.DateTimeFormat('es-AR', {weekday:'long'})` → `dia_semana` **confirmado aplicado** (la doc lo afirmaba sin confirmar). Mensaje propio: `'El dentista no tiene turnos confirmados a futuro.'` |
| `Consultar bloqueos propios` `939oGHOgnuYil45K` | Mensaje propio: `'El dentista no tiene bloqueos activos a futuro.'` |
| `Bloquear horario` `pysarHA4RAN2DVit` | `summary: "Bloqueado - <motivo>"` en Google Calendar (lo ve el dentista). **Offset `-03:00` hardcodeado** |
| `Sincronizar turno con Calendar` `EiYAShjmkhLNSSpj` | **Offset `-03:00` hardcodeado en 4 lugares** (`Crear turno`, `Actualizar evento`). El `summary` sale de la base (nombre + tratamiento), así que sigue al idioma de los datos |
| `Buscar paciente por nombre` `Tg36zktXWXiLjkjT` | Limpio |
| `Guardar nombre completo` `2aHYnB21hGXWIoKQ` | Limpio |

**Sobre el `-03:00`**: São Paulo es UTC-3, igual que Argentina, así que **no
afecta esta prueba ni el escalón**. Queda como deuda para el día que la clínica
esté en Manaus (UTC-4) o Acre (UTC-5) — ahí los turnos se crearían corridos en
el calendario. Se anota en `futuras mejoras/`, no se toca ahora.

**3 — Escribir los bloques PT-BR.** Tono, ejemplos, tabla de fechas y tabla de
tratamientos para cada agente. La tabla de fechas **no se traduce palabra por
palabra**: "el jueves que viene", "este finde", "pasado mañana" se rehacen con
los modismos brasileños reales. El tono del Asesor es formal y el del Cerebro
informal — son dos registros distintos, no uno.

**4 — Aplicar en n8n, en `es-AR`.** Dueño carga los Code nodes y variabiliza
los prompts con la constante todavía en español. **El bot no debe cambiar en
nada.** Es la red de seguridad: valida el cableado sin arriesgar el idioma.

**5 — Girar la perilla.** Las 3 constantes a `pt-BR`, `language: 'pt'` en
Whisper, y el UPDATE de tratamientos. Probar por WhatsApp real.

**6 — Documentar y volver a `es-AR`.** Notas de nodo, `index`, `node-list`, y
el procedimiento de switch escrito para que se ejecute sin releer este plan.

## Verificación

En el escalón 4 (todavía en español), por WhatsApp real:

- Agendar, cancelar y reagendar un turno de punta a punta.
- Una fecha ambigua ("el jueves que viene", "el 26") y una contradictoria
  ("el jueves 26" cuando el 26 no es jueves) — tiene que repreguntar.
- Cierre de conversación: `NO_RESPONDER` sigue filtrando.
- Un mensaje como dentista, para que el Asesor reciba bien el contexto heredado.

En el escalón 5 (portugués), la misma batería más:

- Que **no se cuele español** en ninguna respuesta, sobre todo en las frases
  que salen de los ejemplos del prompt.
- Un audio en portugués, para Whisper.
- Que los nombres de tratamientos salgan en portugués.
- Renegociación: que el mensaje que **inicia** el bot salga en portugués.
- Revisar ejecuciones con `n8n_executions` buscando errores nuevos.

## Rollback

En orden inverso y sin dependencias entre sí: UPDATE de vuelta en
`tratamientos` → las 3 constantes a `'es-AR'` → `language` de Whisper. Cada
paso es independiente, así que se puede revertir solo el que moleste.

## Restricciones

- **Claude no escribe en n8n.** El MCP es de solo lectura a propósito: modo
  profesor, Dueño aplica cada nodo en la UI.
- **No editar `flows/*.json`** — es referencia, no fuente de verdad.
- **Hay una sola instancia**, la misma que atiende WhatsApp real. Por eso el
  escalón 4 existe.
- Queda pendiente de la sesión anterior actualizar 2 notas de nodo de
  Renegociación (`13-ai-agent-renegociacion.md`, `12-openai-chat-model-renegociacion.md`).
  Este plan toca ese mismo agente: conviene cerrarlas en el escalón 1.
- Al aprobar, esto se copia a `today's plan/idioma-portugues-switch.md` con su
  hermano `-proceso.md`, según el flujo de trabajo de AGENTS.md.
