# Precios de los tratamientos — proceso (qué se consultó)

No se lee por defecto: solo si Dueño pregunta el porqué de una decisión de
`precio-tratamientos.md`.

| Decisión | Qué se consultó |
|---|---|
| 1. Base + herramienta, no prompt | `prompt de agentes/cerebro/prompt-cerebro.md` v37 ("Datos de la clínica", "Tablas de referencia", pipelines 5 y 6); `futuras mejoras/precio-tratamientos.md` (11/08 y 12/10, actualización del panel 05/10); `horario-de-atencion-configurable.md` (mismo camino: dato de la clínica a la base). Memoria `project_reduccion_tokens_openai` (el prompt se paga en cada mensaje). |
| 2. Tabla con precio general + por dentista | `config/esquema-base.sql` (`tratamientos`, `clientes.id bigint`, permisos de `n8n_app`, RLS en todas las tablas, parte 3 de índices); pregunta C2 de `cuestionario-clinica.md`. `nulls not distinct` es de Postgres 15 (Supabase usa 15 o más; se verifica al correr el Cambio 0). |
| 3. Texto armado en el Code, `sin_precio` | `nodos/2-Paciente/Consultar mis turnos/workflow.md` (modelo de 3 nodos, `alwaysOutputData` + guarda); memorias `project_patron_subworkflow_sin_respuesta` y `project_bug_alwaysoutputdata_fecha_vacia`; `node-list-sistema.md`, duda de `Consultar stock` (numeric/bigint llegan como texto sin cast). |
| 4. Entrada `tratamiento_id` number, 0 = todos | Memoria `project_fromai_json_rechaza_listas_vacias` (el problema es `json`, no `number`); `nodos/2-Paciente/Cerebro del agente/19-call-consultar-mis-turnos.md` (armado del `toolWorkflow`, conexión a los dos `AI Agent`). |
| 5. Cómo contesta | Preguntas a Dueño del 13/10 (AskUserQuestion): solo si preguntan, rango, aclaración solo en "desde". Las tres, la opción recomendada. |
| 6. Deriva lo no cargado | Prompt v37, pipeline 5 paso 3 y pipeline 6 paso 1 (v36); casos A2, A16-A18 de `pruebas/casos.md` (derivar avisa al dentista desde el 12/10). |
| 7. Publicar vacía | Mismo razonamiento que "queda apagado" de `Archivo/Recordatorios/planes/2026-10-16.md`; memoria `project_borrador_llama_subworkflow_publicado` (por eso el sub-workflow se publica antes de probar el Cerebro). |
| Permisos de prueba | `today's plan/pruebas-automaticas.md`, "Instalación" (grant, `claude_escribe`, triggers `auditar_claude` / `tope_claude`). |
| Pipeline 10 y no paso del 6 | Prompt v37: el 6 es "Info general sin herramienta"; el 9 (`Consultar mis turnos`) es el modelo de pipeline con una herramienta. |
