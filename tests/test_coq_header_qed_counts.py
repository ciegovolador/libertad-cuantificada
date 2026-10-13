"""A Coq header that declares "(* N Qed, 0 Admitted ..." must have exactly N Qed.

Found 2026-10-11: five headers had drifted (one said 13 and had 16; the count had been copied
into the paper's ledger, TEST_SUMMARY and TODOS). The count is the cheapest claim a file makes
about itself, and nothing checked it: lemmas get added, the header doesn't move.  Only the
canonical declaration line counts; a header that cites ANOTHER file's count ("K1.v, 18 Qed")
is not a declaration.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DIRS = (ROOT / "coq" / "theories", ROOT / "coq" / "theories_native")
DECL = re.compile(r"^\(\*\s*(\d+)\s+`?Qed`?\s*,\s*0\s+`?Admitted", re.MULTILINE)


def declared_and_actual(text: str):
    head = text[: text.find("Require")] if "Require" in text else text
    m = DECL.findall(head)
    if not m:
        return None
    return int(m[-1]), len(re.findall(r"\bQed\.", text))


def test_header_qed_counts_match_the_file():
    bad, seen = [], 0
    for d in DIRS:
        for f in sorted(d.glob("*.v")):
            r = declared_and_actual(f.read_text(encoding="utf-8"))
            if r is None:
                continue
            seen += 1
            if r[0] != r[1]:
                bad.append(f"{f.relative_to(ROOT)}: header {r[0]}, file {r[1]}")
    assert seen >= 15, seen  # the guard must be looking at something
    assert not bad, "\n".join(bad)


def test_the_guard_is_not_vacuous():
    good = "(* 2 Qed, 0 Admitted *)\nRequire Import Reals.\nLemma a : True. Proof. trivial. Qed.\nLemma b : True. Proof. trivial. Qed.\n"
    assert declared_and_actual(good) == (2, 2)
    assert declared_and_actual(good.replace("(* 2 Qed", "(* 3 Qed")) == (3, 2)
    assert declared_and_actual("(* k=1 (K1.v, 18 Qed) *)\nRequire Import Reals.\n") is None
