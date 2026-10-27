# Índice del flujo: Avisar al paciente

## Visión global

Envía un aviso al paciente por Chatwoot y lo guarda en el historial y la memoria del chat. Devuelve el resultado y notifica las fallas por Telegram. Sub-workflow publicado, idéntico al borrador.

- **ID**: `JZEfWBgoX5MWKhxJ`.
- **updatedAt**: `2026-10-16T02:08:35.769Z` (verificado también con search_workflows).
- **Versión documentada**: `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`.
- **Configuración del workflow**: `{"executionOrder":"v1","availableInMCP":true,"errorWorkflow":"GauPCQRT2vpzfG9C"}`.
- **Ubicación**: 4-Compartidas; aviso reusable, junto a Avisar derivación a dentista.

## Quién lo llama

Verificado con n8n-nativo el 2026-10-26; todos usan `Call 'Avisar al paciente'` (Execute Workflow) y esperan su resultado.

| Workflow (ID) | Estado de la llamada |
|---|---|
| Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`) | publicado |
| Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`) | publicado |
| Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`) | publicado |
| Avisar demora a pacientes (`Yjdh37M8CtBZx34R`) | borrador sin publicar, apagado |
| Avisar cambio al dentista (`30sSU3xC2lEeiRWb`) | publicado |
| Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`) | Borrador sin publicar, apagado |

## Nodos principales

- [01 When Executed by Another Workflow](<../../nodos/4-Compartidas/Avisar al paciente/01-when-executed-by-another-workflow.md>) — Recibe teléfono, texto y origen como strings para enviar un aviso reutilizable.
- [02 Buscar contacto en Chatwoot](<../../nodos/4-Compartidas/Avisar al paciente/02-buscar-contacto-en-chatwoot.md>) — Busca el contacto de Chatwoot por el teléfono recibido.
- [03 ¿Encontró contacto?](<../../nodos/4-Compartidas/Avisar al paciente/03-encontro-contacto.md>) — Evalúa si payload contiene al menos un contacto.
- [04 Buscar conversaciones](<../../nodos/4-Compartidas/Avisar al paciente/04-buscar-conversaciones.md>) — Consulta las conversaciones del primer contacto encontrado.
- [05 Elegir conversación](<../../nodos/4-Compartidas/Avisar al paciente/05-elegir-conversacion.md>) — Elige la conversación con mayor last_activity_at.
- [06 ¿Tiene conversación?](<../../nodos/4-Compartidas/Avisar al paciente/06-tiene-conversacion.md>) — Comprueba que exista conversation_id.
- [07 Avisar sin conversación por Telegram](<../../nodos/4-Compartidas/Avisar al paciente/07-avisar-sin-conversacion-por-telegram.md>) — Avisa por Telegram que no se pudo encontrar una conversación y se debe avisar a mano.
- [08 Mandar mensaje](<../../nodos/4-Compartidas/Avisar al paciente/08-mandar-mensaje.md>) — Envía por POST el contenido recibido al hilo elegido de Chatwoot.
- [09 Guardar aviso en historial y memoria](<../../nodos/4-Compartidas/Avisar al paciente/09-guardar-aviso-en-historial-y-memoria.md>) — Guarda el aviso enviado en mensajes_historial y en n8n_chat_histories dentro de una sentencia.
- [10 Respuesta enviado](<../../nodos/4-Compartidas/Avisar al paciente/10-respuesta-enviado.md>) — Devuelve enviado=true, motivo=ok y el hilo elegido.
- [11 Respuesta sin conversación](<../../nodos/4-Compartidas/Avisar al paciente/11-respuesta-sin-conversacion.md>) — Devuelve enviado=false y motivo=sin_conversacion.
- [12 Avisar falla de envío por Telegram](<../../nodos/4-Compartidas/Avisar al paciente/12-avisar-falla-de-envio-por-telegram.md>) — Avisa por Telegram que el envío falló y se debe avisar manualmente.
- [13 Respuesta falló envío](<../../nodos/4-Compartidas/Avisar al paciente/13-respuesta-fallo-envio.md>) — Devuelve enviado=false, motivo=fallo_envio y el hilo elegido.
- [14 Avisar falla de memoria por Telegram](<../../nodos/4-Compartidas/Avisar al paciente/14-avisar-falla-de-memoria-por-telegram.md>) — Avisa que el mensaje salió, pero falló guardarlo en historial y memoria.
- [15 Respuesta enviado sin memoria](<../../nodos/4-Compartidas/Avisar al paciente/15-respuesta-enviado-sin-memoria.md>) — Devuelve enviado=true y motivo=ok_sin_memoria.

## Conexiones y lógica

### When Executed by Another Workflow

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `When Executed by Another Workflow` | `main` / 0 | `Buscar contacto en Chatwoot` / 0 | Busca el contacto de Chatwoot por el teléfono recibido. |

### Buscar contacto en Chatwoot

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Buscar contacto en Chatwoot` | `main` / 0 | `¿Encontró contacto?` / 0 | Evalúa si payload contiene al menos un contacto. |

### ¿Encontró contacto?

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `¿Encontró contacto?` | `main` / 0 | `Buscar conversaciones` / 0 | Rama true de la condición documentada en la nota del nodo. Consulta las conversaciones del primer contacto encontrado. |
| `¿Encontró contacto?` | `main` / 1 | `Avisar sin conversación por Telegram` / 0 | Rama false de la condición documentada en la nota del nodo. Avisa por Telegram que no se pudo encontrar una conversación y se debe avisar a mano. |

### Buscar conversaciones

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Buscar conversaciones` | `main` / 0 | `Elegir conversación` / 0 | Elige la conversación con mayor last_activity_at. |

### Elegir conversación

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Elegir conversación` | `main` / 0 | `¿Tiene conversación?` / 0 | Comprueba que exista conversation_id. |

### ¿Tiene conversación?

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `¿Tiene conversación?` | `main` / 0 | `Mandar mensaje` / 0 | Rama true de la condición documentada en la nota del nodo. Envía por POST el contenido recibido al hilo elegido de Chatwoot. |
| `¿Tiene conversación?` | `main` / 1 | `Avisar sin conversación por Telegram` / 0 | Rama false de la condición documentada en la nota del nodo. Avisa por Telegram que no se pudo encontrar una conversación y se debe avisar a mano. |

### Avisar sin conversación por Telegram

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Avisar sin conversación por Telegram` | `main` / 0 | `Respuesta sin conversación` / 0 | Devuelve enviado=false y motivo=sin_conversacion. |

### Mandar mensaje

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Mandar mensaje` | `main` / 0 | `Guardar aviso en historial y memoria` / 0 | Salida normal (con alwaysOutputData puede emitir vacío). Guarda el aviso enviado en mensajes_historial y en n8n_chat_histories dentro de una sentencia. |
| `Mandar mensaje` | `main` / 1 | `Avisar falla de envío por Telegram` / 0 | Salida de error. Avisa por Telegram que el envío falló y se debe avisar manualmente. |

### Guardar aviso en historial y memoria

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Guardar aviso en historial y memoria` | `main` / 0 | `Respuesta enviado` / 0 | Salida normal (con alwaysOutputData puede emitir vacío). Devuelve enviado=true, motivo=ok y el hilo elegido. |
| `Guardar aviso en historial y memoria` | `main` / 1 | `Avisar falla de memoria por Telegram` / 0 | Salida de error. Avisa que el mensaje salió, pero falló guardarlo en historial y memoria. |

### Avisar falla de envío por Telegram

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Avisar falla de envío por Telegram` | `main` / 0 | `Respuesta falló envío` / 0 | Devuelve enviado=false, motivo=fallo_envio y el hilo elegido. |

### Avisar falla de memoria por Telegram

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Avisar falla de memoria por Telegram` | `main` / 0 | `Respuesta enviado sin memoria` / 0 | Devuelve enviado=true y motivo=ok_sin_memoria. |

Los cuatro nodos Respuesta son terminales; devuelven el resultado al llamador. No hay otras conexiones.

## Decisiones y porqué

- Envío centralizado: el cambio futuro a plantilla Meta queda en un solo nodo (decisión 4).
- Historial y memoria: el Cerebro recibe el aviso como mensaje ai y entiende la respuesta del paciente (decisión 4).
- Sin reintento: un error incierto no debe duplicar el mensaje ni el cobro; Telegram permite la intervención manual (decisión 5).
- Conversación más reciente: reutiliza el hilo de mayor actividad en vez de crear uno; con varios hilos puede diferir del fijado en pruebas (Resultados de Probar, c).

## Estado actual del flujo

- **Implementados**: los 15 nodos y 15 conexiones, publicados e idénticos al borrador.
- **En desarrollo**: N/A para este workflow.
- **Pendientes**: adaptar el envío a plantilla con el integrador al salir; no incluido en este trabajo.
- **Pruebas del plan**: casos 1-19 ✅; regresión A7 ❌ preexistente (tema 48 de hallazgos-documentacion.md), necesaria antes de la salida. Observación b: pie automático de Telegram; c: selección del hilo de mayor actividad.

## Historial de cambios

- 2026-10-16: documentación inicial leída del workflow real con n8n-nativo; cada nodo y conexión documentado, y updatedAt confirmado con search_workflows. Motivos tomados de [recordatorios-configurables.md](<../../Archivo/Recordatorios/planes/2026-10-16.md>), decisiones y Resultados de Probar.

