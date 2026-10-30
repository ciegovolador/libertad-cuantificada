#!/usr/bin/env python3
"""Two players, one free energy: reciprocal mutual attention descends a joint partition function.

Companion to `coq/theories/CoupledFreeEnergyIsLyapunov.v` (the partition split, the cancellation
of the cross terms, the one-step descent, the rescaling that symmetrizes the Jacobian) and to
`coq/theories/FreeEnergyIsFastLyapunov.v` (each player's own loop form).

The satiated two-player game of Apéndice K.13, taken literally from
`analysis/delay_general_softmax.py`: each player reads the other as one more region,

    p <- p - eta * grad phi_P(p; e),   phi_P(p; e) = ln( sum_i exp<p, c_i> + exp<p, e> ),

and symmetrically for E.  The encounter <p, e> is ONE number seen from both sides (reciprocal
coupling), so with

    Phi(p, e) = ln( sum_i exp<p, c_i> + sum_j exp<e, d_j> + exp<p, e> )

(the union of both repertoires plus the encounter, counted once) one has, exactly,
grad_p phi_P = (Z / Z_P) d_p Phi and grad_e phi_E = (Z / Z_E) d_e Phi: the game is a
preconditioned gradient flow of Phi.  Measured:

  1. the identity, with analytic gradients;
  2. Phi along the ODE (RK4) and along the paper's own map at eta = 0.05: never increases;
  3. at every equilibrium found: the spectrum of the Jacobian is real, and stable <=> the Hessian
     of Phi is positive definite; multistable instances = several local minima of Phi;
  4. the rescaling D^(1/2) makes the own and cross blocks exactly symmetric, and the bisected step
     threshold is eta_0 = 2 / lambda_max(D^(1/2) H D^(1/2));
  5. general reciprocal coupling (random M, random dissipative loops K_P = M^T W_P, K_E = M W_E):
     Phi never increases and every run reaches an equilibrium;
  6. non-reciprocal coupling (E scores the encounter with the opposite sign): complex spectrum,
     read only at runs that reached an equilibrium;
  7. reciprocity is not sign (d = 1, E scores the encounter c times P's score): the cross product
     has the sign of c (1 + g pe)(1 + c g pe), a square at c = 1, negative in a window for
     0 < c != 1;
  8. d = 1: tr J = -(Var_P + Var_E) < 0 for every c, so Bendixson-Dulac excludes cycles;
  9. Morse count on the K.13 instances: sum (-1)^index = 1, every extra minimum with a saddle;
 10. a search for sustained oscillation under non-reciprocity in d = 2, 3.

Usage:   python3 analysis/coupled_free_energy_check.py
Artifact: artifacts/coupled_free_energy_check.json
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
ARTIFACT = ROOT / "artifacts" / "coupled_free_energy_check.json"

from delay_general_softmax import bisect_threshold, blocks, fixed_point, grad_phi, make_banks, step  # noqa: E402

CASES = ((2, 4), (3, 5), (4, 7), (6, 9))


def lse(a: np.ndarray) -> float:
    m = a.max()
    return float(m + np.log(np.exp(a - m).sum()))


def joint(x: np.ndarray, cp: np.ndarray, ce: np.ndarray, d: int):
    """Phi, its analytic gradient, and the two partition-function ratios Z/Z_P, Z/Z_E."""
    p, e = x[:d], x[d:]
    r = len(cp)
    a = np.concatenate([cp @ p, ce @ e, [p @ e]])
    w = np.exp(a - a.max())
    z, zp, ze = w.sum(), w[:r].sum() + w[-1], w[r:2 * r].sum() + w[-1]
    grad = np.concatenate([(w[:r] @ cp + w[-1] * e) / z, (w[r:2 * r] @ ce + w[-1] * p) / z])
    return lse(a), grad, z / zp, z / ze


def field(x: np.ndarray, cp, ce, d: int) -> np.ndarray:
    p, e = x[:d], x[d:]
    return -np.concatenate([grad_phi(p, np.vstack([cp, e])), grad_phi(e, np.vstack([ce, p]))])


def rk4(f, y: np.ndarray, dt: float, n: int, V):
    vals = [V(y)]
    for _ in range(n):
        k1 = f(y)
        k2 = f(y + dt / 2 * k1)
        k3 = f(y + dt / 2 * k2)
        k4 = f(y + dt * k3)
        y = y + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        vals.append(V(y))
    return y, np.array(vals)


def jac(F, x: np.ndarray, h: float = 1e-6) -> np.ndarray:
    return np.array([(F(x + h * u) - F(x - h * u)) / (2 * h) for u in np.eye(len(x))]).T


def satiated(seeds: int, starts: int, ode_steps: int, map_steps: int) -> dict:
    ident = 0.0
    ode_inc = map_inc = runs = 0
    n_eq = imag = mismatch = multi = 0
    imag_max = 0.0
    raw_asym = res_asym = eta_err = 0.0
    for d, r in CASES:
        for seed in range(seeds):
            cp, ce = make_banks(d, r, seed)
            Phi = lambda x: joint(x, cp, ce, d)[0]  # noqa: E731
            F = lambda x: field(x, cp, ce, d)  # noqa: E731
            rng = np.random.default_rng(seed + 7)
            found = []
            for _ in range(starts):
                x0 = rng.normal(size=2 * d) * 3.0
                _, g, dp, de = joint(x0, cp, ce, d)
                D = np.concatenate([np.full(d, dp), np.full(d, de)])
                ident = max(ident, float(np.abs(F(x0) + D * g).max()))
                _, v = rk4(F, x0, 0.05, ode_steps, Phi)
                ode_inc += bool(np.any(np.diff(v) > 1e-10))
                z, prev, inc = x0.copy(), Phi(x0), False
                for _ in range(map_steps):
                    pp, ee = step(z[:d], z[d:], z[d:], z[:d], cp, ce, 0.05)
                    z = np.concatenate([pp, ee])
                    val = Phi(z)
                    inc |= val > prev + 1e-12
                    prev = val
                map_inc += inc
                runs += 1
                if np.linalg.norm(F(z)) < 1e-8 and all(np.linalg.norm(z - q) > 1e-4 for q in found):
                    found.append(z)
            multi += len(found) >= 2
            for z in found:
                J = jac(F, z)
                H = jac(lambda y: joint(y, cp, ce, d)[1], z)
                H = (H + H.T) / 2
                ev = np.linalg.eigvals(J)
                imag_max = max(imag_max, float(np.abs(ev.imag).max()))
                mismatch += bool((ev.real.max() < 0) != (np.linalg.eigvalsh(H).min() > 0))
                n_eq += 1
            # rescaling at the canonical fixed point, and the exact step threshold
            x = fixed_point(cp, ce, d)
            _, _, dp, de = joint(x, cp, ce, d)
            s = np.sqrt(np.concatenate([np.full(d, dp), np.full(d, de)]))
            A, B = blocks(x, cp, ce, d, 1.0)
            asym = lambda X: float(np.abs(X - X.T).max())  # noqa: E731
            resc = lambda X: (X / s[:, None]) * s[None, :]  # noqa: E731
            raw_asym = max(raw_asym, asym(A - np.eye(2 * d)), asym(B))
            res_asym = max(res_asym, asym(resc(A - np.eye(2 * d))), asym(resc(B)))
            G = resc(np.eye(2 * d) - (A + B))
            lam = float(np.linalg.eigvalsh((G + G.T) / 2).max())
            eta_err = max(eta_err, abs(bisect_threshold(x, cp, ce, d, 0) * lam / 2 - 1))
    imag = imag_max
    return {
        "instances": len(CASES) * seeds,
        "identity_max_error": ident,
        "runs": runs,
        "ode_Phi_increases": ode_inc,
        "map_Phi_increases_eta_0p05": map_inc,
        "equilibria": n_eq,
        "max_imaginary_part_of_spectrum": imag,
        "stable_vs_hessian_pd_mismatches": mismatch,
        "multistable_instances": multi,
        "raw_block_asymmetry_max": raw_asym,
        "rescaled_block_asymmetry_max": res_asym,
        "eta0_vs_2_over_lambda_max_rel_error": eta_err,
    }


def bank(rng, d: int, r: int) -> np.ndarray:
    c = rng.normal(size=(r, d))
    return c - c.mean(0)


def centroid(x: np.ndarray, A: np.ndarray, regs: np.ndarray) -> np.ndarray:
    a = regs @ (A.T @ x)
    w = np.exp(a - a.max())
    w /= w.sum()
    return w @ regs


def dissipative(rng, d: int) -> np.ndarray:
    S = rng.normal(size=(d, d))
    S = S @ S.T + 0.3 * np.eye(d)
    A = rng.normal(size=(d, d))
    return -S + (A - A.T)


def reciprocal(n_runs: int, steps: int, long_steps: int, seed: int) -> dict:
    rng = np.random.default_rng(seed)
    inc = slow = 0
    worst = 0.0
    for _ in range(n_runs):
        d = int(rng.integers(2, 4))
        r = int(rng.integers(d + 2, 7))
        cp, ce = bank(rng, d, r), bank(rng, d, r)
        M = rng.normal(size=(d, d)) + 2 * np.eye(d)
        WP = np.linalg.solve(M.T, dissipative(rng, d))
        WE = np.linalg.solve(M, dissipative(rng, d))

        def f(x):
            p, e = x[:d], x[d:]
            return np.concatenate([WP @ centroid(p, M, np.vstack([cp, e])), WE @ centroid(e, M.T, np.vstack([ce, p]))])

        def Phi(x):
            p, e = x[:d], x[d:]
            return lse(np.concatenate([cp @ (M.T @ p), ce @ (M @ e), [p @ M @ e]]))

        y, v = rk4(f, rng.normal(size=2 * d) * 2, 0.01, steps, Phi)
        inc += bool(np.any(np.diff(v) > 1e-9))
        if np.linalg.norm(f(y)) > 1e-6:
            slow += 1
            y, v2 = rk4(f, y, 0.02, long_steps, Phi)
            inc += bool(np.any(np.diff(v2) > 1e-9))
        worst = max(worst, float(np.linalg.norm(f(y))))
    return {"runs": n_runs, "Phi_increases": inc, "slow_runs_reintegrated": slow, "worst_final_residual": worst}


def nonreciprocal(n_runs: int, steps: int, seed: int) -> dict:
    """Pursuit-evasion. The Jacobian is read only where the run actually reached an equilibrium."""
    rng = np.random.default_rng(seed)
    cplx = reached = 0
    min_imag = np.inf
    for _ in range(n_runs):
        d, r = 2, 4
        cp, ce = bank(rng, d, r), bank(rng, d, r)
        f = encounter_field(cp, ce, d, rng.uniform(1, 4), -1.0)
        y, _ = rk4(f, rng.normal(size=2 * d), 0.01, steps, lambda z: 0.0)
        if np.linalg.norm(f(y)) > 1e-8:
            continue
        reached += 1
        im = float(np.abs(np.linalg.eigvals(jac(f, y)).imag).max())
        cplx += im > 1e-6
        min_imag = min(min_imag, im)
    return {"runs": n_runs, "reached_equilibrium": reached, "equilibria_with_complex_spectrum": cplx,
            "min_abs_imaginary_part": min_imag}


def encounter_field(cp: np.ndarray, ce: np.ndarray, d: int, g: float, c: float):
    """E scores the encounter c times P's score: c = 1 reciprocal, c = -1 pursuit-evasion."""
    def f(x):
        p, e = x[:d], x[d:]
        return -np.concatenate([centroid(p, np.eye(d), np.vstack([cp, g * e])),
                                centroid(e, np.eye(d), np.vstack([ce, c * g * p]))])
    return f


def newton(f, x: np.ndarray, iters: int = 80):
    for _ in range(iters):
        J = jac(f, x)
        try:
            dx = np.linalg.solve(J, -f(x))
        except np.linalg.LinAlgError:
            return None
        t = 1.0
        while t > 1e-5 and np.linalg.norm(f(x + t * dx)) >= np.linalg.norm(f(x)):
            t /= 2
        x = x + t * dx
        if np.linalg.norm(f(x)) < 1e-12:
            return x
    return None


def reciprocity_sweep(n_inst: int, seed: int, cs=(1.0, 0.2, 5.0, -1.0)) -> dict:
    """Scalar channel (d = 1). At an equilibrium the cross entries are -pi_X g (1 + g pe) and
    -pi'_X c g (1 + c g pe): the encounter enters as a place and as a score.  Reciprocal (c = 1)
    makes their product a square; the nominal sign of c does not decide."""
    out = {}
    for c in cs:
        rng = np.random.default_rng(seed)
        n = cplx = agree = 0
        for _ in range(n_inst):
            cp, ce = bank(rng, 1, 2), bank(rng, 1, 2)
            g = rng.uniform(1, 4)
            f = encounter_field(cp, ce, 1, g, c)
            for _ in range(3):
                x = newton(f, rng.normal(size=2) * 1.5)
                if x is None:
                    continue
                J = jac(f, x)
                n += 1
                cplx += bool(np.abs(np.linalg.eigvals(J).imag).max() > 1e-7)
                pe = x[0] * x[1]
                agree += bool((c * (1 + g * pe) * (1 + c * g * pe) < 0) == (J[0, 1] * J[1, 0] < 0))
        out[f"c={c:g}"] = {"equilibria": n, "complex_spectrum": cplx, "sign_formula_agrees": agree}
    return out


def planar_divergence(n_points: int, seed: int) -> dict:
    """d = 1: each own block is a variance, so tr J = -(Var_P + Var_E) < 0 everywhere, for every
    coupling c; Bendixson-Dulac then excludes periodic orbits in the plane."""
    rng = np.random.default_rng(seed)
    worst = 0.0
    max_trace = -np.inf
    for _ in range(n_points):
        cp, ce = bank(rng, 1, 2), bank(rng, 1, 2)
        g, c = rng.uniform(1, 4), rng.uniform(-3, 3)
        x = rng.normal(size=2) * 2
        regs_p, regs_e = np.vstack([cp, g * x[1:]]), np.vstack([ce, c * g * x[:1]])

        def var(z, regs):
            a = regs[:, 0] * z
            w = np.exp(a - a.max())
            w /= w.sum()
            return float(w @ regs[:, 0] ** 2 - (w @ regs[:, 0]) ** 2)

        tr = float(np.trace(jac(encounter_field(cp, ce, 1, g, c), x)))
        worst = max(worst, abs(tr + var(x[0], regs_p) + var(x[1], regs_e)))
        max_trace = max(max_trace, tr)
    return {"points": n_points, "trace_vs_minus_variances_max_error": worst, "max_trace": max_trace}


def morse_count(starts: int) -> dict:
    """K.13 instances: all equilibria by Newton, Morse index = number of negative eigenvalues of
    the Hessian of Phi.  Poincare-Hopf for coercive Phi: sum (-1)^index = 1."""
    violations = multistable = with_saddle = 0
    patterns = {}
    for d, r in CASES:
        for seed in range(6):
            cp, ce = make_banks(d, r, seed)
            F = lambda x: field(x, cp, ce, d)  # noqa: E731
            rng = np.random.default_rng(100 + seed)
            eqs = []
            for _ in range(starts):
                x = newton(F, rng.normal(size=2 * d) * rng.choice([0.5, 1.5, 3.0]))
                if x is not None and all(np.linalg.norm(x - q) > 1e-5 for q in eqs):
                    eqs.append(x)
            inds = []
            for x in eqs:
                H = jac(lambda y: joint(y, cp, ce, d)[1], x)
                inds.append(int((np.linalg.eigvalsh((H + H.T) / 2) < 0).sum()))
            violations += sum((-1) ** i for i in inds) != 1
            minima = inds.count(0)
            multistable += minima >= 2
            with_saddle += minima >= 2 and inds.count(1) >= minima - 1
            key = str(sorted(inds))
            patterns[key] = patterns.get(key, 0) + 1
    return {"instances": len(CASES) * 6, "poincare_hopf_violations": violations,
            "multistable": multistable, "multistable_with_saddles": with_saddle,
            "index_patterns": patterns}


def cycle_search(per_cell: int, transient: int, windows: int, seed: int) -> dict:
    """d in {2, 3}, small own banks, strong encounter, non-reciprocal: look for sustained
    oscillation: last window's amplitude above 1e-3 and at least 0.7 of the first, confirmed on a
    continuation ten times longer."""
    rng = np.random.default_rng(seed)
    tried = persistent = flagged = 0
    for d in (2, 3):
        for s in (0.05, 0.2, 0.6):
            for c in (-1.0, -0.5):
                for g in (1.0, 2.5, 5.0):
                    for _ in range(per_cell):
                        tried += 1
                        f = encounter_field(s * bank(rng, d, d + 2), s * bank(rng, d, d + 2), d, g, c)
                        y = rk4(f, rng.normal(size=2 * d), 0.02, transient, lambda z: 0.0)[0]
                        amps = []
                        for _ in range(windows):
                            tr = []
                            for _ in range(1000):
                                y = rk4(f, y, 0.02, 5, lambda z: 0.0)[0]
                                tr.append(y)
                            amps.append(float(np.ptp(np.array(tr), axis=0).max()))
                            y = rk4(f, y, 0.02, transient, lambda z: 0.0)[0]
                        if not (amps[-1] > 1e-3 and amps[-1] > 0.7 * amps[0]):
                            continue
                        flagged += 1
                        # a slow spiral passes the short test: continue ten times longer
                        for _ in range(2):
                            y = rk4(f, y, 0.02, 10 * transient, lambda z: 0.0)[0]
                            tr = []
                            for _ in range(1000):
                                y = rk4(f, y, 0.02, 5, lambda z: 0.0)[0]
                                tr.append(y)
                            amps.append(float(np.ptp(np.array(tr), axis=0).max()))
                        persistent += amps[-1] > 1e-3 and amps[-1] > 0.7 * amps[0]
    return {"instances": tried, "flagged_by_short_test": flagged, "sustained_oscillations": persistent}


def main(seeds=6, starts=12, ode_steps=4000, map_steps=40000, n_reciprocal=80, reciprocal_steps=20000,
         reciprocal_long=200000, n_nonreciprocal=40, nonreciprocal_steps=60000, n_sweep=200,
         n_planar=400, morse_starts=300, cycle_per_cell=3, cycle_transient=10000, cycle_windows=3,
         write=True) -> dict:
    out = {
        "satiated_K13": satiated(seeds, starts, ode_steps, map_steps),
        "reciprocal_dissipative": reciprocal(n_reciprocal, reciprocal_steps, reciprocal_long, seed=3),
        "nonreciprocal_pursuit_evasion": nonreciprocal(n_nonreciprocal, nonreciprocal_steps, seed=4),
        "reciprocity_is_not_sign_d1": reciprocity_sweep(n_sweep, seed=11),
        "planar_divergence_d1": planar_divergence(n_planar, seed=12),
        "morse_count_K13": morse_count(morse_starts),
        "cycle_search_nonreciprocal": cycle_search(cycle_per_cell, cycle_transient, cycle_windows, seed=21),
    }
    if write:
        ARTIFACT.write_text(json.dumps(out, indent=1) + "\n")
    return out


if __name__ == "__main__":
    print(json.dumps(main(), indent=1))
