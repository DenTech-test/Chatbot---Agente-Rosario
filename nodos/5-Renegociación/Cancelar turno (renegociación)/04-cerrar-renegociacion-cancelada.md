# Nodo 04: Cerrar renegociación (cancelada)

- **ID en n8n**: `a9f4a792-c0cd-4abe-b4f1-63dc7f926148`
- **Workflow / archivo**: "Cancelar turno (renegociación)" (`D13joDImr3hO0bnL`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Cerrar renegociación (cancelada)
- **Grupo funcional**: Cancelación desde una renegociación
- **Estado**: Productivo.

Fuente: n8n-nativo.get_workflow_details; versión publicada `c1759c01-4465-4d65-83a1-73146f9ea6bc`; publicado = borrador; `updatedAt: 2026-10-31T23:49:36.387Z`; leído el 2026-11-10.

- **Descripción**:
  Cierra de forma determinística la fila pendiente del turno cancelado.

- **Rol en el sistema**:
  Sin este cierre la fila seguiría pendiente y secuestraría los mensajes siguientes hacia Renegociación de turno (Cerebro del agente, nota 12: If: ¿tiene renegociación activa?).

- **Credenciales**: `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  Solo la rama true de ¿Se canceló?; toma turno_id del trigger.

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "query": "UPDATE renegociaciones_activas\nSET estado = 'cancelada', updated_at = now()\nWHERE turno_id = $1 AND estado = 'pendiente'\nRETURNING id",
  "options": {
    "queryReplacement": "={{ [$('When Executed by Another Workflow').item.json.turno_id] }}"
  }
}
```

- **Expresiones clave**:
  Las expresiones literales figuran completas en los parámetros anteriores; N/A si no hay expresiones.

- **Comportamiento**:
  La guarda `AND estado = 'pendiente'` evita pisar una fila ya cerrada por otra vía, por ejemplo un reagendo casi simultáneo.

- **Salidas**:
  `{ id }` si actualizó, o ítem vacío si fueron 0 filas; ambos van a Respuesta OK.

- **Conexiones**:
  - Anterior: `¿Se canceló?`, output 0.
  - Output 0 → `Respuesta OK`, input 0.

- **Manejo de errores (configuración)**:
  `alwaysOutputData: true`, `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`. Sin onError explícito: agotados los intentos falla.

- **Notas / gotchas**:
  - Índice único parcial `renegociaciones_activas_turno_pendiente_uk` (`WHERE estado = 'pendiente'`): pasar a cancelada libera el turno de ese índice.
  - Este wrapper es el único lugar que pasa la renegociación a cancelada; Vencer usa vencida y Reagendar usa resuelta.
  - Cancelar el turno y cerrar la fila son dos escrituras separadas. Si falla el cierre tres veces, queda turno cancelado y fila pendiente; Vencer la marca vencida en su próxima corrida horaria y avisa “turno no vigente”. Riesgo aceptado, cubierto por A12 del plan.
  - Con 0 filas alwaysOutputData emite un ítem: Respuesta OK sí corre.

- **Historial de cambios**:
  - 2026-09-09: UPDATE de cierre creado.
  - 2026-10-31: reintento de 3 intentos / 3000 ms; SQL sin cambios, publicado el 01/11.
  - 2026-11-10: nota separada, conservando advertencias del workflow.md.
