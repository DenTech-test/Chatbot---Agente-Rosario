# Registro de notas por nodo — Renegociación de turno

Instancia de la plantilla `project status/node-list.md`. Cubre los nodos
nuevos de la Fase 3 del plan maestro "Asesor Dentista" (renegociación en
cascada): la extensión de "Bloquear horario", los workflows nuevos "Detectar
turnos afectados" y "Renegociación de turno", el enrutamiento nuevo en
"Cerebro del agente", y la auto-resolución en "Reagendar turno".

| Nodo (ID en n8n) | Nombre visible | Workflow | Estado nota |
|---|---|---|---|
| `08b33556-b68d-4a36-be61-253dc49c531f` | Call 'Detectar turnos afectados' | Bloquear horario | ✅ |
| `d8089e03-abe4-4014-9272-8d324fd0bf30` | When Executed by Another Workflow | Detectar turnos afectados | ✅ |
| `320335fc-b93b-4cb2-b95d-b129724ea91c` | Turnos afectados | Detectar turnos afectados | ✅ |
| `afe82c92-13da-403e-84d3-f1352373f439` | Loop Over Items | Detectar turnos afectados | ✅ |
| `4b437719-a89f-40af-99d9-acb4de823171` | Insertar renegociaciones | Detectar turnos afectados | ✅ |
| `f1dff52a-db80-484e-b3da-506a3a767a05` | Buscar contacto en Chatwoot | Detectar turnos afectados | ✅ |
| `c43ab9b7-940e-4be6-88ae-1c5a8b859c0e` | Buscar conversación vigente | Detectar turnos afectados | ✅ |
| `c930cee5-e127-4776-a26f-a8e86dee80c9` | Call 'Renegociación de turno' | Detectar turnos afectados | ✅ |
| `5967b22a-b09e-4be8-b093-670327304a10` | When Executed by Another Workflow | Renegociación de turno | ✅ |
| `8c22a3d6-41a1-442f-b174-a43d469defde` | Contexto temporal | Renegociación de turno | ✅ |
| `2ea4add2-e64d-45e7-86ba-f72520c5d02a` | Postgres Chat Memory | Renegociación de turno | ✅ |
| `c03f94e6-69cb-4f9a-867b-e2a92bda9f3e` | OpenAI Chat Model | Renegociación de turno | ✅ |
| `f3b0b931-ef52-4299-822c-db75cf6f72f8` | AI Agent | Renegociación de turno | ✅ |
| `c0778c9f-86b5-406b-8a6c-d9b2eb14e730` | Call 'Consultar disponibilidad' | Renegociación de turno | ✅ |
| `5f8ca314-7ba2-4ddc-8b7d-40949c628dcb` | Call 'Reagendar turno' | Renegociación de turno | ✅ |
| `9857062d-fa31-4cfe-8964-989f0b5d3b37` | Sanitizar formato | Renegociación de turno | ✅ |
| `1c99eae3-847f-4994-9a7e-ea2c8d9acaa8` | Dividir respuestas | Renegociación de turno | ✅ |
| `4d1ea38f-b852-41ae-b50b-efad1c82357e` | Limpiar mensajes | Renegociación de turno | ✅ |
| `43abc2ae-149c-4d4c-9a98-8c1493abf397` | Loop Over Items | Renegociación de turno | ✅ |
| `9c056ca1-e37c-4f6e-9315-c497c27a0644` | Esperar 2 segundos | Renegociación de turno | ✅ |
| `35fbbd45-cb87-4da9-92e0-f869866592b3` | HTTP Request | Renegociación de turno | ✅ |
| `b581f031-cf0d-41bd-a6a3-9e3f7201b252` | Insertar mensaje assistant | Renegociación de turno | ✅ |
| `f7927d5c-5e4e-4b97-a64b-2206d5dd55dd` | Buscar renegociación activa | Cerebro del agente | ✅ |
| `1e6b6ec0-31e2-4f7e-a89a-edb0594f748b` | If: ¿tiene renegociación activa? | Cerebro del agente | ✅ |
| `7959b37a-9ea6-4b77-a12a-122694b83451` | Call 'Renegociación de turno' | Cerebro del agente | ✅ |
| `5a3ce20a-8300-4f6b-b496-edb0cbd8ca12` | Cerrar renegociación si corresponde | Reagendar turno | ✅ |
| _(borrado)_ | Marcar renegociación como notificada | Cerebro del agente | ✅ (nota 27 — nodo eliminado 2026-09-10) |

## Historial de cambios
- 2026-08-11: archivo creado, copiado de la plantilla `project status/node-list.md`, completado con los 26 nodos documentados en `nodos/nodos-Renegociación de turno/`.
- 2026-09-10 (`ruteo-renegociacion-multiturno.md`): notas 24 (`If: ¿tiene renegociación activa?`) y 25 (`Call 'Renegociación de turno'` del Cerebro) actualizadas por el cambio de ruteo multi-turno; nota 27 nueva registrando `Marcar renegociación como notificada`, que existió 2026-09-08 → 2026-09-10 y se borró.
