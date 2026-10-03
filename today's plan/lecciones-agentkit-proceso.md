# Proceso de investigación — 2026-09-29

El repo `Hainrixz/whatsapp-agentkit` se clonó fuera del proyecto (scratchpad
de la sesión) y se leyó entero. Su contenido real está en `CLAUDE.md` (2.155
líneas, el manual que sigue Claude Code), `README.md`,
`.claude/commands/build-agent.md` y `scripts/audit.py`. Nuestro sistema se
relevó con un subagente de búsqueda sobre la documentación (sin MCP de n8n).

### 1. Replicar en n8n, no enchufar el repo
Fuente:
- Repo, `CLAUDE.md` §4 ("Dónde entra `tools.py`, y dónde no"): "Hoy el agente
  generado no las llama solo […] conectarlas al ciclo de tool use de Claude es
  un paso aparte".
- `brain.py` (§3.8): `client.messages.create` sin `tools`.
- `tools.py` (§3.10): funciones de citas solo como comentarios.
- README, "Qué hace y qué no".
- Nuestro lado: `today's plan/pase-a-produccion.md` L8 (Evolution → Chatwoot →
  n8n) y la decisión 2 (integrador oficial).

### 2. Descartar mensajes repetidos con Redis
Fuente:
- Repo, `memory.py` (§3.9): tabla `eventos_procesados` con el id como clave
  primaria. `marcar_evento_procesado` inserta y detecta `IntegrityError`, "así
  dos webhooks que llegan al mismo tiempo no pasan los dos".
- `main.py` (§3.7): chequeo antes de encolar.
- Nuestro lado: `index/1-Entrada/Recepción anterior.md`, "Conexiones y lógica"
  (buffer `LPUSH`, Wait de 10 s, ganador por `source_id`, sin dedup).
- Memoria `project_buffer_lpush_debounce`: no tocar el `LPUSH`.
- Chatwoot manda `X-Chatwoot-Delivery` para deduplicar reintentos (changelog
  de Chatwoot, webhooks firmados).

### 3. Si falla el envío de la respuesta, borrar la marca
Fuente:
- Repo, `memory.py` `liberar_evento` y `main.py` `procesar_mensaje`: "Si el
  envío falló, hay que soltarlo: si no, el reintento del proveedor se
  descartaría por duplicado y el cliente se quedaría sin respuesta para
  siempre".
- Nuestro lado: el envío por Chatwoot está en
  `index/2-Paciente/Cerebro del agente.md` L306-308.

### 4. Si falla el modelo, avisarle al paciente
Fuente:
- Repo, `brain.py` devuelve `(texto, es_respuesta_real)`, y `main.py` no guarda
  en el historial cuando `es_respuesta_real` es falso ("quedarían contaminando
  el contexto").
- Nuestro lado: `Armar mensaje de fallback` está en la cadena de grounding
  desconectada (`index/2-Paciente/Cerebro del agente.md` L17-20 y L254-271).
  No se encontró `onError` ni `retryOnFail` en el AI Agent.
- Workflow de error `Notificación de error` (`GauPCQRT2vpzfG9C`).
- Memoria `project_patron_error_no_capturado_tira_respuesta`.

### 5. Relevar el impacto de los pacientes sin teléfono (BSUID)
Fuente:
- Repo, adaptador Zernio (§3.5): "phoneNumber […] Desde abril de 2026 puede
  faltar […] caemos al identificador que Meta sí garantiza"
  (`businessScopedUserId`).
- Web:
  - Meta for Developers, "Business-scoped user IDs": BSUID en webhooks desde el
    31/03/2026, envío a BSUID desde junio de 2026, y la libreta de contactos
    de Meta que conserva el par teléfono + BSUID de quien ya escribió.
  - Issue `chatwoot/chatwoot#13837` (cerrado, implementado): antes Chatwoot
    duplicaba contactos y fallaba al responder si `wa_id` traía un BSUID.
- Nuestro lado: identificación por teléfono en `pase-a-produccion.md` §8
  ("El rol sale del teléfono verificado contra la base") y clave "clínica +
  teléfono" en §9.

### 7. Simulador de chat contra DEV
Fuente:
- Repo, `tests/test_local.py` (§3.11) y Fase 4 del onboarding.
- Nuestro lado: la carpeta `tests/` está vacía.
- `estrategia-entornos-dev-prod.md` L181-182 (payloads simulados).
- `Archivo/forma de trabajo/planes/2026-10-02-ciclo-automatico-de-trabajo.md` L184-191.

### Firma del webhook (vive en `pase-a-produccion.md` §8)
Fuente:
- Repo, `zernio.py` `verificar_firma`: HMAC-SHA256 del cuerpo crudo y
  `compare_digest`, con rechazo 401 si no coincide.
- Web, changelog y docs de Chatwoot: cada webhook tiene su propio secreto y
  manda `X-Chatwoot-Signature` = `sha256=` + HMAC-SHA256(secreto,
  `"{timestamp}.{cuerpo_crudo}"`), `X-Chatwoot-Timestamp` y
  `X-Chatwoot-Delivery`.
- Issue `chatwoot/chatwoot#13809`: reporte de que el secreto devuelto no
  permitía verificar. Hay que chequearlo en la versión que tengamos.

### Zernio (vive en `integrador-whatsapp.md`)
Fuente:
- Web, `zernio.com/pricing`: 1 a 2 cuentas gratis, de 3 a 10 US$6 cada una,
  de 11 a 100 US$3 cada una.
- `zernio.com/blog/whatsapp-business-api-providers`: Meta le factura directo
  a la cuenta de WhatsApp (WABA), sin recargo de Zernio.
- No se encontró conector con Chatwoot.
- Repo, `CLAUDE.md` §3.1: webhook `message.received`, firma
  `X-Zernio-Signature`, timeout de 5 s con hasta 7 reintentos, sandbox de 50
  mensajes cada 24 h.
