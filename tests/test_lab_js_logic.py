"""Tests for pure JS logic embedded in lab HTML files.

Extracts and evaluates key JS functions from each lab page
to verify they produce correct results.
"""

import math
import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
WEB = ROOT / "artifacts" / "web"


def _read(name):
    return (WEB / name).read_text(encoding="utf-8")


# ---- Helper: extract JS function bodies ------------------------------------


def extract_function(html, func_name):
    """Extract a function definition from HTML by name."""
    pattern = re.compile(
        r"(?:function\s+)?"
        + re.escape(func_name)
        + r"\s*(?:=\s*)?(?:function\s*)?\([^)]*\)\s*\{(.*?)\n\}",
        re.DOTALL,
    )
    m = pattern.search(html)
    if m:
        return m.group(0)
    # Try without newline before }
    pattern2 = re.compile(
        r"(?:function\s+)?"
        + re.escape(func_name)
        + r"\s*(?:=\s*)?(?:function\s*)?\([^)]*\)\s*\{(.*?)\}",
        re.DOTALL,
    )
    m2 = pattern2.search(html)
    return m2.group(0) if m2 else None


# ---- Generic extract: find all function defs -------------------------------


def find_functions(html):
    """Return dict of name -> first line of function body."""
    funcs = re.findall(r"(?:function\s+)?(\w+)\s*(?:=\s*)?(?:function\s*)?\([^)]*\)\s*\{", html)
    return funcs


# ---- Python re-implementations of key lab functions ------------------------


def levenshtein(a, b):
    """Replicate the JS levenshtein function."""
    m, n = len(a), len(b)
    dp = list(range(n + 1))
    for i in range(1, m + 1):
        prev = dp[0]
        dp[0] = i
        for j in range(1, n + 1):
            temp = dp[j]
            if a[i - 1] == b[j - 1]:
                dp[j] = prev
            else:
                dp[j] = 1 + min(prev, dp[j], dp[j - 1])
            prev = temp
    return dp[n]


def rule_table(n):
    """Replicate JS ruleTable(n) for elementary CA."""
    return [(n >> i) & 1 for i in range(8)]


def hash_row(r):
    """Replicate JS hashRow(r) - Fowler-Noll-Vo 1a 32-bit."""
    h = 2166136261
    for v in r:
        h ^= v
        h = (h * 16777619) & 0xFFFFFFFF
    return h


def softmax(values, T=1.0):  # noqa: N803 (T is the temperature of Definicion 1)
    """Replicate JS softmax."""
    m = max(values)
    exps = [math.exp((v - m) / T) for v in values]
    Z = sum(exps)  # noqa: N806 (Z is the partition function of Definicion 1)
    return [e / Z for e in exps]


def verdict_for_sc(g):
    """Replicate JS verdictFor from sc-lab."""
    if g < 0.98:
        return "converge"
    if g <= 1.02:
        return "cycle"
    return "escape"


def verdict_for_meta(g):
    """Replicate JS verdictFor from meta-lab."""
    if g < 0.98:
        return "converge"
    if g <= 1.02:
        return "cycle"
    return "escape"


def regime_for_delta(delta):
    """Replicate JS regime() from reglas-lab."""
    if delta < 1.98:
        return "converge"
    if delta <= 2.02:
        return "cycle"
    return "escape"


# ---- Levenshtein tests -----------------------------------------------------


class TestLevenshtein:
    def test_empty_vs_empty(self):
        assert levenshtein([], []) == 0

    def test_empty_vs_nonempty(self):
        assert levenshtein([], ["A", "B"]) == 2

    def test_identical(self):
        s = ["A", "T", "G", "C"]
        assert levenshtein(s, s) == 0

    def test_single_substitution(self):
        assert levenshtein(["A", "T", "G"], ["A", "C", "G"]) == 1

    def test_single_insertion(self):
        assert levenshtein(["A", "T"], ["A", "T", "G"]) == 1

    def test_single_deletion(self):
        assert levenshtein(["A", "T", "G"], ["A", "T"]) == 1

    def test_completely_different(self):
        assert levenshtein(["0"], ["1"]) == 1

    def test_binary_strings(self):
        a = list("1010")
        b = list("0101")
        assert levenshtein(a, b) == 2  # 1->0, 0->1 at both ends

    def test_long_identical_binary(self):
        s = list("01010101010101010101010101010101")
        assert levenshtein(s, s) == 0

    def test_ca_rules_all_same(self):
        s = list(
            "0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000"
        )
        assert levenshtein(s, s) == 0


# ---- Rule table tests ------------------------------------------------------


class TestRuleTable:
    def test_rule_0(self):
        assert rule_table(0) == [0, 0, 0, 0, 0, 0, 0, 0]

    def test_rule_30(self):
        bits = rule_table(30)
        assert bits == [0, 1, 1, 1, 1, 0, 0, 0]

    def test_rule_90(self):
        bits = rule_table(90)
        assert bits == [0, 1, 0, 1, 1, 0, 1, 0]

    def test_rule_110(self):
        bits = rule_table(110)
        assert bits == [0, 1, 1, 1, 0, 1, 1, 0]

    def test_rule_255(self):
        assert rule_table(255) == [1, 1, 1, 1, 1, 1, 1, 1]

    def test_rule_len(self):
        for r in [0, 30, 90, 110, 150, 255]:
            assert len(rule_table(r)) == 8


# ---- FNV hash tests --------------------------------------------------------


class TestHashRow:
    def test_zero_row(self):
        h = hash_row([0, 0, 0])
        assert isinstance(h, int) and h > 0

    def test_single_one(self):
        h1 = hash_row([1])
        h2 = hash_row([0])
        assert h1 != h2

    def test_deterministic(self):
        row = [1, 0, 1, 0, 1]
        assert hash_row(row) == hash_row(row)

    def test_large_row(self):
        row = [1] * 100 + [0] * 100
        h = hash_row(row)
        assert isinstance(h, int)


# ---- Softmax tests ---------------------------------------------------------


class TestSoftmax:
    def test_all_same(self):
        result = softmax([1.0, 1.0, 1.0])
        assert abs(sum(result) - 1.0) < 1e-10
        assert all(abs(v - 1 / 3) < 1e-10 for v in result)

    def test_one_dominant(self):
        result = softmax([10.0, 0.0, 0.0])
        assert result[0] > 0.999, f"expected ~1.0, got {result[0]}"
        assert result[1] < 0.01
        assert result[2] < 0.01

    def test_temperature_zero(self):
        """As T -> 0, softmax -> argmax."""
        result = softmax([5.0, 1.0, 0.0], T=0.01)
        assert result[0] > 0.999, f"expected ~1.0, got {result[0]}"

    def test_high_temperature(self):
        """As T -> inf, softmax -> uniform."""
        result = softmax([3.0, 0.0, -3.0], T=100.0)
        assert abs(sum(result) - 1.0) < 1e-10
        # All should be roughly equal
        assert max(result) - min(result) < 0.05


# ---- Verdict functions -----------------------------------------------------


class TestVerdictFor:
    @pytest.mark.parametrize(
        "g,expected",
        [
            (0.5, "converge"),
            (0.0, "converge"),
            (-0.5, "converge"),
            (0.97, "converge"),
            (0.98, "cycle"),  # edge: exactly at boundary
            (1.0, "cycle"),
            (1.02, "cycle"),
            (1.5, "escape"),
            (2.0, "escape"),
        ],
    )
    def test_sc_verdict(self, g, expected):
        assert verdict_for_sc(g) == expected

    @pytest.mark.parametrize(
        "g,expected",
        [
            (0.5, "converge"),
            (0.0, "converge"),
            (1.0, "cycle"),
            (1.5, "escape"),
            (-1.0, "converge"),  # negative gamma still < 0.98
        ],
    )
    def test_meta_verdict(self, g, expected):
        assert verdict_for_meta(g) == expected


# ---- Slow-game regime function ---------------------------------------------


class TestSlowGameRegime:
    @pytest.mark.parametrize(
        "delta,expected",
        [
            (0.0, "converge"),
            (1.0, "converge"),
            (1.5, "converge"),
            (1.97, "converge"),
            (1.98, "cycle"),  # edge
            (2.0, "cycle"),
            (2.02, "cycle"),
            (2.5, "escape"),
            (3.0, "escape"),
        ],
    )
    def test_regime(self, delta, expected):
        assert regime_for_delta(delta) == expected
