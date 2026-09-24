# Nodo 03: Calcular tramos sin cubrir

- **ID en n8n**: `ffebec9e-48f2-4ca2-a947-5dfe801a96a5`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Calcular tramos sin cubrir
- **Grupo funcional**: Cálculo de cobertura parcial del bloqueo pedido
- **Estado**: Productivo

- **Descripción**:
  Resta, día por día, la ventana pedida por el dentista menos los bloqueos
  ya existentes que se solapan (fusionados si se tocan entre sí), y devuelve
  solo los tramos que realmente faltan bloquear. Si no queda ningún tramo
  sin cubrir, señala que todo el rango pedido ya estaba bloqueado.

- **Rol en el sistema**:
  Es el corazón del rediseño "cobertura parcial de bloqueos"
  (`plan maestro de mejora/cobertura-parcial-bloqueo.md`): antes de este
  nodo, pedir bloquear un rango que se solapaba parcialmente con uno
  existente podía insertar filas duplicadas para la parte ya bloqueada, o
  el `If` siguiente decidía en base a "hay algún solapamiento" sin
  distinguir "todo cubierto" de "una parte cubierta, falta el resto". Con
  este cálculo, "Insertar bloqueo" solo recibe los tramos que de verdad hay
  que escribir.

- **Credenciales**: N/A.

- **Entradas**:
  - Ítems de `Chequear bloqueo existente` (`{ id, fecha, hora_inicio,
    hora_fin, motivo }` por cada bloqueo existente que se solapa; puede
    llegar 1 ítem vacío `{}` si no hay ninguno) + lee además el ítem
    original del trigger vía `$('When Executed by Another Workflow').first()`.
  - Viene de: `Chequear bloqueo existente`.

- **Parámetros técnicos** (resumen; ~75 líneas, código crítico así que se
  copia completo):
  ```javascript
  // Ventana pedida por el dentista (viene del trigger de este mismo workflow)
  const trigger = $('When Executed by Another Workflow').first().json;
  const dentistaId = Number(trigger.dentista_id);
  const fechaInicio = trigger.fecha_inicio;
  const fechaFin = trigger.fecha_fin;
  const horaInicioPedida = trigger.hora_inicio || null;
  const horaFinPedida = trigger.hora_fin || null;
  const motivo = trigger.motivo || null;

  // Bloqueos ya guardados que se solapan con el rango pedido (de "Chequear
  // bloqueo existente"). alwaysOutputData puede traer 1 item vacío ({}) cuando
  // no hay ningún solapamiento — se descarta.
  const existentes = $input.all()
    .map(item => item.json)
    .filter(row => row.id !== undefined);

  function aSegundos(hora) { /* HH:MM:SS -> segundos */ }
  function aHora(segundos) { /* segundos -> HH:MM:SS */ }
  function diasEntre(inicio, fin) { /* un día por cada fecha del rango, UTC */ }

  const tramosSinCubrir = [];

  for (const dia of diasEntre(fechaInicio, fechaFin)) {
    // Ventana pedida para este día puntual (mismo CASE WHEN que la SQL)
    const ventanaInicio = aSegundos(dia === fechaInicio && horaInicioPedida ? horaInicioPedida : '00:00:00');
    const ventanaFin = aSegundos(dia === fechaFin && horaFinPedida ? horaFinPedida : '23:59:59');

    // Bloqueos existentes de este día, fusionados si se tocan o se solapan
    const ocupados = existentes
      .filter(b => b.fecha === dia)
      .map(b => ({ inicio: aSegundos(b.hora_inicio), fin: aSegundos(b.hora_fin) }))
      .sort((a, b) => a.inicio - b.inicio)
      .reduce((fusionados, b) => { /* fusiona solapados/contiguos */ }, []);

    // Resta: ventana pedida menos los bloqueos existentes ya fusionados
    let cursor = ventanaInicio;
    for (const bloqueo of ocupados) {
      if (bloqueo.inicio > cursor) {
        tramosSinCubrir.push({
          dentista_id: dentistaId, fecha: dia,
          hora_inicio: aHora(cursor), hora_fin: aHora(Math.min(bloqueo.inicio, ventanaFin)),
          motivo, hubo_bloqueo_previo: ocupados.length > 0,
        });
      }
      cursor = Math.max(cursor, bloqueo.fin);
      if (cursor >= ventanaFin) break;
    }
    if (cursor < ventanaFin) {
      tramosSinCubrir.push({
        dentista_id: dentistaId, fecha: dia,
        hora_inicio: aHora(cursor), hora_fin: aHora(ventanaFin),
        motivo, hubo_bloqueo_previo: ocupados.length > 0,
      });
    }
  }

  // Nada del rango pedido quedó sin cubrir: todo ya estaba bloqueado de antes.
  if (tramosSinCubrir.length === 0) {
    return existentes.map(row => ({ json: { ...row, ya_bloqueado: true } }));
  }
  return tramosSinCubrir.map(t => ({ json: t }));
  ```

- **Expresiones clave**: N/A (Code node, no expresiones n8n; ver JS arriba).

- **Comportamiento**:
  - Para cada día del rango `fecha_inicio`-`fecha_fin` (inclusive), calcula
    la ventana pedida ese día (mismo `CASE WHEN` que usaba la SQL de
    "Chequear bloqueo existente" y de la nueva "Insertar bloqueo"): el
    primer día usa `hora_inicio` si vino, el último usa `hora_fin` si vino,
    los intermedios son el día completo.
  - Fusiona los bloqueos existentes de ese día que se tocan o se solapan
    entre sí, y resta esa cobertura de la ventana pedida — el resultado son
    0, 1 o más tramos sin cubrir por día (ej. un bloqueo existente a mitad
    de la ventana pedida genera dos tramos, uno antes y otro después).
  - Si la resta da 0 tramos en **todos** los días del rango, todo el rango
    pedido ya estaba bloqueado de punta a punta: devuelve los bloqueos
    existentes con `ya_bloqueado: true` (sin insertar nada nuevo).
  - Si queda al menos un tramo sin cubrir, devuelve solo esos tramos (cada
    uno con `hubo_bloqueo_previo` para saber después si el resultado final
    es "bloqueo enteramente nuevo" o "parcial").

- **Salidas**: N ítems `{ dentista_id, fecha, hora_inicio, hora_fin, motivo,
  hubo_bloqueo_previo }` (uno por tramo sin cubrir), o N ítems `{ ...bloqueo
  existente, ya_bloqueado: true }` si no falta cubrir nada. Va a: `If: ¿Hay
  bloqueo existente?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Chequear bloqueo existente`.
  - Nodo(s) siguiente(s): `If: ¿Hay bloqueo existente?`.

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - Reemplaza al `generate_series` que antes vivía directo en el `INSERT` de
    "Insertar bloqueo" — la generación de "un día por fila" se movió de SQL
    a JS porque acá hace falta lógica de fusión de intervalos (no
    expresable con una sola sentencia SQL simple) antes de decidir qué
    insertar.
  - El campo `ya_bloqueado` que agrega este nodo es el que lee la condición
    del `If: ¿Hay bloqueo existente?` (`{{ $json.ya_bloqueado === true }}`).

- **Historial de cambios**:
  - 2026-09-2x (`today's plan/plan maestro de mejora/cobertura-parcial-bloqueo.md`,
    paso 2a): nodo creado, insertado entre `Chequear bloqueo existente` y el
    `If` (que hasta entonces conectaban directo).
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-11T23:19:35.699Z).
