#!/usr/bin/env python3
"""Figura 1 del paper: la tricotomía del acoplamiento (Zenón / cinta / Reina Roja).

Regenerable (convención del repo): produce artifacts/fig1_tricotomia.{png,svg}.
    python analysis/fig_tricotomia.py

Dibuja tres curvas de reacción u(v) de la meta frente a la diagonal u = v.
La pendiente de cada curva es el acoplamiento beta = du/dv; el signo de 1 - beta
decide qué pasa al acelerar. Paleta divergente validada (azul<->rojo, gris al medio)
más estilo de línea como codificación secundaria (impresión / daltonismo).
"""

from pathlib import Path

import matplotlib as mpl
import matplotlib.pyplot as plt
import numpy as np

# --- paleta y chrome (dataviz: par divergente validado + tokens de tinta) ---
BLUE = "#2a78d6"  # Zenón  (beta < 1, libre)   — polo frío
GRAY = "#52514e"  # cinta  (beta = 1, filo)     — neutro
RED = "#e34948"  # Reina Roja (beta > 1, cautivo) — polo cálido
INK = "#0b0b0b"  # tinta primaria
MUTED = "#898781"  # ejes / referencia
GRID = "#e1e0d9"  # retícula hairline
SURFACE = "#fcfcfb"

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

v = np.linspace(0.0, 3.0, 400)
regimes = [
    # (label, u(v), color, linestyle)
    ("Zenón  (γ < 1) · libre", 0.35 * v + 0.40, BLUE, "-"),
    ("cinta  (γ = 1) · filo", v - 0.35, GRAY, "-."),
    ("Reina Roja  (γ > 1) · cautivo", 1.6 * v - 0.50, RED, "--"),
]

fig, ax = plt.subplots(figsize=(7.2, 5.0))

# región alcanzable (u < v): la brecha se cierra
ax.fill_between(v, -1, v, color=BLUE, alpha=0.05, zorder=0)

# diagonal de referencia u = v
ax.plot(v, v, color=MUTED, ls=":", lw=1.5, zorder=1)
ax.annotate("u = v", xy=(2.9, 2.9), xytext=(2.62, 3.02), color=MUTED, fontsize=10)

for label, u, color, ls in regimes:
    ax.plot(v, u, color=color, ls=ls, lw=2.2, zorder=3, solid_capstyle="round")
    # etiqueta directa en tinta al final de la curva (la línea porta la identidad)
    yend = u[-1]
    ax.annotate(
        label,
        xy=(v[-1], yend),
        xytext=(-4, 4),
        textcoords="offset points",
        ha="right",
        va="bottom",
        color=INK,
        fontsize=9.5,
    )

ax.annotate(
    "acelerar → cierra",
    xy=(2.35, 0.35 * 2.35 + 0.40),
    xytext=(2.35, 0.55),
    color=BLUE,
    fontsize=9,
    ha="center",
    arrowprops={"arrowstyle": "->", "color": BLUE, "lw": 1.2},
)
ax.annotate(
    "acelerar → se abre",
    xy=(2.35, 1.6 * 2.35 - 0.50),
    xytext=(1.55, 3.55),
    color=RED,
    fontsize=9,
    ha="center",
    arrowprops={"arrowstyle": "->", "color": RED, "lw": 1.2},
)

ax.set_xlim(0, 3)
ax.set_ylim(0, 3.8)
ax.set_xlabel("esfuerzo propio  v", color=INK)
ax.set_ylabel("respuesta de la meta  u(v)", color=INK)
ax.set_title(
    "La tricotomía del acoplamiento: la libertad es 1 − γ",
    color=INK,
    fontsize=12.5,
    fontweight="bold",
    pad=12,
    loc="left",
)

ax.grid(True, color=GRID, lw=0.8)
ax.set_axisbelow(True)
for side in ("top", "right"):
    ax.spines[side].set_visible(False)
for side in ("left", "bottom"):
    ax.spines[side].set_color(MUTED)
ax.tick_params(colors=MUTED)

fig.tight_layout()

out = Path(__file__).resolve().parent.parent / "artifacts"
out.mkdir(exist_ok=True)
fig.savefig(out / "fig1_tricotomia.png", dpi=200, bbox_inches="tight", facecolor=SURFACE)
fig.savefig(out / "fig1_tricotomia.svg", bbox_inches="tight", facecolor=SURFACE)
print(f"wrote {out/'fig1_tricotomia.png'} and .svg")
