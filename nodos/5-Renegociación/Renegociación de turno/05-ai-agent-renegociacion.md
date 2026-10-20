# Nodo 05: AI Agent

- **ID en n8n**: `f3b0b931-ef52-4299-822c-db75cf6f72f8`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: `@n8n/n8n-nodes-langchain.agent`, v3.1.
- **Nombre visible**: AI Agent
- **Grupo funcional**: 5-Renegociación — Renegociación de turno.
- **Estado**: Productivo.

- **Descripción**: Negocia reagendar o cancelar el turno identificado. Prompt v13: apertura sin afirmar que el turno ya se movió, motivo general y datos fijos de la clínica; no promete averiguar datos en un rato.

- **Rol en el sistema**: Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente.

- **Credenciales**:
  - N/A.

- **Entradas**: Ítem de Contexto temporal: `content`, `conversation_id`, `account_id`, `telefono`, `nombre`, `cliente_id`, `turno_id`, `es_inicio`, `dentista_id`, `tratamiento_id`, `contextoTemporal`, `horario_atencion`; modelo, memoria y tres tools por puertos IA.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "promptType": "define",
  "text": "={{ $json.content }}",
  "options": {
    "systemMessage": "Referencia: prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md (v13)"
  }
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ $json.content }}
```

- **Comportamiento**: Negocia reagendar o cancelar el turno identificado. Prompt v13: apertura sin afirmar que el turno ya se movió, motivo general y datos fijos de la clínica; no promete averiguar datos en un rato.

- **Salidas**: `{ output: string }`, que puede contener `NO_RESPONDER`. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `OpenAI Chat Model` | `ai_languageModel` / 0 | `AI Agent` / 0 |
  | `Postgres Chat Memory` | `ai_memory` / 0 | `AI Agent` / 0 |
  | `Call 'Reagendar turno'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Consultar disponibilidad'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Contexto temporal` | `main` / 0 | `AI Agent` / 0 |
  | `Call 'Cancelar turno (renegociación)'` | `ai_tool` / 0 | `AI Agent` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `AI Agent` | `main` / 0 | `Filtrar cierre` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Regla 11: responde dirección (`{{DIRECCION}}`) y horario variable del dentista (`{{ $json.horario_atencion }}`), y retoma el turno. Otros datos: decir que no los tiene a mano; sin prometer averiguarlos. La apertura no repite el motivo personal del dentista.
  - N/A.

- **Historial de cambios**:
  - 2026-10-20: Horario del dentista desde horarios_atencion vía horarios_atencion_texto y Traer horario del dentista. Regla 11 usa el horario variable; regla 10 busca dias_que_atiende cuando atiende_ese_dia=false. Si no tiene días cargados, ofrece cancelar sin prometer un llamado. Publicado v13; horario variable y sin {{HORARIO}}. Actualización documental, sin modificar prompt.
  - 2026-10-16 (tema 46 + nombre del asistente): prompt v12. Reemplaza Dentech por {{NOMBRE_CLINICA}} para identificar a la clínica ante el paciente; {{NOMBRE_ASISTENTE}} solo se dice si pregunta cómo se llama, sin presentación ni firma para evitar un saludo de contestador automático. Verificado el `systemMessage` con n8n-nativo: publicado = borrador; `updatedAt` `2026-10-16T20:23:45.705Z`.
  - 2026-08-11: nodo creado con systemMessage placeholder (paso 4 del plan).
  - 2026-08-11: prompt real pegado (paso 7), incluyendo el fix de `dentista_id`/`tratamiento_id` fijos en `Call 'Consultar disponibilidad'`.
  - 2026-08-11: confirmado en producción negociando de punta a punta hasta un reagendo real (ejecuciones `3411`→`3419`, turno `38`).
  - 2026-08-11 (regla 7): se agrega al prompt la detección de cierre (`NO_RESPONDER`) — el `Filter` "Filtrar cierre" ya estaba armado en n8n desde antes.
  - 2026-09-08 (v3, doc `defensa-de-seguridad.md`): párrafo de seguridad nuevo.
  - 2026-09-07 (v4): estructura híbrida (headers `##`), variables movidas a `## Contexto de esta conversación` al final.
  - 2026-09-08 (v5): regla 2 (hora puntual no libre) y regla 4 (alternativas propias) más proactivas; `## Tono` con frase de encuadre.
  - 2026-09-09 (v6, doc 4 `4-cancelar-desde-renegociacion.md`): tool nueva `Call 'Cancelar turno (renegociación)'` + regla 8 + guardrail "no afirmar sin herramienta".
  - 2026-09-09 (v7, `ruteo-renegociacion-multiturno.md`): regla 9 (pedido fuera de este reagendo).
  - 2026-09-16 (v8): regla 10 (respuesta abierta sobre el día) + cambio de modelo `gpt-5.6-luna`/high → `gpt-5.6-terra`/low.
  - 2026-09-16 (v9): se agrega `contextoTemporal` interpolado + sección "Resolución de fechas ambiguas".
  - 2026-09-16 (v10): cruce contra `prompt-cerebro.md`/`prompt-asesor-dentista.md` — se agrega `## Seguridad` (dato de disponibilidad no reusable de mensajes propios), ajuste de regla 10, ampliación de "Resolución de fechas ambiguas".
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 13 a 05; corregidas las conexiones (pasa por `Filtrar cierre`, nota 09), el modelo/reasoningEffort, las tools (se suma `Call 'Cancelar turno (renegociación)'`) y el resumen de reglas del prompt (6 → 10).
  - 2026-10-12: tanda-renegociacion; Negocia reagendar o cancelar el turno identificado. Prompt v11: apertura sin afirmar que el turno ya se movió, motivo general y datos fijos de la clínica; no promete averiguar datos en un rato. Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:37.942Z`.

## Configuración de IA

- **Modelo**: `gpt-5.6-terra`, vía OpenAI Chat Model.
- **Temperature / parámetros de generación**: `{"reasoningEffort": "low", "promptCacheKey": "renegociación"}`.
- **System prompt**: `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md (v12)`. Negocia reagendar o cancelar el turno identificado. Prompt v13: apertura sin afirmar que el turno ya se movió, motivo general y datos fijos de la clínica; no promete averiguar datos en un rato.
- **Tools adjuntas**: `Call 'Reagendar turno'`, `Call 'Consultar disponibilidad'`, `Call 'Cancelar turno (renegociación)'`; consultar la nota de cada tool para su función y contrato.
- **Memoria / contexto**: `Postgres Chat Memory`, configuración publicada:

```json
{
  "sessionIdType": "customKey",
  "sessionKey": "={{ $json.conversation_id }}",
  "contextWindowLength": 25
}
```

## Horario por dentista — publicado v13

Horario del dentista desde horarios_atencion vía horarios_atencion_texto y Traer horario del dentista. Regla 11 usa el horario variable; regla 10 busca dias_que_atiende cuando atiende_ese_dia=false. Si no tiene días cargados, ofrece cancelar sin prometer un llamado. El horario está en el bloque variable final, `Contexto de esta conversación`; `{{HORARIO}}` salió del cuerpo publicado. La ausencia de ese marcador se comprobó en el `systemMessage` real.

Línea literal del bloque variable:

```text
Horario de atención de este dentista: {{ $json.horario_atencion }}.
```

- **Referencia del prompt**: `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md` (v13). n8n no incluye el encabezado de versión; la identificación se cruza con el contenido del publicado y la referencia. El cuerpo coincide con la copia local preparada en _para-pegar (comparación de checksum del texto completo, sin modificarla).
- **Lectura**: n8n-nativo, 2026-10-20; `updatedAt` `2026-10-18T19:24:55.129Z`; `activeVersionId` `0f0ef299-f921-4070-9ca5-36e5786c4dad`; publicado = borrador.
- **Contexto**: el trigger pasa a Traer horario del dentista y luego a Contexto temporal, que recupera `...trigger` por nombre y suma horario_atencion; conserva conversation_id/account_id para memoria y tools.
