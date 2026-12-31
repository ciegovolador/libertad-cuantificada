"""The seam between the WASM bracket and the native slow mode.

coq/theories/SusceptibilityRotationBracket.v proves the susceptibility bracket for a
symmetric S with a monotonicity margin mu and a slow mode v (S v = mu v), on the vectors
of coq/theories/BendixsonGeneralDim.v.  coq/theories_native/SymmetricSlowModeExists.v
proves, with mathcomp, that the least eigenvalue of a real symmetric S is such a margin
and has such a mode.  The native build cannot import the WASM tree, so the native file
restates the four vector definitions under an `sme_` prefix.  The composition is sound
only if those restatements are the same terms.  This guard reads both files and checks
it, and checks that the native conclusion is the bracket's hypotheses.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WASM_VEC = ROOT / "coq" / "theories" / "BendixsonGeneralDim.v"
BRACKET = ROOT / "coq" / "theories" / "SusceptibilityRotationBracket.v"
NATIVE = ROOT / "coq" / "theories_native" / "SymmetricSlowModeExists.v"

NAMES = ("dotp", "nsq", "mv", "qform")


def _definitions(text: str, prefix: str, dim: str) -> dict[str, str]:
    out = {}
    for name in NAMES:
        m = re.search(
            rf"Definition {prefix}{name}\s*(?:\({dim} : nat\)\s*)?(.*?):\s*R\s*:=\s*(.*?)\.\n",
            text,
            re.S,
        )
        assert m, f"{prefix}{name} not found"
        out[name] = _normalize(m.group(1) + " := " + m.group(2), prefix, dim)
    return out


def _normalize(body: str, prefix: str, dim: str) -> str:
    body = re.sub(r"Rmult \(([^()]*)\) \(([^()]*)\)", r"\1 * \2", body)
    body = re.sub(rf"\b{prefix}(\w+) {dim}\b", r"\1", body)  # sme_dotp k -> dotp
    body = re.sub(rf"\b{dim}\b", "DIM", body)
    return " ".join(body.split())


def test_native_restatements_are_the_wasm_definitions():
    wasm = _definitions(WASM_VEC.read_text(encoding="utf-8"), "", "n")
    native = _definitions(NATIVE.read_text(encoding="utf-8"), "sme_", "k")
    assert wasm == native


def test_the_seam_guard_is_not_vacuous():
    text = NATIVE.read_text(encoding="utf-8").replace(
        "Rmult (x i) (y i)) k.", "Rmult (x i) (x i)) k."
    )
    wasm = _definitions(WASM_VEC.read_text(encoding="utf-8"), "", "n")
    assert _definitions(text, "sme_", "k") != wasm


def test_native_conclusion_is_the_bracket_hypotheses():
    bracket = BRACKET.read_text(encoding="utf-8")
    native = NATIVE.read_text(encoding="utf-8")
    # the margin hypothesis of the bracket and the margin the native file proves
    assert "Hypothesis Hmono : forall x, mu * nsq n x <= qform n S x." in bracket
    assert "(forall x, Rle (Rmult d (sme_nsq k x)) (sme_qform k Sf x))" in native
    # the slow-mode premise of the bracket and the mode the native file proves
    assert "(forall i, (i <= n)%nat -> mv n S v i = mu * v i) ->" in bracket
    assert "(forall i, (i <= k)%nat -> sme_mv k Sf v i = Rmult d (v i))" in native
    # both take a symmetric matrix
    assert "Hypothesis HS_sym : forall i j, S i j = S j i." in bracket
    assert "Hypothesis Sf_sym : forall i j, Sf i j = Sf j i." in native
