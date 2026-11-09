# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `5967b22a-b09e-4be8-b093-670327304a10`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`, workflow nuevo).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3)
- **Estado**: Productivo.

- **Descripción**:
  Trigger único de "Renegociación de turno" — recibe tanto el mensaje sintético `[SISTEMA]` que arranca la negociación (desde "Detectar turnos afectados", nota 08) como cada respuesta real del paciente durante la charla (desde "Cerebro del agente", nota 13). Decisión 4 del plan: un solo workflow atiende ambos casos.

- **Rol en el sistema**:
  Punto de entrada único del agente que negocia el reagendo — no existen dos agentes separados para "iniciar" y "continuar" la charla, evitando duplicar prompt y tools.

- **Credenciales**: N/A.

- **Entradas**: según quién llame — `Call 'Detectar turnos afectados'` (es_inicio=true, primer contacto) o `Call 'Renegociación de turno'` en "Cerebro del agente" (es_inicio=false, respuesta del paciente).

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `0195bc19-c911-410e-8015-e374f25137d4`; `updatedAt: 2026-11-09T17:43:35.066Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

```json
{
  "workflowInputs": {
    "values": [
      {
        "name": "content"
      },
      {
        "name": "conversation_id",
        "type": "number"
      },
      {
        "name": "account_id",
        "type": "number"
      },
      {
        "name": "telefono"
      },
      {
        "name": "nombre"
      },
      {
        "name": "cliente_id",
        "type": "number"
      },
      {
        "name": "turno_id",
        "type": "number"
      },
      {
        "name": "es_inicio",
        "type": "boolean"
      },
      {
        "name": "dentista_id",
        "type": "number"
      },
      {
        "name": "tratamiento_id",
        "type": "number"
      },
      {
        "name": "idioma"
      }
    ]
  }
}
```

- **Expresiones clave**:

N/A.

- **Comportamiento**: Pasa el ítem completo a `Traer horario del dentista`, sin transformación.

El trigger agrega idioma (sin tipo explícito, como content). Contexto temporal normaliza cualquier valor distinto de pt-BR a es-AR.

- **Salidas**: los 10 campos de entrada tal cual.

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (nodo de inicio).
  - Nodo(s) siguiente(s): `Traer horario del dentista` (main 0 → input 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `es_inicio` no lo usa ningún nodo del workflow directamente (ni el `AI Agent`, que decide por el prefijo `[SISTEMA]` en `content`) — queda disponible en el trigger por si hiciera falta a futuro, pero hoy es informativo.
  - `dentista_id`/`tratamiento_id` se agregaron en el paso 7 del plan (2026-08-11), no estaban en el diseño original del paso 4 — ver la nota 08 de "Detectar turnos afectados" y la nota 06 de este workflow para el resto de la cadena de ese fix.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-10-20: Salida publicada a Traer horario del dentista; Contexto temporal recupera los diez campos del trigger por nombre.
  - 2026-08-11: workflow y nodo creados (paso 4 del plan), 8 Workflow Inputs iniciales.
  - 2026-08-11: sumados `dentista_id`/`tratamiento_id` (paso 7).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 09 a 01, referencias cruzadas corregidas, sin más cambios de contenido.
