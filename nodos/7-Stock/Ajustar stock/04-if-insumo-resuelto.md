# Nodo 04: If: ¿insumo resuelto?

- **ID en n8n**: `a3d500de-1d35-4480-bc68-01503a2f6392`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿insumo resuelto?
- **Grupo funcional**: Decisión: aplicar o no el ajuste
- **Estado**: Productivo

- **Descripción**:
  Deja pasar al ajuste solo si `Evaluar coincidencias` devolvió `ok`.

- **Rol en el sistema**:
  Evita insertar un movimiento y tocar `stock_actual` cuando el insumo no
  existe o no es del consultorio.

- **Credenciales**: N/A.

- **Entradas**: ítem de `Evaluar coincidencias`.

- **Parámetros técnicos**:
  - Condición (`typeValidation: strict`, `caseSensitive: true`,
    combinador `and`): `={{$json.resultado}}` `string equals` `ok`.

- **Expresiones clave**: `{{$json.resultado}}`.

- **Comportamiento**: true si `resultado == 'ok'`.

- **Salidas**: ver tabla de conexiones.

- **Conexiones**:
  - Nodo(s) anterior(es): `Evaluar coincidencias`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `resultado == 'ok'` | `Insertar movimiento de ajuste` |
    | Output 1 (false) | cualquier otro | `Respuesta no encontrado` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - La rama false (Output 1) termina en `Respuesta no encontrado`.
    Conserva el mensaje de `Evaluar coincidencias` y devuelve
    `{ resultado: "no_encontrado", mensaje }` sin registrar movimientos ni cambiar el saldo.

- **Historial de cambios**:
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
  - 2026-10-06 (tanda 1): Conectada la rama false a `Respuesta no encontrado`. Verificado contra la versión publicada
    `e05f410f-417f-40e6-8f8c-a6811badf131` (updatedAt 2026-10-06T22:18:24.161Z).
