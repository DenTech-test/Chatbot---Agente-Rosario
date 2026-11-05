# Nodo 07: Respuesta ok

- **ID en n8n**: `813669e8-7e43-4068-8380-d2012c0f5941`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.5)
- **Nombre visible**: Respuesta ok
- **Grupo funcional**: Respuesta al agente
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta que devuelve la tool: `resultado`, `stock_actual` y un
  `mensaje` ya redactado con el nombre del insumo y el saldo nuevo.

- **Rol en el sistema**:
  El prompt (pipeline 2, paso 5) pide relayar ese `mensaje` con naturalidad
  en vez de rearmarlo.

- **Credenciales**: N/A.

- **Entradas**: ítem de `Call 'Sincronizar pantalla de stock'`; los datos
  salen por nombre de nodo.

- **Parámetros técnicos** (3 assignments):
  - `resultado` (string): `ok`
  - `stock_actual` (number): `={{ $('Actualizar stock_actual').item.json.stock_actual }}`
  - `mensaje` (string):
    `={{ 'Ajuste registrado: ' + $('Evaluar coincidencias').item.json.insumo_nombre + ' pasa a ' + $('Actualizar stock_actual').item.json.stock_actual + ' ' + $('Evaluar coincidencias').item.json.unidad_consumo + '.' }}`

- **Expresiones clave**: las dos de arriba.

- **Comportamiento**: sin lógica, solo asigna.

- **Salidas**: `{ resultado: 'ok', stock_actual, mensaje }`. Es lo que
  devuelve el workflow. Ejemplo de `mensaje`: "Ajuste registrado: <insumo>
  pasa a <n> <unidad>."

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Sincronizar pantalla de stock'`.
  - Nodo(s) siguiente(s): `None` (nodo final; en n8n tiene la salida
    declarada vacía).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Por leer los datos por nombre de nodo, no depende de lo que devuelva la
    sincronización de la planilla.
  - Solo cubre la rama `ok`; la rama `no_encontrado` no llega acá (ver
    `04-if-insumo-resuelto.md`).

- **Historial de cambios**:
  - 2026-09-15 (`today's plan/control-de-stock.md`): nodo creado con el
    workflow.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
