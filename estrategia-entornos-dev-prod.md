# Estrategia de entornos DEV / PROD

**Objetivo:** poder construir y probar cambios sin tocar la versión que anda.
Dejar una instancia de n8n estable ("PROD") y trabajar sobre una copia
completa ("DEV"); recién cuando DEV está validado, se promueve. El dolor
concreto que esto resuelve es **iterar sobre n8n** (prompts, parámetros,
cableado de nodos) sin miedo a romper el estado bueno.

> Documento standalone, mismo tipo que `migracion-claude-code-cloud.md` y
> `comparacion-temporal.md`. Se lee antes de tocar n8n si hay una instancia
> DEV activa, y al promover.

> **Estado — 2026-09-05:** decisión reconfirmada (se hace, como 2º servicio de
> Easypanel en el VPS actual) pero **ejecución diferida**. Dueño tiene una tanda
> de correcciones pendientes y las aplica sobre la instancia única actual
> ("Agente Rosario v1"), trabajando como siempre — no cambia nada del setup ni
> de la forma de trabajar ahora. El DEV separado se arma cuando esa tanda esté
> cerrada y empiece el trabajo de features nuevas (estimado: próximos días —
> mañana, el lunes, o cuando cierre la tanda). Al armarse, el DEV se clona del
> estado de v1 *con* esas correcciones ya incluidas. Relevamiento técnico previo
> para ese momento: §3.1.

---

## 1. Contexto y por qué

El bot funciona pero **no está en producción**: ninguna clínica real lo usa
todavía, los datos en Supabase son de prueba. Hasta ahora todos los cambios
se hicieron directo sobre la única instancia de n8n — que es también la que
responde el WhatsApp. Cualquier cambio a medio terminar es lo que atiende un
mensaje mientras se está trabajando.

Restricciones que moldean la solución (no son negociables hoy):

- **Un solo número de WhatsApp.** No hay un segundo número para pruebas.
- **Una sola Supabase** (`<SUPABASE_PROJECT_REF>`) y **una sola credencial de
  Google Calendar**. No se multiplican.
- **VPS Hostinger KVM 1 (1 vCPU / 4 GB)**, ya ajustado con n8n + Evolution
  API + Chatwoot + Redis. Según `migracion-claude-code-cloud.md`, se trabó
  al intentar sumarle Supabase local — no hay mucho margen de RAM.
- El MCP de n8n es **solo lectura** (las tools de escritura están
  deshabilitadas en `.mcp.json`). Los cambios en workflows los aplica Dueño
  en la UI de n8n, siempre (memoria `feedback_no_editar_json_flujo`).

### Decisiones tomadas (2026-09-03, con Dueño)

1. **Modelo: clon completo de la instancia de n8n.** DEV es una copia de
   todo n8n. La base de datos, Google Calendar y el número quedan
   **compartidos** entre PROD y DEV — se aceptan como dependencias comunes,
   igual que el número.
2. **Promoción por "swap".** Cuando DEV está validado, se repunta el número
   a DEV de forma permanente y DEV *pasa a ser* PROD. Después se re-clona
   para el próximo ciclo. (Ver §5. Se cambia a otro método cuando haya una
   clínica real en PROD.)
3. **DEV vive en el mismo VPS**, como segundo servicio de Easypanel,
   **detenido por defecto**. Se prende solo durante las sesiones de trabajo
   en DEV (un servicio detenido no consume RAM).

### Actualización 2026-09-05 (con Dueño)

- **Decisión reconfirmada:** se crea la instancia separada, como 2º servicio de
  Easypanel en el mismo VPS (no un VPS nuevo). El "costo de tiempo" del setup es
  de una sola vez (~30-40 min guiados), a cambio de poder iterar sin cuidado.
- **Ejecución diferida.** Dueño tiene correcciones pendientes sobre la instancia
  única que anda hoy y las va a hacer ahí mismo. El DEV se arma recién cuando
  esa tanda esté cerrada y empiece el trabajo de features nuevas.
- **Alternativas evaluadas y descartadas** (para no volver a proponerlas):
  - *Carpeta "Agente Rosario v2" dentro de la misma instancia*: las carpetas de
    n8n son solo organización visual — no aíslan ejecución, triggers ni
    credenciales.
  - *Duplicar los workflows a una copia paralela*: duplicar cambia el ID de cada
    workflow, y los nodos `Execute Workflow` referencian por ID → habría que
    reapuntar a mano decenas de nodos, con riesgo de que una prueba ejecute en
    silencio un tramo de la v1.
  - *Un solo registro de webhook por instancia*: para que la copia reciba los
    mensajes hay que desactivar el trigger de la v1 — o sea, ya se tocó la que
    anda. No hay "switch" interno entre dos versiones dentro de un mismo n8n.
  - *"Environments" de n8n*: es función de la edición Enterprise (paga) y de
    todos modos necesita dos instancias, solo agrega la sincronización por Git.

---

## 2. El modelo en una imagen

```mermaid
flowchart TB
    phone["Numero WhatsApp (unico)"] --> evo["Evolution API"]
    evo --> cw["Chatwoot"]
    cw -->|"webhook apunta a PROD"| prod

    subgraph vps["VPS Hostinger - Easypanel"]
        prod["n8n PROD<br/>(siempre activo, atiende el numero)"]
        dev["n8n DEV<br/>(detenido salvo en uso,<br/>sin webhook entrante)"]
    end

    prod --> supa[("Supabase<br/><SUPABASE_PROJECT_REF>")]
    dev -.->|"mismas credenciales"| supa
    prod --> gcal["Google Calendar<br/>(credencial compartida)"]
    dev -.-> gcal

    repo["Repo git - documentacion +<br/>bundle de export en cada promocion"]
```

- **Solo una instancia es "la viva" a la vez.** El webhook de Chatwoot
  apunta a una URL. Por default es PROD. DEV no recibe nada hasta que se
  repunta el webhook a propósito para un smoke test, y después se devuelve.
- Supabase y Google Calendar son los mismos para las dos. Los cambios que
  DEV hace en `turnos`, `renegociaciones_activas`, etc. son reales.

---

## 3. Setup inicial (una sola vez)

### 3.1 — Relevamiento previo (2026-09-05)

Datos confirmados con Dueño sobre la instancia actual, para cuando se ejecute
el setup:

- **Imagen:** `n8nio/n8n:2.29.10` (pestaña "Fuente" de la app `n8n`). El gemelo
  usa exactamente la misma.
- **Almacenamiento interno de n8n:** SQLite dentro del volumen de la app `n8n`.
  No hay Postgres companion — confirmado con la lista de servicios de Easypanel
  (`chatwoot` + `chatwoot-db` + `chatwoot-redis` + `chatwoot-sidekiq`;
  `evolution-api` + `evolution-api-db` + `evolution-api-redis`; `n8n`;
  `supabase` como `compose`, apagado por falta de RAM). Cada `*-db` es de
  Chatwoot o de Evolution, ninguno de n8n.
- **Sin acceso SSH al VPS.** Solo Easypanel web + terminal de contenedor por
  servicio. → el traslado de datos PROD→DEV se hace con terminal de contenedor
  + una carpeta compartida por *bind mount* entre los dos contenedores (o con
  una terminal de servidor de Easypanel si existe — a confirmar).
- **Easypanel no tiene "Clone/Duplicate" de servicios.** El gemelo se crea a
  mano: Servicio nuevo tipo App → misma imagen → copiar todas las variables de
  entorno (sobre todo `N8N_ENCRYPTION_KEY`) → dominio propio → volumen propio.
- **Falta relevar al ejecutar:** lista completa de variables de entorno de la
  app `n8n` (pestaña "Entorno"), y si Easypanel expone una terminal de servidor
  además de la de contenedor.

### 3.2 — Checklist para crear DEV a partir de PROD

1. **Crear el servicio `n8n` gemelo en Easypanel** (App nueva — no hay
   "Duplicate"): misma imagen `n8nio/n8n:2.29.10`, volumen propio montado en
   `/home/node/.n8n`. Los datos internos de n8n (workflows, credenciales,
   ejecuciones) viven en **SQLite dentro de ese volumen** — confirmado
   2026-09-05, no hay Postgres linkeado. Copiar el contenido del volumen de
   PROD al del gemelo (método sin SSH: §3.1). Esta base interna es distinta de
   la Supabase de los `turnos`.
2. **Conservar el mismo `N8N_ENCRYPTION_KEY` en DEV.** Si Easypanel regenera
   las variables de entorno al clonar, copiarlo a mano desde PROD. Sin esto,
   DEV arranca sin poder desencriptar **ninguna** credencial y hay que
   recargarlas todas a mano.
3. **Subdominio propio para DEV** (ej. `n8n-dev-…easypanel.host`). Verificar
   que `WEBHOOK_URL` / `N8N_HOST` de DEV apunten a ese subdominio, para que
   los webhooks internos de prueba resuelvan bien.
4. **No tocar la config de webhook de Chatwoot/Evolution.** Sigue apuntando
   a PROD. DEV no recibe tráfico entrante.
5. **En DEV, desactivar todos los workflows** — en especial los programados
   (Limpieza de historial y cualquier cron). Dos instancias con el mismo
   cron activo ejecutarían la limpieza dos veces contra la Supabase
   compartida.
6. **Dejar el servicio DEV detenido** en Easypanel. Se prende solo al
   trabajar.
7. **(Recomendado) Subdominio "estable" para PROD.** Definir un dominio
   (ej. `n8n.rosaio.…`) que siempre apunte a la instancia PROD vigente, y
   configurar el webhook de Chatwoot contra ese dominio. Así el swap de
   promoción (§5) se hace reasignando el dominio al servicio nuevo, sin
   volver a tocar la config de Chatwoot cada vez. Documentar acá el
   mecanismo real de dominios de Easypanel una vez resuelto.

---

## 4. Ciclo de trabajo diario

1. **Prender** el servicio DEV en Easypanel.
2. **Apuntar el MCP de n8n a DEV**: cambiar `N8N_API_URL` en `~/.claude.json`
   (setup local) y/o en el cloud environment de `claude.ai/code`, y agregar
   el host de DEV al *network allowlist* del environment. Alternativa: una
   segunda entrada `n8n-mcp-dev` en `.mcp.json` apuntando a la URL de DEV.
   Al inicio de sesión, confirmar **a qué instancia** se está apuntando
   (parte del chequeo de MCPs de `AGENTS.md`).
3. **Construir / ajustar en DEV** (prompts, parámetros, nodos, cableado).
   Probar con **ejecución manual del workflow / Chat Trigger / payloads
   simulados** — no hace falta el número para el 90% de la iteración.
4. **Smoke test end-to-end por WhatsApp** (solo para una feature ya
   terminada): repuntar el webhook de Chatwoot (o Evolution) a la URL de
   DEV, hacer la conversación real, y **devolver el webhook a PROD** al
   terminar. Aceptable únicamente mientras no haya clínica real.
5. **Registrar** el trabajo en `today's plan/` como siempre.
6. **Apagar** el servicio DEV al cerrar la sesión.

---

## 5. Promoción DEV → PROD (método "swap")

Cuando la tanda de cambios en DEV está validada:

1. **Export completo de todos los workflows desde DEV** (UI: Download, o vía
   API). Commit del bundle JSON al repo con tag `prod-AAAA-MM-DD`. Este es
   el artefacto de rollback: el estado exacto que se está poniendo vivo.
2. **Repuntar el webhook** de Chatwoot/Evolution de forma **permanente** a
   DEV. Si se armó el subdominio estable del §3.7, alcanza con reasignar ese
   dominio al servicio DEV.
3. **DEV pasa a ser la PROD vigente.**
4. La **ex-PROD queda congelada** como respaldo unos días. Después se
   convierte en el nuevo DEV, o se re-clona desde la nueva PROD para
   arrancar limpio.
5. En git: merge de los docs de la tanda a `master`, con el tag/bundle del
   punto 1.

### Cuándo cambiar de método

El día que haya **una clínica real en PROD**, el swap deja de ser viable:
repuntar el webhook cortaría el servicio al cliente durante el cambio. A
partir de ahí se pasa a **export/import selectivo**: se exporta solo el/los
workflow(s) que se tocaron y se importan en PROD **conservando los IDs** (el
import pisa el workflow correcto y las llamadas `Execute Workflow` entre
flujos quedan intactas, porque los IDs no cambian). Actualizar este
documento en ese momento con el procedimiento detallado.

---

## 6. Cuidados de las dependencias compartidas

- **Supabase — datos.** DEV usa filas de prueba (Dueño como `cliente`,
  dentistas ficticios). Limpiar los turnos de prueba cada tanto.
- **Supabase — esquema.** Aplicar a la base compartida solo cambios
  **aditivos** (columna nueva *nullable*, tabla nueva): no rompen PROD. Los
  cambios destructivos (renombrar / borrar columna, cambiar tipo) necesitan
  una ventana coordinada sin uso, porque afectan a las dos instancias.
- **Tablas de estado** (`renegociaciones_activas` y similares). Una prueba
  en DEV puede dejar una fila `pendiente` que después secuestre un mensaje
  en PROD — es exactamente el bug de `fix-enrutamiento-renegociacion.md`.
  Limpiar las filas de estado de prueba al terminar.
- **Google Calendar.** Los turnos de prueba crean eventos reales. Usar un
  calendario de test, o borrar los eventos después. El fix de OAuth
  "publish to Production" (`futuras mejoras/google-oauth-produccion.md`) se
  hace sobre la credencial compartida y beneficia a las dos instancias.
- **Crons.** Nunca dejar los dos servicios con workflows programados activos
  a la vez.

---

## 7. Riesgos y limitaciones

- **RAM del VPS** (1 vCPU / 4 GB, ya ajustado). Por eso DEV va detenido
  salvo en uso. Si al prender DEV el VPS igual sufre (n8n + Evolution +
  Chatwoot + Redis + un segundo n8n), plan B: mover DEV a un VPS chico
  aparte (~5 USD/mes) o correrlo local con Docker en la notebook — esto
  último rompe el flujo de sesiones cloud para DEV (`claude.ai/code` no
  llega a un `localhost`), sirve solo para trabajo local.
- **Durante un smoke test end-to-end, PROD no atiende** (el webhook está
  repuntado a DEV). Aceptable solo mientras no haya cliente real.
- **El MCP de n8n apunta a una instancia por vez.** Hay que repuntarlo
  conscientemente; si no, se inspecciona la instancia equivocada. Mitigación:
  chequear la URL al inicio de cada sesión.
- **`N8N_ENCRYPTION_KEY` distinto** entre PROD y DEV = DEV sin poder usar
  ninguna credencial hasta recargarlas todas.

---

## 8. Verificación del setup

Cómo confirmar que DEV quedó bien armado, la primera vez:

- DEV levanta y se puede loguear. `n8n_list_workflows` contra la URL de DEV
  devuelve la **misma lista de IDs** que PROD.
- Las credenciales de DEV funcionan: *test connection* en una credencial, o
  correr un workflow simple que lea Supabase y devuelva filas.
- **Ningún workflow programado activo en DEV**: `n8n_list_workflows`
  filtrando `active:true` → solo aparece lo que se está probando.
- Un cambio de prueba en DEV (ej. tocar una línea del prompt del Cerebro) +
  ejecución manual → responde. Y PROD queda intacto (su prompt sin cambios).
- Simulacro de swap y vuelta: repuntar el webhook a DEV, mandar un mensaje
  real de WhatsApp, confirmar respuesta correcta, devolver el webhook a
  PROD, confirmar que PROD responde de nuevo. Sirve para saber que el
  mecanismo de promoción funciona antes de necesitarlo de verdad.
