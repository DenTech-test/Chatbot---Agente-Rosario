"""Arma un prompt listo para pegar en n8n, reemplazando los marcadores {{...}}.

Uso:  python scripts/armar-prompt.py "prompt de agentes/cerebro/prompt-cerebro.md"
      python scripts/armar-prompt.py "<prompt>.md" --perfil obra_social=pide,asignacion=mismo_dentista,precios=no_mostrar
Deja el resultado en "prompt de agentes/_para-pegar/<nombre>" (no se sube a git).
Resuelve bloques <!-- si obra_social=pide,informa --> ... <!-- fin si -->
(también asignacion y precios), con cada marcador en su propia línea y sin
anidamiento. El perfil usa MODO_OBRA_SOCIAL, MODO_ASIGNACION y MODO_PRECIOS de
la ficha; si faltan, usa sin_configurar, preguntar y mostrar. --perfil pisa solo las claves indicadas.
Los valores salen de config/datos-clinica.local.md; se usa la primera fila de
cada marcador {{...}}. También reemplaza "Dentista A" a "Dentista D" y "Dueño"
por el nombre de la ficha (si la fila está vacía, avisa que quedó sin valor).
"""
import argparse
import pathlib
import re
import sys

RAIZ = pathlib.Path(__file__).resolve().parents[1]
LOCAL = RAIZ / "config" / "datos-clinica.local.md"
SALIDA = RAIZ / "prompt de agentes" / "_para-pegar"
MODOS = {
    "obra_social": ("sin_configurar", "no_trabaja", "informa", "pide"),
    "asignacion": ("preguntar", "mismo_dentista", "primero_libre"),
    "precios": ("mostrar", "no_mostrar"),
}
CLAVES_FICHA = {
    "MODO_OBRA_SOCIAL": "obra_social",
    "MODO_ASIGNACION": "asignacion",
    "MODO_PRECIOS": "precios",
}


def validar_modo(clave, modo, ubicacion):
    if clave not in MODOS:
        raise ValueError(f"{ubicacion}: clave desconocida; usar obra_social, asignacion o precios.")
    if modo not in MODOS[clave]:
        raise ValueError(
            f"{ubicacion}: modo desconocido para {clave}; "
            f"valores posibles: {', '.join(MODOS[clave])}."
        )


def perfil_clinica(argumento):
    perfil = {clave: modos[0] for clave, modos in MODOS.items()}
    for numero, linea in enumerate(LOCAL.read_text(encoding="utf-8").splitlines(), 1):
        celdas = [c.strip() for c in linea.split("|")]
        if len(celdas) > 3:
            clave = CLAVES_FICHA.get(celdas[1].strip("`"))
            if clave:
                modo = celdas[2].strip("`")
                validar_modo(clave, modo, f"{LOCAL}, línea {numero}")
                perfil[clave] = modo
    if argumento is not None:
        for numero, linea in enumerate(argumento.split("\n"), 1):
            for par in linea.split(","):
                clave, separador, modo = par.strip().partition("=")
                ubicacion = f"--perfil, línea {numero}"
                if not separador:
                    raise ValueError(f"{ubicacion}: se esperaba clave=modo.")
                clave, modo = clave.strip(), modo.strip()
                validar_modo(clave, modo, ubicacion)
                perfil[clave] = modo
    return perfil


def resolver_bloques(texto, perfil, origen):
    resultado = []
    inicio = None
    incluir = True
    for numero, linea in enumerate(texto.splitlines(keepends=True), 1):
        marcador = re.fullmatch(r"\s*<!--\s*(si\s+.*?)\s*-->\s*", linea)
        fin = re.fullmatch(r"\s*<!--\s*fin si\s*-->\s*", linea)
        ubicacion = f"{origen}, línea {numero}"
        if marcador:
            if inicio is not None:
                raise ValueError(f"{ubicacion}: bloque si anidado (abierto en línea {inicio}).")
            clave, separador, lista = marcador.group(1)[3:].strip().partition("=")
            if not separador:
                raise ValueError(f"{ubicacion}: se esperaba si clave=modo,modo.")
            clave = clave.strip()
            modos = [modo.strip() for modo in lista.split(",")]
            for modo in modos:
                validar_modo(clave, modo, ubicacion)
            inicio = numero
            incluir = perfil[clave] in modos
        elif fin:
            if inicio is None:
                raise ValueError(f"{ubicacion}: fin si sin un bloque si abierto.")
            inicio = None
            incluir = True
        elif incluir:
            resultado.append(linea)
    if inicio is not None:
        raise ValueError(f"{origen}, línea {inicio}: bloque si sin cerrar (falta fin si).")
    return "".join(resultado)


def marcadores():
    tabla = {}
    for linea in LOCAL.read_text(encoding="utf-8").splitlines():
        celdas = [c.strip() for c in linea.split("|")]
        if len(celdas) > 3:
            m = re.match(r"`(\{\{[A-Z_]+\}\})`$", celdas[1])
            if m and m.group(1) not in tabla:
                tabla[m.group(1)] = celdas[2].strip("`")
    return tabla


def nombres():
    """Personas escritas tal cual en los prompts (Dentista A-D, Dueño)."""
    tabla = {}
    for linea in LOCAL.read_text(encoding="utf-8").splitlines():
        celdas = [c.strip() for c in linea.split("|")]
        if len(celdas) > 3:
            m = re.match(r"`(Dentista [A-D]|Dueño)`(?: \(id \d+\))?$", celdas[1])
            valor = celdas[2].strip("`")
            if m and valor and m.group(1) not in tabla:
                tabla[m.group(1)] = valor
    return tabla


def main():
    for flujo in (sys.stdout, sys.stderr):
        flujo.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prompt", type=pathlib.Path)
    parser.add_argument("--perfil", metavar="obra_social=...,asignacion=...,precios=...")
    args = parser.parse_args()
    if not LOCAL.exists():
        sys.exit("Falta config/datos-clinica.local.md (copiar datos-clinica.example.md y completarlo).")
    origen = args.prompt
    texto = origen.read_text(encoding="utf-8")
    try:
        perfil = perfil_clinica(args.perfil)
        texto = resolver_bloques(texto, perfil, origen)
    except ValueError as error:
        sys.exit(f"Error: {error}")
    for marcador, valor in marcadores().items():
        texto = texto.replace(marcador, valor)
    for nombre, valor in nombres().items():
        texto = re.sub(rf"\b{re.escape(nombre)}\b", lambda _: valor, texto)
    faltan = sorted(set(re.findall(r"\{\{[A-Z_]+\}\}", texto)))
    faltan += sorted(set(re.findall(r"\bDentista [A-D]\b", texto)))
    SALIDA.mkdir(parents=True, exist_ok=True)
    destino = SALIDA / origen.name
    # write_text en Windows convierte \n en \r\n; el prompt se pega con \n
    destino.write_bytes(texto.encode("utf-8"))
    print(f"Listo: {destino} (perfil obra_social={perfil['obra_social']}, "
          f"asignacion={perfil['asignacion']}, precios={perfil['precios']})")
    if faltan:
        print("Ojo, quedaron marcadores sin valor:", ", ".join(faltan))
    # Un <!-- si … --> mal escrito no matchea y quedaría pegado en el prompt
    sueltos = [n for n, l in enumerate(texto.split("\n"), 1) if re.match(r"\s*<!--", l)]
    if sueltos:
        print("Ojo, quedaron comentarios <!-- en las líneas:", ", ".join(map(str, sueltos)))


if __name__ == "__main__":
    main()
