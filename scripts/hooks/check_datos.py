"""Rechaza un commit si las líneas agregadas contienen datos reales de la clínica.

Con un argumento (`check_datos.py <archivo>`) revisa ese archivo entero en vez del commit.

Los valores reales salen de config/datos-clinica.local.md (columna "Valor real",
entre backticks), o de la variable DATOS_CLINICA con su contenido entero (en la
nube; o DATOS_CLINICA_B64, el mismo contenido comprimido con zlib y en base64). Ese archivo no está en git: si no hay ninguno de los dos, solo se
chequean los patrones genéricos y se avisa.
"""
import base64
import os
import pathlib
import re
import subprocess
import sys
import zlib

RAIZ = pathlib.Path(__file__).resolve().parents[2]
LOCAL = RAIZ / "config" / "datos-clinica.local.md"

# Nombres de recursos de n8n que tienen que coincidir con n8n y se permiten.
EXCEPCIONES = [r"[Aa]gente[ -][Rr]osario", r"Clínica rosario"]

GENERICOS = [
    (r"\+5\d{9,12}\b", "teléfono"),
    (r"\b\d{8,15}@s\.whatsapp\.net", "identifier de WhatsApp"),
    (r"[A-Za-z0-9._%+-]+@(?!users\.noreply\.github\.com|anthropic\.com|example\.)[A-Za-z0-9.-]+\.(com|net|org|uy|ar|br)\b", "email"),
]


def valores_reales():
    # En la nube, DATOS_CLINICA trae el contenido entero del .local.md.
    contenido = os.environ.get("DATOS_CLINICA")
    if not contenido and os.environ.get("DATOS_CLINICA_B64"):
        # El campo de variables de la nube no acepta el .local.md tal cual (#, comillas,
        # largo): va comprimido con zlib y en base64.
        contenido = zlib.decompress(base64.b64decode(os.environ["DATOS_CLINICA_B64"])).decode("utf-8")
    if contenido and "\n" not in contenido:
        # Las variables de la nube van en un renglón: los saltos llegan como "\n" literal.
        contenido = contenido.replace("\\n", "\n")
    if not contenido:
        if not LOCAL.exists():
            return []
        contenido = LOCAL.read_text(encoding="utf-8")
    valores = []
    for linea in contenido.splitlines():
        celdas = [c.strip() for c in linea.split("|")]
        if len(celdas) > 3 and celdas[2].startswith("`") and celdas[2].endswith("`"):
            v = celdas[2].strip("`")
            if v:
                valores.append(v)
    return valores


def patron(valor):
    if re.fullmatch(r"[\wÁÉÍÓÚÑáéíóúñ ]+", valor):
        return re.compile(r"(?<![\wÁÉÍÓÚÑáéíóúñ])" + re.escape(valor) + r"(?![\wÁÉÍÓÚÑáéíóúñ])")
    return re.compile(re.escape(valor))


def main():
    for flujo in (sys.stdout, sys.stderr):
        flujo.reconfigure(encoding="utf-8")
    if len(sys.argv) > 1:
        # Modo archivo suelto (lo usa la auditoría nocturna antes de copiar el reporte).
        suelto = pathlib.Path(sys.argv[1])
        lineas = suelto.read_text(encoding="utf-8").splitlines()
        diff = "\n".join([f"+++ b/{suelto.name}"] + ["+" + l for l in lineas])
    else:
        diff = subprocess.run(
            ["git", "diff", "--cached", "-U0", "--no-color", "--no-ext-diff"],
            capture_output=True, text=True, encoding="utf-8", errors="replace", cwd=RAIZ,
        ).stdout
    reales = valores_reales()
    if not reales:
        print("[pre-commit] aviso: no está config/datos-clinica.local.md ni DATOS_CLINICA; solo se chequean patrones genéricos.", file=sys.stderr)
    chequeos = [(patron(v), "dato real de la clínica") for v in reales]
    chequeos += [(re.compile(p), d) for p, d in GENERICOS]
    excepciones = re.compile("|".join(EXCEPCIONES))

    archivo, hallazgos = None, []
    for linea in diff.splitlines():
        if linea.startswith("+++ "):
            archivo = linea[6:] if linea.startswith("+++ b/") else None
            continue
        if not archivo or not linea.startswith("+") or archivo.endswith(".local.md"):
            continue
        texto = excepciones.sub("", linea[1:])
        for rx, desc in chequeos:
            if rx.search(texto):
                hallazgos.append(f"  {archivo}: {desc} → {linea[1:].strip()[:100]}")
                break

    if hallazgos:
        print("[pre-commit] Commit rechazado: hay datos reales que tienen que ir como marcador "
              "(ver config/datos-clinica.example.md y la sección 'Datos de la clínica' de AGENTS.md):",
              file=sys.stderr)
        print("\n".join(hallazgos[:30]), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
