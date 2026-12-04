# Lecciones de whatsapp-agentkit (planificado 2026-09-29, nada aplicado)

## Contexto

Dueño vio una mentoría que decía que un agente de turnos por WhatsApp "se arma
en 2 minutos con skills". Encontró el repo `Hainrixz/whatsapp-agentkit` y pidió
sacar de ahí lo que hace mejor que nuestro sistema. Si en algo es mejor,
aunque sea más limitado, la idea era aplicarlo directo o replicarlo.

Resultado del análisis:

- **El repo es la "plomería" de WhatsApp más un bot que solo conversa.** Es un
  servidor en Python que Claude Code genera después de una entrevista de 10
  preguntas. Su propio manual dice que **no agenda**: las funciones de citas
  son ejemplos vacíos y el cerebro no llama a ninguna herramienta. Tampoco
  tiene roles, stock, derivación real, audios ni varias clínicas.
- **En la plomería sí es mejor que nosotros**, en 7 puntos concretos (tabla de
  abajo).
- **No se enchufa: se replica.** Ponerlo delante de n8n significa un servidor
  más para mantener, y todo lo que aporta son unos pocos nodos. Cada punto se
  arma en n8n con 1 a 3 nodos y lo que ya tenemos (Redis, Chatwoot,
  `Notificación de error`).
- **Su conexión de WhatsApp (Zernio) no nos simplifica nada.** No se conecta con
  Chatwoot, y Meta le factura a la cuenta de WhatsApp de cada clínica. Queda
  como candidato más en la comparación de integradores.

## Alcance

**Incluido:**

| # | Qué hace mejor el repo | Cómo estamos hoy | Qué hacemos | Cuándo |
|---|---|---|---|---|
| 1 | **Verifica la firma** de cada mensaje: comprueba que venga de verdad del proveedor | Webhook de `Recepción anterior` público, sin secreto | Comprobar la firma que ya manda Chatwoot. **Vive en `pase-a-produccion.md` §8** | Antes del 15/10 |
| 2 | **Descarta mensajes repetidos** por id (el proveedor puede mandar el mismo 2 veces) | Solo el debounce del buffer; un webhook repetido pasa | 1 nodo Redis antes del buffer (decisión 2) | Antes del 15/10 |
| 3 | **Si falla el envío, "libera" el mensaje** para que el reintento sí se procese | No aplica todavía (no hay dedup) | Va con el 2 (decisión 3) | Con el 2 |
| 4 | **Si falla el modelo, le avisa al paciente** y no guarda ese aviso en la memoria | Si el AI Agent falla, el paciente no recibe nada; el fallback que existe está desconectado | Salida de error del AI Agent (decisión 4) | Antes del 15/10 |
| 5 | **Pacientes sin número de teléfono** (BSUID) | Nadie lo había mirado; identificamos por teléfono | Relevamiento (decisión 5) | Antes del 15/10 |
| 6 | **Chequeo de salud** de las credenciales, no solo de que el servidor conteste | Solo el monitor externo planeado | **Vive en `pase-a-produccion.md` §8**, junto al monitor externo | Después del 15/10 |
| 7 | **Simulador de chat** para probar sin WhatsApp | Todas las pruebas son por WhatsApp | Script contra DEV (decisión 7) | Cuando exista DEV |

Zernio como integrador: **vive en `integrador-whatsapp.md`**, fila de la tabla y
`### Los otros integradores`.

**Explícitamente fuera:**
- **Enchufar el servidor de Python:** ver la decisión 1.
- **El candado por teléfono** (atiende en orden 2 mensajes seguidos del mismo
  cliente): nuestro buffer de 10 s ya cumple esa función.
- **Meter toda la información del negocio en el prompt:** nosotros consultamos
  la base en vivo, que es justamente lo que el repo no hace.
- **Railway y Docker:** ya tenemos Easypanel.
- **Su cálculo de costos:** ya está el plan de reducción de tokens.

## Decisiones (con el porqué)

### 1. Replicar en n8n, no enchufar el repo

Los 7 puntos se arman dentro de los workflows que ya existen. El servidor de
Python del repo no entra al sistema.

**Por qué**: lo único que el repo hace mejor es la parte de recibir y mandar
mensajes, y son unos pocos nodos. Enchufarlo agregaría un servicio más que
hostear, actualizar y vigilar, en otro lenguaje, delante de n8n. Todo lo demás
(agenda, roles, asesor, stock, renegociación) habría que seguir haciéndolo en
n8n igual. Además, ese servidor espera hablar directo con el proveedor de
WhatsApp, y nosotros tenemos Chatwoot en el medio para que un humano pueda
tomar la conversación.

### 2. Descartar mensajes repetidos con Redis

Al principio de `Recepción anterior`, después del filtro de `incoming` y antes
del `LPUSH` del buffer, un nodo Redis hace `SET {message_id}_visto 1 NX EX
86400`:
- si la clave es nueva, el mensaje sigue;
- si ya existía, la ejecución corta sin hacer nada.

El `LPUSH` del buffer no se toca.

**Por qué**: Chatwoot, y cualquier integrador, reintenta si cree que un envío
falló. Sin este filtro, el mismo mensaje entra 2 veces al buffer. En el mejor
caso se ve repetido en el texto que lee el Cerebro. En el peor, dispara 2
respuestas o 2 acciones (por ejemplo, 2 turnos reservados). `SET ... NX` es una
sola operación: si llegan 2 copias al mismo tiempo, solo una pasa. Sería
distinto si primero se consultara y después se escribiera, porque las 2 copias
pasarían la consulta. Las 24 h alcanzan de sobra para cualquier reintento.

**A confirmar al armarlo**: qué campo del payload de Chatwoot es el id único del
mensaje (probablemente `id` de `message_created`, o el header
`X-Chatwoot-Delivery`). Se mira en una ejecución real, no se supone.

### 3. Si falla el envío de la respuesta, borrar la marca

Si el `HTTP Request` que manda la respuesta a Chatwoot falla, un nodo Redis
`DEL {message_id}_visto` en su salida de error.

**Por qué**: con la decisión 2, el mensaje queda marcado como "visto" apenas
entra. Si después falla el envío y el proveedor reintenta, el reintento se
descartaría por repetido y el paciente se quedaría sin respuesta para siempre.
Borrar la marca deja que el reintento se procese.

**A confirmar**: el envío vive en el Cerebro y la marca en `Recepción anterior`.
Hay que ver si el `message_id` le llega al Cerebro o si alcanza con usar
`conversation_id` más el último `source_id` del buffer.

### 4. Si falla el modelo, avisarle al paciente

En el AI Agent del Cerebro: `On Error → Continue (using error output)`. La
salida de error va a:
- un mensaje neutro al paciente por Chatwoot (el mismo estilo que
  `Armar mensaje de fallback`: "estoy teniendo un problema, en un rato te
  escribe alguien de la clínica");
- el aviso a Dueño por Telegram.

Ese aviso **no** se guarda en `mensajes_historial`.

**Por qué**: hoy, si OpenAI se cae o se corta, el paciente escribe y no recibe
nada: parece que el bot lo ignoró. Solo se entera Dueño, y únicamente si
funciona el workflow de error. No se guarda en el historial porque es un
mensaje técnico, no un turno de la conversación. Si queda guardado, el modelo
lo lee en los próximos mensajes y puede repetir "tengo un problema" o
disculparse sin motivo. El repo lo resuelve igual por la misma razón.

### 5. Relevar el impacto de los pacientes sin teléfono (BSUID)

Desde el 31/03/2026, WhatsApp puede mandar un paciente sin su número de
teléfono. Pasa cuando el paciente usa un nombre de usuario y todavía no le
escribió nunca a la clínica: llega solo un código propio de WhatsApp, el
**BSUID**.

Ejemplo: hoy la paciente P1 escribe desde su número y la buscamos en
`pacientes` por teléfono. Si activa un nombre de usuario y le escribe por
primera vez a una clínica nueva, puede llegar solo `AR.1234…` sin número. Con
eso no la encontramos, no sabemos si es dentista o paciente, y no podemos
agendarle.

Relevamiento, solo lectura:
1. Versión de Chatwoot instalada, contra la versión que trae soporte de BSUID
   (issue `chatwoot/chatwoot#13837`, ya cerrado).
2. Qué tablas y columnas de Supabase usan el teléfono como clave o para
   buscar: `pacientes`, `dentistas`, turnos, `mensajes_historial`, y la clave
   "clínica + teléfono" planeada para la memoria multi-clínica.
3. Qué nodos arman el rol a partir del teléfono (dentista o paciente).
4. Qué manda el integrador elegido (Twilio o 360dialog) cuando solo hay BSUID.

Con eso se decide si se agrega una columna de id alternativo y dónde.

**Por qué**: es un cambio de WhatsApp que nadie había mirado y que choca con
cómo identificamos a la gente. Además, identificar el rol por teléfono es la
defensa principal contra la inyección de prompts (`pase-a-produccion.md` §8).
Meta guarda el par teléfono + BSUID de quien ya escribió antes, así que los
pacientes actuales siguen llegando con número. El riesgo real son los
**pacientes nuevos** de cada clínica nueva, que es justo lo que empieza el
15/10. Va primero porque es solo lectura y puede cambiar la prioridad del
resto.

**Resultado del relevamiento (28/10, Claude, solo lectura)**

1. **Chatwoot.** Instalada: v4.18.0 (dato de `defensa-de-seguridad.md`, 22/10;
   la imagen es `latest`). El issue #13837 se cerró el 10/09/2026 y Chatwoot
   dice que soporta BSUID en bandejas de WhatsApp Cloud API; con Twilio
   depende de lo que mande Twilio. **No se sabe en qué versión quedó el
   arreglo** (ni el issue ni la guía lo dicen): falta mirar las notas de
   release o la versión real en el panel.
2. **Supabase.** No hay `pacientes` ni `dentistas`: es una sola tabla
   `clientes` con `rol`. Usan el teléfono: `clientes.numero` (texto único, es
   la clave de búsqueda; 22 de 29 filas ya son ids de texto de prueba, así que
   acepta ids que no son teléfono), `mensajes_historial.telefono` (**NOT
   NULL**, todo `+…`) y `resumenes_conversaciones.telefono` (admite null). La
   memoria del chat (`n8n_chat_histories.session_id`) usa el id de la
   conversación, no el teléfono. El resto de las tablas apunta a
   `clientes.id`.
3. **Nodos.**
   - `Recepción anterior`: `Edit Fields` toma `body.sender.phone_number`;
     `Buscar rol` hace `SELECT rol FROM clientes WHERE numero = $1`; `Unir
     mensajes` lo pasa como `telefono` al Cerebro.
   - `Cerebro del agente`: `Buscar cliente por telefono`, `Crear cliente
     nuevo` (inserta `numero = telefono`), `Guardar mensaje del usuario` y
     `Execute a SQL query` (insertan en `mensajes_historial.telefono`),
     `Preparar entrada` (rol) y `If: ¿es dentista?`.
   - `Avisar al paciente` (lo usan recordatorios, recuperación y avisos):
     busca el contacto con `contacts/search?q=<telefono>`.
   - **No revisados**: las herramientas del Cerebro que reciben el teléfono,
     `Asesor dentista`, los flujos de recuperación y recordatorios, y
     `Sanitizar formato`.
4. **Integrador.** El plan recomienda Twilio (`integrador-whatsapp.md`). Según
   Twilio, `ExternalUserId` trae el BSUID en todos los mensajes; `From` trae
   el número si existe y, si no, el BSUID (`whatsapp:BR.<código>`). Si el
   usuario cambia de número, Meta genera otro BSUID. **Sin confirmar**: qué
   pone Chatwoot en `sender.phone_number` y `sender.identifier` cuando solo
   hay BSUID.

**Qué pasaría hoy con un paciente solo-BSUID** (si `phone_number` llega vacío;
sin probar): `Buscar cliente por telefono` no lo encuentra, `Crear cliente
nuevo` inserta un cliente con `numero` null, el insert en `mensajes_historial`
falla por el NOT NULL y el bot contesta que hubo un error. Además el rol cae
en "cliente" por defecto, así que un dentista sin teléfono visible no se
reconocería como dentista.

**Corrección (02/12):** `clientes.numero` es NOT NULL (leído en la base), así que
con `phone_number` vacío lo esperable es que falle ya `Crear cliente nuevo`, no el
insert del historial. Sigue sin probar.

**Resultado del relevamiento, segunda parte (02/12, Haiku + búsqueda por script de
Claude sobre los 93 workflows no archivados; términos `telefono`, `phone_number`,
`sender.identifier`, `contacts/search`, `numero`; mira parámetros, no corre nada)**

- **Origen:** solo `Recepción anterior`, nodo `Edit Fields`: `Número de teléfono` =
  `body.sender.phone_number`. El nodo ya lee también `body.sender.identifier`, pero
  el teléfono no cae a ese campo si viene vacío.
- **Escriben `mensajes_historial.telefono` (NOT NULL):** `Cerebro del agente`
  (`Guardar mensaje del usuario`, `Execute a SQL query`), `Renegociación de turno`,
  `Avisar al paciente`, `Avisar derivación a dentista`, `Avisar a dentistas del
  consultorio`, `Vencer renegociaciones`; apagados: `Enviar recuento`, `Preguntar por
  turno terminado`.
- **Buscan el contacto de Chatwoot por teléfono (`contacts/search`):** `Avisar al
  paciente`, `Detectar turnos afectados`; apagado: `Enviar mensajes de recuperación`.
- **Toman `clientes.numero` para mandar un aviso:** `Agendar`, `Cancelar` y `Reagendar
  turno (dentista)`, `Avisar cambio al dentista`, `Avisar demora a pacientes`;
  apagados: `Enviar recordatorios de turnos`, `Cerrar casos de recuperación`, `Resumen
  mensual de recuperación`. Además usan teléfono `Buscar paciente por nombre` (lo
  devuelve), `Abrir casos de recuperación` y `Limpieza - Resumir y purgar
  mensajes_historial`.
- **No lo usan:** las herramientas del Cerebro (trabajan con `cliente_id`; en `Guardar
  obra social`, `numero` es el de afiliado), `Asesor dentista` y `Sanitizar formato`.

**Para decidir la columna de id alternativo** falta la prueba del punto 4 en
DEV (un webhook simulado solo-BSUID).

### 7. Simulador de chat contra DEV

Un script (en `scripts/`) que manda al webhook de DEV mensajes falsos con la
misma forma que los de Chatwoot, y muestra lo que respondió el bot. Sirve para
correr una lista de conversaciones de prueba sin escribir desde el celular.

**Por qué**: hoy cada prueba es escribir por WhatsApp a mano, y eso es lo que
más tiempo consume de cada cambio. El repo lo tiene desde el primer día. Se
arma recién con DEV, porque contra la instancia de producción mandaría
mensajes a pacientes reales. Se engancha con el ciclo automático de trabajo
(`Archivo/forma de trabajo/planes/2026-10-02-ciclo-automatico-de-trabajo.md`).

## Próximos pasos

1. **Relevamiento BSUID** (decisión 5). Hecho el 28/10 en solo lectura (ver
   `Resultado del relevamiento`). Falta: la versión de Chatwoot que trae el
   arreglo y la real instalada (la mira Dueño en el panel) y probar en DEV un
   webhook solo-BSUID. ✅ (02/12) Nodos no revisados: leídos (segunda parte del resultado).
2. **Firma** (`pase-a-produccion.md` §8) y **repetidos + liberar** (decisiones
   2 y 3). Se arman juntos al principio de `Recepción anterior`, en modo
   profesor.
3. **Aviso al paciente si falla el modelo** (decisión 4), en modo profesor.
4. Después del 15/10: chequeo de salud (`pase-a-produccion.md` §8) y
   simulador (decisión 7, cuando exista DEV).
5. Cada punto que quede probado: documentar en `nodos/` según
   "Documentación de workflows" de AGENTS.md.

## Verificación

- **Firma**: un POST al webhook sin header o con firma falsa → la ejecución
  corta antes del buffer. Un mensaje real por WhatsApp → pasa.
- **Repetidos**: ejecutar 2 veces seguidas con el mismo `pinData` del webhook →
  la segunda corta en el nodo `_visto`.
- **Liberar**: forzar un error en el envío a Chatwoot (URL mal escrita en
  Testing) → la clave `_visto` desaparece de Redis.
- **Falla del modelo**: en Testing, poner una API key inválida en el modelo del
  Cerebro → el paciente recibe el aviso neutro, llega el Telegram y
  `mensajes_historial` no guarda el aviso.
- **BSUID**: el relevamiento termina con la lista de tablas, columnas y nodos
  afectados, y la versión de Chatwoot comparada con la que trae soporte.
