# Nodo 08: Guardar recuento en el historial

- **ID en n8n**: `392a89e7-aa1d-47ee-9e04-b40e9f1668c4`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Guardar recuento en el historial
- **Grupo funcional**: Cron del recuento de stock (07:00): pide al dentista que cuente los insumos cuando el recuento está vencido
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Guarda el mensaje de recuento enviado en `mensajes_historial` como mensaje del asistente.

- **Rol en el sistema**:
  Así, cuando el dentista contesta con los conteos, el agente Stock ve la lista que se le mandó y entiende a qué responde.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: El ítem de `Enviar recuento al dentista1` (Output 0); los datos salen de `Loop Over Items1` y `Armar mensaje de recuento`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operación `executeQuery`:

```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```
  - `queryReplacement`: `={{  [$('Loop Over Items1').item.json.conversation_id, $('Loop Over Items1').item.json.telefono, $('Armar mensaje de recuento').item.json.mensajeRecuento] }}`

- **Expresiones clave**: La de `queryReplacement`: conversación, teléfono y texto enviado.

- **Comportamiento**: Inserta una fila con `rol = 'assistant'`. Paso de "mejor esfuerzo": no frena la corrida si falla.

- **Salidas**: Sin salida útil; el ítem sigue a `Loop Over Items1` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Enviar recuento al dentista1` (Output 0).
  - Nodo(s) siguiente(s): `Loop Over Items1` (Output 0).

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`. Sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - El `$` inicial de la expresión de `queryReplacement` estaba faltando al construirlo y se corrigió (paso 36).
  - No escribe en `turnos`.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
