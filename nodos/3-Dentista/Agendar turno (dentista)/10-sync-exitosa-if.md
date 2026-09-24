# Nodo 10: ¿Sync exitosa?

- **ID en n8n**: `4c839ffc-35b8-43b1-8930-04eeb980ced9`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Sync exitosa?
- **Grupo funcional**: Bifurcación según resultado de la sincronización con Calendar
- **Estado**: Productivo.

- **Descripción**:
  Evalúa si `Call 'Sincronizar turno con Calendar'` sincronizó bien el evento.

- **Rol en el sistema**:
  Punto donde se decide si el agendado se confirma (turno + Calendar en
  sintonía) o se revierte a `error` — no se le confirma al dentista/paciente
  un turno que en los hechos no quedó reflejado en Calendar.

- **Credenciales**: N/A.

- **Entradas**: `{ sync_exitosa: boolean }`. Viene de: `Call 'Sincronizar turno con Calendar'`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.sync_exitosa }}`
    - Operador: `true` (boolean, single value)

- **Expresiones clave**:
  - `{{ $json.sync_exitosa }}` → resultado del sub-workflow de Calendar.

- **Comportamiento**:
  - `true` → `Responder éxito` **y**, en paralelo, `Traer datos de contacto`
    (arranca la cadena de aviso al paciente — decisión 3 de
    `notificacion-acciones-dentista.md`: solo se avisa si la sync salió bien).
  - `false` → `Marcar turno con error de sync`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Sincronizar turno con Calendar'`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `sync_exitosa == true` | `Responder éxito` **y** `Traer datos de contacto` |
    | false | `sync_exitosa == false` | `Marcar turno con error de sync` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - A diferencia de "Agendar turno" (paciente), donde la rama `true` solo va
    a `Responder éxito`, acá también dispara la cadena de aviso al paciente
    (nodos 18-23) — es la diferencia funcional central de este clon.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original y recableado para además disparar
    la cadena de aviso al paciente en la rama `true`.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
