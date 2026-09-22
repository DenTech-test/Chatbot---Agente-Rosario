# Proceso de investigación — 2026-09-12

Un ítem por cada decisión de la sección "Decisiones" del plan principal
(`notificacion-acciones-dentista.md`), mismo orden y título corto.

### 1. Clonar "Agendar turno" en vez de agregar un flag al workflow compartido

Fuente: `n8n_get_workflow` (solo lectura, PROD) sobre `mzjO31ZGj9opz0d4`
("Agendar turno") — confirmó que el trigger solo recibe `cliente_id`,
`dentista_id`, `tratamiento_id`, `fecha`, `hora_inicio`, sin ningún campo
que distinga quién lo invoca, y que el workflow tiene 15 nodos (incluye un
mecanismo de reintento/idempotencia — `Buscar turno error existente` /
`Reactiva turno existente` — no documentado en `nodos/`, descubierto al
leer el JSON real). Grep de `prompt-asesor-dentista.md` (líneas 744-782,
pipeline 6 "Agendar un turno nuevo") confirmó que "Asesor dentista" ya
reusa ese mismo workflow tal cual (tool `Agendar turno`, sin clon propio),
a diferencia de Cancelar/Reagendar, que sí son clones (confirmado leyendo
`nodos/nodos-Asesor dentista/07-call-cancelar-turno-dentista.md` y
`15-trigger-cancelar-turno-dentista.md`, que citan la decisión 4 de
`asesor-dentista.md`: clonar para no mezclar reglas de autorización). Se le
preguntó a Dueño la disyuntiva (clonar vs. flag) por `AskUserQuestion`; la
rechazó pidiendo que decida yo con el criterio "mejor resultado, empate →
más fácil de implementar". Con resultado funcional idéntico entre ambas
opciones, se resolvió por la carga operativa de cada una en n8n (duplicar
= 1 acción vs. cirugía en un workflow compartido y productivo).

### 2. Aviso simple sin IA, sin fila de renegociación — no se reusa "Renegociación de turno"

Fuente: lectura completa de `index/index-Renegociación de turno.md` y de
las notas de nodo `05-insertar-renegociaciones.md`,
`08-call-renegociacion-de-turno-detectar.md`,
`13-ai-agent-renegociacion.md`, `15-call-reagendar-turno-renegociacion.md`
(`nodos/nodos-Renegociación de turno/`). Confirmó que el `AI Agent` de ese
workflow solo tiene 2 tools (`Consultar disponibilidad` y `Reagendar
turno`, nunca `Agendar turno`) y que su única forma de cerrar la
negociación es moviendo un `turno_id` que siga `estado = 'confirmado'`.
Cruzado contra `nodos/nodos-Asesor dentista/18-update-rows-cancelar-turno-dentista.md`
(confirma que "Cancelar turno (dentista)" pasa el turno a `cancelado` de
forma inmediata, sin ningún paso intermedio) y contra
`today's plan/plan maestro de mejora/renegociacion-vencida.md` decisión 4
(explica por qué, en el caso de bloqueo, el turno se mantiene `confirmado`
durante toda la negociación — justo la condición que "cancelar turno" ya
rompe de entrada). También se revisó `resultados esperados/Acciones
esperadas del agente.md` fila 1, que documenta que el Cerebro normal ya
negocia ofreciendo horario/dentista alternativo — la base para asumir que
el seguimiento por el Cerebro normal da un resultado equivalente. Se
aplicó el mismo criterio de Dueño de la decisión 1 ("si el resultado es
similar, la más fácil") para no extender el toolset de "Renegociación de
turno".

### 3. El aviso de agendar/reagendar espera la sincronización con Calendar; el de cancelar no

Fuente: `n8n_get_workflow` (solo lectura) sobre los 3 workflows reales:
- `dOYqA4iAM1OVenKT` ("Cancelar turno (dentista)"): confirmado que no
  existe ningún nodo de "revertir" tras `Update rows in a table` — la rama
  `false` de `¿Sync exitosa?` solo dispara el Telegram de aviso a Dueño
  (`Send a text message`), la cancelación en Supabase queda igual.
- `lY33QUWMDnhzyZMX` ("Reagendar turno (dentista)"): confirmado el nodo
  `Revertir turno a horario anterior`, colgado de la rama `false` de
  `¿Sync exitosa?` — si la sync falla, el UPDATE se deshace explícitamente.
- `mzjO31ZGj9opz0d4` ("Agendar turno"): confirmado el nodo `Marcar turno
  con error de sync` (`UPDATE turnos SET estado = 'error'`), colgado de la
  misma rama `false`.

Esto definió el punto de enganche exacto de cada rama nueva (`Update rows
in a table` para cancelar; salida `true` de `¿Sync exitosa?` para agendar y
reagendar).

### 4. `account_id` fijo en `1`

Fuente: `today's plan/plan maestro de mejora/renegociacion-vencida.md`,
nodo `Avisar al paciente` — usa `.../accounts/1/...` fijo en la URL,
comentado explícitamente como "única cuenta de Chatwoot del proyecto".
Contrastado con `nodos/nodos-Renegociación de turno/02-when-executed-by-another-workflow-detectar.md`,
que sí recibe `account_id` como input (precedente distinto, más viejo,
2026-08-11). Se prefirió el patrón más simple y más reciente (el de
"Vencer renegociaciones", 2026-09-08) para no sumar plomería sin beneficio.

## Otros datos técnicos confirmados por MCP (no ameritan decisión propia, pero se usaron para escribir los nodos)

- Credencial de búsqueda de contacto/conversación en Chatwoot: `Header Auth
  - Agente (chatwoot admin)` — **no** la de Agent Bot, que da 401 en esos
  endpoints (nota de `06-buscar-contacto-en-chatwoot.md`).
- Credencial de envío real del mensaje: `Header Auth - Agent Bot (Recepción
  Anterior)` (`FYcxpI51skYx27JV`) — confirmada por
  `21-http-request-renegociacion.md` y por el nodo `Avisar al paciente` de
  `renegociacion-vencida.md`.
- Patrón `Set` con `Include Other Fields: On` para calcular una vez
  `conversationId` + el texto del mensaje, reusado por el POST y el INSERT
  de historial: tomado literalmente del nodo `Preparar mensaje de cierre`
  de "Vencer renegociaciones" (resuelto en modo profesor el 2026-09-08,
  documentado en ese plan).
- Verificado con `n8n_get_workflow` que las 3 queries de "Traer turno" hoy
  NO seleccionan `cliente_id`/teléfono/nombre del paciente (solo lo
  necesario para autorizar y sincronizar Calendar) — de ahí que haya que
  ampliar el `SELECT` en Cancelar y Reagendar, y agregar un nodo nuevo
  (`Traer datos de contacto`) en el clon de Agendar, que no tenía ningún
  join a `clientes` para el paciente.
