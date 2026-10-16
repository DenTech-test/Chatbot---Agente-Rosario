# Índice del flujo: Generar lista de compra

## Visión global

Cron diario de las 09:00: avanza fechas vencidas, reserva y genera la lista para mañana, la envía y recuerda una única vez las listas pendientes de al menos 47 horas. Una rama independiente revisa críticos. Se documenta el borrador sin publicar: la activación corresponde al paso 46.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

## Nodos principales

- [01-schedule-trigger.md](<../../nodos/7-Stock/Generar lista de compra/01-schedule-trigger.md>) → Programa una pasada diaria a las 09:00 hora Argentina. El borrador sigue sin publicar: no corre automáticamente hasta el paso 46.
- [02-avanzar-fechas-de-compra.md](<../../nodos/7-Stock/Generar lista de compra/02-avanzar-fechas-de-compra.md>) → Adelanta proxima_compra vencida o de hoy hasta la primera fecha futura usando floor(diferencia/dias_entre_compras)+1. No depende de que alguien confirme una compra ni del interruptor de avisos.
- [03-consultorios-que-compran-manana.md](<../../nodos/7-Stock/Generar lista de compra/03-consultorios-que-compran-manana.md>) → Reserva lista_enviada_para con UPDATE RETURNING antes de generar. Exige compra mañana, intervalo configurado, avisos activos y marca distinta; repetir el cron no reenvía la lista del mismo día de compra.
- [04-call-generar-lista-de-compras.md](<../../nodos/7-Stock/Generar lista de compra/04-call-generar-lista-de-compras.md>) → Llama una vez por consultorio al generador en plural y espera su respuesta; si Postgres emite success sin consultorio puede hacer una llamada vacía sin generar listas.
- [05-armar-mensaje-de-lista.md](<../../nodos/7-Stock/Generar lista de compra/05-armar-mensaje-de-lista.md>) → Arma lista por proveedor con cantidades en unidad de compra y cómo confirmar con excepciones. Si hay consultorio y cero listas dice que mañana no hace falta comprar; sin resultado o consultorio descarta el ítem y no envía.
- [06-call-avisar-a-dentistas-del-consultorio.md](<../../nodos/7-Stock/Generar lista de compra/06-call-avisar-a-dentistas-del-consultorio.md>) → Envía la lista de mañana a todos los dentistas del consultorio; mode each, espera el resultado.
- [07-listas-para-recordar.md](<../../nodos/7-Stock/Generar lista de compra/07-listas-para-recordar.md>) → Marca recordada_at antes de enviar para listas programadas pendientes de al menos 47 horas, una única vez y solo con avisos activos. Agrupa los proveedores por consultorio.
- [08-armar-recordatorio.md](<../../nodos/7-Stock/Generar lista de compra/08-armar-recordatorio.md>) → Filtra ítems sin consultorio y pregunta si pudieron hacer la compra; pide compré todo y los cambios. Con cero resultados devuelve [] y evita envíos vacíos.
- [09-call-avisar-a-dentistas-del-consultorio-1.md](<../../nodos/7-Stock/Generar lista de compra/09-call-avisar-a-dentistas-del-consultorio-1.md>) → Envía el recordatorio único a todos los dentistas; mode each, espera el resultado.
- [10-call-avisar-criticos.md](<../../nodos/7-Stock/Generar lista de compra/10-call-avisar-criticos.md>) → En una rama independiente de la lista y los recordatorios, revisa críticos globales. Usa mode once y espera; a las 09:00 cae dentro de la ventana de alertas.

## Conexiones y lógica

- **`Consultorios que compran mañana` → `Call 'Generar lista de compras'`** (main, output 0, entrada 0).
  - **Razón**: Llama una vez por consultorio al generador en plural y espera su respuesta; si Postgres emite success sin consultorio puede hacer una llamada vacía sin generar listas.
  - **Lógica**: salida regular al destino indicado.

- **`Schedule Trigger` → `Avanzar fechas de compra`** (main, output 0, entrada 0).
  - **Razón**: Adelanta proxima_compra vencida o de hoy hasta la primera fecha futura usando floor(diferencia/dias_entre_compras)+1. No depende de que alguien confirme una compra ni del interruptor de avisos.
  - **Lógica**: salida regular al destino indicado.

- **`Schedule Trigger` → `Listas para recordar`** (main, output 0, entrada 0).
  - **Razón**: Marca recordada_at antes de enviar para listas programadas pendientes de al menos 47 horas, una única vez y solo con avisos activos. Agrupa los proveedores por consultorio.
  - **Lógica**: salida regular al destino indicado.

- **`Schedule Trigger` → `Call 'Avisar críticos'`** (main, output 0, entrada 0).
  - **Razón**: En una rama independiente de la lista y los recordatorios, revisa críticos globales. Usa mode once y espera; a las 09:00 cae dentro de la ventana de alertas.
  - **Lógica**: salida regular al destino indicado.

- **`Avanzar fechas de compra` → `Consultorios que compran mañana`** (main, output 0, entrada 0).
  - **Razón**: Reserva lista_enviada_para con UPDATE RETURNING antes de generar. Exige compra mañana, intervalo configurado, avisos activos y marca distinta; repetir el cron no reenvía la lista del mismo día de compra.
  - **Lógica**: salida regular al destino indicado.

- **`Call 'Generar lista de compras'` → `Armar mensaje de lista`** (main, output 0, entrada 0).
  - **Razón**: Arma lista por proveedor con cantidades en unidad de compra y cómo confirmar con excepciones. Si hay consultorio y cero listas dice que mañana no hace falta comprar; sin resultado o consultorio descarta el ítem y no envía.
  - **Lógica**: salida regular al destino indicado.

- **`Armar mensaje de lista` → `Call 'Avisar a dentistas del consultorio'`** (main, output 0, entrada 0).
  - **Razón**: Envía la lista de mañana a todos los dentistas del consultorio; mode each, espera el resultado.
  - **Lógica**: salida regular al destino indicado.

- **`Listas para recordar` → `Armar recordatorio`** (main, output 0, entrada 0).
  - **Razón**: Filtra ítems sin consultorio y pregunta si pudieron hacer la compra; pide compré todo y los cambios. Con cero resultados devuelve [] y evita envíos vacíos.
  - **Lógica**: salida regular al destino indicado.

- **`Armar recordatorio` → `Call 'Avisar a dentistas del consultorio'1`** (main, output 0, entrada 0).
  - **Razón**: Envía el recordatorio único a todos los dentistas; mode each, espera el resultado.
  - **Lógica**: salida regular al destino indicado.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Modo / espera |
|---|---|---|
| `Call 'Generar lista de compras'` | Generar lista de compras (`01UuCF3kex78L22W`) | `each` / `waitForSubWorkflow: true` |
| `Call 'Avisar a dentistas del consultorio'` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | `each` / `waitForSubWorkflow: true` |
| `Call 'Avisar a dentistas del consultorio'1` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | `each` / `waitForSubWorkflow: true` |
| `Call 'Avisar críticos'` | Avisar críticos (`GQnLCLDo45VTzuBd`) | `once` / `waitForSubWorkflow: true` |

## Estado actual del flujo

- **Implementados**: 10 nodos; 9 conexiones, enumeradas arriba. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.
- **En desarrollo**: N/A.
- **Pendientes**: paso 46: configurar errorWorkflow y publicar/activar con autorización de Dueño.

## Historial de cambios

- 2026-10-15: índice creado con nodos y conexiones leídos de n8n; no se ejecutó ni publicó ningún workflow.
