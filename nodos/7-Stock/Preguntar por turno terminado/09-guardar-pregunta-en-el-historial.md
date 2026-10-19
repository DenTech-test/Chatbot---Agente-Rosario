# Nodo 09: Guardar pregunta en el historial

- **ID en n8n**: `d3d2f911-f62c-446a-95d0-01af5d69f392`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Guardar pregunta en el historial
- **Grupo funcional**: Cron de la pregunta por turno terminado (cada 15 min): pregunta al dentista 15 minutos después de que termina un turno
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Guarda la pregunta enviada en `mensajes_historial` como mensaje del asistente.

- **Rol en el sistema**:
  Así, cuando el dentista contesta, el agente (Stock / Asesor dentista) ve en su historial la pregunta que se le mandó y entiende a qué responde.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: El ítem de `Enviar pregunta al dentista` (Output 0); los datos salen de `Loop Over Items` y `Armar pregunta`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operación `executeQuery`:

```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```
  - `queryReplacement`: `={{  [$('Loop Over Items').item.json.conversation_id, $('Loop Over Items').item.json.telefono, $('Armar pregunta').item.json.mensajePregunta] }}`

- **Expresiones clave**: La de `queryReplacement` (arriba): conversación, teléfono del dentista y texto enviado.

- **Comportamiento**: Inserta una fila con `rol = 'assistant'`. Es un paso de "mejor esfuerzo": no debe frenar la corrida si falla.

- **Salidas**: Sin salida útil (el `INSERT` no devuelve filas); el ítem sigue a `Loop Over Items` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Enviar pregunta al dentista` (Output 0).
  - Nodo(s) siguiente(s): `Loop Over Items` (Output 0).

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`: si el `INSERT` falla, la corrida sigue con el dentista siguiente (patrón de la sección 5 de `today's plan/documentacion-flujos.md`). Sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - **Teléfono**: el `telefono` viaja a la base; no se documenta ningún valor real.
  - No escribe en `turnos`.

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
