#!/usr/bin/env python3
"""Resuelve una cita a un resultado, actual o histórica.

Los documentos fechados de `sources/` citan por número, y el paper se renumeró al menos
una vez (2026-08-07). Reescribir esos documentos falsificaría un registro de un momento,
así que en vez de reescribirlos se resuelve la cita: etiqueta -> UUID estable -> etiqueta
de hoy.

    $ python3 analysis/resolve_result.py "Proposición 20"
    $ python3 analysis/resolve_result.py --id 681b8a02-...

Caso importante: una etiqueta puede ser AMBIGUA. "Proposición 5" es hoy el principio de
medición por perturbación, pero antes del 2026-08-07 nombraba la descomposición de
Bendixson (hoy Proposición 7). Un documento fechado antes de esa fecha que diga
"Proposición 5" probablemente se refiere a la segunda. La herramienta muestra ambas y
dice cuál es cuál en vez de elegir por el lector.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REGISTRY = ROOT / "manuscript" / "result-ids.json"
ALIASES = ROOT / "manuscript" / "result-aliases.json"


def load():
    data = json.loads(REGISTRY.read_text(encoding="utf-8"))
    reg = data["results"] + data.get("sections", []) + data.get("headings", [])
    al = {}
    if ALIASES.exists():
        al = json.loads(ALIASES.read_text(encoding="utf-8"))["aliases"]
    return reg, al


def resolve(query):
    reg, al = load()
    by_id = {e["id"]: e for e in reg}
    hits = []
    for e in reg:
        if e["display"].lower() == query.lower():
            hits.append(("actual", e, None))
    for uid, a in al.items():
        if any(w.lower() == query.lower() for w in a["was"]) and uid in by_id:
            hits.append(("histórico", by_id[uid], a))
    return hits


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    if argv[1] == "--id":
        reg, al = load()
        for e in reg:
            if e["id"] == argv[2]:
                print(f"{e['id']}\n  hoy    : {e['display']} — {e['title']}")
                if e["coq"]:
                    print(f"  coq    : {', '.join(e['coq'])}")
                a = al.get(e["id"])
                if a:
                    print(f"  antes  : {', '.join(a['was'])} (hasta {a['since']})")
                return 0
        print(f"UUID desconocido: {argv[2]}")
        return 1

    query = " ".join(argv[1:])
    hits = resolve(query)
    if not hits:
        print(f"sin coincidencias para {query!r}")
        return 1
    if len(hits) > 1:
        print(f"⚠ {query!r} es AMBIGUA: significa cosas distintas según la fecha del "
              f"documento que la cita.\n")
    for kind, e, a in hits:
        if kind == "actual":
            print(f"[hoy]        {e['display']} — {e['title']}")
        else:
            print(f"[histórico]  {query} (hasta {a['since']}) es HOY "
                  f"{e['display']} — {e['title']}")
            print(f"             evidencia: {a['evidence']}")
        print(f"             id: {e['id']}")
        if e.get("coq"):
            print(f"             coq: {', '.join(e['coq'])}")
        print()
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
