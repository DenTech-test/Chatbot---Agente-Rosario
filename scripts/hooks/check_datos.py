"""Rechaza un commit si las líneas agregadas contienen datos reales de la clínica o claves de API.
El valor encontrado nunca se imprime: se muestra tapado («…»).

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
    # Claves y tokens (conservadores: un falso positivo frena el commit). Van antes del email
    # para que una cadena de conexión se informe como clave. Los marcadores con <>, {} o $ no
    # coinciden a propósito; una contraseña escrita solo con MAYÚSCULAS_Y_GUIONES se toma como marcador.
    (r"eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}", "clave con forma de JWT (API key de n8n, Supabase…)"),
    (r"\bsk-[A-Za-z0-9_-]{20,}", "clave estilo OpenAI (sk-…)"),
    (r"\b\d{8,10}:[A-Za-z0-9_-]{35}\b", "token de bot de Telegram"),
    (r"\bAIza[0-9A-Za-z_-]{35}|\bGOCSPX-[A-Za-z0-9_-]{10,}|\bya29\.[A-Za-z0-9_-]{20,}", "clave de Google"),
    (r"\bsbp_[a-f0-9]{30,}|\bsb_secret_[A-Za-z0-9_-]{10,}", "clave de Supabase"),
    (r"\bgh[pousr]_[A-Za-z0-9]{30,}|\bxox[baprs]-[A-Za-z0-9-]{10,}|\bAKIA[0-9A-Z]{16}\b", "token de GitHub, Slack o AWS"),
    (r"-----BEGIN [A-Z ]*PRIVATE KEY-----", "clave privada"),
    (r"\b[a-z][a-z0-9+.-]*://[^\s:/@'\"<>{}$]+:[^\s@'\"/<>{}$]+@[^\s'\"]+", "cadena de conexión con usuario y clave"),
    (r"(?i)\bpassword\s*(?:=|to)?\s*'(?![A-Z_-]+')[^'\s<>{}$]{4,}'", "contraseña escrita en SQL"),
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
                # El valor encontrado se tapa: si es una clave, no puede quedar escrita en la
                # pantalla ni en el historial de la sesión. Se ve el resto de la línea para ubicarla.
                visible = linea[1:].strip()
                tapados = sorted(m.span() for rx2, _ in chequeos for m in rx2.finditer(visible))
                resultado, pos = "", 0
                for ini, fin in tapados:  # unión de todos los hallazgos de la línea
                    if ini >= pos:
                        resultado += visible[pos:ini] + "«…»"
                    pos = max(pos, fin)
                visible = resultado + visible[pos:]
                hallazgos.append(f"  {archivo}: {desc} → {visible[:100]}")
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
