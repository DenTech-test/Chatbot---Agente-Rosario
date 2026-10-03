# Proceso — permisos de las funciones de trigger (tema 31)

## Revocar al público y dárselo explícito a quien escribe

- **Comprobación en la base (03/10, MCP Supabase en lectura):** las tres
  funciones devuelven `trigger`, son de `postgres` y su ACL era
  `{=X/postgres, postgres=X, anon=X, authenticated=X, service_role=X}`.
  Ninguna se llama por RPC desde n8n: las disparan los triggers listados en el
  plan.
- **Fuente técnica:** documentación de PostgreSQL, `CREATE TRIGGER`: "To
  create or replace a trigger on a table, the user must have the TRIGGER
  privilege on the table. The user must also have EXECUTE privilege on the
  trigger function." El permiso se exige al **crear** el trigger; la
  documentación de `Privileges` describe `EXECUTE` como el permiso para
  **llamar** a la función. El trigger se dispara sin volver a revisarlo.
- **Por qué igual se da `EXECUTE` explícito a `n8n_app` y `claude_pruebas`:**
  el plan del historial (21/09) había restaurado `EXECUTE` a `PUBLIC` por esa
  misma duda, sin poder probar como `n8n_app` (`permission denied to set
  role`). Darlo explícito cierra la duda sin depender de la lectura de la
  documentación, y no abre nada: son los dos roles que ya escriben en esas
  tablas.

## Revisión de Codex (etapa 1, L) — 03/10, 03:47 UTC

Codex no pudo conectarse a la base (sin salida al pooler); revisó contra el
repo. Hallazgos e incorporación:

1. Contradice `historial-de-turnos.md` (restauró `EXECUTE` a `PUBLIC`) →
   decisión 1 reescrita como "reemplaza la anterior", con `grant` explícito.
2. Verificar con el texto del ACL puede dar falso verde (ACL nulo = permisos
   por defecto) → `has_function_privilege` por rol.
3. P1 probaba una sola función → las tres.
4. Faltaba un caso de `claude_pruebas` disparando `registrar_evento_turno` →
   P5.
5. El esquema base todavía no existe como archivo → cambio 2 lo deja como
   requisito de la pieza de la Parte 0.
6. `modificado_por` vacío podía dar falso rojo → criterio explícito.
7. Los avisos de Supabase, función por función → validación.
8. Dejar la fuente de la decisión 1 → este archivo.
