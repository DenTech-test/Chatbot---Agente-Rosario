# Compartir calendarios de Google con los dentistas — pendiente

Este archivo es solo referencia. No forma parte del plan activo (ver
`today's plan/latest.md`, flujo `Calendario`).

## Qué quedó pendiente

Al crear los 4 calendarios de Google (uno por dentista, 2026-07-25), se
pospuso el paso de compartir cada calendario con el email personal del
dentista correspondiente (permiso "Ver todos los detalles del evento",
solo lectura). Motivo: todavía no se tienen los emails personales de todos
los dentistas.

Los 4 `Calendar ID` ya están creados y en uso desde el flujo `Calendario`
(Supabase es quien escribe, Google Calendar es solo espejo visual) — lo
único que falta es el paso de compartir, no bloquea el funcionamiento del
bot.

**Alcance ampliado (decisión 2026-08-10)**: no es solo "cada dentista ve el
suyo". Dueño decidió que cada dentista vea **los 4 calendarios** (el propio
más los de los otros tres), pudiendo prender/apagar capas en Google Calendar
para ver superposiciones sin tener que preguntarle a nadie. Esto reemplaza
a la Fase 2 del plan maestro de Asesor Dentista ("rol admin" por WhatsApp,
descartada — ver `futuras mejoras/rol-admin-general.md`). No es un tema de
privacidad entre dentistas (Dueño confirmó que no le preocupa que se vean
entre sí) — el bot igual sigue mostrándole a cada dentista solo sus propios
turnos cuando pregunta por WhatsApp, por comodidad de producto, no por
control de acceso.

Si en algún momento hay una persona con rol de administrador de la clínica
(distinta de los dentistas), se le comparten también los 4 calendarios —
hoy no está confirmado que exista esa persona.

## Próximo paso cuando se retome

1. Conseguir el email personal de cada dentista (y del administrador de la
   clínica, si existe uno distinto de los dentistas).
2. En **cada uno de los 4 calendarios** → Configuración y uso compartido →
   agregar el email de **cada dentista** (los 4, no solo el dueño del
   calendario) con permiso "Ver todos los detalles del evento" (no editor —
   Supabase sigue siendo la única fuente de verdad que escribe). Si existe
   un administrador de la clínica, agregarlo también a los 4.

## Nota aparte: `clientes.numero` de los dentistas también quedó con placeholder

Las 4 filas de dentistas en `clientes` (id 9-12, ver `today's plan/latest.md`)
se cargaron con `numero` placeholder (`dentista-1`...`dentista-4`), porque
`numero` es obligatorio en la tabla pero todavía no se tienen sus números
reales de WhatsApp.

**No es necesario actualizarlo para que el flujo `Calendario` funcione** —
ahí a los dentistas se los identifica por `dentista_id` (la foreign key), no
por `numero`.

**Sí seria necesario** si en algún momento se construye la herramienta
"consultar agenda propia del dentista" (candidata en
`pickup/handoff/latest.md`, pendiente 3): esa herramienta asume que el
dentista le escribe al bot por WhatsApp, y el bot lo identifica vía
"Buscar cliente por teléfono" — eso requiere que `numero` sea su número real,
no el placeholder.

## Actualización 2026-10-05 — parte del panel central

En el panel central, quién ve la agenda de quién pasa a ser un ajuste de cada clínica (compartida o independiente); Google Calendar queda como espejo y el panel dibuja su propia agenda desde la base. Ver `panel-central.md`, sección 5.
