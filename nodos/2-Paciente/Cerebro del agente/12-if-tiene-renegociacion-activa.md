# Nodo 12: If: ¿tiene renegociación activa?

- **ID en n8n**: `1e6b6ec0-31e2-4f7e-a89a-edb0594f748b`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿tiene renegociación activa?
- **Grupo funcional**: Enrutamiento cliente/renegociación (Fase 3)
- **Estado**: Productivo. Probado en producción el 2026-08-11; re-probado end-to-end el 2026-09-10 (retest de `ruteo-renegociacion-multiturno.md`, 8 escenarios).

- **Descripción**:
  Decide si el mensaje del paciente va a "Renegociación de turno" (mientras tenga una negociación `pendiente`) o al flujo normal de pacientes (`Edit Fields` → `AI Agent`).

- **Rol en el sistema**:
  Bifurcación completa de qué agente responde — mismo patrón que `If: ¿es dentista?`, aplicado un nivel más adentro (dentro de la rama paciente). Mientras la fila de `renegociaciones_activas` de ese cliente esté `pendiente`, **todos** los mensajes del paciente (no solo el primero) los atiende el agente de Renegociación; cuando la fila pasa a un estado terminal (`resuelta` / `cancelada` / `vencida`) el ruteo vuelve solo al `AI Agent` normal.

- **Credenciales**: N/A.

- **Entradas**: fila de `Buscar renegociación activa` — `{ id, turno_id, dentista_id, tratamiento_id, estado, motivo, fecha, hora_inicio, turno_fecha, turno_hora, dentista_nombre }` cuando hay renegociación (`pendiente` o `vencida` < 7 días), o ítem vacío `{}` cuando no hay (la query tiene `alwaysOutputData`).

- **Parámetros técnicos**:
  - **Una sola condición**: `{{ $json.estado === 'pendiente' }}` → operador Boolean `is true` (`caseSensitive: true`, `typeValidation: strict`, combinador `and`).

- **Expresiones clave**:
  - `$json.estado === 'pendiente'` → resuelve a `true` solo si `Buscar renegociación activa` trajo una fila **y** su estado es `pendiente`. Con ítem vacío (`{}.estado` = `undefined`) o con una fila `vencida`, resuelve a `false`.

- **Comportamiento**:
  - `true` → hay una renegociación abierta: el mensaje del paciente va al agente de Renegociación.
  - `false` → no hay renegociación abierta, o hay una `vencida` reciente (esta última cae por `false` a propósito: la atiende el `AI Agent` normal con la `notaRenegociacionVencida` que arma `Edit Fields`).

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar renegociación activa`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `$json.estado === 'pendiente'` | `Call 'Renegociación de turno'` (Cerebro) — **directo** |
    | false | sin fila `pendiente` (vacío, o `vencida`) | `Traer horarios de atención` (main 1 → input 0; flujo normal de pacientes) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - La condición mira **`estado`**, no `$json.id`. La versión vieja (`$json.id !== undefined`) y la intermedia (2 condiciones con `en_espera_primera_respuesta`) ya no están — ver historial.
  - El anti-secuestro de filas viejas **no** lo hace este `If`: lo hace el barrido `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`, cron horario), que pasa a `vencida` toda fila `pendiente` con más de 72 h desde `created_at`. Dentro de esas 72 h, que todos los mensajes del paciente vayan al agente de Renegociación es el comportamiento buscado.

- **Historial de cambios**:
  - 2026-10-20: Ronda 1: rama false (main 1) a Traer horarios de atención, luego Edit Fields y AI Agent. Condición sin cambios.
  - 2026-08-11: nodo creado (paso 5 del plan Fase 3). Condición: `{{ $json.id !== undefined }}` `is true`.
  - 2026-09-08 (`fix-enrutamiento-renegociacion.md`): pasó a **2 condiciones** con combinador AND — `{{ $json.estado === 'pendiente' }}` **y** `{{ $json.en_espera_primera_respuesta === true }}` — para que una fila `pendiente` vieja no secuestrara el 100 % de los mensajes sin cota de tiempo (bug del 23/08). Se agregó el nodo `Marcar renegociación como notificada` entre la rama `true` y `Call 'Renegociación de turno'`, que apagaba el flag en el primer mensaje.
  - 2026-09-10 (`ruteo-renegociacion-multiturno.md`, Opción B): se **quitó la 2ª condición** → queda solo `{{ $json.estado === 'pendiente' }}`. Se **borró** `Marcar renegociación como notificada` y la rama `true` quedó cableada **directo** a `Call 'Renegociación de turno'`. Motivo: la guardia de un solo pase rompía toda renegociación multi-turno (2º mensaje en adelante caía en el `AI Agent` normal), y la cota de tiempo ya la da el barrido de 72 h. Retesteado end-to-end el mismo día (8 escenarios: reagendo multi-turno, cancelación e2e, corte por estado terminal, off-topic con regla 9, regresión sin fila, `vencida` reciente, barrido 72 h, validate). `n8n_validate_workflow`: 0 errores.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-10T02:21:58.090Z);
    sin cambios de contenido, renumerada de 24 a 12 según el orden real del
    flujo.
