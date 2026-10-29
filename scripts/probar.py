"""Le escribe al bot desde la bandeja de pruebas de Chatwoot y muestra lo que contesta.

Uso:
  python scripts/probar.py alta <rol> <nombre> <telefono>   crea el contacto de prueba
  python scripts/probar.py nueva <rol>                      abre una conversación nueva
  python scripts/probar.py <rol> "mensaje" ["otro" ...]     manda y espera la respuesta
      --audio <archivo>   adjunta un archivo (audio, imagen, PDF...); va después de los textos
      --juntos            con --audio: el último texto viaja en el mismo mensaje que el archivo
      --espera <seg>      tope de espera (default 120)
  --config <ruta>   (en cualquier comando) usa otro archivo con la misma forma
                    que pruebas.local.json, ej. config/pruebas-ensayo.local.json;
                    los contactos que se creen se guardan en ese archivo

<rol> es un nombre corto que elegís al dar de alta (ej. paciente, dentista).
Los datos de la bandeja salen de config/pruebas.local.json (no se sube a git):
  {"host": "https://<CHATWOOT_HOST>", "inbox": "<identificador de la bandeja>"}
Ahí mismo el script guarda los contactos creados.
Usar SOLO teléfonos falsos: con uno real, los avisos del bot podrían salir
por WhatsApp de verdad (ver today's plan/pruebas-automaticas.md).
"""
import json
import mimetypes
import pathlib
import sys
import time
import urllib.request
import uuid

RAIZ = pathlib.Path(__file__).resolve().parents[1]
CONFIG = RAIZ / "config" / "pruebas.local.json"
SILENCIO = 15  # segundos sin mensajes nuevos del bot para dar la respuesta por terminada
CAMPOS = ("host", "inbox", "db")  # los que tiene que traer un archivo pasado con --config


def sacar_config(args):
    """Saca --config <ruta> de los argumentos y apunta CONFIG ahí.

    Sin --config se usa config/pruebas.local.json (DEV), como siempre. Con
    --config, si el archivo no existe o le falta un campo, corta: nunca vuelve
    a DEV en su lugar. La ruta relativa se toma desde la raíz del repo.
    """
    global CONFIG
    if "--config" not in args:
        return args
    i = args.index("--config")
    if i + 1 >= len(args):
        sys.exit("Falta la ruta después de --config.")
    ruta = pathlib.Path(args[i + 1])
    CONFIG = ruta if ruta.is_absolute() else RAIZ / ruta
    if not CONFIG.is_file():
        sys.exit(f"No existe {ruta}. No se usa la config de DEV en su lugar.")
    try:
        cfg = json.loads(CONFIG.read_text(encoding="utf-8"))
    except ValueError:
        sys.exit(f"{ruta} no es un JSON válido.")
    faltan = [c for c in CAMPOS if not cfg.get(c)]
    if faltan:
        sys.exit(f"A {ruta} le falta: {', '.join(faltan)}. No se usa la config de DEV en su lugar.")
    return args[:i] + args[i + 2:]


def leer_config():
    if not CONFIG.exists():
        sys.exit(f"Falta {CONFIG.relative_to(RAIZ)} (ver el uso arriba).")
    return json.loads(CONFIG.read_text(encoding="utf-8"))


def guardar_config(cfg):
    CONFIG.write_text(json.dumps(cfg, indent=2, ensure_ascii=False), encoding="utf-8")


def llamar(cfg, metodo, ruta, datos=None, archivo=None):
    url = f"{cfg['host'].rstrip('/')}/public/api/v1/inboxes/{cfg['inbox']}{ruta}"
    cabeceras = {}
    cuerpo = None
    if archivo:
        borde = uuid.uuid4().hex
        tipo = mimetypes.guess_type(archivo.name)[0] or "application/octet-stream"
        partes = [
            f"--{borde}\r\nContent-Disposition: form-data; name=\"content\"\r\n\r\n{(datos or {}).get('content', '')}\r\n".encode(),
            f"--{borde}\r\nContent-Disposition: form-data; name=\"attachments[]\"; filename=\"{archivo.name}\"\r\nContent-Type: {tipo}\r\n\r\n".encode(),
            archivo.read_bytes(),
            f"\r\n--{borde}--\r\n".encode(),
        ]
        cuerpo = b"".join(partes)
        cabeceras["Content-Type"] = f"multipart/form-data; boundary={borde}"
    elif datos is not None:
        cuerpo = json.dumps(datos).encode()
        cabeceras["Content-Type"] = "application/json"
    pedido = urllib.request.Request(url, data=cuerpo, headers=cabeceras, method=metodo)
    with urllib.request.urlopen(pedido, timeout=30) as resp:
        return json.loads(resp.read() or b"null")


def contacto(cfg, rol):
    c = cfg.get("contactos", {}).get(rol)
    if not c:
        sys.exit(f"No hay contacto '{rol}'. Darlo de alta con: probar.py alta {rol} <nombre> <telefono>")
    return c


def alta(cfg, rol, nombre, telefono):
    c = llamar(cfg, "POST", "/contacts", {"name": nombre, "phone_number": telefono})
    cfg.setdefault("contactos", {})[rol] = {"source_id": c["source_id"], "telefono": telefono}
    guardar_config(cfg)
    nueva(cfg, rol)


def nueva(cfg, rol):
    c = contacto(cfg, rol)
    conv = llamar(cfg, "POST", f"/contacts/{c['source_id']}/conversations", {})
    c["conversacion"] = conv["id"]
    guardar_config(cfg)
    print(f"{rol}: conversación {conv['id']}")


def mensajes(cfg, c):
    return llamar(cfg, "GET", f"/contacts/{c['source_id']}/conversations/{c['conversacion']}/messages")


def probar(cfg, rol, textos, audio, espera, juntos=False):
    c = contacto(cfg, rol)
    ultimo = max((m["id"] for m in mensajes(cfg, c)), default=0)
    ruta = f"/contacts/{c['source_id']}/conversations/{c['conversacion']}/messages"
    pie = textos.pop() if juntos and audio and textos else ""
    for i, texto in enumerate(textos):
        llamar(cfg, "POST", ruta, {"content": texto})
        print(f"> {texto}")
        if i < len(textos) - 1:
            time.sleep(2)  # dentro de los 10 s del buffer: llegan como un solo lote
    if audio:
        llamar(cfg, "POST", ruta, {"content": pie}, archivo=pathlib.Path(audio))
        print(f"> [adjunto {audio}]" + (f" + {pie}" if pie else ""))

    inicio = time.time()
    visto = time.time()
    respuestas = []
    while time.time() - inicio < espera:
        time.sleep(3)
        nuevos = [m for m in mensajes(cfg, c) if m["id"] > ultimo and m.get("message_type") == 1]
        for m in nuevos:
            ultimo = max(ultimo, m["id"])
            respuestas.append(m)
            print(f"< {m.get('content')}")
            visto = time.time()
        if respuestas and time.time() - visto > SILENCIO:
            break
    if not respuestas:
        print(f"(sin respuesta del bot en {espera} s; revisar la ejecución en n8n)")
        sys.exit(1)
    print(f"({len(respuestas)} mensaje(s) en {int(visto - inicio)} s; conversación {c['conversacion']})")


def main():
    for flujo in (sys.stdout, sys.stderr):
        flujo.reconfigure(encoding="utf-8")
    args = sacar_config(sys.argv[1:])
    if not args:
        sys.exit(__doc__)
    cfg = leer_config()
    if args[0] == "alta" and len(args) == 4:
        return alta(cfg, *args[1:])
    if args[0] == "nueva" and len(args) == 2:
        return nueva(cfg, args[1])
    audio = None
    juntos = False
    espera = 120
    textos = []
    resto = args[1:]
    while resto:
        a = resto.pop(0)
        if a == "--audio":
            audio = resto.pop(0)
        elif a == "--juntos":
            juntos = True
        elif a == "--espera":
            espera = int(resto.pop(0))
        else:
            textos.append(a)
    if not textos and not audio:
        sys.exit(__doc__)
    if juntos and not audio:
        sys.exit("--juntos va con --audio.")
    probar(cfg, args[0], textos, audio, espera, juntos)


if __name__ == "__main__":
    main()
