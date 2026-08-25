# Nodo 06: Guardar mensaje del usuario

- **ID en n8n**: `d5892ad8-ff24-4160-a007-6bfcdaeed9ed`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Guardar mensaje del usuario
- **Grupo funcional**: Persistencia — historial de conversación
- **Estado**: Productivo

- **Descripción**:
  Guarda en `mensajes_historial` el mensaje que acaba de mandar el usuario, con `rol = 'user'`.

- **Rol en el sistema**:
  Es el punto donde el mensaje actual queda persistido para que futuras consultas de `Traer historial de conversacion` lo incluyan. Ocurre después de leer el historial (no antes), así que el historial que ve el `AI Agent` en `Preparar entrada` es el de mensajes *previos* — este mensaje no se lee de vuelta en la misma ejecución, ya llega como `chatInput`.

- **Credenciales**:
  - `Postgres account` (Postgres, id `4ITzgBXmID6eug6l`).

- **Entradas**:
  - El único item que arma `Preparar entrada` (`{ chatInput, rol, historial, nombre, telefono, conversationId, accountId, esPrimerMensaje, contextoTemporal }`).
  - Viene de: `Preparar entrada`.

- **Parámetros técnicos**:
  - Operación: `executeQuery`.
  - Query: `INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido) VALUES ($1, $2, 'user', $3)`.
  - Query replacement (fix 2026-07-27, ver Notas/gotchas): `{{ [ $('Llamada de recepción').item.json.conversation_id, $('Llamada de recepción').item.json.telefono, $('Llamada de recepción').item.json.content ] }}` — un **array real** con los 3 valores, ya no un string armado a mano con comas literales entre expresiones.
  - **Always Output Data**: activado. Necesario porque el INSERT no tiene `RETURNING` — sin esta opción, el nodo no emitiría ningún item y `AI Agent` se quedaría sin los campos (`chatInput`, `historial`, etc.) que le pasó `Preparar entrada`. Con la opción activa, esos campos de entrada pasan de largo hacia `AI Agent`.

- **Expresiones clave**:
  - Todas leen de `$('Llamada de recepción').item.json...` (el trigger), no del item de entrada — evita depender de qué campos trae `Preparar entrada` en su salida.

- **Comportamiento**:
  Inserta una fila con `rol` fijo `'user'` y el `content` del mensaje actual.

- **Salidas**:
  - El mismo item que recibió de `Preparar entrada` (gracias a Always Output Data), no el resultado del INSERT.
  - Va a: `AI Agent`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Preparar entrada`.
  - Nodo(s) siguiente(s): `AI Agent`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug corregido (2026-07-25):** este nodo estaba antes ubicado entre `Traer historial de conversacion` (que puede emitir hasta 10 items, uno por fila) y `Preparar entrada`. Como un nodo Postgres corre una vez por cada item de entrada, el INSERT se ejecutaba hasta 10 veces con los mismos parámetros — el mensaje del usuario quedaba duplicado en `mensajes_historial` una vez por cada fila de historial que hubiera en ese momento. Se corrigió moviendo este nodo a después de `Preparar entrada` (que consolida todo a 1 solo item antes de que llegue acá), en vez de usar "Execute Once" (esa opción habría limitado a 1 los items que siguen hacia `AI Agent`, perdiendo el resto del historial). Se corrieron manualmente las filas duplicadas ya guardadas en Supabase antes de este fix.
  - **Bug corregido (2026-07-27):** el `Query Replacement` de Postgres es "comma-separated list of values" (documentación oficial de n8n) — armarlo como un string a mano (`{{ }},{{ }},{{ }}`) hace que n8n corte cada parámetro en la primera coma que encuentre *dentro* del valor. Como `content` es texto libre en español (con comas normales de una oración), los mensajes largos quedaban truncados a la primera coma al guardarse — ej. `"Perfecto, entonces agendamos con Dentista B..."` se guardaba como `"Perfecto"` a secas. Esto rompía la memoria del agente (su propio historial le llegaba vacío de contexto). Fix: pasar un array real (`{{ [a, b, c] }}`) en vez de un string con comas — cada elemento viaja completo sin importar las comas que tenga adentro. Detectado y corregido en la sesión de pruebas del 2026-07-27 (ver `today's plan/latest.md`).

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
  - 2026-07-25: Reordenado (ver "Notas / gotchas"). Actualizadas Entradas/Salidas/Conexiones y agregada la explicación de Always Output Data.
  - 2026-07-27: Fix de `Query Replacement` (string con comas → array real), ver "Notas / gotchas".
