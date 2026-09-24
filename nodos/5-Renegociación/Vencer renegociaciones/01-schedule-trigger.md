# Nodo 01: Schedule Trigger

- **ID en n8n**: `ef866d2a-155d-4f83-89c8-6baf5a99a740`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: Schedule Trigger (`n8n-nodes-base.scheduleTrigger`, v1.4)
- **Nombre visible**: Schedule Trigger
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo, activo.

- **Descripción**:
  Dispara el barrido de vencimiento de renegociaciones abandonadas una vez por hora — mismo patrón que los workflows `Limpieza -` del grupo `8-Programados`.

- **Rol en el sistema**:
  Sin este barrido, una renegociación `pendiente` que el paciente nunca contesta (o rechaza sin cerrar) quedaría `pendiente` para siempre: secuestraría indefinidamente los mensajes de ese paciente en "Renegociación de turno" y el turno afectado seguiría `confirmado` en un día que el dentista bloqueó.

- **Credenciales**: N/A.

- **Entradas**: N/A (trigger de tiempo, sin ítem de entrada).

- **Parámetros técnicos**:
  - Trigger Rules → Trigger Interval: `Hours`.
  - Hours Between Triggers: `1` (`rule.interval[0].field: "hours"`, valor por defecto de n8n, cada 1 hora).

- **Expresiones clave**: N/A.

- **Comportamiento**: Corre cada hora, sin condición.

- **Salidas**: ítem vacío (disparo) → `Renegociaciones a vencer`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (nodo de inicio).
  - Nodo(s) siguiente(s): `Renegociaciones a vencer`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-09-08 (`today's plan/plan maestro de mejora/renegociacion-vencida.md`, Parte A): workflow y nodo creados.
  - 2026-09-24: primera documentación (L7).
