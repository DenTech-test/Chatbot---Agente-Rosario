"""Arma un prompt listo para pegar en n8n, reemplazando los marcadores {{...}}.

Uso:  python scripts/armar-prompt.py "prompt de agentes/cerebro/prompt-cerebro.md"
Deja el resultado en "prompt de agentes/_para-pegar/<nombre>" (no se sube a git).
Los valores salen de config/datos-clinica.local.md; se usa la primera fila de
cada marcador {{...}}.
"""
import pathlib
import re
import sys

RAIZ = pathlib.Path(__file__).resolve().parents[1]
LOCAL = RAIZ / "config" / "datos-clinica.local.md"
SALIDA = RAIZ / "prompt de agentes" / "_para-pegar"


def marcadores():
    tabla = {}
    for linea in LOCAL.read_text(encoding="utf-8").splitlines():
        celdas = [c.strip() for c in linea.split("|")]
        if len(celdas) > 3:
            m = re.match(r"`(\{\{[A-Z_]+\}\})`$", celdas[1])
            if m and m.group(1) not in tabla:
                tabla[m.group(1)] = celdas[2].strip("`")
    return tabla


def main():
    for flujo in (sys.stdout, sys.stderr):
        flujo.reconfigure(encoding="utf-8")
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    if not LOCAL.exists():
        sys.exit("Falta config/datos-clinica.local.md (copiar datos-clinica.example.md y completarlo).")
    origen = pathlib.Path(sys.argv[1])
    texto = origen.read_text(encoding="utf-8")
    for marcador, valor in marcadores().items():
        texto = texto.replace(marcador, valor)
    faltan = sorted(set(re.findall(r"\{\{[A-Z_]+\}\}", texto)))
    SALIDA.mkdir(parents=True, exist_ok=True)
    destino = SALIDA / origen.name
    destino.write_text(texto, encoding="utf-8")
    print(f"Listo: {destino}")
    if faltan:
        print("Ojo, quedaron marcadores sin valor:", ", ".join(faltan))


if __name__ == "__main__":
    main()
