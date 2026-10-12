"""Exporta los workflows del sistema para instalarlos en otra instancia (pieza 0.3).

Uso:
  python scripts/exportar_workflows.py                          paquete con los valores de esta instancia
  python scripts/exportar_workflows.py --destino <ficha.md>     paquete con los valores de otra clínica

Qué hace:
  - Toma la lista de workflows de la tabla de project status/node-list-sistema.md
    (columna ID): los flujos viejos y de prueba no entran.
  - De cada uno exporta la versión **publicada** (no el borrador). Si no tiene
    versión publicada (crons apagados), exporta el borrador y lo avisa.
  - Conserva los IDs (los Execute Workflow y el errorWorkflow siguen apuntando
    bien) y deja afuera pinData, staticData, tags y datos de la instancia.
  - Con --destino, reemplaza cada valor de config/datos-clinica.local.md por el
    del mismo marcador en la ficha de destino (solo si los dos están completos).
  - Escribe un archivo por workflow en exportes-n8n/<AAAA-MM-DD-HHMM>/ (fuera de
    git: tiene datos reales) y un _informe.md con lo que hay que revisar.

Se importa con: n8n import:workflow --separate --input=<carpeta>
Solo hace pedidos GET. Manual: today's plan/manual-instalacion.md, pasos 2.6 y Parte 0.
"""
import argparse
import datetime as dt
import json
import pathlib
import re
import sys

from n8n_foto import RAIZ, credenciales, get

sys.path.insert(0, str(RAIZ / "scripts" / "hooks"))
from check_datos import EXCEPCIONES  # nombres de recursos de n8n que no se tocan  # noqa: E402

LISTA = RAIZ / "project status" / "node-list-sistema.md"
FICHA_ORIGEN = RAIZ / "config" / "datos-clinica.local.md"
PLANTILLA_CREDENCIALES = RAIZ / "config" / "credenciales-plantilla.json"
CARPETA = RAIZ / "exportes-n8n"
CUENTA_CHATWOOT = "Cuenta de Chatwoot (id)"
TIPO_EJECUTAR ="n8n-nodes-base.executeWorkflow"
TIPO_HERRAMIENTA = "@n8n/n8n-nodes-langchain.toolWorkflow"


def ids_del_sistema():
    ids = []
    for linea in LISTA.read_text(encoding="utf-8").splitlines():
        celdas = [c.strip() for c in linea.split("|")]
        if len(celdas) > 4 and re.fullmatch(r"`\d-[^`]+`", celdas[1]):
            m = re.fullmatch(r"`([A-Za-z0-9]{16})`", celdas[3])
            if m:
                ids.append(m.group(1))
    return ids


def leer_ficha(ruta):
    """Marcador (primera columna, tal cual) → valor (segunda columna, sin backticks)."""
    ficha = {}
    for linea in pathlib.Path(ruta).read_text(encoding="utf-8").splitlines():
        celdas = [c.strip() for c in linea.split("|")]
        if len(celdas) > 3 and celdas[2].startswith("`") and celdas[2].endswith("`"):
            ficha.setdefault(celdas[1], celdas[2].strip("`"))
    return ficha


def sin_excepciones(texto):
    """Tapa los nombres de recursos de n8n ("Agente rosario"…) para no reemplazarlos ni marcarlos."""
    tapados = []

    def tapar(m):
        tapados.append(m.group(0))
        return f"\uE000{len(tapados) - 1}\uE000"

    return re.sub("|".join(EXCEPCIONES), tapar, texto), tapados


def destapar(texto, tapados):
    return re.sub(r"\uE000(\d+)\uE000", lambda m: tapados[int(m.group(1))], texto)


def paquete(wf):
    publicado = wf.get("activeVersion")
    fuente = publicado if isinstance(publicado, dict) and publicado.get("nodes") else wf
    settings = {k: v for k, v in (wf.get("settings") or {}).items() if k != "availableInMCP"}
    return {
        "id": wf["id"],
        "name": wf["name"],
        "nodes": fuente["nodes"],
        "connections": fuente["connections"],
        "settings": settings,
        "staticData": None,
        "pinData": {},
        "meta": wf.get("meta") or {},
        "active": bool(wf.get("active")),
        "tags": [],
    }, fuente is wf


def referencias(wf):
    """IDs de otros workflows que este llama (Execute Workflow, tools y errorWorkflow)."""
    refs = set()
    for nodo in wf["nodes"]:
        if nodo["type"] in (TIPO_EJECUTAR, TIPO_HERRAMIENTA):
            valor = nodo.get("parameters", {}).get("workflowId")
            if isinstance(valor, dict):
                valor = valor.get("value")
            if isinstance(valor, str) and re.fullmatch(r"[A-Za-z0-9]{16}", valor):
                refs.add(valor)
    error_wf = wf["settings"].get("errorWorkflow")
    if error_wf:
        refs.add(error_wf)
    return refs


def main():
    for flujo in (sys.stdout, sys.stderr):
        flujo.reconfigure(encoding="utf-8")
    args = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    args.add_argument("--destino", help="ficha de la clínica de destino (mismo formato que datos-clinica.example.md)")
    args = args.parse_args()

    origen = leer_ficha(FICHA_ORIGEN) if FICHA_ORIGEN.exists() else {}
    if not origen:
        print("Aviso: no está config/datos-clinica.local.md; el informe no puede marcar valores de esta clínica.")
    reemplazos, sin_destino = {}, []
    if args.destino:
        destino = leer_ficha(args.destino)
        for marcador, valor in origen.items():
            # Los valores cortos (la cuenta de Chatwoot, la base de Redis…) pisarían
            # números sueltos de cualquier nodo: no se reemplazan en todo el texto.
            if len(valor) < 4 or marcador == CUENTA_CHATWOOT:
                continue
            if destino.get(marcador):
                reemplazos[valor] = destino[marcador]
            else:
                sin_destino.append(marcador)
        cuenta_origen, cuenta_destino = origen.get(CUENTA_CHATWOOT), destino.get(CUENTA_CHATWOOT)
        if cuenta_origen and cuenta_destino:
            reemplazos[f"/accounts/{cuenta_origen}/"] = f"/accounts/{cuenta_destino}/"
    reales = {v: m for m, v in origen.items() if v and len(v) >= 4}
    credenciales_plantilla = {c["id"] for c in json.loads(PLANTILLA_CREDENCIALES.read_text(encoding="utf-8"))}

    base, llave = credenciales()
    ids = ids_del_sistema()
    salida = CARPETA / dt.datetime.now().strftime("%Y-%m-%d-%H%M")
    salida.mkdir(parents=True, exist_ok=True)

    exportados, borradores, quedan, credenciales_faltantes, cuentas = {}, [], [], set(), set()
    for id_wf in ids:
        wf, es_borrador = paquete(get(base, llave, f"workflows/{id_wf}"))
        texto, tapados = sin_excepciones(json.dumps(wf, ensure_ascii=False, indent=2))
        for viejo, nuevo in sorted(reemplazos.items(), key=lambda x: -len(x[0])):
            texto = texto.replace(viejo, nuevo)
        texto = destapar(texto, tapados)
        wf = json.loads(texto)
        exportados[id_wf] = wf
        if es_borrador:
            borradores.append(wf["name"])
        for nodo in wf["nodes"]:
            crudo = json.dumps(nodo, ensure_ascii=False)
            cuentas.update(re.findall(r"/accounts/(\d+)/", crudo))
            crudo = sin_excepciones(crudo)[0]
            for valor, marcador in reales.items():
                if valor in crudo and valor not in reemplazos.values():
                    quedan.append((wf["name"], nodo["name"], marcador))
            for c in (nodo.get("credentials") or {}).values():
                if c.get("id") not in credenciales_plantilla:
                    credenciales_faltantes.add((wf["name"], nodo["name"], c.get("name"), c.get("id")))
        (salida / f"{id_wf}.json").write_text(texto, encoding="utf-8")
        print(f"{id_wf}  {wf['name']}{'  (BORRADOR: sin versión publicada)' if es_borrador else ''}")

    faltan_refs = sorted({(w["name"], r) for w in exportados.values() for r in referencias(w) if r not in exportados})

    informe = [f"# Paquete de workflows — {salida.name}", "",
               f"- Workflows exportados: {len(exportados)} (lista de `project status/node-list-sistema.md`).",
               f"- Destino: `{args.destino}`" if args.destino else "- Destino: ninguno (valores de esta instancia).",
               f"- Cuentas de Chatwoot en las URLs: {', '.join(sorted(cuentas)) or 'ninguna'} "
               "(el número tiene que ser el de la cuenta de la clínica de destino).", ""]
    secciones = [
        ("Sin versión publicada (se exportó el borrador)", [f"- {n}" for n in borradores]),
        ("Llaman a workflows que no están en el paquete", [f"- {n} → `{r}`" for n, r in faltan_refs]),
        ("Credenciales que no están en `config/credenciales-plantilla.json`",
         [f"- {w} / {n}: `{c}` (`{i}`)" for w, n, c, i in sorted(credenciales_faltantes)]),
        ("Marcadores sin valor en la ficha de destino", [f"- {m}" for m in sin_destino] if args.destino else []),
        ("Valores de esta clínica que quedaron en el paquete (cambiar antes de usarlo en otra)",
         [f"- {w} / {n}: {m}" for w, n, m in sorted(set(quedan))]),
    ]
    for titulo, filas in secciones:
        informe += [f"## {titulo}", ""] + (filas or ["Nada."]) + [""]
    (salida / "_informe.md").write_text("\n".join(informe), encoding="utf-8")
    print(f"\n{len(exportados)} workflows en {salida}")
    print(f"Revisar {salida / '_informe.md'}")


if __name__ == "__main__":
    main()
