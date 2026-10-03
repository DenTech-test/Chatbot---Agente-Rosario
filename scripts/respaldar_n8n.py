"""Respaldo de workflows de n8n antes de editarlos (etapa 2 del ciclo de trabajo).

Uso:
  python scripts/respaldar_n8n.py <id_workflow> [<id_workflow> ...]

Guarda el JSON de cada workflow en respaldos-n8n/<id>-<AAAA-MM-DD-HHMM>.json y
muestra su updatedAt. Solo hace pedidos GET. La carpeta está fuera de git
(tiene datos reales). Reglas: AGENTS.md, "Escribir en n8n".
"""
import datetime as dt
import json
import sys

from n8n_foto import RAIZ, credenciales, get

CARPETA = RAIZ / "respaldos-n8n"


def main(ids):
    if not ids:
        sys.exit(__doc__)
    base, llave = credenciales()
    CARPETA.mkdir(exist_ok=True)
    sello = dt.datetime.now().strftime("%Y-%m-%d-%H%M")
    for id_wf in ids:
        wf = get(base, llave, f"workflows/{id_wf}")
        destino = CARPETA / f"{id_wf}-{sello}.json"
        destino.write_text(json.dumps(wf, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"{id_wf}  {wf.get('name')}  updatedAt={wf.get('updatedAt')}  -> {destino.name}")


if __name__ == "__main__":
    main(sys.argv[1:])
