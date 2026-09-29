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
    | Output 1 (false) | cualquier otro | **sin nodo conectado** |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Rama false sin nodo terminal.** Con `no_encontrado` el flujo termina
    en este If y el `mensaje` que armó `Evaluar coincidencias` no pasa por
    ningún nodo de respuesta. Es el mismo patrón que causó "The workflow did
    not return a response" en `If: ¿deriva a stock?` de "Asesor dentista"
    (ver `nodos/3-Dentista/Asesor dentista/16-if-deriva-a-stock.md`), pero
    acá no se verificó cómo responde n8n: el prompt (pipeline 2, paso 5)
    espera recibir `resultado: 'no_encontrado'` con `mensaje`.
    ⚠️ a confirmar con Dueño (anotado en "A confirmar").

- **Historial de cambios**:
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
