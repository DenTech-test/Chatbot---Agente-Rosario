"""R5 del tema 49: recorre las ejecuciones de n8n desde una hora y marca
errores de conexión y nodos Postgres de >= 3 s. Solo pedidos GET.
Uso: python scripts/tema49_r5.py scripts 2026-10-16T21:05:00Z
Plan `today's plan/tema-49-reintentos-postgres.md`; se borra al archivarlo."""
import collections
import concurrent.futures as cf
import datetime as dt
import json
import sys

sys.path.insert(0, sys.argv[1])
from n8n_foto import credenciales, get, paginado  # noqa: E402

DESDE = dt.datetime.fromisoformat(sys.argv[2].replace("Z", "+00:00"))
PALABRAS = ("ECONNRESET", "TLS", "socket", "Connection terminated", "timeout", "ETIMEDOUT", "ECONNREFUSED")
base, llave = credenciales()

lista = []
for e in paginado(base, llave, "executions"):
    if not e.get("startedAt"):
        continue
    if dt.datetime.fromisoformat(e["startedAt"].replace("Z", "+00:00")) < DESDE:
        break
    lista.append(e)

tipos = {}


def tipos_de(wid):
    if wid not in tipos:
        w = get(base, llave, f"workflows/{wid}")
        tipos[wid] = ({n["name"]: n["type"] for n in w.get("nodes", [])}, w.get("name", wid))
    return tipos[wid]


for wid in {e["workflowId"] for e in lista}:
    tipos_de(wid)


def revisar(e):
    d = get(base, llave, f"executions/{e['id']}", includeData="true")
    rd = (d.get("data") or {}).get("resultData") or {}
    tmap, wname = tipos[e["workflowId"]]
    hallazgos = []
    err = rd.get("error")
    if err:
        hallazgos.append(("error_ejecucion", rd.get("lastNodeExecuted"), str(err.get("message", ""))[:200], None))
    for nodo, corridas in (rd.get("runData") or {}).items():
        es_pg = "postgres" in tmap.get(nodo, "").lower()
        for c in corridas:
            t = c.get("executionTime") or 0
            cerr = c.get("error")
            if cerr:
                hallazgos.append(("error_nodo", nodo, str(cerr.get("message", ""))[:200], t))
            if es_pg and t >= 3000:
                hallazgos.append(("pg_lento", nodo, "", t))
            if es_pg and not cerr:
                salida = json.dumps(c.get("data", {}))[:20000]
                if any(p in salida for p in PALABRAS):
                    hallazgos.append(("pg_salida_sospechosa", nodo, salida[:200], t))
    return e, wname, hallazgos


estados = collections.Counter()
porwf = collections.Counter()
resultados = []
with cf.ThreadPoolExecutor(8) as ex:
    for e, wname, h in ex.map(revisar, lista):
        estados[e.get("status")] += 1
        porwf[(wname, e.get("status"))] += 1
        for x in h:
            resultados.append((e["id"], e["startedAt"], wname, e.get("status")) + x)

print("ejecuciones:", len(lista), dict(estados))
print("primera:", lista[-1]["startedAt"] if lista else None, "última:", lista[0]["startedAt"] if lista else None)
for k, v in sorted(porwf.items()):
    print(" ", v, k)
print("hallazgos:")
for r in sorted(resultados, key=lambda r: r[1]):
    print(" ", r)
