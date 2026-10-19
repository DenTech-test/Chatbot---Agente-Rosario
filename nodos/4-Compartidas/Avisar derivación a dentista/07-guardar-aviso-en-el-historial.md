# Nodo 07: Guardar aviso en el historial

- **ID en n8n**: `e2acd114-af02-4373-9b4e-365cf5d06978`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Guardar aviso en el historial
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.

- **Descripción**: Guarda el mensaje enviado con rol assistant en la conversación y teléfono del dentista. Usa los datos de Armar avisos, no la respuesta HTTP.

- **Rol en el sistema**: Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: Respuesta HTTP del envío exitoso; el INSERT lee `conversation_id`, `telefono` y `mensaje` del ítem enlazado de Armar avisos.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Armar avisos').item.json.conversation_id, $('Armar avisos').item.json.telefono, $('Armar avisos').item.json.mensaje] }}"
  }
}
```

`query` completo:

```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ [$('Armar avisos').item.json.conversation_id, $('Armar avisos').item.json.telefono, $('Armar avisos').item.json.mensaje] }}
```

- **Comportamiento**: Guarda el mensaje enviado con rol assistant en la conversación y teléfono del dentista. Usa los datos de Armar avisos, no la respuesta HTTP.

- **Salidas**: Filas devueltas por la consulta o resultado de escritura. Sin `alwaysOutputData`: si devuelve 0 ítems, el recorrido se corta en este nodo y los sucesores no corren. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Enviar aviso al dentista` | `main` / 0 | `Guardar aviso en el historial` / 0 |

  - Nodo(s) siguiente(s):
  - None.

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Workflow asíncrono con `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error); el llamador no espera su resultado. Sin turnos del paciente, el aviso puede llegar a todos los dentistas.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Guarda el mensaje enviado con rol assistant en la conversación y teléfono del dentista. Usa los datos de Armar avisos, no la respuesta HTTP. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
