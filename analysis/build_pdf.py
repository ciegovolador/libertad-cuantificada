#!/usr/bin/env python3
"""Render manuscript/paper.md to a publication-quality PDF with real math.

Pipeline (regenerable, convención del repo):
    manuscript/paper.md
      -> strip YAML front matter (title/author/date)
      -> protect math ($…$, $$…$$) and figures from the Markdown pass
      -> Markdown -> HTML (tables, footnotes, smartypants)
      -> restore math (typeset by KaTeX) and figures (base64-embedded)
      -> self-contained HTML in artifacts/paper.html
      -> Chromium (Playwright) prints -> artifacts/paper.pdf

Usage:
    python analysis/build_pdf.py            # writes artifacts/paper.{html,pdf}
    python analysis/build_pdf.py --html     # HTML only (skip the PDF step)

make-pdf (gstack) is a memo tool: no math, no YAML, no local images. This builder
exists because the paper is math-heavy. KaTeX is loaded from a CDN at print time;
network is required only for the PDF step.
"""
import base64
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


def figure_html(alt: str, src: str, width: str | None) -> str:
    """Base64-embed a local image as a <figure>; keep $…$ in the caption for KaTeX."""
    path = (SRC.parent / src).resolve()
    data = base64.b64encode(path.read_bytes()).decode()
    mime = "image/png" if path.suffix == ".png" else "image/svg+xml"
    caption = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", alt)
    w = f" style=\"width:{width}\"" if width else ""
    return (
        f'<figure><img alt="figura" src="data:{mime};base64,{data}"{w}>'
        f"<figcaption>{caption}</figcaption></figure>"
    )


def build_html(md_text: str) -> str:
    meta, body = parse_front_matter(md_text)

    figures: list[str] = []

    def stash_figure(m: re.Match) -> str:
        alt, src, attrs = m.group(1), m.group(2), m.group(3) or ""
        width = None
        wm = re.search(r"width\s*=\s*(\d+%?)", attrs)
        if wm:
            width = wm.group(1)
        figures.append(figure_html(alt, src, width))
        return f"zzfigzz{len(figures) - 1}zz"

    body = re.sub(r"!\[(.*?)\]\((.*?)\)(\{[^}]*\})?", stash_figure, body)

    disp: list[str] = []
    inl: list[str] = []
    body = re.sub(r"\$\$(.+?)\$\$",
                  lambda m: disp.append(m.group(1)) or f"zzmathdispzz{len(disp)-1}zz",
                  body, flags=re.DOTALL)
    body = re.sub(r"\$([^$\n]+?)\$",
                  lambda m: inl.append(m.group(1)) or f"zzmathinlzz{len(inl)-1}zz",
                  body)

    html = markdown.markdown(
        body, extensions=["tables", "footnotes", "smarty", "attr_list", "sane_lists"]
    )

    for i, tex in enumerate(disp):
        html = html.replace(f"zzmathdispzz{i}zz", f"$${tex}$$")
    for i, tex in enumerate(inl):
        html = html.replace(f"zzmathinlzz{i}zz", f"${tex}$")
    for i, fig in enumerate(figures):
        html = html.replace(f"<p>zzfigzz{i}zz</p>", fig).replace(f"zzfigzz{i}zz", fig)

    title = meta.get("title", "")
    author = meta.get("author", "")
    date = meta.get("date", "")
    lang = meta.get("lang", "es")

    return TEMPLATE.format(
        lang=lang, title=title, author=author, date=date, body=html
    )


TEMPLATE = """<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<title>{title}</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css">
<script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.js"></script>
<script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/contrib/auto-render.min.js"></script>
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
  h2 {{ font-size: 12.5pt; margin: 1.5em 0 .5em; font-weight: 700; hyphens: none; }}
  h2:first-of-type {{ margin-top: 0; }}
  p {{ margin: 0 0 .7em; orphans: 2; widows: 2; }}
  a {{ color: inherit; text-decoration: none; }}
  code {{ font-family: "DejaVu Sans Mono", Menlo, monospace; font-size: .88em;
          background: #f4f4f2; padding: .05em .3em; border-radius: 3px; }}
  blockquote {{
    margin: 1em 0; padding: .5em 1.1em; border-left: 2.5px solid #bbb;
    background: #fafaf8; color: #222; break-inside: avoid;
  }}
  blockquote p:last-child {{ margin-bottom: 0; }}
  table {{ border-collapse: collapse; width: 100%; margin: 1em 0; font-size: 10pt;
           break-inside: avoid; }}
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
  window.addEventListener('load', function () {{
    try {{
      renderMathInElement(document.body, {{
        delimiters: [
          {{left: '$$', right: '$$', display: true}},
          {{left: '$', right: '$', display: false}}
        ],
        throwOnError: false
      }});
    }} catch (e) {{ console.error(e); }}
    window.__ready = true;
  }});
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
    return r.returncode


if __name__ == "__main__":
    raise SystemExit(main())
