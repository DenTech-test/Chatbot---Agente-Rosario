# Índice del flujo: Devolver charla al bot

## Visión global

Chatwoot dispara este webhook al cambiar el estado de una charla. Solo con conversation_status_changed y resolved borra el silencio de Redis, quita la asignación si la había y elimina necesita-dentista conservando las otras etiquetas. No llama al Cerebro: deja preparada la charla para que Recepción atienda el siguiente mensaje.

- **ID**: `bT36b1QCEpSZhNfr` · **Grupo**: `1-Entrada` · **Estado**: Productivo.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado = borrador, leído con n8n-nativo el 2026-10-20.
- **Nodos reales**: 10. `errorWorkflow`: Notificación de error (`GauPCQRT2vpzfG9C`).

## Nodos principales

- [01-al-resolver-en-chatwoot.md](<../../nodos/1-Entrada/Devolver charla al bot/01-al-resolver-en-chatwoot.md>) → Al resolver en Chatwoot.
- [02-se-resolvio.md](<../../nodos/1-Entrada/Devolver charla al bot/02-se-resolvio.md>) → ¿Se resolvió?.
- [03-datos-de-la-charla.md](<../../nodos/1-Entrada/Devolver charla al bot/03-datos-de-la-charla.md>) → Datos de la charla.
- [04-borrar-silencio-del-bot.md](<../../nodos/1-Entrada/Devolver charla al bot/04-borrar-silencio-del-bot.md>) → Borrar silencio del bot.
- [05-tiene-asignado.md](<../../nodos/1-Entrada/Devolver charla al bot/05-tiene-asignado.md>) → ¿Tiene asignado?.
- [06-sacar-asignacion.md](<../../nodos/1-Entrada/Devolver charla al bot/06-sacar-asignacion.md>) → Sacar asignación.
- [07-leer-etiquetas-actuales.md](<../../nodos/1-Entrada/Devolver charla al bot/07-leer-etiquetas-actuales.md>) → Leer etiquetas actuales.
- [08-tiene-la-etiqueta.md](<../../nodos/1-Entrada/Devolver charla al bot/08-tiene-la-etiqueta.md>) → ¿Tiene la etiqueta?.
- [09-sacar-etiqueta-necesita-dentista.md](<../../nodos/1-Entrada/Devolver charla al bot/09-sacar-etiqueta-necesita-dentista.md>) → Sacar etiqueta necesita-dentista.
- [10-avisar-falla-al-devolver.md](<../../nodos/1-Entrada/Devolver charla al bot/10-avisar-falla-al-devolver.md>) → Avisar falla al devolver.

## Conexiones y lógica

### Al resolver en Chatwoot

- **`Al resolver en Chatwoot` → `¿Se resolvió?`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Filtra event=conversation_status_changed y status=resolved, combinador and.

### ¿Se resolvió?

- **`¿Se resolvió?` → `Datos de la charla`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Extrae cuenta, conversación, presencia de asignado y etiquetas del evento.

### Datos de la charla

- **`Datos de la charla` → `Borrar silencio del bot`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Elimina la clave Redis de silencio humano de la charla.

### Borrar silencio del bot

- **`Borrar silencio del bot` → `¿Tiene asignado?`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Decide con tiene_asignado del evento si debe quitar la asignación.
- **`Borrar silencio del bot` → `Avisar falla al devolver`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Salida de error capturado. Avisa por Telegram qué nodo falló al devolver la charla al bot.
- **`Borrar silencio del bot` → `¿Tiene asignado?`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Salida de error capturado. Decide con tiene_asignado del evento si debe quitar la asignación.

### ¿Tiene asignado?

- **`¿Tiene asignado?` → `Sacar asignación`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Envía assignee_id:null a Chatwoot para desasignar la charla.
- **`¿Tiene asignado?` → `Leer etiquetas actuales`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Lee las etiquetas vigentes de Chatwoot después de quitar o descartar la asignación.

### Sacar asignación

- **`Sacar asignación` → `Leer etiquetas actuales`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Lee las etiquetas vigentes de Chatwoot después de quitar o descartar la asignación.
- **`Sacar asignación` → `Avisar falla al devolver`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Salida de error capturado. Avisa por Telegram qué nodo falló al devolver la charla al bot.

### Leer etiquetas actuales

- **`Leer etiquetas actuales` → `¿Tiene la etiqueta?`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Busca necesita-dentista en las etiquetas actuales.
- **`Leer etiquetas actuales` → `Avisar falla al devolver`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Salida de error capturado. Avisa por Telegram qué nodo falló al devolver la charla al bot.

### ¿Tiene la etiqueta?

- **`¿Tiene la etiqueta?` → `Sacar etiqueta necesita-dentista`** (`main`, output 0 → input 0).
  - **Razón y lógica**: Reescribe las etiquetas actuales quitando solo necesita-dentista.

### Sacar etiqueta necesita-dentista

- **`Sacar etiqueta necesita-dentista` → `Avisar falla al devolver`** (`main`, output 1 → input 0).
  - **Razón y lógica**: Salida de error capturado. Avisa por Telegram qué nodo falló al devolver la charla al bot.

### Ramas terminales y casos sin datos

¿Se resolvió? output 1=false y ¿Tiene la etiqueta? output 1=false terminan sin conexión. ¿Tiene asignado? true (0) quita asignación y false (1) consulta etiquetas directamente. Borrar silencio del bot output 1 tiene DOS conexiones: avisa y sigue al If. Sacar asignación output 1 solo avisa, no quita la etiqueta si la charla sigue asignada. Sacar etiqueta necesita-dentista output 0 y Avisar falla al devolver terminan. La lectura actual de etiquetas evita reponer etiquetas viejas del evento; solo se filtra necesita-dentista.

## Estado actual del flujo

- **Implementados**: todos los nodos y conexiones anteriores, publicados y activos.
- **En desarrollo**: N/A en este mantenimiento documental.
- **Pendientes**: N/A para estos cambios; no se ejecutaron pruebas en esta tarea.

## Historial de cambios

- 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; conexiones verificadas una por una contra n8n-nativo.
