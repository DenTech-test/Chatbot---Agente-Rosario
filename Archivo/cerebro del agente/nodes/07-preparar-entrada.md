# Nodo 07: Preparar entrada

- **ID en n8n**: `534623b1-531e-4c2a-8161-c7aebf5cee3a`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Preparar entrada
- **Grupo funcional**: Preparación del contexto para el AI Agent
- **Estado**: Productivo

- **Descripción**:
  Arma el objeto de entrada completo que necesita el `AI Agent`: mensaje actual, rol de quien escribe y fecha/hora de Argentina.

- **Rol en el sistema**:
  Es el nodo que junta todo lo que el `AI Agent` necesita saber antes de responder — sin él, el prompt del agente no tendría ni el contexto temporal real ni el rol resuelto del que escribe. Antes también consolidaba a 1 solo item las hasta 10 filas de historial que traía `Traer historial de conversacion` para armar un campo de historial en texto; ese cálculo se sacó el 2026-08-05 (ver "Historial de cambios") porque el historial real ya lo maneja `Postgres Chat Memory`, conectado directo al `AI Agent`.

- **Credenciales**: N/A.

- **Entradas**:
  - Items de `Traer historial de conversacion` (ya no se leen sus filas — ver nota debajo, solo dispara el nodo).
  - Acceso explícito a `Llamada de recepción` (trigger), `Buscar cliente por telefono` y `Crear cliente nuevo` (rol/nombre del cliente) vía `$(...)`.
  - Viene de: `Traer historial de conversacion`.

- **Parámetros técnicos**:
  - Modo: por defecto (`runOnceForAllItems`, usa `$input.all()`).
  - Lenguaje: JavaScript.
  - Resumen del script:
    1. Toma `trigger = $('Llamada de recepción').first().json`.
    2. Resuelve `cliente` con `try`/`catch`: intenta `$('Crear cliente nuevo').first().json` primero; si ese nodo no corrió en esta ejecución (cliente ya existía, no es cliente nuevo), n8n tira error al referenciarlo y el `catch` cae a `$('Buscar cliente por telefono').first().json`. Así siempre toma los datos de la rama del IF (`Cliente existe`) que realmente se ejecutó.
    3. Calcula fecha y hora actuales en zona horaria `America/Argentina/Buenos_Aires`, en español.
    4. Devuelve un único item con todos los campos que va a usar `AI Agent`.

- **Expresiones clave**: N/A (código JS, no expresiones n8n).

- **Comportamiento**:
  Sin condicionales de negocio: siempre arma el mismo objeto de salida. El único condicional es técnico (`try`/`catch` para elegir de qué nodo leer `cliente`).

- **Salidas**:
  - `{ chatInput, rol, nombre, telefono, conversationId, accountId, esPrimerMensaje, contextoTemporal }` — un único item.
  - Va a: `Guardar mensaje del usuario`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer historial de conversacion`.
  - Nodo(s) siguiente(s): `Guardar mensaje del usuario`.

- **Manejo de errores (configuración)**: N/A (el `try`/`catch` interno del código es intencional, no config de n8n).

- **Notas / gotchas**:
  - `contextoTemporal` se genera con `new Date()` al momento de la ejecución — es el mecanismo para que el LLM resuelva "mañana", "el viernes", etc. sin alucinar la fecha.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
  - 2026-07-25: **Bug corregido — `rol` undefined para clientes nuevos.** El código leía `cliente` siempre de `$('Buscar cliente por telefono')`, sin importar qué rama del IF `Cliente existe` se hubiera ejecutado. Para un cliente nuevo (rama `false`), ese nodo había devuelto 0 filas (con `id` undefined), así que `cliente.rol` le llegaba `undefined`/`null` al `AI Agent` justo en el primer mensaje de cada cliente nuevo. Corregido con el `try`/`catch` descripto arriba (intenta `Crear cliente nuevo` primero, cae a `Buscar cliente por telefono` si ese nodo no corrió). Confirmado en n8n con un cliente nuevo real: `rol` llega correctamente. Reordenado además el nodo: ahora conecta directo desde `Traer historial de conversacion` y hacia `Guardar mensaje del usuario` (antes era al revés), ver `06-guardar-mensaje-del-usuario.md`.
  - 2026-08-05: **Limpieza — sacado el cálculo del campo `historial`.** Desde que se agregó `Postgres Chat Memory` (2026-07-27, ver `09-ai-agent.md`), el campo `historial` armado acá había quedado como campo muerto: se seguía calculando pero ya no se leía en ningún lado (la línea que lo usaba en el `systemMessage` del `AI Agent` se había sacado en esa misma fecha). Confirmado por búsqueda en todo el flujo que no había otra referencia a `.historial`. Sacadas del Code node las líneas que armaban `historialRows`/`historial` y la clave `historial` del objeto de salida.
