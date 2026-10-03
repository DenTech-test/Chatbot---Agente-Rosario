"""Aviso por Telegram de la auditoría nocturna.

Uso:
  python scripts/avisar_telegram.py ok <reporte.md>        resumen con el conteo de hallazgos
  python scripts/avisar_telegram.py fallo "<paso>: <detalle>"  aviso de corrida fallida
  python scripts/avisar_telegram.py prueba                 mensaje de prueba

El token del bot sale de config/auditoria.local.json ({"telegram_token": "..."}).
El chat sale de la fila `<TELEGRAM_CHAT_ID>` de config/datos-clinica.local.md,
salvo que auditoria.local.json traiga "telegram_chat_id".
El mensaje nunca lleva datos reales: solo conteos y el nombre del reporte.
"""
import json
import pathlib
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

RAIZ = pathlib.Path(__file__).resolve().parents[1]
CONFIG = RAIZ / "config" / "auditoria.local.json"
DATOS = RAIZ / "config" / "datos-clinica.local.md"


def destino():
    if not CONFIG.exists():
        sys.exit('Falta config/auditoria.local.json con {"telegram_token": "..."}.')
    config = json.loads(CONFIG.read_text(encoding="utf-8"))
    chat = config.get("telegram_chat_id")
    if not chat and DATOS.exists():
        for linea in DATOS.read_text(encoding="utf-8").splitlines():
            celdas = [c.strip() for c in linea.split("|")]
            if len(celdas) > 3 and celdas[1] == "`<TELEGRAM_CHAT_ID>`":
                chat = celdas[2].strip("`")
                break
    if not config.get("telegram_token") or not chat:
        sys.exit("Falta telegram_token o el chat ID (<TELEGRAM_CHAT_ID>).")
    return config["telegram_token"], chat


def enviar(texto):
    token, chat = destino()
    datos = urllib.parse.urlencode({"chat_id": chat, "text": texto}).encode()
    try:
        with urllib.request.urlopen(f"https://api.telegram.org/bot{token}/sendMessage", data=datos, timeout=30) as r:
            respuesta = json.loads(r.read())
    except urllib.error.HTTPError as e:
        respuesta = json.loads(e.read() or b"{}")
    if not respuesta.get("ok"):
        sys.exit(f"Telegram no aceptó el mensaje: {respuesta.get('description', 'sin detalle')}")


def resumen(reporte):
    texto = reporte.read_text(encoding="utf-8")
    m = re.search(r"CONTEO: rojo=(\d+) naranja=(\d+) amarillo=(\d+) verde=(\d+)", texto)
    if not m:
        return f"🌙 Auditoría nocturna lista, pero sin conteo legible.\nReporte: auditoria nocturna/reportes/{reporte.name}"
    rojo, naranja, amarillo, verde = map(int, m.groups())
    total = rojo + naranja + amarillo + verde
    if total == 0:
        return f"🌙 Auditoría nocturna: sin hallazgos nuevos.\nReporte: auditoria nocturna/reportes/{reporte.name}"
    return (f"🌙 Auditoría nocturna: {total} hallazgo(s)\n"
            f"🔴 {rojo} · 🟠 {naranja} · 🟡 {amarillo} · 🟢 {verde}\n"
            f"Reporte: auditoria nocturna/reportes/{reporte.name}")


if __name__ == "__main__":
    for flujo in (sys.stdout, sys.stderr):
        flujo.reconfigure(encoding="utf-8")
    if len(sys.argv) < 2 or sys.argv[1] not in ("ok", "fallo", "prueba"):
        sys.exit(__doc__)
    if sys.argv[1] == "ok":
        enviar(resumen(pathlib.Path(sys.argv[2])))
    elif sys.argv[1] == "fallo":
        enviar(f"⚠️ La auditoría nocturna falló.\n{sys.argv[2] if len(sys.argv) > 2 else ''}")
    else:
        enviar("🌙 Prueba del aviso de la auditoría nocturna.")
    print("Aviso enviado.")
