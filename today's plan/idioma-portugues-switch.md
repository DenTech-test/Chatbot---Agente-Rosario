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
| 5 | `HORARIO_ATENCION` hardcodeado | Resuelto (18/10): el horario sale de la tabla `horarios_atencion`, por dentista y por franja; el texto lo arma una vista |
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
**→ Reemplazado por la decisión 6 (2026-09-23): Stock entra, solo la
conversación.**

**5. Español = bit a bit igual a hoy.** En modo `es-AR` las variables devuelven
exactamente el texto actual. *Por qué*: la instancia atiende pacientes reales
todos los días; el modo español no puede tener ni un carácter distinto.

### Decisiones nuevas (2026-09-23, sesión de planificación con stock ya terminado)

Contexto de esta tanda: stock se terminó el 23/09. Hay 8 workflows nuevos y el
Asesor ahora deriva al agente Stock (v23). Además, **todo sigue en testing**:
no hay pacientes reales. La decisión 5 se mantiene igual, porque es lo que
garantiza que la vuelta a español funcione.

**6. Stock entra, pero solo la conversación.** (Dueño) El agente Stock
(`p3z8kXAtFMURi26C`) recibe su bloque en portugués (tono y ejemplos) y se
traducen los 10 nombres de `insumos` en Supabase, con SQL de vuelta (ver "Base
de datos"). Los mensajes automáticos (`Enviar cierre de día`, `Enviar
recuento`, pregunta por turno terminado, `Generar listas de compra`) y la
planilla de Google quedan en español y **apagados** durante la prueba. Hoy ya
están inactivos, así que no se toca nada. *Por qué*: stock es lo que se acaba
de mostrar a los dentistas y conviene que el socio pueda mostrarlo. Sumar los
crons y la planilla agregaría unos 5 workflows más para cambiar y revertir.

**7. La clínica sigue siendo {{NOMBRE_CLINICA}}, {{CIUDAD}}, pero habla portugués.** (Dueño)
Por eso **no cambian ni la zona horaria ni la ciudad**: solo cambian el idioma
de los textos y el formato de fechas (`Intl` con `'pt-BR'` → "quinta-feira").
*Por qué simplifica*: `ciudad`/`tz` salen del diseño y no hay ninguna chance
de que se corran horarios. En los bloques pt-BR el nombre queda
"Consultórios Odontológicos {{NOMBRE_CLINICA}}".

**8. Una perilla por punto de entrada, no una por agente.** El diseño de
abajo tenía 3 constantes que tenían que coincidir (el punto frágil), y con
Stock serían 4. Ahora:
- `IDIOMA` vive en el **Cerebro** (`Preparar entrada`) y baja como input `idioma` al **Asesor** y, desde ahí, a **Stock**. Hay que agregar ese input al trigger de los dos.
- **Renegociación** tiene su propia constante, porque también la dispara `Detectar turnos afectados` sin pasar por el Cerebro.

Quedan **2 perillas**, cada una con una Sticky Note que nombra a la otra.
*Por qué*: el Asesor y Stock nunca se ejecutan sin el Cerebro, así que no
tiene sentido que decidan su idioma por separado. Cada agente sigue teniendo
**sus propios bloques de texto** en su Code node, indexados por el `idioma`
que recibe (el tono formal del Asesor y de Stock no es el informal del
Cerebro).

**9. No se tocan los mensajes que devuelven las herramientas.** El bloque
`salida` en pt-BR agrega: *"Os resultados das ferramentas chegam em espanhol:
traduza-os, nunca os copie."* *Por qué*: la tabla de abajo proponía editar los
`Set` de respuesta de Agendar/Cancelar/Reagendar (+ dentista). Con stock se
sumarían los `mensaje` de `Ajustar stock`, `Consultar agenda propia`, etc.:
unos 10 workflows más para cambiar y revertir. Primero se prueba con la
instrucción. **Solo si** en las pruebas se cuela español en un caso concreto,
se toca ese workflow puntual. Lo mismo vale para `unidad_consumo` de
`insumos` (`par`, `unidad`, `ml`, `uso`, `envase`): no se traduce en la base
porque la lógica del recuento la usa, y el modelo la traduce al contestar.

**10. Pruebas con dos personas y los dos roles.** (Dueño) Dueño revisa que
todo **funcione** (ejecuciones, errores, que las acciones se hagan de verdad).
El socio, que vive en Brasil, revisa que el **portugués** suene natural. Los
dos prueban como paciente y como dentista.
- El rol está atado a `clientes.numero`. Para que un número sea dentista, se le **presta el puesto** de un dentista de prueba: Dentista A (`id = 9`, consultorio 1, con stock y Google Calendar). Primero se guarda su `numero` original, después `UPDATE clientes SET numero = '<número del socio>' WHERE id = 9`. Para volver a paciente, se restaura el número original. Esto lo corre Claude con OK de Dueño.
- En cada cambio de rol se **borra la memoria de chat de ese número** (`n8n_chat_histories` y `mensajes_historial`), para que un agente no herede la charla del otro. La query exacta se escribe en el escalón 5, después de verificar el formato de `session_id` contra la base.
- Las correcciones del socio solo tocan los bloques `pt-BR`. El español no se mueve (decisión 5).

## Diseño

> **Actualizado por las decisiones 7 y 8 (2026-09-23):** `tz` y `ciudad` ya no
> cambian entre idiomas: quedan los valores de hoy en los dos. La constante
> `IDIOMA` solo existe en `Preparar entrada` (Cerebro) y `Contexto temporal`
> (Renegociación). El Asesor y Stock tienen el mismo objeto `I18N` con sus
> propios bloques, pero toman el idioma del input `idioma` del trigger.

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
| Agendar / Cancelar / Reagendar turno (+ mirrors dentista) | varios | nodos `Set` de respuesta | **Solo si hace falta (decisión 9).** Mensajes de tool que el LLM parafrasea muy de cerca: `"Ese horario ya no está disponible"`, `"Ese turno ya no está disponible para cancelar/reagendar"` |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `Call 'Asesor dentista'` | **Nuevo (decisión 8):** pasar `idioma` = el de `Preparar entrada` |
| Asesor dentista | `ATCmt3cnHKezcwZw` | trigger + Code nuevo + `AI Agent` + `Call 'Stock'` | **Nuevo (decisión 8):** input `idioma` en el trigger; el Code toma los bloques de `I18N[idioma]`; pasar `idioma` a Stock |
| Stock | `p3z8kXAtFMURi26C` | trigger + Code nuevo + `AI Agent` | **Nuevo (decisión 6):** input `idioma`, Code con bloques propios (tono formal, ejemplos de las reglas 11 y pipelines 4 y 8), variabilizar el prompt v8 |

~~Las tres constantes tienen que coincidir.~~ **Desde la decisión 8 son dos
perillas** (Cerebro y Renegociación). Cada una lleva una Sticky Note que
nombra a la otra.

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

**Insumos (decisión 6, 2026-09-23).** Los 10 son del consultorio 1. La vuelta
se armó leyendo los nombres reales de la base el 23/09. `unidad_consumo` no se
toca (decisión 9). Los dos `[PRUEBA]` conservan el prefijo, por si algo filtra
por él.

```sql
-- IDA
UPDATE insumos SET nombre = CASE id
  WHEN 1 THEN 'Luvas de nitrilo'          WHEN 2 THEN 'Máscaras'
  WHEN 3 THEN 'Campos descartáveis'       WHEN 4 THEN 'Sugadores'
  WHEN 5 THEN 'Anestesia (tubete)'        WHEN 6 THEN 'Agulhas odontológicas'
  WHEN 7 THEN 'Gel clareador'             WHEN 8 THEN 'Hipoclorito de sódio'
  WHEN 9 THEN '[PRUEBA] Adesivo (usos)'   WHEN 10 THEN '[PRUEBA] Silano (tem/falta)' END
WHERE id BETWEEN 1 AND 10;

-- VUELTA
UPDATE insumos SET nombre = CASE id
  WHEN 1 THEN 'Guantes de nitrilo'        WHEN 2 THEN 'Barbijos'
  WHEN 3 THEN 'Campos descartables'       WHEN 4 THEN 'Eyectores'
  WHEN 5 THEN 'Anestesia (carpule)'       WHEN 6 THEN 'Agujas dentales'
  WHEN 7 THEN 'Gel de blanqueamiento'     WHEN 8 THEN 'Hipoclorito de sodio'
  WHEN 9 THEN '[PRUEBA] Adhesivo (usos)'  WHEN 10 THEN '[PRUEBA] Silano (hay/falta)' END
WHERE id BETWEEN 1 AND 10;
```

Si antes del escalón 5 se agrega algún insumo nuevo por WhatsApp (paso 47 de
stock), hay que releer la tabla y sumarlo a las dos SQL.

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

**2b — Refrescar la auditoría. ⬜ ARRANCAR ACÁ (agregado 2026-09-23).**
Claude, con el MCP de n8n en solo lectura, unos 15 minutos:
- Releer el `AI Agent`, el trigger y el `Call 'Stock'` del **Asesor** (`ATCmt3cnHKezcwZw`, cambió el 23/09, prompt v23).
- Releer el `AI Agent` y el trigger de **Stock** (`p3z8kXAtFMURi26C`).
- Confirmar que `prompt-cerebro.md` coincide con el `systemMessage` real (pendiente desde el 20/09, ver "Decisiones abiertas" del handoff archivado).

El Cerebro no se tocó desde el 10/09 y Renegociación desde el 17/09, así que
su auditoría del escalón 2 sigue valiendo.

**3 — Escribir los bloques PT-BR.** Tono, ejemplos, tabla de fechas y tabla de
tratamientos para cada agente. **Son 4 agentes** (decisión 6): Cerebro,
Renegociación, Asesor y Stock. El `salida` pt-BR lleva la instrucción de la
decisión 9. La tabla de fechas **no se traduce palabra por palabra**: "el
jueves que viene", "este finde", "pasado mañana" se rehacen con los modismos
brasileños reales ("quinta que vem", "fim de semana", "depois de amanhã"). El
tono del Asesor y de Stock es formal y el del Cerebro informal: son registros
distintos. Se entregan dentro del Code node completo de cada agente, listo
para pegar. Si Dueño quiere, se le pasan al socio antes del escalón 5. Es
opcional, porque igual los revisa durante las pruebas (decisión 10).

**4 — Aplicar en n8n, en `es-AR`.** Dueño carga los Code nodes y variabiliza
los prompts con la constante todavía en español. **El bot no debe cambiar en
nada.** Es la red de seguridad: valida el cableado sin arriesgar el idioma, y
de paso prueba que la vuelta a español funciona. Orden sugerido: Cerebro
(incluido el input `idioma` hacia el Asesor), Asesor, Stock, Renegociación.

**5 — Girar la perilla.** Las **2** perillas a `pt-BR` (decisión 8),
`language: 'pt'` en Whisper, y los UPDATE de `tratamientos` e `insumos`
(Claude, con OK de Dueño). Préstamo del puesto de dentista (decisión 10).
Probar por WhatsApp real, Dueño y el socio.

**6 — Documentar y dejar escrita la ida y vuelta.** Notas de nodo, `index`,
`node-list`, y el procedimiento de switch en una sola sección de este plan,
para ejecutarlo sin releer nada. Se vuelve a `es-AR` cuando Dueño y el socio
den por cerradas las pruebas (puede ser otro día).

## Cómo se ve cuando está terminado

- Un paciente escribe en portugués y el bot contesta en portugués brasileño, como Consultórios Odontológicos {{NOMBRE_CLINICA}} ({{CIUDAD}}). Agenda, cancela y reagenda igual que hoy, con fechas como "quinta-feira, 26 de setembro às 10h" y tratamientos como "Limpeza".
- Un dentista maneja su agenda (Asesor) y su stock (Stock) en portugués. Los insumos aparecen como "Luvas de nitrilo" o "Anestesia (tubete)".
- Un audio en portugués se transcribe bien.
- Cuando un dentista bloquea un día, el mensaje que manda la renegociación sale en portugués.
- Los mensajes automáticos de stock y la planilla siguen en español y apagados (decisión 6).
- **Para volver a español**: 2 perillas a `'es-AR'`, los 2 UPDATE de vuelta y Whisper sin idioma fijo. Son 5 cambios independientes, unos 10 minutos, y el bot queda igual que hoy. También hay que devolverle el número a Dentista A.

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

**Agregado 2026-09-23 (decisiones 6, 9 y 10):**
- En el escalón 4, sumar una consulta de stock y un ajuste como dentista.
- En el escalón 5, la batería la hacen **Dueño** (revisa que funcione) y el **socio** (revisa el portugués), cada uno como paciente y como dentista. Claude revisa `n8n_executions` después de cada tanda.
- Stock en portugués: consultar, ajustar ("usei 2 tubetes"), contar ("luvas 300") y agregar un insumo. Los nombres y las unidades tienen que salir en portugués.
- Decisión 9: que ningún resultado de herramienta llegue al usuario en español, sobre todo "ese horario ya no está disponible" y el `mensaje` de Ajustar stock. Si se cuela, se anota el workflow y se toca solo ese.
- Al cambiar de rol, que el agente nuevo no arrastre la charla anterior (memoria borrada).

## Rollback

En orden inverso y sin dependencias entre sí: UPDATE de vuelta en
`tratamientos` **e `insumos`** → las **2** constantes a `'es-AR'` (decisión 8)
→ `language` de Whisper → devolverle a Dentista A (`clientes.id = 9`) su `numero`
original. Cada paso es independiente, así que se puede revertir solo el que
moleste.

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
