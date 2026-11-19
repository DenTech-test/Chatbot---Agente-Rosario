> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 4 Probar (falta el OK de Dueño para el ensayo con rollback y después para aplicar)
> - [x] 1 Planificar (OK Dueño 2026-11-15) · [x] 2 Construir · [x] 3 Validar (vuelta 2) · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** ninguno (E1 es solo base; no hay re-listado de n8n).

# Historias clínicas E1: la base

## Contexto

Es el escalón E1 de `historias-clinicas.md` (`## Próximos pasos

1. **Sigue:** OK de Dueño al ensayo con rollback: en una sola tanda por el
   conector de claude.ai (el que escribe), la migración 0005 sin `begin`,
   `commit` ni registro de hash + `pruebas/hc-e1.sql` sin `begin`/`rollback`,
   y al final un `raise exception 'ENSAYO_OK'` a propósito que deshace todo.
   Si sale `FALLÓ caso N` o un error de la migración → etapa 6.
   - **18/11 (intento, sin correr):** OK de Dueño dado. Tanda armada (0005
     líneas 5-593 + hc-e1.sql líneas 7-630 + `raise exception 'ENSAYO_OK'`,
     1214 líneas) y revisada: sin begin/commit/rollback a nivel de tanda, sin
     CONCURRENTLY/VACUUM/ADD VALUE. Prueba previa: el conector corre varias
     sentencias en una sola transacción (`set_config(...,true)` visible en la
     sentencia siguiente) y como `postgres`. Antes de correr: Postgres 17.6,
     0 objetos `hc_*`, unaccent ya instalada, migraciones 1-4, roles
     n8n_app y claude_pruebas, 5 dentistas y 24 pacientes. La tanda **no
     corrió**: la confirmación de `execute_sql` venció a los 10 min sin
     respuesta. La base sigue igual (0 `hc_*`, migraciones 1-4). Para
     reintentar: misma tanda, con Dueño atento a aprobar el pedido.
2. Con el ensayo OK, otro OK de Dueño para aplicar la 0005 (con
   `migraciones.hash_0005` en la misma tanda, `migraciones/README.md`) y el
   punto 7 de `claude_pruebas`; después B (db.py) y C (lectura, C3 con OK).
3. Antes de datos reales (sumar a la lista de `historias-clinicas.md`, punto
   6): anclaje externo de las huellas (decisión 5) y correr el bloque "Vaciar".
4. E2 parte de las 6 funciones de `n8n_app` como herramientas del Asesor, con
   el actor sacado del número verificado (decisión 14).

## Decisiones fuera del encargo

Las entregó Codex al construir (15/11). Hash de la 0005:
`dc5f7aa50a14383d402bfa198c306f65212108b7a13e85469ef59da23005c69f`.

- Mensajes en castellano con SQLSTATE `P0001` para los errores sin texto
  definido — el encargo no los escribía.
- Al repetir la migración se conservan los permisos de `claude_pruebas` sobre
  las funciones — así no se deshace su instalación.
- `hc_verificar_cadena` toma un candado compartido de la ficha — para no
  cruzarse con una entrada o firma que se está guardando.
- Cada caso de `pruebas/hc-e1.sql` corre en su propia subtransacción — así A6
  no ve las fichas de otros casos.

Aceptadas en Validar vuelta 1 (las encontró el revisor; no cambian el diseño):
- `create extension if not exists unaccent` al principio de la 0005 — no hace
  nada si ya existe y evita fallar en una base sin ella.
- `hc_firmar` con una entrada que no existe devuelve `ok: false` sin fila en
  `hc_lecturas` — igual que "ficha inexistente" en las reglas comunes.
- `hc_puede_ver` también exige que el actor sea dentista — doble candado.
- `hc_crear_ficha` rechaza un `cliente_id` que ya tiene ficha — es el índice
  único del Cambio 2 con un mensaje claro.
- La anulación rechaza cualquier campo además de `observaciones` — es "solo
  `observaciones`" del Cambio 10, aplicado a todos los campos.

## Medición
| Diferencia | Gravedad | Origen | Cómo se encontró |
|---|---|---|---|
| `hc_agregar_entrada`: variable `x` y alias `x` de `jsonb_array_elements` → "column reference x is ambiguous" en toda llamada | grave | error de lectura (constructor) | Validar vuelta 1 |
| Comentario de verificación final de `esquema-base.sql` sin la consulta de la matriz | menor | error de lectura | Validar vuelta 1 |

Vuelta 2 (15/11): Codex renombró el alias a `pz(valor)` y otro alias `p` → `pr` en el bloque de permisos; sumó la matriz al final de `esquema-base.sql`. Claude revisó el cambio: la parte 9 es igual a la migración salvo el encabezado y el registro del hash. Hash nuevo `dc5f7aa5…c69f`. Coincide.
