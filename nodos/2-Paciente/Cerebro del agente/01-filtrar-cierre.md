# Nodo 01: Filtrar cierre

- **ID en n8n**: `c664477a-e748-412a-a52f-5ec824923e14`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`, instancia real de n8n — sin export JSON local en `flows/` al momento de esta nota).
- **Tipo**: Filter (`n8n-nodes-base.filter`, v2.3)
- **Nombre visible**: Filtrar cierre
- **Grupo funcional**: Detección de fin de conversación (corte de respuesta cuando el bot decide no contestar)
- **Estado**: Productivo

- **Descripción**:
  Corta el flujo cuando el `AI Agent` devuelve el texto exacto `NO_RESPONDER`
  — señal de que la conversación llegó a un cierre de cortesía y no hace
  falta responder. Deja pasar cualquier otro output sin modificarlo.

- **Rol en el sistema**:
  El nodo `AI Agent` siempre produce un texto de salida (no tiene un modo
  nativo de "no contestar nada"), así que la lógica de "no enviar" tiene que
  vivir en el workflow. Este `Filter` es ese punto de corte: sin él, un
  paciente que agradece después de que el bot ya se despidió recibiría una
  respuesta de más en cada mensaje de cortesía. Ver contexto completo del
  diseño en `today's plan/fin-de-conversacion.md` (regla 7 del prompt define
  cuándo el modelo debe devolver el sentinel).

- **Credenciales**: N/A.

- **Entradas**:
  - `{ output: string }` — texto crudo devuelto por el `AI Agent` (puede ser
    una respuesta normal o el sentinel `NO_RESPONDER`).
  - Viene de: `AI Agent`.

- **Parámetros técnicos**:
  - Una sola condición, combinador `and`:
    - Campo: `{{ $json.output }}`
    - Operador: `notEquals` (string, case sensitive)
    - Valor: `NO_RESPONDER`
  - `looseTypeValidation`: no activado (validación estricta).

- **Expresiones clave**:
  - `{{ $json.output }}` → el texto que devolvió el `AI Agent` en este item.

- **Comportamiento**:
  - Si `output` **no es** `NO_RESPONDER` → el item pasa por la única salida
    del nodo, sin transformarlo.
  - Si `output` **es** `NO_RESPONDER` → el item se descarta, no llega a
    ningún nodo siguiente. No hay rama de error ni salida secundaria — un
    `Filter` (a diferencia de un `IF`) tiene una sola salida, así que
    "descartar" corta ambos caminos de una sola vez sin dejar ramas muertas.

- **Salidas**:
  - `{ output: string }` (idéntico a la entrada, sin modificar) cuando pasa
    el filtro.
  - Va a: `Sanitizar formato` **y** `Execute a SQL query` (fan-out desde la
    única salida del nodo, mismo patrón que tenía `AI Agent` antes de este
    cambio).

- **Conexiones**:
  - Nodo(s) anterior(es): `AI Agent`.
  - Nodo(s) siguiente(s): `Sanitizar formato`, `Execute a SQL query` (ambos
    reciben el mismo item cuando pasa el filtro).

- **Manejo de errores (configuración)**: N/A (comportamiento por defecto).

- **Notas / gotchas**:
  - El operador tiene que ser **`notEquals`**, no `equals` — con `equals`
    el filtro deja pasar únicamente los mensajes que SÍ son `NO_RESPONDER`
    y bloquea absolutamente todo lo demás (el bot dejaría de responder
    cualquier mensaje normal). Este bug ocurrió en la primera configuración
    del nodo (2026-08-10) y se detectó al validar el workflow contra
    `n8n_get_workflow` antes de la primera prueba real — corregido antes de
    llegar a producción.
  - `Call 'Asesor dentista'` (el sub-agente que atiende a los dentistas)
    conecta **directo** a `Sanitizar formato`/`Execute a SQL query`, sin
    pasar por este `Filter` — a propósito, el criterio de cierre es
    específico de la conversación con pacientes, no se extendió a dentistas
    en esta etapa.
  - El mensaje entrante del paciente se guarda igual en `mensajes_historial`
    aunque el sentinel corte la respuesta — eso ocurre antes, en `Guardar
    mensaje del usuario`, no depende de este nodo.

- **Historial de cambios**:
  - 2026-08-10: nodo creado, como parte de "Detección de fin de
    conversación" (ver `today's plan/fin-de-conversacion.md`). Probado en
    producción el mismo día: confirmado que `AI Agent` devuelve
    `NO_RESPONDER` cuando corresponde (ejecuciones `2851` y `2860`) y que
    este nodo lo corta correctamente (ni `Sanitizar formato` ni `Execute a
    SQL query` se ejecutan en esos casos).
