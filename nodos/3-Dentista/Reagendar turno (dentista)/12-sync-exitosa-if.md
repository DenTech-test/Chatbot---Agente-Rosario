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
  Parecido a "Agendar turno (dentista)" (allí, si la sincronización falla, el
  turno se marca `estado = 'error'`; no se restaura nada): si la sincronización
  falla, se revierte el cambio en `turnos` al horario anterior (a diferencia de "Cancelar", donde la baja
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

- **Comportamiento**: Output 0 (`sync_exitosa == true`) → `Cerrar renegociación si corresponde`; recién después sigue la cadena en serie `Preparar mensaje de reagendado` → `Mensaje por idioma` → `Call 'Avisar al paciente'` → `Responder éxito`. Output 1 → `Revertir turno a horario anterior`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Sincronizar turno con Calendar'` | `main` / 0 | `¿Sync exitosa?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 0 | `Cerrar renegociación si corresponde` / 0 |
  | `¿Sync exitosa?` | `main` / 1 | `Revertir turno a horario anterior` / 0 |


- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Mismo patrón que "Agendar turno (dentista)" — el aviso
  al paciente solo se dispara si la sincronización salió bien.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.

- 2026-10-12: conexiones de la tanda-renegociacion verificadas contra publicado (`updatedAt` 2026-10-11T22:30:40.784Z). Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.
