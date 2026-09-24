# Nodo 40: Turnos ocupados del día (Consultar disponibilidad)

- **ID en n8n**: `4327d7b0-5b0b-4687-989e-0c82beb69f05`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`, workflow ya existente, compartido entre pacientes y dentistas).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Turnos ocupados del día
- **Grupo funcional**: Extensión de "Consultar disponibilidad" — bloqueos de agenda (decisión 6 de `asesor-dentista.md`)
- **Estado**: Productivo, con un bug de draft/publish ya corregido (ver "Notas / gotchas").

- **Descripción**:
  Trae los intervalos ocupados de un dentista en una fecha dada, ahora
  combinando dos fuentes: turnos confirmados de pacientes (`turnos`) y
  bloqueos de agenda del dentista (`bloqueos_agenda`).

- **Rol en el sistema**:
  Es el único lugar del sistema donde se calculan los horarios libres — si
  un horario bloqueado no se resta acá, un paciente lo va a poder reservar
  igual, sin importar qué tan bien esté armada la tool de bloqueo (decisión
  6). Por eso "Bloquear horario" no duplica esta lógica, solo inserta filas
  que esta query después consume.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ dentista_id, tratamiento_id, fecha, hora_deseada? }`. Viene de: `Consultar disponibilidad` (trigger).

- **Parámetros técnicos**:
  - Query (reemplaza la query original, que solo consultaba `turnos`):
    ```sql
    SELECT hora_inicio, hora_fin
    FROM turnos
    WHERE dentista_id = $1
      AND fecha = $2
      AND estado = 'confirmado'
    UNION ALL
    SELECT hora_inicio, hora_fin
    FROM bloqueos_agenda
    WHERE dentista_id = $1
      AND fecha = $2
    ORDER BY hora_inicio
    ```
  - Query Replacement: `={{ $json.dentista_id }}, {{$json.fecha }}` (sin cambios respecto al original).

- **Expresiones clave**:
  - `{{ $json.dentista_id }}`, `{{ $json.fecha }}` → del trigger, sin cambios.

- **Comportamiento**: Devuelve una fila por cada intervalo ocupado (de
  `turnos` o de `bloqueos_agenda`, indistintamente), ordenadas por
  `hora_inicio`.

- **Salidas**: `{ hora_inicio, hora_fin }[]`. Va a: `Merge`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultar disponibilidad` (trigger).
  - Nodo(s) siguiente(s): `Merge`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `Calcular slots libres` (nodo siguiente en la cadena, después de
    `Merge`) trata cualquier fila de este nodo como un intervalo ocupado
    genérico, sin importar si viene de `turnos` o de `bloqueos_agenda` — no
    hizo falta tocar ese nodo para la extensión del `UNION ALL` en sí
    (confirmado leyendo su código antes de escribir el plan original).
  - **Bug real encontrado el 2026-08-11 (paso 10)**: el `UNION ALL` contra
    `bloqueos_agenda` ya estaba escrito y marcado ✅ desde una sesión
    anterior (2026-08-09), pero solo existía en el **draft** del workflow —
    la versión **activa/publicada** todavía era la anterior, sin el `UNION
    ALL`. Un paciente (Paciente P2) pudo pedir un turno dentro de un rango
    bloqueado y el bot lo dejó pasar. Diagnosticado comparando
    `n8n_get_workflow` en modo `active` vs `full`/draft. No fue un bug de
    código — el fix ya estaba escrito, solo no estaba publicado. Dueño
    publicó el draft desde el editor de n8n. Moraleja registrada en
    `asesor-dentista-proceso.md`: confirmar siempre el modo `active`, no
    solo el draft, antes de dar un cambio por "hecho" en producción.

- **Historial de cambios**:
  - 2026-08-09: query modificada con el `UNION ALL` (marcada ✅, pero sin
    publicar hasta el fix de abajo).
  - 2026-08-11: publicado el draft, confirmando el `UNION ALL` en producción.
