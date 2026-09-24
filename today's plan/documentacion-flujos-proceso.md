# Proceso: operación documentar todos los flujos (2026-09-24)

> Archivo hermano de `documentacion-flujos.md`. No se lee por defecto; solo
> sirve cuando alguien pregunta de dónde sale una decisión o un dato.

## De dónde sale cada cosa

- **Lista de workflows, IDs, cantidad de nodos y `updatedAt`**: sale de
  `n8n_list_workflows` (MCP, solo lectura) del 2026-09-24. Instancia única
  (PROD).
- **Qué está documentado y qué no, y las notas viejas**: sale de
  `project status/inventario-flujos-2026-09-06.md`, cruzado con la lista nueva.
  Desde el 06/09 aparecieron: Agendar turno (dentista), Cancelar turno
  (renegociación), Vencer renegociaciones, Consultar turnos afectados por
  bloqueo y todo Stock. Además crecieron Asesor (12→18), Cancelar (dentista)
  (9→14), Reagendar (dentista) (17→22), Bloquear horario (9→11), Detectar
  (7→8) y Renegociación (15→16).
- **Tabla de migración del L0**: sale de hacer grep del campo
  "Workflow / archivo" en las 77 notas de `nodos/nodos-*/`. La 27 de
  Renegociación está marcada "eliminado" en su propio nombre.
- **Estructura (grupos, escalonado, node-list único)**: viene de
  `registro-y-archivo.md` (Parte 1), con las dos decisiones de Dueño del
  24/09 (AskUserQuestion): agrupar por función y dejar Stock para el final.
  `4-Compartidas` es un agregado de Opus.
- **Fuentes de contexto de cada lote**:
  - `plan-omega.md`, `## Fase 4`;
  - las carpetas de `Archivo/<flujo>/` que tienen notas o planes de esos
    workflows;
  - las secciones `## Próximos pasos` de los planes de bloqueo y de aviso, que
    piden la documentación.
- **Gotchas de la sección 5**: salen de las memorias del proyecto (LPUSH del
  buffer, alwaysOutputData con fecha vacía, sub-workflow sin respuesta, error no
  capturado que tira la respuesta, `$fromAI` json con listas vacías, historial
  de turnos, zona horaria).
- **Recomendación de un lote por sesión**: la documentación de un workflow
  grande, más su lectura por MCP, ocupa decenas de miles de tokens. Si se
  encadenan lotes, se compacta el contexto y se pierden los valores literales.
  El commit por lote es para poder revertir.
- **Textos del punto 8 (AGENTS.md)**: los anclajes se verificaron con grep en
  AGENTS.md el 24/09: las líneas del paso 6, la del paso 5 de debugging, las
  secciones `## Flujos activos en paralelo`, `## Registro de nodos por flujo` y
  `## Archivar un flujo`. AGENTS.md no tiene "Historial de cambios", así que el
  8.6 va al final del archivo.
