# Nodo 09: Filtrar cierre

- **ID en n8n**: `2a859f0c-948a-406e-9e38-5d0ad9db0648`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Filter (`n8n-nodes-base.filter`, v2.3)
- **Nombre visible**: Filtrar cierre
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3)
- **Estado**: Productivo, armado y cableado desde el 2026-08-11.

- **Descripción**:
  Corta el flujo cuando el `AI Agent` responde exactamente `NO_RESPONDER` (regla 7 del prompt, detección de cierre de conversación) — si la condición no se cumple (el modelo sí tiene algo que decir), el ítem sigue hacia `Sanitizar formato` e `Insertar mensaje assistant`; si el modelo cerró la charla, el ítem se descarta acá y el workflow termina sin mandar ningún mensaje.

- **Rol en el sistema**:
  Mismo patrón que "Cerebro del agente" y "Asesor Dentista" para no seguir respondiendo después de una despedida o un agradecimiento de cierre (ej. paciente dice "gracias" después de que el bot ya se despidió). Sin este nodo, el `NO_RESPONDER` literal del modelo se mandaría como si fuera un mensaje real al paciente.

- **Credenciales**: N/A.

- **Entradas**: `{ output: string, ... }` de `AI Agent`.

- **Parámetros técnicos**:
  - Combinator: `AND`.
  - Condición única: `{{ $json.output }}` — operador `string` `notEquals` — valor de comparación `NO_RESPONDER`.
  - `caseSensitive: true`, `typeValidation: strict`.

- **Expresiones clave**:
  - `{{ $json.output }}` → el texto generado por `AI Agent`; se compara literal contra el string `NO_RESPONDER` (regla 7 del prompt, que le pide al modelo responder exactamente ese texto, sin nada más, cuando corresponde cerrar).

- **Comportamiento**: Si `output !== 'NO_RESPONDER'` (condición `true`), el ítem pasa. Si `output === 'NO_RESPONDER'`, el `Filter` lo descarta — no hay rama de salida "false" conectada a nada.

- **Salidas**: el mismo ítem de entrada, sin modificar, solo cuando pasa el filtro → a `Sanitizar formato` e `Insertar mensaje assistant` (fan-out en paralelo).

- **Conexiones**:
  - Nodo(s) anterior(es): `AI Agent`.
  - Nodo(s) siguiente(s): `Sanitizar formato` (nota 10) e `Insertar mensaje assistant` (nota 11), en paralelo.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Nodo nuevo en esta nota, pero no nuevo en n8n**: existe y está cableado desde el 2026-08-11 (confirmado en su momento por el propio changelog de `prompt-renegociacion-turno.md`, entrada "regla 7"), pero nunca había tenido nota propia — las 27 notas originales de la Fase 3 no lo incluían. La nota anterior del `AI Agent` (nota 05) decía por error que este workflow "no tiene el nodo `Filter` correspondiente armado"; corregido en este lote.
  - Si el `AI Agent` devuelve `NO_RESPONDER` cuando arranca la charla (`es_inicio = true`, mensaje `[SISTEMA]`), la cascada de "Detectar turnos afectados" habría creado la fila `pendiente` y el contacto en Chatwoot sin que el paciente reciba ningún mensaje — caso de borde no visto en producción, no reportado como bug.

- **Historial de cambios**:
  - 2026-08-11 (regla 7 del prompt): nodo creado y cableado entre `AI Agent` y el fan-out de `Sanitizar formato`/`Insertar mensaje assistant`.
  - 2026-09-24: nota nueva — el nodo existía en n8n desde el 2026-08-11 pero nunca había tenido nota propia; la nota del `AI Agent` (nota 05) lo documentaba por error como ausente.
