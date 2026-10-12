# Nodo 08: Avisar por telegram

- **ID en n8n**: `19c3bc0a-0dcc-411e-8b6c-42e24fd3e66e`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar por telegram
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.

- **Descripción**: Informa que no hay dentistas o que no se pudo avisar por ausencia de conversación o falla de envío. Su propio error no detiene los demás avisos.

- **Rol en el sistema**: Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram.

- **Credenciales**:
  - `Aviso de errores` (id `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: Ítem `sin_dentistas` / `sin_conversacion` desde el If false, o error del HTTP. Lee `tipo`, `dentista_nombre` y `motivo` del ítem enlazado de Armar avisos.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "={{ $('Armar avisos').item.json.tipo === 'sin_dentistas' ? 'Se derivó una consulta pero no hay dentistas cargados. Motivo: ' + $('Armar avisos').item.json.motivo : 'No le pude avisar a ' + $('Armar avisos').item.json.dentista_nombre + ' de una consulta derivada (sin conversación registrada o falló el envío). Motivo: ' + $('Armar avisos').item.json.motivo }}",
  "additionalFields": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ $('Armar avisos').item.json.tipo === 'sin_dentistas' ? 'Se derivó una consulta pero no hay dentistas cargados. Motivo: ' + $('Armar avisos').item.json.motivo : 'No le pude avisar a ' + $('Armar avisos').item.json.dentista_nombre + ' de una consulta derivada (sin conversación registrada o falló el envío). Motivo: ' + $('Armar avisos').item.json.motivo }}
```

- **Comportamiento**: Informa que no hay dentistas o que no se pudo avisar por ausencia de conversación o falla de envío. Su propio error no detiene los demás avisos.

- **Salidas**: Ítems según los parámetros técnicos. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Tiene conversación?` | `main` / 1 | `Avisar por telegram` / 0 |
  | `Enviar aviso al dentista` | `main` / 1 | `Avisar por telegram` / 0 |

  - Nodo(s) siguiente(s):
  - None.

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Workflow asíncrono con `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error); el llamador no espera su resultado. Sin turnos del paciente, el aviso puede llegar a todos los dentistas.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Informa que no hay dentistas o que no se pudo avisar por ausencia de conversación o falla de envío. Su propio error no detiene los demás avisos. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
