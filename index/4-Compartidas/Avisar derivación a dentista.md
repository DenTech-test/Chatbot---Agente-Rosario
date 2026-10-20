# Índice del flujo: Avisar derivación a dentista

## Visión global

Recibe la derivación asíncrona, deja una nota privada y avisa por WhatsApp al dentista del paciente o a todos si no tiene uno. En otra rama asigna la charla del paciente a su dentista solo mientras siga necesita-dentista. Las fallas de aviso y asignación se informan por Telegram.

- **ID**: `pU7IB0AHZpsh0brO` · **Grupo**: `4-Compartidas` · **Estado**: Productivo.
- **Versión consultada**: `updatedAt=2026-10-19T15:54:12.670Z`; `activeVersionId=9f06d430-5814-4086-9b3b-e072c28d0e38`; publicado = borrador, leído con n8n-nativo el 2026-10-20.
- **Nodos reales**: 13. `errorWorkflow`: Notificación de error (`GauPCQRT2vpzfG9C`).

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/01-when-executed-by-another-workflow.md>) → When Executed by Another Workflow.
- [02-nota-privada-en-la-conversacion.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/02-nota-privada-en-la-conversacion.md>) → Nota privada en la conversación.
- [03-buscar-dentistas-a-avisar.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/03-buscar-dentistas-a-avisar.md>) → Buscar dentistas a avisar.
- [04-armar-avisos.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/04-armar-avisos.md>) → Armar avisos.
- [05-tiene-conversacion.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/05-tiene-conversacion.md>) → ¿Tiene conversación?.
- [06-enviar-aviso-al-dentista.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/06-enviar-aviso-al-dentista.md>) → Enviar aviso al dentista.
- [07-guardar-aviso-en-el-historial.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/07-guardar-aviso-en-el-historial.md>) → Guardar aviso en el historial.
- [08-avisar-por-telegram.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/08-avisar-por-telegram.md>) → Avisar por telegram.
- [09-que-hacer-con-la-asignacion.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/09-que-hacer-con-la-asignacion.md>) → ¿Qué hacer con la asignación?.
- [10-leer-etiquetas-de-la-charla.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/10-leer-etiquetas-de-la-charla.md>) → Leer etiquetas de la charla.
- [11-tiene-la-etiqueta-de-derivacion.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/11-tiene-la-etiqueta-de-derivacion.md>) → ¿Tiene la etiqueta de derivación?.
- [12-asignar-la-charla-al-dentista.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/12-asignar-la-charla-al-dentista.md>) → Asignar la charla al dentista.
- [13-avisar-asignacion-pendiente.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/13-avisar-asignacion-pendiente.md>) → Avisar asignación pendiente.

## Conexiones y lógica

### When Executed by Another Workflow

- **`When Executed by Another Workflow` → `Nota privada en la conversación`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Registra el motivo de derivación como mensaje privado; continúa incluso si falla.

### Nota privada en la conversación

- **`Nota privada en la conversación` → `Buscar dentistas a avisar`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Selecciona el dentista del próximo turno confirmado o del último turno no erróneo; si no hay vínculo, selecciona todos. Incluye chatwoot_agent_id.

### Buscar dentistas a avisar

- **`Buscar dentistas a avisar` → `Armar avisos`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Arma un aviso por dentista y decide asignacion: asignar, falta_agente o no.

### Armar avisos

- **`Armar avisos` → `¿Tiene conversación?`** (`main`, output 0 → input 0).
  - **Razón y lógica**: tipo=whatsapp en true (0); false (1) avisa por Telegram.
- **`Armar avisos` → `¿Qué hacer con la asignación?`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Separa los ítems según asignacion con tres reglas string equals, sensibles a mayúsculas.

### ¿Tiene conversación?

- **`¿Tiene conversación?` → `Enviar aviso al dentista`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Envia el mensaje a la charla del dentista; no a la del paciente.
- **`¿Tiene conversación?` → `Avisar por telegram`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Informa ausencia de dentistas, de conversación o fallo del envío.

### Enviar aviso al dentista

- **`Enviar aviso al dentista` → `Guardar aviso en el historial`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Conserva el aviso enviado en mensajes_historial.
- **`Enviar aviso al dentista` → `Avisar por telegram`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Salida de error capturado. Informa ausencia de dentistas, de conversación o fallo del envío.

### ¿Qué hacer con la asignación?

- **`¿Qué hacer con la asignación?` → `Leer etiquetas de la charla`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Consulta las etiquetas actuales de la charla del paciente antes de asignarla.
- **`¿Qué hacer con la asignación?` → `Avisar asignación pendiente`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Avisa por Telegram que falta el usuario de Chatwoot, la etiqueta o falló la petición de lectura/asignación.

### Leer etiquetas de la charla

- **`Leer etiquetas de la charla` → `¿Tiene la etiqueta de derivación?`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Comprueba necesita-dentista en payload de las etiquetas.
- **`Leer etiquetas de la charla` → `Avisar asignación pendiente`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Salida de error capturado. Avisa por Telegram que falta el usuario de Chatwoot, la etiqueta o falló la petición de lectura/asignación.

### ¿Tiene la etiqueta de derivación?

- **`¿Tiene la etiqueta de derivación?` → `Asignar la charla al dentista`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Asigna la charla del paciente al usuario de Chatwoot del dentista elegido.
- **`¿Tiene la etiqueta de derivación?` → `Avisar asignación pendiente`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Avisa por Telegram que falta el usuario de Chatwoot, la etiqueta o falló la petición de lectura/asignación.

### Asignar la charla al dentista

- **`Asignar la charla al dentista` → `Avisar asignación pendiente`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Salida de error capturado. Avisa por Telegram que falta el usuario de Chatwoot, la etiqueta o falló la petición de lectura/asignación.

### Ramas terminales y casos sin datos

¿Qué hacer con la asignación? output 0=asignar, 1=falta_agente y 2=no (sin conexión; fallback none). ¿Tiene la etiqueta de derivación? output 0=true asigna, 1=false avisa. Buscar dentistas a avisar tiene alwaysOutputData=true: sin filas, Armar avisos emite sin_dentistas y asignacion=no. Asignar la charla al dentista output 0 termina. Guardar aviso en el historial y los dos avisos de Telegram terminan. conversation_id es la charla del dentista; paciente_conversation_id es la del paciente.

## Estado actual del flujo

- **Implementados**: todos los nodos y conexiones anteriores, publicados y activos.
- **En desarrollo**: N/A en este mantenimiento documental.
- **Pendientes**: N/A para estos cambios; no se ejecutaron pruebas en esta tarea.

## Historial de cambios

- 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; conexiones verificadas una por una contra n8n-nativo.

### Historial anterior

- 2026-10-12: tanda-renegociacion; conexiones contrastadas una por una contra la versión publicada. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram.
