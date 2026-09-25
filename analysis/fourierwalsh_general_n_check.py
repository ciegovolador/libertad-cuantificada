"""Verificación independiente (numpy, sin Coq) de la identidad general-n del
operador de ruido de Boole / kernel de claves de cubo (Proposición 21(i),
Apéndice L.4):

    sum_j w_j * chi_S(j) = tanh(theta)^{|S|} * chi_S(istar)

con j recorriendo {+-1}^n, w_j = exp(alpha_j/T) / Z, alpha_j = (1/n)<s(istar),s(j)>,
chi_S(j) = prod_{l in S} s_l(j), y theta := 1/(n*T).

Verifica también los dos átomos por coordenada (FourierWalshAtomosCoordenada.v):
    sum_{b in {+-1}} exp(t*a*b)       = 2*cosh(t)
    sum_{b in {+-1}} exp(t*a*b) * b   = 2*a*sinh(t)
Esta es la PRUEBA INDEPENDIENTE del chunk 2 (el archivo nativo debe coincidir).
"""
import itertools
import numpy as np

rng = np.random.default_rng(20260925)


def sign_matrix(n, key):
    corners = np.array([list(c) for c in itertools.product((1, -1), repeat=n)], dtype=float)
    key = np.array(key, dtype=float)
    return corners, key


def identity_check(n, T, S, key):
    corners, k = sign_matrix(n, key)
    S = list(S)
    alpha = corners @ k / n
    w = np.exp(alpha / T)
    w = w / w.sum()
    chiS_j = np.array([np.prod([c[l] for l in S]) for c in corners])
    chiS_i = np.prod([k[l] for l in S])
    lhs = w @ chiS_j
    theta = 1.0 / (n * T)
    rhs = np.tanh(theta) ** len(S) * chiS_i
    return lhs, rhs


def atoms_check():
    a, t = 1.0, 0.4
    for a in (1.0, -1.0):
        for t in (0.3, -1.7, 3.1):
            b = np.array([1.0, -1.0])
            even = np.exp(t * a * b).sum()
            odd = (np.exp(t * a * b) * b).sum()
            assert np.isclose(even, 2 * np.cosh(t)), (a, t, even)
            assert np.isclose(odd, 2 * a * np.sinh(t)), (a, t, odd)
    return True


def main():
    assert atoms_check()
    worst = 0.0
    for n in (1, 2, 3, 4, 5, 9):
        for _ in range(8):
            T = 10 ** rng.uniform(-1, 1)
            key = rng.choice((1, -1), size=n)
            nS = int(rng.integers(0, n + 1))
            S = set(rng.choice(n, size=nS, replace=False))
            lhs, rhs = identity_check(n, T, S, key)
            err = abs(lhs - rhs)
            worst = max(worst, err)
            assert err < 1e-9, (n, T, S, key, lhs, rhs)
    print(f"FOUIER-WALSH GENERAL-n OK  worst|LHS-RHS| = {worst:.2e}")


if __name__ == "__main__":
    main()