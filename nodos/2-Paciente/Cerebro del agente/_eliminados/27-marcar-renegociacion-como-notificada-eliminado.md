# Nodo 27: Marcar renegociación como notificada — ELIMINADO

- **ID en n8n**: `d8f1c0a9-...` (se borró el 2026-09-10; no quedó registro exacto del UUID en el repo).
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`), operación `executeQuery`.
- **Nombre visible**: Marcar renegociación como notificada
- **Grupo funcional**: Enrutamiento cliente/renegociación (Fase 3)
- **Estado**: **Eliminado.** Existió del 2026-09-08 al 2026-09-10.

- **Por qué existió**:
  Lo agregó `fix-enrutamiento-renegociacion.md` (2026-09-08) como parte de la "guardia de un solo pase". Estaba entre la rama `true` de `If: ¿tiene renegociación activa?` y `Call 'Renegociación de turno'`, y corría:

  ```sql
  UPDATE renegociaciones_activas SET en_espera_primera_respuesta = false WHERE id = $1
  ```

  con `onError: continueRegularOutput`. La idea: derivar al agente de Renegociación **solo el primer mensaje** del paciente tras la apertura; del segundo en adelante, `en_espera_primera_respuesta` ya era `false`, la 2ª condición del `If` daba `false` y el mensaje caía en el `AI Agent` normal.

- **Por qué se eliminó** (`ruteo-renegociacion-multiturno.md`, decisión 3, 2026-09-10):
  La guardia de un solo pase rompía toda renegociación multi-turno (ofrecer horarios → rechazo → contrapropuesta → confirmación; o cancelar = confirmar + "sí"). Se revirtió: el `If` volvió a mirar solo `estado === 'pendiente'`, así que nadie vuelve a leer `en_espera_primera_respuesta` y este `UPDATE` quedó sin función (correría en cada mensaje sin efecto). Se borró en vez de dejarlo inerte, para no confundir a quien lea el flujo. La cota de tiempo que la guardia intentaba dar la aporta ahora el barrido `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`).

- **Rastro que quedó**:
  - La columna `renegociaciones_activas.en_espera_primera_respuesta` sigue existiendo (`boolean NOT NULL DEFAULT true`), vestigial. Dropearla es una migración trivial aparte, diferida.
  - `prompt-cerebro.md` todavía interpola `{{ $('Edit Fields').item.json.notaRenegociacionPendiente }}` (que hoy llega siempre vacío) — limpieza diferida a la próxima consolidación del prompt del Cerebro.

- **Historial de cambios**:
  - 2026-09-08: creado (`fix-enrutamiento-renegociacion.md`).
  - 2026-09-10: eliminado (`ruteo-renegociacion-multiturno.md`). nodeCount del Cerebro 41 → 40.
