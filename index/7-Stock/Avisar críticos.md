# Índice del flujo: Avisar críticos

## Visión global

Detecta insumos críticos en Comprar ya usando estado_compra_insumos y avisa por consultorio dentro de 08:00–21:00. Conserva una marca por insumo para no repetir; la limpia cuando se recupera o si nadie recibió el aviso.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:53.889Z`. Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/7-Stock/Avisar críticos/01-when-executed-by-another-workflow.md>) → Acepta passthrough; no exige inputs y revisa todos los consultorios, no solo el que originó la sincronización.
- [02-rearmar-avisos.md](<../../nodos/7-Stock/Avisar críticos/02-rearmar-avisos.md>) → Limpia alerta_critico_at de insumos que ya no están en Comprar ya según estado_compra_insumos; habilita un aviso futuro si vuelven a caer.
- [03-marcar-criticos-nuevos.md](<../../nodos/7-Stock/Avisar críticos/03-marcar-criticos-nuevos.md>) → Marca y agrupa insumos activos, críticos y sin alerta anterior de consultorios con avisos activos, estado Comprar ya, entre 08:00 y 21:00 hora Argentina (límites inclusivos). La marca se toma antes del envío para no repetir avisos simultáneos.
- [04-armar-aviso-de-criticos.md](<../../nodos/7-Stock/Avisar críticos/04-armar-aviso-de-criticos.md>) → Arma un mensaje por consultorio con stock y días estimados. Sin críticos devuelve un ítem de consultorio 0, texto vacío e insumo_ids vacío para conservar la respuesta del sub-workflow.
- [05-call-avisar-a-dentistas-del-consultorio.md](<../../nodos/7-Stock/Avisar críticos/05-call-avisar-a-dentistas-del-consultorio.md>) → Envía por consultorio con mode each y espera para saber cuántos destinatarios lo recibieron; excepto_dentista_id 0 incluye a todos.
- [06-juntar-no-enviados.md](<../../nodos/7-Stock/Avisar críticos/06-juntar-no-enviados.md>) → Empareja avisos y respuestas por posición. Si enviados no es mayor que 0, junta todos sus insumo_ids para desmarcarlos; un destinatario exitoso alcanza para conservar la marca.
- [07-desmarcar-no-enviados.md](<../../nodos/7-Stock/Avisar críticos/07-desmarcar-no-enviados.md>) → Limpia alerta_critico_at de los IDs cuyo aviso no recibió nadie: se reintentan en la próxima sincronización o cron.
- [08-resumen.md](<../../nodos/7-Stock/Avisar críticos/08-resumen.md>) → Devuelve un solo ítem {ok: true, avisos, a_reintentar}; a_reintentar cuenta insumos desmarcados, no dentistas.

## Conexiones y lógica

- **`When Executed by Another Workflow` → `Rearmar avisos`** (main, output 0, entrada 0).
  - **Razón**: Limpia alerta_critico_at de insumos que ya no están en Comprar ya según estado_compra_insumos; habilita un aviso futuro si vuelven a caer.
  - **Lógica**: salida regular al destino indicado.

- **`Rearmar avisos` → `Marcar críticos nuevos`** (main, output 0, entrada 0).
  - **Razón**: Marca y agrupa insumos activos, críticos y sin alerta anterior de consultorios con avisos activos, estado Comprar ya, entre 08:00 y 21:00 hora Argentina (límites inclusivos). La marca se toma antes del envío para no repetir avisos simultáneos.
  - **Lógica**: salida regular al destino indicado.

- **`Marcar críticos nuevos` → `Armar aviso de críticos`** (main, output 0, entrada 0).
  - **Razón**: Arma un mensaje por consultorio con stock y días estimados. Sin críticos devuelve un ítem de consultorio 0, texto vacío e insumo_ids vacío para conservar la respuesta del sub-workflow.
  - **Lógica**: salida regular al destino indicado.

- **`Armar aviso de críticos` → `Call 'Avisar a dentistas del consultorio'`** (main, output 0, entrada 0).
  - **Razón**: Envía por consultorio con mode each y espera para saber cuántos destinatarios lo recibieron; excepto_dentista_id 0 incluye a todos.
  - **Lógica**: salida regular al destino indicado.

- **`Call 'Avisar a dentistas del consultorio'` → `Juntar no enviados`** (main, output 0, entrada 0).
  - **Razón**: Empareja avisos y respuestas por posición. Si enviados no es mayor que 0, junta todos sus insumo_ids para desmarcarlos; un destinatario exitoso alcanza para conservar la marca.
  - **Lógica**: salida regular al destino indicado.

- **`Juntar no enviados` → `Desmarcar no enviados`** (main, output 0, entrada 0).
  - **Razón**: Limpia alerta_critico_at de los IDs cuyo aviso no recibió nadie: se reintentan en la próxima sincronización o cron.
  - **Lógica**: salida regular al destino indicado.

- **`Desmarcar no enviados` → `Resumen`** (main, output 0, entrada 0).
  - **Razón**: Devuelve un solo ítem {ok: true, avisos, a_reintentar}; a_reintentar cuenta insumos desmarcados, no dentistas.
  - **Lógica**: salida regular al destino indicado.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Modo / espera |
|---|---|---|
| `Call 'Avisar a dentistas del consultorio'` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | `each` / `waitForSubWorkflow: true` |

## Estado actual del flujo

- **Implementados**: 8 nodos; 7 conexiones, enumeradas arriba. Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).
- **En desarrollo**: N/A.
- **Pendientes**: los gotchas y límites indicados en cada nota.

## Historial de cambios

- 2026-10-15: índice creado con nodos y conexiones leídos de n8n; no se ejecutó ni publicó ningún workflow.
