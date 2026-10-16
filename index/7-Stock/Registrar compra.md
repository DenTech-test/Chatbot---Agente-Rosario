# Índice del flujo: Registrar compra

## Visión global

Confirma listas y excepciones en una sola operación SQL, convierte cantidades a unidades de consumo, suma stock una sola vez y avisa al resto del consultorio. Refresca Sheets aun cuando no haya listas ganadas.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:28.451Z`. Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/7-Stock/Registrar compra/01-when-executed-by-another-workflow.md>) → Recibe dentista_id, lista_ids y excepciones [{item_id, cantidad}] en unidades de compra.
- [02-registrar-compra.md](<../../nodos/7-Stock/Registrar compra/02-registrar-compra.md>) → Registra en una sola sentencia SQL: valida excepciones y consultorio, cierra listas pendientes ganadas, fija cantidades recibidas, inserta movimientos compra y suma stock convirtiendo por consumo_por_compra. El primero que confirma gana; no duplica una lista ya comprada. Cualquier excepción ajena invalida toda la operación.
- [03-call-sincronizar-pantalla-de-stock.md](<../../nodos/7-Stock/Registrar compra/03-call-sincronizar-pantalla-de-stock.md>) → Refresca Sheets después de la sentencia SQL y espera su respuesta. El consultorio_id está fijado en 1, aunque la compra sea de otro consultorio; queda advertido para una segunda sede.
- [04-preparar-aviso-al-resto.md](<../../nodos/7-Stock/Registrar compra/04-preparar-aviso-al-resto.md>) → Recupera el resultado SQL por nombre. Si hubo listas registradas arma el texto con lugares y excluye al dentista que confirmó; si no, devuelve texto vacío.
- [05-avisar-al-resto.md](<../../nodos/7-Stock/Registrar compra/05-avisar-al-resto.md>) → Si texto no está vacío envía el aviso al resto; en otro caso pasa directo a Armar respuesta.
- [06-call-avisar-a-dentistas-del-consultorio.md](<../../nodos/7-Stock/Registrar compra/06-call-avisar-a-dentistas-del-consultorio.md>) → Inicia el aviso al resto sin esperar (waitForSubWorkflow false). El error posterior del enviador se notifica por su errorWorkflow; la respuesta de compra no depende de su envío.
- [07-armar-respuesta.md](<../../nodos/7-Stock/Registrar compra/07-armar-respuesta.md>) → Devuelve resultado error, sin_consultorio, excepcion_invalida, ok, ya_cargada o sin_pendientes según el resultado SQL; conserva registradas, items, stock_nuevo, ya_cargadas, no_encontradas y excepciones_invalidas.

## Conexiones y lógica

- **`When Executed by Another Workflow` → `Registrar compra`** (main, output 0, entrada 0).
  - **Razón**: Registra en una sola sentencia SQL: valida excepciones y consultorio, cierra listas pendientes ganadas, fija cantidades recibidas, inserta movimientos compra y suma stock convirtiendo por consumo_por_compra. El primero que confirma gana; no duplica una lista ya comprada. Cualquier excepción ajena invalida toda la operación.
  - **Lógica**: salida regular al destino indicado.

- **`Registrar compra` → `Call 'Sincronizar pantalla de stock'`** (main, output 0, entrada 0).
  - **Razón**: Refresca Sheets después de la sentencia SQL y espera su respuesta. El consultorio_id está fijado en 1, aunque la compra sea de otro consultorio; queda advertido para una segunda sede.
  - **Lógica**: salida regular al destino indicado.

- **`Call 'Sincronizar pantalla de stock'` → `Preparar aviso al resto`** (main, output 0, entrada 0).
  - **Razón**: Recupera el resultado SQL por nombre. Si hubo listas registradas arma el texto con lugares y excluye al dentista que confirmó; si no, devuelve texto vacío.
  - **Lógica**: salida regular al destino indicado.

- **`Preparar aviso al resto` → `¿Avisar al resto?`** (main, output 0, entrada 0).
  - **Razón**: Si texto no está vacío envía el aviso al resto; en otro caso pasa directo a Armar respuesta.
  - **Lógica**: salida regular al destino indicado.

- **`¿Avisar al resto?` → `Call 'Avisar a dentistas del consultorio'`** (main, output 0, entrada 0).
  - **Razón**: Inicia el aviso al resto sin esperar (waitForSubWorkflow false). El error posterior del enviador se notifica por su errorWorkflow; la respuesta de compra no depende de su envío.
  - **Lógica**: condiciones verdaderas; ver condiciones literales en la nota de origen.

- **`¿Avisar al resto?` → `Armar respuesta`** (main, output 1, entrada 0).
  - **Razón**: Devuelve resultado error, sin_consultorio, excepcion_invalida, ok, ya_cargada o sin_pendientes según el resultado SQL; conserva registradas, items, stock_nuevo, ya_cargadas, no_encontradas y excepciones_invalidas.
  - **Lógica**: condiciones falsas; ver condiciones literales en la nota de origen.

- **`Call 'Avisar a dentistas del consultorio'` → `Armar respuesta`** (main, output 0, entrada 0).
  - **Razón**: Devuelve resultado error, sin_consultorio, excepcion_invalida, ok, ya_cargada o sin_pendientes según el resultado SQL; conserva registradas, items, stock_nuevo, ya_cargadas, no_encontradas y excepciones_invalidas.
  - **Lógica**: salida regular al destino indicado.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Modo / espera |
|---|---|---|
| `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | `once` / `waitForSubWorkflow: true` |
| `Call 'Avisar a dentistas del consultorio'` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | `once` / `waitForSubWorkflow: false` |

## Estado actual del flujo

- **Implementados**: 7 nodos; 7 conexiones, enumeradas arriba. Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).
- **En desarrollo**: N/A.
- **Pendientes**: los gotchas y límites indicados en cada nota.

## Historial de cambios

- 2026-10-15: índice creado con nodos y conexiones leídos de n8n; no se ejecutó ni publicó ningún workflow.
