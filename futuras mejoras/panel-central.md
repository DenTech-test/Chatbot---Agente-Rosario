# Panel central — el objetivo final del producto

Este archivo es solo referencia. No forma parte de ningún plan activo. Recoge
la visión que Dueño describió el 2026-09-21 y une dos ideas que estaban
anotadas por separado.

## La idea

Una aplicación web donde vive todo lo del consultorio:

- **Agenda**: el calendario de cada dentista con sus turnos.
- **Chat con los pacientes**: al estilo de la bandeja de Chatwoot, pero dentro
  de la aplicación.
- **Stock**: lo que hoy va a la planilla espejo de Google Sheets.
- **Historial clínico** de cada paciente.
- **Estadísticas**: turnos agendados, cancelados, reprogramados y ausentismo.
- **Un chatbot propio del panel**, para hablar con el sistema sin pasar por
  WhatsApp.

**WhatsApp no se reemplaza.** Los dentistas y los pacientes piensan y se
comunican por WhatsApp, y eso sigue igual. El panel es el lugar donde el
dentista *puede* ver todo junto si quiere, no un lugar al que se lo obliga a
mudarse.

## Cómo encaja con lo que ya está anotado

- `inventario-completo-y-dashboard.md`, punto 2 — el dashboard de stock. Ya
  anticipaba que, si el dashboard iba a mostrar agenda y pacientes, "deja de
  ser una mejora de la feature de stock y pasa a ser el frente de producto del
  SaaS, con su propio plan". Este archivo es ese frente de producto.
- `historial-clinico-dashboard-y-asesor.md` — el dashboard de historias
  clínicas. Fija la regla de arquitectura que vale para todo el panel: **el
  panel y n8n son dos clientes independientes de la misma base de Supabase**.
  Se puede apagar uno y el otro sigue funcionando.
- `google-oauth-produccion.md` — la autenticación por clínica. Es el mismo
  problema multi-tenant que el panel tiene que resolver.

## Qué ya se está preparando para el panel

- **Historial de turnos** (`today's plan/historial-de-turnos.md`, 2026-09-21):
  la base empieza a registrar cada cambio de un turno y quién lo hizo. Es la
  materia prima de las estadísticas. Se hace antes que el panel porque lo que
  no se registra hoy no se puede reconstruir después.
- **Regla para cuando se construya**: el panel es un escritor más de `turnos`.
  Tiene que completar `turnos.modificado_por = 'panel'` en cada cambio, igual
  que los workflows de n8n.

## Cuándo retomarlo

Cuando el sistema de WhatsApp esté completo y estable (stock cerrado, portugués,
entornos DEV/PROD). El criterio de `inventario-completo-y-dashboard.md` sigue
valiendo como señal: si los dentistas abren la planilla espejo de stock, ya se
sabe que usan una vista aparte de WhatsApp y qué miran en ella.
