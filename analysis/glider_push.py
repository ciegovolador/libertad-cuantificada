#!/usr/bin/env python3
"""A glider, pushed: does it come back? (2026-11-12, essence pass: the image of the second freedom).

The paper reads the glider as the image of the second freedom: it moves and stays the same pattern.
The second freedom is about what a push does, so the image is measured here. On a toroidal board, each
single-cell flip that touches the glider (its five cells and their neighbours, 22 cells) is run for
600 steps, and the result is split into: still contains a glider, empty, or neither. Every flip
destroys it: 9 leave the board empty and 13 leave other patterns, the same on boards of 24, 32 and 48.
The glider keeps its form while nothing touches it, and has no margin: it is the edge |λ| = 1 as a
form, not a margin. Guard: tests/test_glider_push.py.

    python3 analysis/glider_push.py
"""

from __future__ import annotations

from collections import Counter

import numpy as np

GLIDER = [(1, 2), (2, 3), (3, 1), (3, 2), (3, 3)]


def step(b: np.ndarray) -> np.ndarray:
    n = sum(np.roll(np.roll(b, i, 0), j, 1) for i in (-1, 0, 1) for j in (-1, 0, 1) if (i, j) != (0, 0))
    out: np.ndarray = ((n == 3) | ((b == 1) & (n == 2))).astype(np.uint8)
    return out


def _shape(cells: list[tuple[int, int]]) -> tuple[tuple[int, int], ...]:
    r0 = min(r for r, _ in cells)
    c0 = min(c for _, c in cells)
    return tuple(sorted((r - r0, c - c0) for r, c in cells))


def _components(b: np.ndarray) -> list[list[tuple[int, int]]]:
    live = set(map(tuple, np.argwhere(b)))
    out = []
    while live:
        stack = [live.pop()]
        comp = list(stack)
        while stack:
            r, c = stack.pop()
            for i in (-1, 0, 1):
                for j in (-1, 0, 1):
                    q = (r + i, c + j)
                    if q in live:
                        live.remove(q)
                        stack.append(q)
                        comp.append(q)
        out.append(comp)
    return out


def push_outcomes(size: int = 24, steps: int = 600) -> Counter[str]:
    """Outcome of every single-cell flip that touches a glider placed away from the board's edge."""
    g = np.zeros((size, size), np.uint8)
    off = size // 2 - 2
    for r, c in GLIDER:
        g[r + off, c + off] = 1
    phases, b = set(), g.copy()
    for _ in range(4):
        phases.add(_shape([tuple(x) for x in np.argwhere(b)]))
        b = step(b)
    touch = {(r + i, c + j) for r, c in map(tuple, np.argwhere(g)) for i in (-1, 0, 1) for j in (-1, 0, 1)}
    out: Counter[str] = Counter()
    for r, c in sorted(touch):
        b = g.copy()
        b[r, c] ^= 1
        for _ in range(steps):
            b = step(b)
        comps = _components(b)
        if any(_shape(cp) in phases for cp in comps):
            out["glider"] += 1
        elif not comps:
            out["vacío"] += 1
        else:
            out["otro"] += 1
    return out


if __name__ == "__main__":
    for n in (24, 32, 48):
        print(n, dict(push_outcomes(n)))
