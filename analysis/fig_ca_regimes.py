#!/usr/bin/env python3
"""Figura 2 del paper: los cuatro regímenes de Wolfram como diagramas espacio-tiempo.

Regenerable (convención del repo): produce artifacts/fig2_ca_regimes.{png,svg}.
    python analysis/fig_ca_regimes.py

Cuatro autómatas celulares elementales, uno por clase de Wolfram, evolucionados desde
la MISMA condición inicial aleatoria (semilla fija → reproducible). Cada panel es un
diagrama espacio-tiempo: el tiempo baja, el espacio va de izquierda a derecha; celda
viva = tinta. Las clases se ordenan por clase de Wolfram; la literatura de clasificación las
alinea con el signo del exponente de Lyapunov máximo Λ (objeto del Apéndice B): orden (Λ ≤ 0)
→ borde (Λ ≈ 0) → caos (Λ > 0). Esa alineación es heurística y NO se mide acá: las
etiquetas de Λ son de la literatura, no de esta simulación. Reglas exactas y
deterministas: la figura es una simulación, no un esquema. La identidad de cada régimen
la porta la etiqueta (texto + acento), nunca el color a solas. Acentos: el par divergente
validado de la Figura 1 (azul = orden, gris = filo, rojo = caos).
"""

from pathlib import Path

import matplotlib as mpl
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.colors import ListedColormap

# --- paleta y chrome (reutiliza el sistema de la Figura 1) ---
BLUE = "#2a78d6"  # orden (Λ ≤ 0)   — polo frío
GRAY = "#52514e"  # filo  (Λ ≈ 0)   — neutro
RED = "#e34948"  # caos  (Λ > 0)   — polo cálido
INK = "#0b0b0b"  # tinta primaria (celda viva)
MUTED = "#898781"  # ejes / referencia
SURFACE = "#fcfcfb"  # superficie (celda muerta)

mpl.rcParams.update(
    {
        "font.family": "sans-serif",
        "font.sans-serif": ["DejaVu Sans", "Segoe UI", "Arial"],
        "font.size": 11,
        "figure.facecolor": SURFACE,
        "axes.facecolor": SURFACE,
        "svg.fonttype": "none",
    }
)

WIDTH, STEPS = 121, 90


def evolve(rule: int, init: np.ndarray, steps: int) -> np.ndarray:
    """Autómata celular elemental (regla 0-255), frontera periódica."""
    rows = np.empty((steps, init.size), dtype=np.uint8)
    row = init.copy()
    for t in range(steps):
        rows[t] = row
        left, right = np.roll(row, 1), np.roll(row, -1)
        idx = (left << 2) | (row << 1) | right  # vecindario 0..7
        row = (rule >> idx) & 1  # bit de la regla
    return rows


# misma condición inicial aleatoria para las cuatro reglas (reproducible)
rng = np.random.default_rng(7)
init = rng.integers(0, 2, size=WIDTH, dtype=np.uint8)

# (regla, clase, lectura del régimen, signo de Λ, acento)
panels = [
    (128, "Clase 1", "se apaga → homogéneo", "Λ < 0", BLUE),
    (108, "Clase 2", "fija / periódica", "Λ ≤ 0", BLUE),
    (110, "Clase 4", "estructuras complejas · borde", "Λ ≈ 0", GRAY),
    (30, "Clase 3", "caótica, acotada", "Λ > 0", RED),
]

cmap = ListedColormap([SURFACE, INK])
fig, axes = plt.subplots(1, 4, figsize=(11.0, 4.3))

for ax, (rule, clase, lectura, lam, accent) in zip(axes, panels, strict=True):
    st = evolve(rule, init, STEPS)
    ax.imshow(st, cmap=cmap, interpolation="nearest", aspect="auto")
    ax.set_xticks([])
    ax.set_yticks([])
    for side in ("top", "right", "bottom", "left"):
        ax.spines[side].set_color(accent)
        ax.spines[side].set_linewidth(2.0)
    ax.set_title(
        f"{clase} · regla {rule}", color=accent, fontsize=11, fontweight="bold", pad=8, loc="left"
    )
    ax.set_xlabel(f"{lectura}\n{lam}", color=INK, fontsize=9.5, labelpad=6)

fig.suptitle(
    "Los cuatro regímenes de Wolfram: del orden al caos, con el borde entre ambos",
    color=INK,
    fontsize=12.5,
    fontweight="bold",
    x=0.5,
    y=1.02,
)
# eje temporal compartido (una sola nota, izquierda)
axes[0].annotate(
    "tiempo ↓",
    xy=(0, 0),
    xytext=(-14, -10),
    textcoords="offset points",
    rotation=90,
    va="top",
    color=MUTED,
    fontsize=9,
)

fig.tight_layout()

out = Path(__file__).resolve().parent.parent / "artifacts"
out.mkdir(exist_ok=True)
fig.savefig(out / "fig2_ca_regimes.png", dpi=200, bbox_inches="tight", facecolor=SURFACE)
fig.savefig(out / "fig2_ca_regimes.svg", bbox_inches="tight", facecolor=SURFACE)
print(f"wrote {out/'fig2_ca_regimes.png'} and .svg")
