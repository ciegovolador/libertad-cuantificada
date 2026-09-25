#!/usr/bin/env python3
"""The smallest counterexample this project owns to BOTH Route-B conjectures.

Weinberger & Shayevitz (arXiv:1801.04103, Example 3.3) refute
"irreducible by coordinate => survives" with a balanced LTF on n=11. This script
exhibits one on n=5, in exact arithmetic, that refutes it AND the influence
reading at the same time -- and in the opposite direction from Majority:

    w = (8, 27, 58, 8, 23),  f(x) = sign(<w,x>)

    balanced, non-linear (degree 5), coordinate-irreducible,
    I[f] = 11/8 = 1.375 < 2,   yet NOT uniformly self-predicting.

So "I[f] < 2" is neither sufficient (this f) nor necessary (Majority_7, with
I = 2.1875, is USP). The mechanism here is the degree-1 spectrum (1,1,7,1,1)/8:
as rho -> 0 the noise operator reads f as a dictator on x_3.

Everything is Fraction-exact; no floating point in the certificate.
"""
from fractions import Fraction
from itertools import combinations, product

W = (8, 27, 58, 8, 23)
N = len(W)


def sign_ltf(x):
    s = sum(wi * xi for wi, xi in zip(W, x))
    assert s != 0, "weights admit a tie; f would be undefined"
    return 1 if s > 0 else -1


def fourier(vals, pts):
    coef = {}
    for r in range(N + 1):
        for S in combinations(range(N), r):
            acc = 0
            for x in pts:
                chi = 1
                for i in S:
                    chi *= x[i]
                acc += vals[x] * chi
            coef[S] = Fraction(acc, 2 ** N)
    return coef


def separable_coordinates(vals, pts):
    out = []
    for i in range(N):
        g, ok = {}, True
        for x in pts:
            rest = x[:i] + x[i + 1:]
            v = vals[x] * x[i]
            if g.setdefault(rest, v) != v:
                ok = False
                break
        if ok:
            out.append(i)
    return out


def main():
    pts = list(product([-1, 1], repeat=N))
    vals = {x: sign_ltf(x) for x in pts}
    coef = fourier(vals, pts)
    infl = sum(len(S) * c * c for S, c in coef.items())
    nz = [S for S, c in coef.items() if c != 0]

    print(f"weights            : {W}")
    print(f"balanced           : sum f = {sum(vals.values())}")
    print(f"non-zero coeffs    : {len(nz)}  (max degree {max(len(S) for S in nz)})")
    print(f"total influence    : {infl} = {float(infl)}   (< 2: {infl < 2})")
    print(f"degree-1 spectrum  : {[coef[(i,)] for i in range(N)]}")
    print(f"separable in       : {separable_coordinates(vals, pts) or 'no coordinate'}")

    # the certificate: one point and one rho where the rounding flips the value
    x = (1, 1, -1, 1, 1)
    rho = Fraction(1, 100)
    t = sum(coef[S] * rho ** len(S) * _chi(S, x) for S in coef)
    print(f"\ncertificate        : x={x}, rho={rho}")
    print(f"  f(x)             = {vals[x]}")
    print(f"  (T_rho f)(x)     = {t} = {float(t):.6f}")
    print(f"  sign mismatch    : {(t > 0) - (t < 0) != vals[x]}")
    assert (t > 0) - (t < 0) != vals[x], "certificate failed"


def _chi(S, x):
    p = 1
    for i in S:
        p *= x[i]
    return p


if __name__ == "__main__":
    main()
