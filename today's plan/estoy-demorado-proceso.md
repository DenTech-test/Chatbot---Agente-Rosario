# Proceso de investigación — estoy demorado (26/10)

### 1. La demora se arrastra por la agenda
- Ejemplo del 20/10 en `ideas-de-reuniones.md`, `### Cubo 3`, tema 2.
- Columnas de `turnos` y filtro de hora local: `nodos/3-Dentista/Consultar agenda propia/workflow.md` (mismo `AT TIME ZONE`).

### 2. Vista previa y "sí"
- Mismo patrón que el pipeline 3 del Asesor (`Consultar turnos afectados por bloqueo` antes de `Bloquear horario`): `nodos/3-Dentista/Asesor dentista/15-call-consultar-turnos-afectados-por-bloqueo.md`.
- Memoria `project_memoria_chat_pierde_llamadas`: por eso `avisar` recalcula.

### 3. Umbral de 15 minutos
- Memoria `feedback_clinica_elige_valores`: el valor lo elige la clínica; queda en una constante.
- Los parámetros por dentista viven en `clientes` (`aviso_cambios_horas`, `config/esquema-base.sql`); acá no se suma columna.

### 5. `Avisar al paciente`
- `nodos/4-Compartidas/Avisar al paciente/01-…` (entradas `telefono`, `mensaje`, `origen`) y `09-…` (guarda en `mensajes_historial` y `n8n_chat_histories`).
- Precedente: `Avisar cambio al dentista` (`30sSU3xC2lEeiRWb`) ya lo llama.

### Cambio 3 — Clasificador
- `nodos/3-Dentista/Asesor dentista/20-clasificador.md`: "agenda: todo lo demás"; se nombra "demoras" para que "estoy atrasado" no termine en Stock.
