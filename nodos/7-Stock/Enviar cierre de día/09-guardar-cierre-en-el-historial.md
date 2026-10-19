# Nodo 09: Guardar cierre en el historial

- **ID en n8n**: `7cead03f-7be3-4aae-aaa0-d00ff435a191`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Guardar cierre en el historial
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Guarda el cierre enviado en `mensajes_historial` como mensaje del asistente.

- **Rol en el sistema**:
  Así, cuando el dentista contesta, el agente (Stock / Asesor dentista) ve en su historial la pregunta que se le mandó y entiende a qué responde.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: El ítem de `Enviar cierre al dentista` (Output 0); los datos salen de `Loop Over Items` y `Armar mensaje de cierre`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operación `executeQuery`:

```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```
  - `queryReplacement`: `={{  [$('Loop Over Items').item.json.conversation_id, $('Loop Over Items').item.json.telefono, $('Armar mensaje de cierre').item.json.mensajeCierre] }}`

- **Expresiones clave**: La de `queryReplacement` (arriba): conversación, teléfono del dentista y texto enviado.

- **Comportamiento**: Inserta una fila con `rol = 'assistant'`. Es un paso de "mejor esfuerzo": no debe frenar la corrida si falla.

- **Salidas**: Sin salida útil (el `INSERT` no devuelve filas); el ítem sigue a `Loop Over Items` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Enviar cierre al dentista` (Output 0).
  - Nodo(s) siguiente(s): `Loop Over Items` (Output 0).

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`: si el `INSERT` falla, la corrida sigue con el dentista siguiente (patrón de la sección 5 de `today's plan/documentacion-flujos.md`). Sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - **Teléfono**: el `telefono` viaja a la base; no se documenta ningún valor real.
  - No escribe en `turnos`.

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
