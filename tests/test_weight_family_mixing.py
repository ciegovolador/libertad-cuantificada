"""Guard: no Coq *statement* may mix two different families of "weights".

This project carries several coefficient families that play the same narrative
role ("the weights", "the cross terms") but are formally different objects.
Composing results across families is invalid, and during the 2026-09-04 session
that slip was made three times **in prose** — never in a theorem, because Coq's
typing kept the families apart. This test makes that accidental protection
explicit and permanent.

Families (see sources/inventario-de-pesos-2026-09-04.md):

  attention  w_i, from the softmax: NORMALISED, sum_i w_i = 1. That
             normalisation is exactly what powers the zero-sum arguments.
  transport  m_i/s, a row of the transport matrix M: NOT normalised.
  region     bunif / Rreg: the R uniform regions of the environment, i.e. the
             attention family at w_i = 1/R (same family, special case).

A theorem statement mentioning markers of BOTH `attention/region` and
`transport` is almost certainly composing things that do not compose. If such a
statement is genuinely intended, add its name to ALLOWED below with a comment
saying why the composition is legitimate.
"""

import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
THEORIES = sorted((ROOT / "coq" / "theories").glob("*.v"))

ATTENTION_REGION = (
    r"\bbunif\b",
    r"\bRreg\b",
    r"\bbw\b",
    r"\bcoh_gain\b",
    r"\bloc_gain\b",
)
TRANSPORT = (r"\bbsep\b", r"\bb_gen\b", r"\browgain\b")

# name -> reason it is allowed to mention both
ALLOWED: dict[str, str] = {}

STATEMENT = re.compile(
    r"^(?:Theorem|Lemma|Corollary)\s+(\w+)(.*?)(?=^\s*Proof\.)",
    re.DOTALL | re.MULTILINE,
)


def _families(text: str) -> set[str]:
    fams = set()
    if any(re.search(p, text) for p in ATTENTION_REGION):
        fams.add("attention/region")
    if any(re.search(p, text) for p in TRANSPORT):
        fams.add("transport")
    return fams


def test_detector_fires_on_a_synthetic_mix():
    """The guard is only worth having if it actually detects a mix."""
    assert _families("bunif Wv n e = bsep b1 b2 s p e") == {
        "attention/region",
        "transport",
    }


@pytest.mark.parametrize("theory_file", THEORIES, ids=lambda p: p.name)
def test_no_statement_mixes_weight_families(theory_file):
    text = theory_file.read_text(encoding="utf-8", errors="replace")
    offenders = []
    for name, statement in STATEMENT.findall(text):
        if name in ALLOWED:
            continue
        if len(_families(statement)) > 1:
            offenders.append(name)
    assert not offenders, (
        f"{theory_file.name}: statement(s) mix weight families "
        f"(attention/region vs transport): {', '.join(offenders)}.\n"
        "These are formally different objects — see "
        "sources/inventario-de-pesos-2026-09-04.md. If the composition is "
        "genuinely intended, add the name to ALLOWED with a justification."
    )
