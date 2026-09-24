# Nodo 25: Verificar grounding

- **ID en n8n**: `f8c73501-e542-45c7-a077-71ad1cc25569`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Verificar grounding
- **Grupo funcional**: Verificación de grounding (red de seguridad contra afirmaciones sin respaldo de herramienta)
- **Estado**: Productivo — cadena reconectada, ver "Notas / gotchas".

- **Descripción**:
  Analiza el texto que devolvió `AI Agent` y detecta, con reglas de texto
  (regex/`includes`), si afirma disponibilidad, agendamiento, cancelación o
  reagendamiento sin haber llamado antes a la herramienta correspondiente
  en este mismo turno.

- **Rol en el sistema**:
  Es la red de seguridad contra el patrón de bug donde el agente afirma una
  acción (agendó/canceló/reagendó/disponibilidad) sin haber llamado antes a
  la tool que la respalda — un chequeo de código, no confiado al modelo.

- **Credenciales**: N/A.

- **Entradas**: `{ output: string }` de `AI Agent`. Viene de: `AI Agent`.

- **Parámetros técnicos**: código completo (crítico):
  ```js
  const output = $input.first().json.output || '';

  if (output.trim() === 'NO_RESPONDER') {
    return [{ json: { output, grounded: true, motivo: null, esReintento: false } }];
  }

  const texto = output.toLowerCase();

  function fueLlamada(nombreNodo) {
    try {
      $(nombreNodo).all();
      return true;
    } catch (e) {
      return false;
    }
  }

  const dentistas = ['<dentista-a>', '<dentista-b>', '<dentista-c>', '<dentista-c-sin-tilde>', '<dentista-d>'];
  const mencionaDentistaConHora =
    dentistas.some(d => texto.includes(d)) &&
    /\d{1,2}([:.]\d{2})?\s*(hs|horas)?/.test(texto);

  const palabrasDisponibilidad = ['disponible', 'no hay', 'ocupad', 'libre', 'lugar', 'horario'];
  const respondeSobreDisponibilidad =
    mencionaDentistaConHora && palabrasDisponibilidad.some(p => texto.includes(p));

  const confirmaAgendamiento = /(qued[oó]|ya est[aá]) (agendad|reservad|confirmad)/.test(texto);
  const confirmaCancelacion = /(qued[oó]|ya est[aá]|ya lo) cancel/.test(texto);
  const confirmaReagendamiento = /(qued[oó]|ya est[aá]) (reagendad|cambiad)/.test(texto);

  const checks = [
    { activa: respondeSobreDisponibilidad, tool: "Call 'Consultar disponibilidad'", motivo: 'menciona disponibilidad/ocupación de un dentista y horario sin haber llamado a Consultar disponibilidad en este turno' },
    { activa: confirmaAgendamiento, tool: "Call 'Agendar turno'", motivo: 'confirma que un turno quedó agendado sin haber llamado a Agendar turno en este turno' },
    { activa: confirmaCancelacion, tool: "Call 'Cancelar turno'", motivo: 'confirma que un turno quedó cancelado sin haber llamado a Cancelar turno en este turno' },
    { activa: confirmaReagendamiento, tool: "Call 'Reagendar turno'", motivo: 'confirma que un turno quedó reagendado sin haber llamado a Reagendar turno en este turno' },
  ];

  const fallos = checks.filter(c => c.activa && !fueLlamada(c.tool));
  const esReintento = fueLlamada('Preparar reintento');

  return [{
    json: {
      output,
      grounded: fallos.length === 0,
      motivo: fallos.map(f => f.motivo).join(' | ') || null,
      esReintento,
    }
  }];
  ```
  Nota sobre el bloque `dentistas`: en esta nota los 4 primeros nombres
  están redactados con los marcadores `Dentista A`/`B`/`C`/`D` de la
  operación de documentación (regla de datos personales) — el código real
  en n8n usa los primeros nombres en minúscula de los 4 dentistas activos
  (con y sin tilde para el tercero, por variantes de escritura del
  paciente).

- **Expresiones clave**: N/A (Code node).

- **Comportamiento**:
  - Si `output` es exactamente `NO_RESPONDER` → `grounded: true` directo
    (el sentinel de cierre nunca necesita respaldo de herramienta).
  - Si no, evalúa 4 chequeos de texto (disponibilidad, agendamiento,
    cancelación, reagendamiento) contra si la tool correspondiente
    `fueLlamada(...)` en este turno (usa `$(nombreNodo).all()` dentro de un
    `try/catch`: si el nodo no corrió en esta ejecución, tira excepción y
    `fueLlamada` devuelve `false`).
  - `grounded = true` solo si ningún chequeo activo falló.
  - `esReintento` marca si este mismo turno ya pasó por `Preparar
    reintento` (nodo 28), para que `If: ¿ya reintentó?` (nodo 27) decida si
    corresponde un segundo intento o el fallback final.

- **Salidas**: `{ output, grounded: boolean, motivo: string|null,
  esReintento: boolean }`. Va a: `If: ¿grounded?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `AI Agent`, `AI Agent(reintento)` (ambos
    conectan acá).
  - Nodo(s) siguiente(s): `If: ¿grounded?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Cobertura conocida e incompleta**: solo chequea 4 patrones
    (disponibilidad, agendado, cancelado, reagendado) — no cubre el caso de
    reagendar/cancelar un turno sin haber llamado antes a `Call 'Consultar
    mis turnos'` en ese mismo turno (bug de ambigüedad conocido, ver
    `futuras mejoras/plan-verificar-grounding.md`, "quinto chequeo",
    todavía sin agregar al código real).
  - **Cadena reconectada, plan de referencia desactualizado**:
    `futuras mejoras/plan-verificar-grounding.md` (2026-08-17) dice que
    esta cadena se desconectó (bypass: `AI Agent` → `Filtrar cierre`
    directo) por un bug de razonamiento interno filtrado al paciente,
    quedando pospuesta "sin fecha fija". El workflow real hoy (2026-09-24)
    tiene la cadena **reconectada** (`AI Agent` → `Verificar grounding`,
    como documentan las conexiones de arriba) — no hay registro en el repo
    de cuándo se reconectó ni de si el bug de razonamiento interno se
    resolvió. Ver "Discrepancias" y "A confirmar con Dueño" en
    `project status/node-list-sistema.md`.

- **Historial de cambios**:
  - 2026-08-10: nodo creado, como parte de la cadena de verificación de
    grounding con reintento (7 nodos, 25-31).
  - 2026-08-17: desconectado temporalmente del flujo principal (bypass a
    `Filtrar cierre` directo) por un bug de razonamiento interno filtrado
    al paciente — ver `futuras mejoras/plan-verificar-grounding.md`.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z): la cadena
    está reconectada (fecha exacta de reconexión no documentada en el
    repo).
