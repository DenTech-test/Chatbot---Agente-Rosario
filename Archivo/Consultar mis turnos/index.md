# Índice del flujo: Consultar mis turnos

## Visión global

Sub-workflow de n8n invocado por "Cerebro del agente" como tool para listar
los próximos turnos confirmados de un cliente. Es el sub-workflow más simple
de los cinco conectados al cerebro: solo trigger + una query.

## Nodos principales

- `01-trigger.md` → recibe `cliente_id` desde Cerebro del agente.
- `02-turnos-agendados-del-paciente.md` → trae los turnos futuros confirmados de ese cliente.

## Conexiones y lógica

### Consulta de turnos futuros

- **`When Executed by Another Workflow` (trigger) → `Turnos agendados del paciente`**
  - **Razón**: única lógica del flujo — traer los turnos futuros confirmados
    del cliente para que el agente se los liste.
  - **Lógica**: join `turnos`/`tratamientos`/`clientes` (esta última usada
    tanto para pacientes como dentistas) filtrando por `cliente_id`, estado
    `confirmado` y fecha/hora futura respecto de `now()`.

## Estado actual del flujo

- **Implementados**: los 2 nodos, activo y en producción en n8n (id `SuvpnwCy2yUryDpF`).
- **En desarrollo**: ninguno.
- **Pendientes**: ninguno.

## Historial de cambios

- 2026-08-07: Documentación inicial.
