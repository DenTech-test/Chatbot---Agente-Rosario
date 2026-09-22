# Evaluación de arquitectura y dirección del proyecto — 2026-09-06

> Escrito por Claude de noche, sin Dueño, a pedido suyo: "evaluá si el proyecto
> viene por el camino correcto o hay un método mejor que no estoy aplicando".
> Documento técnico (para Dueño, con jerga). Decisión + por qué en el cuerpo;
> las fuentes web al final. **Nada de esto está aplicado ni decidido** — es
> material para que Dueño lea y elija.
>
> Ubicación provisoria en la raíz. Si se adopta algo, mover lo que corresponda
> a `futuras mejoras/` como plan concreto y reflejar en `AGENTS.md`.

---

## Resumen ejecutivo (el veredicto primero)

**El proyecto viene bien encaminado en lo estructural. Los problemas que más
duelen no son de arquitectura de flujos — son de tres cosas puntuales:**

1. **El modelo de interacción es 100% conversacional.** Para la parte más
   frágil de todo el sistema —elegir un horario concreto— eso obliga al LLM a
   hacer aritmética de fechas y "grounding" de disponibilidad, que es
   literalmente contra lo que pelean **todos** los planes pendientes
   (`fix-fechas-dia-semana`, la cadena de `Verificar grounding`, las reglas
   duras de "nunca inventes disponibilidad"). La industria dental resolvió
   esto hace rato con un link de autogestión. No es "chat o formulario": es
   chat como puerta de entrada + link para la selección de slot.
2. **No hay entorno DEV.** Cada plan pendiente está trabado, en parte, porque
   no hay dónde probar sin tocar producción. Ya está decidido armarlo y
   diferido — hay que des-diferirlo, es el cuello de botella real.
3. **Hay que verificar por dónde sale WhatsApp.** `REFERENCES.md` dice
   "Evolution API"; los workflows postean a Chatwoot. Si el transporte real
   por debajo de Chatwoot es no-oficial (Baileys/Evolution), el riesgo de ban
   **permanente** del número de la clínica es existencial y hay que migrar a
   la Cloud API oficial antes de escalar.

Lo que **no** hay que cambiar: el patrón de sub-agentes / sub-workflows (es
buena práctica, no el problema), Supabase (alcanza de sobra), y la capa
conversacional con voz rioplatense (es el diferencial real del producto).

---

## Dónde está el proyecto hoy

- **~24 workflows activos** en una única instancia n8n (Easypanel,
  `<N8N_HOST>`). Patrón "orquestador + herramientas":
  `Recepción` → `Cerebro del agente` (paciente) / `Asesor dentista` (dentista)
  → sub-workflows por acción (`Agendar turno`, `Cancelar turno`, `Reagendar
  turno`, `Consultar disponibilidad`, `Bloquear horario`, cascada de
  `Renegociación`, limpiezas programadas, etc.).
- **8 acciones del agente**: 7 marcadas ✅ (agendar/cancelar/reagendar/
  consultar disponibilidad/mis turnos/agenda propia/reprogramación masiva),
  1 a medias (derivación a humano — existe la versión mínima con etiqueta
  Chatwoot).
- **LLM**: `gpt-4.1-mini` en los 3 agentes (Cerebro, Asesor, Renegociación).
- **DB**: Supabase (Postgres). Fuente de verdad de la agenda.
- **Canal**: Chatwoot como capa de conversación/handoff; WhatsApp por debajo
  (proveedor a confirmar). Google Calendar por dentista (vía HTTP Request, no
  el nodo nativo — bug conocido).
- **Memoria**: `Postgres Chat Memory` con `sessionKey = conversation_id`,
  ventana 25, compartida entre Cerebro y Renegociación.
- **Sin DEV/PROD**: una sola instancia. Plan de clon diferido.
- **Retención de ejecuciones**: ~2 semanas / tope de cantidad (verificado hoy:
  las ejecuciones del bug de `latest.md` de antes del 22/08 ya no existen).

---

## Evaluación por capa

### 1. Modelo de interacción: conversacional puro vs. autogestión

**Estado actual**: todo pasa por chat. El paciente describe en lenguaje
natural ("el jueves 26 a las 6:30", "la semana que viene con Dentista A") y el
LLM tiene que resolver la fecha, chequear disponibilidad vía tool, y no
alucinar. Es el patrón que enseña Santi Ferreti y está bien ejecutado.

**El problema**: la selección de slot es el punto más caro de mantener de
todo el sistema. Repasá los planes pendientes:
- `fix-fechas-dia-semana.md`: el bot repite un día de semana equivocado sin
  notarlo. Fix = reglas de prompt + `dia_semana` calculado en 3 tools.
- `cambio-prompt-agente.md` + cadena `Verificar grounding` (7 nodos,
  desconectada): red de seguridad por código para cuando el LLM afirma
  disponibilidad sin haber llamado a la tool.
- Reglas duras en los 3 prompts: "nunca inventes un horario libre".
- `latest.md`: el bot confirmó un ajuste de duración que en realidad falló.

Todo eso es la misma pelea: **el LLM es malo para lo determinístico
(fechas, "¿está libre este slot?") y lo estás forzando a hacerlo.**

**Qué dice la evidencia externa** (dental, 2025):
- Turnos sacados por autogestión online: **~1.8% de ausentismo**, vs **5.9%**
  cuando los saca otra persona. En general, 15-25% menos no-shows que por
  teléfono.
- **60% de los pacientes prefieren reservar online**, y la mayoría lo hace
  **fuera del horario de atención**.
- Adopción de autogestión entre pacientes dentales: **47% en 2025 y
  subiendo**.
- El mecanismo psicológico: el slot que elegís vos tiene más compromiso que
  el que te ofrecen.

**Recomendación (no es "tirá el chat")**: modelo híbrido.
- El **chat sigue siendo la puerta de entrada**: saludo, triage, preguntas de
  tratamiento/horarios/ubicación, la voz rioplatense, el manejo de mensajes
  desprolijos, la derivación a dentista. Eso es genuinamente mejor que un
  formulario para un público que hoy llama por teléfono.
- Para **elegir el slot concreto**, el agente manda un **link de
  autogestión** (una mini-web propia, o Cal.com / un booking embebido) que
  lee la misma disponibilidad de Supabase y escribe el turno. El agente
  vuelve a tomar la conversación para confirmar.
- Esto ya lo hace la síntesis de Santi para el precio: *"no lo escupe
  directo: da un rango o frase corta y deriva a un link con el detalle
  completo y botón de reserva"*. Es el mismo patrón, aplicado al slot.

**Qué se gana**: el ausentismo baja, y —más importante para vos— **desaparece
la clase de bug #1**. El LLM ya no calcula fechas ni "grounding" de
disponibilidad; solo conversa. Los planes `fix-fechas-dia-semana`,
`Verificar grounding` y medio `latest.md` se vuelven mucho menos críticos.

**Qué cuesta**: construir y mantener esa mini-web/booking (una superficie
nueva), y aceptar que parte del flujo sale del chat. Para reprogramación
iniciada por el dentista (cascada) probablemente convenga seguir
conversacional — ahí el valor de "te contactamos y lo resolvemos por vos" es
el punto.

**Reto de la idea más agresiva** ("que cada paciente se reserve solo, sin
agente"): perdés el diferencial (voz, triage, derivación clínica) y te
convertís en un Calendly con logo. El híbrido conserva las dos cosas.

---

### 2. n8n como capa de orquestación

**Veredicto: bien para ahora, con techo conocido.**

**A favor**: iteración visual rápida, el patrón sub-workflow calza, no hay
que operar infra de agentes. Para el volumen de una clínica (o varias
chicas), sobra.

**Límites reales, varios ya los estás sintiendo**:
- **Instancia monolítica = punto único de falla**: UI, webhooks y ejecución
  compiten por la misma CPU. La salida es *queue mode* (Redis + workers),
  que suma operación. Todavía no es urgente.
- **Manejo de sesión/estado en una herramienta stateless es difícil** — es
  textual en la industria. Lo estás viviendo: memoria por `conversation_id`,
  el bug de intercepción de "renegociación activa", coordinar 3 nodos entre
  dos planes. La mitigación correcta es la que ya empezaste: **estado
  explícito en la DB** (`en_espera_primera_respuesta`, `conversation_id` como
  columnas) en vez de depender de que el modelo "se acuerde".
- **n8n es una herramienta de workflows usada como runtime de agente.** El
  síntoma es que cada fix es "poné un nodo determinístico de guardia
  alrededor del LLM". No está mal, pero es remar contra la corriente.
  Alternativas si algún día el agente se vuelve el core del negocio: Botpress
  (memoria/auto-corrección nativas), o mover el núcleo del agente a código
  con un framework y dejar n8n para las integraciones. **Es una decisión de
  escala "Serie A", no de ahora.** No migres nada hoy.

---

### 3. La fragmentación en ~24 sub-workflows

**Veredicto: es una fortaleza, no el problema. No la toques.**

La mejor práctica actual dice exactamente lo que estás haciendo: *"si no
podés describir un workflow en una oración sin usar 'y', hace demasiado"*.
Modularizar aísla fallas, acelera el debug, y libera memoria al terminar cada
sub-workflow. El patrón de sub-agentes de `REFERENCES.md` está alineado.

**El costo real no es la cantidad de workflows, es**:
- El **estado y ruteo entre workflows** (dónde se concentran los bugs) — se
  resuelve con estado en DB, ya en camino.
- **~24 workflows con credenciales/IDs compartidos y sin DEV** = mucha
  superficie sin red. Ver capa 7.
- Documentación despareja (5 carpetas `nodos/` para ~24 workflows). Ver el
  cierre de este doc.

---

### 4. Supabase / base de datos

**Veredicto: correcto. No cambies de servicio.**

- El plan Pro ($25/mes) cubre SaaS hasta ~$50k MRR. Escala a millones de
  filas con read replicas y pooling.
- **Riesgo concreto #1: agotar conexiones.** Postgres abre 1 proceso por
  conexión; los nodos Postgres de n8n + `Postgres Chat Memory` abren varias.
  **Verificá que estés usando el pooler (pgBouncer, puerto 6543 /
  `...pooler.supabase.com`), no la conexión directa 5432.** Es el incidente
  más común en SaaS temprano.
- **Riesgo concreto #2: multi-tenancy.** El sistema apunta a varias clínicas
  (memoria `project_alcance_saas_multiclinica`). Hoy hay IDs "únicos"
  (dentista_id, account_id fijo en 1, credenciales por nombre). "El pasaje a
  multi-tenant B2B de verdad es un precipicio" si se deja para después.
  **Diseñá la estrategia de aislamiento por clínica ahora** (columna
  `clinica_id` en todas las tablas + RLS, o schema por tenant, o instancia
  por tenant) — es más barato decidirlo con 1 clínica que con 5.
- Postgres no es un warehouse: si más adelante querés analítica pesada (el
  dashboard de métricas de Santi), va en una tabla/vista aparte o un servicio
  de analítica, no consultas grandes sobre las tablas transaccionales.

---

### 5. Proveedor de WhatsApp — **la verificación más urgente**

`REFERENCES.md` dice "WhatsApp (Evolution API)". Los workflows reales postean
a `<CHATWOOT_HOST>` (Chatwoot). Chatwoot se conecta a
WhatsApp por **uno de dos caminos**: la **Cloud API oficial de Meta**, o un
**canal no-oficial** (Baileys / Evolution API / whatsapp-web.js).

**Lo que se pudo ver desde n8n (2026-09-06)**: la entrada real es
`Recepción anterior` (`v0AU0ExcDt4flZK9`), un `Webhook` genérico que recibe
eventos de **Chatwoot** (`message_created`, chequeo `incoming`, label de
agente humano vía Redis) y responde por la API de Chatwoot. O sea: **Chatwoot
es el hub**; WhatsApp entra por un "inbox" de Chatwoot cuyo tipo **no es
visible desde n8n**. Dado que `REFERENCES.md` nombra "Evolution API" y que el
stack es self-hosted en Easypanel (patrón típico de Evolution API + Chatwoot
self-hosted), **la hipótesis más probable es Evolution API → Chatwoot → n8n**,
es decir el camino no-oficial. Hay que **confirmarlo en Chatwoot → Inbox
settings**: si el canal de WhatsApp es "WhatsApp Cloud" es oficial; si es un
inbox tipo "API" alimentado por Evolution, es no-oficial.

**Si por debajo es no-oficial**:
- Detección típica de Meta: **2 a 8 semanas**. Ban **permanente, sin
  apelación**. 68% de negocios con automatización no-oficial reportan al
  menos un ban en 12 meses.
- El ban es del **número**, no del bot: se cae el WhatsApp real de la
  clínica. Para un negocio de salud es existencial.
- El protocolo Web no-oficial se puede romper cuando Meta lo cambia, hasta
  que la comunidad actualice la librería.
- La On-Premises API cerró el 23/10/2025. **La Cloud API es el único camino
  oficial.**

**Acción**: confirmar en la config de Chatwoot qué tipo de inbox de WhatsApp
es. Si es "WhatsApp (no oficial)" / Baileys / Evolution → planificar la
migración a **WhatsApp Cloud API** antes de escalar o de onboardear clínicas
reales. Si ya es Cloud API oficial → no hay tema, solo tener en cuenta el
costo (ver abajo).

**Costos a tener en cuenta (Cloud API)**: desde 07/2025 se cobra por mensaje
de plantilla (marketing/utility/auth, según país). **Desde 01/10/2026 hasta
las respuestas gratis dentro de la ventana de 24h pasan a ser pagas.** Esto
importa para las ideas de seguimiento proactivo de la síntesis de Santi
(recordatorios, reactivación de leads) — dejan de ser gratis.

---

### 6. Modelo / LLM

**Estado**: `gpt-4.1-mini` en los 3 agentes.

**Veredicto**: está en su techo para lo que el proyecto le pide. La memoria
`project_plan_cambio_prompt_agente` ya lo dice ("alcanza para reorganización
pero no para el bug de grounding"), y la cantidad de reglas duras +
`Verificar grounding` es la evidencia.

**Recomendaciones**:
- Experimento barato: subir el **Cerebro** (el que más pelea con grounding) a
  `gpt-4.1` completo o al equivalente más nuevo que ofrezca el nodo de OpenAI
  hoy — mismo nodo, solo cambia el dropdown. Medir si baja la tasa de
  alucinación de disponibilidad.
- El fix estructural de la capa 1 (link de autogestión) **elimina la demanda
  de grounding más dura**, así que si vas por ese lado, el modelo importa
  menos.
- Corte de conocimiento: verificá el dropdown real y precios actuales antes
  de elegir, puede haber algo más nuevo/mejor que `gpt-4.1`.

---

### 7. Entornos y observabilidad — **el cuello de botella operativo**

**Sin DEV**: cada plan pendiente arranca con "Dueño pega en n8n (Testing
primero)" y "retest end-to-end", y no hay un Testing real aislado. Se prueba
sobre la instancia que atiende (o atenderá) clientes reales. Ya decidiste
armar el clon y lo diferiste — **des-diferilo**. Es lo que destraba casi
todo lo demás.

**Observabilidad pobre**:
- Retención de ejecuciones ~2 semanas: hoy no pude reconstruir el bug de
  `latest.md` porque las ejecuciones ya se purgaron. Estás debugueando a
  ciegas pasado ese plazo. Opciones: subir `EXECUTIONS_DATA_MAX_AGE` /
  `EXECUTIONS_DATA_PRUNE`, o volcar ejecuciones relevantes a una tabla/бucket
  aparte.
- **No hay tasa de autonomía.** La síntesis de Santi es tajante: el
  dashboard debe trackear conversaciones totales / resueltas por el agente /
  derivadas / **% resuelto sin ayuda**, y cada derivación es señal de
  entrenamiento. Tenés Chatwoot pero (por lo que se ve) no esa métrica. Sin
  ella no sabés si el sistema mejora o empeora con cada cambio de prompt.

---

## Riesgos estructurales, priorizados

| # | Riesgo | Impacto | Urgencia |
|---|---|---|---|
| 1 | Transporte de WhatsApp no-oficial → ban permanente del número de la clínica | Existencial | **Verificar ya** |
| 2 | Sin DEV: se prueba sobre la instancia real; traba todos los planes | Alto | Alta (ya decidido, des-diferir) |
| 3 | LLM forzado a fechas/disponibilidad → clase de bug recurrente | Alto (mantenimiento perpetuo) | Media-alta |
| 4 | Multi-tenancy no diseñada; IDs "únicos" hoy | Alto cuando entre la 2da clínica | Media (barato ahora, caro después) |
| 5 | Observabilidad: retención corta + sin tasa de autonomía | Medio (debug a ciegas) | Media |
| 6 | Instancia n8n monolítica (SPOF) | Medio | Baja (todavía) |
| 7 | Conexiones Postgres (¿pooler?) | Medio | Baja-media (chequeo rápido) |

---

## Recomendaciones concretas

### Hacer pronto
1. **Verificar el tipo de inbox de WhatsApp en Chatwoot.** Si no es Cloud API
   oficial → plan de migración antes de escalar. (Riesgo 1.)
2. **Des-diferir el entorno DEV** (`estrategia-entornos-dev-prod.md`). Es el
   desbloqueo de mayor impacto. (Riesgo 2.)
3. **Chequear que Supabase esté por el pooler** (6543), no conexión directa.
   5 minutos. (Riesgo 7.)
4. **Agregar la métrica de tasa de autonomía** (aunque sea una query diaria
   sobre `mensajes_historial` + derivaciones). (Riesgo 5.)
5. **Subir retención de ejecuciones en n8n** para no debuggear a ciegas.

### Evaluar como cambio de fondo (plan aparte)
6. **Link de autogestión para selección de slot**, con el chat como puerta de
   entrada. Baja no-shows y mata la clase de bug de grounding/fechas.
   (Riesgo 3, capa 1.)
7. **Diseñar multi-tenancy ahora**: `clinica_id` + RLS (o la estrategia que
   elijas) antes de onboardear la 2da clínica. (Riesgo 4.)
8. **Probar `gpt-4.1` completo en el Cerebro** — experimento de 1 dropdown.

### Mantener como está (no tocar)
- El patrón sub-agente / sub-workflows.
- Supabase como DB.
- La capa conversacional con voz rioplatense — es el diferencial.
- El instinto de poner guardias determinísticas alrededor del LLM (con o sin
  la capa 1, el estado va en la DB, no en la memoria del modelo).

### No hacer (todavía)
- Migrar n8n a otra plataforma / reescribir el agente en código. Es decisión
  de escala, no de ahora.
- Cambiar de base de datos.
- Autogestión pura sin agente (perdés el diferencial).

---

## Fuentes

- [Online Scheduling for Dental Practices — 2026 Guide (Dental GHL)](https://dentalghlsnapshot.com/blog/online-scheduling-dental-practices/)
- [Dental Office Scheduling Software: How to Reduce No-Shows (Practice by Numbers)](https://practicenumbers.com/blog/dental-office-scheduling-software-how-to-reduce-no-shows/)
- [Best Booking Software for Dental Practices — Playbook 2026 (US Tech Automations)](https://ustechautomations.com/resources/blog/best-booking-software-for-dental-practices-playbook-2026)
- [15 best practices for deploying AI agents in production (n8n Blog)](https://blog.n8n.io/best-practices-for-deploying-ai-agents-in-production/)
- [Outgrowing Zapier, Make and n8n for AI Agents — Production Migration Blueprint (composio, dev.to)](https://dev.to/composiodev/outgrowing-zapier-make-and-n8n-for-ai-agents-the-production-migration-blueprint-5g4j)
- [Best n8n Alternatives for AI Agents in 2026 (xpander.ai)](https://xpander.ai/resources/best-n8n-alternatives-for-ai-agents-2026)
- [Best practices for structuring n8n workflows for scale and maintainability (n8n Community)](https://community.n8n.io/t/best-practices-for-structuring-n8n-workflows-for-scale-and-long-term-maintainability/248671)
- [Sub-workflows (n8n Docs)](https://docs.n8n.io/flow-logic/subworkflows/)
- [n8n Best Practices Checklist for Production 2026 (Hatchworks)](https://hatchworks.com/blog/ai-agents/n8n-best-practices/)
- [Is Evolution API a Real Alternative to the Official WhatsApp Business API? (Message Marvel)](https://messagemarvel.com/is-evolution-api-a-real-alternative-to-the-official-whatsapp-business-api/)
- [How to Use Evolution API Without Getting Banned (WASenderApi, 2026)](https://wasenderapi.com/blog/how-to-use-evolution-api-without-getting-banned-on-whatsapp-2026-guide)
- [Integrate WhatsApp: Evolution API vs Cloud API (Pasquale Pillitteri)](https://pasqualepillitteri.it/en/news/12969/integrate-whatsapp-evolution-api-vs-cloud-api)
- [WhatsApp Developer News 2026: Cloud API Updates](https://whatsapp.checkleaked.cc/blog/whatsapp-developer-news-2026)
- [Multi-Tenant SaaS with Supabase Row-Level Security (Jawad Hassan)](https://jawadhassan.dev/blog/supabase-rls-multi-tenant-saas)
- [Best Database Software for Startups and SaaS 2026 (MakerKit)](https://makerkit.dev/blog/tutorials/best-database-software-startups)
- [Supabase Review for SaaS Apps 2026 (Cadence)](https://cadence.withremote.ai/blog/supabase-review)
- Proyecto: `resultados esperados/SANTI_FERRETI_SINTESIS.md` (síntesis de ~8 tutoriales de agentes WhatsApp+n8n).
