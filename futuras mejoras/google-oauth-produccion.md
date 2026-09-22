# Pasar la credencial de Google Calendar a producción — pendiente

Este archivo es solo referencia. No forma parte del plan activo.

## Qué quedó pendiente

Detectado el 2026-08-26 al diagnosticar por qué "Sincronizar turno con
Calendar" volvió a fallar con "the credential needs to be reconnected"
(mismo patrón ya documentado en memoria `project_debug_google_calendar_400.md`,
bug #2). Causa raíz: el proyecto de Google Cloud que emite la credencial
OAuth2 (`googleCalendarOAuth2Api`, credencial `Google Calendar account -
Agente Rosario`) está en estado de publicación **"Testing"** en el OAuth
consent screen — Google expira el refresh token de cualquier app en Testing
a los 7 días, sin importar cuántas veces se reconecte manualmente. Hoy está
así porque el proyecto todavía no tiene dominio ni cuenta corporativa
propia (se está usando una cuenta creada ad-hoc para desarrollo).

Definición de negocio relevante para este tema: el sistema está pensado
como producto para varias clínicas (SaaS), no solo para un único
consultorio. Eso significa que, a futuro, cada clínica autorizaría su
propio Google Calendar con su propia cuenta — la app va a tener muchos
usuarios externos reales con el tiempo, así que no alcanza con dejarla
"en producción sin verificar" (esa opción solo evita el warning para un
puñado de cuentas internas, y Google la limita).

Los scopes de Google Calendar (lectura/escritura de eventos) son
"sensibles" (no "restringidos"), así que la verificación no exige la
auditoría de seguridad paga (CASA) que sí piden los scopes restringidos —
pero sí exige la revisión estándar de Google.

## Próximo paso cuando se retome

1. **Conseguir un dominio propio del producto** (aunque sea barato/genérico
   por ahora) — Google exige verificar en Search Console todos los
   dominios usados como home page, política de privacidad y redirect URIs
   del proyecto OAuth. Sin dominio verificado no se puede avanzar.
2. **Escribir una política de privacidad y (recomendado) términos de
   servicio** publicados en ese dominio — obligatorio para el formulario
   de verificación, y de todas formas hace falta para manejar datos de
   pacientes de clínicas reales.
3. En Google Cloud Console → **OAuth consent screen**: completar branding
   completo (nombre de la app, logo, home page, enlaces a política de
   privacidad y términos) y confirmar los "Authorized domains".
4. Confirmar el scope exacto que usa el nodo `googleCalendarOAuth2Api` en
   n8n (revisar en el nodo `Crear turno en Google Calendar1` u otros del
   workflow `Sincronizar turno con Calendar`) y preparar la justificación
   escrita de por qué la app necesita ese scope — Google la pide en el
   formulario de verificación.
5. Grabar un video corto (puede subirse a YouTube como "no listado")
   mostrando el flujo real de consentimiento OAuth y cómo la app usa los
   datos de Calendar — requisito de la revisión de scopes sensibles.
6. Enviar el proyecto a verificación desde el OAuth consent screen
   ("Publish app" → preparar para verificación). Calcular **2 a 6 semanas**
   de espera (tiempo típico de Google para scopes sensibles) — conviene
   arrancar este trámite con bastante anticipación a la primera clínica
   real, no el mismo día que se necesita.
7. **Implicancia de arquitectura a resolver en n8n (no es solo consola de
   Google):** hoy la credencial `googleCalendarOAuth2Api` está fija/
   hardcodeada por nodo (una sola cuenta para todo el sistema). Si cada
   clínica va a conectar su propio Calendar, hace falta diseñar cómo n8n
   va a manejar credenciales OAuth2 distintas por clínica (una credencial
   por tenant, o un flujo de conexión propio por clínica) — esto es un
   tema de diseño aparte que conviene planear junto con el alta de la
   segunda clínica, no algo que resuelva la consola de Google por sí sola.
8. Mientras tanto (corto plazo, para no perder este mismo bug cada 7-10
   días con la clínica de prueba actual): se puede seguir reconectando la
   credencial a mano cuando avise, o evaluar pasar el proyecto a
   "In production" sin verificación completa todavía — Google deja de
   expirar el token a los 7 días apenas se publica, aunque muestre el
   cartel de "app no verificada" a quien autorice. Sirve como parche
   temporal solo mientras el único usuario real sea la cuenta de
   desarrollo — no reemplaza el paso 6 antes de vender a una clínica real.
