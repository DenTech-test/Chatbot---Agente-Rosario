# Nodo 06: Preparar entrada

- **ID en n8n**: `4e81129e-8eef-46e8-a40c-5d2d6ce5349e`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Preparar entrada
- **Grupo funcional**: Preparación del contexto para el AI Agent
- **Estado**: Productivo

- **Descripción**:
  Arma el ítem único que va a consumir el resto del flujo: junta el mensaje
  del trigger, los datos del cliente (existente o recién creado), y la
  fecha/hora real de {{CIUDAD}}, ya formateada en texto.

- **Rol en el sistema**:
  Es el nodo "fuente de verdad" al que casi todo el resto del flujo
  referencia por nombre (`$('Preparar entrada').item.json...`), en vez de
  `$json` a secas — evita depender de qué campos propaguen los nodos
  intermedios (`If`s, `Edit Fields`, tools). También resuelve la
  fecha/hora explícita para que el `AI Agent` no tenga que inferirla (y no
  alucine una fecha equivocada).

- **Credenciales**: N/A.

- **Entradas**: ítem de `Cliente existe` (true) o `Crear cliente nuevo`
  (los dos convergen antes en `Traer historial de conversacion`); lee
  `Llamada de recepción` y, con `try/catch`, `Crear cliente nuevo` primero
  y `Buscar cliente por telefono` como fallback. Viene de: `Traer historial
  de conversacion`.

- **Parámetros técnicos**: código completo (crítico, arma el input completo
  del agente):
  ```js
  // === NODO: Preparar Entrada para el AI Agent ===

  const trigger = $('Llamada de recepción').first().json;
  let cliente;
  try {
    cliente = $('Crear cliente nuevo').first().json;
  } catch (e) {
    cliente = $('Buscar cliente por telefono').first().json;
  }



  // Fecha/hora real de Argentina, para que el LLM no tenga que inferirla (y no alucine).
  const ahora = new Date();
  const fechaContexto = ahora.toLocaleDateString('es-AR', {
    weekday: 'long', year: 'numeric', month: 'long', day: 'numeric',
    timeZone: 'America/Argentina/Buenos_Aires'
  });
  const horaContexto = ahora.toLocaleTimeString('es-AR', {
    hour: '2-digit', minute: '2-digit',
    timeZone: 'America/Argentina/Buenos_Aires'
  });

  return [{
    json: {
      chatInput: trigger.content,
      rol: cliente ? cliente.rol : null,
      nombre: trigger.nombre,
      clienteId: cliente ? cliente.id : null,
      tieneNombreCompleto: !!(cliente && cliente.nombre_completo),
      telefono: trigger.telefono,
      conversationId: trigger.conversation_id,
      accountId: trigger.account_id,
      esPrimerMensaje: trigger.es_primer_mensaje,
      contextoTemporal: `Hoy es ${fechaContexto}, son las ${horaContexto} (hora {{CIUDAD}}, Argentina).`
    }
  }];
  ```

- **Expresiones clave**: N/A (Code node, no usa expresiones `{{...}}` de n8n).

- **Comportamiento**:
  - Intenta leer `Crear cliente nuevo`; si ese nodo no corrió en esta
    ejecución (rama "cliente existente"), el `.first()` tira excepción y
    cae al `catch`, que lee `Buscar cliente por telefono`.
  - Arma un solo ítem plano con 10 campos: `chatInput`, `rol`, `nombre`,
    `clienteId`, `tieneNombreCompleto`, `telefono`, `conversationId`,
    `accountId`, `esPrimerMensaje`, `contextoTemporal`.

- **Salidas**: el ítem de 10 campos de arriba. Va a: `Guardar mensaje del
  usuario`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer historial de conversacion`.
  - Nodo(s) siguiente(s): `Guardar mensaje del usuario`.

- **Manejo de errores (configuración)**: N/A — el `try/catch` interno del
  código es el manejo de errores real de este nodo (no depende de la
  config de n8n).

- **Notas / gotchas**:
  - Usa `America/Argentina/Buenos_Aires` como timezone explícita en
    `Date.toLocaleString(...)` — correcto, {{CIUDAD}} está en esa zona. No
    confundir con el gotcha de `Archivo/Reagendar turno/planes/2026-09-28.md` (ese es sobre
    n8n corriendo en hora de Nueva York para timestamps de servidor/cron;
    acá se fuerza la zona explícitamente en cada llamada, así que no
    depende de en qué huso corre el servidor de n8n).
  - Casi todo el resto del flujo depende de que este nodo se llame
    `Preparar entrada` (referencias `$('Preparar entrada')...` en decenas
    de nodos) — renombrarlo en n8n rompería expresiones en cascada.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
