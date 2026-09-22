# registro-y-archivo — proceso (bitácora de investigación)

> No se lee por defecto. Solo si Dueño pregunta el porqué de una decisión.

## Decisiones y de dónde salieron

- **Carpeta por workflow espejando n8n** (1.1): respuesta directa de Dueño en
  `AskUserQuestion` del 2026-09-06 ("una mezcla entre híbrido y una carpeta
  por workflow… fíjate cómo los tengo organizados en n8n… carpetas que alojan
  varios flujos porque son de lo mismo"). El MCP no expone `folders` de n8n
  (verificado con `tools_documentation` de `n8n_list_workflows`: solo `tags`,
  `projectId`), por eso queda como input manual.
- **Profundidad escalonada** (1.2): elección de Dueño en el mismo
  `AskUserQuestion`. Umbral ≤4 nodos sin ramas = criterio de Claude para
  operacionalizarlo (un SELECT de 2 nodos no necesita 2 notas).
- **`Archivo/planes/` para multi-flujo + distribuir contenido a cada workflow
  antes de archivar** (2.2, 2.3): instrucción explícita de Dueño en el
  `AskUserQuestion` ("si hay un plan que toca el nodo del flujo 1, 5 y 3… los
  cambios del flujo 1 en su archivo, los del 3 en el del 3…").
- **Borrar los 0 bytes** (2.5): elección de Dueño.
- **Estado preliminar del triage** (2.1): cruzado con las memorias
  `demo-secretaria absorbido`, `project_plan_cambio_prompt_agente`,
  `project_plan_manejo_errores_agente`, `project_reestructuracion_prompt_cerebro`,
  `project_reestructuracion_prompt_asesor_dentista`, y el `pickup/handoff/latest.md`.
  Los 4 "confirmar" son los que Claude no leyó en esta sesión.
- **`ESTADO.md` como índice** (2.4): deriva del problema que planteó Dueño
  ("me pierdo entre las planificaciones, te tengo que pedir que las leas por
  mí"). Formato de una línea por plan = mínimo para orientarse sin abrir cada
  archivo.
- **Inventario base**: `project status/inventario-flujos-2026-09-06.md`
  (relevamiento de esta misma sesión con `n8n_list_workflows` +
  `n8n_get_workflow`).
