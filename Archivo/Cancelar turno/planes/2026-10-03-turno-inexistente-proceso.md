# Turno que ya no está vigente — investigación (proceso)

- **Reproducción (02/10, 22:04 UTC):** paciente de prueba agenda turno 121
  (martes 6/10 10:00, dentista 9) → pide cancelar → `db.py` pasa el turno a
  `cancelado` → "sí". Bot: "No pude cancelar el turno por un problema del
  sistema". Ejecución 10349 de `Cancelar turno`: `Traer turno` 0 ítems, fin.
- **Camino feliz:** ejecución 10357 (mismo turno reconfirmado y cancelado por el
  bot): `¿Sync exitosa?` = true. Prueba que el `If` (`dentista_id` notEmpty,
  tipo string estricto) acepta el número que trae un turno real.
- **Lectura de los 4 workflows (02/10):** los 4 tienen la misma forma
  `Traer turno` → `If` → rama falsa `Edit Fields`, y ninguno tiene
  `alwaysOutputData`. Ninguna ejecución anterior de `Cancelar turno` mostraba
  el corte: el bot siempre consulta los turnos antes de llamar.
- **Prompts:** Cerebro, regla 4 de éxito/fallo (`cancelado: false` → "ofrecele
  reintentar en un rato"), y pipeline 4 paso 7 ("horario ya no disponible →
  ofrecer otro"). Asesor: pipelines 4 y 5 sin manejo del caso.
