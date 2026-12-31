"""The seam between Proposición 11(ii)'s WASM chain and the native spectral step (2026-11-26).

coq/theories/Proposicion11SigmaBound.v bounds ‖Σ‖₂ through `HKlow`, the hypothesis
σ²‖y‖² ≤ ‖(I−D)y‖². coq/theories_native/NormalSigmaMinSpectral.v proves exactly that, with
σ = 1−ρ(D), for a real normal D, by unitary diagonalization. The native build cannot import the
WASM tree, so it restates the vectors under an `nsm_` prefix. The composition holds only if those
are the same terms and the native conclusion is `HKlow`'s statement. This guard reads both files
and checks both things, as tests/test_susceptibility_bracket_seam.py does for Observación 25.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WASM_VEC = ROOT / "coq" / "theories" / "BendixsonGeneralDim.v"
P11 = ROOT / "coq" / "theories" / "Proposicion11SigmaBound.v"
NATIVE = ROOT / "coq" / "theories_native" / "NormalSigmaMinSpectral.v"


def _norm(s: str) -> str:
    s = re.sub(r"Rmult \(([^()]*)\) \(([^()]*)\)", r"\1 * \2", s)
    s = re.sub(r"Rminus \(([^()]*)\) \(([^()]*)\)", r"\1 - \2", s)
    s = re.sub(r"\bnsm_(\w+) k\b", r"\1", s)
    s = re.sub(r"\bp11s_(\w+) d\b", r"\1", s)
    s = re.sub(r"\b(dotp|nsq|mv) [nkd]\b", r"\1", s)
    s = re.sub(r"\b[nkd]\)\.?$", "DIM)", s)
    s = re.sub(
        r"\bmv ([MD])\b", "mv MAT", s
    )  # the matrix binder is named M in one file, D in the other
    return " ".join(s.split())


def _body(text: str, name: str) -> str:
    m = re.search(rf"Definition {name}\b(.*?):\s*R\s*:=\s*(.*?)\.\n", text, re.S)
    assert m, name
    return m.group(2)


def test_native_vectors_are_the_wasm_vectors():
    wasm = WASM_VEC.read_text(encoding="utf-8")
    native = NATIVE.read_text(encoding="utf-8")
    p11 = P11.read_text(encoding="utf-8")
    assert _norm(_body(native, "nsm_dotp")).replace(" k", "") == _norm(_body(wasm, "dotp")).replace(
        " n", ""
    )
    assert _norm(_body(native, "nsm_nsq")) == _norm(_body(wasm, "nsq"))
    assert _norm(_body(native, "nsm_mv")).replace(" k", "") == _norm(_body(wasm, "mv")).replace(
        " n", ""
    )
    # (I - D) y: Rminus (y i) (mv ...) is y i - mv ...
    assert _norm(_body(native, "nsm_imv")) == _norm(_body(p11, "p11s_imv"))


def test_the_seam_guard_is_not_vacuous():
    native = NATIVE.read_text(encoding="utf-8").replace(
        "Rminus (y i) (nsm_mv k M y i)", "Rplus (y i) (nsm_mv k M y i)"
    )
    p11 = P11.read_text(encoding="utf-8")
    assert _norm(_body(native, "nsm_imv")) != _norm(_body(p11, "p11s_imv"))


def test_native_conclusion_is_hklow():
    p11 = P11.read_text(encoding="utf-8")
    native = NATIVE.read_text(encoding="utf-8")
    assert "Hypothesis HKlow : forall y, sg * sg * nsq d y <= nsq d (p11s_imv d Dx y)." in p11
    assert (
        "Rle (Rmult (Rmult (Rminus 1 r) (Rminus 1 r)) (nsm_nsq k y)) (nsm_nsq k (nsm_imv k Df y))"
        in " ".join(native.split())
    )
