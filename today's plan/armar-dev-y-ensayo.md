> **Tamaño:** L · **Construye:** Dueño en los paneles (Hostinger, Easypanel,
> Supabase, Chatwoot, Google, OpenAI), guiado paso a paso por Claude; Claude
> hace los 2 cambios chicos de scripts y arma la semilla · **Etapa actual:**
> 2. Construir: bloque 2 ✅ (25/10, Claude; Codex validó). **EN PAUSA
> (Dueño, 25/10) hasta poco antes de la salida**: el bloque 0 (comprar el KVM
> 4) no se hace todavía (ver `## Próximos pasos`, paso 3)
> - [x] 1 Planificar (OK Dueño 2026-10-25)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** ninguno se edita. Se **importa** en la clínica de
> ensayo el paquete de `exportar_workflows.py` (la versión publicada de cada
> workflow de DEV, mismos IDs); DEV no se toca.
> **Requisito de la salida** (decisión 13 de `actualizar-clinicas.md`): la
> clínica actual no sale sin esto terminado.

# Armar DEV y la clínica de ensayo

## Contexto

Paso 3 de `actualizar-clinicas.md` (`## Próximos pasos`). Dueño decidió el
25/10 que la clínica actual no sale a producción sin **DEV** (donde se
construye y se prueba todo) y una **clínica de ensayo** (una clínica
inventada, montada igual que una real, donde cada cambio pasa antes de llegar
a la clínica actual). La salida se corre unos días si hace falta.

Cómo está todo hoy (25/10, dicho por Dueño):
- **Un solo VPS de Hostinger de 4 GB** con Easypanel: n8n (SQLite), Chatwoot
  4.18, Evolution API y Redis. Esta semana se le hizo la etapa A de seguridad
  (`defensa-de-seguridad.md`, `## Etapa A — avance`).
- **Sin dominio propio**: se usan las direcciones de `easypanel.host`.
- **Supabase**: un proyecto en la nube, plan Free, con datos de prueba. No
  hay organización Pro.
- **Sin cuenta en el integrador de WhatsApp.**

Los planes anteriores (`manual-instalacion.md`; decisiones 1, 6 y 7 de
`pase-a-produccion.md`) suponían un VPS nuevo de 16 GB con todo adentro,
DEV incluido, y `estrategia-entornos-dev-prod.md` describe un DEV clonado en
el VPS viejo con la base compartida. Las dos cosas cambian con la decisión 1.

## Alcance

**Entra:**
- comprar el dominio y el VPS nuevo;
- montar el servidor nuevo con la parte 1 del manual (lo que hace falta para
  el ensayo y, después, para la actual);
- dejar el VPS de hoy como DEV, sin moverlo;
- dar de alta la clínica de ensayo con la parte 2 del manual, con datos
  inventados, y probarla entera;
- los 2 cambios chicos de scripts (decisión 9) y la semilla del ensayo
  (decisión 11);
- corregir el manual, `estrategia-entornos-dev-prod.md` y lo que los nombre.

**No entra:**
- **el alta de la clínica actual** (después, con la parte 2 del manual y la
  organización Pro de Supabase; necesita el integrador, el contrato y los
  datos del cuestionario);
- **el integrador de WhatsApp**, que sigue su plan
  (`integrador-whatsapp.md`). Ojo: **es lo que más puede atrasar la salida**
  (Meta tarda días en aprobar nombre y plantillas); conviene arrancarlo en
  paralelo;
- Google Workspace y la cuenta de servicio (1.6 y pieza 0.2b): el ensayo usa
  las credenciales OAuth de hoy;
- `armar-prompt.py --ficha` y el resto del cambio 4 de `actualizar-clinicas.md`
  (decisión 9);
- los scripts de publicación (tanda B de `actualizar-clinicas.md`);
- el paso B de la firma del webhook ("bloquear"; decisión 13);
- probar el método a mano DEV → ensayo → actual (paso 5 de
  `actualizar-clinicas.md`): va inmediatamente después de este plan.

## Decisiones (con el porqué)

### 1. Dos servidores: el de hoy es DEV, el nuevo es solo producción

**Decisión (Dueño, 25/10, opción C):**
- **El VPS de 4 GB de hoy queda como DEV tal cual**: su n8n, su Chatwoot (con
  la bandeja `Pruebas Claude`), Evolution y Redis. No se agranda, no se
  migra, no se pasa a Postgres. Sigue siendo la única instancia donde Claude
  y Codex escriben (`n8n-nativo`).
- **Un VPS nuevo, Hostinger KVM 4 (16 GB), solo para producción**: la clínica
  de ensayo y, después, la clínica actual y las que vengan. Con su Chatwoot
  propio, su Redis, el Postgres interno de los n8n y **sin Evolution**.

**Por qué:**
- Si DEV y la clínica real viven en la misma máquina, un error de DEV (disco
  lleno, una actualización de Easypanel que sale mal, una limpieza de Docker)
  tira también a los pacientes. Limitar la memoria por servicio no alcanza:
  el disco, Docker y Easypanel siguen siendo uno solo.
- Con un Chatwoot por servidor, las charlas de prueba nunca quedan en la
  misma base que las de pacientes.
- DEV no se mueve: sus workflows siguen con sus IDs y su seguridad de esta
  semana, sin el riesgo de un export/import.
- Si se armaba todo junto y se separaba "más adelante", habría que mudar la
  clínica con pacientes reales adentro: la peor mudanza posible.
- Montar el servidor nuevo de cero es la primera vez que se usa la parte 1 del
  manual; lo que se corrija ahí sirve para siempre.
- Costo: pagar los dos VPS mientras exista DEV.

### 2. Dominio propio: requisito de la salida, se compra después

**Decisión (Dueño, 25/10):** el dominio es **requisito de la salida de la
clínica actual**, pero no se compra ahora: antes hay cosas que bloquean la
producción y son más importantes. Mientras tanto, el servidor nuevo usa las
direcciones que da Easypanel (`easypanel.host`): `<EASYPANEL_PANEL_HOST>`,
`<CHATWOOT_HOST_PROD>` y `<N8N_HOST_ENSAYO>` en este plan. **DEV sigue siempre con
las suyas**, también después del dominio.

**Antes del alta de la clínica actual** (paso "Pasar al dominio", abajo):
comprar `<DOMINIO>` y pasar el servidor nuevo a `panel.<DOMINIO>`,
`chat.<DOMINIO>` y `ensayo.n8n.<DOMINIO>` (manual, 1.1). La clínica actual
nace directamente con `<clinica>.n8n.<DOMINIO>`.

**Por qué:** las direcciones de `easypanel.host` llevan el código del
servidor; si el sistema se muda (está previsto pasar Chatwoot a su propio
servidor cerca de las 10 clínicas), cambian todas: webhooks, variables de
n8n, Google, el integrador y la app de Chatwoot de cada dentista. Con dominio
se cambia un solo dato. Además hace falta para Google Workspace y para la
página de privacidad que pide Meta. Para el ensayo no hace falta: no tiene
pacientes ni dentistas, y rehacer sus direcciones una vez es poco trabajo.
Lo que no se hace es sacar la clínica actual sin dominio, porque ahí el
cambio sería con pacientes usando el bot.

### 3. Qué piezas de la parte 1 se montan ahora y cuáles después

| Paso del manual | Ahora (para el ensayo) | Antes de la clínica actual |
|---|---|---|
| 1.1 Dominio y DNS | (direcciones de Easypanel) | ✅ (decisión 2) |
| 1.2 VPS + Easypanel, con la seguridad (decisión 4) | ✅ | |
| 1.3 Postgres interno de los n8n | ✅ | |
| 1.4 Redis | ✅ | |
| 1.5 Chatwoot | ✅ | |
| 1.10 Telegram | ✅ (se reusa el bot de hoy) | |
| 1.12 Backups | snapshot + backups de Hostinger + claves en Bitwarden | dumps diarios de Chatwoot y del Postgres interno fuera del VPS |
| 1.11 Monitor externo | | ✅ |
| 1.7 Supabase Pro | | ✅ |
| 1.9 OpenAI | proyecto `ensayo` | proyecto de la clínica |
| 1.6 Workspace, 1.8 integrador | | por sus planes |
| 1.13 DEV | se reescribe (decisión 1) | |

De la parte 2 no se hacen la 2.0 (no hay cliente), la 2.9 (no hay número) ni
la 2.13 (no hay dentistas reales). La 2.7 cambia (decisión 9).

**Por qué:** el ensayo tiene que estar montado igual que una clínica real,
pero no necesita lo que solo protege datos reales (dumps diarios, monitor) ni
lo que depende de trámites largos. Esas piezas quedan anotadas como requisito
del alta de la clínica actual.

### 4. La seguridad del servidor nuevo se hace al montarlo

Antes de instalar cualquier servicio se repite la etapa A de
`defensa-de-seguridad.md`: 2FA en Hostinger y Easypanel, SSH solo con clave
(la de la laptop), firewall de Hostinger con solo 22, 80 y 443, snapshot,
backups semanales. Chatwoot nace con `ENABLE_ACCOUNT_SIGNUP=false`, las claves
`ACTIVE_RECORD_ENCRYPTION_*` y 2FA. Cada clave nueva (n8n, Chatwoot, Postgres,
Redis, API de n8n) va a Bitwarden **antes** de arrancar el servicio.

**Por qué:** en el VPS de hoy la seguridad se hizo después, con todo andando,
y llevó varios días con cuidado. En una máquina vacía cuesta minutos y no hay
nada que romper.

### 5. Versiones fijas, iguales a DEV

El n8n del ensayo usa **la misma versión que DEV** (la de la pestaña "Fuente"
del n8n de DEV en Easypanel; se anota en la ficha del ensayo). Chatwoot, la
misma versión que el de DEV (4.18.0 al 22/10), nunca `latest`. Es también el
4c de seguridad para el servidor nuevo.

**Por qué:** si las versiones son distintas, una falla del ensayo puede venir
de la versión y no del cambio. La firma de los webhooks ya se probó con 4.18.

### 6. Supabase del ensayo: proyecto gratis nuevo, montado como uno real

- Un proyecto **Free** nuevo, en São Paulo, en la misma cuenta que el de
  DEV. DEV sigue con el de hoy. El plan gratis deja 2 proyectos andando a la
  vez; si el ensayo pasa una semana sin uso, Supabase lo pausa y hay que
  reactivarlo a mano.
- Se crea con `config/esquema-base.sql`, que ya trae las tablas de versión de
  la tanda A (construida, validada y aplicada en DEV). Es la primera corrida
  en un proyecto vacío: cumple la prueba A4 de `actualizar-clinicas.md`.
- Lleva `claude_pruebas` y el "modo producción" (manual, 2.2 paso 4).
- **Única diferencia con una real:** no se restringe a la IP del VPS (2.2
  paso 5), para que `db.py` conecte desde la notebook. Los datos son
  inventados.

**Por qué:** el ensayo tiene que fallar donde fallaría una real, así que se
arma con los mismos pasos. Lo de la IP es lo único que impediría probar desde
la notebook, y en una base sin datos reales no protege nada.

### 7. El ensayo se prueba por una bandeja de Chatwoot sin WhatsApp

Una bandeja tipo **API** en la cuenta del ensayo (la misma clase que `Pruebas
Claude`). Contactos con teléfonos falsos (`549` seguido de ceros). La prueba
de punta a punta por WhatsApp se suma cuando exista el número de prueba del
integrador.

**Por qué:** sin integrador, esperarlo frenaría todo. La bandeja API recorre
el mismo camino que un mensaje real desde Chatwoot hacia adentro (webhook
firmado, Recepción, buffer, agentes, respuesta por la API). Lo único que no
prueba es el tramo integrador → Chatwoot.

### 8. Datos del ensayo: inventados, en una ficha propia

- Ficha `config/datos-clinica-ensayo.local.md` (fuera de git por
  `config/*.local.md`), copiada de `datos-clinica.example.md`, con la sección
  "Instancia" completa. **Cada marcador que tiene valor en la ficha de DEV
  tiene valor en la del ensayo**, aunque sea inventado.
- Nombre corto `ensayo`; clínica, dirección y dentistas inventados; un
  calendario de Google de prueba nuevo por cada `<GCAL_ID_n>` y una planilla
  de stock de prueba nueva.
- Redis: base **1** (la 0 queda sin usar, para que una credencial mal cargada
  con el valor por defecto no caiga en la base de una clínica). La actual irá
  en la 2.
- OpenAI: proyecto nuevo `ensayo`, con su clave y un tope de US$10/mes.
- Google: las credenciales OAuth de hoy, con "Sign in with Google" en la
  cuenta de Dueño (hasta la pieza 0.2b). Se suman al cliente OAuth de Google
  Cloud las direcciones de vuelta del n8n del ensayo, sin sacar las de DEV.
- Telegram: el mismo chat de Dueño. Los avisos del ensayo se reconocen por el
  link a `<N8N_HOST_ENSAYO>`.

**Por qué:** con datos inventados no hay pacientes en el ensayo ni riesgo de
escribirle a un dentista real. Los IDs de calendarios y de la planilla están
escritos dentro de los nodos, así que tienen que existir y estar en la ficha
**antes** de exportar: después ya no se corrigen cargándolos en la base.

### 9. Prompts dentro del paquete; dos cambios chicos de scripts

- **Los prompts viajan dentro de los workflows exportados**, con los valores
  ya cambiados por los del ensayo. No se arman ni se pegan aparte: el
  `.md` local del Cerebro puede ir adelante de lo publicado (hoy trae lo de
  recuperar pacientes, que sigue en borrador) y mezclaría una combinación que
  nunca se probó. `armar-prompt.py --ficha` queda para la tanda B.
- Cambios de scripts (S, construye Claude, valida Codex):
  1. `probar.py --config <ruta>` y `db.py --config <ruta>`: leen **y
     escriben** (contactos, conversaciones) otro archivo con la misma forma
     que `pruebas.local.json`; para el ensayo,
     `config/pruebas-ensayo.local.json`. Si la ruta no existe o le falta un
     campo, cortan con error: nunca vuelven a DEV. Sin el parámetro, igual
     que hoy. En la tanda B, `--clinica` lo reemplaza.
  2. Sumar a `config/credenciales-plantilla.json` las dos Crypto de la firma
     (`Firma Chatwoot - Recepción` `LSvcoBkWWEryt73s`, `Firma Chatwoot -
     Devolver charla` `eptuKxzIs4jSwGB9`) con marcadores. Codex confirmó que
     son las únicas que faltan.

**Por qué:** lo publicado en DEV es por definición un conjunto que anda junto;
tomar los prompts de ahí es la única forma de que el ensayo reciba lo mismo
que DEV tiene en uso. Sin el 1, las pruebas solo apuntan a DEV o, peor,
escriben los contactos del ensayo en el archivo de DEV.

### 10. El paquete se exporta de DEV, con el origen comprobado y sin avisos

- Antes de exportar, Claude confirma (mostrando solo el host, nunca la
  clave) que `exportar_workflows.py` va a leer de DEV: no hay
  `N8N_API_URL`/`N8N_API_KEY` en el entorno y la entrada `n8n-mcp` de
  `~/.claude.json` apunta a DEV. Para leer el ensayo se usa una entrada
  aparte, `n8n-mcp-ensayo`, de solo lectura, que el script no mira.
- El `_informe.md` tiene que decir "Nada." en **todas** sus secciones
  (workflows llamados que faltan, credenciales que no están en la plantilla,
  marcadores sin valor en la ficha de destino, valores de DEV que quedaron y
  cuenta de Chatwoot de las URLs), salvo los nombres de recursos que ya admite
  `check_datos.py`. Si no, se corrige la ficha y se exporta de nuevo.
- El inventario del paquete se anota en el plan (cuántos workflows, cuáles
  publicados en DEV y cuáles salen en borrador). Al 25/10, según Codex: 50
  workflows en la tabla, 43 publicados y 7 sin versión publicada (entre ellos
  `Enviar recordatorios de turnos` y los crons de Stock).

**Por qué:** el script toma el origen de la configuración del MCP; si para
mirar el ensayo se repuntara esa entrada, la próxima exportación saldría del
ensayo sin que nadie lo note. Los avisos del informe no frenan el script, así
que el freno es la regla de "Nada.".

### 11. Semilla del ensayo con los mismos IDs que DEV

La base del ensayo se siembra con **los mismos IDs que usan los prompts y
`casos.md`**: dentistas 9-12 y 36, paciente 35, consultorio 1, tratamientos
1-9, insumos, recetas de consumo, horarios, precios y `recordatorios_config`
copiados de DEV, con nombres y teléfonos inventados en `clientes` y los
calendarios del ensayo. Claude la arma leyendo DEV con `db.py` (solo lectura)
en `config/semilla-ensayo.local.sql` (fuera de git) y Dueño la corre en el SQL
Editor del ensayo (el modo producción no le deja a `claude_pruebas` escribir
precios ni insumos). Los teléfonos de 35 y 36 son los falsos de
`pruebas-ensayo.local.json`; los de 9-12, `sin-numero-…` como en DEV.

**Por qué:** los prompts publicados nombran a los dentistas y tratamientos
por ID, y `casos.md` usa 35 y 36. Con los mismos IDs, la regresión corre en
el ensayo sin reescribir ningún caso; con IDs nuevos habría que traducir
todo y cada traducción es un lugar donde equivocarse.

### 12. Se importa todo apagado y se prende al final, en orden

Los workflows entran apagados. Recién con credenciales, Chatwoot, Google y la
semilla listos, se prenden **los mismos que están publicados en DEV**, en este
orden: `Notificación de error` → sub-workflows y agentes → entradas
(`Recepción anterior`, `Devolver charla al bot`) → crons, al final. Los que en
DEV no tienen versión publicada quedan apagados. Se fija el `errorWorkflow`
(2.12).

**Por qué:** un cron o una entrada prendidos antes de tiempo corren contra
una instalación a medias (por ejemplo, el vencimiento de renegociaciones con
la base vacía, o un mensaje que llega sin el bot configurado). Prender
primero el aviso de errores hace que cualquier falla del arranque llegue a
Telegram.

### 13. La firma del webhook queda en "solo mirar", como en DEV

En DEV el paso A de la firma está publicado (si la firma no da, avisa y
sigue). El ensayo lo recibe igual. Se acepta porque no tiene datos reales.
**El paso B ("bloquear") es requisito antes de la clínica actual**, y se
anota en `firma-webhook-entrada.md`.

**Por qué:** cambiar solo el ensayo lo haría distinto de DEV y dejaría de ser
un ensayo. El riesgo de un mensaje falso en una base inventada es nulo; en la
clínica actual no.

### 14. Chatwoot del ensayo: copia de cómo está DEV

Antes de crear la cuenta del ensayo, Dueño saca capturas de cómo está DEV:
Integraciones → Webhooks (de ahí sale la firma de `Recepción anterior` y
`Devolver charla al bot`, con sus eventos), Agent Bots y qué token usa cada
credencial `Header Auth`, y la configuración de la bandeja `Pruebas Claude`.
El ensayo se arma igual, cambiando solo las URLs al n8n del ensayo. Si el
paso 2.8 del manual dice otra cosa (por ejemplo, el Agent Bot conectado a la
bandeja), se corrige el manual. En la cuenta del ensayo, un único agente
humano (el usuario de Dueño en ese Chatwoot), cargado como
`chatwoot_agent_id` del dentista 36, y el usuario admin del sistema solo en
esa cuenta.

**Por qué:** lo que anda es lo que tiene DEV; el manual se escribió antes de
la firma y puede estar desfasado. Un webhook de más en la misma cuenta
mandaría cada mensaje dos veces.

### 15. Lo que se aprenda se corrige en los documentos que ya existen

Cada paso del manual que haya que improvisar se corrige en el mismo
`manual-instalacion.md`, al momento. `estrategia-entornos-dev-prod.md` se
reescribe entero (DEV en su propio VPS, sin base compartida, con su propia
clave; el "swap" y el webhook repuntado quedan solo como historia), y se
actualiza lo que lo nombra en `pase-a-produccion.md` y AGENTS.md. No se crea
otro documento.

**Por qué:** ya existen los documentos del tema; una copia nueva sería una
segunda fuente de verdad, y dejar secciones viejas (repuntar el webhook,
apagar DEV) es dejar instrucciones peligrosas vigentes.

## Encargo para el constructor

Con marcadores. Los valores reales van a la ficha del ensayo y a Bitwarden.
Dueño hace los pasos en los paneles; Claude lo guía de a un servicio por vez,
con pasos numerados (menú → botón), y verifica desde la notebook lo que se
pueda. Los comandos interactivos van en una PowerShell aparte.

### Bloque 0 — Compra y respaldo (Dueño)
1. (Sin dominio por ahora: decisión 2.)
2. Contratar el Hostinger KVM 4 con la imagen de Easypanel, en la región más
   cercana a São Paulo que ofrezca Hostinger.
3. Snapshot nuevo del VPS de DEV (el último es del 21/10).

### Bloque 1 — Servidor nuevo (manual, parte 1, decisión 3)
4. **Seguridad del VPS:** clave SSH de la laptop cargada y contraseña de SSH
   apagada; firewall de Hostinger con 22, 80, 443 **y el 3000 abierto solo
   para este primer acceso**; backups semanales; snapshot inicial.
5. **Easypanel por primera vez** por `http://<IP>:3000`: usuario con
   contraseña de Bitwarden y 2FA.
6. (Sin DNS por ahora: decisión 2.)
7. Easypanel por su dirección de `easypanel.host` con HTTPS
   (`<EASYPANEL_PANEL_HOST>`), como el de DEV; recién ahí **cerrar el 3000**
   en el firewall.
8. **1.3 Postgres interno** (contraseña en Bitwarden). Base `n8n_ensayo` y
   su usuario (2.3).
9. **1.4 Redis** con contraseña. Base 1 para el ensayo.
10. **1.5 Chatwoot** con la versión de la decisión 5, dirección `<CHATWOOT_HOST_PROD>`,
    `ENABLE_ACCOUNT_SIGNUP=false`, claves `ACTIVE_RECORD_ENCRYPTION_*`,
    superadministrador con 2FA.

### Bloque 2 — Scripts y semilla (Claude, en paralelo con el bloque 1)
11. Los dos cambios de la decisión 9. Sin `\r` en ningún archivo.
12. Semilla `config/semilla-ensayo.local.sql` (decisión 11), con la
    correspondencia de IDs escrita en su encabezado. Sin valores reales de
    personas.

#### Resultado del bloque 2 (25/10)
- **Cambio 1:** `probar.py` y `db.py` aceptan `--config <ruta>` en cualquier
  lugar de la línea (ruta relativa a la raíz del repo, o absoluta). Con
  `--config`, el archivo tiene que existir, ser JSON y traer `host`, `inbox` y
  `db` (los tres, en los dos scripts, como pide V5); si no, cortan con error
  y nunca usan `pruebas.local.json`. Sin `--config`, igual que antes.
  Probado (V4 y la parte de V5 que no necesita el ensayo): ruta inexistente,
  archivo sin `db`, JSON roto y `--config` sin ruta cortan; `db.py sql
  "select 1"` sin `--config` va a DEV; `probar.py nueva paciente --config
  <copia>` escribió la conversación nueva (356) solo en la copia y
  `pruebas.local.json` quedó igual (comparado por hash).
- **Cambio 2:** `credenciales-plantilla.json` con las dos `crypto`
  (`LSvcoBkWWEryt73s`, `eptuKxzIs4jSwGB9`), campo `hmacSecret` (sacado del
  esquema `crypto` de la API de n8n de DEV) con `<CHATWOOT_FIRMA_RECEPCION>` y
  `<CHATWOOT_FIRMA_DEVOLVER_CHARLA>`; el manual 2.5 dice de dónde sale cada
  secreto.
- **Validación (Codex, `high`, 17:43 UTC):** sin diferencias con la decisión
  9. Dos avisos: (1) `db.py` mostraba el error de psycopg entero y, con una
  cadena mal escrita, ahí sale la contraseña (ya pasaba antes). **Corregido
  por Claude:** `conectar()` tapa la cadena y la clave antes de mostrar el
  error; probado con una cadena rota y con un host que no existe (la clave no
  aparece) y `db.py` contra DEV sigue andando. (2) `ZZ Probar firma webhook`
  usa la `crypto` `ZZ firma prueba`, que no está en la plantilla: no viaja en
  el paquete y se borra al cerrar `firma-webhook-entrada.md`. Sin cambio.
- **Semilla (paso 12):** `config/semilla-ensayo.local.sql` (169 líneas),
  generada leyendo DEV en solo lectura; `config/*.local.sql` sumado al
  `.gitignore`. Mismos IDs: consultorios **1 y 2** (el 12 está en el 2, así
  que entra también, con el proveedor 2), dentistas 9-12 y 36, paciente 35,
  tratamientos 1-9, precios 17-21, 17 franjas, insumos 1-10, recetas 1-9,
  ritmo del consultorio 1; `recordatorios_config` vacía como en DEV. Nombres
  inventados: **9 Lucía, 10 Martina, 11 Pablo Acosta, 12 Diego** (son los
  valores de `Dentista A-D` en la ficha del ensayo, paso 18), 35 "Juan" /
  "Juan Prueba Pérez" y 36 "Dentista Prueba" como en `casos.md`. Teléfonos:
  35 y 36 con los dos falsos del encabezado de la semilla (`549` y ceros,
  terminados en 1 y 2; usar esos en `probar.py --config … alta`), 9-12
  `sin-numero-<id>`. Calendarios: 9 y 10 → `<GCAL_ID_4>`, 11 →
  `<GCAL_ID_3>`, 12 y 36 → `<GCAL_ID_1>` (como en DEV); `<GCAL_ID_2>` no lo usa
  ningún cliente. Marcadores a reemplazar antes de correrla:
  `<GCAL_ID_n_ENSAYO>` y `<CHATWOOT_AGENT_ID_DUENO_ENSAYO>`; si queda alguno,
  corta. También corta si la base ya tiene clientes, y al final cuenta filas.
  **Sin correr todavía:** la prueba de verdad es el paso 21.
- **Hallazgo para V6:** la migración de recuperar pacientes (22/10: 3 tablas
  `recuperacion_*` y columnas nuevas en `clientes` y `tratamientos`) está
  aplicada en DEV pero **no** está en `esquema-base.sql` ni numerada en
  `migraciones/` (se aplicó antes de que existieran las tablas de versión, y
  el plan la pasa al esquema recién al cerrar). Consecuencia: V6 va a dar esa
  diferencia exacta entre el ensayo y DEV, y es la esperada mientras
  recuperar pacientes no esté publicado (los workflows que viajan al ensayo no
  la usan). Al cerrar ese plan tiene que salir como `migraciones/0002-…` y
  aplicarse en el ensayo con el método a mano, no solo pegarse en el esquema.
  Anotado también en `recuperar-pacientes.md`.

### Bloque 3 — Alta del ensayo (manual, parte 2)
Primero todo lo que crea IDs y claves; después la ficha; después exportar.
13. **2.2** Proyecto Supabase (decisión 6). Dueño corre `esquema-base.sql`
    en el SQL Editor; Claude revisa la verificación del final. Después,
    `claude_pruebas` + modo producción. La cadena de `claude_pruebas` del
    ensayo va a `config/pruebas-ensayo.local.json` (campo `db`; **nunca se
    imprime**).
14. **1.9** Proyecto `ensayo` en OpenAI, clave y tope.
15. **2.10** Calendarios de prueba (uno por cada `<GCAL_ID_n>`) y planilla de
    stock de prueba, compartidos con la cuenta de Dueño.
16. **2.8** Chatwoot (decisión 14): capturas de DEV, cuenta `ensayo`, bandeja
    API, los mismos webhooks y Agent Bot que DEV con las URLs del ensayo, los
    dos secretos de firma, usuario admin del sistema, el agente de Dueño. El
    `host` y el `inbox` van a `config/pruebas-ensayo.local.json`.
17. **2.4** n8n del ensayo: imagen de la decisión 5, variables del manual
    (clave nueva en Bitwarden antes de arrancar, Postgres de 8,
    `<N8N_HOST_ENSAYO>`, `America/Argentina/Buenos_Aires`,
    `NODE_FUNCTION_ALLOW_BUILTIN=crypto`, poda a 384 h), tope de 1,5 GB,
    usuario dueño con 2FA. Clave de API para leer (Bitwarden) y entrada
    `n8n-mcp-ensayo` de solo lectura (decisión 10), con el mismo
    `DISABLED_TOOLS` que `n8n-mcp`.
18. **2.1** Ficha del ensayo completa (decisión 8), con los IDs de 13-17.
19. **2.6** Exportar con `--destino config/datos-clinica-ensayo.local.md`
    (decisión 10: origen comprobado, informe con "Nada." en todo, inventario
    anotado). Importar por la CLI del contenedor, **todo apagado**. Borrar la
    carpeta del contenedor y de la notebook.
20. **2.5** Credenciales: plantilla copiada fuera del repo, completada,
    importada por la CLI, archivo borrado. Las dos de Google: direcciones de
    vuelta en Google Cloud y "Sign in with Google". Cada una pasa su "Test".
21. **2.11** Semilla: Dueño corre `semilla-ensayo.local.sql` en el SQL Editor.
22. **2.12** Prender en el orden de la decisión 12 y fijar el
    `errorWorkflow`.

### Bloque 4 — Documentos
23. `manual-instalacion.md`: cada paso que no coincidió (se anota al
    momento), la 1.13, la 2.7 (los prompts viajan en el paquete) y la 2.8
    (decisión 14), y la parte 0 (0.1, 0.2 y 0.3 a ✅ si se usaron sin
    problemas).
24. `estrategia-entornos-dev-prod.md` entero, y lo que lo nombra en
    `pase-a-produccion.md` (decisiones 6 y 7) (decisión 15).
25. AGENTS.md: "Escribir en n8n" (DEV = VPS de 4 GB; el ensayo es de solo
    lectura por `n8n-mcp-ensayo`) y el chequeo de MCPs (a qué instancia
    apunta cada entrada).
26. `firma-webhook-entrada.md`: el paso B es requisito antes de la clínica
    actual (decisión 13). `actualizar-clinicas.md`: A4 ✅ si V6 dio bien.

### Pasar al dominio (después de este plan, antes del alta de la clínica actual)
Requisito de la salida (decisión 2). No se hace dentro de este plan; se deja
escrito para que no se olvide:
1. Comprar `<DOMINIO>`; registros A de `panel`, `chat` y `ensayo.n8n` hacia la
   IP del VPS nuevo (manual, 1.1).
2. En Easypanel, sumar el dominio a cada servicio (panel, Chatwoot, n8n del
   ensayo) con HTTPS.
3. n8n del ensayo: `N8N_HOST` y `WEBHOOK_URL` a `ensayo.n8n.<DOMINIO>`.
4. Chatwoot: `FRONTEND_URL` a `chat.<DOMINIO>`; en la cuenta del ensayo, las
   URLs de los webhooks y del Agent Bot al dominio nuevo (los secretos de
   firma no cambian).
5. Google Cloud: sumar las direcciones de vuelta nuevas de las dos
   credenciales OAuth y volver a "Sign in with Google".
6. `config/pruebas-ensayo.local.json`: `host` nuevo.
7. Repetir V1, V2, V9, V12 y un caso crítico de `casos.md`; recién ahí sacar
   las direcciones viejas de `easypanel.host`.

### Qué no tocar
- Nada del VPS de DEV salvo el snapshot: ni servicios, ni variables, ni el
  webhook de Chatwoot de DEV, ni la entrada `n8n-mcp`.
- Ningún workflow de DEV. Al ensayo se le importa, no se le edita por MCP.
- El proyecto Supabase de DEV (solo lectura, para armar la semilla).
- No dar de alta la clínica actual ni crear la organización Pro.

### Cuándo terminó
Toda la `## Verificación` en ✅ y el bloque 4 hecho.

## Próximos pasos
0. **Duda del 05/11 (número de migración):** este plan esperaba que la de recuperar
   pacientes saliera como `0002`, pero ese número lo tomó obra social el 29/10.
   Resolverlo antes de V6.
1. ✅ (25/10) Revisión del plan por Codex: 17 hallazgos, incorporados
   (`armar-dev-y-ensayo-proceso.md`, `## Revisión de Codex`).
2. ✅ (25/10) OK de Dueño.
3. Bloque 0 (Dueño) y, en paralelo, el bloque 2 (Claude; Codex valida los
   scripts). ✅ (25/10) Bloque 2 entero: cambios 1 y 2, validación de Codex
   y semilla (`#### Resultado del bloque 2`).
   **⏸ En pausa (Dueño, 25/10):** el KVM 4 se compra recién cuando la salida
   esté cerca. Por qué: todavía quedan bloqueantes más importantes, y
   comprarlo ahora es pagar meses un servidor sin uso (costo de inventario).
   **Cuándo retomarlo:** cuando los bloqueantes de la salida estén cerrados,
   dejando unas 1-2 semanas antes de la fecha: el bloque 1 y el bloque 3 son
   2-3 sesiones con Dueño, y la parte V10-V12 necesita crédito en OpenAI.
   Antes de retomar, volver a armar la semilla (`stock`, precios y horarios
   pueden haber cambiado en DEV): el generador lee DEV y se vuelve a correr.
   Lo que esto frena: A4 y paso 5 de `actualizar-clinicas.md`.
4. Bloque 1, una sesión de paneles con Dueño, un servicio por vez.
5. Bloque 3, una o dos sesiones. La parte de `## Verificación` que habla con
   el bot (V10-V12), **con crédito en OpenAI** y en una sola sentada.
6. Bloque 4 y cierre. Después: paso 5 de `actualizar-clinicas.md` (método a
   mano con un cambio chico) y el alta de la clínica actual.

## Verificación

Anotar la hora de inicio (UTC) antes de cada tanda de pruebas. Monitorea
Codex en segundo plano, con el MCP del ensayo, desde esa hora.

**Servidor nuevo:**
- V1. Desde la notebook: escaneo de puertos al VPS nuevo muestra solo 22, 80
  y 443 (el 3000 cerrado); SSH con contraseña rechaza; `https://<EASYPANEL_PANEL_HOST>`
  y `https://<CHATWOOT_HOST_PROD>` abren con candado.
- V2. Registrarse en `<CHATWOOT_HOST_PROD>` desde afuera da error; el
  superadministrador entra con 2FA.
- V3. Bitwarden tiene las claves de n8n del ensayo, API de n8n, Chatwoot,
  Postgres y Redis; Hostinger muestra el snapshot y los backups semanales.
- V3b. El usuario de `n8n_ensayo` en el Postgres interno no ve otras bases.

**Scripts (bloque 2):**
- V4. Sin `--config`, `probar.py nueva paciente`, un mensaje, y
  `db.py sql "select 1" --motivo "prueba de conexión"` van a DEV como antes.
- V5. Con `--config config/pruebas-ensayo.local.json`, `alta`, `nueva`, un
  mensaje, `--audio`, `auditoria` y `deshacer` van al ensayo y escriben solo
  en ese archivo (`pruebas.local.json` sin cambios, comparado antes y
  después). Con una ruta que no existe o un archivo sin `db`, cortan con
  error y no tocan DEV.

**Alta del ensayo:**
- V6. La verificación del final de `esquema-base.sql` da bien; advisors sin
  errores; RLS en todas las tablas; tablas, permisos y filas de versión iguales
  a las de DEV (prueba A4 de `actualizar-clinicas.md`).
- V7. `n8n_list_workflows` contra el ensayo muestra exactamente el inventario
  de la decisión 10, con los mismos IDs que DEV; ningún nodo con "credential
  not found"; cada credencial pasa su "Test".
- V8. Settings del n8n del ensayo muestra `America/Argentina/Buenos_Aires`.
  Ningún workflow del ensayo contiene `{{` ni un valor de
  `datos-clinica.local.md` (fuera de los admitidos por `check_datos.py`).
- V8b. Estados: activos en el ensayo = publicados en DEV, uno por uno;
  `errorWorkflow` fijado.
- V9. **Aislamiento, antes del primer mensaje:** la credencial Redis apunta a
  la base 1, la de Postgres al proyecto del ensayo, la de Chatwoot a la
  cuenta del ensayo, los calendarios y la planilla a los de prueba.
  **Durante:** cada mensaje de prueba se sigue por su conversación y su hora:
  responde el n8n del ensayo, la clave del buffer aparece en la base 1 del
  Redis nuevo (`redis-cli -n 1 KEYS '*'`) y en DEV no hay ninguna ejecución de
  `Recepción anterior` de esa conversación ni cambios en las filas de 35 y 36
  de la base de DEV. Al revés, un mensaje por `Pruebas Claude` en DEV no deja
  nada en el ensayo.
- V10. **Lo que no se puede romper:** `pruebas/casos.md` entero contra el
  ensayo (`probar.py --config …`), con sacar, cancelar y reagendar 2-3 veces.
  Los turnos caen en el calendario de prueba del ensayo, no en los de DEV.
  Además, de `## Fuera de la corrida automática`: un audio (`--audio`), la
  derivación con asignación al agente de Dueño, el silencio cuando escribe un
  humano y "Resolver" que devuelve la charla al bot (V1-V5c, V8 y V9 de
  `Archivo/derivación/planes/2026-10-20.md`), una corrida en `manual` del
  cron `Vencer renegociaciones` con una renegociación sembrada de 73 h, y la
  planilla de stock del ensayo actualizada después de un caso del bloque C.
  Quedan para cuando haya integrador: el tramo por WhatsApp y las plantillas
  de Meta.
- V11. **Aviso de error de un cron:** Dueño crea en el ensayo `ZZ Error
  forzado` (Schedule cada minuto + un Code que tira error, `errorWorkflow` =
  `Notificación de error`), lo prende, espera el aviso en Telegram (con el
  link al ensayo), lo apaga y lo borra.
- V12. La firma da válida en `Recepción anterior` y `Devolver charla al bot`
  del ensayo, y un pedido con firma mala genera el aviso de "firma inválida"
  (comportamiento del paso A).
- V13. DEV sigue igual: `probar.py paciente "hola"` contra DEV responde como
  antes y ningún `updatedAt` de DEV cambió; Google Calendar y Sheets de DEV
  siguen autorizados.

**Limpieza (ensayo, siempre):** la de `casos.md` con `db.py --config …`
(turnos, eventos, `renegociaciones_activas`, stock y franjas devueltos,
etiquetas y asignaciones en Chatwoot). La memoria del chat del ensayo
(`n8n_chat_histories` de las sesiones de 35 y 36 del ensayo), con un `DELETE`
que corre Dueño en el SQL Editor del ensayo; Claude le pasa la sentencia con
las sesiones verificadas antes por `db.py`. No se copia el workflow de
limpieza manual de DEV.
