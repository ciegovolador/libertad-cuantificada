#!/usr/bin/env python3
"""Render manuscript/paper.md to a publication-quality PDF with real math.

Pipeline (regenerable, convención del repo):
    manuscript/paper.md
      -> strip YAML front matter (title/author/date)
      -> protect math ($…$, $$…$$) and figures from the Markdown pass
      -> Markdown -> HTML (tables, footnotes, smartypants)
      -> restore math: rendered server-side to HTML by KaTeX (Node, _render_katex.mjs)
         and figures (base64-embedded)
      -> fully self-contained HTML in artifacts/paper.html (KaTeX CSS+fonts inlined
         as base64 — no CDN, works fully offline, safe to publish behind a strict CSP)
      -> Chromium (Playwright) prints -> artifacts/paper.pdf

Usage:
    python analysis/build_pdf.py            # writes artifacts/paper.{html,pdf}
    python analysis/build_pdf.py --html     # HTML only (skip the PDF step)

make-pdf (gstack) is a memo tool: no math, no YAML, no local images. This builder
exists because the paper is math-heavy.

Node setup (once): `cd analysis && npm install` (installs katex; see package.json).

Math is rendered server-side (one `node _render_katex.mjs` subprocess call per
build, batched) rather than shipping katex.js + auto-render to scan the rendered
page for `$...$` pairs client-side. The client-side scanner is not reliable on a
document this math-dense: it matches delimiters by regex over the flattened page
text, and a single stray/unclosed pair can silently swallow unrelated content
between it and the next `$` with no visible error. Rendering each protected span
independently, before it's ever concatenated into page text, removes the failure
mode entirely.
"""
import base64
import json
import re
import subprocess
import sys
from pathlib import Path

import markdown

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "manuscript" / "paper.md"
OUT_HTML = ROOT / "artifacts" / "paper.html"
OUT_PDF = ROOT / "artifacts" / "paper.pdf"
RENDER = Path(__file__).resolve().parent / "_render_pdf.mjs"
RENDER_KATEX = Path(__file__).resolve().parent / "_render_katex.mjs"
KATEX_DIST = Path(__file__).resolve().parent / "node_modules" / "katex" / "dist"


def render_katex_batch(items: list[dict]) -> list[str]:
    """Render a batch of {"type": "inline"|"display", "tex": str} via Node/KaTeX."""
    if not items:
        return []
    r = subprocess.run(
        ["node", str(RENDER_KATEX)],
        input=json.dumps(items), capture_output=True, text=True, check=True,
    )
    return json.loads(r.stdout)


def inline_katex_css() -> str:
    """Read KaTeX's stylesheet and inline its woff2 fonts as base64 data URIs."""
    css = (KATEX_DIST / "katex.min.css").read_text(encoding="utf-8")

    def replace_src(m: re.Match) -> str:
        entries = re.findall(r'url\(([^)]+)\)\s*format\("([^"]+)"\)', m.group(1))
        parts = []
        for url_part, fmt in entries:
            if fmt != "woff2":
                continue
            path = KATEX_DIST / url_part.lstrip("./")
            data = base64.b64encode(path.read_bytes()).decode()
            parts.append(f'url(data:font/woff2;base64,{data}) format("woff2")')
        return "src: " + ",\n       ".join(parts) + ";"

    return re.sub(r"src:\s*([^;]+);", replace_src, css)


def parse_front_matter(text: str) -> tuple[dict, str]:
    meta: dict[str, str] = {}
    if text.startswith("---"):
        end = text.find("\n---", 3)
        if end != -1:
            block = text[3:end].strip()
            body = text[end + 4:].lstrip("\n")
            for line in block.splitlines():
                if ":" in line:
                    k, v = line.split(":", 1)
                    meta[k.strip()] = v.strip().strip('"').strip("'")
            return meta, body
    return meta, text


def figure_html(caption_html: str, src: str, width: str | None, lazy: bool = True) -> str:
    """Base64-embed a local image as a <figure>; caption_html has math already rendered.

    `lazy=True` (the web build's default) pairs with build_web.py's
    IntersectionObserver fade-in — real browser scrolling triggers it. The
    PDF build passes `lazy=False`: Playwright's printToPDF renders the whole
    page without ever scrolling it into view, so a lazy `<img>` never decodes
    and prints as blank space under a caption that still renders fine (plain
    text, no loading state) — silently missing figures with no error anywhere
    in the pipeline. Since these are base64 data URIs already inlined in the
    page (no network fetch to defer), lazy-loading buys nothing for print.
    """
    path = (SRC.parent / src).resolve()
    data = base64.b64encode(path.read_bytes()).decode()
    mime = "image/png" if path.suffix == ".png" else "image/svg+xml"
    caption = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", caption_html)
    w = f" style=\"width:{width}\"" if width else ""
    loading_attr = ' loading="lazy"' if lazy else ""
    return (
        f'<figure><img alt="figura" src="data:{mime};base64,{data}"{w}{loading_attr}>'
        f"<figcaption>{caption}</figcaption></figure>"
    )


def build_html(md_text: str) -> str:
    meta, body = parse_front_matter(md_text)

    disp: list[str] = []
    inl: list[str] = []
    # Display math ($$...$$) is extracted first and may span newlines (DOTALL);
    # inline math ($...$) must live on a single source line — a $...$ that wraps
    # across a line break is the one shape this pass can't safely isolate, since
    # a bare "$" mid-document is otherwise ambiguous. (Enforced document-wide by
    # normalizing the source; see the restructuring commit.)
    #
    # A display block that spans multiple lines of a Markdown blockquote (every
    # continuation line prefixed with "> ") captures those literal "> " markers
    # inside the TeX string, since DOTALL matches straight through them. KaTeX
    # then either errors or renders the ">" as a relational operator — strip
    # "\n" + optional blockquote markers back down to a single space so the
    # extracted TeX reads as if it were one line, regardless of how the source
    # is hand-wrapped inside a blockquote.

    figures: list[tuple[str, str, str | None]] = []  # (caption template, src, width)

    def stash_figure(m: re.Match) -> str:
        alt, src, attrs = m.group(1), m.group(2), m.group(3) or ""
        width = None
        wm = re.search(r"width\s*=\s*(\d+%?)", attrs)
        if wm:
            width = wm.group(1)
        # Captions are plain text (never spans a line break), so inline math in
        # them is safe to protect with the same single-line regex as the body.
        caption = re.sub(r"\$([^$\n]+?)\$",
                          lambda mm: inl.append(mm.group(1)) or f"zzmathinlzz{len(inl)-1}zz",
                          alt)
        figures.append((caption, src, width))
        return f"zzfigzz{len(figures) - 1}zz"

    body = re.sub(r"!\[(.*?)\]\((.*?)\)(\{[^}]*\})?", stash_figure, body)

    def stash_display(m: re.Match) -> str:
        tex = re.sub(r"\n\s*>?\s*", " ", m.group(1)).strip()
        disp.append(tex)
        return f"zzmathdispzz{len(disp)-1}zz"

    body = re.sub(r"\$\$(.+?)\$\$", stash_display, body, flags=re.DOTALL)
    body = re.sub(r"\$([^$\n]+?)\$",
                  lambda m: inl.append(m.group(1)) or f"zzmathinlzz{len(inl)-1}zz",
                  body)

    html = markdown.markdown(
        body, extensions=["tables", "footnotes", "smarty", "attr_list", "sane_lists"]
    )

    batch = ([{"type": "display", "tex": t} for t in disp]
             + [{"type": "inline", "tex": t} for t in inl])
    rendered = render_katex_batch(batch)
    rendered_disp = rendered[:len(disp)]
    rendered_inl = rendered[len(disp):]

    for i, rh in enumerate(rendered_disp):
        html = html.replace(f"<p>zzmathdispzz{i}zz</p>", rh).replace(f"zzmathdispzz{i}zz", rh)
    for i, rh in enumerate(rendered_inl):
        html = html.replace(f"zzmathinlzz{i}zz", rh)

    for i, (caption, src, width) in enumerate(figures):
        for j, rh in enumerate(rendered_inl):
            caption = caption.replace(f"zzmathinlzz{j}zz", rh)
        fig = figure_html(caption, src, width, lazy=False)
        html = html.replace(f"<p>zzfigzz{i}zz</p>", fig).replace(f"zzfigzz{i}zz", fig)

    title = meta.get("title", "")
    author = meta.get("author", "")
    date = meta.get("date", "")
    lang = meta.get("lang", "es")

    return TEMPLATE.format(
        lang=lang, title=title, author=author, date=date, body=html,
        katex_css=inline_katex_css(),
    )


TEMPLATE = """<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<title>{title}</title>
<style>
{katex_css}
</style>
<style>
  :root {{ --ink:#111; --muted:#555; --rule:#ddd; }}
  @page {{ size: letter; margin: 1in; }}
  html {{ -webkit-print-color-adjust: exact; print-color-adjust: exact; }}
  body {{
    font-family: Georgia, "Times New Roman", serif;
    font-size: 10.8pt; line-height: 1.5; color: var(--ink);
    text-align: justify; hyphens: auto; margin: 0;
  }}
  header.title {{ text-align: center; margin: 0 0 1.6em; }}
  header.title h1 {{
    font-size: 17pt; line-height: 1.25; margin: 0 0 .5em; font-weight: 700;
    text-align: center; hyphens: none;
  }}
  header.title .byline {{ color: var(--muted); font-size: 10.5pt; }}
  header.title .rule {{ width: 3.2em; border-top: 1px solid var(--ink); margin: .9em auto; }}
  h2, h3, h4 {{
    font-weight: 700; hyphens: none; break-after: avoid; break-inside: avoid;
  }}
  h2 {{ font-size: 12.5pt; margin: 1.5em 0 .5em; }}
  h2:first-of-type {{ margin-top: 0; }}
  h3 {{ font-size: 11.3pt; margin: 1.3em 0 .45em; }}
  h4 {{ font-size: 10.8pt; margin: 1.1em 0 .4em; font-style: italic; }}
  /* A heading is only useful glued to what follows it: break-after:avoid keeps
     it from being stranded alone at the bottom of a page (the browser instead
     carries heading + next block together onto the next page). */
  h2 + *, h3 + *, h4 + * {{ break-before: avoid; }}
  /* orphans/widows: 2 is the standard minimum (never leave a single stray
     line at a page break) — 3 was tried and was too strict: a short
     paragraph that can't fit 3 lines on both sides of a break gets pushed
     whole to the next page instead of splitting, leaving a large blank gap
     on the page it left. */
  p {{ margin: 0 0 .7em; orphans: 2; widows: 2; }}
  a {{ color: inherit; text-decoration: none; }}
  code {{ font-family: "DejaVu Sans Mono", Menlo, monospace; font-size: .88em;
          background: #f4f4f2; padding: .05em .3em; border-radius: 3px; }}
  blockquote {{
    margin: 1em 0; padding: .5em 1.1em; border-left: 2.5px solid #bbb;
    background: #fafaf8; color: #222;
  }}
  /* No break-inside:avoid here on purpose: statements range from 3 lines to
     60+ (e.g. Proposición 8), and forcing an oversized block to stay whole
     pushes it entirely onto the next page, leaving the previous page mostly
     blank. Real typeset math books split long theorem blocks across a page
     break routinely; what must be avoided is a 1-line orphan/widow at the
     split, which orphans/widows below already handles. */
  blockquote p {{ orphans: 2; widows: 2; }}
  blockquote p:last-child {{ margin-bottom: 0; }}
  /* The bold statement label ("Definición N (...).") must not be the last
     line on a page, stranded from the statement it introduces. */
  blockquote > p:first-child {{ break-after: avoid; }}
  /* Same reasoning as blockquote above: a long table (e.g. Apéndice A's
     symbol table) must not be forced whole onto the next page — only
     individual rows are protected from splitting, and the header row
     repeats at the top of each page the table spans (thead's
     display:table-header-group), same as a real book. */
  table {{ border-collapse: collapse; width: 100%; margin: 1em 0; font-size: 10pt; }}
  thead {{ display: table-header-group; }}
  tr {{ break-inside: avoid; }}
  th, td {{ text-align: left; padding: .4em .6em; border-bottom: 1px solid var(--rule);
            vertical-align: top; }}
  thead th {{ border-bottom: 1.5px solid #999; }}
  figure {{ margin: 1.2em auto; text-align: center; break-inside: avoid; }}
  figure img {{ max-width: 100%; height: auto; }}
  figcaption {{ font-size: 9.2pt; color: var(--muted); text-align: left;
                margin-top: .5em; line-height: 1.4; }}
  hr {{ border: none; border-top: 1px solid var(--rule); margin: 1.4em 0; }}
  .katex-display {{ margin: .8em 0; }}
  .footnote {{ font-size: 9.3pt; }}
</style>
</head>
<body>
<header class="title">
  <h1>{title}</h1>
  <div class="rule"></div>
  <div class="byline">{author} · {date}</div>
</header>
{body}
<script>
  // Math is already rendered server-side (see render_katex_batch); nothing to
  // do on load. The flag is kept only because _render_pdf.mjs waits on it.
  window.__ready = true;
</script>
</body>
</html>
"""


def main() -> int:
    html = build_html(SRC.read_text(encoding="utf-8"))
    OUT_HTML.parent.mkdir(exist_ok=True)
    OUT_HTML.write_text(html, encoding="utf-8")
    print(f"wrote {OUT_HTML}")
    if "--html" in sys.argv:
        return 0
    r = subprocess.run(["node", str(RENDER), str(OUT_HTML), str(OUT_PDF)])
    if r.returncode != 0:
        return r.returncode
    # artifacts/paper.pdf is the only build target; artifacts/web/paper.pdf is a
    # copy kept only because the web toolbar's link must stay inside the served
    # artifacts/web/ root (see README's note on not letting `paper.pdf` escape
    # the served directory). Copying it here — inside build_pdf.py itself,
    # unconditionally, every run — instead of leaving it to build_all.sh means
    # the two can never silently drift out of sync just because someone (or a
    # future session) reruns this script directly instead of the full
    # orchestrator, which is exactly how they went out of sync today.
    web_copy = OUT_PDF.parent / "web" / OUT_PDF.name
    if web_copy.parent.is_dir():
        web_copy.write_bytes(OUT_PDF.read_bytes())
        print(f"wrote {web_copy} (copy, kept in sync automatically)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
