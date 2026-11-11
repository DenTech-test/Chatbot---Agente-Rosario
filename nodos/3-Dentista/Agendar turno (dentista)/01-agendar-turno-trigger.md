# Nodo 01: Agendar turno (trigger de "Agendar turno (dentista)")

- **ID en n8n**: `7b2b73b0-0697-428f-9c44-10b5f58298ee`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`), clon de "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: Agendar turno (nombre real del nodo en n8n, no el genérico "When Executed by Another Workflow" — igual que en "Reagendar turno (dentista)")
- **Grupo funcional**: Punto de entrada del sub-workflow de agendado (lado dentista)
- **Estado**: Productivo, activo desde el 2026-09-12.

- **Descripción**:
  Recibe los datos del turno que el dentista quiere agendarle a un paciente
  existente por nombre.

- **Rol en el sistema**:
  Frontera de entrada de la Función 1 de `notificacion-acciones-dentista.md`
  (agendar turno con aviso al paciente). Mismos campos que el trigger de
  "Agendar turno" (paciente), salvo `como_particular` (el trigger del paciente tiene 6 campos
  desde la ronda 1 de obra social, 03/11; este sigue con 5) — no hay campo `rol`/`dentista_id` extra de
  autorización porque acá `dentista_id` ya viene decidido por quién ejecuta
  la acción (el `AI Agent` de "Asesor dentista", que fija `dentista_id`
  siempre desde el ítem actual, nunca en modo IA).

- **Credenciales**: N/A.

- **Entradas**:
  - `{ cliente_id: number, dentista_id: number, tratamiento_id: number, fecha: string, hora_inicio: string }`.
  - Viene de: `Call 'Agendar turno'` en "Asesor dentista" (tool del `AI Agent`, pipeline 6).

- **Parámetros técnicos**:
  - Workflow Inputs → Values, 5 campos: `cliente_id` (Number), `dentista_id`
    (Number), `tratamiento_id` (Number), `fecha` (sin tipo forzado), `hora_inicio`
    (sin tipo forzado).

- **Expresiones clave**: N/A.

- **Comportamiento**: Pasa los 5 campos tal cual. Va a: `Revalidar slot libre`.

- **Salidas**: `{ cliente_id, dentista_id, tratamiento_id, fecha, hora_inicio }`. Va a: `Revalidar slot libre`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Revalidar slot libre`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `pinData` de prueba fijado en n8n: `{ cliente_id: 13, dentista_id: 9,
    tratamiento_id: 3, fecha: "2026-09-03", hora_inicio: "11:00" }` (cliente
    de prueba de Dueño, Dentista A) — no se usa en producción, solo queda
    disponible para ejecutar el workflow suelto desde el canvas.

- **Historial de cambios**:
  - 2026-09-12: workflow creado clonando "Agendar turno" (`mzjO31ZGj9opz0d4`)
    y agregando la cadena de aviso al paciente (`today's plan/notificacion-acciones-dentista.md`, Función 1).
  - 2026-09-24 (L6): nota creada por primera vez. Verificado contra n8n
    (updatedAt 2026-09-16T22:56:46.090Z).
