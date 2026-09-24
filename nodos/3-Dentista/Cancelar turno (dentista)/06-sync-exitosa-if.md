# Nodo 06: ¿Sync exitosa? (Cancelar turno (dentista))

- **ID en n8n**: `74296567-5083-459c-9025-eaf2cb706345`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Sync exitosa?
- **Grupo funcional**: Bifurcación según resultado de la sincronización con Calendar
- **Estado**: Productivo.

- **Descripción**:
  Evalúa si `Call 'Sincronizar turno con Calendar'` borró bien el evento.

- **Rol en el sistema**:
  A diferencia de "Agendar"/"Reagendar" (dentista), acá **ambas** ramas
  confirman la cancelación al dentista — la única diferencia es si además se
  avisa a Dueño por Telegram del fallo de borrado (decisión 3 de
  `notificacion-acciones-dentista.md`: la cancelación en base ya es
  irreversible en este punto).

- **Credenciales**: N/A.

- **Entradas**: `{ sync_exitosa: boolean }`. Viene de: `Call 'Sincronizar turno con Calendar'`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.sync_exitosa }}`
    - Operador: `true` (boolean, single value)

- **Expresiones clave**:
  - `{{ $json.sync_exitosa }}` → resultado del sub-workflow de Calendar.

- **Comportamiento**:
  - `true` → `Responder cancelación confirmada`.
  - `false` → `Responder cancelación confirmada` **y**, en paralelo, `Send a text message` (aviso a Dueño por Telegram).

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Sincronizar turno con Calendar'`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `sync_exitosa == true` | `Responder cancelación confirmada` |
    | false | `sync_exitosa == false` | `Responder cancelación confirmada` **y** `Send a text message` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Nodo distinto a "Agendar"/"Reagendar" (dentista)**: en esos dos
    workflows, la rama `false` de `¿Sync exitosa?` NO confirma éxito (revierte
    o marca error). Acá, la rama `false` también manda a `Responder
    cancelación confirmada` — porque la cancelación en `turnos` ya se
    escribió de forma irreversible en `Update rows in a table`, antes de
    siquiera intentar la sincronización. Ver decisión 3 de
    `today's plan/notificacion-acciones-dentista.md`.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
