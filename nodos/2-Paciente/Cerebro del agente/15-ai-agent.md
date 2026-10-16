# Nodo 15: AI Agent

- **ID en n8n**: `5985527e-ef54-416d-a623-1217b5a1ff22`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: `@n8n/n8n-nodes-langchain.agent`, v3.1.
- **Nombre visible**: AI Agent
- **Grupo funcional**: 2-Paciente — Cerebro del agente.
- **Estado**: Productivo.

- **Descripción**: Genera la respuesta del paciente. Prompt v39: el pipeline 4 obtiene los IDs para reagendar de la consulta del mismo mensaje. Pipeline 5: deriva con un motivo breve en palabras del paciente sin diagnosticar; dice que pasó la consulta a un dentista, sin prometer resolución ni plazo.

- **Rol en el sistema**: Decisión 3: pasar cliente_id permite elegir al dentista del paciente. El motivo debe resumir su pedido sin diagnosticar; la respuesta no promete resolución ni plazo porque el aviso se ejecuta aparte.

- **Credenciales**:
  - N/A.

- **Entradas**: Ítem de Edit Fields con `conversationId`, `accountId` y notas de renegociación; el texto lee `Preparar entrada.chatInput`. Los subnodos adjuntan modelo, memoria y siete tools.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "promptType": "define",
  "text": "={{ $('Preparar entrada').item.json.chatInput }}",
  "options": {
    "systemMessage": "Referencia: prompt de agentes/cerebro/prompt-cerebro.md (v39)"
  }
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ $('Preparar entrada').item.json.chatInput }}
```

- **Comportamiento**: Genera la respuesta del paciente. Prompt v39, pipeline 5: deriva con un motivo breve en palabras del paciente sin diagnosticar; dice que pasó la consulta a un dentista, sin prometer resolución ni plazo. En el pipeline 4, paso 4, consulta disponibilidad con `dentista_id`, `tratamiento_id` y `excluir_turno_id = id` del turno devuelto por "Consultar mis turnos" en este mismo mensaje (paso 1), aunque lo haya sacado otra persona o en otra conversación; nunca los toma de la memoria del chat.

- **Salidas**: `{ output: string }`, que puede contener `NO_RESPONDER`. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `OpenAI Chat Model` | `ai_languageModel` / 0 | `AI Agent` / 0 |
  | `Call 'Agendar turno'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Consultar mis turnos'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Cancelar turno'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Consultar disponibilidad'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Postgres Chat Memory` | `ai_memory` / 0 | `AI Agent` / 0 |
  | `Call 'Reagendar turno'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Derivar a dentista'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Edit Fields` | `main` / 0 | `AI Agent` / 0 |
  | `Call 'Guardar nombre completo'` | `ai_tool` / 0 | `AI Agent` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `AI Agent` | `main` / 0 | `Filtrar cierre` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - AI Agent sale directamente a Filtrar cierre. La cadena de verificación de grounding y AI Agent(reintento) permanece desconectada; no valida esta respuesta.
  - N/A.

- **Historial de cambios**:
  - 2026-10-16 (tema 46 + nombre del asistente): prompt v39. Incorpora {{NOMBRE_ASISTENTE}}: solo lo dice si el paciente pregunta cómo se llama; no se presenta ni firma, para evitar un saludo de contestador automático. Verificado el `systemMessage` con n8n-nativo: publicado = borrador; `updatedAt` `2026-10-16T20:23:45.429Z`.
  - 2026-10-16: `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md` (tema 48); prompt v38, pipeline 4 paso 4: los tres IDs para consultar disponibilidad salen de "Consultar mis turnos" de ese mismo mensaje, nunca de la memoria. Nodo leído del respaldo `respaldos-n8n/5ap95dap1xBGUVTw-2026-10-16-1328.json`, igual al publicado según el encargo; `updatedAt` de n8n-nativo: 2026-10-16T16:27:20.540Z.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z). Documentó
    — por error — la salida como conectada a `Verificar grounding`.
  - 2026-09-24 (L5b, corrección post-auditoría): corregido — la salida real
    va a `Filtrar cierre`; la cadena de verificación de grounding sigue
    desconectada. Verificado contra n8n de nuevo (modo `structure`).
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `systemMessage` con la regla 5 nueva (`motivo: "turno_no_encontrado"`) y la excepción en la regla 4 (v33). Revisada contra n8n (updatedAt 2026-10-03T00:02:34.978Z); tools y conexiones sin cambios.
  - 2026-10-03 (`Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md`): `systemMessage` pasa a la v34 (pipeline 9 "Consultar mis turnos", encuadre de cierre en Tono, uso de `sin_turnos` y `dia_semana`). Solo cambió el prompt (updatedAt 2026-10-03T04:07:41.441Z); no se releyó el resto del workflow.
  - 2026-10-12: tanda-renegociacion; Genera la respuesta del paciente. Prompt v37, pipeline 5: deriva con un motivo breve en palabras del paciente sin diagnosticar; dice que pasó la consulta a un dentista, sin prometer resolución ni plazo. Decisión 3: pasar cliente_id permite elegir al dentista del paciente. El motivo debe resumir su pedido sin diagnosticar; la respuesta no promete resolución ni plazo porque el aviso se ejecuta aparte. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:40.213Z`.

## Configuración de IA

- **Modelo**: `gpt-5.6-terra`, vía OpenAI Chat Model.
- **Temperature / parámetros de generación**: `{"promptCacheKey": "cerebro"}`.
- **System prompt**: `prompt de agentes/cerebro/prompt-cerebro.md (v39)`. Genera la respuesta del paciente. Prompt v39, pipeline 5: deriva con un motivo breve en palabras del paciente sin diagnosticar; dice que pasó la consulta a un dentista, sin prometer resolución ni plazo.
- **Tools adjuntas**: `Call 'Agendar turno'`, `Call 'Consultar mis turnos'`, `Call 'Cancelar turno'`, `Call 'Consultar disponibilidad'`, `Call 'Reagendar turno'`, `Call 'Derivar a dentista'`, `Call 'Guardar nombre completo'`; consultar la nota de cada tool para su función y contrato.
- **Memoria / contexto**: `Postgres Chat Memory`, configuración publicada:

```json
{
  "sessionIdType": "customKey",
  "sessionKey": "={{ $json.conversationId.toString() }}",
  "contextWindowLength": 15
}
```
