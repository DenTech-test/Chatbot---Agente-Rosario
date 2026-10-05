# Nodo 01: Consultar disponibilidad (trigger)

- **ID en n8n**: `887bad67-f1a0-466d-9ea9-412bd39cef7e`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: Consultar disponibilidad
- **Grupo funcional**: entrada del sub-workflow, compartido entre "Cerebro del agente" (pacientes), "Asesor dentista" y "Renegociación de turno"
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del sub-workflow. Recibe `dentista_id`, `tratamiento_id`,
  `fecha` y los opcionales `hora_deseada`, `excluir_turno_id` y
  `otros_dentistas_ids` para calcular horarios libres y comprobar la hora pedida con
  otros dentistas en una llamada.

- **Rol en el sistema**:
  Permite que cualquier agente conteste "¿qué horarios tenés libres el
  [fecha]?" sin tener que razonar manualmente sobre turnos ocupados ni
  duración de tratamientos — delega ese cálculo a este sub-workflow, único
  lugar del sistema donde se calcula disponibilidad (ver
  `02-turnos-ocupados-del-dia.md`).

- **Credenciales**: N/A.

- **Entradas**:
  - `dentista_id` (number)
  - `tratamiento_id` (number)
  - `fecha` (sin tipo declarado)
  - `hora_deseada` (sin tipo declarado, opcional)
  - `excluir_turno_id` (number, opcional)
  - `otros_dentistas_ids` (sin tipo declarado, texto opcional como
    `"10,11,12"`; vacío o nulo si no hace falta el chequeo cruzado).

- **Parámetros técnicos**:
  - `workflowInputs.values`: `dentista_id` (number), `tratamiento_id`
    (number), `fecha` (sin tipo), `hora_deseada` (sin tipo), `excluir_turno_id`
    (number), `otros_dentistas_ids` (sin tipo).

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Recibe los 6 valores y dispara en paralelo las dos consultas siguientes
  (`Turnos ocupados del día` y `Duración del tratamiento`).

- **Salidas**:
  - Va a `Turnos ocupados del día` y a `Duración del tratamiento` (ambas
    ramas en paralelo desde el mismo output).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (trigger).
  - Output `main` 0 → `Turnos ocupados del día`, input 0.
  - Output `main` 0 → `Duración del tratamiento`, input 0.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Ninguno de los 6 campos tiene tipo forzado excepto `dentista_id`,
    `tratamiento_id` y `excluir_turno_id` — `fecha`/`hora_deseada`/`otros_dentistas_ids` quedan sin
    tipo declarado. No genera problema porque se usan como string en las
    queries y en el cálculo de día de la semana.
  - `excluir_turno_id` se usa para que, al
    revalidar disponibilidad durante un reagendamiento, el propio turno que
    se está moviendo no cuente como "ocupado" contra sí mismo — ver
    `02-turnos-ocupados-del-dia.md`. No hay registro en el repo de la fecha
    exacta en que se agregó.
  - `pinData` del workflow trae un ejemplo real de prueba: `dentista_id: 9,
    tratamiento_id: 1, fecha: "2026-08-19", hora_deseada: "09:00"` (sin
    `excluir_turno_id`, que queda `undefined` en ese ejemplo).

- **Historial de cambios**:
  - 2026-10-01: input opcional `otros_dentistas_ids`. Documentado el
    2026-10-05 contra la versión publicada
    `8317af12-b831-440e-aca1-a50003c58409`, igual al borrador.
  - 2026-08-07: Documentación inicial en `Archivo/Consultar disponibilidad/nodes/01-trigger.md`
    (con 3 campos: `dentista_id`, `tratamiento_id`, `fecha`).
  - 2026-09-24: Nota escrita en `nodos/4-Compartidas/Consultar disponibilidad/`
    (estructura nueva del L4), verificada contra n8n (updatedAt
    2026-08-23T17:02:46.951Z). Agregados los campos `hora_deseada` y
    `excluir_turno_id`, que no estaban en la nota archivada.
