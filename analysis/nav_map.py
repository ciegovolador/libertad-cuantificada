"""Single source of truth for cross-page navigation across the interactive site.

Consumed by `lab_theme.py` (the shared nav rail), `build_portada.py` (the
entry-point hub), and all 7 `build_*_lab.py` scripts (uniform footers). No
concept↔page mapping is ever hand-duplicated in a second place.

`paper_anchor` values are copied from `analysis/build_web.py`'s `slugify()`
output (as of 2026-07-11/12 — see `slugify()` at build_web.py:44) rather than
computed live, because `build_web.py` is out of scope for this pass (see
plan-eng-review, "UX entry point" review). `tests/test_nav.py` recomputes
`slugify()` fresh from `manuscript/paper.md`'s actual headings and fails
loudly if these drift — see that test before hand-editing an anchor here.

`layer` is the page's layer (author, 2026-11-06; STYLE_GUIDE §XXV, README «Las capas»): 1
divulgation, 2 introductory, 3 academic, 4 hard data, and 0 for the hub, which belongs to the whole
site. A page cites only its own layer and the one right below. Every lab built so far is academic
(3): each is anchored to a paper section and cites the paper; jsCoq is hard data (4). Introductory and
divulgation labs are still to be written. Guard: `tests/test_layers.py`.

`has_rail` gates whether the shared nav rail (lab_theme.NAV_HTML) renders a
dot for this stop. All 9 narrative stops (the 7 labs plus tabla-periodica and
mapa-conceptual) have `has_rail=True`; coq/ never gets the rail at all
(DESIGN.md excludes it — it's tool UI, not part of the "fun" narrative
register).

Note on naming (design/content audit, 2026-07-12): "S" and "C" (subjetividad/
sustrato, §2.2) are NOT the paper's "two freedoms" — those are libertad-de-
meta (§3) and libertad-de-continuación (§4). S/C is the ratio that resolves
into libertad-de-meta's γ; keep `next_phrase`/titles below phrased as "S y C"
(the fraction), never "las dos libertades", to avoid conflating the two.
"""

from __future__ import annotations

from pathlib import Path
from typing import TypedDict

# The PDF is an on-demand artifact (gitignored; CI builds --html-only), so a page links it only
# when this build has one. Linking it unconditionally shipped a dead "Descargar PDF" on every
# html-only build and made the post-publish canary demand a file CI never produces.
# the file the link points to, on the site (not artifacts/paper.pdf, which can be newer than the copy)
PAPER_PDF = Path(__file__).resolve().parent.parent / "artifacts" / "web" / "paper.pdf"


def paper_pdf_available() -> bool:
    return PAPER_PDF.is_file()


def paper_pdf_stale() -> bool:
    """True when the site's PDF was built from an older paper.md (build_pdf_typst.stale_site_pdfs)."""
    import build_pdf_typst

    return "artifacts/web/paper.pdf" in build_pdf_typst.stale_site_pdfs()


class NavEntry(TypedDict):
    slug: str
    layer: int
    title: str
    next_phrase: str | None
    paper_anchor: str
    has_rail: bool


ROUTE: list[NavEntry] = [
    {
        "slug": "portada",
        "layer": 0,
        "title": "Portada",
        "next_phrase": "empezar la ruta guiada",
        "paper_anchor": "resumen",
        "has_rail": (
            False
        ),  # portada is the hub, not a rail stop — special handling in lab_theme.NAV_HTML
    },
    {
        "slug": "campo-lab",
        "layer": 3,
        "title": "Laboratorio del campo",
        "next_phrase": "S y C: la fracción detrás de las dos libertades",
        "paper_anchor": "21-el-campo-y-la-conducta",
        "has_rail": True,
    },
    {
        "slug": "sc-lab",
        "layer": 3,
        "title": "Laboratorio de S/C — cuánto querés, cuánto podés",
        "next_phrase": "persecución: ¿podés cambiar el mundo?",
        "paper_anchor": "22-dos-jugadores-el-juego-acoplado",
        "has_rail": True,
    },
    {
        "slug": "meta-lab",
        "layer": 3,
        "title": "Laboratorio de persecución",
        "next_phrase": "continuación: ¿podés seguir siendo vos?",
        "paper_anchor": "3-la-libertad-de-meta",
        "has_rail": True,
    },
    {
        "slug": "continuacion-lab",
        "layer": 3,
        "title": "Laboratorio de continuación",
        "next_phrase": "el juego lento: el resultado central del paper",
        "paper_anchor": "4-la-libertad-de-continuación",
        "has_rail": True,
    },
    {
        "slug": "reglas-lab",
        "layer": 3,
        "title": "Laboratorio del juego lento",
        "next_phrase": "autómatas celulares: el ejemplo concreto",
        "paper_anchor": "45-el-juego-lento-de-las-reglas-un-teorema-local",
        "has_rail": True,
    },
    {
        "slug": "ac-lab",
        "layer": 3,
        "title": "Laboratorio de autómatas celulares",
        "next_phrase": "el autómata blando: el puente a temperatura T",
        "paper_anchor": (
            "apéndice-f-ejemplo-trabajado-autómatas-celulares-y-atención-a-temperatura-cero"
        ),
        "has_rail": True,
    },
    {
        "slug": "ac-blando-lab",
        "layer": 3,
        "title": "Laboratorio del autómata blando",
        "next_phrase": "Levenshtein y complejidad económica: tokens, distancia, complejidad",
        "paper_anchor": "f-f-1",
        "has_rail": True,
    },
    {
        "slug": "levenshtein-lab",
        "layer": 3,
        "title": "Laboratorio de Levenshtein y complejidad económica",
        "next_phrase": "la tabla periódica: el mapa de todos los casos",
        "paper_anchor": "resumen",
        "has_rail": True,
    },
    {
        "slug": "attention-lab",
        "layer": 3,
        "title": "Laboratorio de atención codificador-decodificador",
        "next_phrase": "la instancia softmax, leída: la identidad que se transmite",
        "paper_anchor": "21-el-campo-y-la-conducta",
        "has_rail": True,
    },
    {
        "slug": "lewin-lab",
        "layer": 3,
        "title": "Laboratorio de la instancia softmax — la identidad que se transmite",
        "next_phrase": "Shannon: capacidad de canal y entropía",
        "paper_anchor": "46-la-instancia-softmax-leída",
        "has_rail": True,
    },
    {
        "slug": "shannon-lab",
        "layer": 3,
        "title": "Laboratorio de Shannon — capacidad de canal",
        "next_phrase": "la tabla periódica: el mapa de todos los casos",
        "paper_anchor": "21-el-campo-y-la-conducta",
        "has_rail": True,
    },
    {
        "slug": "tabla-periodica",
        "layer": 3,
        "title": "Tabla periódica de sistemas acoplados por reglas",
        "next_phrase": "el mapa conceptual: el grafo completo",
        "paper_anchor": "apéndice-e-la-clasificación-teoría-independiente",
        "has_rail": True,
    },
    {
        "slug": "mapa-conceptual",
        "layer": 3,
        "title": "Mapa conceptual",
        "next_phrase": "las pruebas: para quien quiera verlas correr",
        "paper_anchor": "resumen",
        "has_rail": True,
    },
    {
        "slug": "coq",
        "layer": 4,
        "title": "Coq interactivo",
        "next_phrase": None,  # last stop
        "paper_anchor": "apéndice-g-demostraciones-24",
        "has_rail": False,  # DESIGN.md excludes coq/ from the fun-register rail permanently
    },
]

RAIL_STOPS: list[NavEntry] = [entry for entry in ROUTE if entry["has_rail"]]


def next_slug(current_slug: str) -> str | None:
    """Return the slug after `current_slug` in RAIL_STOPS, or None if last."""
    slugs: list[str] = [e["slug"] for e in RAIL_STOPS]
    if current_slug not in slugs:
        return None
    i = slugs.index(current_slug)
    return slugs[i + 1] if i + 1 < len(slugs) else None


def prev_slug(current_slug: str) -> str | None:
    """Return the slug before `current_slug` in RAIL_STOPS, or None if first."""
    slugs: list[str] = [e["slug"] for e in RAIL_STOPS]
    if current_slug not in slugs:
        return None
    i = slugs.index(current_slug)
    return slugs[i - 1] if i > 0 else None


def entry_for(slug: str) -> NavEntry:
    for e in ROUTE:
        if e["slug"] == slug:
            return e
    raise KeyError(f"no nav_map entry for slug {slug!r}")


# Paper heading -> lab slug, for the «▶ probalo en el lab» chips.
ALL_LAB_SLUGS: list[str] = [
    "campo-lab", "sc-lab", "meta-lab", "continuacion-lab",
    "reglas-lab", "ac-lab", "ac-blando-lab",
    "levenshtein-lab", "attention-lab", "lewin-lab", "shannon-lab",
    "tabla-periodica", "mapa-conceptual",
]

PAPER_LAB_CHIPS: dict[str, str] = {
    # keyed by the heading's registry id (manuscript/result-ids.json, 8 hex), never by its slug:
    # renaming §4.5 on 2026-11-12 changed its slug and broke the build. build_web resolves each id to
    # the heading's number. «resumen» has no id and keeps its literal key.
    "794b329a": "campo-lab",  # §2.1
    "71c3ff50": "sc-lab",  # §2.2
    "3680067f": "meta-lab",  # §3
    "1a842e16": "continuacion-lab",  # §4
    "05638003": "continuacion-lab",  # §4.1
    "e9a1230b": "continuacion-lab",  # §4.2
    "1114ad24": "continuacion-lab",  # §4.3
    "196f61aa": "continuacion-lab",  # §4.4
    "3c0c1930": "reglas-lab",  # §4.5
    "492e28a6": "lewin-lab",  # §4.6
    "f70f4550": "ac-lab",  # Apéndice F
    "33acb515": "ac-blando-lab",  # F.1
    "e8c0507c": "tabla-periodica",  # Apéndice E
    "resumen": "mapa-conceptual",
}


def layer_of(slug: str) -> int:
    return entry_for(slug)["layer"]
