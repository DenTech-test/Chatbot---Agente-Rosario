"""Única vía de escritura de Claude en Supabase (usuario claude_pruebas, auditado).

Uso:
  python scripts/db.py sql "<sentencia>" --motivo "<por qué>"   una sentencia por vez
  python scripts/db.py auditoria [--ultimos N]                  últimos cambios de Claude
  python scripts/db.py deshacer <n>                             revierte el cambio n de la auditoría

Cada cambio corre en una transacción: si toca más de TOPE filas se cancela
(la base tiene el mismo tope en un trigger). Todo queda en auditoria_claude.
La conexión sale de config/pruebas.local.json ("db": "postgresql://claude_pruebas.<ref>:...").
Instalación y reglas: today's plan/pruebas-automaticas.md, "Escritura de Claude en Supabase".
"""
import json
import pathlib
import sys

import psycopg
from psycopg import sql

RAIZ = pathlib.Path(__file__).resolve().parents[1]
CONFIG = RAIZ / "config" / "pruebas.local.json"
TOPE = 20


def conectar():
    if not CONFIG.exists():
        sys.exit(f"Falta {CONFIG.relative_to(RAIZ)}.")
    url = json.loads(CONFIG.read_text(encoding="utf-8")).get("db")
    if not url:
        sys.exit('Falta "db" (cadena de conexión de claude_pruebas) en config/pruebas.local.json.')
    return psycopg.connect(url, autocommit=False)


def mostrar(cur):
    if cur.description is None:
        return
    nombres = [c.name for c in cur.description]
    for fila in cur.fetchall():
        print(json.dumps(dict(zip(nombres, fila)), ensure_ascii=False, default=str))


def ejecutar(sentencia, motivo, params=None):
    with conectar() as con, con.cursor() as cur:
        cur.execute("select set_config('app.motivo', %s, true)", (motivo,))
        cur.execute(sentencia, params)
        if cur.rowcount > TOPE and cur.description is None:
            con.rollback()
            sys.exit(f"Cancelado: tocaba {cur.rowcount} filas (tope {TOPE}). No se cambió nada.")
        filas = cur.rowcount
        mostrar(cur)
        con.commit()
    print(f"({filas} fila(s); motivo: {motivo})")


def cmd_sql(args):
    if "--motivo" not in args:
        sys.exit("Falta --motivo: todo cambio tiene que decir por qué.")
    i = args.index("--motivo")
    motivo = " ".join(args[i + 1:]).strip()
    sentencia = " ".join(args[:i]).strip().rstrip(";")
    if not sentencia or not motivo:
        sys.exit(__doc__)
    if ";" in sentencia:
        sys.exit("Una sentencia por vez (sin ';' en el medio).")
    ejecutar(sentencia, motivo)


def cmd_auditoria(args):
    n = int(args[args.index("--ultimos") + 1]) if "--ultimos" in args else 20
    with conectar() as con, con.cursor() as cur:
        cur.execute(
            "select id, cuando, tabla, operacion, motivo,"
            " coalesce(fila_despues, fila_antes)->>'id' as fila"
            " from auditoria_claude order by id desc limit %s",
            (n,),
        )
        mostrar(cur)


def cmd_deshacer(args):
    if len(args) != 1:
        sys.exit(__doc__)
    n = int(args[0])
    with conectar() as con, con.cursor() as cur:
        cur.execute("select tabla, operacion, fila_antes, fila_despues from auditoria_claude where id = %s", (n,))
        registro = cur.fetchone()
    if not registro:
        sys.exit(f"No existe el cambio {n} en la auditoría.")
    tabla, operacion, antes, despues = registro
    t = sql.Identifier("public", tabla)
    if operacion == "INSERT":
        sentencia = sql.SQL("delete from {} where id = %s").format(t)
        params = (despues["id"],)
    elif operacion == "DELETE":
        sentencia = sql.SQL("insert into {} select * from jsonb_populate_record(null::{}, %s)").format(t, t)
        params = (json.dumps(antes),)
    else:
        columnas = [c for c in antes if c != "id"]
        sentencia = sql.SQL("update {} set ({}) = (select {} from jsonb_populate_record(null::{}, %s)) where id = %s").format(
            t,
            sql.SQL(", ").join(map(sql.Identifier, columnas)),
            sql.SQL(", ").join(map(sql.Identifier, columnas)),
            t,
        )
        params = (json.dumps(antes), antes["id"])
    ejecutar(sentencia, f"deshacer cambio {n} ({operacion} en {tabla})", params)


def main():
    for flujo in (sys.stdout, sys.stderr):
        flujo.reconfigure(encoding="utf-8")
    args = sys.argv[1:]
    comandos = {"sql": cmd_sql, "auditoria": cmd_auditoria, "deshacer": cmd_deshacer}
    if not args or args[0] not in comandos:
        sys.exit(__doc__)
    try:
        comandos[args[0]](args[1:])
    except psycopg.Error as e:
        sys.exit(f"La base rechazó el cambio: {e}")


if __name__ == "__main__":
    main()
