# Índice del flujo: Generar lista de compra

## Visión global

Genera listas, confirma su entrega antes de marcar y reintenta a las 13 y 17; recuerda listas pendientes y revisa críticos.

**Fuente**: `n8n-nativo.get_workflow_details`; `updatedAt: 2026-10-28T16:32:54.652Z`. En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).

## Nodos principales

- [01-schedule-trigger.md](<../../nodos/7-Stock/Generar lista de compra/01-schedule-trigger.md>) → `Schedule Trigger`.
- [02-avanzar-fechas-de-compra.md](<../../nodos/7-Stock/Generar lista de compra/02-avanzar-fechas-de-compra.md>) → `Avanzar fechas de compra`.
- [03-consultorios-que-compran-manana.md](<../../nodos/7-Stock/Generar lista de compra/03-consultorios-que-compran-manana.md>) → `Consultorios que compran mañana`.
- [04-call-generar-lista-de-compras.md](<../../nodos/7-Stock/Generar lista de compra/04-call-generar-lista-de-compras.md>) → `Call 'Generar lista de compras'`.
- [05-armar-mensaje-de-lista.md](<../../nodos/7-Stock/Generar lista de compra/05-armar-mensaje-de-lista.md>) → `Armar mensaje de lista`.
- [06-call-avisar-a-dentistas-del-consultorio.md](<../../nodos/7-Stock/Generar lista de compra/06-call-avisar-a-dentistas-del-consultorio.md>) → `Call 'Avisar a dentistas del consultorio'`.
- [07-listas-para-recordar.md](<../../nodos/7-Stock/Generar lista de compra/07-listas-para-recordar.md>) → `Listas para recordar`.
- [08-armar-recordatorio.md](<../../nodos/7-Stock/Generar lista de compra/08-armar-recordatorio.md>) → `Armar recordatorio`.
- [09-call-avisar-a-dentistas-del-consultorio-1.md](<../../nodos/7-Stock/Generar lista de compra/09-call-avisar-a-dentistas-del-consultorio-1.md>) → `Call 'Avisar a dentistas del consultorio'1`.
- [10-call-avisar-criticos.md](<../../nodos/7-Stock/Generar lista de compra/10-call-avisar-criticos.md>) → `Call 'Avisar críticos'`.
- [11-avisar-falla-de-lista-por-telegram.md](<../../nodos/7-Stock/Generar lista de compra/11-avisar-falla-de-lista-por-telegram.md>) → `Avisar falla de lista por telegram`.
- [12-le-llego-la-lista-a-alguien.md](<../../nodos/7-Stock/Generar lista de compra/12-le-llego-la-lista-a-alguien.md>) → `¿Le llegó la lista a alguien?`.
- [13-marcar-lista-enviada.md](<../../nodos/7-Stock/Generar lista de compra/13-marcar-lista-enviada.md>) → `Marcar lista enviada`.
- [14-avisar-lista-sin-entregar-por-telegram.md](<../../nodos/7-Stock/Generar lista de compra/14-avisar-lista-sin-entregar-por-telegram.md>) → `Avisar lista sin entregar por telegram`.
- [15-reintento-de-la-lista.md](<../../nodos/7-Stock/Generar lista de compra/15-reintento-de-la-lista.md>) → `Reintento de la lista`.
- [16-llego-el-recordatorio.md](<../../nodos/7-Stock/Generar lista de compra/16-llego-el-recordatorio.md>) → `¿Llegó el recordatorio?`.
- [17-marcar-recordatorio-enviado.md](<../../nodos/7-Stock/Generar lista de compra/17-marcar-recordatorio-enviado.md>) → `Marcar recordatorio enviado`.
- [18-avisar-recordatorio-sin-entregar-por-telegram.md](<../../nodos/7-Stock/Generar lista de compra/18-avisar-recordatorio-sin-entregar-por-telegram.md>) → `Avisar recordatorio sin entregar por telegram`.

## Conexiones y lógica

Zona de los horarios: America/Argentina/Buenos_Aires. La corrida de las 9 abre las tres ramas; Reintento de la lista (13 y 17) solo abre la rama de listas: no avanza fechas, no recuerda compras ni revisa críticos.

- **`Schedule Trigger` → `Avanzar fechas de compra`** (main, salida 0, entrada 0).
  - **Razón**: La corrida de las 9 abre esta rama independiente del cron.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`Avanzar fechas de compra` → `Consultorios que compran mañana`** (main, salida 0, entrada 0).
  - **Razón**: Selecciona consultorios con compra mañana, avisos activos e intervalo configurado cuya lista no se marcó como enviada. Ya no reserva lista_enviada_para antes de enviar.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`Consultorios que compran mañana` → `Call 'Generar lista de compras'`** (main, salida 0, entrada 0).
  - **Razón**: Genera las listas por consultorio. La salida 1 de error avisa por Telegram; la salida regular arma el mensaje con el resultado del generador.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`Call 'Generar lista de compras'` → `Armar mensaje de lista`** (main, salida 0, entrada 0).
  - **Razón**: Recupera el consultorio con itemMatching(i), arma la lista por proveedor y descarta resultados vacíos. Si no encuentra el consultorio, lanza un error en vez de asociarlo a otro ítem.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`Armar mensaje de lista` → `Call 'Avisar a dentistas del consultorio'`** (main, salida 0, entrada 0).
  - **Razón**: Envía la lista y espera el resultado. La cantidad enviados se evalúa antes de marcar la lista como entregada.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`Call 'Avisar a dentistas del consultorio'` → `¿Le llegó la lista a alguien?`** (main, salida 0, entrada 0).
  - **Razón**: Si enviados es mayor que 0, marca lista_enviada_para; si nadie recibió, avisa y mantiene disponible el reintento.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`¿Le llegó la lista a alguien?` → `Marcar lista enviada`** (main, salida 0, entrada 0).
  - **Razón**: Marca lista_enviada_para después de una entrega; exige que proxima_compra siga siendo mañana.
  - **Lógica**: enviados > 0 (true, salida 0); basta una entrega para marcar.

- **`¿Le llegó la lista a alguien?` → `Avisar lista sin entregar por telegram`** (main, salida 1, entrada 0).
  - **Razón**: Avisa que ningún dentista recibió la lista. La marca no se escribe y los reintentos de las 13 y 17 pueden volver a intentarlo.
  - **Lógica**: enviados igual a 0 o ausente (false, salida 1, validación loose); no se escribe la marca.

- **`Call 'Generar lista de compras'` → `Avisar falla de lista por telegram`** (main, salida 1, entrada 0).
  - **Razón**: Avisa que falló el generador de listas. No marca la lista como enviada; el errorWorkflow común sigue configurado para otros fallos.
  - **Lógica**: salida de error; los parámetros y condiciones literales están en la nota del nodo.

- **`Schedule Trigger` → `Listas para recordar`** (main, salida 0, entrada 0).
  - **Razón**: Lee listas programadas pendientes con al menos 47 horas y recordada_at nulo; agrupa IDs y proveedores por consultorio. No marca el recordatorio antes del envío.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`Listas para recordar` → `Armar recordatorio`** (main, salida 0, entrada 0).
  - **Razón**: Filtra ítems sin consultorio, conserva lista_ids y arma el texto del recordatorio.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`Armar recordatorio` → `Call 'Avisar a dentistas del consultorio'1`** (main, salida 0, entrada 0).
  - **Razón**: Envía el recordatorio y espera el resultado. Solo si enviados es mayor que 0 se marca recordada_at.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`Call 'Avisar a dentistas del consultorio'1` → `¿Llegó el recordatorio?`** (main, salida 0, entrada 0).
  - **Razón**: Con enviados mayor que 0 marca recordada_at; si nadie recibió avisa por Telegram sin marcar.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`¿Llegó el recordatorio?` → `Marcar recordatorio enviado`** (main, salida 0, entrada 0).
  - **Razón**: Marca recordada_at para los lista_ids recibidos, solo si todavía es nulo; ocurre después de una entrega.
  - **Lógica**: enviados > 0 (true, salida 0); basta una entrega para marcar.

- **`¿Llegó el recordatorio?` → `Avisar recordatorio sin entregar por telegram`** (main, salida 1, entrada 0).
  - **Razón**: Avisa que nadie recibió el recordatorio. Al no marcar recordada_at, queda disponible para una corrida posterior.
  - **Lógica**: enviados igual a 0 o ausente (false, salida 1, validación loose); no se escribe la marca.

- **`Schedule Trigger` → `Call 'Avisar críticos'`** (main, salida 0, entrada 0).
  - **Razón**: La corrida de las 9 abre esta rama independiente del cron.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

- **`Reintento de la lista` → `Consultorios que compran mañana`** (main, salida 0, entrada 0).
  - **Razón**: Selecciona consultorios con compra mañana, avisos activos e intervalo configurado cuya lista no se marcó como enviada. Ya no reserva lista_enviada_para antes de enviar.
  - **Lógica**: salida regular (0) → entrada 0; los parámetros literales están en la nota del nodo.

Las lecturas y marcas de esta tanda reintentan hasta 3 veces con 3000 ms entre intentos. Las marcas usan queryBatching: independently. Consultorios que compran mañana sin filas corta la rama de listas; Listas para recordar emite {} por alwaysOutputData y Armar recordatorio lo descarta. Los dos enviadores no tienen alwaysOutputData: si devuelven cero ítems, no corre el If siguiente.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Configuración |
|---|---|---|
| `Call 'Generar lista de compras'` | `01UuCF3kex78L22W` | options: `{"waitForSubWorkflow": true}`; onError: `continueErrorOutput` |
| `Call 'Avisar a dentistas del consultorio'` | `otYrSWpO3WHdnBSQ` | options: `{"waitForSubWorkflow": true}`; onError: `continueRegularOutput` |
| `Call 'Avisar a dentistas del consultorio'1` | `otYrSWpO3WHdnBSQ` | options: `{"waitForSubWorkflow": true}`; onError: `continueRegularOutput` |
| `Call 'Avisar críticos'` | `GQnLCLDo45VTzuBd` | options: `{"waitForSubWorkflow": true}`; onError: `continueRegularOutput` |
| `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | Errores de producción; no se dispara en pruebas manuales. |

## Estado actual del flujo

- **Implementados**: 18 nodos y 17 conexiones enumeradas individualmente.
- **En desarrollo**: Borrador apagado hasta el paso 46; no hay ejecución automática.
- **Pendientes**: Publicación y activación en el paso 46 con autorización de Dueño.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): marcas después de entregar, avisos de falla y reintentos a las 13 y 17; 17 conexiones cotejadas con el borrador. Sigue sin publicar hasta el paso 46.

- 2026-10-15: índice creado con nodos y conexiones leídos de n8n; no se ejecutó ni publicó ningún workflow.
- 2026-11-03: nodos y conexiones cotejados uno por uno con n8n-nativo; mantenimiento de tanda 4.
