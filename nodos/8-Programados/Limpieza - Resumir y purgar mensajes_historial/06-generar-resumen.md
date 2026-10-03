# Nodo 06: Generar resumen

- **ID en n8n**: `f9c0072a-8f8a-4619-ade3-1a3fa3a942df`
- **Workflow / archivo**: "Limpieza - Resumir y purgar mensajes_historial" (`JdPyPr0gZHzYdD3z`)
- **Tipo**: OpenAI (`@n8n/n8n-nodes-langchain.openAi`, v2.3, Resource: Text, Operation: Message a Model)
- **Nombre visible**: Generar resumen
- **Grupo funcional**: forma parte de la limpieza periódica de `mensajes_historial`
- **Estado**: Productivo

- **Descripción**:
  Genera, con un solo llamado a IA, un resumen estructurado de la
  conversación completa (no decide mensaje por mensaje qué conservar).

- **Rol en el sistema**:
  Es la pieza que hace posible borrar los mensajes crudos sin perder la
  información útil de la conversación (qué turno se gestionó, con quién,
  aclaraciones del paciente) — se descartó tanto el borrado simple por
  antigüedad (pierde el 100% del contexto) como un agente que decide
  mensaje por mensaje qué borrar (riesgo de fragmentación irreversible).

- **Credenciales**:
  - `OpenAI Agente rosario` (OpenAI API, id `nZcUK9PRsR8ZtkKf`).

- **Entradas**:
  - `{ conversation_id, telefono, cantidad_mensajes, transcript }` desde
    `Armar transcript`.

- **Parámetros técnicos**:
  - Modelo: `gpt-4.1-mini` (mismo modelo ya validado en el proyecto para
    tareas de texto — económico, buen instruction-following, no hace falta
    uno más grande para extracción/resumen estructurado).
  - Resource: Text / Operation: Message a Model.

- **Expresiones clave**:
  - `{{ $json.telefono }}` → inyecta el teléfono ya conocido en el prompt,
    para que el modelo solo reporte uno nuevo si difiere.
  - `{{ $json.transcript }}` → inyecta el transcript completo armado por
    `Armar transcript`.

- **Comportamiento**:
  Le pide al modelo que devuelva, en texto breve (no JSON, no markdown):
  nombre del paciente, teléfono si difiere del ya conocido, turnos
  gestionados (acción/fecha/hora/dentista/tratamiento/estado final) y
  aclaraciones importantes del paciente — omitiendo lo que no aparezca en
  la conversación, sin inventar datos.

- **Salidas**:
  - Formato Responses API de OpenAI: `output` es un **array**, el texto
    limpio está en `output[0].content[0].text` (confirmado con ejecución
    real, id n8n `1969`, 2026-08-05 — `$json.output` a secas serializa mal).
  - Va a `Guardar resumen`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Armar transcript`
  - Nodo(s) siguiente(s): `Guardar resumen`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  El campo de salida real (`output[0].content[0].text`) no es obvio desde
  la documentación del nodo — confirmarlo contra una ejecución real fue
  necesario antes de dar por buena la query de `Guardar resumen`.

- **Historial de cambios**:
  - 2026-08-05: Creación del nodo, activo desde entonces.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-08-07T15:53:11.167Z); sin cambios de contenido (solo formato del campo "Workflow / archivo").
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 0): credencial cambiada de `OpenAi account` (`zo6bVOy7danTBQuk`) a `OpenAI Agente rosario`, con la API key del proyecto propio de OpenAI que tiene tope de gasto.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-09-29T17:23:04.070Z); el resto del nodo sin cambios.
