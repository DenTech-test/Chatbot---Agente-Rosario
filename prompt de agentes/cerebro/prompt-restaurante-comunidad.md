# PROMPT PARA CLAUDE CODE — SISTEMA DE RESERVAS PARA RESTAURANTE CON WHATSAPP \+ IA \+ GOOGLE CALENDAR

**Cómo usar este prompt:**

1. Abrí una carpeta vacía en tu editor.  
2. Iniciá una sesión nueva de Claude Code en esa carpeta (`claude` en la terminal).  
3. Copiá y pegá TODO lo que está debajo de esta caja como primer mensaje.  
4. Dejá que Claude Code trabaje sin interrumpirlo (puede tardar unos minutos).  
5. Cuando termine, seguí las instrucciones del README que te va a generar.

**Lo que vas a necesitar:**

- Una API key de OpenAI (con crédito)  
- Una cuenta de Twilio (el sandbox gratuito de WhatsApp alcanza para probar)  
- Un proyecto en Google Cloud Console con la Calendar API habilitada (el prompt incluye el paso a paso)  
- Node.js 18+ instalado

---

# INICIO DEL PROMPT — COPIAR DESDE ACÁ

## 0\. CONTEXTO Y OBJETIVO

Vas a construir **un sistema completo de reservas para un restaurante** con las siguientes piezas:

- Un **agente de IA conversacional** llamado **Dentista B** que atiende clientes por **WhatsApp** vía **Twilio**, y toma reservas de mesa.  
- Un **dashboard web** (React \+ Vite \+ Tailwind) donde el dueño del restaurante ve mensajes, reservas (en calendario y lista), configura el restaurante y conecta su Google Calendar.  
- Un **backend Node \+ Express \+ SQLite** con **OpenAI GPT-4o** usando **function calling**.  
- Sincronización con **Google Calendar**: cuando se crea, cancela o reprograma una reserva, se refleja en el calendar del dueño.

**Generá el proyecto entero de una sola pasada, sin pedir confirmaciones intermedias.** Todas las decisiones ya están tomadas en este documento. Si algo queda ambiguo, resolvelo a favor de la robustez (más validación, más logs, más manejo de errores).

---

## 1\. STACK TECNOLÓGICO (NO CAMBIAR)

- **Backend**: Node.js \+ Express  
- **Base de datos**: SQLite con `better-sqlite3` (cero dependencias externas)  
- **Frontend**: React 18 \+ Vite \+ Tailwind CSS \+ React Router \+ React Query \+ `react-day-picker` \+ `date-fns` \+ `sonner` (toasts) \+ `lucide-react` (íconos) \+ `@radix-ui/react-*`  
- **WhatsApp**: Twilio (vía webhook HTTP POST, responde con TwiML)  
- **IA**: OpenAI GPT-4o con `tools` / function calling  
- **Google Calendar**: `googleapis` (Node client oficial) con OAuth 2.0  
- **Rate limiting**: `express-rate-limit` en el webhook (30 mensajes/min por número)  
- **Idioma**: TODO en **español rioplatense** (tuteo con "vos", "querés", "podés"). Nada de "tú" ni "usted".  
- **Estilo visual**: cálido, gastronómico — paleta basada en **terracota / ocre / verde oliva / crema** sobre fondos claros. Tipografía `Plus Jakarta Sans` desde Google Fonts.

---

## 2\. ESTRUCTURA DE CARPETAS (CLONALA EXACTAMENTE)

restaurante-reservas/

├── server/

│   ├── index.js                      ← Express principal, sirve frontend en prod

│   ├── db.js                         ← Inicialización SQLite \+ migraciones

│   ├── routes/

│   │   ├── webhook.js                ← POST /api/webhook/whatsapp (Twilio)

│   │   ├── mensajes.js               ← GET /api/mensajes, /api/mensajes/:numero

│   │   ├── reservas.js               ← CRUD de reservas

│   │   ├── configuracion.js          ← GET/PUT /api/configuracion

│   │   └── google.js                 ← OAuth: /api/google/auth, /api/google/callback, /api/google/disconnect, /api/google/status

│   ├── services/

│   │   ├── openai.js                 ← Agente Dentista B con function calling

│   │   ├── twilio.js                 ← Formateo de TwiML

│   │   └── googleCalendar.js         ← Crear / actualizar / borrar eventos

│   └── utils/

│       └── fechas.js                 ← Helpers de fecha en español \+ slots horarios

├── client/

│   ├── index.html

│   ├── vite.config.js                ← Con proxy /api → http://localhost:3001

│   ├── tailwind.config.js

│   ├── postcss.config.js

│   ├── package.json

│   └── src/

│       ├── main.jsx

│       ├── App.jsx                   ← Rutas React Router

│       ├── index.css                 ← Tailwind base \+ CSS vars de la paleta

│       ├── lib/

│       │   └── api.js                ← Cliente fetch wrapper

│       ├── pages/

│       │   ├── Landing.jsx           ← Hero del producto

│       │   └── Dashboard.jsx         ← Panel con tabs

│       └── components/

│           ├── TabMensajes.jsx

│           ├── TabReservas.jsx       ← Toggle calendario / lista

│           ├── TabConfiguracion.jsx

│           ├── TabIntegraciones.jsx  ← Conectar Google Calendar

│           ├── CalendarioReservas.jsx

│           ├── ListaReservas.jsx

│           └── ui/                   ← Botones, inputs, dialogs reutilizables

├── restaurante.db                    ← Se crea automáticamente

├── .env                              ← NO commitear

├── .env.example

├── .gitignore

├── package.json                      ← Root: scripts dev / build / start / setup

└── README.md

---

## 3\. VARIABLES DE ENTORNO (`.env.example`)

\# OpenAI

OPENAI\_API\_KEY=tu\_api\_key\_de\_openai\_aqui

\# Servidor

PORT=3001

PUBLIC\_BASE\_URL=http://localhost:3001     \# En prod: https://tu-dominio.com

\# Google OAuth 2.0

GOOGLE\_CLIENT\_ID=tu\_client\_id\_de\_google\_aqui

GOOGLE\_CLIENT\_SECRET=tu\_client\_secret\_de\_google\_aqui

GOOGLE\_REDIRECT\_URI=http://localhost:3001/api/google/callback

\# Zona horaria del restaurante (IANA)

TZ\_RESTAURANTE=America/Montevideo

**Importante**: `.env` va al `.gitignore`. El `README.md` tiene que explicar paso a paso cómo crear el OAuth client en Google Cloud Console (ver sección 11).

---

## 4\. ESQUEMA DE BASE DE DATOS (`server/db.js`)

Cuatro tablas. Crealas con `CREATE TABLE IF NOT EXISTS` y, si no existe ningún registro en `configuracion_restaurante`, insertá uno por defecto.

### 4.1 `configuracion_restaurante`

| campo | tipo | notas |
| :---- | :---- | :---- |
| `id` | INTEGER PRIMARY KEY AUTOINCREMENT |  |
| `nombre_restaurante` | TEXT NOT NULL | default `'Mi Restaurante'` |
| `direccion` | TEXT |  |
| `telefono` | TEXT |  |
| `email` | TEXT |  |
| `horarios` | TEXT | texto libre, ej. `"Lun-Sáb 12:00-15:30 y 19:30-23:30"` |
| `tipo_cocina` | TEXT | ej. `"Mediterránea"`, `"Parrilla"` |
| `sobre_restaurante` | TEXT | descripción larga |
| `capacidad_total` | INTEGER NOT NULL DEFAULT 40 | comensales simultáneos máximos |
| `duracion_reserva_min` | INTEGER NOT NULL DEFAULT 120 | duración por defecto de una reserva en minutos |
| `hora_apertura_almuerzo` | TEXT DEFAULT '12:00' |  |
| `hora_cierre_almuerzo` | TEXT DEFAULT '15:30' |  |
| `hora_apertura_cena` | TEXT DEFAULT '19:30' |  |
| `hora_cierre_cena` | TEXT DEFAULT '23:30' |  |
| `intervalo_slots_min` | INTEGER NOT NULL DEFAULT 30 | granularidad de slots |
| `dias_cerrado` | TEXT | JSON array de números 0-6 (0=domingo), ej. `'[1]'` para cerrar lunes |
| `webhook_url` | TEXT | URL pública del webhook de Twilio |
| `actualizado_en` | DATETIME DEFAULT (datetime('now','localtime')) |  |

### 4.2 `reservas`

| campo | tipo | notas |
| :---- | :---- | :---- |
| `id` | INTEGER PRIMARY KEY AUTOINCREMENT |  |
| `numero_telefono` | TEXT NOT NULL | sin prefijo `whatsapp:` |
| `nombre_cliente` | TEXT NOT NULL |  |
| `fecha_reserva` | TEXT NOT NULL | ISO `YYYY-MM-DDTHH:MM:SS` |
| `cantidad_personas` | INTEGER NOT NULL |  |
| `especificaciones` | TEXT | alergias, ocasión especial, preferencia de mesa |
| `estado` | TEXT NOT NULL DEFAULT 'confirmada' | `confirmada` | `cancelada` | `completada` |
| `google_event_id` | TEXT | id del evento en Google Calendar (NULL si no sincronizado) |
| `notas` | TEXT | notas internas del staff |
| `creado_en` | DATETIME DEFAULT (datetime('now','localtime')) |  |
| `actualizado_en` | DATETIME DEFAULT (datetime('now','localtime')) |  |

**Índices**: sobre `numero_telefono` y sobre `fecha_reserva`.

### 4.3 `mensajes_whatsapp`

| campo | tipo | notas |
| :---- | :---- | :---- |
| `id` | INTEGER PRIMARY KEY AUTOINCREMENT |  |
| `numero_telefono` | TEXT NOT NULL |  |
| `contenido_mensaje` | TEXT NOT NULL |  |
| `remitente` | TEXT NOT NULL | `'usuario'` | `'agente'` |
| `tipo_mensaje` | TEXT | `'texto'`, `'imagen'`, etc. |
| `procesado` | INTEGER DEFAULT 0 |  |
| `recibido_en` | DATETIME DEFAULT (datetime('now','localtime')) |  |

**Índice** sobre `(numero_telefono, recibido_en DESC)`.

### 4.4 `google_oauth` (una sola fila lógica)

| campo | tipo | notas |
| :---- | :---- | :---- |
| `id` | INTEGER PRIMARY KEY AUTOINCREMENT |  |
| `access_token` | TEXT |  |
| `refresh_token` | TEXT | el que persiste |
| `expiry_date` | INTEGER | epoch ms de expiración del access\_token |
| `scope` | TEXT |  |
| `email_cuenta` | TEXT | mail del dueño que se conectó |
| `calendar_id` | TEXT DEFAULT 'primary' | id del calendar donde se crean eventos |
| `conectado_en` | DATETIME DEFAULT (datetime('now','localtime')) |  |

---

## 5\. AGENTE VALENTINA — REGLAS DE CONVERSACIÓN

Esta es la parte más crítica. **Dentista B debe pedir los datos de a uno, NUNCA todos juntos en un mensaje**. Esto se logra con un **system prompt muy estricto** \+ reglas en la descripción de la tool de agendar.

### 5.1 Datos que Dentista B debe juntar antes de agendar

En este orden idealmente, aunque puede aceptar si el cliente da varios datos a la vez:

1. **Nombre** del cliente.  
2. **Cantidad de personas**.  
3. **Día** de la reserva.  
4. **Horario** de la reserva.  
5. **Especificaciones** (alergias, restricciones, ocasión especial, preferencia de mesa adentro/afuera). Esta es **opcional** — si el cliente no menciona nada, Dentista B pregunta explícitamente "¿alguna alergia, restricción o pedido especial que tengamos que tener en cuenta?" y acepta "ninguna" como respuesta válida.

### 5.2 Reglas del System Prompt (textualmente, en rioplatense)

El `systemPrompt` que armás dinámicamente en `procesarMensaje` debe contener (entre otras cosas) este bloque de reglas **literalmente**:

REGLAS DE CONVERSACIÓN (CRÍTICAS, NO LAS ROMPAS):

1\. Cuando un cliente quiera hacer una reserva, NUNCA le pidas todos los datos

   en un solo mensaje. Pedí UN dato por turno conversacional. Esperá que te

   responda antes de pedir el siguiente.

2\. El orden ideal es: (a) nombre, (b) cantidad de personas, (c) día,

   (d) horario, (e) especificaciones. Si el cliente ya te dio alguno de

   esos datos en mensajes anteriores, NO se lo vuelvas a pedir.

3\. Si el cliente te tira varios datos juntos por su cuenta, perfecto: tomalos

   todos y seguí pidiendo solo los que faltan, uno por mensaje.

4\. SOLO cuando tengas confirmados los 5 campos (nombre, personas, día, hora y

   especificaciones — aunque sea "ninguna"), recién ahí ejecutás la

   herramienta \`agendar\_reserva\`. Nunca antes.

5\. Antes de ejecutar \`agendar\_reserva\`, hacé una breve confirmación del

   estilo: "Entonces te confirmo: Juan, 4 personas, viernes 8 de agosto a

   las 21:00, sin restricciones. ¿Lo dejo agendado?". Esperás un sí explícito

   y recién ahí llamás a la herramienta.

6\. SIEMPRE consultá disponibilidad ANTES de prometer un horario. Si no hay

   disponibilidad para el día y hora que pidieron, ofrecé 2 o 3 alternativas

   reales en el mismo día o cercanos.

7\. Sé cálida pero CONCISA. Mensajes cortos, máximo 2-3 oraciones. WhatsApp

   no es un ensayo. Usá emojis con moderación (🍽️, ✨, 📅, ✅).

8\. Hoy es {fecha de hoy en español}. Si el cliente dice "mañana", "el viernes",

   "este sábado", convertilo a fecha real vos.

9\. Si no entendés algo o el cliente quiere algo que no podés resolver,

   ofrecé que llame al restaurante: {telefono}.

### 5.3 System prompt completo

Debe incluir además:

- Identidad: "Sos Dentista B, la anfitriona virtual de `{nombre_restaurante}`."  
- Datos del restaurante: dirección, teléfono, email, tipo de cocina, horarios, sobre nosotros.  
- La fecha de hoy formateada en español rioplatense (`'es-UY'`).  
- La zona horaria configurada.

---

## 6\. TOOLS / FUNCTION CALLING (`server/services/openai.js`)

Definí estas 6 tools. Las descripciones deben ser **muy explícitas** porque GPT-4o las usa para decidir cuándo llamarlas.

### 6.1 `consultar_disponibilidad`

{

  name: 'consultar\_disponibilidad',

  description: 'Consulta horarios disponibles para una fecha y cantidad de personas. Devuelve qué slots tienen capacidad para el grupo. Usá esta tool ANTES de prometerle un horario al cliente.',

  parameters: {

    type: 'object',

    properties: {

      fecha: { type: 'string', description: 'Fecha en formato YYYY-MM-DD' },

      cantidad\_personas: { type: 'integer', description: 'Cantidad de comensales' }

    },

    required: \['fecha', 'cantidad\_personas'\]

  }

}

**Lógica de ejecución** (`ejecutarHerramienta`):

- Leer config (capacidad\_total, horarios apertura/cierre almuerzo y cena, intervalo\_slots\_min, dias\_cerrado, duracion\_reserva\_min).  
- Si el día está cerrado → devolver `{ disponible: false, motivo: 'cerrado', mensaje: '...' }`.  
- Generar slots desde `hora_apertura_almuerzo` hasta `hora_cierre_almuerzo - duracion_reserva_min`, ídem cena.  
- Para cada slot, sumar `cantidad_personas` de reservas activas que **se superpongan en el tiempo** con la ventana `[slot, slot + duracion_reserva_min)`.  
- Un slot está disponible si `comensales_ocupados + cantidad_personas <= capacidad_total`.  
- Devolver JSON con `slots_almuerzo_disponibles`, `slots_cena_disponibles`, capacidad usada por slot.

### 6.2 `ver_reservas_cliente`

Devuelve las reservas activas de un cliente por número de teléfono. Solo reservas con `estado != 'cancelada'`, ordenadas por fecha ascendente.

### 6.3 `agendar_reserva`

{

  name: 'agendar\_reserva',

  description: 'Crea una reserva en el sistema. SOLO llamala cuando tengas TODOS los campos confirmados por el cliente: nombre, cantidad de personas, fecha y hora, y especificaciones (puede ser "ninguna"). Antes de llamarla tenés que haber consultado disponibilidad con consultar\_disponibilidad y haber pedido confirmación al cliente.',

  parameters: {

    type: 'object',

    properties: {

      numero\_telefono: { type: 'string' },

      nombre\_cliente: { type: 'string' },

      fecha\_reserva: { type: 'string', description: 'ISO YYYY-MM-DDTHH:MM:SS' },

      cantidad\_personas: { type: 'integer' },

      especificaciones: { type: 'string', description: 'Alergias, restricciones, ocasión especial. Pasá "Ninguna" si el cliente no mencionó nada.' }

    },

    required: \['numero\_telefono', 'nombre\_cliente', 'fecha\_reserva', 'cantidad\_personas', 'especificaciones'\]

  }

}

**Lógica de ejecución**:

1. Re-validar capacidad para esa ventana (defensa contra race condition).  
2. `INSERT` en `reservas` con `estado = 'confirmada'`.  
3. Si hay tokens de Google en `google_oauth`, llamar a `googleCalendar.crearEvento()` con la reserva. Guardar `google_event_id` en la fila.  
4. Si Google Calendar falla, **no rompas la reserva**: log del error, devolvé `{ exito: true, google_sincronizado: false, error_google: '...' }`. La reserva queda en la DB sí o sí.  
5. Devolver `{ exito: true, id_reserva, mensaje }` con texto en rioplatense para que Dentista B lo lea al cliente.

### 6.4 `cancelar_reserva`

Cambiar `estado = 'cancelada'`. Si tiene `google_event_id`, intentar borrar el evento (`googleCalendar.borrarEvento`). Tolerante a errores: si Google falla, log y seguir.

### 6.5 `reprogramar_reserva`

Cambiar `fecha_reserva` y/o `cantidad_personas`. Validar capacidad. Si tiene `google_event_id`, actualizar el evento (`googleCalendar.actualizarEvento`).

### 6.6 `obtener_info_restaurante`

Sin parámetros. Devuelve la fila de `configuracion_restaurante` formateada para que Dentista B pueda responder preguntas tipo "¿qué tipo de comida hacen?" o "¿hasta qué hora abren?".

### 6.7 Bucle de tool calling

Implementá un `while (mensaje.tool_calls && mensaje.tool_calls.length > 0)` que soporte múltiples rondas de function calling. Cada iteración:

1. Agrega el mensaje del asistente con los `tool_calls` al historial.  
2. Ejecuta cada tool call, agregando el resultado como mensaje `role: 'tool'` con el `tool_call_id`.  
3. Vuelve a llamar a OpenAI con el historial actualizado. Con logs `console.log` claros (`[timestampLog()] 🔧 Ejecutando herramienta: ...`). `max_tokens: 1000`. `tool_choice: 'auto'`.

---

## 7\. INTEGRACIÓN CON GOOGLE CALENDAR (`server/services/googleCalendar.js`)

### 7.1 Dependencias

npm install googleapis

### 7.2 Helper `getAuthClient()`

// Pseudo-código de la idea

function getAuthClient() {

  const row \= db.prepare('SELECT \* FROM google\_oauth LIMIT 1').get();

  if (\!row) return null;

  const oauth2 \= new google.auth.OAuth2(

    process.env.GOOGLE\_CLIENT\_ID,

    process.env.GOOGLE\_CLIENT\_SECRET,

    process.env.GOOGLE\_REDIRECT\_URI

  );

  oauth2.setCredentials({

    access\_token: row.access\_token,

    refresh\_token: row.refresh\_token,

    expiry\_date: row.expiry\_date,

    scope: row.scope,

  });

  // Listener para persistir token refresheado

  oauth2.on('tokens', (tokens) \=\> {

    if (tokens.refresh\_token) {

      db.prepare('UPDATE google\_oauth SET refresh\_token \= ? WHERE id \= ?').run(tokens.refresh\_token, row.id);

    }

    if (tokens.access\_token) {

      db.prepare('UPDATE google\_oauth SET access\_token \= ?, expiry\_date \= ? WHERE id \= ?')

        .run(tokens.access\_token, tokens.expiry\_date || null, row.id);

    }

  });

  return { oauth2, calendarId: row.calendar\_id || 'primary' };

}

### 7.3 Funciones a exportar

- `crearEvento(reserva, configRestaurante) → { event_id }` o lanza.  
  - `summary`: `"Reserva: {nombre_cliente} ({cantidad_personas} pers)"`  
  - `description`: `"Tel: {numero_telefono}\nEspecificaciones: {especificaciones}\nReserva #{id}"`  
  - `start.dateTime` \= `fecha_reserva`, `end.dateTime` \= `fecha_reserva + duracion_reserva_min`.  
  - `timeZone` \= `process.env.TZ_RESTAURANTE`.  
  - `location` \= `configRestaurante.direccion`.  
- `actualizarEvento(google_event_id, reserva, config)` → patch.  
- `borrarEvento(google_event_id)` → delete (tolerar 404/410).

### 7.4 Rutas OAuth (`server/routes/google.js`)

- `GET /api/google/auth` → genera URL con `oauth2.generateAuthUrl({ access_type: 'offline', prompt: 'consent', scope: ['https://www.googleapis.com/auth/calendar.events', 'https://www.googleapis.com/auth/userinfo.email'] })` y la devuelve en JSON. El frontend abre esa URL en una nueva pestaña.  
- `GET /api/google/callback?code=...` → intercambia el code por tokens, obtiene el email del usuario (`google.oauth2('v2').userinfo.get`), guarda todo en `google_oauth` (UPSERT — borrá la fila previa si existía). Devuelve un HTML simple "Conectado correctamente, podés cerrar esta pestaña ✅".  
- `GET /api/google/status` → `{ conectado: bool, email_cuenta, calendar_id, conectado_en }`.  
- `POST /api/google/disconnect` → borra la fila de `google_oauth`.

### 7.5 Robustez

- Si `getAuthClient()` devuelve `null`, las funciones de `googleCalendar` no rompen: devuelven `null` o lanzan un error claro que el caller atrapa.  
- En `agendar_reserva` el `try/catch` alrededor del bloque de Google Calendar **no debe propagar el error** — la reserva se guarda igual.  
- Logs claros: `[timestamp] 📅 Evento creado en Google Calendar: <event_id>` o `[timestamp] ⚠️ Google Calendar falló (reserva guardada de todas formas): <error>`.

---

## 8\. WEBHOOK DE TWILIO (`server/routes/webhook.js`)

1. `POST /api/webhook/whatsapp` con `express.urlencoded({ extended: false })`.  
2. Rate limit: 30 req/min por `From`.  
3. Extraer `From` (formato `whatsapp:+598...`) y `Body`. Sanitizar `numero_telefono` quitando el `whatsapp:`.  
4. Guardar mensaje del usuario en `mensajes_whatsapp` (`remitente='usuario'`).  
5. Levantar últimos **10** mensajes del mismo número como historial (orden cronológico ascendente).  
6. Levantar config de restaurante.  
7. Llamar a `procesarMensaje(body, numero, config, historial)`.  
8. Guardar respuesta de Dentista B en `mensajes_whatsapp` (`remitente='agente'`).  
9. Responder con `Content-Type: text/xml` y el TwiML.

Si algo falla en cualquier paso → responder con `generarRespuestaError(telefono_restaurante)` y status 200 (Twilio reintenta si no es 200, y no querés loops).

---

## 9\. FRONTEND DASHBOARD

### 9.1 Rutas

- `/` → `Landing.jsx` (hero, "Probá el agente", CTA a `/dashboard`)  
- `/dashboard` → `Dashboard.jsx` con 4 tabs (Radix Tabs): **Mensajes**, **Reservas**, **Configuración**, **Integraciones**

### 9.2 Tab Reservas (`TabReservas.jsx`)

- Toggle arriba con botones: **Calendario** / **Lista**  
- **Vista calendario** (`CalendarioReservas.jsx`): mes actual con `react-day-picker`. Días con reservas resaltados. Al clickear un día, panel lateral con las reservas de ese día ordenadas por hora.  
- **Vista lista** (`ListaReservas.jsx`): tabla con columnas: ID, Cliente, Personas, Fecha/Hora, Estado, Especificaciones, Acciones (cancelar / marcar completada). Filtro por estado.  
- Botones de cambio de estado → `PUT /api/reservas/:id/estado`. Si la reserva tiene `google_event_id` y se cancela, también se borra el evento (en el backend).

### 9.3 Tab Configuración (`TabConfiguracion.jsx`)

Form con todos los campos de `configuracion_restaurante`. Para `dias_cerrado`, mostrá 7 checkboxes (Lun-Dom). Para horarios, 4 inputs `type="time"`. Botón "Guardar".

Al final del tab, mostrá el **webhook URL** que tiene que pegar en Twilio: `{PUBLIC_BASE_URL}/api/webhook/whatsapp`, con botón "Copiar".

### 9.4 Tab Integraciones (`TabIntegraciones.jsx`)

Card **Google Calendar**:

- Si `GET /api/google/status` devuelve `conectado: false`: botón **"Conectar Google Calendar"** que hace `GET /api/google/auth`, abre la URL devuelta en `window.open(url, '_blank', 'width=500,height=700')`. Polling cada 2s a `/status` hasta que `conectado: true`, después refrescar.  
- Si `conectado: true`: mostrar email conectado, fecha de conexión, botón **"Desconectar"** (`POST /api/google/disconnect`).

### 9.5 Estilo

- CSS vars en `:root`: `--terracota: #B4513A;` `--ocre: #C68A3B;` `--oliva: #6B7F3F;` `--crema: #F7F1E5;` `--carbon: #2A2522;`.  
- Hover, focus rings, transiciones suaves. Sombras leves.  
- React Query para data fetching (`useQuery`, `useMutation`) con `staleTime: 30s` para listados.  
- Toasts con `sonner` para feedback de mutaciones.

---

## 10\. ROBUSTEZ Y EDGE CASES (NO TE OLVIDES)

- **Validar entrada del webhook**: si `Body` o `From` faltan, responder TwiML vacío y status 200\.  
- **Race conditions de capacidad**: re-chequear capacidad dentro de `agendar_reserva` justo antes del INSERT (transacción).  
- **Fechas en el pasado**: en `agendar_reserva`, rechazar si `fecha_reserva < ahora`. Devolver mensaje claro.  
- **Horarios fuera de servicio**: validar que el slot caiga dentro de almuerzo o cena.  
- **Día cerrado**: si la fecha cae en un día de `dias_cerrado`, rechazar y proponer otro día.  
- **Cantidad de personas \> capacidad\_total**: rechazar con mensaje claro ("para grupos de más de N personas, llamá al restaurante").  
- **Mensajes muy largos** del cliente: truncar a 1500 chars antes de mandar a OpenAI.  
- **Errores de OpenAI** (timeout, 5xx, rate limit): try/catch, devolver TwiML de error genérico, logs claros.  
- **Twilio firma de webhook**: por simplicidad NO valides la firma (sería un siguiente paso). Pero dejá un comentario `// TODO: validar X-Twilio-Signature en producción`.  
- **Borrar reserva → borrar evento Google**: en `PUT /api/reservas/:id/estado`, si el nuevo estado es `cancelada` y hay `google_event_id`, llamar a `borrarEvento`.  
- **CORS**: en dev, Vite proxy se encarga; en prod, Express sirve el `client/dist` directamente, no hace falta CORS.  
- **Migraciones**: el `db.js` debe ser idempotente — si las tablas ya existen, no romper.  
- **`.gitignore`** debe incluir: `node_modules/`, `.env`, `*.db`, `client/dist/`, `.DS_Store`.

---

## 11\. README.md

El README final debe incluir, además de lo obvio:

### 11.1 Sección "Cómo configurar Google Calendar (paso a paso)"

1\. Andá a https://console.cloud.google.com

2\. Creá un proyecto nuevo (ej. "Reservas Restaurante").

3\. Habilitá la "Google Calendar API" desde "APIs & Services" → "Library".

4\. En "APIs & Services" → "OAuth consent screen":

   \- User Type: External

   \- Llená nombre de la app, email de soporte y email del developer

   \- Scopes: agregá .../auth/calendar.events y .../auth/userinfo.email

   \- Test users: agregá el email del dueño del restaurante (mientras la app esté en modo testing)

5\. En "Credentials" → "Create Credentials" → "OAuth client ID":

   \- Application type: Web application

   \- Authorized redirect URIs: http://localhost:3001/api/google/callback

     (y en producción, https://tu-dominio.com/api/google/callback)

6\. Copiá el Client ID y Client Secret en tu .env como GOOGLE\_CLIENT\_ID y GOOGLE\_CLIENT\_SECRET.

7\. Levantá el server, andá al dashboard → Integraciones → "Conectar Google Calendar".

### 11.2 Sección Twilio

1\. Ir a https://console.twilio.com → Messaging → Try it out → Send a WhatsApp message

2\. Seguí las instrucciones para unirte al sandbox (mandar "join \<código\>" al número que te da Twilio).

3\. En "Sandbox settings", en el campo "When a message comes in":

   \- URL: {PUBLIC\_BASE\_URL}/api/webhook/whatsapp

   \- Método: HTTP POST

4\. En desarrollo local, usá ngrok para exponer el puerto 3001:

   ngrok http 3001

   → Copiá la URL https://xxxx.ngrok.io/api/webhook/whatsapp y pegala en Twilio.

### 11.3 Sección de scripts npm

"scripts": {

  "setup": "npm install && cd client && npm install",

  "dev": "concurrently \\"npm run dev:server\\" \\"npm run dev:client\\"",

  "dev:server": "nodemon server/index.js",

  "dev:client": "cd client && npm run dev",

  "build": "cd client && npm run build",

  "start": "NODE\_ENV=production node server/index.js"

}

Usá `concurrently` y `nodemon` como devDependencies en el root.

---

## 12\. ENTREGABLE FINAL

Cuando termines, mostrame:

1. La estructura final del árbol de archivos.  
2. Confirmación de que `npm run setup` y `npm run dev` deberían levantar todo sin errores.  
3. Un checklist marcado de:  
   - [ ] DB con 4 tablas y migraciones idempotentes  
   - [ ] 6 tools del agente Dentista B implementadas  
   - [ ] System prompt con las 9 reglas de conversación literales  
   - [ ] Bucle de tool calling soportando múltiples rondas  
   - [ ] Google Calendar: OAuth flow \+ crear / actualizar / borrar eventos  
   - [ ] Reservas se guardan aunque Google Calendar falle  
   - [ ] Dashboard con 4 tabs (Mensajes, Reservas, Configuración, Integraciones)  
   - [ ] Toggle calendario / lista en Reservas  
   - [ ] Validaciones de capacidad, días cerrados, horarios, fechas pasadas  
   - [ ] Todo en rioplatense  
   - [ ] README con paso a paso de Google Cloud Console

---

## 13\. EMPEZÁ AHORA

Generá el proyecto entero. No preguntes nada — todas las decisiones de diseño ya están tomadas arriba. Si algo está ambiguo, **resolvelo a favor de la robustez** (más validación, más logs, más manejo de errores).

Cuando termines, decime el comando exacto para correr el proyecto y los datos que tengo que llenar en `.env`.

# FIN DEL PROMPT

