# Índice del flujo: Avisar a dentistas del consultorio

## Visión global

Centraliza avisos de stock a los dentistas del consultorio. Respeta el interruptor de avisos y permite excluir al que confirmó la compra. Devuelve el número de dentistas encontrados y envíos exitosos para que críticos pueda reintentar.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:39:34.986Z`. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/01-when-executed-by-another-workflow.md>) → Recibe consultorio_id, texto y excepto_dentista_id; centraliza el envío de listas, confirmaciones y alertas.
- [02-dentistas-del-consultorio.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/02-dentistas-del-consultorio.md>) → Busca dentistas del consultorio con avisos_stock_activos y su conversación más reciente en mensajes_historial; excluye al dentista indicado (0 no excluye a nadie).
- [03-hay-a-quien-avisar.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/03-hay-a-quien-avisar.md>) → Exige dentista_id y texto no vacío. Verdadero recorre dentistas; falso devuelve el resumen sin enviar.
- [04-loop-over-items.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/04-loop-over-items.md>) → Procesa de a un dentista (batchSize 1). Output 0 termina en Resumen; output 1 procesa el destinatario y vuelve al loop.
- [05-resumen.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/05-resumen.md>) → Devuelve un ítem {ok: true, dentistas, enviados}; enviados suma las salidas 0 de Enviar al dentista en todas las corridas del loop, incluso si luego falla el historial.
- [06-tiene-conversacion.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/06-tiene-conversacion.md>) → Comprueba conversation_id como texto. Si existe envía por Chatwoot; si no, informa por Telegram cómo iniciar el chat.
- [07-enviar-al-dentista.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/07-enviar-al-dentista.md>) → Envía texto al hilo de Chatwoot. La salida 0 guarda historial; la salida 1 avisa la falla por Telegram.
- [08-avisar-sin-conversacion.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/08-avisar-sin-conversacion.md>) → Avisa a Dueño que la clínica debe pedir al dentista que mande un hola al asistente una sola vez; vuelve al loop.
- [09-guardar-en-el-historial.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/09-guardar-en-el-historial.md>) → Inserta el aviso como assistant en mensajes_historial con teléfono y conversación del destinatario; vuelve al loop aunque falle.
- [10-avisar-falla-de-envio.md](<../../nodos/7-Stock/Avisar a dentistas del consultorio/10-avisar-falla-de-envio.md>) → Avisa a Dueño de la falla de Chatwoot y qué hacer: si se repite, revisar Chatwoot; los críticos se reintentan en otra pasada. Vuelve al loop.

## Conexiones y lógica

- **`When Executed by Another Workflow` → `Dentistas del consultorio`** (main, output 0, entrada 0).
  - **Razón**: Busca dentistas del consultorio con avisos_stock_activos y su conversación más reciente en mensajes_historial; excluye al dentista indicado (0 no excluye a nadie).
  - **Lógica**: salida regular al destino indicado.

- **`Dentistas del consultorio` → `¿Hay a quién avisar?`** (main, output 0, entrada 0).
  - **Razón**: Exige dentista_id y texto no vacío. Verdadero recorre dentistas; falso devuelve el resumen sin enviar.
  - **Lógica**: salida regular al destino indicado.

- **`¿Hay a quién avisar?` → `Loop Over Items`** (main, output 0, entrada 0).
  - **Razón**: Procesa de a un dentista (batchSize 1). Output 0 termina en Resumen; output 1 procesa el destinatario y vuelve al loop.
  - **Lógica**: condiciones verdaderas; ver condiciones literales en la nota de origen.

- **`¿Hay a quién avisar?` → `Resumen`** (main, output 1, entrada 0).
  - **Razón**: Devuelve un ítem {ok: true, dentistas, enviados}; enviados suma las salidas 0 de Enviar al dentista en todas las corridas del loop, incluso si luego falla el historial.
  - **Lógica**: condiciones falsas; ver condiciones literales en la nota de origen.

- **`Loop Over Items` → `Resumen`** (main, output 0, entrada 0).
  - **Razón**: Devuelve un ítem {ok: true, dentistas, enviados}; enviados suma las salidas 0 de Enviar al dentista en todas las corridas del loop, incluso si luego falla el historial.
  - **Lógica**: fin del loop.

- **`Loop Over Items` → `¿Tiene conversación?`** (main, output 1, entrada 0).
  - **Razón**: Comprueba conversation_id como texto. Si existe envía por Chatwoot; si no, informa por Telegram cómo iniciar el chat.
  - **Lógica**: siguiente dentista.

- **`¿Tiene conversación?` → `Enviar al dentista`** (main, output 0, entrada 0).
  - **Razón**: Envía texto al hilo de Chatwoot. La salida 0 guarda historial; la salida 1 avisa la falla por Telegram.
  - **Lógica**: condiciones verdaderas; ver condiciones literales en la nota de origen.

- **`¿Tiene conversación?` → `Avisar sin conversación`** (main, output 1, entrada 0).
  - **Razón**: Avisa a Dueño que la clínica debe pedir al dentista que mande un hola al asistente una sola vez; vuelve al loop.
  - **Lógica**: condiciones falsas; ver condiciones literales en la nota de origen.

- **`Enviar al dentista` → `Guardar en el historial`** (main, output 0, entrada 0).
  - **Razón**: Inserta el aviso como assistant en mensajes_historial con teléfono y conversación del destinatario; vuelve al loop aunque falle.
  - **Lógica**: salida exitosa.

- **`Enviar al dentista` → `Avisar falla de envío`** (main, output 1, entrada 0).
  - **Razón**: Avisa a Dueño de la falla de Chatwoot y qué hacer: si se repite, revisar Chatwoot; los críticos se reintentan en otra pasada. Vuelve al loop.
  - **Lógica**: error de envío.

- **`Avisar sin conversación` → `Loop Over Items`** (main, output 0, entrada 0).
  - **Razón**: Procesa de a un dentista (batchSize 1). Output 0 termina en Resumen; output 1 procesa el destinatario y vuelve al loop.
  - **Lógica**: salida regular al destino indicado.

- **`Guardar en el historial` → `Loop Over Items`** (main, output 0, entrada 0).
  - **Razón**: Procesa de a un dentista (batchSize 1). Output 0 termina en Resumen; output 1 procesa el destinatario y vuelve al loop.
  - **Lógica**: salida regular al destino indicado.

- **`Avisar falla de envío` → `Loop Over Items`** (main, output 0, entrada 0).
  - **Razón**: Procesa de a un dentista (batchSize 1). Output 0 termina en Resumen; output 1 procesa el destinatario y vuelve al loop.
  - **Lógica**: salida regular al destino indicado.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Modo / espera |
|---|---|---|
| N/A | N/A | N/A |

## Estado actual del flujo

- **Implementados**: 10 nodos; 13 conexiones, enumeradas arriba. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).
- **En desarrollo**: N/A.
- **Pendientes**: los gotchas y límites indicados en cada nota.

## Historial de cambios

- 2026-10-15: índice creado con nodos y conexiones leídos de n8n; no se ejecutó ni publicó ningún workflow.
