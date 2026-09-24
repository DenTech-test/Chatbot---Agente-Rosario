# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `cfb8fccb-f54e-4eca-91ca-0a9109cf85b2`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: entrada del sub-workflow compartido de sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada único del sub-workflow: recibe el `turno_id` a
  sincronizar y no hace nada más que exponerlo al resto del flujo.

- **Rol en el sistema**:
  Es el sub-workflow compartido que centraliza toda la integración con
  Google Calendar (crear, actualizar, borrar eventos) para los tres
  workflows de paciente (Agendar/Reagendar/Cancelar turno, grupo
  `2-Paciente`) y, en principio, sus equivalentes "(dentista)" — en vez de
  que cada workflow que toca un turno hable directo con la API de Google.
  Decide todo el comportamiento a partir de un solo dato de entrada
  (`turno_id`), volviendo a leer el estado real del turno desde Supabase en
  `Traer turno completo`.

- **Credenciales**: N/A.

- **Entradas**: `{ turno_id: number }`. Viene de: quien invoque este
  sub-workflow (`Call 'Sincronizar turno con Calendar'` en cada workflow
  llamador).

- **Parámetros técnicos**:
  - Workflow Inputs → Values: 1 campo, `turno_id` (Number).

- **Expresiones clave**: N/A.

- **Comportamiento**: pasa `turno_id` tal cual. Va a: `Traer turno completo`.

- **Salidas**: `{ turno_id }`. Va a: `Traer turno completo`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Traer turno completo`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  Este sub-workflow no recibe ningún otro dato del turno (ni `dentista_id`,
  ni `fecha`, ni `estado`) — todo se vuelve a leer de la base en
  `Traer turno completo`, para no depender de que el llamador mande datos
  consistentes con lo que ya está guardado.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
