# analysis/

Scripts que regeneran todo lo de `../artifacts/` a partir de `../manuscript/` y
`../sources/`. Convención del repo: cada figura/tabla/reporte es regenerable.

## Entorno (una vez)

```bash
uv venv --system-site-packages .venv          # reutiliza torch del sistema si está
uv pip install -p .venv numpy matplotlib markdown
```

Node (para el PDF) usa el Chromium ya cacheado por Playwright de gstack; no hay
que instalar nada más.

## Regenerar

```bash
# Figura 1 -> artifacts/fig1_tricotomia.{png,svg}
.venv/bin/python analysis/fig_tricotomia.py

# Paper -> artifacts/paper.pdf  (y paper.html intermedio, gitignored)
.venv/bin/python analysis/build_pdf.py
# solo el HTML, sin PDF:
.venv/bin/python analysis/build_pdf.py --html
```

## Piezas

| Archivo | Qué hace |
|---|---|
| `fig_tricotomia.py` | Figura 1: tricotomía del acoplamiento (Zenón / cinta / Reina Roja). Paleta divergente validada con el skill `/dataviz`. |
| `build_pdf.py` | Convierte `manuscript/paper.md` a PDF con math real (KaTeX) y la figura embebida. |
| `_render_pdf.mjs` | Helper: Chromium (Playwright) imprime el HTML a PDF esperando a que KaTeX termine. |

## Por qué un builder propio y no `/make-pdf`

`make-pdf` (gstack) es una herramienta de memos: no renderiza LaTeX/math, no
parsea YAML front matter y no embebe imágenes locales. El paper es denso en
ecuaciones, así que `build_pdf.py` arma el HTML con KaTeX y lo imprime con
Chromium headless.

## Pendiente (fuera del alcance actual)

Implementación PyTorch del juego adversarial Persona–Ambiente (Lewin-former):
la checklist está en `../sources/lewin-former-session.md` §4.
