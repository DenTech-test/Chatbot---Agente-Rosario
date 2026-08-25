# Nodo 22: Es Primer Mensaje

- **ID en n8n**: `1aeac7a3-314e-4887-8ddb-2f8e6bc5bff0`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: Es Primer Mensaje
- **Grupo funcional**: Persistencia — historial de conversación
- **Estado**: Productivo

- **Descripción**:
  Evalúa si el conteo de mensajes previos es 0, para distinguir el primer contacto de una conversación existente.

- **Rol en el sistema**:
  Determina qué payload arma el flujo para el "cerebro" (Flujo B): uno marcado como primer mensaje (`Datos para Flujo Principal`) o uno marcado como mensaje de seguimiento (`Datos para Flujo Principal (No es primer mensaje)`).

- **Credenciales**: N/A.

- **Entradas**:
  - `total` (string) desde Postgres.
  - Viene de: `Contar Mensajes Previos`.

- **Parámetros técnicos**:
  - Condición única, combinador `and`.
    - `{{ Number($json.total) }}` (number, `equals`) `0`.

- **Expresiones clave**:
  - `{{ Number($json.total) }}` → convierte `total` (string) a número antes de comparar.

- **Comportamiento**:
  - TRUE (`total == 0`) → primer contacto → `Datos para Flujo Principal`.
  - FALSE (`total > 0`) → conversación en curso → `Datos para Flujo Principal (No es primer mensaje)`.

- **Salidas**:
  - Mismo dato de entrada en ambas ramas.

- **Conexiones**:
  - Nodo(s) anterior(es): `Contar Mensajes Previos`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | TRUE | `total == 0` (primer contacto) | `Datos para Flujo Principal` |
    | FALSE | `total > 0` (ya hay historial) | `Datos para Flujo Principal (No es primer mensaje)` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "total viene como texto desde Postgres, por eso Number(). true = primer contacto de esta conversación."

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
