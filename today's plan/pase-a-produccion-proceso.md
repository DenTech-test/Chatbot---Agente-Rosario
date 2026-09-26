# Proceso de investigación — 2026-09-25 (pase a producción)

Datos de partida: `AGENTS.md`, `CONTEXT.md`, `index/_sistema.md`,
`estrategia-entornos-dev-prod.md`, `futuras mejoras/derivacion-a-dentistas.md`,
`futuras mejoras/google-oauth-produccion.md`, memorias
`project_alcance_saas_multiclinica` y `project_plan_control_de_stock`, y dos
rondas de preguntas a Dueño (cantidad de clínicas, número, dentistas,
presupuesto, dueño de Google, tamaño, personal y fecha). La fecha se corrigió
dos veces en la conversación. Versión final: al ~15/10, el sistema preparado
para varias clínicas **y** la clínica actual en producción; después, 2 semanas
como máximo por cada clínica nueva. Dueño eligió hacer lo de varias clínicas
antes del 15/10.

Límite de Meta sin verificación (buscado 2026-09-25): 250 destinatarios por
día para los mensajes que inicia el negocio; con la verificación sube a 1.000
y después a más. Fuentes: [Meta — Messaging limits](https://developers.facebook.com/documentation/business-messaging/whatsapp/messaging-limits),
[Chatarmin](https://chatarmin.com/en/blog/whats-app-messaging-limits),
[Wassenger](https://wassenger.com/blog/en/whatsapp-business-api-without-verification).
El resto de lo marcado "a confirmar" en el plan (tarifas, licencia de n8n,
Drive de la cuenta de servicio) todavía no se verificó con documentación
externa.

### 1. Un solo sistema compartido
Fuente: memoria `feedback_no_editar_json_flujo` (Dueño edita n8n a mano) y
memoria de stock (`consultorios` + `consultorio_id` ya existen). Dueño dijo
"más de 5 clínicas".

### 2. WhatsApp: Cloud API + Chatwoot
Fuente: `estrategia-entornos-dev-prod.md` §3.1 (lista de servicios de
Easypanel: Evolution API + Chatwoot). Dueño: número nuevo por clínica, de uso
exclusivo del bot. Pendiente de confirmar: tarifas de Meta para Argentina y
límites de un Meta Business sin verificar.

### 3. Supabase Pro en São Paulo
Fuente: `list_projects` / `get_organization` del MCP `claude_ai_Supabase`
(2026-09-25): plan `free`, región `ca-central-1`, Postgres 17. `estrategia-entornos-dev-prod.md`
§1 (el VPS se trabó con Supabase local). Memoria `project_turnos_son_de_prueba`.

### 4. Google Workspace + cuenta de servicio
Fuente: `futuras mejoras/google-oauth-produccion.md` (Testing = token de 7
días; la verificación tarda de 2 a 6 semanas). Dueño eligió "cuenta del
producto". Pendiente de confirmar: la cuota de Drive de las cuentas de
servicio nuevas (la planilla va en una unidad compartida).

### 5. Derivación por la app de Chatwoot + aviso por WhatsApp
Fuente: `futuras mejoras/derivacion-a-dentistas.md` (decisión "responden desde
Chatwoot", mecanismo mixto etiqueta + aviso externo, preguntas abiertas del
2026-08-11). Dueño: sin secretaria, pidió una recomendación.

### 6. VPS KVM 4 + n8n sobre Postgres
Fuente: `estrategia-entornos-dev-prod.md` §3.1 (imagen `n8nio/n8n:2.29.10`,
SQLite, sin Postgres companion, KVM 1). Pendiente de confirmar: texto de la
Sustainable Use License de n8n para el uso como motor de un SaaS.

### 7. DEV/PROD de verdad
Fuente: `estrategia-entornos-dev-prod.md` §5 "Cuándo cambiar de método".

### 8. Seguridad
Fuente: `futuras mejoras/rls-deshabilitado-n8n-chat-histories.md`,
`today's plan/hallazgos-auditoria-final.md` tema 12, `index/_sistema.md` (nota
sobre `errorWorkflow` confirmado solo en 2 workflows), memoria de stock (rol
`n8n_app`).

### 9. Multi-clínica en n8n
Fuente: `AGENTS.md` sección "Datos de la clínica" (los marcadores
`{{NOMBRE_CLINICA}}` etc. se completan hoy con `scripts/armar-prompt.py`, o
sea, quedan fijos en el prompt).
