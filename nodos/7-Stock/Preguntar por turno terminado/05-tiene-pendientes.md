# Nodo 05: ¿Tiene pendientes?

- **ID en n8n**: `848fa31d-7fa7-43fc-a9a1-5fdb5d528e40`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Tiene pendientes?
- **Grupo funcional**: Cron de la pregunta por turno terminado (cada 15 min): pregunta al dentista 15 minutos después de que termina un turno
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Decide si el dentista tiene turnos terminados sin marcar (`cantidad > 0`).

- **Rol en el sistema**:
  Si no hay pendientes no hay nada que preguntar.

- **Credenciales**: N/A.

- **Entradas**: La respuesta de `Call 'Consultar turnos pendientes de cierre'`.

- **Parámetros técnicos**:
  - `typeValidation: strict`, `caseSensitive: true`, `combinator: and`, versión de condiciones 3.
  - Condición (id `628328a4-a52d-4494-b7ec-aa9ca6d82a37`): `leftValue` `={{ $json.cantidad }}`, `rightValue` `0`, operador number `gt`.

- **Expresiones clave**: `={{ $json.cantidad }}`.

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
  - Misma condición (mismo id de condición) que en `Enviar cierre de día`: viene del duplicado.

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
