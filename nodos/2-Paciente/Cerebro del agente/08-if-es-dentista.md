# Nodo 08: If: ¿es dentista?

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
  - `false` (cualquier otro valor, en la práctica `cliente`) → `Buscar
    renegociación activa` (rama paciente completa: enrutamiento de
    renegociación antes de llegar al `AI Agent`).

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Guardar mensaje del usuario`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `rol == "dentista"` | `Call 'Asesor dentista'` |
    | false | `rol != "dentista"` | `Buscar renegociación activa` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Se inserta entre `Guardar mensaje del usuario` y el resto del pipeline
    de pacientes — antes de este cambio, `Guardar mensaje del usuario`
    conectaba directo a `AI Agent`.
  - La rama `false` ya no va directo a `Edit Fields`/`AI Agent`: desde
    `fix-enrutamiento-renegociacion.md` (2026-09-08) pasa primero por
    `Buscar renegociación activa` → `If: ¿tiene renegociación activa?` (ver
    nodos 11-13). Esta nota quedó desactualizada en ese punto hasta esta
    revisión (2026-09-24).

- **Historial de cambios**:
  - 2026-08-10: nodo creado, insertado en el pipeline principal.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-10T02:21:58.090Z);
    corregido el destino de la rama `false` (pasa a `Buscar renegociación
    activa`, no directo a `Edit Fields`) y renumerada de 36 a 08 según el
    orden real del flujo.
