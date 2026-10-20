"""Últimas ejecuciones de n8n, en JSON. Solo hace pedidos GET a la API de n8n.

Uso:
  python scripts/n8n_ejecuciones.py                     las últimas 20
  python scripts/n8n_ejecuciones.py --limite 50
  python scripts/n8n_ejecuciones.py --desde 2026-10-10T22:00:00Z   las empezadas desde esa hora (tope 200)
  python scripts/n8n_ejecuciones.py --limite 1 --workflow-nombre "Cerebro del agente"   solo las de ese workflow

Lo usan los mods `ejecuciones-n8n` (panel y `/revisa`) y `tablero-modelos`
(reloj del caché), plan `plan-mods.md`.
Solo metadatos (id, workflow, estado, horas): nunca los datos de la ejecución.
La URL y la llave salen de `~/.claude.json` como en `n8n_foto.py`. Los nombres
de los workflows se guardan una hora en la carpeta temporal del sistema
(fuera del repo).
"""
import datetime as dt
import json
import pathlib
import sys
import tempfile

from n8n_foto import credenciales, get, paginado

CACHE_NOMBRES = pathlib.Path(tempfile.gettempdir()) / "n8n_nombres_workflows.json"
VIGENCIA_NOMBRES = 3600
TOPE_DESDE = 200


def fecha(texto):
    return dt.datetime.fromisoformat(texto.replace("Z", "+00:00"))


def local(momento, formato):
    """Hora local; antepone el día (dd/mm) si no es de hoy, para no mezclar días."""
    momento = momento.astimezone()
    if momento.date() != dt.datetime.now().astimezone().date():
        formato = "%d/%m " + formato
    return momento.strftime(formato)


def nombres(base, llave, ids):
    try:
        cache = json.loads(CACHE_NOMBRES.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        cache = {"hora": 0, "nombres": {}}
    vieja = dt.datetime.now().timestamp() - cache["hora"] > VIGENCIA_NOMBRES
    if vieja or any(i not in cache["nombres"] for i in ids):
        cache = {
            "hora": dt.datetime.now().timestamp(),
            "nombres": {w["id"]: w["name"] for w in paginado(base, llave, "workflows", excludePinnedData="true")},
        }
        try:
            CACHE_NOMBRES.write_text(json.dumps(cache, ensure_ascii=False), encoding="utf-8")
        except OSError:
            pass
    return cache["nombres"]


def ejecuciones(base, llave, limite, desde, filtro):
    if desde is None:
        return get(base, llave, "executions", limit=limite, **filtro).get("data", [])
    lista = []
    for e in paginado(base, llave, "executions", **filtro):
        if not e.get("startedAt") or fecha(e["startedAt"]) < desde or len(lista) >= TOPE_DESDE:
            break
        lista.append(e)
    return lista


def main(args):
    limite, desde, workflow = 20, None, None
    while args:
        clave = args.pop(0)
        if clave == "--limite":
            limite = int(args.pop(0))
        elif clave == "--desde":
            desde = fecha(args.pop(0))
        elif clave == "--workflow-nombre":
            workflow = args.pop(0)
        else:
            sys.exit(f"Argumento desconocido: {clave}")
    base, llave = credenciales()
    filtro = {}
    if workflow is not None:
        ids = [i for i, n in nombres(base, llave, set()).items() if n == workflow]
        if not ids:
            sys.exit(f"No hay un workflow llamado {workflow!r}")
        filtro["workflowId"] = ids[0]
    lista = ejecuciones(base, llave, limite, desde, filtro)
    nombre = nombres(base, llave, {e["workflowId"] for e in lista})
    print(json.dumps({
        "ahora": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"),
        "desde_hora": local(desde, "%H:%M") if desde else None,
        "ejecuciones": [
            {
                "id": str(e["id"]),
                "workflowId": e["workflowId"],
                "workflow": nombre.get(e["workflowId"], e["workflowId"]),
                "estado": e.get("status") or ("success" if e.get("finished") else "unknown"),
                "modo": e.get("mode"),
                "inicio": e.get("startedAt"),
                "fin": e.get("stoppedAt"),
                "hora": local(fecha(e["startedAt"]), "%H:%M:%S") if e.get("startedAt") else "",
            }
            for e in lista
        ],
    }, ensure_ascii=False))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main(sys.argv[1:])
