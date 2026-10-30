#!/usr/bin/env python3
"""Computer-assisted proof: Teorema 1(i) has an instance on the coupled map F itself.

Companion to `analysis/scale_ray_no_nash_probe.py` (which FINDS the instance by floating
point) and to `sources/rayo-de-escala-sin-nash-miope-2026-10-01.md`.  This script PROVES it,
in rigorous interval arithmetic (mpmath `iv`, outward rounding, 200 bits).  No finite
differences anywhere: every Jacobian comes from forward-mode automatic differentiation
evaluated on intervals.

The instance (probe seed 0, value sign +1, gauge-invariant rules A = Wq^T Wk):
  F on x = (p, p', e, e') in R^8, EMA live, lam' = beta = 0.3, eta = 0.1, T = 1, mu = 0.05,
  P attends to [C_P ; e], E to [C_E ; p], W_v^X = s * u_X v_X^T EXACTLY rank one.
  Penalty mu/2 ||A||_F^2.  This is NOT the factorized game with the gauge removed: that quotient
  carries mu ||A||_F, degree one, where the ray saddle survives (Proposicion 23(iv)).
All parameters are the IEEE doubles the probe uses, taken as exact rationals.

What is certified (each a separate check, all must pass):
  (E) Krawczyk: the 12-dim system  { slow field g = 0 ;  v_X . <r>_w = 0 ;  n_X . state = kappa_X }
      has a UNIQUE zero z* in an explicit box.  At z*, (p,p,e,e) is a fixed point of F on the
      leaf {n_X . (beta s + lam s') = (beta+lam) kappa_X}, and A* is stationary for the slow field.
  (F) rho(D_xF restricted to the leaf tangent) < 1 at z*: P > 0 and P - R^T P R > 0 by
      interval Cholesky, for every R in the enclosure.  The leaf tangent is exactly invariant
      (W_v exactly rank one), so R is well defined.  Since D_s H is certified invertible, the
      implicit-function theorem gives a C^1 branch of leaf fixed points around A*, and rho < 1
      persists on a neighbourhood: the local fast stability of K.4, relative to the leaf.
  (S) J = D_A gbar = g_A - g_s (H_s)^{-1} H_A is POSITIVE-STABLE: P > 0 and P J + J^T P > 0
      by interval Cholesky.  Teorema 1(i) then gives local exponential stability of A*.

Usage:   python3 analysis/certify_theorem1_instance.py
Artifact: artifacts/certify_theorem1_instance.json
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import mpmath
import numpy as np
from mpmath import iv, mp

sys.path.insert(0, str(Path(__file__).resolve().parent))
import scale_ray_no_nash_probe as probe  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
ARTIFACT = ROOT / "artifacts" / "certify_theorem1_instance.json"

PREC = 200
mp.prec = PREC
iv.prec = PREC

SEED, VSIGN, D, NREG = 0, 1.0, 2, 3
TARGET_NORM = 1.08664  # the soft instance reported by the probe


# ---------------------------------------------------------------- forward-mode AD


class AD:
    """value + gradient over an arbitrary number type (mp.mpf or iv.mpf)."""

    __slots__ = ("v", "g")

    def __init__(self, v, g):
        self.v, self.g = v, g

    def _lift(self, o):
        return o if isinstance(o, AD) else AD(o, [0 * gi for gi in self.g])

    def __add__(self, o):
        o = self._lift(o)
        return AD(self.v + o.v, [a + b for a, b in zip(self.g, o.g)])

    __radd__ = __add__

    def __sub__(self, o):
        o = self._lift(o)
        return AD(self.v - o.v, [a - b for a, b in zip(self.g, o.g)])

    def __rsub__(self, o):
        return self._lift(o) - self

    def __neg__(self):
        return AD(-self.v, [-a for a in self.g])

    def __mul__(self, o):
        o = self._lift(o)
        return AD(self.v * o.v, [a * o.v + self.v * b for a, b in zip(self.g, o.g)])

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = self._lift(o)
        q = self.v / o.v
        return AD(q, [(a - q * b) / o.v for a, b in zip(self.g, o.g)])


def ad_exp(x, ctx):
    e = ctx.exp(x.v)
    return AD(e, [e * a for a in x.g])


def variables(vals, zero):
    n = len(vals)
    return [AD(v, [zero + (1 if j == i else 0) for j in range(n)]) for i, v in enumerate(vals)]


# ---------------------------------------------------------------- the exact model


def exact_model():
    """Reproduce the probe's random draws; make W_v EXACTLY rank one."""
    rng = np.random.default_rng(SEED)
    CP = rng.normal(size=(NREG, D))
    CE = rng.normal(size=(NREG, D))
    uv = []
    for _ in range(2):
        u = rng.normal(size=(D, 1))[:, 0]
        v = rng.normal(size=(1, D))[0] / np.sqrt(D)  # the double v/sqrt(d) IS the model
        uv.append((u, v))
    rng0 = np.random.default_rng(SEED + 7)
    p0 = rng0.normal(size=D)
    e0 = rng0.normal(size=D)
    return CP, CE, uv, p0, e0


CP, CE, UV, P0, E0 = exact_model()
(UP, VP), (UE, VE) = UV
NP_ = np.array([-UP[1], UP[0]])  # ker W_v^T for rank one: n perpendicular to u, exact
NE_ = np.array([-UE[1], UE[0]])
KP = float(NP_ @ P0)  # leaf constants; any value defines a leaf, these are the probe's
KE = float(NE_ @ E0)
LAM, BETA, ETA, MU, T = probe.LAM, probe.BETA, probe.ETA, probe.MU, probe.T


def centroid(q, regs, A, ctx):
    """<r>_w with a_i = q^T A r_i / T ; q, A, regs entries may be AD."""
    a = []
    for r in regs:
        Ar = [sum(A[k][l] * r[l] for l in range(D)) for k in range(D)]
        a.append(sum(q[k] * Ar[k] for k in range(D)) / T)
    ex = [ad_exp(ai, ctx) for ai in a]
    Z = ex[0]
    for x in ex[1:]:
        Z = Z + x
    return [sum((ex[i] / Z) * regs[i][k] for i in range(len(regs))) for k in range(D)]


def unpack(z):
    AP = [[z[0], z[1]], [z[2], z[3]]]
    AE = [[z[4], z[5]], [z[6], z[7]]]
    return AP, AE, [z[8], z[9]], [z[10], z[11]]


def system(z, ctx):
    """G(z) = (g_P, g_E, H) with z = (A_P, A_E, p, e); 12 equations, 12 unknowns."""
    AP, AE, p, e = unpack(z)
    cP = centroid(p, [list(r) for r in CP] + [e], AP, ctx)
    cE = centroid(e, [list(r) for r in CE] + [p], AE, ctx)
    gP = [-(p[k] * cP[l]) / T + MU * AP[k][l] for k in range(D) for l in range(D)]
    gE = [-(e[k] * cE[l]) / T + MU * AE[k][l] for k in range(D) for l in range(D)]
    H = [sum(VP[k] * cP[k] for k in range(D)), sum(VE[k] * cE[k] for k in range(D)),
         sum(NP_[k] * p[k] for k in range(D)) - KP, sum(NE_[k] * e[k] for k in range(D)) - KE]
    return gP + gE + H


def F_map(x, AP, AE, ctx):
    """the coupled map on x = (p, p', e, e'), W_v^X = VSIGN * u v^T exactly."""
    p, pp, e, ee = x[0:2], x[2:4], x[4:6], x[6:8]
    zg = [0 * gi for gi in x[0].g]

    def lift(M):  # iv constants do not defer to AD.__rmul__, so wrap them
        return [[m if isinstance(m, AD) else AD(m, list(zg)) for m in row] for row in M]

    AP, AE = lift(AP), lift(AE)
    cP = centroid(p, [list(r) for r in CP] + [e], AP, ctx)
    cE = centroid(e, [list(r) for r in CE] + [p], AE, ctx)
    sP = sum(VP[k] * cP[k] for k in range(D))
    sE = sum(VE[k] * cE[k] for k in range(D))
    # 1 - lam must be the EXACT real 1 - lam (a float subtraction rounds, and then the
    # leaf functional is no longer conserved): compute it in the interval context.
    one = ctx.mpf(1)
    a, b = one - LAM, one - BETA
    return ([p[k] * a + LAM * pp[k] + sP * ETA * VSIGN * UP[k] for k in range(D)]
            + [pp[k] * b + BETA * p[k] for k in range(D)]
            + [e[k] * a + LAM * ee[k] + sE * ETA * VSIGN * UE[k] for k in range(D)]
            + [ee[k] * b + BETA * e[k] for k in range(D)])


def jac_of(fun, point, ctx, zero):
    xs = variables(point, zero)
    out = fun(xs)
    return [[o.g[j] for j in range(len(point))] for o in out], [o.v for o in out]


# ---------------------------------------------------------------- interval linear algebra


def iv_cholesky_ok(S):
    """True iff interval Cholesky succeeds: every symmetric matrix in S is positive definite."""
    n = len(S)
    L = [[None] * n for _ in range(n)]
    for j in range(n):
        s = S[j][j] - sum((L[j][k] ** 2 for k in range(j)), iv.mpf(0))
        if not s.a > 0:
            return False, float(mpmath.mpf(s.a))
        L[j][j] = iv.sqrt(s)
        for i in range(j + 1, n):
            L[i][j] = (S[i][j] - sum((L[i][k] * L[j][k] for k in range(j)), iv.mpf(0))) / L[j][j]
    return True, None


def symmetrize(S):
    """S encloses a SYMMETRIC matrix: both S_ij and S_ji enclose the same number."""
    n = len(S)
    out = [[None] * n for _ in range(n)]
    for i in range(n):
        for j in range(n):
            a, b = S[i][j], S[j][i]
            lo, hi = max(a.a, b.a), min(a.b, b.b)
            assert lo <= hi, "enclosures of a symmetric entry are disjoint: bug"
            out[i][j] = iv.mpf([lo, hi])
    return out


def iv_matmul(A, B):
    return [[sum((A[i][k] * B[k][j] for k in range(len(B))), iv.mpf(0))
             for j in range(len(B[0]))] for i in range(len(A))]


def iv_T(A):
    return [list(r) for r in zip(*A)]


def iv_solve(Aiv, Biv):
    """Interval Gauss-Jordan for A X = B; pivots must exclude zero (certifies A invertible)."""
    n = len(Aiv)
    M = [list(Aiv[i]) + list(Biv[i]) for i in range(n)]
    for c in range(n):
        piv = max(range(c, n), key=lambda r: abs(mpmath.mpf(M[r][c].mid)))
        M[c], M[piv] = M[piv], M[c]
        if M[c][c].a <= 0 <= M[c][c].b:
            raise ArithmeticError("pivot interval contains 0")
        pv = M[c][c]
        M[c] = [x / pv for x in M[c]]
        for r in range(n):
            if r != c:
                f = M[r][c]
                M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return [row[n:] for row in M]


def mp_lyap_cont(J):
    """P with P J + J^T P = 2 I (midpoint, exact arithmetic not needed: it is only a guess)."""
    n = J.rows
    K = mp.zeros(n * n, n * n)
    for i in range(n):
        for j in range(n):
            for k in range(n):
                K[i * n + j, i * n + k] += J[k, j]      # (P J)_ij = sum_k P_ik J_kj
                K[i * n + j, k * n + j] += J[k, i]      # (J^T P)_ij = sum_k J_ki P_kj
    rhs = mp.matrix([2 if i == j else 0 for i in range(n) for j in range(n)])
    x = mp.lu_solve(K, rhs)
    P = mp.matrix(n, n)
    for i in range(n):
        for j in range(n):
            P[i, j] = (x[i * n + j] + x[j * n + i]) / 2
    return P


def mp_lyap_disc(R):
    """P with P - R^T P R = I (midpoint guess)."""
    n = R.rows
    K = mp.eye(n * n)
    for i in range(n):
        for j in range(n):
            for k in range(n):
                for l in range(n):
                    K[i * n + j, k * n + l] -= R[k, i] * R[l, j]
    x = mp.lu_solve(K, mp.matrix([1 if i == j else 0 for i in range(n) for j in range(n)]))
    P = mp.matrix(n, n)
    for i in range(n):
        for j in range(n):
            P[i, j] = (x[i * n + j] + x[j * n + i]) / 2
    return P


def to_iv(M):
    return [[iv.mpf(M[i, j]) for j in range(M.cols)] for i in range(M.rows)]


def mid(Miv):
    return mp.matrix([[mpmath.mpf(x.mid) for x in row] for row in Miv])


# ---------------------------------------------------------------- the proof


def float_instance():
    """Find the probe's soft instance in floating point, as a 12-vector (A_P, A_E, p, e)."""
    G = probe.Game(SEED, factorized=False, vsign=VSIGN)
    rng = np.random.default_rng(SEED + 7)
    x0 = np.concatenate([np.tile(rng.normal(size=D), 2), np.tile(rng.normal(size=D), 2)])
    Q, _ = G.leaf_basis()
    Qp = np.linalg.pinv(Q)
    n = G.nth
    for _ in range(probe.TRIES):
        def joint(zz):
            x = x0 + Q @ zz[n:]
            return np.concatenate([Qp @ (G.F(x, zz[:n]) - x), G.g(x, zz[:n])])

        z, ok = probe.newton(joint, np.concatenate([rng.normal(size=n) * 1.5,
                                                    rng.normal(size=Q.shape[1]) * 0.5]))
        if ok and abs(np.linalg.norm(z[:n]) - TARGET_NORM) < 1e-4:
            x = x0 + Q @ z[n:]
            return np.concatenate([z[:n], x[0:2], x[4:6]])
    raise RuntimeError("soft instance not found")


def certify() -> dict:
    z0 = float_instance()

    # 1. refine in 200-bit floating point (Newton with AD Jacobian)
    z = [mp.mpf(float(t)) for t in z0]
    for _ in range(40):
        Jm, Gv = jac_of(lambda zz: system(zz, mp), z, mp, mp.mpf(0))
        dz = mp.lu_solve(mp.matrix(Jm), -mp.matrix(Gv))
        z = [zi + dzi for zi, dzi in zip(z, dz)]
        if mp.norm(dz) < mp.mpf(10) ** -55:
            break
    resid = mp.norm(mp.matrix(jac_of(lambda zz: system(zz, mp), z, mp, mp.mpf(0))[1]))

    # 2. Krawczyk on a box of radius r
    r = mp.mpf(10) ** -40
    X = [iv.mpf([zi - r, zi + r]) for zi in z]
    zt = [iv.mpf(zi) for zi in z]
    Jx, _ = jac_of(lambda zz: system(zz, iv), X, iv, iv.mpf(0))
    _, Gz = jac_of(lambda zz: system(zz, iv), zt, iv, iv.mpf(0))
    Y = to_iv(mp.inverse(mid(Jx)))
    YG = iv_matmul(Y, [[g] for g in Gz])
    YJ = iv_matmul(Y, Jx)
    n = len(z)
    K = []
    for i in range(n):
        acc = zt[i] - YG[i][0]
        for j in range(n):
            acc += ((1 if i == j else 0) - YJ[i][j]) * (X[j] - zt[j])
        K.append(acc)
    krawczyk = all(X[i].a < K[i].a and K[i].b < X[i].b for i in range(n))
    width_K = max(float(mpmath.mpf(K[i].delta)) for i in range(n))

    # The whole remaining argument is evaluated on X, which contains the unique zero z*.
    AP, AE, p, e = unpack(X)

    # 3. fast stability on the leaf: R = (Q^T Q)^{-1} Q^T D Q, exact basis Q
    xstar = list(p) + list(p) + list(e) + list(e)
    DF, _ = jac_of(lambda xx: F_map(xx, AP, AE, iv), xstar, iv, iv.mpf(0))
    nP, nE = NP_, NE_
    uP, uE = UP, UE
    cols = []
    for (u, nvec, off) in ((uP, nP, 0), (uE, nE, 4)):
        # tangent of {beta n.s + lam n.s' = const}: (u,0), (0,u), (lam n, -beta n)
        L_, B_ = iv.mpf(LAM), iv.mpf(BETA)
        n0, n1 = iv.mpf(nvec[0]), iv.mpf(nvec[1])
        for vec in ([u[0], u[1], 0, 0], [0, 0, u[0], u[1]], [L_ * n0, L_ * n1, -B_ * n0, -B_ * n1]):
            col = [iv.mpf(0)] * 8
            col[off:off + 4] = [iv.mpf(t) if not isinstance(t, type(L_)) else t for t in vec]
            cols.append(col)
    Q = [[cols[j][i] for j in range(6)] for i in range(8)]
    # the conserved functionals l_X . x must satisfy l D = l exactly (enclosure contains 0)
    ell = []
    for nvec, off in ((nP, 0), (nE, 4)):
        row = [iv.mpf(0)] * 8
        row[off:off + 4] = [iv.mpf(BETA) * nvec[0], iv.mpf(BETA) * nvec[1],
                            iv.mpf(LAM) * nvec[0], iv.mpf(LAM) * nvec[1]]
        ell.append(row)
    lD = iv_matmul(ell, DF)
    conserved_ok = all(lD[i][j].a - ell[i][j].b <= 0 <= lD[i][j].b - ell[i][j].a
                       for i in range(2) for j in range(8))
    QT = iv_T(Q)
    R = iv_solve(iv_matmul(QT, Q), iv_matmul(QT, iv_matmul(DF, Q)))
    # the residual D Q - Q R must CONTAIN 0 (invariance; a sanity check, not part of the proof)
    res = iv_matmul(DF, Q)
    QR = iv_matmul(Q, R)
    invariant_ok = all(res[i][j].a - QR[i][j].b <= 0 <= res[i][j].b - QR[i][j].a
                       for i in range(8) for j in range(6))
    Rm = mid(R)
    Pd = to_iv(mp_lyap_disc(Rm))
    Sd = symmetrize([[Pd[i][j] - sum((R[k][i] * sum((Pd[k][l] * R[l][j] for l in range(6)), iv.mpf(0))
                                       for k in range(6)), iv.mpf(0)) for j in range(6)] for i in range(6)])
    fast_P_pd, _ = iv_cholesky_ok(symmetrize(Pd))
    fast_ok, _ = iv_cholesky_ok(Sd)
    rho_mid = max(abs(complex(ev)) for ev in mp.eig(Rm)[0])

    # 4. slow positive-stability: J = g_A - g_s H_s^{-1} H_A on the box
    gA = [row[0:8] for row in Jx[0:8]]
    gs = [row[8:12] for row in Jx[0:8]]
    HA = [row[0:8] for row in Jx[8:12]]
    Hs = [row[8:12] for row in Jx[8:12]]
    Hs_inv_HA = iv_solve(Hs, HA)          # also certifies H_s invertible: IFT branch exists
    corr = iv_matmul(gs, Hs_inv_HA)
    J = [[gA[i][j] - corr[i][j] for j in range(8)] for i in range(8)]
    Jm = mid(J)
    Ps = to_iv(mp_lyap_cont(Jm))
    PJ = iv_matmul(Ps, J)
    Ss = symmetrize([[PJ[i][j] + PJ[j][i] for j in range(8)] for i in range(8)])
    slow_P_pd, _ = iv_cholesky_ok(symmetrize(Ps))
    slow_ok, _ = iv_cholesky_ok(Ss)
    kappa_mid = min(complex(ev).real for ev in mp.eig(Jm)[0])

    certified = all([krawczyk, invariant_ok, conserved_ok, fast_P_pd, fast_ok, slow_P_pd, slow_ok])
    out = {
        "instance": {"seed": SEED, "value_sign": VSIGN, "d": D, "regions_bank": NREG,
                     "lam": LAM, "beta": BETA, "eta": ETA, "mu": MU, "T": T,
                     "A_P": [mpmath.nstr(mpmath.mpf(x.mid), 20) for x in X[0:4]],
                     "A_E": [mpmath.nstr(mpmath.mpf(x.mid), 20) for x in X[4:8]],
                     "p": [mpmath.nstr(mpmath.mpf(x.mid), 20) for x in X[8:10]],
                     "e": [mpmath.nstr(mpmath.mpf(x.mid), 20) for x in X[10:12]]},
        "precision_bits": PREC,
        "newton_residual": float(resid),
        "box_radius": float(r),
        "krawczyk_contained": krawczyk,
        "krawczyk_width": width_K,
        "leaf_invariance_consistent": invariant_ok,
        "leaf_functional_conserved": conserved_ok,
        "fast": {"lyapunov_P_positive": fast_P_pd, "P_minus_RtPR_positive": fast_ok,
                 "rho_leaf_midpoint": float(rho_mid)},
        "slow": {"lyapunov_P_positive": slow_P_pd, "PJ_plus_JtP_positive": slow_ok,
                 "kappa0_midpoint": float(kappa_mid)},
        "certified": certified,
    }
    return out


def main() -> None:
    global VSIGN, ETA
    out = certify()
    # Controls. The joint fixed point and J do not depend on eta or on the sign of W_v; the
    # fast layer does.  In the small-eta limit fast stability is decided by the continuous
    # behaviour Jacobian M, and W_v -> -W_v negates M -- so at eta = 0.01 the flipped sign
    # must NOT certify (a certifier that passes everything proves nothing), while at the
    # probe's eta = 0.1 second-order damping makes BOTH signs fast-stable.
    controls = []
    for vs, eta in ((1.0, 0.01), (-1.0, 0.01), (-1.0, probe.ETA)):
        VSIGN, ETA = vs, eta
        c = certify()
        controls.append({"value_sign": vs, "eta": eta, "certified": c["certified"],
                         "fast_P_positive": c["fast"]["lyapunov_P_positive"],
                         "rho_leaf_midpoint": c["fast"]["rho_leaf_midpoint"],
                         "kappa0_midpoint": c["slow"]["kappa0_midpoint"]})
    VSIGN, ETA = 1.0, probe.ETA
    out["controls"] = controls
    text = json.dumps(out, indent=2)
    ARTIFACT.write_text(text + "\n", encoding="utf-8")
    print(text)
    if not out["certified"]:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
