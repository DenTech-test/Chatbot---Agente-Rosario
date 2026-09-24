# Nodo 28: Preparar reintento

- **ID en n8n**: `db17bbf3-4ca9-400b-9322-a24e17c310f1`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Preparar reintento
- **Grupo funcional**: Verificación de grounding
- **Estado**: Pendiente de implementar — parte de la cadena de grounding
  desconectada (nodos 25-31), nunca se ejecuta. Ver `25-verificar-grounding.md`.

- **Descripción**:
  Arma el texto de entrada para el segundo intento del agente: reconstruye
  el historial reciente de la conversación e incluye una corrección interna
  explicando por qué la respuesta anterior no pasó el chequeo de
  grounding.

- **Rol en el sistema**:
  `AI Agent(reintento)` no tiene memoria de LangChain conectada (ver nodo
  17), así que necesita todo el contexto armado a mano en el `text` de
  entrada — este nodo es el que se lo arma.

- **Credenciales**: N/A.

- **Entradas**: `{ output, grounded: false, motivo, esReintento: false }`
  de `If: ¿ya reintentó?` (rama false); lee `chatInput` de `Preparar
  entrada` y las filas de `Traer historial de conversacion`. Viene de: `If:
  ¿ya reintentó?` (rama false).

- **Parámetros técnicos**: código completo (corto):
  ```js
  const chatInputOriginal = $('Preparar entrada').item.json.chatInput;
  const respuestaFallida = $json.output;
  const motivo = $json.motivo;

  const historial = $('Traer historial de conversacion').all()
    .map(i => i.json)
    .reverse()
    .map(m => `${m.rol === 'user' ? 'Paciente' : 'Vos'}: ${m.contenido}`)
    .join('\n');

  const textoParaReintento = `Historial reciente de la conversación:\n${historial}\n\nMensaje actual del paciente: "${chatInputOriginal}"\n\n[Corrección interna — esto no es un mensaje del paciente, no se lo menciones ni te disculpes por esto con él: tu respuesta anterior fue "${respuestaFallida}", pero ${motivo}. Volvé a responder desde cero, llamando primero a la herramienta correspondiente antes de afirmar cualquier dato de turno/disponibilidad.]`;

  return [{ json: { textoParaReintento } }];
  ```

- **Expresiones clave**: N/A (Code node).

- **Comportamiento**: Invierte (`.reverse()`) el historial de `Traer
  historial de conversacion` (que viene ordenado más reciente primero) para
  volver a orden cronológico ascendente, lo formatea como diálogo
  "Paciente:"/"Vos:", y arma un único string con historial + mensaje actual
  + corrección interna con el motivo del fallo.

- **Salidas**: `{ textoParaReintento: string }`. Va a: `AI Agent(reintento)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿ya reintentó?` (rama false).
  - Nodo(s) siguiente(s): `AI Agent(reintento)`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - La "Corrección interna" está redactada explícitamente para que el
    modelo no la confunda con un mensaje real del paciente ni se disculpe
    por ella en la respuesta al usuario — mitiga el bug de razonamiento
    interno filtrado que motivó el bypass temporal de
    `futuras mejoras/plan-verificar-grounding.md` (ver nodo 25).

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
  - 2026-09-24 (L5b, corrección post-auditoría): corregido el Estado
    ("Pendiente de implementar", no "Productivo") — la cadena de grounding
    sigue desconectada, ver `25-verificar-grounding.md`.
