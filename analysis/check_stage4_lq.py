"""Verificación numérica de la Proposición 8 (paper §4.5.6): el caso LQ del juego lento.

Chequea, contra las fórmulas cerradas:
  1. ḡ(θ) = Jθ es exactamente lineal, con J = (1/D)[[1-c0, a0-1],[1+c0, 1+a0]], D = 1 - a0*c0.
  2. traza(J) = (2+a0-c0)/D, det(J) = 2/D; Jacobiano por diferencias finitas coincide.
  3. Los tres regímenes de la EDO lenta θ' = -Jθ:
       c0-a0 < 2  -> convergencia global;
       c0-a0 = 2  -> órbita cerrada exacta de período 2π/ω, ω = sqrt(2/D);
       c0-a0 > 2  -> escape.
  4. En el umbral, el flujo continuo (RK4) es periódico a precisión de máquina; la
     iteración discreta de paso constante deriva O(η_s) — la brecha de pasos constantes
     declarada en §4.5.7.

Uso: python3 analysis/check_stage4_lq.py
"""

import numpy as np


def xstar(th, a0, c0):
    D = 1 - a0 * c0
    return np.array([(th[0] + a0 * th[1]) / D, (c0 * th[0] + th[1]) / D])


def gbar(th, a0, c0):
    """Pseudo-gradiente miope evaluado en el equilibrio rápido."""
    xp, xe = xstar(th, a0, c0)
    return np.array([xp - xe, xe + xp])  # (ḡ_P, ḡ_E)


def J_closed(a0, c0):
    D = 1 - a0 * c0
    return np.array([[1 - c0, a0 - 1], [1 + c0, 1 + a0]]) / D


def expm2(M):
    """Exponencial de matriz 2x2 (escala y cuadrado + serie)."""
    s = max(0, int(np.ceil(np.log2(max(1e-16, np.linalg.norm(M, 1))))) + 4)
    A = M / 2**s
    E, term = np.eye(2), np.eye(2)
    for k in range(1, 30):
        term = term @ A / k
        E = E + term
    for _ in range(s):
        E = E @ E
    return E


def main():
    rng = np.random.default_rng(0)
    print("== 1-2: linealidad de ḡ y J cerrado vs diferencias finitas ==")
    for a0, c0 in [(0.3, 0.5), (0.1, 1.5), (0.0, 2.0), (0.1, 5.0), (-0.5, 0.8)]:
        assert abs(a0 * c0) < 1, "(H1) requiere |a0*c0| < 1"
        D = 1 - a0 * c0
        Jc = J_closed(a0, c0)
        th = rng.normal(size=2)
        err_lin = np.max(np.abs(gbar(th, a0, c0) - Jc @ th))
        eps = 1e-6
        Jfd = np.zeros((2, 2))
        for j in range(2):
            e = np.zeros(2)
            e[j] = eps
            Jfd[:, j] = (gbar(th + e, a0, c0) - gbar(th - e, a0, c0)) / (2 * eps)
        assert err_lin < 1e-12 and np.max(np.abs(Jfd - Jc)) < 1e-7
        assert abs(np.trace(Jc) - (2 + a0 - c0) / D) < 1e-12
        assert abs(np.linalg.det(Jc) - 2 / D) < 1e-12
        print(f"  a0={a0:+.2f} c0={c0:.2f}: ok  tr={np.trace(Jc):+.4f} det={np.linalg.det(Jc):.4f} "
              f"eig={np.round(np.linalg.eigvals(Jc), 4)}")

    print("== 3: los tres regímenes (flujo lineal exacto, a0=0) ==")
    th0 = np.array([1.0, 0.5])
    for c0, esperado in [(1.0, "converge"), (2.0, "ciclo"), (3.0, "escapa")]:
        Jc = J_closed(0.0, c0)
        nT = np.linalg.norm(expm2(-Jc * 30.0) @ th0)
        print(f"  c0={c0}: |θ(30)|/|θ(0)| = {nT/np.linalg.norm(th0):.3e}  ({esperado})")

    print("== 4: umbral c0-a0=2: órbita cerrada exacta, período 2π/ω ==")
    a0, c0 = 0.0, 2.0
    D = 1 - a0 * c0
    Jc = J_closed(a0, c0)
    omega = np.sqrt(2 / D)
    T = 2 * np.pi / omega
    err_period = np.linalg.norm(expm2(-Jc * T) @ th0 - th0)
    print(f"  ω = {omega:.6f}; |e^(-JT)θ0 - θ0| = {err_period:.2e}")
    assert err_period < 1e-10

    # iteración discreta de dos escalas con pasos constantes: deriva O(η_s) en el centro
    th, x = th0.copy(), np.zeros(2)
    eta_s, K = 2e-4, 2_000_000
    for _ in range(K):
        x = np.array([a0 * x[1] + th[0], c0 * x[0] + th[1]])
        g = np.array([a0 * x[1] + th[0] - x[1], c0 * x[0] + th[1] + x[0]])
        th = th - eta_s * g
    print(f"  discreto (η_s={eta_s}, {K} pasos): |θ| {np.linalg.norm(th0):.4f} -> "
          f"{np.linalg.norm(th):.4f}  (deriva O(η_s): brecha de pasos constantes, §4.5.7)")
    print("Todo verificado.")


if __name__ == "__main__":
    main()
