# Registro de notas por nodo — Asesor dentista

Instancia de la plantilla `project status/node-list.md`. Cubre los nodos
nuevos/modificados de la iniciativa "Asesor Dentista" (Fase 1 del plan
maestro): agente principal "Asesor dentista", "Bloquear horario", "Cancelar
turno (dentista)", "Reagendar turno (dentista)", "Derivar a dentista", más
los nodos nuevos dentro de "Cerebro del agente" y la extensión de "Consultar
disponibilidad".

| Nodo (ID en n8n) | Nombre visible | Workflow | Estado nota |
|---|---|---|---|
| `183c7c94-2706-4e74-858b-b1bd7ff40ba8` | When Executed by Another Workflow | Asesor dentista | ✅ |
| `1988d5d2-c519-4101-9a3a-7e6984a89478` | OpenAI Chat Model | Asesor dentista | ✅ |
| `85eba9ec-71ea-431b-b6af-7ea3cc828fde` | Postgres Chat Memory | Asesor dentista | ✅ |
| `dd0b62c2-a241-4f9c-a436-923b89d42e1c` | AI Agent | Asesor dentista | ✅ |
| `7ab992b9-6440-4e55-a184-0036ea41308e` | Call 'Consultar agenda propia' | Asesor dentista | ✅ |
| `dfadfd46-36bb-44ba-aaa1-8b405f3ffe3b` | Call 'Bloquear horario' | Asesor dentista | ✅ |
| `0fffd506-4434-4427-a696-4f427e805b9a` | Call 'Cancelar turno (dentista)' | Asesor dentista | ✅ |
| `c578ba1b-6e1f-4b14-b45b-b7a324e8bbf3` | Call 'Reagendar turno (dentista)' | Asesor dentista | ✅ |
| `c43594dc-d83d-4b86-a0b3-c95f1c528e8e` | Call 'Consultar disponibilidad' | Asesor dentista | ✅ |
| `71a5ddd3-b7d0-433b-a03c-48e4d27f99dd` | When Executed by Another Workflow | Bloquear horario | ✅ |
| `ecee59cc-23f9-40c9-89bf-07ee471da4f7` | Insertar bloqueo | Bloquear horario | ✅ |
| `18b9fb1b-7117-4293-bb9e-e0414e452f92` | Buscar calendario del dentista | Bloquear horario | ✅ |
| `9261eb0c-de73-4d7f-a876-640cd828b917` | Crear evento bloque en google calendar | Bloquear horario | ✅ |
| `558e9e72-ab8a-4a6f-9cd9-9c3b9a6e7fd9` | Guardar google_event_id en bloqueo | Bloquear horario | ✅ |
| `b2544299-901a-4b21-97df-b317cd6f524a` | When Executed by Another Workflow | Cancelar turno (dentista) | ✅ |
| `31fd18cd-596e-4c94-be00-ec352add4500` | Traer turno | Cancelar turno (dentista) | ✅ |
| `50930151-0ebf-4299-b6ac-4dcb6dd60137` | If | Cancelar turno (dentista) | ✅ |
| `f9fdcb58-1d40-4f1b-9ad2-421b79d84557` | Update rows in a table | Cancelar turno (dentista) | ✅ |
| `5713055f-99dc-4d78-aac5-b95cf5883fa1` | Edit Fields | Cancelar turno (dentista) | ✅ |
| `d0fab4af-770d-453a-ab92-a0a0d99cbc1a` | Borrar turno en Google Calendar | Cancelar turno (dentista) | ✅ |
| `5d5c48e4-87d8-4a81-9e9e-e11c852bd64c` | Reagendar turno (trigger) | Reagendar turno (dentista) | ✅ |
| `839cd87f-2182-4ae3-9083-f4bcd76fcbaf` | Traer turno | Reagendar turno (dentista) | ✅ |
| `6fe0380a-5a81-4532-bf17-dbc49b45615d` | If: ¿turno existe? | Reagendar turno (dentista) | ✅ |
| `41c57ba4-609e-403b-9f3d-4d4e8425b02f` | Edit Fields | Reagendar turno (dentista) | ✅ |
| `481c359c-657c-4162-849b-3e249fc8c351` | Revalidar slot libre | Reagendar turno (dentista) | ✅ |
| `d04c3c84-f507-4456-8532-18dc14fe6265` | If: ¿Slot libre? | Reagendar turno (dentista) | ✅ |
| `73d2ea8f-8bff-440b-b4f4-cbd412af48ad` | horario no disponible | Reagendar turno (dentista) | ✅ |
| `54fad379-e967-4ec0-a377-33260bf25302` | Duración del tratamiento | Reagendar turno (dentista) | ✅ |
| `7bcfee2b-aef3-4a9f-8c3b-38ac286a79fb` | Calcular nueva_hora_fin | Reagendar turno (dentista) | ✅ |
| `83e4e970-a92b-4e95-a661-85251f322fdc` | Actualizar turno | Reagendar turno (dentista) | ✅ |
| `774b6997-6b98-4700-ac70-c66b5d7553f2` | Actualizar evento | Reagendar turno (dentista) | ✅ |
| `7b4ee6f5-c1e0-4076-98b1-3cf8622c1aef` | When Executed by Another Workflow | Derivar a dentista | ✅ |
| `799c4fe6-5667-4192-ab2d-046c1221a6a8` | Traer etiquetas actuales | Derivar a dentista | ✅ |
| `bedb909f-0178-4138-a26d-569b7db9d115` | Agregar etiqueta nueva | Derivar a dentista | ✅ |
| `77f2fbb9-0968-4300-a1a6-96a4fee3953f` | Guardar etiquetas | Derivar a dentista | ✅ |
| `94c4fe59-357d-40c9-8f52-b3e87438a713` | If: ¿es dentista? | Cerebro del agente | ✅ |
| `6fe41e2b-d33d-4ab6-97f4-e0fcf74a1556` | Call 'Asesor dentista' | Cerebro del agente | ✅ |
| `fa627d2d-4ea9-47d3-b8c6-f19f67ee0be8` | Edit Fields | Cerebro del agente | ✅ |
| `efb36803-4e46-4437-8a50-b0b95e78613f` | Call 'Derivar a dentista' | Cerebro del agente | ✅ |
| `4327d7b0-5b0b-4687-989e-0c82beb69f05` | Turnos ocupados del día | Consultar disponibilidad | ✅ |
| `a2e6dcf6-e6c3-4a4c-98dd-f29ef16c98b8` | Calcular slots libres | Consultar disponibilidad | ✅ |

## Historial de cambios
- 2026-08-11: archivo creado, copiado de la plantilla `project status/node-list.md`, completado con los 41 nodos documentados en `nodos/nodos-Asesor dentista/`.
