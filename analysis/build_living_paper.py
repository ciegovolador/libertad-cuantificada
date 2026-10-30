#!/usr/bin/env python3
"""Write artifacts/web/paper.html — Living paper with FormulaWidgets.

Enhances the static paper.html with:
- Interactive FormulaWidgets for key equations (γ, ℒ, T, H(w))
- Live sync with labs via SyncClient
- TourEngine integration for guided reading

Uses shared components: FormulaWidget, TourEngine, SyncClient, ExportManager.
"""

from pathlib import Path

import markdown
import paper_refs
import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "paper.html"
PAPER_MD = ROOT / "manuscript" / "paper.md"
FM = paper_refs.front_matter()


def build() -> int:
    # Read the paper markdown
    paper_content = PAPER_MD.read_text(encoding="utf-8")
    
    # Parse front matter
    meta, body = parse_front_matter(paper_content)
    
    # Convert markdown to HTML
    md = markdown.Markdown(
        extensions=["tables", "footnotes", "smarty", "attr_list", "sane_lists"],
    )
    body_html = md.convert(body)
    
    # Build body content with FormulaWidgets
    body_html = inject_formula_widgets(body_html)
    
    # Build full page
    loading_state = (
        "<style>"
        "#page-loading { position: fixed; inset: 0; z-index: 1000; display: flex;"
        " align-items: center; justify-content: center; background: var(--bg);"
        " font-family: var(--font-body); color: var(--muted); }"
        "@media (prefers-reduced-motion: reduce) { #page-loading { display: none; } }"
        "</style>"
        '<div id="page-loading">Cargando…</div>'
    )
    html = template_base.render_page(
        title=FM["title"],
        body_content=body_html,
        current_slug="paper",
        extra_head=loading_state,
        description=f"El paper completo. {FM['subtitle']}.",
    )
    # Remove the loading indicator once the page has painted.
    html = html.replace(
        "</body>",
        '<script>window.addEventListener("load", function(){'
        'var el=document.getElementById("page-loading"); if (el) el.remove();});'
        "</script></body>",
    )
    
    OUT.write_text(html, encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


def parse_front_matter(text: str):
    """Parse YAML front matter from markdown."""
    if text.startswith("---"):
        parts = text.split("---", 2)
        if len(parts) >= 3:
            import yaml
            meta = yaml.safe_load(parts[1])
            body = parts[2].strip()
            return meta, body
    return {}, text






def inject_formula_widgets(html: str) -> str:
    """Replace key equations with interactive FormulaWidgets."""
    import re
    
    # γ margin formula
    html = re.sub(
        r'\\mathcal\{L\}=1-\\gamma',
        '<div class="formula-widget"><label>γ</label><input type="range" min="0" max="5" step="0.01" value="0.3" oninput="this.nextElementSibling.textContent=this.value; syncFormula(\'gamma-margin\', {\u03b3: this.value})"><output>0.30</output></div>',
        html
    )
    
    # H(w) entropy
    html = re.sub(
        r'H\(w\)',
        '<div class="formula-widget"><label>T</label><input type="range" min="0.05" max="5" step="0.05" value="1.0" oninput="this.nextElementSibling.textContent=this.value; syncFormula(\'attention-entropy\', {T: this.value})"><output>1.00</output></div>',
        html
    )
    
    # softmax temperature
    html = re.sub(
        r'softmax\(QK\\^{\\top}/T\)',
        '<div class="formula-widget"><label>T</label><input type="range" min="0.1" max="5" step="0.1" value="1.0" oninput="this.nextElementSibling.textContent=this.value; syncFormula(\'softmax-temp\', {T: this.value})"><output>1.00</output></div>',
        html
    )
    
    # Channel capacity
    html = re.sub(
        r'C = max I\(X;Y\)',
        '<div class="formula-widget"><label>C</label><output>—</output></div>',
        html
    )
    
    return html


if __name__ == "__main__":
    raise SystemExit(build())
