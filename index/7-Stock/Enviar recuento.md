# Índice del flujo: Enviar recuento

## Visión global

Agrupa los insumos por dentista, distingue error de consulta y lista vacía y envía un único pedido de recuento o aviso por vuelta.

**Fuente**: `n8n-nativo.get_workflow_details`; `updatedAt: 2026-11-01T01:39:09.003Z`. En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).

## Nodos principales

- [01-schedule-trigger.md](<../../nodos/7-Stock/Enviar recuento/01-schedule-trigger.md>) → `Schedule Trigger`.
- [02-dentistas-a-revisar.md](<../../nodos/7-Stock/Enviar recuento/02-dentistas-a-revisar.md>) → `Dentistas a revisar`.
- [03-loop-over-items1.md](<../../nodos/7-Stock/Enviar recuento/03-loop-over-items1.md>) → `Loop Over Items1`.
- [04-insumos-a-recortar.md](<../../nodos/7-Stock/Enviar recuento/04-insumos-a-recortar.md>) → `Insumos a recortar`.
- [05-tiene-conversacion.md](<../../nodos/7-Stock/Enviar recuento/05-tiene-conversacion.md>) → `¿Tiene conversación?`.
- [06-armar-mensaje-de-recuento.md](<../../nodos/7-Stock/Enviar recuento/06-armar-mensaje-de-recuento.md>) → `Armar mensaje de recuento`.
- [07-enviar-recuento-al-dentista1.md](<../../nodos/7-Stock/Enviar recuento/07-enviar-recuento-al-dentista1.md>) → `Enviar recuento al dentista1`.
- [08-guardar-recuento-en-el-historial.md](<../../nodos/7-Stock/Enviar recuento/08-guardar-recuento-en-el-historial.md>) → `Guardar recuento en el historial`.
- [09-avisar-gap-por-telegram.md](<../../nodos/7-Stock/Enviar recuento/09-avisar-gap-por-telegram.md>) → `Avisar gap por telegram`.
- [10-avisar-falla-de-envio-por-telegram.md](<../../nodos/7-Stock/Enviar recuento/10-avisar-falla-de-envio-por-telegram.md>) → `Avisar falla de envío por telegram`.
- [11-agrupar-insumos.md](<../../nodos/7-Stock/Enviar recuento/11-agrupar-insumos.md>) → `Agrupar insumos`.
- [12-hay-insumos.md](<../../nodos/7-Stock/Enviar recuento/12-hay-insumos.md>) → `¿Hay insumos?`.
- [13-avisar-falla-de-insumos-por-telegram.md](<../../nodos/7-Stock/Enviar recuento/13-avisar-falla-de-insumos-por-telegram.md>) → `Avisar falla de insumos por telegram`.
- [14-fallo-la-consulta-de-insumos.md](<../../nodos/7-Stock/Enviar recuento/14-fallo-la-consulta-de-insumos.md>) → `¿Falló la consulta de insumos?`.

## Conexiones y lógica

- **`Schedule Trigger` → `Dentistas a revisar`** (main, salida 0, entrada 0).
  - **Razón**: Consulta los dentistas habilitados para el proceso. Sin filas, no tiene alwaysOutputData y el flujo se corta antes del loop.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Dentistas a revisar` → `Loop Over Items1`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta. La rama loop consulta insumos; las ramas sin insumos, de error y de envío terminan volviendo al loop. done no tiene destino.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Loop Over Items1` → `Insumos a recortar`** (main, salida 1, entrada 0).
  - **Razón**: Consulta los insumos activos del consultorio y clasifica numero o estado. Un error sale por la salida regular como error y se evalúa después de agrupar; con cero filas emite {}.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Insumos a recortar` → `Agrupar insumos`** (main, salida 0, entrada 0).
  - **Razón**: Reduce todos los ítems a uno por dentista: fallo, total, numeros y estados. Si algún ítem contiene error, fallo es true y no se arma una lista parcial.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Agrupar insumos` → `¿Falló la consulta de insumos?`** (main, salida 0, entrada 0).
  - **Razón**: Evalúa fallo después de Agrupar insumos. True manda un solo aviso de consulta y vuelve al loop; false revisa si hay insumos.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Falló la consulta de insumos?` → `Avisar falla de insumos por telegram`** (main, salida 0, entrada 0).
  - **Razón**: Avisa una vez por dentista que falló la consulta de insumos. Continúa por la salida regular y devuelve el control al loop incluso si Telegram falla.
  - **Lógica**: True; los parámetros y condiciones literales están en la nota del nodo.

- **`Avisar falla de insumos por telegram` → `Loop Over Items1`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta. La rama loop consulta insumos; las ramas sin insumos, de error y de envío terminan volviendo al loop. done no tiene destino.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Falló la consulta de insumos?` → `¿Hay insumos?`** (main, salida 1, entrada 0).
  - **Razón**: Con total mayor que 0 verifica conversación. Con total 0 vuelve al loop sin mandar recuento ni aviso de falta de conversación.
  - **Lógica**: False; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Hay insumos?` → `¿Tiene conversación?`** (main, salida 0, entrada 0).
  - **Razón**: Verifica que conversation_id del dentista actual no esté vacío; true arma el mensaje y false avisa por Telegram. En el recuento recibe un solo ítem agrupado por dentista.
  - **Lógica**: True; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Tiene conversación?` → `Armar mensaje de recuento`** (main, salida 0, entrada 0).
  - **Razón**: Forma el mensaje a partir de numeros y estados ya agrupados. Lee el nombre de Loop Over Items1 con first(); produce mensajeRecuento.
  - **Lógica**: True; los parámetros y condiciones literales están en la nota del nodo.

- **`Armar mensaje de recuento` → `Enviar recuento al dentista1`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Enviar recuento al dentista1` → `Guardar recuento en el historial`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Guardar recuento en el historial` → `Loop Over Items1`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta. La rama loop consulta insumos; las ramas sin insumos, de error y de envío terminan volviendo al loop. done no tiene destino.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Enviar recuento al dentista1` → `Avisar falla de envío por telegram`** (main, salida 1, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida de error; los parámetros y condiciones literales están en la nota del nodo.

- **`Avisar falla de envío por telegram` → `Loop Over Items1`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta. La rama loop consulta insumos; las ramas sin insumos, de error y de envío terminan volviendo al loop. done no tiene destino.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Tiene conversación?` → `Avisar gap por telegram`** (main, salida 1, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: False; los parámetros y condiciones literales están en la nota del nodo.

- **`Avisar gap por telegram` → `Loop Over Items1`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta. La rama loop consulta insumos; las ramas sin insumos, de error y de envío terminan volviendo al loop. done no tiene destino.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Hay insumos?` → `Loop Over Items1`** (main, salida 1, entrada 0).
  - **Razón**: Procesa un dentista por vuelta. La rama loop consulta insumos; las ramas sin insumos, de error y de envío terminan volviendo al loop. done no tiene destino.
  - **Lógica**: False; los parámetros y condiciones literales están en la nota del nodo.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Configuración |
|---|---|---|
| `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | Errores de producción; no se dispara en pruebas manuales. |

## Estado actual del flujo

- **Implementados**: 14 nodos y 18 conexiones enumeradas individualmente.
- **En desarrollo**: Borrador apagado hasta el paso 46; no hay ejecución automática.
- **Pendientes**: Publicación y activación en el paso 46 con autorización de Dueño.

## Historial de cambios

- 2026-09-22 (paso 36): workflow creado copiando `Enviar cierre de día`; 4 bugs de la copia corregidos.
- 2026-09-28 (L10c): índice nuevo, escrito contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
- 2026-09-28 (L11b): corrección post-auditoría: anotado el bug del nombre del Loop en `Armar mensaje de recuento` (tema 21) en "Pendientes".
- 2026-11-03: nodos y conexiones cotejados uno por uno con n8n-nativo; mantenimiento de tanda 4.
