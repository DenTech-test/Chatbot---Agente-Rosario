# Cómo documentar bien un workflow

Sale de las 3 auditorías de la documentación inicial (2026-09-24/25). Aplica a
cualquier nota nueva o actualización en `nodos/<grupo>/<workflow>/`. Se lee
cada vez que se escribe o actualiza una nota de nodo (paso 6 del flujo de
feature nueva, paso 5 del de debugging, lotes de documentación). Estaba en
AGENTS.md hasta el 2026-09-28; salió de ahí para no cargarlo en cada sesión.

- **Leer n8n, no los planes**: todo dato sale de `n8n_get_workflow`. Si no
  está en n8n, se escribe `⚠️ a confirmar con Dueño` y se agrega la fila en el
  node-list. Nunca se completa un campo de memoria.
- **Copiar completo**: queries, código y expresiones se copian literales, sin
  `...` ni `/* … */`. Cada `$fromAI` va con sus 3 argumentos, en bloque de
  código. El `description` de cada tool también se copia.
- **Conexiones una por una** (origen → destino, con índice de salida), nunca
  por total: en una auditoría, el total dio 35/35 con una conexión equivocada.
- **0 filas**: en cada Postgres o `Execute Workflow` seguido de un If, mirar
  `alwaysOutputData`. Si no está, la nota dice que con 0 filas el flujo se corta
  ahí (el If no corre) y, si es un sub-workflow, que no responde.
- **Datos de la clínica**: solo marcadores (AGENTS.md, sección "Datos de la
  clínica"), **nunca el valor real al lado del marcador**. Antes del commit,
  un grep con los valores de `config/datos-clinica.local.md` sobre lo escrito,
  porque el hook no detecta un valor partido entre dos líneas.
- **Comparar con otro workflow**: si una nota dice "el X usa otra
  credencial/otro modelo", verificarlo en n8n, nunca en `Archivo/`.
- **Numeración corrida** (`01`…`NN`, sin huecos) y solo citas a archivos del
  repo.
- **Problemas del sistema** que aparezcan al documentar (no de la
  documentación) no se arreglan en la nota: se anotan en "A confirmar" y se
  avisan a Dueño.
- **Si se borra o renombra una sección o un archivo** (de AGENTS.md o de la
  documentación), buscar con grep quién lo nombra y actualizarlo en el mismo
  commit.
