# Índice del flujo: Cerebro del agente

## Visión global

"Cerebro del agente" (`5ap95dap1xBGUVTw`) es el workflow que atiende por
WhatsApp a los pacientes de Dentech: interpreta el mensaje, resuelve turnos
(agendar/cancelar/reagendar/consultar), deriva a un dentista cuando hace
falta criterio humano, y ahora también reconoce cuándo la conversación ya
cerró para no responder de más.

**Alcance actual (2026-08-10, decidido con Dueño)**: este índice **no**
documenta el flujo completo todavía — solo la parte agregada en la tarea
"Detección de fin de conversación" (ver
`today's plan/fin-de-conversacion.md`). El resto de las conexiones del flujo
queda pendiente de una pasada de documentación aparte (la versión vieja en
`Archivo/cerebro del agente/index.md` cubre una etapa anterior del flujo,
sin los nodos agregados después como el enrutamiento a dentista o los
`Call '<acción> turno'`).

## Nodos principales

- `nodos-Cerebro del agente/01-filtrar-cierre.md` → corta la respuesta
  cuando el `AI Agent` señala que la conversación cerró.

## Conexiones y lógica

### Detección de fin de conversación

- **`AI Agent` → `Filtrar cierre`**
  - **Razón**: el `AI Agent` siempre devuelve texto (no tiene salida
    "vacía" nativa), así que hace falta un punto intermedio que interprete
    la señal de cierre (`NO_RESPONDER`) antes de que el mensaje llegue a
    Chatwoot o se guarde en el historial.
  - **Lógica**: `Filtrar cierre` deja pasar el item si `output` no es
    `NO_RESPONDER`; si lo es, lo descarta.

- **`Filtrar cierre` → `Sanitizar formato` / `Execute a SQL query`**
  - **Razón**: reemplaza la conexión directa que tenía antes `AI Agent` con
    esos dos nodos — hacía falta cortar **ambos** caminos a la vez (el
    envío a Chatwoot y el guardado en `mensajes_historial`), no solo uno,
    porque corren en paralelo, no en cadena.
  - **Lógica**: cuando el item pasa el filtro, sigue exactamente igual que
    antes — sin cambios en `Sanitizar formato` ni `Execute a SQL query`.

- **`Call 'Asesor dentista'` → `Sanitizar formato` / `Execute a SQL query`**
  (sin cambios, no pasa por `Filtrar cierre`)
  - **Razón**: el criterio de cierre es específico de la conversación con
    pacientes; el sub-agente que atiende a los dentistas no lo necesita en
    esta etapa, así que su conexión directa a esos dos nodos se dejó igual.

## Estado actual del flujo

- **Implementados** (dentro del alcance de esta nota): detección de fin de
  conversación (`Filtrar cierre` + regla 7 de `prompt-cerebro.md`),
  confirmado en producción (ejecuciones `2851` y `2860` de
  `n8n_executions`).
- **Pendientes**: documentar el resto del flujo (recepción de mensajes,
  enrutamiento paciente/dentista, herramientas de turnos) en una pasada
  aparte — no es parte de esta tarea.

## Historial de cambios

- 2026-08-10: creación de este índice (alcance parcial), a partir de la
  tarea "Detección de fin de conversación".
