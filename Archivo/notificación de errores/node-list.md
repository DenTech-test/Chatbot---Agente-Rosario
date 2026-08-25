# Registro de notas por nodo — flujo: Notificación de errores

## Qué es esto
Lista de estado que indica qué nodos del flujo **Notificación de errores** (n8n, workflow "Notificación de error", id `GauPCQRT2vpzfG9C`) ya tienen su nota escrita (según la plantilla en `guías de escritura/1. nodes/readme-nodes-2.md`) y cuáles todavía faltan.

Este archivo es una instancia de la plantilla `project status/node-list.md` — ver esa plantilla para el formato base a copiar cuando se arranque un flujo nuevo.

## Cómo usarla
- Cada vez que se agregue/elimine un nodo en n8n, reflejarlo acá (agregar fila / marcar como eliminado).
- Cada vez que se termine de escribir la nota de un nodo, cambiar su estado a ✅.
- Estados posibles: ✅ escrita · ⬜ pendiente · 🟡 en progreso.

| Nodo (ID en n8n) | Nombre visible | Workflow | Estado nota |
|---|---|---|---|
| `2e349978-55bc-4cfa-af76-c8a1c867398b` | Error Trigger | Notificación de errores | ✅ |
| `ed79c845-f4db-467e-b501-98a2d2d8d671` | Send a text message | Notificación de errores | ✅ |

## Historial de cambios
- 2026-07-25: Creación del archivo a partir de la plantilla `node-list.md`, con las 2 notas de nodo del flujo "Notificación de errores" ya escritas en `nodos/nodos-notificación-de-errores/`.
