# Nodo 01: When Executed by Another Workflow (trigger de "Derivar a dentista")

- **ID en n8n**: `7b4ee6f5-c1e0-4076-98b1-3cf8622c1aef`
- **Workflow / archivo**: "Derivar a dentista" (`z976901fyjbuhaBy`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Punto de entrada del sub-workflow de derivación
- **Estado**: Productivo, probado el 2026-08-10 (ejecución `2766`).

- **Descripción**:
  Recibe la conversación de Chatwoot a etiquetar y un motivo opcional,
  invocado por `Call 'Derivar a dentista'` desde "Cerebro del agente".

- **Rol en el sistema**:
  Frontera de entrada de la derivación mínima real (decisión 8 de
  `asesor-dentista.md`): en vez de decirle al paciente "llamá a la clínica",
  el bot etiqueta la conversación con `necesita-dentista` para que un
  dentista la revise en el panel de Chatwoot.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ account_id: number, conversation_id: number, motivo?: string }`.
  - Viene de: `Call 'Derivar a dentista'` en "Cerebro del agente".

- **Parámetros técnicos**:
  - Workflow Inputs → Values, 3 campos: `account_id` (Number),
    `conversation_id` (Number), `motivo` (String, opcional).

- **Expresiones clave**: N/A.

- **Comportamiento**: Pasa los 3 campos tal cual. Va a: `Traer etiquetas actuales`.

- **Salidas**: `{ account_id, conversation_id, motivo }`. Va a: `Traer etiquetas actuales`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Traer etiquetas actuales`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Es la versión **mínima** del mecanismo de "derivación a dentista"
    confirmado el 2026-08-09 (etiqueta + aviso por canal externo) — este
    workflow solo implementa la etiqueta. El aviso por canal externo sigue
    diferido (falta definir el canal), ver `futuras mejoras/
    derivacion-a-dentistas.md`.

- **Historial de cambios**:
  - 2026-08-10: workflow creado y activado.
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Derivar a dentista/`
    (estructura nueva del L4), renumerada de `32` a `01`. Revisada contra
    n8n (updatedAt 2026-09-06T20:01:03.695Z); sin cambios de comportamiento.
