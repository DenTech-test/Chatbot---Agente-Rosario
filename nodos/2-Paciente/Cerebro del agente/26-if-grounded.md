# Nodo 26: If: ¿grounded?

- **ID en n8n**: `665d304a-ddec-4fac-a284-fbc19a8b25ae`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿grounded?
- **Grupo funcional**: Verificación de grounding
- **Estado**: Pendiente de implementar — parte de la cadena de grounding
  desconectada (nodos 25-31), nunca se ejecuta. Ver `25-verificar-grounding.md`.

- **Descripción**:
  Decide si la respuesta del `AI Agent` pasa directo a la cola de salida
  (`grounded: true`) o si hay que evaluar un reintento (`grounded: false`).

- **Rol en el sistema**:
  Punto de bifurcación central de la cadena de verificación: separa el
  camino feliz (respuesta respaldada) del camino de reintento.

- **Credenciales**: N/A.

- **Entradas**: `{ output, grounded, motivo, esReintento }` de `Verificar
  grounding`. Viene de: `Verificar grounding`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.grounded }}`
    - Operador: Boolean `is true`

- **Expresiones clave**:
  - `{{ $json.grounded }}` → resultado del chequeo de código del nodo
    anterior.

- **Comportamiento**:
  - `true` → `Filtrar cierre` (la respuesta sigue de largo hacia la cola de
    salida).
  - `false` → `If: ¿ya reintentó?` (evalúa si corresponde un segundo
    intento o el fallback).

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Verificar grounding`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `grounded === true` | `Filtrar cierre` |
    | false | `grounded === false` | `If: ¿ya reintentó?` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: este nodo nunca corre en la práctica — ver
  `25-verificar-grounding.md` para el detalle de por qué la cadena está
  desconectada.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
  - 2026-09-24 (L5b, corrección post-auditoría): corregido el Estado
    ("Pendiente de implementar", no "Productivo") — la cadena sigue
    desconectada, no reconectada como documentó el L2 por error.
