#!/usr/bin/env python3
"""Modify builder scripts to link site.css, remove inline duplicates, add touch-action:none.

Run from repo root:  python fix_builders.py
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent
A = ROOT / "analysis"
SITE_LINK = '<link rel="stylesheet" href="site.css">'

def pf(path):
    return A / path


def replace(path, old, new):
    f = pf(path)
    content = f.read_text(encoding="utf-8")
    if old not in content:
        print(f"  WARN: no match in {path}")
        return False
    updated = content.replace(old, new)
    f.write_text(updated, encoding="utf-8")
    print(f"  OK {path}")
    return True


# ────────────────────────────────────────────────────────────
# 1. lab_theme.py — add SITE_CSS_LINK constant
# ────────────────────────────────────────────────────────────
print("=== 1. lab_theme.py ===")
replace("lab_theme.py",
    'FONT_LINKS = (',
    'SITE_CSS_LINK = \'<link rel="stylesheet" href="site.css">\'\n\n\nFONT_LINKS = (',
)

# ────────────────────────────────────────────────────────────
# 2. build_sc_lab.py — placeholder lab (used as template for all 7)
# ────────────────────────────────────────────────────────────
print("\n=== 2. build_sc_lab.py ===")

# Add site.css link after <!--FONT_LINKS-->
replace("build_sc_lab.py",
    '<!--FONT_LINKS-->\n<style>',
    '<!--FONT_LINKS-->\n' + SITE_LINK + '\n<style>',
)

# Remove /*THEME*/ line
replace("build_sc_lab.py",
    '/*THEME*/\n',
    '',
)

# Remove /*NAV_CSS*/ line
replace("build_sc_lab.py",
    '/*NAV_CSS*/\n',
    '',
)

# Remove * { box-sizing: border-box; }
replace("build_sc_lab.py",
    '  * { box-sizing: border-box; }\n',
    '',
)

# Remove full body reset, keep only padding
replace("build_sc_lab.py",
    '  body { margin:0; background:var(--bg); color:var(--ink);\n'
    '    font-family:var(--font-body);\n'
    '    line-height:1.5; padding: 1.5rem 1.25rem 4rem; }',
    '  body { padding: 1.5rem 1.25rem 4rem; }',
)

# Add touch-action:none to the canvas rule
replace("build_sc_lab.py",
    '  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; image-rendering: pixelated;\n'
    '    background: var(--code-bg); display: block; }',
    '  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; image-rendering: pixelated;\n'
    '    background: var(--code-bg); display: block; touch-action: none; }',
)


# ────────────────────────────────────────────────────────────
# 3–8. Remaining lab builders — same pattern
# ────────────────────────────────────────────────────────────
LAB_BUILDERS = [
    ("build_meta_lab.py",     "canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block; }", None),
    ("build_reglas_lab.py",   "canvas { border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block; }", None),
    ("build_ac_lab.py",       "canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; image-rendering: pixelated;\n    background: var(--code-bg); display: block; }", "display: block; }"),  # has life-canvas too
    ("build_ac_blando_lab.py","canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block; }", None),
    ("build_campo_lab.py",    "canvas { border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block;\n    touch-action: none; }", None),  # already has touch-action
    ("build_continuacion_lab.py", "canvas { width: 100%; max-width: 560px; border: 1px solid var(--rule); border-radius: 6px;\n    background: var(--code-bg); display: block; }", "display: block; }"),
]

for fname, canvas_line, tail_marker in LAB_BUILDERS:
    print(f"\n=== {fname} ===")
    p = pf(fname)
    content = p.read_text(encoding="utf-8")

    # Add site.css link after <!--FONT_LINKS-->
    content = content.replace(
        '<!--FONT_LINKS-->\n<style>',
        '<!--FONT_LINKS-->\n' + SITE_LINK + '\n<style>',
    )
    # Remove /*THEME*/
    content = content.replace('/*THEME*/\n', '')
    # Remove /*NAV_CSS*/
    content = content.replace('/*NAV_CSS*/\n', '')
    # Remove * { box-sizing: border-box; }
    content = content.replace('  * { box-sizing: border-box; }\n', '')
    # Remove full body reset, keep padding
    content = content.replace(
        '  body { margin:0; background:var(--bg); color:var(--ink);\n'
        '    font-family:var(--font-body);\n'
        '    line-height:1.5; padding: 1.5rem 1.25rem 4rem; }',
        '  body { padding: 1.5rem 1.25rem 4rem; }',
    )
    # Add touch-action to canvas rule (skip campo-lab which already has it)
    if fname != "build_campo_lab.py":
        if tail_marker:
            content = content.replace(canvas_line, canvas_line.replace(tail_marker, "touch-action: none; " + tail_marker))
        else:
            # Add touch-action: none before the closing }
            content = content.replace(canvas_line, canvas_line.replace("; }", "; touch-action: none; }"))

    p.write_text(content, encoding="utf-8")
    print(f"  OK {fname}")


# ────────────────────────────────────────────────────────────
# 9. build_portada.py — f-string template with duplicated blocks
# ────────────────────────────────────────────────────────────
print("\n=== build_portada.py ===")
p = pf("build_portada.py")
content = p.read_text(encoding="utf-8")

# Add site.css link
content = content.replace(
    '<!--FONT_LINKS-->\n<style>',
    '<!--FONT_LINKS-->\n' + SITE_LINK + '\n<style>',
)
# Remove /*THEME*/ and /*NAV_CSS*/ placeholders
content = content.replace('/*THEME*/\n', '')
content = content.replace('/*NAV_CSS*/\n', '')
# Remove the duplicated :root block (lines 152-159 in original)
old_root = '''  :root {{
    --bg:#fbfaf7; --panel:#ffffff; --ink:#1a1a1a; --muted:#6b6255; --rule:#e3e1da;
    --accent:#8a3b2f; --accent-soft:#f4e6e1;
    --ochre:#c9962e; --ochre-soft:#f7ecd4;
    --wichi:#2f5d8a; --wichi-soft:#e2eaf2;
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
  }}
'''
content = content.replace(old_root, '')
# Remove :root[data-theme="dark"] block
old_dark_root = '''  :root[data-theme="dark"] {{
    --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
    --accent:#e0a08a; --accent-soft:#3a2620;
    --ochre:#e0bb6a; --ochre-soft:#3a3016;
    --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
  }}
'''
content = content.replace(old_dark_root, '')
# Remove @media (prefers-color-scheme: dark) block
old_media_dark = '''  @media (prefers-color-scheme: dark) {{
    :root:not([data-theme="light"]) {{
      --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
      --accent:#e0a08a; --accent-soft:#3a2620;
      --ochre:#e0bb6a; --ochre-soft:#3a3016;
      --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
    }}
  }}
'''
content = content.replace(old_media_dark, '')
# Remove * { box-sizing: border-box; }
content = content.replace('  * {{ box-sizing: border-box; }}\n', '')
# Remove full body reset, keep line-height:1.6 (portada uses 1.6 not 1.5)
content = content.replace(
    '  body {{ margin:0; background:var(--bg); color:var(--ink);\n'
    '    font-family:var(--font-body); line-height:1.6; padding: 0; }}',
    '  body {{ line-height: 1.6; }}',
)
p.write_text(content, encoding="utf-8")
print("  OK build_portada.py")


# ────────────────────────────────────────────────────────────
# 10. build_tabla.py — f-string with {theme}/{nav_css}
# ────────────────────────────────────────────────────────────
print("\n=== build_tabla.py ===")
p = pf("build_tabla.py")
content = p.read_text(encoding="utf-8")

# Add site.css link after font_links
content = content.replace('{font_links}\n<style>', '{font_links}\n' + SITE_LINK + '\n<style>')
# Make theme/nav_css empty in format() call
content = content.replace(
    '        theme=lab_theme.CSS_THEME,\n'
    '        nav_css=lab_theme.NAV_CSS,\n',
    '        theme="",\n'
    '        nav_css="",\n',
)
# Remove the duplicated :root block (keep only tabla-specific vars)
old_tabla_root = '''  :root {{
    --bg:#fbfbf9; --ink:#141414; --muted:#6b6255; --line:#e4e3dc; --surface:#ffffff;
    --accent:#8a3b2f; --accent-soft:#f4e6e1;
    --ochre:#c9962e; --ochre-soft:#f7ecd4;
    --wichi:#2f5d8a; --wichi-soft:#e2eaf2;
    --proven-bg:#e6f4ea; --proven-bd:#2e7d32; --proven-tx:#1b5e20;
    --heur-bg:#eceff3; --heur-bd:#5b6b7c; --heur-tx:#3d4a57;
    --conj-bg:#fdf3d7; --conj-bd:#c99a12; --conj-tx:#8a6a00;
    --void-bg:#f7ecec; --void-bd:#c26b6b; --void-tx:#9c3535;
    --imp-bg:#efeeea; --imp-bd:#b9b6ad; --imp-tx:#8a877e;
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
  }}
'''
new_tabla_root = '''  :root {{
    --line:#e4e3dc; --surface:#ffffff;
    --proven-bg:#e6f4ea; --proven-bd:#2e7d32; --proven-tx:#1b5e20;
    --heur-bg:#eceff3; --heur-bd:#5b6b7c; --heur-tx:#3d4a57;
    --conj-bg:#fdf3d7; --conj-bd:#c99a12; --conj-tx:#8a6a00;
    --void-bg:#f7ecec; --void-bd:#c26b6b; --void-tx:#9c3535;
    --imp-bg:#efeeea; --imp-bd:#b9b6ad; --imp-tx:#8a877e;
  }}
'''
content = content.replace(old_tabla_root, new_tabla_root)

# Remove the @media (prefers-color-scheme: dark) duplicate for shared vars
old_tabla_media = '''  @media (prefers-color-scheme: dark) {{
    :root:not([data-theme="light"]) {{
      --bg:#151513; --ink:#f2f1ec; --muted:#a39c8c; --line:#333229; --surface:#1e1e1b;
      --accent:#e0a08a; --accent-soft:#3a2620;
      --ochre:#e0bb6a; --ochre-soft:#3a3016;
      --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
      --proven-bg:#17301d; --proven-bd:#4caf72; --proven-tx:#93d6a6;
      --heur-bg:#20262d; --heur-bd:#7c8da0; --heur-tx:#a9b6c4;
      --conj-bg:#332a12; --conj-bd:#d8b23c; --conj-tx:#eccf7a;
      --void-bg:#2b1a1a; --void-bd:#b96a6a; --void-tx:#e79b9b;
      --imp-bg:#242320; --imp-bd:#55524a; --imp-tx:#8f8c83;
    }}
  }}
'''
new_tabla_media = '''  @media (prefers-color-scheme: dark) {{
    :root:not([data-theme="light"]) {{
      --line:#333229; --surface:#1e1e1b;
      --proven-bg:#17301d; --proven-bd:#4caf72; --proven-tx:#93d6a6;
      --heur-bg:#20262d; --heur-bd:#7c8da0; --heur-tx:#a9b6c4;
      --conj-bg:#332a12; --conj-bd:#d8b23c; --conj-tx:#eccf7a;
      --void-bg:#2b1a1a; --void-bd:#b96a6a; --void-tx:#e79b9b;
      --imp-bg:#242320; --imp-bd:#55524a; --imp-tx:#8f8c83;
    }}
  }}
'''
content = content.replace(old_tabla_media, new_tabla_media)

# Remove the :root[data-theme="dark"] duplicate (keep only tabla-specific vars)
old_tabla_dark = '''  :root[data-theme="dark"] {{
    --bg:#151513; --ink:#f2f1ec; --muted:#a39c8c; --line:#333229; --surface:#1e1e1b;
    --accent:#e0a08a; --accent-soft:#3a2620;
    --ochre:#e0bb6a; --ochre-soft:#3a3016;
    --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
    --proven-bg:#17301d; --proven-bd:#4caf72; --proven-tx:#93d6a6;
    --heur-bg:#20262d; --heur-bd:#7c8da0; --heur-tx:#a9b6c4;
    --conj-bg:#332a12; --conj-bd:#d8b23c; --conj-tx:#eccf7a;
    --void-bg:#2b1a1a; --void-bd:#b96a6a; --void-tx:#e79b9b;
    --imp-bg:#242320; --imp-bd:#55524a; --imp-tx:#8f8c83;
  }}
'''
new_tabla_dark = '''  :root[data-theme="dark"] {{
    --line:#333229; --surface:#1e1e1b;
    --proven-bg:#17301d; --proven-bd:#4caf72; --proven-tx:#93d6a6;
    --heur-bg:#20262d; --heur-bd:#7c8da0; --heur-tx:#a9b6c4;
    --conj-bg:#332a12; --conj-bd:#d8b23c; --conj-tx:#eccf7a;
    --void-bg:#2b1a1a; --void-bd:#b96a6a; --void-tx:#e79b9b;
    --imp-bg:#242320; --imp-bd:#55524a; --imp-tx:#8f8c83;
  }}
'''
content = content.replace(old_tabla_dark, new_tabla_dark)

# Remove * { box-sizing: border-box; }
content = content.replace('  * {{ box-sizing: border-box; }}\n', '')
# Remove full body reset, keep only padding
content = content.replace(
    '  body {{ margin:0; background:var(--bg); color:var(--ink);\n'
    '    font-family:var(--font-body);\n'
    '    line-height:1.5; padding:2rem 1.25rem 4rem; }}',
    '  body {{ padding:2rem 1.25rem 4rem; }}',
)

p.write_text(content, encoding="utf-8")
print("  OK build_tabla.py")


# ────────────────────────────────────────────────────────────
# 11. build_coq_web.py — f-string with {theme}/{nav_css}
# ────────────────────────────────────────────────────────────
print("\n=== build_coq_web.py ===")
p = pf("build_coq_web.py")
content = p.read_text(encoding="utf-8")

# Add site.css link after font_links
content = content.replace('{font_links}\n<style>', '{font_links}\n' + SITE_LINK + '\n<style>')
# Make theme/nav_css empty in format() call
content = content.replace(
    '        theme=lab_theme.CSS_THEME,\n'
    '        nav_css=lab_theme.NAV_CSS,\n',
    '        theme="",\n'
    '        nav_css="",\n',
)
# Remove duplicated :root block (keep only coq-specific vars)
old_coq_root = '''  :root {{
    --bg:#fbfaf7; --panel:#ffffff; --ink:#1a1a1a; --muted:#666; --rule:#e3e1da;
    --accent:#8a3b2f; --accent-soft:#f4e6e1; --code-bg:#f1efe9;
    --coq-bg:#fafafa; --coq-panel:#ffffff; --coq-border:#e3e1da;
  }}
'''
new_coq_root = '''  :root {{
    --coq-bg:#fafafa; --coq-panel:#ffffff; --coq-border:#e3e1da;
  }}
'''
content = content.replace(old_coq_root, new_coq_root)

# Remove :root[data-theme="dark"] (keep only coq-specific vars)
old_coq_dark = '''  :root[data-theme="dark"] {{
    --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
    --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a;
    --coq-bg:#1c1a15; --coq-panel:#24211a; --coq-border:#332f27;
  }}
'''
new_coq_dark = '''  :root[data-theme="dark"] {{
    --coq-bg:#1c1a15; --coq-panel:#24211a; --coq-border:#332f27;
  }}
'''
content = content.replace(old_coq_dark, new_coq_dark)

# Remove @media (prefers-color-scheme: dark) (keep only coq-specific vars)
old_coq_media = '''  @media (prefers-color-scheme: dark) {{
    :root:not([data-theme="light"]) {{
      --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
      --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a;
      --coq-bg:#1c1a15; --coq-panel:#24211a; --coq-border:#332f27;
    }}
  }}
'''
new_coq_media = '''  @media (prefers-color-scheme: dark) {{
    :root:not([data-theme="light"]) {{
      --coq-bg:#1c1a15; --coq-panel:#24211a; --coq-border:#332f27;
    }}
  }}
'''
content = content.replace(old_coq_media, new_coq_media)

# Remove * { box-sizing: border-box; }
content = content.replace('  * {{ box-sizing: border-box; }}\n', '')
# Remove full body reset, keep only min-height
content = content.replace(
    '  body {{ margin: 0; background: var(--bg); color: var(--ink);\n'
    '    font-family: var(--font-body); line-height: 1.5; min-height: 100vh; }}',
    '  body {{ min-height: 100vh; }}',
)

p.write_text(content, encoding="utf-8")
print("  OK build_coq_web.py")


# ────────────────────────────────────────────────────────────
# 12. build_mapa.py — MINIMAL_TEMPLATE
# ────────────────────────────────────────────────────────────
print("\n=== build_mapa.py ===")
p = pf("build_mapa.py")
content = p.read_text(encoding="utf-8")

# Add FONT_LINKS placeholder and site.css link in MINIMAL_TEMPLATE
# <!--FONT_LINKS--> doesn't exist yet, add it after <title> line
content = content.replace(
    '<title>Mapa conceptual — la libertad como acoplamiento</title>\n<link rel="icon"',
    '<title>Mapa conceptual — la libertad como acoplamiento</title>\n<!--FONT_LINKS-->\n'
    + SITE_LINK + '\n<link rel="icon"',
)

# Remove /*THEME*/ line (and the blank line after it)
content = content.replace('/*THEME*/\n', '')
# Remove /*NAV_CSS*/ line
content = content.replace('/*NAV_CSS*/\n', '')

# Remove the body reset (it has font-family: -apple-system which differs from site.css)
content = content.replace(
    'body { margin: 0; font-family: -apple-system, sans-serif; background: var(--bg); color: var(--ink); }\n',
    '',
)

# Add touch-action: none to canvas rule
content = content.replace(
    '#canvas { display: block; width: 100%; height: 90vh; }',
    '#canvas { display: block; width: 100%; height: 90vh; touch-action: none; }',
)

# Remove the FONT_LINKS placeholder from the inject code (it's now in MINIMAL_TEMPLATE)
# map don't replace <!--FONT_LINKS--> in the inject section; it's now in the template
# The inject section uses .replace("<!--FONT_LINKS-->") — that's fine, FONT_LINKS in
# lab_theme also includes the favicon link, so we need to split that up.
# Actually, MINIMAL_TEMPLATE now has <!--FONT_LINKS-->, and the render code at line 257+
# doesn't have a <!--FONT_LINKS--> replace. Let me check...

# In the main() function, look for .replace calls for FONT_LINKS
content = content.replace(
    '    html = html.replace("/*THEME*/", lab_theme.CSS_THEME)',
    '    html = html.replace("<!--FONT_LINKS-->", lab_theme.FONT_LINKS)\n'
    '    html = html.replace("/*THEME*/", lab_theme.CSS_THEME)',
)

p.write_text(content, encoding="utf-8")
print("  OK build_mapa.py")


# ────────────────────────────────────────────────────────────
# 13. Add canvas { touch-action: none } to site.css if missing
# ────────────────────────────────────────────────────────────
print("\n=== site.css ===")
p = ROOT / "artifacts" / "web" / "site.css"
content = p.read_text(encoding="utf-8")
if "touch-action" not in content:
    content += "\ncanvas { touch-action: none; }\n"
    p.write_text(content, encoding="utf-8")
    print("  Added canvas { touch-action: none; }")
else:
    print("  Already has touch-action — OK")


print("\nDone! All builders patched.")
