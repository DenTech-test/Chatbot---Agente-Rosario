# Armar DEV y la clínica de ensayo — proceso

No se lee por defecto: solo si Dueño pregunta el porqué de una decisión.

## 1. Dos servidores: el de hoy es DEV, el nuevo es solo producción
- Estado de la infraestructura: dicho por Dueño el 25/10 (4 GB, sin dominio,
  Supabase Free en la nube, sin integrador).
- Consejo `--duo` (25/10), Torvalds contra Taleb, sobre "agrandar el VPS de
  hoy" (A, la recomendación inicial de Claude) contra "VPS nuevo limpio y
  migrar DEV" (B). Taleb propuso la C (VPS nuevo solo producción, el viejo
  queda DEV sin migrar). Torvalds pasó de A a C en la 2ª vuelta, por el
  Chatwoot compartido con pacientes y el aislamiento; los dos coincidieron en
  que migrar los 42 workflows era lo más riesgoso de la B. Sin 3ª vuelta: ya
  habían convergido.
- Hostinger: el agrandamiento en el lugar conserva archivos y configuración y
  tarda hasta ~10 min ([guía de Hostinger](https://www.hostinger.com/support/1583229-how-to-upgrade-a-vps-server/));
  no cambió la decisión porque el problema era compartir máquina, no el
  agrandamiento.
- Dueño eligió la C con `AskUserQuestion`.

## 2. Dominio propio
- Dueño eligió primero comprarlo ahora (`AskUserQuestion`, 25/10). Después
  de que Claude le explicó para qué sirve, lo cambió: requisito de la salida,
  pero para después, porque hay bloqueantes más importantes. El ensayo se arma
  con `easypanel.host`.
- Que hace falta para Workspace, política de privacidad y Meta:
  `pase-a-produccion.md`, `## Próximos pasos`, punto 1.

## 3. Qué piezas de la parte 1 se montan ahora
- `manual-instalacion.md`, parte 1, recorrida paso por paso contra lo que
  necesita el ensayo.

## 4. Seguridad al montar
- `defensa-de-seguridad.md`, `## Etapa A — avance` (lo que se hizo en el VPS
  de hoy) y el 4c (versión fija de Chatwoot).

## 5. Versiones fijas
- `estrategia-entornos-dev-prod.md` §3.1 (n8n `2.29.10` al 05/09, puede haber
  cambiado: se lee en Easypanel); Chatwoot 4.18.0 en
  `defensa-de-seguridad.md` (relevamiento del 21-22/10).

## 6. Supabase del ensayo
- Límite de 2 proyectos gratis andando y pausa a la semana sin uso:
  [precios de Supabase](https://supabase.com/pricing.md).
- Restricción de IP y `db.py`: `pase-a-produccion.md`, decisión 8 (bloque
  Supabase, escritura de Claude).
- Tanda A: `actualizar-clinicas.md`, encabezado de estado (construida,
  validada y aplicada en DEV: A1-A3 ✅; A4 y A5 esperan al ensayo).

## 7. Bandeja API
- `scripts/probar.py` usa la API pública de bandejas de Chatwoot
  (`/public/api/v1/inboxes/<inbox>`), la misma clase de bandeja que
  `Pruebas Claude`.

## 8. Datos del ensayo
- `.gitignore`: `config/*.local.md` y `config/*.local.json` ya cubren las
  dos fichas nuevas.
- Sección "Instancia" de `config/datos-clinica.example.md`.

## 9. Tres cambios de scripts
- Forma tomada del cambio 4 de `actualizar-clinicas.md` (`#### Cambio 4 —
  separar funciones de los scripts existentes`).
- `probar.py` y `db.py` leen hoy una ruta fija (`CONFIG = RAIZ / "config" /
  "pruebas.local.json"`).
- Credenciales de firma: `firma-webhook-entrada.md`, `## Próximos pasos`,
  pasos 5 y 8.

## 10-14. Exportación, semilla, encendido, firma y Chatwoot
- Salieron de la revisión de Codex (tabla de abajo, hallazgos 1-7, 14 y 15),
  que leyó `scripts/exportar_workflows.py`, `scripts/n8n_foto.py`, los
  prompts publicados y los dos workflows de la firma en n8n.

## 15. Documentos
- Regla "ampliar el archivo existente" (memoria) y la del propio manual
  ("si algo no coincide, se corrige el manual").

## Revisión de Codex

25/10, `gpt-6.1-sol`, esfuerzo `high`, solo lectura (leyó n8n por
`n8n-nativo`, sin abrir `config/*.local.*`). 17 hallazgos, todos
incorporados.

| # | Hallazgo | Qué se hizo |
|---|---|---|
| 1 | Pegar el `.md` local del Cerebro mezclaría lo publicado con lo de recuperar pacientes (en borrador) | Decisión 9: los prompts viajan en el paquete; `--ficha` sale del plan |
| 2 | Credenciales y exportación usaban IDs (Chatwoot, calendarios, planilla) que se creaban después | Bloque 3 reordenado: primero lo que crea IDs, después la ficha, después exportar |
| 3 | Se prendían entradas y crons antes de terminar; faltaba la 2.12 | Decisión 12 y paso 22 |
| 4 | El exportador toma el origen de `N8N_API_URL` o de la entrada `n8n-mcp` de `~/.claude.json` | Decisión 10: origen comprobado y `n8n-mcp-ensayo` aparte |
| 5 | El informe tiene más secciones que no frenan el script | Decisión 10: "Nada." en todas |
| 6 | La semilla no alcanzaba: prompts con dentistas 9-12 y tratamientos 1-9, casos con 35/36 | Decisión 11: mismos IDs que DEV |
| 7 | La recepción firma desde Integraciones → Webhooks, no por el Agent Bot; faltaban agentes | Decisión 14 |
| 8 | `armar-prompt.py` no frena con valores vacíos y copia la metadata | Sin efecto: `--ficha` sale del plan (decisión 9); queda para la tanda B, con esta observación |
| 9 | `probar.py` también escribe en su archivo; `db.py` exige `--motivo` | Decisión 9 (lee y escribe en el mismo archivo, corta si falta) y V4-V5 |
| 10 | Faltaban las direcciones de vuelta de OAuth del nuevo n8n | Decisión 8 y paso 20; V13 |
| 11 | El workflow de limpieza manual no se exporta y no borra memoria | Limpieza con `DELETE` de Dueño en el SQL Editor del ensayo |
| 12 | `casos.md` entero deja afuera audios, derivación, Resolver, vencimiento y stock | V10 los suma; lo que espera al integrador queda escrito |
| 13 | V9 no probaba Redis, cuentas ni efectos externos y podía fallar por los crons de DEV | V9 reescrita: antes y durante, por conversación y hora |
| 14 | Con el paso A, firma inválida igual sigue | Decisión 13 y V12 con la prueba negativa |
| 15 | Son 50 workflows en la tabla (43 publicados, 7 sin publicar), no 42 | Decisión 10 (inventario) y V7/V8b |
| 16 | La estrategia tiene §4 y §6-8 peligrosas; el estado de la tanda A estaba mal | Decisión 15 (se reescribe entera) y arriba |
| 17 | `panel.<DOMINIO>` antes del DNS; V6 sin A4; V11 sin método; faltaba hora de inicio y monitor | Pasos 4-7, V6, V11 y encabezado de `## Verificación` |
