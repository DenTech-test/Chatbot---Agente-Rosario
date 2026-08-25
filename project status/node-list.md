# Registro de notas por nodo — PLANTILLA

## Qué es esto
**Este archivo es la plantilla, no el registro de ningún flujo puntual.** No se completa ni se usa como fuente de verdad directamente. Cada flujo activo tiene su propia instancia, copiada de este archivo, con el nombre `project status/node-list-<nombre-del-flujo>.md` (ej. `node-list-recepción de mensajes.md`). Esa instancia es la que indica qué nodos del flujo ya tienen su nota escrita (según la plantilla en `guías de escritura/1. nodes/readme-nodes-2.md`) y cuáles todavía faltan.

## Cómo usarla
- Al arrancar un flujo nuevo: copiar este archivo a `project status/node-list-<nombre-del-flujo>.md` y completar ahí, dejando este archivo vacío/genérico tal cual está.
- Dentro de la instancia de cada flujo: cada vez que se agregue/elimine un nodo en n8n, reflejarlo (agregar fila / marcar como eliminado); cada vez que se termine de escribir la nota de un nodo, cambiar su estado a ✅.
- Estados posibles: ✅ escrita · ⬜ pendiente · 🟡 en progreso.

| Nodo (ID en n8n) | Nombre visible | Workflow | Estado nota |
|---|---|---|---|
| | | | ⬜ pendiente |

## Historial de cambios
- 2026-07-13: Creación del archivo.
- 2026-07-15: Redefinido como plantilla reutilizable; el registro real de cada flujo pasa a vivir en `node-list-<nombre-del-flujo>.md`.