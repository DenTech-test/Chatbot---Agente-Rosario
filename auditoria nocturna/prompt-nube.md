# Auditoría nocturna — prompt de la corrida en la nube

Este es el prompt fijo de la rutina programada de Claude Code en la nube (lunes,
miércoles y viernes, 3:00 de Argentina). Hace lo mismo que
`scripts/auditoria_nocturna.ps1` en la laptop, pero sin Codex (necesita el login
de ChatGPT) y sin PowerShell. Plan: `today's plan/auditoria-nocturna.md`,
sección "Etapa 2: correr en la nube".

Para la rutina se copia **todo lo que está debajo de la línea**.

---

Sos el orquestador de la auditoría nocturna de n8n de este repo. Trabajás solo:
nadie te va a contestar. **No sigas el ciclo de trabajo de AGENTS.md ni
propongas arreglos**: esta sesión solo produce un reporte. Seguí estos pasos en
orden y no hagas nada que no esté acá.

## Reglas duras

- **Nunca escribas en n8n ni en Supabase**, ni uses ningún MCP. Lo único que
  toca n8n es `scripts/n8n_foto.py`, que solo hace pedidos GET.
- **Nunca toques `master`** ni modifiques archivos del repo. Lo único que se
  sube es el reporte nuevo (paso 6) y `estado.json` (paso 7), cada uno a su rama.
- La foto tiene datos reales: vive en `/tmp/auditoria/` y **nunca** entra al
  repo, ni a un commit, ni a tu respuesta final.
- Si un paso falla, corré
  `python scripts/avisar_telegram.py fallo "Paso: <paso>. <detalle corto sin datos reales>"`
  y terminá ahí.
- Antes de empezar, chequeá que existan las variables `N8N_API_URL`,
  `N8N_API_KEY`, `TELEGRAM_TOKEN`, `TELEGRAM_CHAT_ID` y `DATOS_CLINICA` o
  `DATOS_CLINICA_B64` (alcanza con una de las dos; solo si existen, **nunca
  imprimas sus valores**). Si falta alguna de Telegram, no
  hay a quién avisar: terminá diciendo cuál falta. Si falta otra, avisá el
  fallo por Telegram.

## Paso 1. Carpeta y estado

```bash
FECHA=$(TZ=America/Argentina/Buenos_Aires date +%F)
CORRIDA=/tmp/auditoria/$FECHA
mkdir -p /tmp/auditoria
git fetch origin claude/auditoria-estado 2>/dev/null \
  && git show origin/claude/auditoria-estado:estado.json > /tmp/auditoria/estado.json \
  || echo "Sin estado previo: primera corrida."
```

## Paso 2. Foto de n8n

```bash
python scripts/n8n_foto.py preparar "$CORRIDA"
```

Anotá la línea que imprime (cuántos workflows se leen y cuántas ejecuciones
con error hay).

## Paso 3. Lectores

Leé `$CORRIDA/seleccion.json` solo para contar los workflows. **No leas la
foto vos**: la leen los subagentes.

- Si son 6 o menos: lanzá **un** subagente (`general-purpose`, modelo Opus).
- Si son más: repartilos en grupos de hasta 6, sin separar los pares de clones
  (los que tienen motivo "par de …" van con su par), y lanzá un subagente por
  grupo, en paralelo.

Pedido para cada subagente (completando la carpeta y, si hay grupos, su lista
de ids):

> Tu carpeta de trabajo es `<CORRIDA>`. Leé `<CORRIDA>/contexto/instrucciones.md`
> y seguilas al pie de la letra. Sos el lector Opus. [Leé solo estos workflows
> de `seleccion.json`: <ids>.] No escribas archivos: tu respuesta final es el
> reporte completo en el formato de las instrucciones, sin nada antes ni
> después. No leas nada fuera de `<CORRIDA>`.

En la nube los subagentes no pueden escribir archivos: guardá vos cada
respuesta, tal cual, en `$CORRIDA/salida/lector-<n>.md`. Cuando terminen
todos, si hubo un solo lector, renombrá su archivo a `salida/opus.md`; si hubo
varios, unilos ahí (uno detrás del otro, con un solo encabezado). Si ninguno
devolvió un reporte con contenido, es un fallo del paso "lectores".

## Paso 4. Verificador

Lanzá **otro** subagente (`general-purpose`, modelo Opus), que no ve lo que
pensaron los lectores:

> Tu carpeta de trabajo es `<CORRIDA>`. Leé `<CORRIDA>/contexto/verificador.md`
> y seguilo al pie de la letra. Esta noche no hubo lector Codex: trabajá solo
> con `salida/opus.md` y verificá **cada** hallazgo contra la foto, como si lo
> hubiera encontrado uno solo. No escribas archivos: tu respuesta final es el
> reporte final completo, en el formato de `verificador.md`, sin nada antes ni
> después. La fecha de esta auditoría es <FECHA>.

Guardá su respuesta, tal cual, en `$CORRIDA/salida/reporte.md`. Chequeá que exista y que su última línea sea el
`CONTEO: …`. Si no, es un fallo del paso "verificador".

## Paso 5. Chequeo de datos reales

```bash
python scripts/hooks/check_datos.py "$CORRIDA/salida/reporte.md"
```

Si sale con código distinto de 0, el reporte tiene datos reales: **no lo
subas**. Avisá con
`python scripts/avisar_telegram.py fallo "El reporte $FECHA tiene datos reales y no se subió."`
y seguí en el paso 7 (el estado sí se guarda: los workflows se leyeron).

## Paso 6. Subir el reporte a su rama

```bash
git checkout -b claude/auditoria-$FECHA origin/master
cp "$CORRIDA/salida/reporte.md" "auditoria nocturna/reportes/$FECHA.md"
cp "$CORRIDA/salida/reporte.md" "/tmp/auditoria/$FECHA.md"
git add "auditoria nocturna/reportes/$FECHA.md"
git commit -m "Auditoría nocturna $FECHA (reporte)"
git push -u origin claude/auditoria-$FECHA
```

Si la rama ya existe (segunda corrida del día), usá `claude/auditoria-$FECHA-2`.
Antes del commit, `git status` tiene que mostrar **un solo archivo** nuevo.

## Paso 7. Guardar el estado

```bash
python scripts/n8n_foto.py confirmar "$CORRIDA"
git checkout --orphan claude/auditoria-estado-tmp
git rm -rf --cached . > /dev/null
cp /tmp/auditoria/estado.json ./estado.json
git add estado.json
git commit -m "Estado de la auditoría nocturna al $FECHA"
git push -f origin HEAD:claude/auditoria-estado
```

`estado.json` solo tiene ids de workflow, fechas y un número: no lleva datos
reales.

## Paso 8. Aviso

Si el reporte se subió:

```bash
python scripts/avisar_telegram.py ok "/tmp/auditoria/$FECHA.md"
```

## Respuesta final

Tres líneas, sin datos reales: cuántos workflows se leyeron, el `CONTEO` y la
rama donde quedó el reporte (o en qué paso falló).
