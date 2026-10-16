# Índice del flujo: Consultar listas de compra

## Visión global

Entrega a Stock las listas pendientes y compras recientes del consultorio del dentista. Sin esta consulta el agente no tendría IDs confiables para registrar la compra ni detectar confirmaciones duplicadas.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:55:25.658Z`. Productivo; versión publicada `e2ef614e-592c-4733-bdc3-dc9271e1ced1`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

## Nodos principales

[workflow.md](<../../nodos/7-Stock/Consultar%20listas%20de%20compra/workflow.md>) contiene los tres nodos, IDs, SQL y código completos.

## Conexiones y lógica

- **`When Executed by Another Workflow` → `Consultar listas`** (main, output 0, entrada 0).
  - **Razón**: resolver las listas del consultorio de dentista_id.
  - **Lógica**: SELECT agregado; sin pendientes sigue con arrays vacíos.
- **`Consultar listas` → `Armar respuesta`** (main, output 0, entrada 0).
  - **Razón**: devolver cantidad y señal de error consistente a Stock.
  - **Lógica**: resultado ausente o dentista ausente da error true; cero pendientes no es error.

## Llamador

Stock (`p3z8kXAtFMURi26C`) → `Call 'Consultar listas de compra'` (toolWorkflow). No llama a otros workflows.

## Estado actual del flujo

- **Implementados**: 3 nodos, 2 conexiones; publicado.
- **En desarrollo**: N/A.
- **Pendientes**: N/A.

## Historial de cambios

- 2026-10-15: índice nuevo contra n8n.
