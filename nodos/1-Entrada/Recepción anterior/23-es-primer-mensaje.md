# Nodo 23: Es Primer Mensaje

- **ID en n8n**: `98ffaecd-6eda-4b88-b97e-3d4a83f503db`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: Es Primer Mensaje
- **Grupo funcional**: Persistencia — historial de conversación
- **Estado**: Productivo

- **Descripción**:
  Evalúa si el conteo de mensajes previos es 0, para distinguir el primer contacto de una conversación existente.

- **Rol en el sistema**:
  Determina qué payload arma el flujo para el "cerebro" (Cerebro del agente): uno marcado como primer mensaje (`Datos para Flujo Principal`) o uno marcado como mensaje de seguimiento (`Datos para Flujo Principal (No es primer mensaje)`).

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
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n; movida a `nodos/1-Entrada/Recepción anterior/`.
