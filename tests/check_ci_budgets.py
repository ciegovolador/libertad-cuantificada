#!/usr/bin/env python3
"""Fail when pre-existing debt GROWS, without demanding it be paid off today.

CI first went green on 2026-09-06 partly by converting failures into skips and
by neutering the lint/type gates with `|| true`. Both were defensible per case --
a test whose input is absent should skip; nobody should mass-rewrite someone
else's research scripts as a side effect of a CI repair -- but the aggregate is
a green tick that checks less than the red one appeared to, and `|| true` makes
NEW findings pass too.

So the debt gets a ceiling instead of a blindfold: exceed the number recorded
when it was accepted and CI fails. Same shape as the Coq collision registries --
the hazard stays visible and any increase is a deliberate, reviewable act.

Usage:  check_ci_budgets.py --junit report.xml [--ruff N] [--mypy N]
"""

import argparse
import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUDGETS = ROOT / "ci-budgets.json"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--junit")
    ap.add_argument("--ruff", type=int)
    ap.add_argument("--mypy", type=int)
    args = ap.parse_args()

    budgets = json.loads(BUDGETS.read_text(encoding="utf-8"))
    problems: list[str] = []

    if args.junit:
        root = ET.parse(args.junit).getroot()
        suite = root if root.tag == "testsuite" else root.find("testsuite")
        skipped = int(suite.get("skipped", 0))
        total = int(suite.get("tests", 0))
        cap = budgets["max_skipped_tests"]
        floor = budgets["min_collected_tests"]
        print(f"tests: {total} collected (floor {floor}), {skipped} skipped (budget {cap})")
        if skipped > cap:
            problems.append(
                f"skipped tests {skipped} > budget {cap}. Something that used to run "
                f"now silently does not. Fix it, or raise the budget on purpose."
            )
        # The skip ceiling above catches "it ran and opted out". It cannot catch
        # "it was never collected": drop the suite to 3 tests and the skip count
        # drops with it, so the ceiling passes on a run that verified nothing.
        # Demonstrated live, not hypothetically -- `pytest --timeout=3000` with no
        # such plugin prints a usage error and EXITS 0.
        if total < floor:
            problems.append(
                f"only {total} tests collected, floor is {floor}. A suite that did not "
                f"run cannot pass: check for a collection error, a bad flag, or a -k "
                f"expression that matched almost nothing."
            )

    for name, got, key in (
        ("ruff", args.ruff, "max_ruff_findings"),
        ("mypy", args.mypy, "max_mypy_errors"),
    ):
        if got is None:
            continue
        cap = budgets[key]
        print(f"{name}: {got} findings (budget {cap})")
        if got > cap:
            problems.append(
                f"{name} findings {got} > budget {cap}: NEW debt was added. The budget "
                f"exists to accept the old, not to absorb more."
            )

    if problems:
        print("\nCI BUDGET EXCEEDED:", file=sys.stderr)
        for p in problems:
            print(f"  - {p}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
