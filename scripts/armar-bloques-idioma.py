"""Arma los archivos del portugués de los agentes (escalones 4a y 4b).

Uso:  python scripts/armar-bloques-idioma.py [4a|4b] [carpeta]
      4b (por defecto): Cerebro y Asesor. 4a: Stock y Renegociación (ya cargados:
      solo sirve con la carpeta del respaldo anterior a la carga).
Lee:  el último respaldo de cada workflow en respaldos-n8n/ (el español sale de ahí,
      nunca de una copia) y today's plan/idioma-portugues-bloques.md (el portugués).
Deja: en "prompt de agentes/_para-pegar/" (fuera de git, lleva datos reales):
      4a: stock-system.txt, stock-preparar-idioma.js, renegociacion-system.txt,
          contexto-temporal.js y sanitizar-formato.js.
      4b: cerebro-system.txt, cerebro-preparar-entrada.js,
          cerebro-sanitizar-formato.js, asesor-system.txt y asesor-preparar-asesor.js.
Frena con error si el systemMessage nuevo, resuelto en es-AR, no es carácter por
carácter igual al del respaldo (decisiones 5 y 17 del plan).
"""
import glob
import importlib.util
import json
import pathlib
import re
import sys

RAIZ = pathlib.Path(__file__).resolve().parents[1]
BLOQUES = RAIZ / "today's plan" / "idioma-portugues-bloques.md"
SALIDA = RAIZ / "prompt de agentes" / "_para-pegar"
STOCK, RENEG = "p3z8kXAtFMURi26C", "qaIjHARdOqVI2nIt"
CEREBRO, ASESOR = "5ap95dap1xBGUVTw", "ATCmt3cnHKezcwZw"
CONTEXTO = "## Contexto de esta conversación"

spec = importlib.util.spec_from_file_location("armar", RAIZ / "scripts" / "armar-prompt.py")
armar = importlib.util.module_from_spec(spec)
spec.loader.exec_module(armar)
VALORES, NOMBRES = armar.marcadores(), armar.nombres()


# Primer argumento opcional: la tanda (4a o 4b). Lo que sigue es la carpeta de respaldos.
_args = sys.argv[1:]
TANDA = _args.pop(0) if _args and _args[0] in ("4a", "4b") else "4b"
ARGS = [sys.argv[0]] + _args


def real(texto):
    # El valor de la ficha ya puede traer "Consultorios Odontológicos": no repetirlo.
    nombre = VALORES.get("{{NOMBRE_CLINICA}}", "").removeprefix("Consultorios Odontológicos ")
    texto = texto.replace("Consultórios Odontológicos {{NOMBRE_CLINICA}}", f"Consultórios Odontológicos {nombre}")
    for marcador, valor in VALORES.items():
        texto = texto.replace(marcador, valor)
    for nombre, valor in NOMBRES.items():
        texto = re.sub(rf"\b{re.escape(nombre)}\b", lambda _: valor, texto)
    return texto


def workflow(i):
    # Con una carpeta como argumento, lee <carpeta>/<id>.json: sirve para rearmar
    # desde el respaldo anterior a la carga, cuando el último ya tiene el cambio.
    if len(ARGS) > 1:
        return json.loads((pathlib.Path(ARGS[1]) / f"{i}.json").read_text(encoding="utf-8"))
    archivos = sorted(glob.glob(str(RAIZ / "respaldos-n8n" / f"{i}-*.json")))
    if not archivos:
        sys.exit(f"Falta el respaldo de {i}")
    return json.loads(pathlib.Path(archivos[-1]).read_text(encoding="utf-8"))


def nodo(w, nombre):
    return next(n for n in w["nodes"] if n["name"] == nombre)


def parte(md, titulo):
    """Cuerpo de una sección ## de los bloques, hasta la próxima ##."""
    m = re.search(rf"^## {re.escape(titulo)}.*?$", md, re.M)
    if not m:
        sys.exit(f"No está la sección: {titulo}")
    fin = re.search(r"^## ", md[m.end():], re.M)
    return md[m.end():m.end() + fin.start()] if fin else md[m.end():]


def sub(cuerpo, titulo):
    """Cuerpo de una sección ### dentro de una parte, sin los bordes en blanco."""
    m = re.search(rf"^### {re.escape(titulo)}.*?$", cuerpo, re.M)
    if not m:
        sys.exit(f"No está la subsección: {titulo}")
    fin = re.search(r"^### ", cuerpo[m.end():], re.M)
    return (cuerpo[m.end():m.end() + fin.start()] if fin else cuerpo[m.end():]).strip()


def filas(cuerpo):
    """Pares (español, portugués) de las tablas de tres columnas."""
    pares = []
    for linea in cuerpo.splitlines():
        if not linea.startswith("| ") or linea.startswith("|---") or linea.startswith("| origen"):
            continue
        celdas = [c.strip() for c in linea.strip().strip("|").split(" | ")]
        if len(celdas) != 3:
            sys.exit(f"Fila de tabla que no se pudo separar: {linea[:90]}")
        par = (celdas[0], celdas[2])
        if par not in pares:
            pares.append(par)
    return pares


def capa(salida, pares, extra):
    lineas = "\n".join(f"- {es} → {pt}" for es, pt in pares)
    return real(
        "## Idioma de resposta: português do Brasil\n\n"
        f"{salida}\n\n"
        "As instruções deste prompt estão em espanhol e continuam valendo, mas você "
        "escreve somente em português do Brasil. Os exemplos em espanhol servem apenas "
        "para reconhecer a situação: nunca os copie. Use a equivalência abaixo ou adapte "
        "com a mesma naturalidade.\n\n"
        f"{extra}\n\n"
        f"Equivalências (espanhol → português):\n{lineas}\n\n"
    )


def cortar(prompt, titulos, ref="$json"):
    """Reemplaza secciones enteras por variables; devuelve (prompt, {clave: es})."""
    # Los bordes se buscan todos sobre el prompt original y se cortan de atrás para
    # adelante: así dos secciones seguidas no se pisan.
    es, cortes = {}, []
    for clave, titulo in titulos.items():
        m = re.search(rf"^=?(## {re.escape(titulo)}\s*$)", prompt, re.M)
        if not m:
            sys.exit(f"No está la sección en el prompt: {titulo}")
        ini = m.start(1)
        cortes.append((ini, prompt.index("\n## ", ini) + 1, clave))
    for ini, fin, clave in sorted(cortes, reverse=True):
        es[clave] = prompt[ini:fin]
        prompt = prompt[:ini] + "{{ " + ref + ".L." + clave + " }}" + prompt[fin:]
    if prompt.count(CONTEXTO) != 1:
        sys.exit("El bloque de contexto no aparece exactamente una vez")
    return prompt.replace(CONTEXTO, "{{ " + ref + ".L.capa }}" + CONTEXTO), es


def control(original, nuevo, L, ref="$json"):
    resuelto = nuevo
    for clave, valor in L.items():
        resuelto = resuelto.replace("{{ " + ref + ".L." + clave + " }}", valor)
    if resuelto != original:
        sys.exit("ERROR: en es-AR el systemMessage no da igual al del respaldo")


def guardar(nombre, texto):
    if "\r" in texto:
        sys.exit(f"{nombre}: tiene retornos de carro")
    (SALIDA / nombre).write_bytes(texto.encode("utf-8"))
    print(f"{nombre}: {len(texto)} caracteres")


def js(valor):
    return json.dumps(valor, ensure_ascii=False, indent=1)


def seccion_pt(titulo, cuerpo):
    return real(f"## {titulo}\n\n{cuerpo}\n\n")


def armar_stock(md):
    w = workflow(STOCK)
    original = nodo(w, "AI Agent")["parameters"]["options"]["systemMessage"]
    titulos = {"identidad": "Identidad y rol", "tono": "Tono"}
    nuevo, es = cortar(original, titulos)
    c = parte(md, "C. Stock")
    pt = {k: seccion_pt(t, sub(c, t)) for k, t in titulos.items()}
    salida = re.search(r"```text\n(.*?)\n```", sub(parte(md, "E. Bloque salida"), "Stock"), re.S).group(1)
    extra = ("Nunca traduza nem altere DERIVAR_ASESOR, NO_RESPONDER, os nomes das ferramentas "
             "nem os valores internos lleno, mitad, casi_vacio e vacio ao chamar as ferramentas.")
    pt["capa"] = capa(salida, filas(c), extra)
    es["capa"] = ""
    control(original, nuevo, es)
    guardar("stock-system.txt", nuevo)
    guardar("stock-preparar-idioma.js", (
        "const entrada = $input.first().json;\n"
        "const idioma = entrada.idioma === 'pt-BR' ? 'pt-BR' : 'es-AR';\n"
        f"const I18N = {js({'es-AR': es, 'pt-BR': pt})};\n"
        "return [{ json: { ...entrada, idioma, L: I18N[idioma] } }];\n"
    ))


def armar_reneg(md):
    w = workflow(RENEG)
    original = nodo(w, "AI Agent")["parameters"]["options"]["systemMessage"]
    titulos = {"identidad": "Identidad y rol", "tono": "Tono", "fechas": "Resolución de fechas ambiguas"}
    nuevo, es = cortar(original, titulos)
    d = parte(md, "D. Renegociación")
    pt = {k: seccion_pt(t, sub(d, t)) for k, t in titulos.items()}
    salida = re.search(r"```text\n(.*?)\n```", sub(parte(md, "E. Bloque salida"), "Renegociación"), re.S).group(1)
    extra = "Nunca traduza nem altere NO_RESPONDER nem os nomes das ferramentas."
    pt["capa"] = capa(salida, filas(sub(d, "Reglas")), extra)
    es["capa"] = ""
    control(original, nuevo, es)
    guardar("renegociacion-system.txt", nuevo)

    codigo = nodo(w, "Contexto temporal")["parameters"]["jsCode"]
    linea = "const trigger = $('When Executed by Another Workflow').first().json;\n"
    ctx = re.search(r"contextoTemporal: (`Hoy es .*?`)\n", codigo)
    if linea not in codigo or not ctx or codigo.count("'es-AR'") != 2:
        sys.exit("Contexto temporal cambió: revisar el armado")
    nuevo_codigo = codigo.replace(linea, linea + (
        "const idioma = trigger.idioma === 'pt-BR' ? 'pt-BR' : 'es-AR';\n"
        f"const I18N = {js({'es-AR': es, 'pt-BR': pt})};\n"
    )).replace("'es-AR', {", "idioma, {")
    pt_ctx = real("`Hoje é ${fechaContexto}, são ${horaContexto} (horário de {{CIUDAD}}, Argentina).`")
    nuevo_codigo = nuevo_codigo.replace(
        "contextoTemporal: " + ctx.group(1),
        f"contextoTemporal: idioma === 'pt-BR' ? {pt_ctx} : {ctx.group(1)},\n    idioma,\n    L: I18N[idioma]",
    )
    guardar("contexto-temporal.js", nuevo_codigo)

    san = nodo(w, "Sanitizar formato")["parameters"]["jsCode"]
    guardar("sanitizar-formato.js", sanitizar_por_idioma(san, "Contexto temporal"))


def sanitizar_por_idioma(san, origen):
    """Las reglas de tildes y de ¿/¡ solo con es-AR; las de Markdown, siempre."""
    viejo = re.search(r"const sanitizado = relajarTildesSeguras\(.*?\n\);\n", san, re.S)
    if not viejo:
        sys.exit("Sanitizar formato cambió: revisar el armado")
    return san.replace(viejo.group(0), (
        f"const idioma = $('{origen}').first().json.idioma;\n"
        "const base = texto\n"
        "  .replace(/\\*\\*(.+?)\\*\\*/g, '*$1*')   // **negrita** -> *negrita*\n"
        "  .replace(/^- /gm, '• ');              // \"- \" al inicio de línea -> \"• \"\n"
        "// Las reglas de tildes y de ¿/¡ son del español: en portugués no se aplican.\n"
        "const sanitizado = idioma === 'pt-BR'\n"
        "  ? base\n"
        "  : relajarTildesSeguras(base.replace(/[¿¡]/g, ''));\n"
    ))


def armar_cerebro(md):
    w = workflow(CEREBRO)
    ref = "$('Preparar entrada').item.json"
    original = nodo(w, "AI Agent")["parameters"]["options"]["systemMessage"]
    titulos = {"identidad": "Identidad y rol", "datos": "Datos de la clínica",
               "tablas": "Tablas de referencia", "fechas": "Resolución de fechas ambiguas",
               "tono": "Tono", "ejemplos": "Ejemplos de estilo"}
    nuevo, es = cortar(original, titulos, ref)
    a = parte(md, "A. Cerebro")
    pt = {k: seccion_pt(t, sub(a, t)) for k, t in titulos.items()}
    # En el prompt, la verificación de fechas es una ### dentro de la resolución.
    verif = "Verificación de fechas contra `contextoTemporal`"
    pt["fechas"] += real(f"### {verif}\n\n{sub(a, verif)}\n\n")
    salida = re.search(r"```text\n(.*?)\n```", sub(parte(md, "E. Bloque salida"), "Cerebro"), re.S).group(1)
    extra = ("Nunca traduza nem altere os nomes das ferramentas, os campos nem os valores internos "
             "(obra_social, asignacion, pide, mismo_dentista e os demais). As notas internas do "
             "contexto (\"Nota interna: ...\") e os resultados das ferramentas estão em espanhol: use a "
             "informação, mas nunca os copie. Na resposta ao paciente, \"obra social\" é sempre \"convênio\".")
    pares = filas(sub(a, "Frases de Pipelines de acción")) + filas(sub(a, "Obra social"))
    pt["capa"] = capa(salida, pares, extra)
    es["capa"] = ""
    control(original, nuevo, es, ref)
    guardar("cerebro-system.txt", nuevo)

    codigo = nodo(w, "Preparar entrada")["parameters"]["jsCode"]
    ancla = "  cliente = $('Buscar cliente por telefono').first().json;\n}\n"
    ctx = re.search(r"contextoTemporal: (`Hoy es .*?`)\n", codigo)
    if codigo.count(ancla) != 1 or not ctx or codigo.count("'es-AR', {") != 2:
        sys.exit("Preparar entrada cambió: revisar el armado")
    nuevo_codigo = codigo.replace(ancla, ancla + (
        "const idioma = cliente && cliente.idioma === 'pt-BR' ? 'pt-BR' : 'es-AR';\n"
        f"const I18N = {js({'es-AR': es, 'pt-BR': pt})};\n"
    )).replace("'es-AR', {", "idioma, {")
    pt_ctx = real("`Hoje é ${fechaContexto}, são ${horaContexto} (horário de {{CIUDAD}}, Argentina).`")
    nuevo_codigo = nuevo_codigo.replace(
        "contextoTemporal: " + ctx.group(1),
        f"contextoTemporal: idioma === 'pt-BR' ? {pt_ctx} : {ctx.group(1)},\n    idioma,\n    L: I18N[idioma]",
    )
    guardar("cerebro-preparar-entrada.js", nuevo_codigo)
    guardar("cerebro-sanitizar-formato.js",
            sanitizar_por_idioma(nodo(w, "Sanitizar formato")["parameters"]["jsCode"], "Preparar entrada"))


def armar_asesor(md):
    w = workflow(ASESOR)
    original = nodo(w, "AI Agent")["parameters"]["options"]["systemMessage"]
    titulos = {"identidad": "Identidad y rol", "tablas": "Tablas de referencia",
               "fechas": "Resolución de fechas ambiguas", "tono": "Tono"}
    nuevo, es = cortar(original, titulos)
    b = parte(md, "B. Asesor")
    pt = {k: seccion_pt(t, sub(b, t)) for k, t in titulos.items()}
    salida = re.search(r"```text\n(.*?)\n```", sub(parte(md, "E. Bloque salida"), "Asesor"), re.S).group(1)
    extra = ("Nunca traduza nem altere DERIVAR_STOCK, NO_RESPONDER nem os nomes das ferramentas. "
             "A agenda do pipeline 1 continua em lista, com os dados traduzidos.")
    pt["capa"] = capa(salida, filas(sub(b, "Ejemplos de Pipelines de acción")), extra)
    es["capa"] = ""
    control(original, nuevo, es)
    guardar("asesor-system.txt", nuevo)

    codigo = nodo(w, "Preparar Asesor")["parameters"]["jsCode"]
    viejo = "return [{ json: { ...base, vino_de_stock: vinoDeStock }, pairedItem: 0 }];"
    if codigo.count(viejo) != 1 or "const base = $('Edit Fields').first().json;" not in codigo:
        sys.exit("Preparar Asesor cambió: revisar el armado")
    guardar("asesor-preparar-asesor.js", codigo.replace(viejo, (
        "const idioma = base.idioma === 'pt-BR' ? 'pt-BR' : 'es-AR';\n"
        f"const I18N = {js({'es-AR': es, 'pt-BR': pt})};\n"
        "return [{ json: { ...base, vino_de_stock: vinoDeStock, idioma, L: I18N[idioma] }, pairedItem: 0 }];"
    )))


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    SALIDA.mkdir(parents=True, exist_ok=True)
    md = BLOQUES.read_text(encoding="utf-8")
    if TANDA == "4a":
        armar_stock(md)
        armar_reneg(md)
    else:
        armar_cerebro(md)
        armar_asesor(md)
    print(f"Control es-AR ({TANDA}): los dos systemMessage dan igual al respaldo.")


if __name__ == "__main__":
    main()
