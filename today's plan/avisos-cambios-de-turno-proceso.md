# Proceso: avisos de cambios de turno

Detalle de investigación del plan `avisos-cambios-de-turno.md`. No hace falta
leerlo para construir.

## Lectura de n8n (21/10, Claude, solo lectura)

- Estructura de los 9 workflows que cambian turnos (`n8n-mcp`, modo
  `structure` y `filtered`): los del paciente no avisan a nadie salvo Telegram
  ante fallas de Calendar; los del dentista avisan al paciente con una cadena
  propia de 5 nodos con `onError: continueRegularOutput` y sin Telegram.
- `Sincronizar turno con Calendar` crea el evento en
  `clientes.google_calendar_id` del dentista, sin invitados: Google no notifica.
- `Avisar al paciente` (`JZEfWBgoX5MWKhxJ`) es genérico (`telefono`,
  `mensaje`, `origen`) y ya cubre sin contacto, sin conversación y falla de
  envío con Telegram.
- `Detectar turnos afectados`: los dos nodos de Chatwoot no tienen `onError`;
  `Turnos afectados` no trae `fecha` (está en el trigger).
- Base: no hay tabla de configuración de clínica; `clientes` guarda los datos
  por dentista. `tratamientos(id, nombre, duracion_minutos)`.

## Revisión de Codex (21/10, `gpt-6.1-sol`, `high`, solo lectura)

Los 7 `updatedAt`, nombres y tipos coinciden. Confirmó que el Asesor usa
`sessionKey = conversationId` (el aviso cae en la memoria del dentista).
Hallazgos y qué se hizo:

1. `9999` no era "siempre" (eran ~416 días) → tratado aparte en el SQL.
2. La ventana de 10 minutos en `renegociaciones_activas` confundía una
   cancelación normal posterior con una de renegociación → decisión 4
   reescrita: `RETURNING id` en `Reagendar turno`, `pendiente` para cancelar,
   `origen = 'sistema'` para vencidas. Caso S9.
3. La migración: queda con `apply_migration` y OK de Dueño (memoria del 18/10
   posterior a la regla de AGENTS.md); si el modo lo frena, SQL a Dueño.
4. Credencial y versión de `Decidir aviso` → explícitas.
5. Conexiones a sacar no enumeradas → escritas una por una en los 3 del dentista.
6. Telegram de `Detectar` con marcadores y sin fuente de la fecha → expresión
   completa, fecha del trigger.
7. Conversión de `fecha` y orden de evaluación en SQL → `NULLIF(...)::date`
   y conversión con `DateTime` si llega como `Date`.
8. Nombre nulo → "Un paciente". Caso S13.
9. Expresiones partidas entre líneas → cada una en una línea.
10. Teléfono falso ≠ sin conversación → preparación reescrita.
11. Regresión sin el bloque C → `casos.md` entero.
12. Pruebas del límite dependientes de la hora → casos S1-S14 por ZZ con
    turnos a horas calculadas.
13. Faltaban fallas de Calendar y "sin contacto" en reagendar/cancelar →
    casos 9, 11 y 12.
14. Faltaba ver que el Asesor use la memoria y el caso de varias
    conversaciones → caso 4 y observación.
15. `n8n_validate_workflow` no está para Codex → lo corre Claude en la etapa 3.
16. Faltaba la pregunta en `cuestionario-clinica.md` → paso 5 de Próximos pasos.
