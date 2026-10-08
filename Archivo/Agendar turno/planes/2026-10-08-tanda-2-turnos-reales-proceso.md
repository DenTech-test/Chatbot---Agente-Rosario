# Tanda 2 — proceso de investigación

No se lee por defecto: solo si Dueño pregunta el porqué de una decisión.

- **Lista de escrituras (las 15):** script de solo lectura en el scratchpad
  que reusa `scripts/n8n_foto.py` (GET a la API) para bajar los 41 workflows y
  busca `INSERT/UPDATE/DELETE` sobre `turnos` en el SQL y nodos Postgres de
  tabla con operación distinta de lectura. Se hizo así para no cargar los
  workflows enteros en la conversación (AGENTS.md, "Ahorro de contexto").
- **Tema 6 ya aplicado:** mismo script, buscando `es_futuro` → los dos
  `Traer turno` ya tienen `AT TIME ZONE`. Probablemente se aplicó con el tema
  20 (04/10, `updatedAt` 2026-10-04T18:31).
- **Quién llama a quién:** `index/_sistema.md` (Cancelar turno ← Cerebro,
  Cancelar turno (renegociación), Vencer renegociaciones; Registrar cierre de
  día ← Stock, Barrido) y los mapeos reales de cada llamada (decisión 2).
- **Esquemas de columnas sin `modificado_por`:** leídos del JSON de cada
  nodo (decisión 4).
- **Base (con `db.py`, lectura; el MCP de Supabase no conectó el 07/10):**
  `turnos_eventos` agrupado por origen (170 eventos con origen vacío, más
  orígenes fuera del CHECK), `pg_get_constraintdef` del CHECK y
  `pg_get_functiondef` del trigger: igual al plan de historial. De ahí sale
  el tema 38 (el CHECK no frena porque el trigger `BEFORE` vacía la columna
  antes).
- **Valores por quién:** tabla "Cambio en n8n" de `historial-de-turnos.md`.
- **Revisión de Codex (07/10, `gpt-6.1-sol` high, solo lectura):** 12
  puntos. Confirmó que no falta ninguna escritura, que el formato de esquema
  y valor pasa `validate_node` y que agregar `origen` no rompe a quien no la
  mapea. Incorporados: 1 (pre-chequeo de T11), 2-4 (orden de la bandeja, B12,
  A9/A10/B10/D5/D6), 5 (T6b, T10 atendido, T10b), 6 (inputs completos), 7
  (limpieza de eventos), 12 (conteo). 8, 10 y 11 entran como cambios 9-11
  (decisión 5). 9 queda como tema 39.
