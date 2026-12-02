# Manual de instalación (servidor + alta de clínica)

> **Qué es**: el paso a paso para levantar el sistema sin tener que pensarlo.
> La **parte 1** monta el servidor del producto: se hace una vez, o para
> reconstruirlo si se pierde. La **parte 2** da de alta una clínica y se repite
> con cada una. La **parte 3** cubre los cambios en una clínica que ya está
> andando (entra o se va un dentista).
>
> **Modelo** (decisión 1 de `pase-a-produccion.md`, 2026-10-03):
> - un VPS para todas las clínicas;
> - **un n8n y un proyecto de Supabase por clínica**;
> - Chatwoot y Redis compartidos, con una cuenta y una base separadas por
>   clínica.
>
> **Datos reales**: nunca en este archivo. Acá van marcadores (`<...>`); los
> valores viven en `config/datos-clinica.local.md` (parte 2) y en el gestor
> de contraseñas (claves).
>
> **Va en pareja con la guía del cliente**
> (`today's plan/guia-instalacion-cliente.md`, pasos C1-C7): lo que tiene que
> hacer la clínica está allá, escrito para ellos. Este manual es solo del
> técnico. Cada paso de la parte 2 que depende de la clínica lleva una línea
> **Espera al cliente** con el paso de esa guía. Si se cambia un paso de un
> lado, se cambia del otro.
>
> **Estado**: borrador del 2026-10-03, todavía sin usar. Se valida dando de
> alta la clínica actual (semana 3 de `pase-a-produccion.md`). Cada paso que
> haya que improvisar se corrige acá mismo. Los pasos con ⚠ tienen algo a
> confirmar la primera vez.

## Cómo usar este manual

- Cada paso tiene **Qué**, **Dónde**, **Valores** y **Verificar**. No se pasa
  al siguiente sin que "Verificar" dé bien.
- Al terminar un paso, marcar la casilla en la copia de trabajo de esa
  instalación. La copia vive en `config/` (fuera de git) como
  `instalacion-<clinica>-<AAAA-MM-DD>.md`, copiando la parte que toque.
- Si algo no coincide con lo que dice el manual, se frena y se corrige el
  manual antes de seguir.

## Mapa: qué se conecta con qué

```
Paciente / dentista (WhatsApp)
        │
        ▼
Integrador (Twilio / 360dialog) ── un número por clínica
        │
        ▼
Chatwoot (compartido) ── una cuenta + una bandeja por clínica
        │  webhook firmado (una URL por cuenta)
        ▼
n8n de la clínica X (contenedor propio) ──► Redis (base N.º X)
        │        │          │          │
        ▼        ▼          ▼          ▼
 Supabase de X  OpenAI   Google (cuenta    Telegram
 (proyecto      (tope    de servicio:      (avisos de
  propio)       de gasto) calendarios y     error)
                          planilla de X)
```

**Compartido entre todas las clínicas**: VPS, Easypanel, Chatwoot, Redis,
el Postgres interno de los n8n, la organización de Supabase, Google
Workspace, el integrador de WhatsApp, OpenAI y Telegram. Son los puntos donde
una falla alcanza a todas: se vigilan en "Mantenimiento".

---

## Parte 0 — Lo que tiene que existir antes de la primera instalación

Son piezas que se construyen **una vez**, como trabajo normal del ciclo. No
son pasos de instalación, pero sin ellas el manual no se puede seguir.

| # | Pieza | Para qué | Cuándo tiene que estar |
|---|---|---|---|
| 0.1 | ✅ **Borrador 12/10, al día 12/11** (sacado del catálogo de la base actual; sintaxis revisada con el analizador de Postgres y columnas comparadas contra la base actual, iguales; falta correrlo entero en un proyecto vacío, eso pasa en el simulacro o en DEV). El 12/11 se sumaron las migraciones 0002 (obra social y asignación) y 0003 (recuperar pacientes e idioma; su archivo `migraciones/0003-recuperar-pacientes-e-idioma.sql` se armó ese día desde la base y **falta registrarla en la base actual** con el método del `README.md` de `migraciones/`, con OK de Dueño: no cambia nada porque ya está todo, solo anota el hash). La instalación de `claude_pruebas` cubre también esas 7 tablas. Trae los 17 índices del tema 32 y `n8n_app`; `claude_pruebas` sigue en `pruebas-automaticas.md`, "Instalación", que ahora también tiene los permisos de sus funciones. `config/esquema-base.sql`: el esquema completo de la base (tablas, funciones, triggers, roles, permisos, RLS), sacado de la base actual (`pg_dump --schema-only`) y limpio de datos | Crear la base de cada clínica nueva igual a la actual. Hoy no existe: el esquema está repartido entre planes. **Requisito (03/10):** las funciones de trigger (`auditar_claude`, `tope_claude`, `registrar_evento_turno`) van sin `EXECUTE` para `anon`, `authenticated` ni `PUBLIC`, y con `EXECUTE` explícito para el rol de n8n y el de pruebas (SQL en `Archivo/base de datos/planes/2026-10-03-permisos-funciones.md`, cambio 1). Sumar los índices del tema 32 de `hallazgos-documentacion.md` | Antes del simulacro (semana 3) |
| 0.2 | ✅ **Borrador 12/10.** `config/credenciales-plantilla.json`: las credenciales de n8n con **los mismos IDs** que usan los workflows y los valores como marcadores. Son las 9 que usan los workflows activos y los crons de Stock (relevado contra n8n el 12/10); quedan afuera las de flujos viejos apagados (Gmail, Drive, Gemini, SerpApi, OpenRouter, `OpenAi account`, `Supabase account`/`2`) y `Header Auth - Agent Bot` (`hn2aBXV1fKJ9tcZt`), que no usa ningún workflow. Falta importarla en el simulacro ⚠ | Que los workflows importados encuentren sus credenciales sin reapuntar nodos | Antes del simulacro |
| 0.2b | Pasar los nodos de Google a la **cuenta de servicio**: hoy usan OAuth (`Google Calendar account - Agente Rosario` en `Bloquear horario` ×1 y `Sincronizar turno con Calendar` ×3; `Google Sheets account - Agente Rosario` en `Sincronizar pantalla de stock` ×5, varios son `HTTP Request` con credencial predefinida). Una credencial `googleApi` con ID fijo nuevo (con "HTTP Request" activado y los scopes de Calendar y Sheets) y esos 9 nodos reapuntados; después, sacar las dos OAuth de la plantilla. Es cambio de workflows: tamaño M, va por el ciclo | Las credenciales OAuth no se pueden importar ya autorizadas (hay que entrar a Google a mano en cada clínica) y, en modo Testing, vencen solas | Después de 1.6 y antes del simulacro |
| 0.3 | ✅ **Hecho 12/10, falta importarlo en el simulacro ⚠.** `scripts/exportar_workflows.py`: exporta de DEV todos los workflows, conservando los IDs. Los 42 de la tabla de `node-list-sistema.md` (flujos viejos y de prueba quedan afuera); de cada uno, la versión **publicada** (6 crons de Stock apagados no tienen: sale el borrador y el informe lo avisa); sin `pinData`, `staticData` ni tags. Con `--destino <ficha>` cambia los valores de esta clínica por los de la otra (los nombres de recursos tipo "Agente rosario" no se tocan). Deja `exportes-n8n/<fecha>/` (fuera de git) con un `_informe.md`: valores de esta clínica que quedan, workflows llamados que faltan en el paquete, credenciales que no están en la plantilla, cuenta de Chatwoot de las URLs | Tener el paquete de workflows para importar en cada instancia | Antes del simulacro |
| 0.4 | Prueba de Chatwoot por bandeja: un mensaje a cada bandeja y comprobar que llega a la cuenta correcta | Puerta antes de la clínica 2 | Antes de la clínica 2 |
| 0.5 | Script de publicación de DEV a todas las instancias, con canario y número de versión | Puerta antes de la clínica 3 | Antes de la clínica 3 |
| 0.6 | Respuesta escrita de license@n8n.io | Puerta antes de la clínica 2 | Antes de la clínica 2 |
| 0.7 | La guía del cliente (`guia-instalacion-cliente.md`, ✅ borrador 12/10), el **cuestionario general** de datos (✅ **contenido en borrador 12/10**: `cuestionario-clinica.md`, bloques A-F + preguntas solo de la clínica actual, precargado; reemplaza la sección 6 de `plan maestro de mejora/3-info-necesaria-del-dueno.md`. Falta: que Dueño lo apruebe, elegir la herramienta (Google Forms o página propia) y construir antes lo que marca ⚙, ver su sección "Lo que falta construir"), el **contrato de datos** y el **texto modelo** del aviso a pacientes (ya está en el paso C7) | Que la clínica sepa qué hacer sin que el técnico se lo explique cada vez | Antes de la primera clínica (la actual) |

---

### Texto del mail de la pieza 0.6 (lo manda Dueño desde la cuenta del producto)

> **To:** license@n8n.io
> **Subject:** Sustainable Use License — multiple self-hosted instances for our own product
>
> Hi, we run a WhatsApp appointment assistant for dental clinics. n8n is our
> internal backend: clinics never access n8n, the workflow editor or
> credentials; we build and maintain all workflows, and all credentials belong
> to us. For data isolation (health data), we plan to run one self-hosted
> Community instance per clinic, all on our own server and operated only by us
> (initially 1, up to ~10 within 6 months).
> Does the Sustainable Use License allow this setup, or does it fall under the
> multi-environment case that requires a partner agreement? If so, what would
> the terms and cost be?
> Thanks!

Guardar la respuesta en `pase-a-produccion-proceso.md`, en la sección de la
decisión 1.

---

## Parte 1 — Montar el servidor (una vez)

### 1.1 Dominio y DNS
- [ ] **Qué**: comprar el dominio del producto y crear los subdominios.
- **Dónde**: el registrador del dominio.
- **Valores**:
  - `chat.<DOMINIO>` → Chatwoot;
  - `<clinica>.n8n.<DOMINIO>` → el n8n de cada clínica (se agregan en la
    parte 2);
  - `dev.n8n.<DOMINIO>` → DEV;
  - `panel.<DOMINIO>` → Easypanel.

  Todos son registros A hacia la IP del VPS.
- **Verificar**: `nslookup chat.<DOMINIO>` devuelve la IP del VPS.

### 1.2 VPS + Easypanel
- [ ] **Qué**: contratar el VPS e instalar Easypanel.
- **Dónde**: Hostinger.
- **Valores**: **KVM 4 (16 GB)**, confirmado con la medición de RAM
  (`pase-a-produccion.md`, decisión 6). Imagen con Easypanel.
- **Medición (2026-10-03, capturas de Easypanel del servidor actual, en
  reposo)**: n8n 782 MB; Chatwoot 420 + sidekiq 582 + su Postgres 90 + su
  Redis 8 (≈1,1 GB); Evolution API 173 + su Postgres 61 + su Redis 5 (se
  retira con el integrador oficial, decisión 2; mientras tanto Dueño lo usa
  para probar WhatsApp). Total ≈2,1 GB; CPU de todos por debajo del 1 %.
  Supabase no corre acá: va en la nube, un proyecto por clínica (en el
  servidor actual ya se trabó cuando se intentó). Cuenta para el KVM 4:
  ~2 GB sistema + Easypanel, ~1,5 GB Chatwoot (crece con las clínicas),
  ~2 GB de margen, y 1,5 GB por n8n de clínica (tope de 2.4) más ~0,1 GB de
  su base (DEV cuenta como uno más) → entran ~5 clínicas más DEV, contando
  cada n8n en su tope. Pasar a KVM 8 al llegar a 5 clínicas, o antes si la
  memoria usada pasa del 80 % de forma sostenida.
- **Además**:
  - solo los puertos 80 y 443 abiertos, más el de Easypanel restringido;
  - snapshots automáticos de Hostinger activados;
  - contraseña fuerte y 2FA en Hostinger y en Easypanel.
- **Verificar**:
  - `https://panel.<DOMINIO>` abre con candado;
  - un escaneo de puertos desde afuera solo muestra el 80 y el 443.

### 1.3 Postgres interno de los n8n
- [ ] **Qué**: un servicio Postgres en Easypanel donde cada n8n guarda sus
  workflows, credenciales y ejecuciones (no los turnos, que van en Supabase).
- **Dónde**: Easypanel → servicio Postgres.
- **Valores**: una base y un usuario por instancia (`n8n_<clinica>`). Se
  crean en la parte 2.
- **Verificar**: el servicio está "running" y acepta conexiones desde la red
  interna.

### 1.4 Redis
- [ ] **Qué**: el servicio Redis compartido (buffer de mensajes).
- **Dónde**: Easypanel → servicio Redis, con contraseña.
- **Valores**: cada clínica usa su propia base numerada (0, 1, 2…). La
  numeración se anota en la ficha de cada clínica. **Nunca** dos clínicas en
  la misma base.
- **Verificar**: `redis-cli -a <pass> -n 1 PING` responde `PONG`.

### 1.5 Chatwoot
- [ ] **Qué**: instalar Chatwoot (web + sidekiq + su base + su Redis).
- **Dónde**: Easypanel → plantilla de Chatwoot.
- **Valores**:
  - `ENABLE_ACCOUNT_SIGNUP=false`;
  - dominio `chat.<DOMINIO>`;
  - una versión que firme los webhooks (`pase-a-produccion.md`, decisión 8).
- **Además**: crear el superadministrador (Dueño) con 2FA.
- **Verificar**:
  - entrar con 2FA;
  - intentar registrarse desde afuera da error.

### 1.6 Google Workspace + cuenta de servicio
- [ ] **Qué**: Workspace del producto, una unidad compartida y una cuenta de
  servicio con su llave JSON.
- **Dónde**: admin.google.com y console.cloud.google.com.
- **Valores**: APIs de Calendar, Sheets y Drive habilitadas. La llave JSON se
  guarda en el gestor de contraseñas, **nunca** en el repo.
- **Verificar**: con la llave, una llamada de prueba lista los calendarios
  sin error ⚠ (se define el método la primera vez).

### 1.7 Organización de Supabase
- [ ] **Qué**: la organización del producto en plan Pro.
- **Dónde**: supabase.com.
- **Valores**:
  - plan Pro;
  - 2FA para los miembros;
  - región por defecto São Paulo (`sa-east-1`).

  Los proyectos de cada clínica se crean en la parte 2.
- **Verificar**: la organización aparece como Pro en la facturación.

### 1.8 Integrador de WhatsApp
- [ ] **Qué**: la cuenta del producto en el integrador, el Meta Business del
  producto y el número de prueba.
- **Dónde**: `today's plan/integrador-whatsapp.md`, `## Próximos pasos`.
- **Verificar**: un mensaje al número de prueba llega a una bandeja de
  prueba de Chatwoot.

### 1.9 OpenAI
- [ ] **Qué**: la organización con un **proyecto por clínica**, que se crea en
  la parte 2. Así cada clínica tiene su clave, su consumo visible y su tope.
- **Valores**: tope de gasto mensual por proyecto, con alerta.
- **Verificar**: la página de límites muestra el tope.

### 1.10 Telegram
- [ ] **Qué**: el bot de avisos de error y el chat de Dueño
  (`<TELEGRAM_CHAT_ID>`).
- **Verificar**: un mensaje de prueba con el token llega al chat.

**Quién resuelve cada aviso (decidido 2026-10-13).** Todos los avisos de
todas las clínicas llegan a Dueño, nunca a la clínica. La clínica no toca la
base ni la planilla: la planilla solo muestra, el sistema la reescribe. El
soporte técnico va dentro del abono. Lo único que se le puede pedir a la
clínica es algo de WhatsApp, nunca algo técnico.

| Aviso | Qué pasó | Quién hace qué |
|---|---|---|
| "nunca le escribió al asistente" (`Avisar a dentistas del consultorio`) | Un dentista no tiene conversación en Chatwoot | Dueño le pide a la clínica que ese dentista le mande "hola" al asistente, una vez. Se evita con el paso 5 de `guia-instalacion-cliente.md` |
| "falló el envío por Chatwoot" (mismo workflow) | Chatwoot caído o conversación borrada | Una vez: nada, el aviso de críticos se reintenta solo. Si se repite: Dueño revisa Chatwoot |
| "⚠️ Error en workflow…" (`Notificación de error`) | Un workflow se rompió | Dueño. La clínica no tiene forma de arreglarlo |
| Falló el armado de la lista de compra | Error en el cron `Generar lista de compra` | Dueño: pone `consultorios.lista_enviada_para` en NULL y corre el cron a mano (`Archivo/Stock/planes/2026-10-15-lista-y-criticos.md`, decisión 13) |

- **Al instalar cada clínica**: los avisos de `Avisar a dentistas del
  consultorio` empiezan con `[<nombre corto de la clínica>]`. Cambiarlo en
  sus dos nodos de Telegram. `Notificación de error` todavía no lleva el
  nombre: hoy la clínica se reconoce solo por el link de la ejecución (el
  host de su n8n). Sumarle `[<nombre corto>]` antes de la segunda clínica.

### 1.11 Monitor externo
- [ ] **Qué**: UptimeRobot o similar, contra Chatwoot y contra el
  `/healthz` de cada n8n (se agrega uno por clínica en la parte 2).
- **Verificar**: apagar un servicio de prueba dispara el aviso.

### 1.12 Backups del servidor
- [ ] **Qué**:
  - base de Chatwoot: un dump diario fuera del VPS;
  - Postgres interno de los n8n: un dump diario fuera del VPS;
  - workflows: un export diario a git, desde DEV;
  - claves de cifrado de n8n: en el gestor de contraseñas (una por
    instancia).
- **Verificar**: restaurar el dump de Chatwoot en una base de prueba funciona.

### 1.13 DEV
- [ ] **Qué**: el n8n de DEV, con un proyecto Supabase de prueba (free) y una
  bandeja de prueba en Chatwoot apuntando a DEV. Se arma igual que una
  clínica (parte 2), con datos ficticios.
- **Además**: es la **única** instancia con escritura por MCP
  (`n8n-nativo`). Las de producción quedan de solo lectura.
- **Verificar**: `python scripts/probar.py paciente "hola"` contra DEV
  responde.

---

## Parte 2 — Alta de una clínica (se repite con cada una)

Lo que hace la clínica está en la guía del cliente (C1-C7). Lo que tarda de
su lado (línea, llamada, datos, contrato) arranca el día 1, en paralelo con
lo técnico. Por eso el paso 2.0 se hace antes que todo.

**Línea de tiempo del alta** (~2 semanas):

| Día | Técnico | Cliente (guía del cliente) | Juntos |
|---|---|---|---|
| 0 | 2.0: mandar la guía y el cuestionario, abrir la ficha, agendar la llamada | recibe la guía | |
| 1-2 | 2.1 (con lo que vaya llegando), 2.2-2.7 | C1 línea, C3 datos, C4 contrato | C2 llamada (2.9) |
| 2-5 | 2.8, 2.10; seguir nombre y plantillas en Meta (2.9) | C3 termina; C5 acepta invitaciones e instala la app | |
| ~6 | 2.11 y 2.12 (**solo con C4 firmado**) | | |
| 7-10 | | | 2.13 días de prueba (C6) |
| salida | | C7 avisa a los pacientes | |

**Candado del contrato:** sin C4 firmado no se cargan datos reales de la
clínica (2.11) ni se activa nada (2.12).

### 2.0 Arrancar el alta
- [ ] **Qué**:
  - copiar `guia-instalacion-cliente.md`, completar sus marcadores
    (`{{NOMBRE_CLINICA}}`, `{{CONTACTO_SOPORTE}}`, `{{FECHA_SALIDA}}`) y
    mandarla junto con el cuestionario y el contrato (pieza 0.7);
  - agendar la llamada de C2;
  - copiar la ficha vacía (2.1) para ir completándola.
- **Verificar**: la clínica confirmó que recibió la guía y hay fecha para la
  llamada.

### 2.1 Ficha de la clínica
- [ ] **Qué**: copiar `config/datos-clinica.example.md` a la ficha de esta
  clínica y completarla, incluida la sección "Instancia" (nombre corto,
  número de base de Redis, subdominio, zona horaria, idioma).
- **Espera al cliente**: C3 (datos de la clínica y de cada dentista). Se
  completa con lo que vaya llegando; no frena 2.2-2.7.
- **Verificar**: no queda ningún valor vacío en la ficha.

### 2.2 Proyecto Supabase de la clínica
- [ ] **Qué**: un proyecto nuevo con el esquema base.
- **Dónde**: supabase.com → la organización → New project (São Paulo).
- **Pasos**:
  1. Crear el proyecto y guardar la contraseña de la base en el gestor.
  2. SQL Editor → correr `config/esquema-base.sql` (pieza 0.1), siguiendo
     las instrucciones de su encabezado: antes, cambiar `CAMBIAR-ESTA-CLAVE`
     por la contraseña de `n8n_app` (va al gestor) y, si la clínica no está en
     Argentina, la zona horaria marcada con `⚠ ZONA`. Crea las tablas, las
     vistas, el trigger del historial, RLS y el rol `n8n_app`.
  3. Correr la verificación del final del archivo.
  4. Instalar `claude_pruebas` y el "modo producción"
     (`today's plan/pruebas-automaticas.md`, "Instalación" y "Modo
     producción").
  5. Restringir el acceso a la IP del VPS.
  6. Correr los "advisors" de seguridad.
- **Verificar**:
  - `list_tables` muestra las mismas tablas que DEV;
  - los advisors no muestran errores;
  - RLS está activo en todas las tablas.

### 2.3 Base y usuario en el Postgres interno
- [ ] **Qué**: crear la base `n8n_<clinica>` y su usuario en el Postgres de
  1.3.
- **Verificar**: conectarse con ese usuario solo ve su base.

### 2.4 Contenedor n8n de la clínica
- [ ] **Qué**: un servicio App nuevo en Easypanel.
- **Valores**:
  - **Imagen**: la misma versión fija que DEV (nunca `latest`).
  - **Variables de entorno**:
    - `N8N_ENCRYPTION_KEY`: nueva, al azar; guardarla en el gestor **antes**
      de arrancar.
    - `DB_TYPE=postgresdb` y `DB_POSTGRESDB_*`: los datos de 2.3.
    - `N8N_HOST`, `WEBHOOK_URL`, `N8N_PROTOCOL=https`: el subdominio
      `<clinica>.n8n.<DOMINIO>`.
    - `GENERIC_TIMEZONE` y `TZ`: la zona de la clínica (ej.
      `America/Argentina/Buenos_Aires`, `America/Sao_Paulo`).
    - `NODE_FUNCTION_ALLOW_BUILTIN=crypto`.
    - `EXECUTIONS_DATA_PRUNE=true` y `EXECUTIONS_DATA_MAX_AGE=384` (va en
      **horas**: 384 = 16 días; decidido por Dueño el 2026-10-03, con margen
      sobre las ~2 semanas en que una clínica suele avisar de un problema).
  - **Límite de memoria** del contenedor: **1,5 GB** (medición del
    2026-10-03 en 1.2: el n8n actual usa ~0,8 GB en reposo; el tope deja
    lugar a los picos de los agentes y evita que una clínica trabada tire a
    las demás). Si un n8n se reinicia por falta de memoria, subirlo a 2 GB.
  - **Dominio**: `<clinica>.n8n.<DOMINIO>`.
- **Además**: crear el usuario dueño con 2FA. Sin MCP de escritura.
- **Verificar**:
  - el subdominio abre n8n con candado;
  - Settings muestra la zona horaria correcta.

### 2.5 Credenciales
- [ ] **Qué**: cargar las credenciales con los **mismos IDs** que esperan los
  workflows.
- **Cómo**:
  1. Copiar `config/credenciales-plantilla.json` (pieza 0.2) **fuera del
     repo** (nunca se completa dentro: tendría claves reales) y reemplazar
     cada `<MARCADOR>` con los valores de esta clínica. No cambiar `id`,
     `name` ni `type`: es lo que buscan los workflows.
     - `Postgres account` → el Supabase de 2.2 con `n8n_app`: host del
       pooler (Supabase → Connect), usuario `n8n_app.<SUPABASE_PROJECT_REF>`
       y la clave del gestor. `ssl` y `port`: copiar los de la credencial de
       DEV ⚠ (se fijan en la plantilla la primera vez).
     - `Redis account` → el Redis de 1.4; `database` es el número de base de
       la ficha, **sin comillas**.
     - `OpenAI Agente rosario` → la clave del proyecto de OpenAI de esta
       clínica.
     - Las tres `Header Auth` → tokens de la cuenta de Chatwoot de esta
       clínica (2.8): `Agent Bot` = el token del agent bot (manda los
       mensajes); `chatwoot admin` = el token de un usuario administrador
       (busca contactos y conversaciones); `descargar audio` = el header y el
       token que use la de DEV ⚠ (se fija en la plantilla la primera vez).
     - `Aviso de errores` → el token del bot de Telegram.
     - Las dos `Firma Chatwoot` (`Recepción` y `Devolver charla`) → el
       secreto que muestra Chatwoot (2.8, Integraciones → Webhooks) para el
       webhook de `Recepción anterior` y para el de `Devolver charla al bot`,
       cada uno en su credencial (son distintos).
     - Las dos de Google: mientras no esté la pieza 0.2b, son OAuth: el
       client ID y secret van acá y, después de importar, hay que abrir
       cada una en n8n y tocar "Sign in with Google". Con la 0.2b hecha,
       va una sola `googleApi` con la llave de la cuenta de servicio (1.6).
  2. Importar con la CLI de n8n desde la terminal del contenedor ⚠
     (`n8n import:credentials --input=<archivo>`). Los valores van
     sin encriptar y la CLI debería encriptarlos con la llave de esta
     instancia al importar (se comprueba en el simulacro).
  3. **Borrar** el archivo con valores reales del contenedor y de la
     notebook.
- **Verificar**: en n8n → Credentials están las 9 (o 8 con la 0.2b) y cada
  una pasa su "Test".

### 2.6 Workflows
- [ ] **Qué**: importar el paquete de workflows de DEV (pieza 0.3),
  conservando los IDs.
- **Cómo**:
  1. En la notebook, con la ficha de esta clínica completa (2.1):
     `python scripts/exportar_workflows.py --destino <ficha de la clínica>`.
  2. Leer el `_informe.md` de la carpeta que deja. Tiene que decir "Nada."
     en "Llaman a workflows que no están en el paquete" y en "Credenciales
     que no están en la plantilla". Lo de "Valores de esta clínica que
     quedaron" se resuelve así: los prompts se pisan en 2.7; lo que quede se
     completa en la ficha de destino y se vuelve a correr. La cuenta de
     Chatwoot de las URLs (`/accounts/<n>/`) se cambia sola si las dos
     fichas tienen la fila "Cuenta de Chatwoot (id)"; si no, el informe dice
     qué número quedó.
  3. Copiar la carpeta al contenedor e importar con la CLI de n8n:
     `n8n import:workflow --separate --input=<carpeta>` ⚠. Entran todos
     apagados.
  4. Encender los que en DEV están encendidos (no los crons de Stock que
     siguen apagados) y **borrar** la carpeta del contenedor y de la
     notebook (tiene datos reales).
- **Verificar**:
  - `n8n_list_workflows` contra esta instancia muestra los mismos IDs que DEV;
  - ningún nodo pide credencial ("credential not found").

### 2.7 Prompts
- [ ] **Qué**: armar los prompts con los datos de esta clínica y pegarlos.
- **Cómo**: `python scripts/armar-prompt.py "<prompt>.md"` con la ficha de
  esta clínica. Pegar el resultado en el `systemMessage` de cada agente.
  Idioma: si la clínica es de Brasil, el interruptor de
  `today's plan/idioma-portugues-switch.md`.
- **Verificar**: ningún prompt de esta instancia contiene `{{`.

### 2.8 Chatwoot: cuenta, bandeja y bot
- [ ] **Qué**:
  - la cuenta de la clínica;
  - su bandeja de WhatsApp (conectada al número del integrador);
  - el Agent Bot apuntando a **su** n8n;
  - el webhook con secreto;
  - los dentistas como agentes de **esa** cuenta;
  - el `chatwoot_agent_id` de cada dentista en `clientes`, cuando acepta la
    invitación. Así la charla que el bot deriva se le asigna a él. Se saca
    asignándole una charla de prueba y leyendo
    `body.conversation.meta.assignee.id` en la ejecución de la Recepción. Sin
    ese dato, el aviso igual sale por WhatsApp y llega un Telegram;
  - el webhook de "Resolver" de la cuenta: Ajustes → Integraciones →
    Webhooks, con la URL de producción de `Devolver charla al bot` y solo el
    evento "Conversation Status Changed";
  - la credencial de Chatwoot de n8n con el token de un **usuario admin
    propio del sistema**, no el de una persona. Chatwoot firma las
    asignaciones y los "Resolver" automáticos con ese usuario (en la clínica
    actual quedaron firmados por Dueño).
- **Valores**: URL del webhook =
  `https://<clinica>.n8n.<DOMINIO>/webhook/<WEBHOOK_PATH>`.
- **Espera al cliente**: C3 (emails de los dentistas, para invitarlos) y C5
  (cada dentista acepta la invitación e instala la app). Al mandar las
  invitaciones, avisarle a la clínica que siga con C5.
- **Verificar**:
  - la prueba de Chatwoot por bandeja (pieza 0.4) da 100 %: cada mensaje cae
    en la cuenta correcta y en ninguna otra;
  - un dentista de esta clínica no ve ninguna otra cuenta.

### 2.9 Número y plantillas
- [ ] **Qué**:
  - conectar el número de la clínica al integrador (llamada de 15 minutos);
  - nombre visible aprobado;
  - plantillas aprobadas por Meta.
- **Dónde**: `integrador-whatsapp.md`.
- **Espera al cliente**: C1 (la línea nueva) y C2 (la llamada, que es la
  conexión del número). El nombre y las plantillas los seguimos nosotros.
- **Verificar**: Meta muestra el nombre y las plantillas como aprobados.

### 2.10 Google: calendarios y planilla
- [ ] **Qué**:
  - con la cuenta de servicio, crear un calendario por dentista (o el
    compartido) y la planilla de stock en la unidad compartida;
  - compartirlos con los emails de los dentistas.
- **Valores**: los IDs van a la ficha (`<GCAL_ID_n>`, `<SHEET_ID_STOCK>`) y a
  la base (2.11).
- **Espera al cliente**: C3 (un email de Google por dentista) y C5 (cada
  dentista acepta el calendario compartido).
- **Verificar**: un turno de prueba aparece en el calendario correcto.

### 2.11 Datos de la clínica en la base
- [ ] **Qué**: cargar con `db.py` o con el SQL Editor:
  - `consultorios`;
  - dentistas (teléfono, calendario);
  - horarios (B4), en `horarios_atencion`: una fila por franja, con el día
    en formato ISO (1 = lunes … 7 = domingo). Si un dentista corta al
    mediodía, dos filas ese día. Ejemplo, lunes de 9 a 13 y de 14 a 19:
    `insert into horarios_atencion (dentista_id, dia_semana, hora_inicio,
    hora_fin) values (<id>, 1, '09:00', '13:00'), (<id>, 1, '14:00',
    '19:00');`. Un dentista que no atiende pacientes (o el de prueba) va
    con `clientes.mostrar_a_pacientes = false`. Sin filas, el bot no le
    ofrece turnos a ese dentista;
  - tratamientos;
  - insumos y stock inicial (el conteo lo hace la clínica, decisión de
    Dueño del 12/10);
  - precios (C2), en `precios_tratamientos`: una fila por tratamiento con
    `dentista_id` vacío y una por dentista solo donde cambia; en pesos, sin
    centavos; `tipo` = `fijo` o `desde`. Con el SQL Editor: después del
    "Modo producción" `claude_pruebas` ya no puede escribir precios
    (`Archivo/cerebro del agente/planes/2026-10-18-precios.md`, decisión 8). Sin filas, el bot
    deriva las preguntas de precio.
- **Espera al cliente**: C3 (datos y conteo de insumos) y **C4 firmado**
  (candado: sin contrato no se carga nada real).
- **Verificar**: "¿qué días atienden?" y "¿qué horarios hay el lunes?" por
  `probar.py` responden con los horarios reales, y "¿cuánto sale una limpieza?" responde el precio
  cargado.

### 2.12 Activar y probar
- [ ] **Qué**:
  1. Publicar los workflows.
  2. Prender los crons.
  3. Sumar el `/healthz` al monitor (1.11).
  4. Fijar el `errorWorkflow`.
- **Espera al cliente**: C4 firmado.
- **Pruebas**:
  - `pruebas/casos.md` completo contra esta instancia;
  - 1 mensaje real por WhatsApp;
  - un error forzado en un cron hace llegar el aviso a Telegram.
- **Limpieza**: borrar con `db.py` los turnos y conversaciones de prueba.
- **Verificar**: casos en ✅ y el aviso de error llegó.

### 2.13 Entrega
- [ ] **Qué**: unos días de prueba con los dentistas (app de Chatwoot
  instalada, derivación probada) antes de avisarles a los pacientes.
- **Espera al cliente**: C5 (app instalada), C6 (días de prueba) y, al final,
  C7 (la clínica publica el aviso a los pacientes cuando quiere, con el texto
  modelo de la guía).
- **Verificar**: cada dentista contestó una derivación de prueba desde la
  app.

---

## Parte 3 — Cambios en una clínica que ya está andando

### 3.1 Entra un dentista nuevo

> Tema 11 de `ideas-de-reuniones.md` (25/10, sin probar todavía). Los
> workflows buscan a los dentistas en la base (`clientes` con
> `rol = 'dentista'`), así que casi todo es cargar filas. La excepción es el
> prompt del Cerebro, que tiene a los dentistas escritos a mano: por eso hoy
> un dentista nuevo es además un **cambio de prompt** (tamaño M del ciclo) y
> necesita una prueba con crédito de OpenAI. Cómo sacar esa excepción:
> `ideas-de-reuniones.md`, tema 11.

- **Espera al cliente**: lo que pide "Después de la salida" de la guía del
  cliente: las preguntas B1-B7 del cuestionario para el dentista nuevo, C2 si
  cobra distinto que los demás y en qué consultorio atiende.
- **Orden**: el dentista se carga **apagado** (`mostrar_a_pacientes =
  false`) y se prende al final (paso 7). Si no, los pacientes ven sus
  horarios antes de que el Cerebro sepa quién es, y el bot no puede darles
  turno con él.

1. [ ] **Ficha**: sumarlo a `config/datos-clinica.local.md` con la letra que
   sigue (`Dentista E`, `F`…). Nunca se reusa la letra de un dentista que se
   fue.
2. [ ] **Google Calendar**: su calendario, compartido con su email de Google
   (B3), igual que en 2.10. El id va a la ficha como `<GCAL_ID_n>`.
3. [ ] **Chatwoot**: invitarlo como agente de la cuenta de la clínica (2.8).
   Cuando acepta, sacar su `chatwoot_agent_id` como dice 2.8. Puede quedar
   para después: sin ese dato, las derivaciones le llegan igual por WhatsApp
   y sale un Telegram.
4. [ ] **¿Ya existe su número?** Con `db.py` (lectura):
   `select id, rol from clientes where numero = '<numero>';`
   - Si le escribió alguna vez al bot como paciente, ya tiene una fila con
     `rol = 'cliente'`. El número no se puede repetir: se **actualiza** esa
     fila (paso 5 con `update`), no se crea otra.
   - ⚠ A confirmar la primera vez: que el Asesor no arranque con la memoria
     de sus charlas como paciente.
5. [ ] **Fila en `clientes`** (con `db.py` o el SQL Editor, como en 2.11):
   - `numero`: en el mismo formato que los dentistas que ya están cargados
     (copiarlo de una fila existente). La Recepción lo compara letra por
     letra: con otro formato, el bot lo trata como paciente;
   - `nombre` (B1) y `nombre_completo`;
   - `rol = 'dentista'`;
   - `google_calendar_id` (paso 2);
   - `consultorio_id`: el consultorio donde atiende. Con él le llegan las
     preguntas de insumos y la lista de compras;
   - `chatwoot_agent_id` (paso 3, si ya está);
   - `mostrar_a_pacientes = false` (se prende en el paso 7);
   - `aviso_cambios_horas`: 24 si no eligió otra cosa (0 = nunca, 9999 =
     siempre);
   - `idioma`: la columna es obligatoria, con `es-AR` por defecto y solo
     admite `es-AR` o `pt-BR`. Los avisos al dentista (cambios de turno,
     derivaciones, stock) salen en el idioma de **su** fila: si el
     dentista nuevo es de Brasil, cargar `pt-BR`; si no, dejar el
     defecto.
   Anotar el `id` que le tocó: va al prompt.
6. [ ] **Horarios y precios**:
   - `horarios_atencion` (B4), una fila por franja, como en 2.11. Sin filas,
     el bot nunca le ofrece turnos;
   - `precios_tratamientos` solo donde cobra distinto (C2); si no, usa el
     precio general;
   - `obras_sociales`: si la clínica dijo que las obras sociales cambian
     según el dentista (A7 del cuestionario; la columna es
     `obras_sociales.dentista_id`, y `NULL` significa "todos"), el dentista
     nuevo necesita **sus propias filas**, una por cada obra social que
     toma, con su `id` en `dentista_id` (diseño en `obra-social.md`,
     decisión 2). Sin ellas, esas obras sociales no figuran como aceptadas
     para él. Si la lista es la misma para todos (filas con `dentista_id`
     `NULL`), no hay nada que cargar.
7. [ ] **Prompt del Cerebro**, siguiendo el ciclo como cambio de prompt. Los
   datos de los dentistas no viven en el `systemMessage` del nodo `AI Agent`
   sino en el nodo Code `Preparar entrada`, que se los pasa por idioma
   (`L.datos` y `L.tablas`; ver `nodos/2-Paciente/Cerebro del agente/15-ai-agent.md`
   y `06-preparar-entrada.md`). Son estos lugares:
   - **Nodo `Preparar entrada`, objeto `I18N`, copia `es-AR`**:
     - `datos` → la línea "Dentistas:";
     - `tablas` → la tabla de dentistas, con el `id` del paso 5;
     - `tablas` → las restricciones por tratamiento (B6): en qué columna
       va para cada tratamiento que no hacen todos;
   - **Nodo `Preparar entrada`, objeto `I18N`, copia `pt-BR`**: lo mismo,
     traducido: `datos` → la línea "Dentistas:"; `tablas` → "Tabela de
     dentistas" y "Restrições por tratamento". Se hace aunque hoy no haya
     pacientes en portugués: si no, esa copia queda con la lista vieja;
   - `prompt de agentes/cerebro/prompt-cerebro.md` (copia de referencia,
     `## Datos de la clínica` y `## Tablas de referencia`): se actualiza en
     el mismo cambio para que no quede vieja;
   - `### 2. Agendar un turno`, paso 1 (en el `systemMessage` de `AI Agent`
     y en `prompt-cerebro.md`): "son los 4" y quiénes hacen conductos;
   - `### 6. Info general sin herramienta`, paso 5 (ídem): la lista de
     dentistas y su especialidad (B5).

   ⚠ `scripts/armar-prompt.py` reemplaza "Dentista A" a "Dentista D" por los
   nombres reales de la ficha (resuelto el 26/10: `reduccion-tokens-openai.md`,
   `#### Escalón 5`, bloque `**Hallazgo aparte**`), pero **solo esas cuatro
   letras**: la expresión que usa busca `Dentista [A-D]`. Para un "Dentista
   E" o siguientes no reemplaza nada ni avisa que quedó sin valor (el
   aviso final también busca solo `[A-D]`): esos nombres se completan a
   mano antes de pegar y se busca con un grep `Dentista [E-Z]` que no
   haya quedado ninguno. Los textos del nodo `Preparar entrada` no pasan por
   `armar-prompt.py`: se escriben en el nodo ya con los nombres reales. El
   Asesor, la Renegociación y Stock no nombran dentistas: no se tocan.

   Nota: `AI Agent(reintento)` tiene su propia copia del `systemMessage`
   (desactualizada respecto del principal), con su propia línea
   "Dentistas:". Esa cadena (nodos 25-31, verificación de grounding) está
   desconectada de la rama principal y nunca se ejecuta (ver
   `nodos/2-Paciente/Cerebro del agente/29-ai-agent-reintento.md`), así que
   no hay que tocarla para que el dentista nuevo ande. Si algún día se
   reconecta, hay que actualizarla.

   Con el prompt publicado: `mostrar_a_pacientes = true`.
8. [ ] **Aviso a la clínica**: que el dentista acepte el calendario y la
   invitación de Chatwoot, instale la app y le mande un "hola" al número del
   asistente, igual que el paso 5 de la guía del cliente.

- **Verificar**:
  - desde el WhatsApp del dentista nuevo, "¿qué turnos tengo mañana?" lo
    contesta el Asesor (o sea, lo reconoció como dentista);
  - por `probar.py`, como paciente: "¿qué dentistas hay?" lo nombra; sacar un
    turno con él aparece en **su** calendario; pedirle un tratamiento que no
    hace ofrece a los que sí lo hacen;
  - "¿cuánto sale…?" con él da su precio, si cargó uno propio;
  - **Limpieza**: borrar con `db.py` el turno de prueba.

### 3.2 Se va un dentista

> Sin diseñar (25/10). Antes de hacerlo por primera vez hay que decidir con
> la clínica qué pasa con sus turnos futuros.

Lo que ya se sabe:
- **No se borra su fila**: los turnos, el historial y los movimientos de
  stock la nombran.
- **Hay que cortarle el acceso**: mientras su número esté en `clientes` con
  `rol = 'dentista'`, el bot lo sigue tratando como dentista. Puede ver y
  cambiar su agenda y le siguen llegando los avisos y las derivaciones.
- `mostrar_a_pacientes = false` lo saca de los horarios que ven los
  pacientes, pero no de lo anterior.
- Sus turnos futuros: bloquear su agenda desde la fecha de salida dispara la
  renegociación con cada paciente (plan archivado
  `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`). Falta
  ver si la renegociación le ofrece a esos pacientes otro dentista.
- El prompt del Cerebro se cambia igual que en 3.1, paso 7, pero sacándolo.

## Mantenimiento (cada vez que cambia algo)

- **Todo cambio nace en DEV.** Nunca se edita una instancia de producción
  directo, ni siquiera "por urgencia".
- **Publicar** (desde la clínica 3, con la pieza 0.5): canario en una
  instancia, esperar 24 h y después el resto. Cada instancia guarda su número
  de versión; una consulta diaria avisa si alguna quedó atrás.
- **Cambios en la base**: por script en todos los proyectos, con registro por
  proyecto; si uno falla, se frena.
- **Actualizar n8n**: la misma versión en todas, primero en DEV y en el
  canario.
- **Vigilar las piezas compartidas**: pagos (Supabase, OpenAI, integrador,
  Hostinger), RAM del VPS y estado de la cuenta del integrador.

## Señales para volver atrás

Si pasa alguna de las señales de la decisión 1 de `pase-a-produccion.md`, se
frena el alta de clínicas nuevas y se replanifica con la decisión 9 ("A
endurecida"):
- la licencia dice que no;
- publicar a todas lleva más de medio día;
- aparece una copia desfasada;
- no entra en la RAM.

## Historial de cambios
- 2026-10-03: borrador inicial, todavía sin usar.
- 2026-10-12: se separa en dos guías. Lo de la clínica pasa a
  `guia-instalacion-cliente.md` (C1-C7). Acá se suman la pieza 0.7, la línea
  de tiempo del alta, el paso 2.0, el candado del contrato y las líneas
  "Espera al cliente". Decisiones de Dueño: el stock inicial lo cuenta la
  clínica, el aviso a pacientes lo publica la clínica con nuestro texto y los
  emails de los dentistas son de Google.
- 2026-10-25: parte 3 (tema 11 de `ideas-de-reuniones.md`): 3.1 alta de un
  dentista en una clínica que ya anda, y 3.2 baja, con lo que falta decidir.
