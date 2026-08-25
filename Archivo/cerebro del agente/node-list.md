# Registro de notas por nodo — flujo: Cerebro del agente

## Qué es esto
Lista de estado que indica qué nodos del flujo **Cerebro del agente** (`flows/Cerebro/Cerebro del agente(4).json`) ya tienen su nota escrita (según la plantilla en `guías de escritura/1. nodes/readme-nodes-2.md`) y cuáles todavía faltan. Es la fuente única para saber qué falta documentar de este flujo, sin necesidad de consultar el workflow de n8n cada vez.

Este archivo es una instancia de la plantilla `project status/node-list.md` — ver esa plantilla para el formato base a copiar cuando se arranque un flujo nuevo.

## Cómo usarla
- Cada vez que se agregue/elimine un nodo en n8n, reflejarlo acá (agregar fila / marcar como eliminado).
- Cada vez que se termine de escribir la nota de un nodo, cambiar su estado a ✅.
- Estados posibles: ✅ escrita · ⬜ pendiente · 🟡 en progreso.

| Nodo (ID en n8n) | Nombre visible | Workflow | Estado nota |
|---|---|---|---|
| `f951c037-bd00-446d-94bf-c96a36607dfb` | Llamada de recepción | Cerebro del agente | ✅ |
| `41f8433d-4bdc-4f34-80c1-725f100bb618` | Buscar cliente por telefono | Cerebro del agente | ✅ |
| `d99b3979-0c38-4c32-bf49-70b5f445eb20` | Cliente existe | Cerebro del agente | ✅ |
| `cf450ab0-3eaa-4371-9de1-e47d995be33d` | Crear cliente nuevo | Cerebro del agente | ✅ |
| `76eea193-7e2f-4ede-b702-35819f110e18` | Traer historial de conversacion | Cerebro del agente | ✅ |
| `d5892ad8-ff24-4160-a007-6bfcdaeed9ed` | Guardar mensaje del usuario | Cerebro del agente | ✅ |
| `534623b1-531e-4c2a-8161-c7aebf5cee3a` | Preparar entrada | Cerebro del agente | ✅ |
| `57a00ee5-488c-43d6-9932-59e6e5856a21` | OpenAI Chat Model | Cerebro del agente | ✅ |
| `0eb4e322-603a-4275-beb5-0263365af523` | AI Agent | Cerebro del agente | ✅ |
| `ff4bcc5b-045f-4f72-a6fc-1b5d1181311f` | Sanitizar formato | Cerebro del agente | ✅ |
| `0d73f3ea-b0ae-4379-86ec-c00a8e200f6e` | Dividir respuestas | Cerebro del agente | ✅ |
| `43b04c99-5077-4c85-9b8e-62cb1fdc046b` | Limpiar mensajes | Cerebro del agente | ✅ |
| `e1ae4874-17bc-4c1d-9f26-e582136a6791` | Loop Over Items | Cerebro del agente | ✅ |
| `71db46bf-aec8-458b-bd3e-53deba382e61` | Esperar 2 segundos | Cerebro del agente | ✅ |
| `ae6d4be1-290e-45ca-9906-1e5b6188468a` | HTTP Request | Cerebro del agente | ✅ |
| (a confirmar) | Guardar respuesta del agente (nombre real en n8n: `Execute a SQL query`) | Cerebro del agente | ✅ |
| `d99228bd-ae31-4ee5-81ba-7e107d327d35` | Call 'Agendar turno' | Cerebro del agente | ⬜ |
| `b47a735d-792d-4e37-845a-6cd8a3692034` | Call 'Consultar mis turnos' | Cerebro del agente | ⬜ |
| `eaac70f3-da5a-4aee-9b81-15833093701e` | Call 'Cancelar turno' | Cerebro del agente | ⬜ |
| `8615aef0-421c-4693-baae-0269857e23a5` | Call 'Consultar disponibilidad' | Cerebro del agente | ⬜ |
| `5ddf2d6d-5b52-486f-ad9f-4c5214391c7c` | Postgres Chat Memory | Cerebro del agente | ⬜ |

Nota: el workflow también tiene un `Sticky Note` (id `61ac5aef-9d67-4d4b-a3eb-fed033065911`) — es una anotación visual del canvas, no un nodo funcional, y no se documenta con nota propia (misma convención usada en `node-list-recepción de mensajes.md`).

## Historial de cambios
- 2026-07-24: Creación del archivo a partir de la plantilla `node-list.md`, con las 15 notas de nodo del único flujo activo de Cerebro (`Cerebro del agente(4).json`) ya escritas en `nodos/nodos-cerebro-del-agente/`.
- 2026-07-25: Agregada la fila `Guardar respuesta del agente` (nodo nuevo, guarda la respuesta del bot en `mensajes_historial` con `rol = 'assistant'` — antes solo se guardaban los mensajes del usuario). ID pendiente de confirmar contra n8n. De paso se reordenaron `Preparar entrada` y `Guardar mensaje del usuario` (fix de duplicados) y se corrigió un bug de `rol` undefined para clientes nuevos — ver `nodos/nodos-cerebro-del-agente/06-guardar-mensaje-del-usuario.md` y `07-preparar-entrada.md`.
- 2026-07-27: Agregadas las filas de las 4 tools (`Call '...'`, conectadas al agente el 2026-07-26 pero nunca sumadas a esta lista) y del nodo nuevo `Postgres Chat Memory` (agregado hoy). Notas de nodo pendientes de escribir para las 5 (⬜) — hoy solo se documentó el detalle de estos cambios en `09-ai-agent.md` (notas/gotchas + historial) y en `today's plan/latest.md`, no como nota de nodo individual todavía.
