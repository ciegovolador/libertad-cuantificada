"""A theorem whose proof only restates a Section hypothesis certifies nothing.

2026-10-30, a referee read of «La libertad se mide» (now volume 1) found that `principio_b_axis_reconstruction`
(PerturbationMeasurementAxisProbe.v) is proved by `apply Hpartial`: it repeats its own
hypothesis. The paper had cited it as backing «reconstruir Γ completo exige n sondeos», a
necessity no file proves. Such a theorem is legitimate as a named handle, but it must never be
read as evidence. This guard lists every theorem of `coq/theories/` whose whole proof is
`apply H.` or `exact H.` with H a Section hypothesis of the same file, and requires each one to
be acknowledged here with what it is, so a new one arrives as a decision.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

KNOWN = {
    (
        "Bisimulation.v",
        "lema1_no_escape",
    ): "corollary of finiteness; Lema 1 is lema1_eventually_periodic",
    (
        "CliffordActionGeneralM.v",
        "Clscal_add_opp_cancel",
    ): "restates an algebra axiom of the structure",
    ("Observacion11GeometricConvergence.v", "o11_Hps"): "internal handle for a later rewrite",
    ("ConstantStepTrackingSharp.v", "kss_d0_nonneg"): (
        "internal handle: the fast-error norm's nonnegativity at d0, fed to fast_residual_tracking"
    ),
    ("PerturbationMeasurementAxisProbe.v", "principio_b_axis_reconstruction"): (
        "definitional: Γ's entries are the axis derivatives by hypothesis; backs no necessity claim"
    ),
}

_DECL = re.compile(r"(?s)(?:Theorem|Lemma|Corollary)\s+(\w+)(.*?)Proof\.(.*?)(?:Qed|Defined)\.")
_ONLY = re.compile(r"(?:intros?[^.]*\.\s*)?(?:apply|exact)\s+\(?(\w+)\)?(?:\s+[\w ]*)?\.")


def restated(source: str) -> list[str]:
    s = re.sub(r"(?s)\(\*.*?\*\)", "", source)
    hyps = set(re.findall(r"(?m)^\s*Hypothesis\s+(\w+)", s))
    for group in re.findall(r"(?m)^\s*Hypotheses\s+([\w\s]+?)\s*:", s):
        hyps.update(group.split())
    out = []
    for m in _DECL.finditer(s):
        body = " ".join(m.group(3).split())
        mm = _ONLY.fullmatch(body)
        if mm and mm.group(1) in hyps:
            out.append(m.group(1))
    return out


def test_every_restated_hypothesis_is_acknowledged():
    found = {
        (p.name, name)
        for p in sorted((ROOT / "coq" / "theories").glob("*.v"))
        for name in restated(p.read_text(encoding="utf-8"))
    }
    new = sorted(found - set(KNOWN))
    stale = sorted(set(KNOWN) - found)
    assert not new, f"theorems that only restate a hypothesis, unacknowledged: {new}"
    assert not stale, f"acknowledged entries that no longer exist: {stale}"


def test_restated_hypothesis_detector_is_not_vacuous():
    src = "Section S.\nHypothesis Hx : True.\nTheorem t : True.\nProof. apply Hx. Qed.\nEnd S."
    assert restated(src) == ["t"]
    real = "Section S.\nHypothesis Hx : True.\nTheorem t : True /\\ True.\nProof. split; apply Hx. Qed.\nEnd S."
    assert restated(real) == []
