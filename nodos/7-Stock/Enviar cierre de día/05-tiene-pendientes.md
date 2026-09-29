# Nodo 05: ¿Tiene pendientes?

- **ID en n8n**: `c14dd796-5fb8-47f5-972a-242d9d0f20a5`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Tiene pendientes?
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Decide si el dentista tiene turnos terminados sin marcar (`cantidad > 0`).

- **Rol en el sistema**:
  Si no hay nada pendiente no hay nada que preguntar: se pasa al dentista siguiente sin molestarlo.

- **Credenciales**: N/A.

- **Entradas**: La respuesta de `Call 'Consultar turnos pendientes de cierre'`: `{ cantidad, ... }`.

- **Parámetros técnicos**:
  - `typeValidation: strict`, `caseSensitive: true`, `combinator: and`, versión de condiciones 3.
  - Condición (id `628328a4-a52d-4494-b7ec-aa9ca6d82a37`): `leftValue` `={{ $json.cantidad }}`, `rightValue` `0`, operador number `gt`.

- **Expresiones clave**: `={{ $json.cantidad }}` → cuántos turnos siguen sin marcar.

- **Comportamiento**: `cantidad > 0` pasa a comprobar la conversación; si es 0, vuelve al loop.

- **Salidas**: El ítem entrante, sin cambios.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Consultar turnos pendientes de cierre'`.

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `cantidad > 0` | `¿Tiene conversación?` |
    | Output 1 (false) | sin pendientes | `Loop Over Items` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Es el mismo If (misma condición) que tiene `Preguntar por turno terminado`.
  - Con `typeValidation: strict`, si `cantidad` no fuera un número (ej. un ítem de error del sub-workflow sin ese campo), el If fallaría.

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
