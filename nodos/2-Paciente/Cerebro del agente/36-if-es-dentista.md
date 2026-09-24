# Nodo 36: If: ¿es dentista?

- **ID en n8n**: `94c4fe59-357d-40c9-8f52-b3e87438a713`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿es dentista?
- **Grupo funcional**: Enrutamiento cliente/dentista
- **Estado**: Productivo, verificado contra n8n el 2026-08-10.

- **Descripción**:
  Decide, apenas se guarda el mensaje del usuario, si quien escribe es un
  dentista (`rol = dentista`) o un paciente, y enruta hacia el agente que
  corresponda.

- **Rol en el sistema**:
  Es el punto exacto donde se separan los dos agentes (decisión 1 de
  `asesor-dentista.md`) — antes de este nodo, todo pasaba por un único `AI
  Agent` con reglas mezcladas para ambos roles. Con este `If`, un dentista
  nunca llega al `AI Agent` de pacientes, y viceversa.

- **Credenciales**: N/A.

- **Entradas**: ítem con `rol` ya resuelto (viene de `Preparar entrada`, vía `Guardar mensaje del usuario`). Viene de: `Guardar mensaje del usuario`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $('Preparar entrada').item.json.rol }}`
    - Operador: `equals` (string)
    - Valor: `dentista`

- **Expresiones clave**:
  - `{{ $('Preparar entrada').item.json.rol }}` → referencia directa al
    nodo `Preparar entrada` (no `$json` a secas), para no depender de qué
    campos propague `Guardar mensaje del usuario` en el medio.

- **Comportamiento**:
  - `true` (`rol == "dentista"`) → `Call 'Asesor dentista'`.
  - `false` (cualquier otro valor, en la práctica `cliente`) → `Edit Fields`
    → `AI Agent` (agente de pacientes).

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Guardar mensaje del usuario`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `rol == "dentista"` | `Call 'Asesor dentista'` |
    | false | `rol != "dentista"` | `Edit Fields` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Se inserta entre `Guardar mensaje del usuario` y el `AI Agent` de
    pacientes — antes de este cambio, `Guardar mensaje del usuario`
    conectaba directo a `AI Agent`.
  - Verificado contra n8n el 2026-08-10 vía `n8n_get_workflow` (modo
    `structure`+`filtered`): el enrutamiento coincide exactamente con el
    diseño del plan, `n8n_validate_workflow` sin errores.

- **Historial de cambios**:
  - 2026-08-10: nodo creado, insertado en el pipeline principal.
