# Nodo 27: If: ¿ya reintentó?

- **ID en n8n**: `17df1f36-f618-48d3-87ed-654e36696177`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿ya reintentó?
- **Grupo funcional**: Verificación de grounding
- **Estado**: Pendiente de implementar — parte de la cadena de grounding
  desconectada (nodos 25-31), nunca se ejecuta. Ver `25-verificar-grounding.md`.

- **Descripción**:
  Decide, cuando la respuesta no pasó el chequeo de grounding, si
  corresponde intentar de nuevo (primera vez) o si ya se agotó el intento
  y toca el mensaje de fallback.

- **Rol en el sistema**:
  Evita un loop infinito de reintentos: `esReintento` viene de `Verificar
  grounding`, que detecta si este turno ya pasó por `Preparar reintento`
  antes.

- **Credenciales**: N/A.

- **Entradas**: `{ output, grounded: false, motivo, esReintento }` de
  `Verificar grounding` (vía `If: ¿grounded?`, rama false). Viene de: `If:
  ¿grounded?` (rama false).

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.esReintento }}`
    - Operador: Boolean `is true`

- **Expresiones clave**:
  - `{{ $json.esReintento }}` → `true` si este turno ya pasó por `Preparar
    reintento`, `false` si es la primera falla de grounding.

- **Comportamiento**:
  - `false` (primera vez) → `Preparar reintento` (arma el segundo intento).
  - `true` (ya reintentó) → `Armar mensaje de fallback` (se rinde, manda un
    mensaje neutro y avisa al dentista).

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿grounded?` (rama false).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | false | `esReintento === false` | `Preparar reintento` |
    | true | `esReintento === true` | `Armar mensaje de fallback` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: solo permite **un** reintento por turno — si el
  segundo intento (`AI Agent(reintento)`) también falla el chequeo de
  grounding, cae directo al fallback, sin un tercer intento.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
  - 2026-09-24 (L5b, corrección post-auditoría): corregido el Estado
    ("Pendiente de implementar", no "Productivo") — la cadena de grounding
    sigue desconectada, ver `25-verificar-grounding.md`.
