# Manifiesto de checkpoint — 2026-09-06

Estado de los workflows que tocarían los planes abiertos, leído por MCP
(solo lectura) el 2026-09-06 ~02:00 (hora {{CIUDAD}}). Instancia:
`https://<N8N_HOST>` (única / PROD).

Para volver una versión atrás desde la UI de n8n: abrir el workflow →
menú "…" → **History** → elegir el `versionId` de abajo → Restore.

| Workflow | ID | versionId actual | versionCounter | updatedAt |
|---|---|---|---|---|
| Bloquear horario | `pysarHA4RAN2DVit` | `2a77bd45-197e-4ce2-a477-5622e233d7d9` | 86 | 2026-09-05T22:14:21Z |
| Asesor dentista | `ATCmt3cnHKezcwZw` | `61cab106-4f43-4aad-8f77-8bebec47e0e7` | 143 | 2026-09-05T21:54:38Z |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | `eba25a79-f1f1-4852-b9a4-abc06d2ef5e4` | 92 | 2026-09-05T22:08:40Z |
| Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | `9c92318b-46ce-4b32-be29-90cb4f6bdf93` | 72 | 2026-09-05T22:08:54Z |
| Cerebro del agente | `5ap95dap1xBGUVTw` | `db201dca-40b0-4048-92f2-f7f71ca974ee` | 473 | 2026-08-23T17:54:55Z |
| Cancelar turno | `PG4C3sSwatVgIMjx` | `561a3d50-6c15-42aa-8824-adfb7e7db698` | 107 | 2026-08-15T23:20:09Z |

`Cancelar turno` lo llama el plan de renegociación vencida como sub-workflow
pero **no lo modifica** — va en la lista solo por las dudas.

---

## Qué nodo tocaría cada plan

### Plan: `no-atiendo-ese-dia-cascada.md`

- **Bloquear horario** (`pysarHA4RAN2DVit`): los 2 cambios del plan (nodo
  `Set` "Bloqueo ya existente" en la rama `true` del If, y `onError:
  continueRegularOutput` en "Crear evento bloque en google calendar") **ya
  están aplicados** en la versión actual — confirmado en el JSON leído hoy.
  No queda nada por hacer acá.
- **Asesor dentista** (`ATCmt3cnHKezcwZw`): pegar el System Message v10 en
  el nodo `AI Agent`. En n8n vive una versión anterior a la v10 de la copia
  de referencia. Es el único cambio pendiente de este plan que se puede
  hacer por MCP.

### Plan: `renegociacion-vencida.md`

- **Detectar turnos afectados** (`QQNHlE4sFH5Lt74l`): nodo Postgres nuevo
  `Guardar conversation_id en renegociación` entre `Buscar conversación
  vigente` y `Call 'Renegociación de turno'`. **Bloqueado** hasta que exista
  la columna `renegociaciones_activas.conversation_id` (migración de Dueño
  en Supabase).
- **Renegociación de turno** (`qaIjHARdOqVI2nIt`): aclaración del plazo (~3
  días) en el System Message del `AI Agent`. Cambio de prompt, no de nodos.
- **Cerebro del agente** (`5ap95dap1xBGUVTw`) — Parte B: reescritura de
  `Buscar renegociación activa` (query), `If: ¿tiene renegociación activa?`
  (condición → `estado === 'pendiente'`) y `Edit Fields` (assignment
  `notaRenegociacionVencida`). **Bloqueado**: depende de la migración y hay
  que coordinarlo con `fix-enrutamiento-renegociacion.md` (toca los mismos
  3 nodos).
- **Workflow nuevo "Vencer renegociaciones"**: 9 nodos, `Schedule Trigger`
  cada hora. Se puede crear por MCP, pero **no se puede probar ni activar**
  hasta la migración (`estado='vencida'` + `conversation_id`).

### Plan: `latest.md` (Duración custom + gancho de cascada) — NO incluido acá

Toca `Agendar turno` (`mzjO31ZGj9opz0d4`), `Reagendar turno (dentista)`
(`lY33QUWMDnhzyZMX`) y un workflow nuevo. Si se va a trabajar, sacar
checkpoint de esos dos también antes.

---

## Bloqueos duros (nada de esto lo puede hacer Claude)

1. **Migración Supabase** (`renegociaciones_activas`: `CHECK` con `vencida`
   + columna `conversation_id`). El MCP de Supabase está en `--read-only` y
   además no conectó en esta sesión. Lo corre Dueño en el SQL Editor.
2. **Rebasar fechas de los escenarios de prueba** (mover turnos 88/89 a un
   martes futuro, o crear turnos de prueba). Son escrituras a Supabase.
3. **Retests end-to-end**: requieren mandar mensajes reales de WhatsApp
   (como Dentista A / como paciente) con los scripts de Dueño.
