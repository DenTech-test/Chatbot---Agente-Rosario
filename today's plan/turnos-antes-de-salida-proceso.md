# Proceso: turnos-antes-de-salida (31/10, Opus)

Lo que se consultó para cada decisión del plan. No se lee por defecto.

### 1. El chequeo de "turno ya pasado" no frena al sistema ni a una renegociación abierta
- `index/_sistema.md`: quién llama a `Cancelar turno` (Cerebro, wrapper de renegociación, `Vencer renegociaciones`).
- n8n (`n8n-mcp`, `filtered`): `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`), `Renegociaciones a vencer` elige `72 h OR (t.fecha + t.hora_inicio) <= now()`; `Call 'Cancelar turno'` manda `origen: "sistema"`; `¿Se canceló?` con la rama false que va a "Avisar turno no vigente por telegram".
- n8n: `Reagendar turno` (`ffX2QZ5G98mx0J4U`), `Traer turno` con `es_futuro` y `¿Turno es futuro?` / `Responder turno ya pasado` (de ahí se copió la forma).

### 2. Si el wrapper no canceló, la renegociación no se cierra
- n8n: `Cancelar turno (renegociación)` completo (4 nodos, sin If) y la rama `Edit Fields` de `Cancelar turno` (`cancelado: false`, `motivo: turno_no_encontrado`).

### 3. Detectar filtra en la consulta
- Supabase (solo lectura): índice `renegociaciones_activas_turno_pendiente_uk` (único parcial, `estado = 'pendiente'`) existe.
- n8n: `Turnos afectados` e `Insertar renegociaciones` (sin `onError`).

### 4. Buscar paciente sin cambiar el prompt
- `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`: cómo usa `cantidad` 0/1/>1 (pipeline de agendar, ~línea 1029).
- `auditoria nocturna/patrones.md`, patrón 23 (`::int`).

### 5. Reagendar no rompe los recordatorios
- n8n: `Enviar recordatorios de turnos` (`I8WHgH3sbXWp5EE8`), `Avisos que tocan` y `Reservar aviso` (clave `turno_id, aviso_orden, turno_inicio` en `recordatorios_enviados`; `ultimo_cambio` desde `turnos_eventos`).
- Supabase: triggers de `turnos` (`turnos_registrar_evento` escribe `reprogramado`); ningún trigger toca `recordatorio_*_enviado`.
- n8n: `Actualizar turno` de Reagendar no escribe esas columnas.

### Choque con tandas abiertas
- `today's plan/obra-social.md` (tabla de workflows del encargo), `arreglos-auditoria-26-10.md`, `reagendar-con-otro-dentista.md`: grep por los 4 ids/nombres.
