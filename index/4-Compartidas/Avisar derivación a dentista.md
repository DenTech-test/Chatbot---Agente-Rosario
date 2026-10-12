# Índice del flujo: Avisar derivación a dentista

## Visión global

Recibe el pedido asíncrono de Derivar a dentista, deja una nota privada y selecciona al dentista del paciente. Envía WhatsApp y guarda historial; falta de dentistas, conversación o falla de envío pasa a Telegram. Usa Notificación de error para fallos no capturados.

ID `pU7IB0AHZpsh0brO` · `updatedAt` `2026-10-11T22:29:04.325Z` · versión publicada = borrador, verificado con n8n-nativo.

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/01-when-executed-by-another-workflow.md>) → When Executed by Another Workflow.
- [02-nota-privada-en-la-conversacion.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/02-nota-privada-en-la-conversacion.md>) → Nota privada en la conversación.
- [03-buscar-dentistas-a-avisar.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/03-buscar-dentistas-a-avisar.md>) → Buscar dentistas a avisar.
- [04-armar-avisos.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/04-armar-avisos.md>) → Armar avisos.
- [05-tiene-conversacion.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/05-tiene-conversacion.md>) → ¿Tiene conversación?.
- [06-enviar-aviso-al-dentista.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/06-enviar-aviso-al-dentista.md>) → Enviar aviso al dentista.
- [07-guardar-aviso-en-el-historial.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/07-guardar-aviso-en-el-historial.md>) → Guardar aviso en el historial.
- [08-avisar-por-telegram.md](<../../nodos/4-Compartidas/Avisar derivación a dentista/08-avisar-por-telegram.md>) → Avisar por telegram.

## Conexiones y lógica

### When Executed by Another Workflow

- **`When Executed by Another Workflow` → `Nota privada en la conversación`** (`main`, output 0 → input 0).
  - **Razón**: Deja el motivo en la conversación del paciente con private: true. La nota solo la ve la clínica; si falla continúa al aviso.
  - **Lógica**: Recibe el pedido asíncrono de Derivar a dentista: account_id, conversation_id, cliente_id y motivo.

### Nota privada en la conversación

- **`Nota privada en la conversación` → `Buscar dentistas a avisar`** (`main`, output 0 → input 0).
  - **Razón**: Selecciona al dentista del próximo turno confirmado comparando fecha y hora en Argentina; en su defecto, el último turno no error; sin turnos, todos los dentistas. Toma su conversación más reciente del historial.
  - **Lógica**: Deja el motivo en la conversación del paciente con private: true. La nota solo la ve la clínica; si falla continúa al aviso.

### Buscar dentistas a avisar

- **`Buscar dentistas a avisar` → `Armar avisos`** (`main`, output 0 → input 0).
  - **Razón**: Arma un ítem por dentista con nombre y teléfono del paciente, motivo y mensaje. Clasifica whatsapp o sin_conversacion; sin dentistas devuelve un ítem sin_dentistas.
  - **Lógica**: Selecciona al dentista del próximo turno confirmado comparando fecha y hora en Argentina; en su defecto, el último turno no error; sin turnos, todos los dentistas. Toma su conversación más reciente del historial.

### Armar avisos

- **`Armar avisos` → `¿Tiene conversación?`** (`main`, output 0 → input 0).
  - **Razón**: Envía por WhatsApp solo si tipo == whatsapp. sin_conversacion y sin_dentistas van a Telegram.
  - **Lógica**: Arma un ítem por dentista con nombre y teléfono del paciente, motivo y mensaje. Clasifica whatsapp o sin_conversacion; sin dentistas devuelve un ítem sin_dentistas.

### ¿Tiene conversación?

- **`¿Tiene conversación?` → `Enviar aviso al dentista`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `¿Tiene conversación?`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{ $json.tipo }}` / `string.equals` / `whatsapp`.
- **`¿Tiene conversación?` → `Avisar por telegram`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `¿Tiene conversación?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ $json.tipo }}` / `string.equals` / `whatsapp`.

### Enviar aviso al dentista

- **`Enviar aviso al dentista` → `Guardar aviso en el historial`** (`main`, output 0 → input 0).
  - **Razón**: Guarda el mensaje enviado con rol assistant en la conversación y teléfono del dentista. Usa los datos de Armar avisos, no la respuesta HTTP.
  - **Lógica**: Envía el mensaje a la conversación del dentista por Chatwoot. En éxito guarda el historial; en error informa por Telegram.
- **`Enviar aviso al dentista` → `Avisar por telegram`** (`main`, output 1 → input 0).
  - **Razón**: Captura el error en el destino indicado para continuar sin perder la contención.
  - **Lógica**: Envía el mensaje a la conversación del dentista por Chatwoot. En éxito guarda el historial; en error informa por Telegram.

## Estado actual del flujo

- **Implementados**: 8 nodos publicados.
- **En desarrollo**: N/A para esta tanda.
- **Pendientes / límites**: N/A para esta tanda; este mantenimiento documenta la configuración publicada y no ejecuta pruebas.
- **Manejo de errores del workflow**: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (`Notificación de error`).

## Historial de cambios

- 2026-10-12: tanda-renegociacion; conexiones contrastadas una por una contra la versión publicada. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram.
