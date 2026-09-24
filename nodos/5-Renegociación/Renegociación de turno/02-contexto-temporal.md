# Nodo 02: Contexto temporal

- **ID en n8n**: `8c22a3d6-41a1-442f-b174-a43d469defde`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Contexto temporal
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Calcula la fecha/hora actual en formato legible (español argentino, huso horario de {{CIUDAD}}) y la agrega al ítem como `contextoTemporal`, para que el `AI Agent` la use como única fuente de verdad al resolver fechas relativas.

- **Rol en el sistema**:
  Sin este nodo, el `AI Agent` no tendría forma confiable de saber qué día es "hoy" — mismo mecanismo que ya usan "Cerebro del agente" (`Preparar entrada`) y "Asesor Dentista", adaptado acá como nodo propio en vez de venir ya resuelto de otro workflow.

- **Credenciales**: N/A.

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Resumen del código: toma la hora actual del servidor (`new Date()`), la formatea con `toLocaleDateString`/`toLocaleTimeString` en locale `es-AR` y timezone `America/Argentina/Buenos_Aires`, arma el string `"Hoy es {fecha}, son las {hora} (hora {{CIUDAD}}, Argentina)."` y lo agrega al ítem original como `contextoTemporal`, preservando el resto de los campos (`...trigger`).

- **Expresiones clave**: N/A (código JS, no expresiones n8n).

- **Comportamiento**: Determinístico, no depende del input salvo para preservar los campos existentes.

- **Salidas**: ítem del trigger + `{ contextoTemporal: string }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `AI Agent` (conexión `main`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El timezone está hardcodeado en `America/Argentina/Buenos_Aires`, no `America/Montevideo` (el que usan los eventos de Google Calendar) — incidental, ambos comparten el mismo huso horario real, pero si la clínica cambiara de país habría que revisar este nodo.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 10 a 02, sin cambios de contenido.
