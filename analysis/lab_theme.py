"""Shared theme for the interactive labs (artifacts/web/*-lab.html).

Single source of truth for DESIGN.md's color/typography system, so a future
palette tweak is a one-file change instead of editing the same ~10-line
:root block in all 6 build_*_lab.py scripts. Keeps the existing `--accent`
variable name (DESIGN.md's "rust") rather than renaming it — 18 existing
`var(--accent...)` call sites across the 6 scripts stay untouched.

Import as a bare module (`import lab_theme`), not `from analysis.lab_theme
import ...` — every build_*_lab.py is invoked as `python analysis/build_x.py`
(see analysis/build_all.sh), which puts this file's own directory at
sys.path[0], so the bare import resolves without any path configuration.
"""

FONT_LINKS = (
    '<link rel="preconnect" href="https://fonts.googleapis.com">\n'
    '<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n'
    '<link href="https://fonts.googleapis.com/css2?family=Fraunces:ital,opsz,wght@0,9..144,400;'
    '0,9..144,600;0,9..144,700;1,9..144,500&family=DM+Sans:wght@400;500;700&display=swap" '
    'rel="stylesheet">'
)

CSS_THEME = r"""  :root {
    --bg:#fbfaf7; --panel:#ffffff; --ink:#1a1a1a; --muted:#666; --rule:#e3e1da;
    --accent:#8a3b2f; --accent-soft:#f4e6e1; --code-bg:#f1efe9;
    --ochre:#c9962e; --ochre-soft:#f7ecd4;
    --wichi:#2f5d8a; --wichi-soft:#e2eaf2;
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
  }
  :root[data-theme="dark"] {
    --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
    --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a;
    --ochre:#e0bb6a; --ochre-soft:#3a3016;
    --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
  }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) {
      --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
      --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a;
      --ochre:#e0bb6a; --ochre-soft:#3a3016;
      --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
    }
  }"""
