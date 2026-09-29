# Nodo 05: Meses a sincronizar

- **ID en n8n**: `55a358b7-e6c1-401c-ade2-3ef3dfe5df35`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript, "Run Once for All Items")
- **Nombre visible**: Meses a sincronizar
- **Grupo funcional**: Historial de movimientos por mes (pestañas "Movimientos ...")
- **Estado**: Productivo

- **Descripción**:
  Decide qué pestañas mensuales hay que reescribir: la del mes en curso y, el
  día 1, también la del mes anterior. Devuelve un ítem por mes.

- **Rol en el sistema**:
  Ordena el bloque del historial (paso 39c). El día 1 reescribe el mes
  anterior por si la última sincronización de ese mes había fallado y se
  habría perdido un movimiento de las últimas horas.

- **Credenciales**: N/A.

- **Entradas**: los ítems que dejó `Escribir filas` (no se usan); el
  `consultorio_id` se lee por nombre de nodo del trigger.

- **Parámetros técnicos**: lenguaje JavaScript, código completo:

```js
const MESES = ['enero','febrero','marzo','abril','mayo','junio','julio',
  'agosto','septiembre','octubre','noviembre','diciembre'];
const consultorio_id = $('When Executed by Another Workflow').first().json.consultorio_id;
const hoy = DateTime.now().setZone('America/Argentina/Buenos_Aires');

const meses = hoy.day === 1 ? [hoy, hoy.minus({ months: 1 })] : [hoy];

return meses.map(m => ({
  json: {
    consultorio_id,
    mes: m.toFormat('yyyy-MM'),
    pestana: `Movimientos ${MESES[m.month - 1]} ${m.year}`,
  },
}));
```

- **Expresiones clave**: `$('When Executed by Another Workflow').first().json.consultorio_id`
  (el consultorio del llamador).

- **Comportamiento**: calcula el día de hoy en la zona de {{CIUDAD}}. Devuelve 1
  ítem (día 2 a 31) o 2 ítems (día 1). Cada ítem: `{ consultorio_id, mes:
  'YYYY-MM', pestana: 'Movimientos <mes en español> <año>' }`.

- **Salidas**: 1 o 2 ítems, con **dos salidas hacia dos nodos** desde el mismo
  Output 0: a `Create sheet` y directo a `Esperar pestaña` (entrada 2).

- **Conexiones**:
  - Nodo(s) anterior(es): `Escribir filas`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (conexión 1) | siempre | `Create sheet` (entrada 0) |
    | Output 0 (conexión 2) | siempre | `Esperar pestaña` (entrada 1, la "Input 2") |

- **Manejo de errores (configuración)**: sin `onError`, sin `retryOnFail`,
  sin `alwaysOutputData`. Nunca devuelve 0 ítems.

- **Notas / gotchas**:
  - **Zona horaria**: correcta, usa `DateTime.now().setZone('America/Argentina/Buenos_Aires')`
    (n8n corre en hora de Nueva York).
  - **Solo corre si `Escribir filas` devolvió algo**: con 0 insumos activos
    no se llega acá (ver notas 03 y 04).
  - Los nombres de pestaña llevan el mes en español en minúscula
    (`Movimientos septiembre 2026`).

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado.
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
