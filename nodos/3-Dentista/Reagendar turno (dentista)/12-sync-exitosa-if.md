# Nodo 12: ¿Sync exitosa? (Reagendar turno (dentista))

- **ID en n8n**: `21e3ce33-5254-4446-9c75-210568cf677a`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Sync exitosa?
- **Grupo funcional**: Bifurcación según resultado de la sincronización con Calendar
- **Estado**: Productivo.

- **Descripción**:
  Evalúa si `Call 'Sincronizar turno con Calendar'` actualizó bien el evento.

- **Rol en el sistema**:
  Igual que en "Agendar turno (dentista)": si la sincronización falla, se
  revierte el cambio en `turnos` (a diferencia de "Cancelar", donde la baja
  ya es irreversible) — no se le confirma al dentista/paciente un cambio que
  en los hechos no quedó reflejado en Calendar.

- **Credenciales**: N/A.

- **Entradas**: `{ sync_exitosa: boolean }`. Viene de: `Call 'Sincronizar turno con Calendar'`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.sync_exitosa }}`
    - Operador: `true` (boolean, single value)

- **Expresiones clave**:
  - `{{ $json.sync_exitosa }}` → resultado del sub-workflow de Calendar.

- **Comportamiento**:
  - `true` → `Responder éxito` **y**, en paralelo, `Buscar contacto en
    Chatwoot (reagendar dentista)` (arranca el aviso al paciente — decisión 3
    de `notificacion-acciones-dentista.md`).
  - `false` → `Revertir turno a horario anterior`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Sincronizar turno con Calendar'`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `sync_exitosa == true` | `Responder éxito` **y** `Buscar contacto en Chatwoot (reagendar dentista)` |
    | false | `sync_exitosa == false` | `Revertir turno a horario anterior` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Mismo patrón que "Agendar turno (dentista)" — el aviso
  al paciente solo se dispara si la sincronización salió bien.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
