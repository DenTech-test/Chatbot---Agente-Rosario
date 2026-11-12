# Proceso — precios-rango-y-sin-precios

Bitácora de la investigación de la etapa 1 (12/11, Opus, sesión opus2). No se lee por defecto.

- **Pedido:** encargo de la sesión c4 (Dueño): precio "desde…hasta". Dueño sumó en esta sesión la opción de no dar precios por chat (la clínica actual lo hace así para evitar reclamos), que se pregunta en el cuestionario.
- **Base, leída por MCP Supabase (lectura):** `precios_tratamientos` (id, tratamiento_id, dentista_id, precio integer not null, tipo text default 'fijo', updated_at). Constraints: `tipo in ('fijo','desde')`, `precio > 0`, `UNIQUE NULLS NOT DISTINCT (tratamiento_id, dentista_id)`. 0 filas el 12/11. Hay tablas de una fila para otras opciones de la clínica: `obra_social_ajustes`, `asignacion_ajustes`, `recordatorios_ajustes`, `recuperacion_ajustes` (id = 1, RLS prendido, sin grants a anon/authenticated) → decisión 3.
- **n8n (lista de n8n-mcp):** `Consultar precios` updatedAt 2026-10-18T17:22:32.732Z, igual al documentado en `nodos/2-Paciente/Consultar precios/workflow.md` (3 nodos). Cerebro 2026-11-10T11:24:34.753Z.
- **Prompt:** `prompt de agentes/cerebro/prompt-cerebro.md`, pipeline 10 (l. 1391-1440). Ya usa bloques condicionales por clínica (`<!-- si obra_social=… -->`) que resuelve `scripts/armar-prompt.py` con `MODOS` y `CLAVES_FICHA` → decisión 4 (perfil `precios`): el "flujo aparte" que preguntaba Dueño ya existe como patrón, en el armado del prompt.
- **Regla de memoria "reglas de sí o no al código" (31/10):** la llave también la aplica la herramienta → decisión 4.
- **Pregunta a Dueño (AskUserQuestion, 12/11):** llave general sola vs llave general + "a evaluar" por tratamiento → eligió la segunda (recomendada) → decisión 2.
- **Choque que se avisó a c4:** el prompt ya usa `desde_texto`/`hasta_texto` para el rango entre dentistas. Resuelto con la decisión 6 (el rango entre dentistas toma el "hasta" de cada rango propio), sin renombrar campos.
- **Casos existentes:** `pruebas/casos.md` P0-P14 (semilla en la l. ~148) → no romper.
