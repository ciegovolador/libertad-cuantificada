#!/usr/bin/env python3
"""Exploración numérica de (H1) para la capa rápida de Definición 1 (paso constante).

Propósito: dar un mapa empírico -- NO una prueba -- que sirva de terreno común a dos
agentes de análisis (uno atacando, uno defendiendo, la estabilidad global de
p_{t+1} = p_t + eta*b(p_t)). Ver sources/umbral-rapido-lento-barrido-numerico.md para la lectura de
resultados; este archivo es el simulador reproducible que los genera.

Uso:
    python analysis/h1_exploration.py sanity      # reproduce Observación 5 y R=3 (Apéndice G.20)
    python analysis/h1_exploration.py sweep       # barrido amplio de parámetros (tabla principal)
    python analysis/h1_exploration.py schedule    # ¿rescata un schedule decreciente los casos que fallan?
    python analysis/h1_exploration.py boundary    # barrido fino en T para localizar el umbral empírico
    python analysis/h1_exploration.py all         # las cuatro fases en orden (~1-2 min)

No requiere scipy (no está instalado en este entorno); numpy>=1.26 ya es dependencia
declarada en analysis/pyproject.toml.
"""

from __future__ import annotations

import argparse
import itertools
import sys
import zlib
from collections import Counter
from dataclasses import dataclass
from typing import Callable

import numpy as np

def stable_seed(*key) -> int:
    """Semilla reproducible entre procesos. `hash()` de una tupla con cadenas está salado por
    PYTHONHASHSEED, así que dos corridas del mismo barrido muestreaban campos distintos."""
    return zlib.crc32(repr(key).encode())


# --------------------------------------------------------------------------------------
# El campo de Definición 1 (paper.md ~línea 132) y la conducta b(p).
# --------------------------------------------------------------------------------------


@dataclass
class Field:
    """Un campo: (Wq, Wk, Wv, E, T). C_i = Wk @ e_i, V_i = Wv @ e_i, N = Wq @ p."""

    Wq: np.ndarray  # (d, dp), aquí dp = d siempre (Definición 1 lo exige)
    Wk: np.ndarray  # (d, de)
    Wv: np.ndarray  # (d, de)
    E: np.ndarray  # (R, de) -- filas e_i
    T: float

    def __post_init__(self) -> None:
        self.C = self.E @ self.Wk.T  # (R, d)
        self.V = self.E @ self.Wv.T  # (R, d)
        self.R = self.E.shape[0]
        self.d = self.Wq.shape[0]

    def threshold_k3(self) -> float:
        """Umbral del régimen amortiguado (Apéndice K.3): T >= ||Wq||·||Wk||·||Wv||·R_E^2.

        R_E := max_i ||e_i||. Se calcula aquí aunque la recursión que iteramos es la
        NO amortiguada (Definición 1) -- el punto del experimento 5 del encargo es ver si
        este umbral, derivado para un régimen distinto, igual predice algo sobre el mapa
        no amortiguado.
        """
        op = lambda W: np.linalg.norm(W, 2)  # norma espectral
        R_E = float(np.max(np.linalg.norm(self.E, axis=1))) if self.E.size else 0.0
        return op(self.Wq) * op(self.Wk) * op(self.Wv) * R_E**2

    def b_batch(self, P: np.ndarray) -> np.ndarray:
        """conducta b(p) para un lote de estados P, forma (n, d) -> (n, d)."""
        N = P @ self.Wq.T  # (n, d)
        alpha = (N @ self.C.T) / self.T  # (n, R)
        alpha = alpha - alpha.max(axis=1, keepdims=True)
        w = np.exp(alpha)
        w = w / w.sum(axis=1, keepdims=True)
        return w @ self.V  # (n, d)

    def b_scalar(self, p: float) -> float:
        """Atajo para d=1: b(p) como función escalar (usado en los sanity checks)."""
        return float(self.b_batch(np.array([[p]]))[0, 0])


def make_field(R: int, d: int, structure: str, rng: np.random.Generator, T: float) -> Field:
    """Construye un campo aleatorio (o con una restricción estructural) con R regiones,
    dimensión de estado d. `structure` en {'random', 'tied_kv', 'wq_identity', 'onehot'}.
    """
    scale = 1.0 / np.sqrt(max(d, 1))
    if structure == "onehot":
        de = R
        E = np.eye(R)
        Wk = rng.normal(scale=scale, size=(d, de))
        Wv = rng.normal(scale=scale, size=(d, de))
        Wq = rng.normal(scale=scale, size=(d, d))
    elif structure == "tied_kv":
        de = d
        E = rng.normal(size=(R, de))
        Wk = rng.normal(scale=scale, size=(d, de))
        Wv = Wk.copy()  # lectura "atada": la virtud es la propia clave
        Wq = rng.normal(scale=scale, size=(d, d))
    elif structure == "wq_identity":
        de = d
        E = rng.normal(size=(R, de))
        Wk = rng.normal(scale=scale, size=(d, de))
        Wv = rng.normal(scale=scale, size=(d, de))
        Wq = np.eye(d)
    else:  # 'random'
        de = d
        E = rng.normal(size=(R, de))
        Wk = rng.normal(scale=scale, size=(d, de))
        Wv = rng.normal(scale=scale, size=(d, de))
        Wq = rng.normal(scale=scale, size=(d, d))
    return Field(Wq=Wq, Wk=Wk, Wv=Wv, E=E, T=T)


# --------------------------------------------------------------------------------------
# Iteración de la capa rápida p_{t+1} = p_t + eta_t * b(p_t)
# --------------------------------------------------------------------------------------

ESCAPE_NORM = 1e6


def iterate(
    fld: Field,
    P0: np.ndarray,
    n_steps: int,
    eta_schedule: Callable[[int], float],
    tail: int = 120,
    settle_patience: int = 40,
) -> tuple[np.ndarray, np.ndarray]:
    """Itera hasta n_steps pasos desde cada fila de P0 (n_starts, d).

    Devuelve (history, diverged): history tiene forma (<=tail+1, n_starts, d) -- sólo se
    conserva la COLA de la trayectoria (suficiente para clasificar punto fijo / ciclo /
    caos), vía un buffer circular (deque). Corta temprano si TODOS los arranques ya
    divergieron o llevan >= settle_patience pasos consecutivos con incremento < TOL_FP
    (asentados) -- esto permite dar presupuesto grande de pasos (para eta pequeño, donde
    la convergencia es genuinamente lenta, ver sanity check 1) sin pagar ese costo en las
    combinaciones que resuelven rápido.
    """
    from collections import deque

    n_starts, d = P0.shape
    P = P0.copy()
    buf: deque = deque(maxlen=min(tail, n_steps) + 1)
    diverged = np.zeros(n_starts, dtype=bool)
    consec_settled = np.zeros(n_starts, dtype=int)
    for t in range(n_steps):
        eta_t = eta_schedule(t)
        b = fld.b_batch(np.nan_to_num(P, nan=0.0))
        P_new = P + eta_t * b
        inc = np.linalg.norm(P_new - P, axis=1)
        P = P_new
        norms = np.linalg.norm(P, axis=1)
        newly = (~diverged) & (norms > ESCAPE_NORM)
        diverged |= newly
        P[diverged] = np.nan
        consec_settled = np.where(diverged, 0, np.where(inc < TOL_FP, consec_settled + 1, 0))
        buf.append(P.copy())
        if diverged.all():
            break
        if t > 50 and np.all(diverged | (consec_settled >= settle_patience)):
            break
    history = np.array(buf) if buf else P[np.newaxis]
    return history, diverged


def constant_eta(eta0: float) -> Callable[[int], float]:
    return lambda t: eta0


def decreasing_eta(eta0: float, p: float) -> Callable[[int], float]:
    return lambda t: eta0 / (1 + t) ** p


# --------------------------------------------------------------------------------------
# Clasificación de trayectorias
# --------------------------------------------------------------------------------------

TOL_FP = 1e-4
TOL_CYCLE = 1e-3
# Un punto fijo del MAPA es b(p) = 0, no un incremento chico: con paso decreciente el
# incremento eta_t*||b|| se achica solo, y sin este chequeo una trayectoria que escapa a
# velocidad eta_t*||V_i|| (divergencia logarítmica con p = 1) se clasificaba «punto fijo».
# 1e-2 es el criterio de incremento a eta = 0.01, el paso constante más chico del barrido,
# así que con paso constante ningún «fixed_point» cambia; sí puede caer un «slow_converging»
# cuyo último punto no anula b.
TOL_RESIDUAL = 1e-2
MAX_PERIOD = 30


def classify_single(traj: np.ndarray, diverged: bool) -> dict:
    """traj: (tail+1, d) -- cola de una sola trayectoria."""
    if diverged or np.isnan(traj).any():
        return {"label": "diverge"}
    incs = np.linalg.norm(np.diff(traj, axis=0), axis=1)
    if incs[-min(30, len(incs)) :].max() < TOL_FP:
        return {"label": "fixed_point", "point": traj[-1].copy()}
    # buscar periodicidad: ||p_t - p_{t-period}|| pequeño para toda la cola disponible
    n = traj.shape[0]
    for period in range(2, min(MAX_PERIOD, n // 2) + 1):
        diffs = np.linalg.norm(traj[period:] - traj[:-period], axis=1)
        if diffs[-min(20, len(diffs)) :].max() < TOL_CYCLE:
            return {"label": "limit_cycle", "period": period}
    # deriva lineal: el vector incremento se vuelve CONSTANTE (una región gana el softmax
    # de forma permanente, b(p)->V_i fijo) -- p escapa a velocidad constante. Es divergencia
    # genuina, sólo demasiado lenta para cruzar ESCAPE_NORM dentro del presupuesto de pasos;
    # sin este chequeo se confundiría con "acotado" (Observación 5 es precisamente este
    # mecanismo para R=2). Se exige ADEMÁS que |p| haya crecido apreciablemente en la cola
    # (no sólo que el incremento sea constante: sirve para no atrapar limit cycles de periodo
    # 1 exactos, que ya habrían salido por el chequeo de periodicidad de arriba).
    diffs_vec = np.diff(traj, axis=0)
    win = diffs_vec[-min(40, len(diffs_vec)) :]
    mean_vec = win.mean(axis=0)
    mean_norm = float(np.linalg.norm(mean_vec))
    if mean_norm > 1e-6:
        resid = win - mean_vec
        resid_norm = float(np.linalg.norm(resid, axis=1).max())
        growth = float(np.linalg.norm(traj[-1] - traj[len(traj) // 2]))
        if resid_norm < 0.03 * mean_norm and growth > 10 * mean_norm:
            return {"label": "linear_escape", "rate": mean_norm}
    # no asentó, no es ciclo corto, no deriva a velocidad constante: ¿el incremento va
    # decayendo (transiente lento, probable convergencia si se le da más presupuesto) o se
    # mantiene / crece (oscilación acotada genuina, candidata a cuasi-periódica o caótica)?
    # Regresión log-lineal sobre la cola.
    if len(incs) >= 20 and np.all(incs[-40:] > 0):
        tail_incs = incs[-min(len(incs), 200) :]
        x = np.arange(len(tail_incs))
        slope = np.polyfit(x, np.log(tail_incs + 1e-300), 1)[0]
        if slope < -0.002:
            return {"label": "slow_converging", "point": traj[-1].copy()}
    return {"label": "bounded_unclassified"}


def chaos_probe(
    fld: Field, p0: np.ndarray, n_steps: int, eta_schedule: Callable[[int], float], eps: float = 1e-6
) -> bool:
    """Corre dos trayectorias vecinas (p0, p0+eps) por n_steps pasos cortos y mide si la
    distancia crece exponencialmente (proxy crudo de exponente de Lyapunov positivo)."""
    P0 = np.stack([p0, p0 + eps * np.ones_like(p0)])
    steps = min(n_steps, 80)
    P = P0.copy()
    log_d = []
    for t in range(steps):
        b = fld.b_batch(np.nan_to_num(P, nan=0.0))
        P = P + eta_schedule(t) * b
        dist = np.linalg.norm(P[0] - P[1])
        if dist == 0 or not np.isfinite(dist) or dist > ESCAPE_NORM:
            break
        log_d.append(np.log(dist + 1e-300))
    if len(log_d) < 10:
        return False
    # pendiente de la regresión lineal log(d) vs t como proxy del exponente de Lyapunov
    x = np.arange(len(log_d))
    slope = np.polyfit(x, log_d, 1)[0]
    return slope > 0.01


def classify_combo(
    fld: Field,
    P0: np.ndarray,
    n_steps: int,
    eta_schedule: Callable[[int], float],
) -> dict:
    history, diverged = iterate(fld, P0, n_steps, eta_schedule)
    decaying = eta_schedule(n_steps) < 0.1 * eta_schedule(0)
    n_starts = P0.shape[0]
    labels = []
    fixed_points = []
    slow_points = []
    for i in range(n_starts):
        res = classify_single(history[:, i, :], bool(diverged[i]))
        p_end = history[-1, i, :]
        if res["label"] in ("fixed_point", "slow_converging"):
            resid = float(np.linalg.norm(fld.b_batch(p_end[np.newaxis])[0]))
            if resid >= TOL_RESIDUAL:
                res = {"label": "stalled"}
        elif res["label"] == "limit_cycle" and decaying:
            # con el paso apagándose, ||p_t - p_{t-k}|| <= k*eta_t*||b|| es chico para CUALQUIER
            # trayectoria: el test de periodicidad sólo dice algo si la órbita todavía se mueve
            incs_tail = np.linalg.norm(np.diff(history[-31:, i, :], axis=0), axis=1)
            resid = float(np.linalg.norm(fld.b_batch(p_end[np.newaxis])[0]))
            if incs_tail.max() < TOL_CYCLE and resid >= TOL_RESIDUAL:
                res = {"label": "stalled"}
        labels.append(res["label"])
        if res["label"] == "fixed_point":
            fixed_points.append(res["point"])
        elif res["label"] == "slow_converging":
            slow_points.append(res["point"])
        elif res["label"] == "bounded_unclassified":
            if chaos_probe(fld, P0[i], n_steps, eta_schedule):
                labels[-1] = "chaotic"

    n_diverge_hard = labels.count("diverge")
    n_linear_escape = labels.count("linear_escape")
    n_diverge = n_diverge_hard + n_linear_escape  # ambos son divergencia, sólo distinta velocidad
    n_fp = labels.count("fixed_point")
    n_slow = labels.count("slow_converging")
    n_cycle = labels.count("limit_cycle")
    n_chaos = labels.count("chaotic")
    n_unclass = labels.count("bounded_unclassified")
    n_stalled = labels.count("stalled")

    if n_fp > 0:
        pts = np.array(fixed_points)
        spread = float(np.max(np.linalg.norm(pts - pts.mean(axis=0), axis=1))) if len(pts) > 1 else 0.0
        unique = spread < 1e-2
    else:
        unique = None
        spread = None

    if n_starts == n_diverge:
        summary = "diverge"
    elif n_stalled > 0:
        # el paso se apagó lejos de todo punto fijo: no es asentarse
        summary = "stalled"
    elif n_fp == n_starts and unique:
        summary = "unique_fixed_point"
    elif n_fp == n_starts and not unique:
        summary = "multiple_fixed_points"
    elif n_chaos > 0:
        summary = "chaotic"
    elif n_cycle > 0 and n_fp == 0 and n_unclass == 0 and n_slow == 0:
        summary = "limit_cycle"
    elif (n_fp + n_slow) == n_starts and n_fp == 0:
        # todos asentando lentamente, ninguno terminó de asentar dentro del presupuesto:
        # probable convergencia, no se afirma punto fijo confirmado
        summary = "slow_converging"
    elif n_fp > 0 and (n_diverge + n_cycle + n_chaos + n_unclass) > 0:
        summary = "mixed"
    else:
        summary = "bounded_unclassified"

    return {
        "summary": summary,
        "labels": labels,
        "fp_spread": spread,
        "n_diverge": n_diverge,
        "n_diverge_hard": n_diverge_hard,
        "n_linear_escape": n_linear_escape,
        "n_fp": n_fp,
        "n_slow": n_slow,
        "n_cycle": n_cycle,
        "n_chaos": n_chaos,
        "n_unclass": n_unclass,
        "n_stalled": n_stalled,
    }


# --------------------------------------------------------------------------------------
# Fase 1: sanity checks (Observación 5, R=2; y la instancia R=3 de §4.5.10)
# --------------------------------------------------------------------------------------


def run_sanity_checks() -> None:
    print("=== SANITY CHECK 1: R=2 escalar, C=(1,-1), V=(1,-1) -- Observación 5 / Apéndice C ===")
    print("Predicción del paper: p*=0 es punto fijo REPULSOR para todo eta,T>0 (F'(0)=1+eta/T>1).")
    for T in (0.1, 1.0, 5.0):
        for eta in (0.01, 0.5, 3.0):
            fld = Field(
                Wq=np.array([[1.0]]),
                Wk=np.array([[1.0, -1.0]]),
                Wv=np.array([[1.0, -1.0]]),
                E=np.eye(2),
                T=T,
            )
            p = 1e-4
            traj = [p]
            for _ in range(60):
                p = p + eta * fld.b_scalar(p)
                traj.append(p)
                if abs(p) > 1e6:
                    break
            grew = abs(traj[-1]) > abs(traj[0]) * 10
            deriv_pred = 1 + eta / T  # F'(0) analítico
            print(
                f"  T={T:5.2f} eta={eta:5.2f}: p0={traj[0]:.1e} -> p_60={traj[-1]:.3e}"
                f"  (creció {grew}, F'(0) analítico={deriv_pred:.3f} > 1: {deriv_pred > 1})"
            )
    print()

    print("=== SANITY CHECK 2: R=3 escalar, C=(-1,0,1), V=(-1,10,-1) -- §4.5.10 'Multiplicidad' ===")
    print("Predicción del paper: existe un punto fijo LOCALMENTE ESTABLE (no repulsor).")
    T, eta = 1.0, 0.05
    fld = Field(
        Wq=np.array([[1.0]]),
        Wk=np.array([[-1.0, 0.0, 1.0]]),
        Wv=np.array([[-1.0, 10.0, -1.0]]),
        E=np.eye(3),
        T=T,
    )
    # localizar raíces de b(p)=0 por barrido + bisección
    grid = np.linspace(-8, 8, 4001)
    vals = np.array([fld.b_scalar(p) - 0 for p in grid])  # buscamos b(p)=0 (p* fijo <=> b(p*)=0)
    roots = []
    for i in range(len(grid) - 1):
        if vals[i] == 0:
            roots.append(grid[i])
        elif vals[i] * vals[i + 1] < 0:
            lo, hi = grid[i], grid[i + 1]
            for _ in range(60):
                mid = 0.5 * (lo + hi)
                if fld.b_scalar(lo) * fld.b_scalar(mid) <= 0:
                    hi = mid
                else:
                    lo = mid
            roots.append(0.5 * (lo + hi))
    roots = sorted(roots)
    print(f"  raíces de b(p)=0 encontradas (barrido+bisección): {[round(r, 4) for r in roots]}")
    h = 1e-5
    for r in roots:
        deriv_b = (fld.b_scalar(r + h) - fld.b_scalar(r - h)) / (2 * h)
        deriv_F = 1 + eta * deriv_b
        stable = abs(deriv_F) < 1
        print(f"  p*={r: .4f}  b'(p*)={deriv_b: .4f}  F'(p*)=1+eta*b'={deriv_F: .4f}  estable={stable}")
    # confirmar por iteración directa desde varios arranques
    print("  Confirmación por iteración directa (eta=0.05, T=1.0, 400 pasos, arranques variados):")
    for p0 in (-5.0, -0.5, 0.05, 0.5, 5.0):
        p = p0
        for _ in range(400):
            p = p + eta * fld.b_scalar(p)
        print(f"    p0={p0:6.2f} -> p_400={p:.4f}")
    print()


# --------------------------------------------------------------------------------------
# Fase 2: barrido amplio
# --------------------------------------------------------------------------------------


def starting_points(rng: np.random.Generator, d: int, scale: float, n: int = 6) -> np.ndarray:
    pts = rng.normal(scale=scale, size=(n, d))
    return pts


def run_sweep(
    Rs=(2, 3, 5, 10, 50),
    ds=(1, 2, 5, 20),
    t_ratios=(0.2, 1.0, 5.0),
    etas=(0.01, 0.1, 1.0),
    structures=("random", "tied_kv", "wq_identity", "onehot"),
    n_steps=3000,
    n_starts=6,
    verbose=True,
) -> list[dict]:
    results = []
    combo_id = 0
    for R, d, structure, t_ratio, eta in itertools.product(Rs, ds, structures, t_ratios, etas):
        combo_id += 1
        seed = stable_seed(R, d, structure, t_ratio, eta, "sweep-v1")
        rng = np.random.default_rng(seed)
        # construir campo con T=1 provisional para medir el umbral, luego fijar T real
        probe = make_field(R, d, structure, rng, T=1.0)
        thr = probe.threshold_k3()
        thr = max(thr, 1e-6)
        T = t_ratio * thr
        fld = Field(Wq=probe.Wq, Wk=probe.Wk, Wv=probe.Wv, E=probe.E, T=T)
        v_scale = float(np.max(np.linalg.norm(fld.V, axis=1))) if fld.V.size else 1.0
        P0 = starting_points(rng, d, scale=max(3.0 * v_scale, 3.0), n=n_starts)
        res = classify_combo(fld, P0, n_steps, constant_eta(eta))
        row = dict(
            R=R, d=d, structure=structure, T_ratio=t_ratio, T=T, threshold=thr, eta=eta,
            summary=res["summary"], n_diverge=res["n_diverge"], n_linear_escape=res["n_linear_escape"],
            n_fp=res["n_fp"], n_slow=res["n_slow"], n_cycle=res["n_cycle"], n_chaos=res["n_chaos"],
            n_unclass=res["n_unclass"], fp_spread=res["fp_spread"], seed=seed,
        )
        results.append(row)
        if verbose and combo_id % 100 == 0:
            print(f"  ... {combo_id} combinaciones procesadas", file=sys.stderr)
    return results


def summarize_sweep(results: list[dict]) -> None:
    from collections import Counter, defaultdict

    total = len(results)
    counts = Counter(r["summary"] for r in results)
    print(f"=== BARRIDO: {total} combinaciones (R x d x estructura x T_ratio x eta) ===")
    for k, v in counts.most_common():
        print(f"  {k:24s} {v:5d}  ({100*v/total:5.1f}%)")
    print()

    print("--- desglose por R ---")
    byR = defaultdict(Counter)
    for r in results:
        byR[r["R"]][r["summary"]] += 1
    for R in sorted(byR):
        tot = sum(byR[R].values())
        parts = ", ".join(f"{k}={v}({100*v/tot:.0f}%)" for k, v in byR[R].most_common())
        print(f"  R={R:3d}: {parts}")
    print()

    print("--- desglose por T/umbral(K.3) ---")
    byT = defaultdict(Counter)
    for r in results:
        byT[r["T_ratio"]][r["summary"]] += 1
    for tr in sorted(byT):
        tot = sum(byT[tr].values())
        parts = ", ".join(f"{k}={v}({100*v/tot:.0f}%)" for k, v in byT[tr].most_common())
        print(f"  T/thr={tr:5.2f}: {parts}")
    print()

    print("--- desglose por eta ---")
    byE = defaultdict(Counter)
    for r in results:
        byE[r["eta"]][r["summary"]] += 1
    for e in sorted(byE):
        tot = sum(byE[e].values())
        parts = ", ".join(f"{k}={v}({100*v/tot:.0f}%)" for k, v in byE[e].most_common())
        print(f"  eta={e:6.3f}: {parts}")
    print()

    print("--- desglose por estructura ---")
    byS = defaultdict(Counter)
    for r in results:
        byS[r["structure"]][r["summary"]] += 1
    for s in sorted(byS):
        tot = sum(byS[s].values())
        parts = ", ".join(f"{k}={v}({100*v/tot:.0f}%)" for k, v in byS[s].most_common())
        print(f"  {s:12s}: {parts}")
    print()

    print("--- cruce T_ratio x eta (todas las R,d,estructura combinadas), summary dominante ---")
    cross = defaultdict(Counter)
    for r in results:
        cross[(r["T_ratio"], r["eta"])][r["summary"]] += 1
    keys = sorted(cross.keys())
    for k in keys:
        tot = sum(cross[k].values())
        parts = ", ".join(f"{kk}={vv}({100*vv/tot:.0f}%)" for kk, vv in cross[k].most_common())
        print(f"  T/thr={k[0]:5.2f} eta={k[1]:6.3f}: {parts}")
    print()


# --------------------------------------------------------------------------------------
# Fase 3: ¿rescata un schedule decreciente los casos fallidos?
# --------------------------------------------------------------------------------------


def run_schedule_rescue(rows: list[dict], label: str, n_steps=3000, n_starts=6, ps=(0.5, 1.0)) -> None:
    """Re-corre con eta_t = eta0/(1+t)^p el MISMO campo y los MISMOS arranques de la fase de
    barrido (se reconstruyen desde la semilla de la fila, en el mismo orden de consumo del rng).

    Informa, por p, la clasificación resultante y los arranques que divergen antes y después:
    «asentarse» (cada arranque converge) y «acotarse» (ningún arranque diverge) son cosas
    distintas, y la segunda es la que importa para la acotación casi segura.
    """
    print(f"=== ¿Qué hace eta_t = eta0/(1+t)^p con los casos «{label}» bajo eta constante? ===")
    print(f"({len(rows)} combinaciones; mismo campo, mismos arranques, {n_steps} pasos)")
    before = Counter(r["summary"] for r in rows)
    starts_div_before = sum(r["n_diverge"] for r in rows)
    print(f"  antes (eta constante): {dict(before)}; arranques que divergen = {starts_div_before}/{len(rows) * n_starts}")
    for p in ps:
        after = Counter()
        starts_div_after = 0
        starts_stalled = 0
        for row in rows:
            R, d, structure, T, eta0 = row["R"], row["d"], row["structure"], row["T"], row["eta"]
            rng = np.random.default_rng(row["seed"])
            probe = make_field(R, d, structure, rng, T=1.0)
            fld = Field(Wq=probe.Wq, Wk=probe.Wk, Wv=probe.Wv, E=probe.E, T=T)
            v_scale = float(np.max(np.linalg.norm(fld.V, axis=1))) if fld.V.size else 1.0
            P0 = starting_points(rng, d, scale=max(3.0 * v_scale, 3.0), n=n_starts)
            res = classify_combo(fld, P0, n_steps, decreasing_eta(eta0, p))
            after[res["summary"]] += 1
            starts_div_after += res["n_diverge"]
            starts_stalled += res["n_stalled"]
        print(
            f"  p={p}: {dict(after)}; arranques que divergen = {starts_div_after}/{len(rows) * n_starts}; "
            f"estancados lejos de un punto fijo = {starts_stalled}/{len(rows) * n_starts}"
        )
    print()


# --------------------------------------------------------------------------------------
# Fase 4: barrido fino en T para localizar el umbral empírico
# --------------------------------------------------------------------------------------


def run_boundary_scan(n_steps=800, n_starts=8) -> None:
    print("=== BARRIDO FINO EN T: ¿hay un umbral empírico limpio, y coincide con K.3? ===")
    configs = [
        dict(R=3, d=1, structure="random"),
        dict(R=5, d=2, structure="random"),
        dict(R=10, d=5, structure="tied_kv"),
        dict(R=5, d=2, structure="onehot"),
    ]
    for cfg in configs:
        R, d, structure = cfg["R"], cfg["d"], cfg["structure"]
        seed = stable_seed(R, d, structure, "boundary-v1")
        rng = np.random.default_rng(seed)
        probe = make_field(R, d, structure, rng, T=1.0)
        thr = max(probe.threshold_k3(), 1e-6)
        eta = 0.02
        t_ratios = np.geomspace(0.01, 30, 24)
        v_scale = float(np.max(np.linalg.norm(probe.V, axis=1))) if probe.V.size else 1.0
        rng2 = np.random.default_rng(seed + 1)
        P0 = starting_points(rng2, d, scale=max(3.0 * v_scale, 3.0), n=n_starts)
        print(f"  --- R={R} d={d} estructura={structure} umbral_K3={thr:.4g} eta={eta} ---")
        last_summary = None
        crossing_ratio = None
        for tr in t_ratios:
            T = tr * thr
            fld = Field(Wq=probe.Wq, Wk=probe.Wk, Wv=probe.Wv, E=probe.E, T=T)
            res = classify_combo(fld, P0, n_steps, constant_eta(eta))
            tag = res["summary"]
            if tag == "unique_fixed_point" and last_summary not in (None, "unique_fixed_point") and crossing_ratio is None:
                crossing_ratio = tr
            print(f"    T/thr={tr:7.3f}  T={T:9.4g}  -> {tag}")
            last_summary = tag
        print(
            f"    >>> primera transición a punto-fijo-único observada cerca de T/thr ~= {crossing_ratio}"
            if crossing_ratio is not None
            else "    >>> no se observó transición limpia a punto-fijo-único en el rango barrido"
        )
        print()


# --------------------------------------------------------------------------------------
# main
# --------------------------------------------------------------------------------------


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument(
        "phase", choices=["sanity", "sweep", "schedule", "boundary", "all"], default="all", nargs="?"
    )
    args = ap.parse_args()

    if args.phase in ("sanity", "all"):
        run_sanity_checks()

    results = None
    if args.phase in ("sweep", "schedule", "all"):
        results = run_sweep()
        summarize_sweep(results)

    if args.phase in ("schedule", "all"):
        if results is None:
            results = run_sweep(verbose=False)
        unsettled = [r for r in results if r["summary"] not in ("unique_fixed_point", "diverge")]
        diverged = [r for r in results if r["summary"] == "diverge"]
        run_schedule_rescue(unsettled, "no se asientan")
        run_schedule_rescue(diverged, "divergen todos los arranques")

    if args.phase in ("boundary", "all"):
        run_boundary_scan()


if __name__ == "__main__":
    main()
