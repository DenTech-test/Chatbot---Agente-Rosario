# Nodo 10: Responder resultado del bloqueo

- **ID en n8n**: `136e9fc0-bc14-4c38-baf0-ca6bc4acc623`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Responder resultado del bloqueo
- **Grupo funcional**: Armado de la respuesta final del sub-workflow (rama "bloqueo nuevo")
- **Estado**: Productivo

- **Descripción**:
  Junta todos los tramos que se insertaron (calculados por `Calcular tramos
  sin cubrir`) en un solo ítem de respuesta, con `bloqueo_nuevo: true` y
  `bloqueo_parcial` (`true` si al menos uno de los tramos tenía
  `hubo_bloqueo_previo`).

- **Rol en el sistema**:
  Es el nodo que le da al `AI Agent` de "Asesor dentista" la información que
  necesita para distinguir, en el pipeline 3 paso 6, entre "bloqueo
  enteramente nuevo" y "se completó lo que faltaba" (bloqueo parcial) —
  sin este cálculo, la tool `Call 'Bloquear horario'` solo devolvería las N
  filas insertadas por separado, sin un resumen que el modelo pueda leer de
  un vistazo.

- **Credenciales**: N/A.

- **Entradas**: ítems de `Call 'Detectar turnos afectados'` (uno por tramo,
  `{ success: true }`) — pero lee los datos reales de `Calcular tramos sin
  cubrir` por nombre de nodo, no de este ítem.

- **Parámetros técnicos** (código completo, ~10 líneas):
  ```javascript
  const tramos = $('Calcular tramos sin cubrir').all().map(item => item.json);
  const bloqueoParcial = tramos.some(t => t.hubo_bloqueo_previo === true);

  return [{
    json: {
      bloqueo_nuevo: true,
      bloqueo_parcial: bloqueoParcial,
      tramos_bloqueados: tramos.map(t => ({
        fecha: t.fecha,
        hora_inicio: t.hora_inicio,
        hora_fin: t.hora_fin,
      })),
    },
  }];
  ```

- **Expresiones clave**: N/A (Code node; ver JS arriba).

- **Comportamiento**: Lee **todos** los ítems que pasaron por "Calcular
  tramos sin cubrir" (no solo el ítem actual), arma un único objeto de
  respuesta con `bloqueo_nuevo: true`, `bloqueo_parcial` (`true` si algún
  tramo tenía un bloqueo previo pegado a él) y la lista de tramos
  bloqueados (solo fecha/hora, sin `motivo` ni `dentista_id`).

- **Salidas**: un único ítem `{ bloqueo_nuevo: true, bloqueo_parcial:
  boolean, tramos_bloqueados: [{ fecha, hora_inicio, hora_fin }, ...] }` —
  este es el resultado final que recibe `Call 'Bloquear horario'` en
  "Asesor dentista" en la rama "bloqueo nuevo".

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Detectar turnos afectados'`.
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama del workflow).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Colapsa N ítems en 1**: a diferencia del resto de los nodos de esta
    rama (que corren una vez por tramo), este nodo corre una sola vez y lee
    todos los tramos con `$('Calcular tramos sin cubrir').all()` — el
    resultado final que ve el dentista es un solo mensaje, no uno por día
    bloqueado.
  - Los campos `bloqueo_nuevo: true` / `bloqueo_parcial` son exactamente los
    que el `systemMessage` del `AI Agent` de "Asesor dentista" (pipeline 3,
    paso 6) usa para decidir qué decirle al dentista.

- **Historial de cambios**:
  - 2026-09-2x (`plan maestro de mejora/cobertura-parcial-bloqueo.md`, paso
    2e): nodo creado, agregado después de `Call 'Detectar turnos afectados'`.
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-11T23:19:35.699Z).
