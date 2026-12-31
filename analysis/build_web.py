#!/usr/bin/env python3
"""Render manuscript/paper.md to an interactive, self-contained web version.

Pipeline (regenerable, convención del repo, hermano de build_pdf.py):
    manuscript/paper.md
      -> misma protección de math/figuras y el mismo render server-side KaTeX
         que build_pdf.py (import directo, no reimplementado)
      -> Markdown -> HTML con la extensión `toc` (ids automáticos por header)
      -> post-proceso: cada bloque Definición/Observación/Proposición/Teorema/
         Lema/Corolario/Hecho recibe un id navegable; cada mención en prosa de
         "Proposición N", "§N.M" o "Apéndice X" se vuelve un link interno; cada
         puntero "*(Demostración: Apéndice F.n.)*" salta directo a la prueba
      -> shell interactivo: sidebar con tabla de contenidos (scroll-spy),
         modo oscuro/claro persistente, búsqueda en el cliente, todo en un
         único HTML autocontenido (KaTeX y figuras embebidos como en el PDF)

Usage:
    python analysis/build_web.py            # escribe artifacts/web/paper.html
"""

import re
import sys
from pathlib import Path

import markdown

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lab_theme  # noqa: E402
import nav_map  # noqa: E402
import shared_utils  # noqa: E402
from build_pdf import (  # noqa: E402
    SRC,
    figure_html,
    inline_katex_css,
    parse_front_matter,
    render_katex_batch,
)

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "artifacts" / "web"
OUT_HTML = OUT_DIR / "paper.html"

LABEL_PREFIX = {
    "Definición": "def",
    "Observación": "obs",
    "Proposición": "prop",
    "Teorema": "teo",
    "Lema": "lema",
    "Corolario": "cor",
    "Hecho": "hecho",
}
# The (?!\.\d) guard keeps EXTERNAL decimal-numbered results out: a citation of
# Weinberger y Shayevitz's "Teorema 3.5" or "Proposición 3.9" is not a reference to
# this paper's "Teorema 3", and linking it as one produced a wrong anchor in the
# built site and a spurious missing-row failure in tests/test_coq_table_drift.py.
LABEL_RE = re.compile(
    r"\b(Definición|Observación|Proposición|Teorema|Lema|Corolario|Hecho)\s+(\d+)\b(?!\.\d)"
)


def toolbar_links() -> str:
    """One toolbar link per page of the site route, read from nav_map.ROUTE.

    The list was typed by hand and had fallen four labs behind the route; now a page added
    to the route shows up here without anyone remembering this file.
    """
    links = []
    for entry in nav_map.ROUTE:
        # the paper is the academic layer: it links only pages of its own layer or below, never
        # a volume or an introductory lab (STYLE_GUIDE §XXV)
        if entry["slug"] in ("portada", "coq") or entry["layer"] < 3:
            continue
        label = entry["title"].split(" — ")[0].replace("Laboratorio", "Lab.", 1)
        label = label.split(" de sistemas")[0]  # "Tabla periódica de sistemas acoplados…"
        links.append(f'      <a class="tb-link" href="{entry["slug"]}.html">{label}</a>')
    return "\n".join(links)


def build_body_html(md_text: str):
    """Same math/figure protection pipeline as build_pdf.py's build_html(),
    factored out so ids can be assigned afterwards in retag_headers()."""
    meta, body = parse_front_matter(md_text)

    disp: list[str] = []
    inl: list[str] = []
    figures: list[tuple[str, str, str | None]] = []

    def stash_figure(m: re.Match) -> str:
        alt, src, attrs = m.group(1), m.group(2), m.group(3) or ""
        width = None
        wm = re.search(r"width\s*=\s*(\d+%?)", attrs)
        if wm:
            width = wm.group(1)
        caption = re.sub(
            r"\$([^$\n]+?)\$",
            lambda mm: inl.append(mm.group(1)) or f"zzmathinlzz{len(inl)-1}zz",
            alt,
        )
        figures.append((caption, src, width))
        return f"zzfigzz{len(figures) - 1}zz"

    body = re.sub(r"!\[(.*?)\]\((.*?)\)(\{[^}]*\})?", stash_figure, body)
    body = re.sub(
        r"\$\$(.+?)\$\$",
        lambda m: disp.append(m.group(1)) or f"zzmathdispzz{len(disp)-1}zz",
        body,
        flags=re.DOTALL,
    )
    body = re.sub(
        r"\$([^$\n]+?)\$",
        lambda m: inl.append(m.group(1)) or f"zzmathinlzz{len(inl)-1}zz",
        body,
    )

    # No `toc` extension: it would slugify header text into `id="..."` *before*
    # math placeholders are restored, baking e.g. "zzmathinlzz1503zz" into the
    # attribute; the later global string-replace for math then corrupts that
    # attribute with raw KaTeX HTML (quotes and all), breaking the tag. Ids are
    # computed once, cleanly, in retag_headers() after math is fully restored.
    md = markdown.Markdown(
        extensions=["tables", "footnotes", "smarty", "attr_list", "sane_lists"],
    )
    html = md.convert(body)

    batch = [{"type": "display", "tex": t} for t in disp] + [
        {"type": "inline", "tex": t} for t in inl
    ]
    rendered = render_katex_batch(batch)
    rendered_disp = rendered[: len(disp)]
    rendered_inl = rendered[len(disp) :]

    for i, rh in enumerate(rendered_disp):
        html = html.replace(f"<p>zzmathdispzz{i}zz</p>", rh).replace(f"zzmathdispzz{i}zz", rh)
    for i, rh in enumerate(rendered_inl):
        html = html.replace(f"zzmathinlzz{i}zz", rh)

    for i, (caption, src, width) in enumerate(figures):
        for j, rh in enumerate(rendered_inl):
            caption = caption.replace(f"zzmathinlzz{j}zz", rh)
        fig = figure_html(caption, src, width)
        html = html.replace(f"<p>zzfigzz{i}zz</p>", fig).replace(f"zzfigzz{i}zz", fig)

    return meta, html


_TAG_TEXT_RE = re.compile(r"<[^>]+>")


def retag_headers(html: str):
    """Strip whatever id python-markdown's `toc` extension assigned (computed
    before math substitution, so it's corrupted for any header containing
    math) and assign fresh, math-safe ids in a single pass over the FINAL
    html — guaranteeing every id and every href built from the same text.
    Returns (html, flat_toc, sec_map, apx_map) all mutually consistent.
    """
    flat_toc: list[tuple[int, str, str]] = []
    sec_map: dict[str, str] = {}
    apx_map: dict[str, str] = {}
    seen: set[str] = set()

    def unique(slug: str) -> str:
        if slug not in seen:
            seen.add(slug)
            return slug
        i = 2
        while f"{slug}-{i}" in seen:
            i += 1
        seen.add(f"{slug}-{i}")
        return f"{slug}-{i}"

    def repl(m: re.Match) -> str:
        level, inner = int(m.group(1)), m.group(2)
        # Strip KaTeX's hidden MathML block first (<span class="katex-mathml">
        # ...</span>, screen-reader-only) — it contains no nested <span>s
        # (only MathML tags), so a non-greedy match is safe. Left in place, its
        # glyph text (e.g. "Λ") would duplicate the visible katex-html glyph
        # right next to it, corrupting every math-bearing header name.
        visible = re.sub(r'<span class="katex-mathml">.*?</span>', "", inner, flags=re.DOTALL)
        text = _TAG_TEXT_RE.sub("", visible).strip()

        # Only Apéndice F's own entries ("F.1 Observación 1", ...) use the
        # f-{letter}-{n} scheme, matched to link_demostracion_pointers()'s
        # targets. D.1/E.1/H.1/... are ordinary subsections, not proof
        # entries — they fall through to the general slug below.
        f_match = re.match(r"^(F)\.(\d+)\b", text)
        num_match = re.match(r"^(\d+(?:\.\d+)*)[\.\s]", text)
        apx_match = re.match(r"^Apéndice\s+([A-Z])\b", text)

        if f_match:
            slug = unique(f"f-{f_match.group(1).lower()}-{f_match.group(2)}")
        else:
            slug = unique(shared_utils.slugify(text)[:80])

        if num_match:
            sec_map[num_match.group(1)] = slug
        if apx_match:
            apx_map[apx_match.group(1)] = slug

        flat_toc.append((level - 2, slug, text))
        return f'<h{level} id="{slug}">{inner}</h{level}>'

    html = re.sub(r'<h([23])(?:\s+id="[^"]*")?>(.*?)</h\1>', repl, html, flags=re.DOTALL)
    return html, flat_toc, sec_map, apx_map


def tag_theorem_blocks(html: str) -> tuple[str, dict[str, str]]:
    """Give every '<blockquote><p><strong>Proposición 8 (...' its own id;
    return the html plus a {'Proposición 8': 'prop-8'} lookup for xref-linking."""
    label_ids: dict[str, str] = {}

    pattern = re.compile(
        r"(<blockquote>\s*<p>\s*(?:<!--[^>]*-->\s*)?<strong>)(" + "|".join(LABEL_PREFIX) + r")\s+(\d+)\b"
    )

    def repl(m: re.Match) -> str:
        head, label, num = m.group(1), m.group(2), m.group(3)
        anchor = f"{LABEL_PREFIX[label]}-{num}"
        label_ids[f"{label} {num}"] = anchor
        return f'<blockquote id="{anchor}" class="thm">{head[len("<blockquote>"):]}{label} {num}'

    html = pattern.sub(repl, html)
    return html, label_ids


def link_demostracion_pointers(html: str) -> str:
    """'(Demostración: Apéndice G.6.)' -> jump link, wherever it appears
    (inside or outside a blockquote — always safe, distinctive shape).

    The target is read from the header ids retag_headers() already wrote, not built from a
    naming scheme: the old ``f-{x}-{n}`` scheme assumed every proof lived in Apéndice F,
    and when the proofs moved to G and K, 22 jump links pointed at ids that did not exist.
    An unknown subsection now fails the build instead of shipping a dead link."""
    targets = {}
    for hid, inner in re.findall(r'<h[23] id="([^"]+)">(.*?)</h[23]>', html, flags=re.DOTALL):
        m = re.match(r"([A-Z])\.(\d+)\b", _TAG_TEXT_RE.sub("", inner).strip())
        if m:
            targets.setdefault(f"{m.group(1)}.{m.group(2)}", hid)
    pat = re.compile(r"\((Demostración|Verificación|Formalización):\s*Apéndice\s+([A-Z])\.(\d+)")
    missing = []

    def repl(m: re.Match) -> str:
        kind, apx, n = m.group(1), m.group(2), m.group(3)
        target = targets.get(f"{apx}.{n}")
        if target is None:
            missing.append(f"Apéndice {apx}.{n}")
            return m.group(0)
        return f'(<a class="proof-jump" href="#{target}">{kind}: Apéndice {apx}.{n}</a>'

    out = pat.sub(repl, html)
    if missing:
        raise SystemExit(f"proof pointers to subsections with no header: {sorted(set(missing))}")
    return out


def split_blockquotes(html: str):
    """Split into alternating (outside, blockquote) chunks so xref-linking can
    skip the inside of blockquotes (proofs/statements shouldn't self-link)."""
    parts = re.split(r"(<blockquote.*?</blockquote>)", html, flags=re.DOTALL)
    return parts  # even indices = outside text, odd = blockquote html


def autolink_xrefs(html: str, label_ids: dict[str, str], sec_map: dict, apx_map: dict) -> str:
    parts = split_blockquotes(html)

    def link_labels(text: str) -> str:
        def repl(m: re.Match) -> str:
            full = f"{m.group(1)} {m.group(2)}"
            target = label_ids.get(full)
            if not target:
                return m.group(0)
            return f'<a class="xref" href="#{target}">{full}</a>'

        return LABEL_RE.sub(repl, text)

    def link_sections(text: str) -> str:
        def repl(m: re.Match) -> str:
            num = m.group(1)
            target = sec_map.get(num)
            if not target:
                return m.group(0)
            return f'<a class="xref" href="#{target}">§{num}</a>'

        return re.sub(r"§(\d+(?:\.\d+)*)", repl, text)

    def link_apx(text: str) -> str:
        def repl(m: re.Match) -> str:
            letter = m.group(1)
            target = apx_map.get(letter)
            if not target:
                return m.group(0)
            return f'<a class="xref" href="#{target}">Apéndice {letter}</a>'

        return re.sub(r"Apéndice\s+([A-Z])\b(?!\.\d)", repl, text)

    for i in range(0, len(parts), 2):  # only outside-blockquote chunks
        t = parts[i]
        t = link_labels(t)
        t = link_sections(t)
        t = link_apx(t)
        parts[i] = t
    return "".join(parts)


def build_sidebar(flat_toc) -> str:
    items = []
    for depth, hid, name in flat_toc:
        if depth > 1:
            continue
        cls = "toc-l1" if depth == 0 else "toc-l2"
        items.append(f'<li class="{cls}"><a href="#{hid}">{name}</a></li>')
    return "<ul>" + "".join(items) + "</ul>"


_HEADING_NUMBER = re.compile(r"(?:Apéndice\s+)?([A-Z]?\.?\d+(?:\.\d+)*|[A-Z])\b")


def heading_number(inner_html: str) -> str | None:
    """«2.1», «F.1», «E» or «Resumen» from a heading's text: the stable part of a heading."""
    text = re.sub(r"<[^>]+>", "", inner_html).strip()
    if text.startswith("Resumen"):
        return "Resumen"
    m = _HEADING_NUMBER.match(text)
    return m.group(1) if m else None


def chip_labs() -> dict[str, str]:
    """PAPER_LAB_CHIPS resolved from registry ids to heading numbers ('4.5' -> 'reglas-lab')."""
    import paper_refs

    displays = {uid[:8]: d for uid, d in paper_refs.displays().items()}
    out = {}
    for key, lab in nav_map.PAPER_LAB_CHIPS.items():
        if key == "resumen":
            out["Resumen"] = lab
            continue
        if key not in displays:
            raise KeyError(f"PAPER_LAB_CHIPS: {key} is not a registry id")
        out[displays[key].removeprefix("§").removeprefix("Apéndice ").strip()] = lab
    return out


def inject_paper_lab_chips(html: str) -> str:
    """Inject '▶ probalo en el lab' chips after headings that have a corresponding lab."""
    lab_for_number = chip_labs()

    def repl(m: re.Match) -> str:
        tag, hid, inner = m.group(1), m.group(2), m.group(3)
        lab_slug = lab_for_number.get(heading_number(inner) or "")
        # only a lab of the paper's own layer or below (STYLE_GUIDE §XXV)
        if lab_slug and nav_map.layer_of(lab_slug) >= 3:
            entry = nav_map.entry_for(lab_slug)
            chip = (
                f'<a class="lab-chip" href="{lab_slug}.html" '
                f'title="Abrir {entry["title"]}">▶ probalo en el lab</a>'
            )
            return f'<{tag} id="{hid}">{inner}</{tag}>' + chip
        return m.group(0)

    # Match <h2 id="...">...</h2> or <h3 id="...">...</h3>
    html = re.sub(
        r'<(h[23])\s+id="([^"]+)">(.*?)</\1>',
        repl,
        html,
        flags=re.DOTALL,
    )
    return html


def stale_chip_keys(html: str) -> list[str]:
    """PAPER_LAB_CHIPS keys that match no heading of the built paper.

    The keys were pandoc heading slugs typed by hand: an accent dropped from one left §4.3 and
    §4.4 without their chip, and a renamed §4.5 broke the build (2026-11-12). They are registry
    ids now, matched by heading number; main() still makes an unmatched one a build error.
    """
    numbers = {heading_number(m) for m in re.findall(r'<h[23]\s+id="[^"]+">(.*?)</h[23]>', html, re.S)}
    return [k for k in chip_labs() if k not in numbers]


def main() -> int:
    md_text = SRC.read_text(encoding="utf-8")
    meta, html = build_body_html(md_text)

    html, flat_toc, sec_map, apx_map = retag_headers(html)
    html, label_ids = tag_theorem_blocks(html)
    html = link_demostracion_pointers(html)
    html = autolink_xrefs(html, label_ids, sec_map, apx_map)
    html = inject_paper_lab_chips(html)
    stale = stale_chip_keys(html)
    if stale:
        raise SystemExit("PAPER_LAB_CHIPS: claves sin encabezado en paper.html: " + ", ".join(stale))

    sidebar = build_sidebar(flat_toc)

    title = meta.get("title", "")
    author = meta.get("author", "")
    date = meta.get("date", "")
    lang = meta.get("lang", "es")

    # Use string replace for values that may contain curly braces
    out = (
        TEMPLATE.replace("{lang}", lang)
        .replace("{title}", title)
        .replace("{byline}", " · ".join(x for x in (author, date) if x))
        .replace("{author}", author)
        .replace("{date}", date)
        .replace("{katex_css}", inline_katex_css())
        .replace("{sidebar}", sidebar)
        .replace("{toolbar_links}", toolbar_links())
        .replace("{pdf_link}", f'      <a class="tb-link" href="{lab_theme.asset_href("paper.pdf")}" rel="noopener" '
                 'title="Descargar el paper en PDF">⭳ PDF' + (" (desactualizado)" if nav_map.paper_pdf_stale() else "") + '</a>\n' if nav_map.paper_pdf_available() else "")
        .replace("{body}", html)
    )
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    OUT_HTML.write_text(out, encoding="utf-8")
    print(
        f"wrote {OUT_HTML}  ({len(label_ids)} enunciados navegables, "
        f"{len(sec_map)} secciones, {len(apx_map)} apéndices)"
    )
    return 0


TEMPLATE = """<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<link rel="icon" type="image/svg+xml" href="favicon.svg">
<script>(function(){var t=localStorage.getItem('libertad-theme');if(t)document.documentElement.setAttribute('data-theme',t);})();</script>
<style>
{katex_css}
</style>
<style>
  :root {
    --bg:#fbfaf7; --panel:#ffffff; --ink:#1a1a1a; --muted:#6b6255; --rule:#e3e1da;
    --accent:#8a3b2f; --accent-soft:#f4e6e1; --code-bg:#f1efe9; --shadow:rgba(0,0,0,.06);
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
  }
  :root[data-theme="dark"] {
    --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
    --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a; --shadow:rgba(0,0,0,.4);
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
  }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) {
      --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
      --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a; --shadow:rgba(0,0,0,.4);
      --font-display: 'Fraunces', Georgia, serif;
      --font-body: 'DM Sans', -apple-system, sans-serif;
    }
  }
  * { box-sizing: border-box; }
  /* Sin scroll-behavior:smooth global: pelea con el reposicionamiento
     programático del salto inicial a #hash (ver rescroll() más abajo). Los
     saltos por click sí son suaves — se hacen a mano en JS. */
  body {
    margin: 0; background: var(--bg); color: var(--ink);
    font-family: Georgia, "Times New Roman", serif; font-size: 16px; line-height: 1.65;
  }
  .shell { display: grid; grid-template-columns: 280px minmax(0,780px) 1fr; gap: 2rem;
            max-width: 1400px; margin: 0 auto; padding: 0 1.5rem; }
  nav.sidebar {
    position: sticky; top: 0; align-self: start; height: 100vh; overflow-y: auto;
    padding: 1.5rem 0.5rem 1.5rem 0; font-family: -apple-system, sans-serif; font-size: 13.5px;
  }
  nav.sidebar ul { list-style: none; margin: 0; padding: 0; }
  nav.sidebar li { margin: 0; }
  nav.sidebar li.toc-l1 { margin-top: .6rem; }
  nav.sidebar li.toc-l1 > a { font-weight: 700; }
  nav.sidebar li.toc-l2 { padding-left: 1rem; }
  nav.sidebar a {
    display: block; padding: .2rem .5rem; border-radius: 5px; color: var(--muted);
    text-decoration: none; line-height: 1.3;
  }
  nav.sidebar a:hover { background: var(--accent-soft); color: var(--ink); }
  nav.sidebar a.active { background: var(--accent-soft); color: var(--accent); font-weight: 600; }
  main { padding: 2rem 0 6rem; min-width: 0; }
  .toolbar {
    position: sticky; top: 0; z-index: 10; background: var(--bg); padding: .8rem 0;
    display: flex; gap: .6rem; align-items: center; flex-wrap: wrap;
    border-bottom: 1px solid var(--rule); margin-bottom: 1.5rem; font-family: -apple-system, sans-serif;
  }
  .toolbar input[type=search] {
    flex: 1; min-width: 10rem; padding: .5rem .8rem; border-radius: 8px; border: 1px solid var(--rule);
    background: var(--panel); color: var(--ink); font-size: 14px;
  }
  .toolbar button, .toolbar a.tb-link {
    padding: .5rem .7rem; border-radius: 8px; border: 1px solid var(--rule);
    background: var(--panel); color: var(--ink); cursor: pointer; font-size: 13px;
    text-decoration: none; white-space: nowrap;
  }
  .toolbar button:hover, .toolbar a.tb-link:hover { background: var(--accent-soft); }
  .search-count { font-size: 12px; color: var(--muted); min-width: 3.5em; text-align: center; }
  mark.hit { background: #ffe08a; color: #111; }
  mark.hit.current { background: var(--accent); color: #fff; }
  header.title { text-align: center; margin: 0 0 2.5em; }
  header.title h1 { font-size: 1.9rem; line-height: 1.3; margin: 0 0 .6em; font-weight: 700; }
  header.title .byline { color: var(--muted); font-size: .95rem; font-family: -apple-system, sans-serif; }
  header.title .rule { width: 3.5em; border-top: 2px solid var(--accent); margin: 1em auto; }
  h1, h2, h3 { scroll-margin-top: 5.5rem; }
  h2 { font-size: 1.5rem; margin: 2.4em 0 .8em; padding-top: .6em; border-top: 1px solid var(--rule); font-weight: 700; }
  h2:first-of-type { border-top: none; padding-top: 0; }
  h3 { font-size: 1.15rem; margin: 1.8em 0 .6em; font-weight: 700; color: var(--accent); }
  p { margin: 0 0 1em; }
  a { color: var(--accent); }
  a.xref { text-decoration: underline dotted; text-underline-offset: 3px; }
  a.proof-jump { font-style: italic; }
  a.proof-jump::after { content: " ↴"; }
  code { font-family: "SF Mono", Menlo, monospace; font-size: .88em; background: var(--code-bg);
          padding: .1em .35em; border-radius: 4px; }
  blockquote.thm {
    margin: 1.4em 0; padding: 1em 1.3em; border-left: 3px solid var(--accent);
    background: var(--panel); border-radius: 0 10px 10px 0; box-shadow: 0 1px 3px var(--shadow);
    scroll-margin-top: 5.5rem; transition: background .6s;
  }
  blockquote.thm:target { background: var(--accent-soft); }
  blockquote:not(.thm) {
    margin: 1em 0; padding: .6em 1.1em; border-left: 2.5px solid var(--rule);
    color: var(--muted);
  }
  blockquote p:last-child { margin-bottom: 0; }
  table { border-collapse: collapse; width: 100%; margin: 1.2em 0; font-size: .92em;
           display: block; overflow-x: auto; }
  th, td { text-align: left; padding: .5em .7em; border-bottom: 1px solid var(--rule); vertical-align: top; }
  thead th { border-bottom: 2px solid var(--muted); }
  figure { margin: 1.5em auto; text-align: center; }
  figure img { max-width: 100%; height: auto; border-radius: 8px; }
  figure img[loading="lazy"].visible { opacity: 1; }
  .katex-display.visible { opacity: 1; }
  figcaption { font-size: .85rem; color: var(--muted); text-align: left; margin-top: .6em;
                font-family: -apple-system, sans-serif; line-height: 1.5; }
  hr { border: none; border-top: 1px solid var(--rule); margin: 2em 0; }
  .katex-display { margin: 1em 0; overflow-x: auto; overflow-y: hidden; }
  .footnote { font-size: .85rem; }
  .lab-chip {
    display: inline-block; margin-left: .75em; padding: .15em .6em;
    font-size: .8rem; font-family: var(--font-body); color: var(--accent);
    background: var(--accent-soft); border-radius: 999px; text-decoration: none;
    vertical-align: middle; opacity: .85; transition: opacity .2s, background .2s;
  }
  .lab-chip:hover { opacity: 1; background: var(--accent); color: #fff; }
  #right-rail { position: sticky; top: 1.5rem; align-self: start; padding-top: 6.2rem; }
  @media (max-width: 1150px) { #right-rail { display: none; } }
  @media (max-width: 880px) {
    .shell { grid-template-columns: 1fr; }
    nav.sidebar { position: static; height: auto; border-bottom: 1px solid var(--rule); margin-bottom: 1rem; }
  }
  #back-to-top {
    position: fixed; bottom: 1.5rem; right: 1.5rem; width: 42px; height: 42px; border-radius: 50%;
    background: var(--accent); color: #fff; border: none; cursor: pointer; font-size: 18px;
    box-shadow: 0 2px 8px var(--shadow); opacity: 0; pointer-events: none; transition: opacity .2s;
  }
  #back-to-top.show { opacity: 1; pointer-events: auto; }
</style>
</head>
<body>
<div class="shell">
  <nav class="sidebar" id="sidebar">{sidebar}</nav>
  <main id="main">
    <div class="toolbar">
      <button id="theme-toggle" title="Modo claro/oscuro" aria-label="Alternar modo claro/oscuro">◐</button>
      <input type="search" id="search-box" placeholder="Buscar en el paper… (Enter = siguiente)">
      <span class="search-count" id="search-count"></span>
{pdf_link}      <a class="tb-link" href="index.html" title="Punto de entrada">⌂ Portada</a>
{toolbar_links}
      <a class="tb-link" href="coq/index.html" rel="noopener">Coq interactivo</a>
    </div>
    <header class="title">
      <h1>{title}</h1>
      <div class="rule"></div>
      <div class="byline">{byline}</div>
    </header>
    {body}
  </main>
  <div id="right-rail"></div>
</div>
<button id="back-to-top" title="Volver arriba">↑</button>
<script>
(function() {
  // --- Tema persistente (toggle only; restore happens in <head>) ---
  var root = document.documentElement;
  document.getElementById('theme-toggle').addEventListener('click', function() {
    var cur = root.getAttribute('data-theme');
    var next = cur === 'dark' ? 'light' : (cur === 'light' ? 'dark' : (matchMedia('(prefers-color-scheme: dark)').matches ? 'light' : 'dark'));
    root.setAttribute('data-theme', next);
    localStorage.setItem('libertad-theme', next);
  });

  // --- Scroll-spy: resalta la sección activa en el sidebar ---
  var links = Array.prototype.slice.call(document.querySelectorAll('nav.sidebar a'));
  var headers = links.map(function(a) { return document.getElementById(a.getAttribute('href').slice(1)); })
                      .filter(Boolean);
  function onScroll() {
    var y = window.scrollY + 90;
    var activeIdx = 0;
    for (var i = 0; i < headers.length; i++) {
      if (headers[i].offsetTop <= y) activeIdx = i;
    }
    links.forEach(function(a, i) { a.classList.toggle('active', i === activeIdx); });
    document.getElementById('back-to-top').classList.toggle('show', window.scrollY > 600);
  }
  document.addEventListener('scroll', onScroll, {passive: true});
  onScroll();
  document.getElementById('back-to-top').addEventListener('click', function() {
    window.scrollTo({top: 0, behavior: 'smooth'});
  });

  // --- Navegación interna: siempre a mano, siempre suave, nunca la nativa ---
  // (la nativa + `scroll-behavior:smooth` en un documento tan grande, con
  // fuentes/figuras embebidas que siguen acomodando layout un momento
  // después del salto, deja el scroll a mitad de camino la primera vez).
  function flash(id) {
    var el = document.getElementById(id);
    if (!el) return;
    el.style.transition = 'none';
    el.style.boxShadow = '0 0 0 3px var(--accent)';
    requestAnimationFrame(function() {
      el.style.transition = 'box-shadow 1.2s';
      requestAnimationFrame(function() { el.style.boxShadow = ''; });
    });
  }
  function jumpTo(id, smooth) {
    var el = document.getElementById(id);
    if (!el) return;
    el.scrollIntoView({block: 'start', behavior: smooth ? 'smooth' : 'auto'});
    flash(id);
  }
  document.addEventListener('click', function(e) {
    var a = e.target.closest('a.xref, a.proof-jump, nav.sidebar a, a[href^="#"]');
    if (!a) return;
    var href = a.getAttribute('href');
    if (!href || href.charAt(0) !== '#' || href.length < 2) return;
    e.preventDefault();
    jumpTo(href.slice(1), true);
    history.pushState(null, '', href);
  });
  // Salto inicial por #hash en la URL: se espera a que layout/fuentes se
  // asienten y se corrige la posición un par de veces (instantáneo, sin
  // animar) hasta que dos frames seguidos coincidan.
  if (location.hash && location.hash.length > 1) {
    var id = location.hash.slice(1);
    var stable = 0, lastY = -1, tries = 0;
    function settle() {
      var el = document.getElementById(id);
      if (!el) return;
      el.scrollIntoView({block: 'start', behavior: 'auto'});
      var y = Math.round(window.scrollY);
      stable = (y === lastY) ? stable + 1 : 0;
      lastY = y; tries++;
      if (stable < 2 && tries < 30) requestAnimationFrame(settle);
      else flash(id);
    }
    if (document.fonts && document.fonts.ready) {
      document.fonts.ready.then(function() { requestAnimationFrame(settle); });
    } else {
      requestAnimationFrame(settle);
    }
  }

  // --- Búsqueda en el cliente ---
  var searchBox = document.getElementById('search-box');
  var countEl = document.getElementById('search-count');
  var main = document.getElementById('main');
  var marks = [], idx = -1;

  function clearMarks() {
    marks.forEach(function(m) {
      var parent = m.parentNode;
      parent.replaceChild(document.createTextNode(m.textContent), m);
      parent.normalize();
    });
    marks = []; idx = -1;
  }

  function walkTextNodes(node, term, out) {
    if (node.nodeType === 3) {
      var text = node.nodeValue;
      var low = text.toLowerCase();
      var pos = low.indexOf(term);
      if (pos !== -1) out.push(node);
    } else if (node.nodeType === 1 &&
                node.tagName !== 'SCRIPT' && node.tagName !== 'STYLE' &&
                !node.classList.contains('katex')) {
      for (var i = 0; i < node.childNodes.length; i++) walkTextNodes(node.childNodes[i], term, out);
    }
  }

  function doSearch(term) {
    clearMarks();
    if (!term) { countEl.textContent = ''; return; }
    term = term.toLowerCase();
    var hits = [];
    walkTextNodes(main, term, hits);
    hits.forEach(function(node) {
      var text = node.nodeValue;
      var low = text.toLowerCase();
      var frag = document.createDocumentFragment();
      var last = 0, pos;
      while ((pos = low.indexOf(term, last)) !== -1) {
        frag.appendChild(document.createTextNode(text.slice(last, pos)));
        var m = document.createElement('mark');
        m.className = 'hit';
        m.textContent = text.slice(pos, pos + term.length);
        frag.appendChild(m);
        marks.push(m);
        last = pos + term.length;
      }
      frag.appendChild(document.createTextNode(text.slice(last)));
      node.parentNode.replaceChild(frag, node);
    });
    countEl.textContent = marks.length ? ('0/' + marks.length) : 'sin resultados';
    if (marks.length) gotoMark(0);
  }

  function gotoMark(i) {
    if (!marks.length) return;
    if (idx >= 0) marks[idx].classList.remove('current');
    idx = (i + marks.length) % marks.length;
    marks[idx].classList.add('current');
    marks[idx].scrollIntoView({block: 'center', behavior: 'smooth'});
    countEl.textContent = (idx + 1) + '/' + marks.length;
  }

  var debounce;
  searchBox.addEventListener('input', function() {
    clearTimeout(debounce);
    var v = searchBox.value;
    debounce = setTimeout(function() { doSearch(v); }, 200);
  });
  searchBox.addEventListener('keydown', function(e) {
    if (e.key === 'Enter') { e.preventDefault(); gotoMark(idx + (e.shiftKey ? -1 : 1)); }
    if (e.key === 'Escape') { searchBox.value = ''; clearMarks(); countEl.textContent = ''; searchBox.blur(); }
  });
  document.addEventListener('keydown', function(e) {
    if ((e.key === '/' || (e.metaKey && e.key === 'k')) && document.activeElement !== searchBox) {
      e.preventDefault(); searchBox.focus();
    }
  });

  // IntersectionObserver for lazy-loading images (fade-in on scroll)
  if ('IntersectionObserver' in window) {
    var observer = new IntersectionObserver(function(entries) {
      entries.forEach(function(entry) {
        if (entry.isIntersecting) {
          entry.target.classList.add('visible');
          observer.unobserve(entry.target);
        }
      });
    }, { rootMargin: '100px' });
    document.querySelectorAll('figure img[loading="lazy"]').forEach(function(img) {
      img.style.opacity = '0';
      img.style.transition = 'opacity 0.6s ease';
      observer.observe(img);
    });
    // Also observe math-heavy sections for progressive rendering hint
    document.querySelectorAll('.katex-display').forEach(function(el) {
      el.style.opacity = '0';
      el.style.transition = 'opacity 0.4s ease';
      observer.observe(el);
    });
  }

window.__ready = true;

  // --- Service Worker for offline support (file:// compatible) ---
  if ('serviceWorker' in navigator && location.protocol === 'http:') {
    navigator.serviceWorker.register('sw.js').catch(function(err) {
      console.log('Service Worker registration failed:', err);
    });
  }
})();
</script>
</body>
</html>
"""


if __name__ == "__main__":
    raise SystemExit(main())
