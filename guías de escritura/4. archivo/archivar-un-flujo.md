# Archivar un flujo

Se lee solo cuando Dueño dice explícitamente que quiere archivar el flujo
activo (porque ya está terminado y va a empezar otro). Estaba en AGENTS.md
hasta el 2026-09-28; salió de ahí para no cargarlo en cada sesión.

1. Crear `Archivo/<nombre-del-flujo>/` (nombre en español, tal como se lo
   conoce en conversación, ej. `Archivo/recepción de mensajes/`). Si esta
   carpeta ya existe porque tiene planes archivados de tareas previas (ver
   paso 7 del "Flujo de trabajo" de AGENTS.md, carpeta `planes/`), no se crea
   de nuevo — se reutiliza la misma y se le agrega el resto al lado de
   `planes/`, sin tocarla.
2. Copiar adentro, aplanado (sin las carpetas contenedoras top-level), el
   contenido de ese flujo puntual (los demás flujos activos en paralelo no
   se tocan):
   - `flows/<nombre-del-flujo>/` → `Archivo/<nombre-del-flujo>/flow.json`
   - `nodos/<grupo>/<workflow>/` → `Archivo/<workflow>/nodes/` (con `git mv`)
   - `index/<grupo>/<workflow>.md` (si existe) → `Archivo/<workflow>/index.md`
   - La fila del workflow en `project status/node-list-sistema.md` se marca
     "archivado → `Archivo/<workflow>/`" (no se borra)
   - **Si `flows/<nombre-del-flujo>/` tiene más de un export JSON** (exports
     acumulados con número entre paréntesis, ej. `Cerebro del agente(4).json`,
     `(6).json`, `(7).json`): copiar **todos**, tal cual, sin renombrar a un
     único `flow.json` ni borrar ninguno — quedan conservados como historial
     de versiones dentro de `Archivo/<nombre-del-flujo>/`. El de número más
     alto es siempre el más reciente/vigente, salvo que el propio `index.md`
     ya documente explícitamente otra fuente de verdad (ej. "Recepción
     anterior" vs "Recepción de mensajes", que son diseños distintos, no
     versiones numeradas del mismo). Dejar esa aclaración en la línea "Fuente
     de verdad" del `index.md` copiado.
3. Una vez confirmada la copia, borrar `flows/<nombre-del-flujo>/` si existe,
   y sacar el workflow de `index/<grupo>/_grupo.md` y de `index/_sistema.md`.
4. Confirmarle a Dueño qué se archivó y dónde quedó, antes de dar la tarea
   por cerrada.

Plantilla fija de `Archivo/<nombre-del-flujo>/` (igual para todos los flujos
archivados):

```
Archivo/<nombre-del-flujo>/
  flow.json
  index.md
  node-list.md
  nodes/
    (una nota por nodo, plantilla de guías de escritura/1. nodes/readme-nodes-2.md)
  planes/
    (un plan archivado por tarea completada, AAAA-MM-DD.md — puede existir
    desde antes de archivar el flujo completo, ver paso 7 del "Flujo de
    trabajo" de AGENTS.md)
```
