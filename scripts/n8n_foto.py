"""Foto de n8n para la auditoría nocturna. Solo hace pedidos GET a la API de n8n.

Uso:
  python scripts/n8n_foto.py preparar <carpeta_corrida>   baja la foto, elige qué se lee y arma el contexto
  python scripts/n8n_foto.py confirmar <carpeta_corrida>  marca como auditado lo elegido (al terminar bien)

La URL y la llave de n8n salen de las variables de entorno N8N_API_URL y
N8N_API_KEY (en la nube) o, si no están, de la misma config que usa el MCP
n8n-mcp (~/.claude.json, proyecto actual → mcpServers → n8n-mcp → env); no se copian.
La foto tiene datos reales: vive fuera del repo (ver auditoria_nocturna.ps1).
Plan: today's plan/auditoria-nocturna.md.
"""
import datetime as dt
import json
import os
import pathlib
import shutil
import sys
import urllib.parse
import urllib.request

RAIZ = pathlib.Path(__file__).resolve().parents[1]
AUDITORIA = RAIZ / "auditoria nocturna"
ROTACION_POR_NOCHE = 4
HORAS_EJECUCIONES = 72
MAX_DETALLE_ERRORES = 20
SUFIJOS_CLON = (" (dentista)", " (renegociación)")
CONTEXTO_FIJO = [
    AUDITORIA / "instrucciones.md",
    AUDITORIA / "patrones.md",
    AUDITORIA / "verificador.md",
    RAIZ / "today's plan" / "hallazgos-documentacion.md",
    RAIZ / "today's plan" / "hallazgos-auditoria-final.md",
    RAIZ / "index" / "_sistema.md",
]


def credenciales():
    # En la nube no hay ~/.claude.json: las variables de entorno tienen prioridad.
    if os.environ.get("N8N_API_URL") and os.environ.get("N8N_API_KEY"):
        return os.environ["N8N_API_URL"].rstrip("/"), os.environ["N8N_API_KEY"]
    archivo = pathlib.Path.home() / ".claude.json"
    if not archivo.exists():
        sys.exit("Faltan N8N_API_URL y N8N_API_KEY (variables de entorno o n8n-mcp en ~/.claude.json).")
    config = json.loads(archivo.read_text(encoding="utf-8"))
    for ruta, proyecto in config.get("projects", {}).items():
        if pathlib.Path(ruta).resolve() == RAIZ:
            env = proyecto.get("mcpServers", {}).get("n8n-mcp", {}).get("env", {})
            if env.get("N8N_API_URL") and env.get("N8N_API_KEY"):
                return env["N8N_API_URL"].rstrip("/"), env["N8N_API_KEY"]
    sys.exit("No encontré N8N_API_URL / N8N_API_KEY de n8n-mcp en ~/.claude.json para este proyecto.")


def get(base, llave, ruta, **params):
    url = f"{base}/api/v1/{ruta}"
    if params:
        url += "?" + urllib.parse.urlencode(params)
    pedido = urllib.request.Request(url, method="GET", headers={"X-N8N-API-KEY": llave, "Accept": "application/json"})
    with urllib.request.urlopen(pedido, timeout=60) as r:
        return json.loads(r.read().decode("utf-8"))


def paginado(base, llave, ruta, **params):
    cursor = None
    while True:
        extra = {"cursor": cursor} if cursor else {}
        pagina = get(base, llave, ruta, limit=100, **params, **extra)
        yield from pagina.get("data", [])
        cursor = pagina.get("nextCursor")
        if not cursor:
            return


def nombre_base(nombre):
    for sufijo in SUFIJOS_CLON:
        if nombre.endswith(sufijo):
            return nombre[: -len(sufijo)]
    return nombre


def carpeta_notas(nombre):
    for grupo in sorted((RAIZ / "nodos").iterdir()):
        carpeta = grupo / nombre
        if carpeta.is_dir():
            return carpeta
    return None


def elegir(lista, estado):
    auditado = estado.get("auditado", {})
    cambiados = [w for w in lista if auditado.get(w["id"]) != w["updatedAt"]]
    primera_vez = not auditado
    if primera_vez:
        # Sin historial: todo figura como cambiado; se arranca por la rotación.
        cambiados = []
    elegidos = {w["id"]: "cambió desde la última auditoría" for w in cambiados}

    orden = sorted((w for w in lista if w["id"] not in elegidos), key=lambda w: w["name"])
    puntero = estado.get("puntero", 0) % max(len(orden), 1)
    rotados = (orden[puntero:] + orden[:puntero])[:ROTACION_POR_NOCHE]
    for w in rotados:
        elegidos[w["id"]] = "rotación (sin cambios)"

    # Clones: si se lee uno, se lee también su par para compararlos.
    por_base = {}
    for w in lista:
        por_base.setdefault(nombre_base(w["name"]), []).append(w)
    for wid in list(elegidos):
        nombre = next(w["name"] for w in lista if w["id"] == wid)
        for par in por_base[nombre_base(nombre)]:
            elegidos.setdefault(par["id"], f"par de '{nombre}' (para comparar clones)")
    return elegidos, (puntero + len(rotados)) % max(len(orden), 1)


def preparar(corrida):
    base, llave = credenciales()
    foto = corrida / "foto"
    contexto = corrida / "contexto"
    for carpeta in (foto / "workflows", contexto / "notas", corrida / "salida"):
        carpeta.mkdir(parents=True, exist_ok=True)

    # Solo los workflows del bot: los que tienen carpeta en nodos/. El resto de
    # la instancia (pruebas, otros proyectos) queda afuera.
    todos = [w for w in paginado(base, llave, "workflows", excludePinnedData="true") if not w.get("isArchived")]
    lista = [
        {"id": w["id"], "name": w["name"], "updatedAt": w["updatedAt"], "active": w.get("active", False)}
        for w in todos if carpeta_notas(w["name"])
    ]
    (foto / "lista.json").write_text(json.dumps(lista, ensure_ascii=False, indent=1), encoding="utf-8")

    estado_ruta = corrida.parent / "estado.json"
    estado = json.loads(estado_ruta.read_text(encoding="utf-8")) if estado_ruta.exists() else {}
    elegidos, puntero_nuevo = elegir(lista, estado)

    seleccion = []
    for wid, motivo in elegidos.items():
        wf = get(base, llave, f"workflows/{wid}", excludePinnedData="true")
        (foto / "workflows" / f"{wid}.json").write_text(json.dumps(wf, ensure_ascii=False, indent=1), encoding="utf-8")
        notas = carpeta_notas(wf["name"])
        if notas:
            shutil.copytree(notas, contexto / "notas" / notas.parent.name / notas.name, dirs_exist_ok=True)
            indice = RAIZ / "index" / notas.parent.name / f"{notas.name}.md"
            if indice.exists():
                (contexto / "notas" / notas.parent.name / notas.name / "_index.md").write_bytes(indice.read_bytes())
        seleccion.append({"id": wid, "name": wf["name"], "updatedAt": wf["updatedAt"], "motivo": motivo,
                          "notas": f"contexto/notas/{notas.parent.name}/{notas.name}" if notas else None})

    nombres = {w["id"]: w["name"] for w in lista}
    desde = dt.datetime.now(dt.timezone.utc) - dt.timedelta(hours=HORAS_EJECUCIONES)
    errores = []
    for e in paginado(base, llave, "executions", status="error"):
        inicio = dt.datetime.fromisoformat(e["startedAt"].replace("Z", "+00:00"))
        if inicio < desde:
            break
        errores.append({"id": e["id"], "workflowId": e.get("workflowId"), "workflow": nombres.get(e.get("workflowId")),
                        "startedAt": e["startedAt"], "mode": e.get("mode")})
    for e in errores[:MAX_DETALLE_ERRORES]:
        detalle = get(base, llave, f"executions/{e['id']}", includeData="true").get("data", {}).get("resultData", {})
        error = detalle.get("error") or {}
        e["ultimoNodo"] = detalle.get("lastNodeExecuted")
        e["error"] = {k: error.get(k) for k in ("message", "description", "node") if error.get(k)}
        if isinstance(e["error"].get("node"), dict):
            e["error"]["node"] = e["error"]["node"].get("name")
    (foto / "ejecuciones-error.json").write_text(json.dumps(errores, ensure_ascii=False, indent=1), encoding="utf-8")

    for archivo in CONTEXTO_FIJO:
        shutil.copy2(archivo, contexto / archivo.name)
    pendiente = {"seleccion": seleccion, "puntero": puntero_nuevo,
                 "todos": {w["id"]: w["updatedAt"] for w in lista}}
    (corrida / "seleccion.json").write_text(json.dumps(pendiente, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{len(lista)} workflows del bot ({len(todos) - len(lista)} de la instancia quedan afuera); se leen {len(seleccion)}; {len(errores)} ejecuciones con error en {HORAS_EJECUCIONES} h.")


def confirmar(corrida):
    estado_ruta = corrida.parent / "estado.json"
    estado = json.loads(estado_ruta.read_text(encoding="utf-8")) if estado_ruta.exists() else {}
    pendiente = json.loads((corrida / "seleccion.json").read_text(encoding="utf-8"))
    auditado = estado.get("auditado", {})
    if not auditado:
        # Primera corrida: lo que hay hoy queda como punto de partida.
        auditado = dict(pendiente["todos"])
    for w in pendiente["seleccion"]:
        auditado[w["id"]] = w["updatedAt"]
    estado.update({"auditado": auditado, "puntero": pendiente["puntero"], "ultima": corrida.name})
    estado_ruta.write_text(json.dumps(estado, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"Estado actualizado ({len(pendiente['seleccion'])} workflows marcados como auditados).")


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in ("preparar", "confirmar"):
        sys.exit(__doc__)
    carpeta = pathlib.Path(sys.argv[2]).resolve()
    preparar(carpeta) if sys.argv[1] == "preparar" else confirmar(carpeta)
