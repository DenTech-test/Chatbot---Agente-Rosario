# Proceso de investigación — 2026-10-25

### Contexto
- `today's plan/ideas-de-reuniones.md`, tema 22 y orden del cubo 2.
- `today's plan/pase-a-produccion.md`, decisiones 1 (puertas y señales), 6 y 7.
- `today's plan/manual-instalacion.md`, Parte 0 (piezas 0.3 y 0.5), 2.5, 2.6,
  "Mantenimiento" y "Señales para volver atrás".
- `estrategia-entornos-dev-prod.md`, §5 "Cuándo cambiar de método".
- `scripts/exportar_workflows.py` (docstring y funciones), `scripts/n8n_foto.py`
  (de dónde salen URL y llave de n8n), `scripts/db.py` (conexión de
  `claude_pruebas`, que no puede hacer DDL: por eso el script de migraciones
  usa la conexión del dueño de cada base).

### 4. Workflows por la API de n8n
- Context7, `/n8n-io/n8n-docs`:
  - "All edits remain in draft until published"
    (`build/understand-workflows/save-and-publish-workflows.md`).
  - Scopes de la API pública: `workflow:update` y `workflow:activate`, "also
    referred to as publish/unpublish (`/workflows/{id}/activate`)"
    (`connect/n8n-api/authentication.md`). No hay endpoint para ejecutar.
- Que `POST /workflows` no respete un ID elegido: conocido, no verificado en
  esta instancia. ⚠ Comprobarlo en el simulacro; si sí lo respeta, los
  workflows nuevos también van por API.

### 5. Migraciones
- Patrón "expand/contract" (agregar, migrar, sacar): estándar para cambios de
  esquema sin cortar el servicio.
- Hoy las migraciones se aplican con `apply_migration` del conector de
  claude.ai con OK de Dueño (memoria "migraciones con permiso"); el script no
  reemplaza ese permiso, lo pide igual.

### Revisión de Codex (25/10, `gpt-6.1-sol`, `high`, solo lectura, sin MCP de n8n)

23 hallazgos, todos incorporados al plan (el número entre paréntesis es la
decisión o el cambio donde quedó):
1. Versión no reconstruible → paquete congelado con manifiesto y hashes (1).
2. `exportar_workflows.py` tiene todo en `main()` → separar funciones (cambio 4).
3. Faltantes de reemplazo solo avisan → error antes de escribir (3).
4. `armar-prompt.py` usa ficha fija y todo el `.md` → `--ficha`, solo el cuerpo y `prompts.json` (3, cambio 4).
5. Idioma no es solo el prompt → clínicas PT fuera hasta el interruptor (Alcance).
6. Ejemplo de migración no sincroniza escrituras → trigger de copia, `saca` solo con todas al día, límite de vuelta atrás (5).
7. Canario llegaba después de migrar a todas → la versión entera primero en ensayo (6).
8. Estados parciales → atómico por migración, pasos registrados, reanudar releyendo (5, 7).
9. `n8n_app` tiene `BYPASSRLS` y escritura → revocar y solo `select` (11, cambio 1).
10. Arranque del registro → `esquema-base.sql` registra todas con hash; `0001` idempotente con fila `inicial` (cambios 1-2).
11. Respaldos que se pisan → carpeta por clínica y versión, sin sobrescribir (7).
12. Borrador vs publicado → se compara lo publicado; borrador pendiente frena (2).
13. Campos del `PUT` → lista cerrada; `staticData` nunca (2).
14. Workflows retirados → lista explícita, apagar y archivar (4).
15. Orden con `errorWorkflow` y entradas al final; credenciales validadas antes (4).
16. Apagados y webhooks → tabla de recetas por estado (4).
17. Concurrencia → chequeo completo previo, candado, `updatedAt` antes de cada `PUT`, 429 con relectura (7).
18. Espera del canario no forzada → el script la hace cumplir; `--urgencia` registrada (6).
19. Control diario → objetivo, último `ok` y último intento por separado (8).
20. Horario de atención ≠ sin actividad → ventana nocturna, sin ejecuciones ni buffer, compatibilidad de sub-workflows (6).
21. Pruebas ciegas (ZZ excluidos, origen = destino, `probar.py` fijo) → V1-V14 con destinos separados y `probar.py --clinica`.
22. Falta regresión → `casos.md` completo y críticos 2-3 veces en ensayo (V13, V14).
23. Contradicciones (urgencia, permisos, mapa, hipótesis de la API) → 10, 11, 12 y Contexto.

### 13. DEV antes de la salida
- Pregunta de Dueño (25/10): no quiere que la clínica real sufra cambios
  mientras se construyen los scripts. Respuesta: lo que la protege es DEV +
  ensayo, no los scripts; DEV ya era requisito en `pase-a-produccion.md`
  decisión 7 y se había postergado (memoria "estrategia entornos DEV/PROD":
  diferido desde el 05/09). Dueño acepta correr la salida si hace falta.

### Alternativas descartadas
- **Valores de clínica en la base o en variables del contenedor** (en vez de
  la ficha): más limpio, pero toca decenas de nodos antes de la salida.
- **Mandar solo los workflows tocados en la versión**: si una clínica se
  saltea una versión queda desfasada sin aviso; comparar contra cómo debería
  quedar lo evita.
- **Git de n8n ("Environments")**: es de la edición paga (ya descartado en
  `estrategia-entornos-dev-prod.md`).
