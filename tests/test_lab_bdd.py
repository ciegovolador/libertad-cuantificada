"""BDD-style behavior tests for paper-verified lab scenarios.

Each test follows Given/When/Then structure:
  Given — the lab is loaded in a browser
  When  — I interact with controls (set sliders, click buttons)
  Then  — the DOM/JS reflects the expected paper result

Labs tested: sc-lab, reglas-lab, meta-lab, continuacion-lab, ac-blando-lab
"""

import subprocess
import sys
import time
from pathlib import Path

import pytest

# Unguarded, this import aborts pytest COLLECTION wherever playwright is
# absent (all of CI), taking the entire suite down with it -- the exact
# failure test_guards_are_healthy.py exists to catch. Guarded, the module
# simply skips.
pytest.importorskip("playwright")
from playwright.sync_api import Page

ROOT = Path(__file__).resolve().parent.parent
WEB = ROOT / "artifacts" / "web"


# ---- HTTP server fixture ------------------------------------------------


@pytest.fixture(scope="session")
def http_server():
    server_proc = subprocess.Popen(
        [sys.executable, "-m", "http.server", "8765", "--directory", str(WEB)],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    time.sleep(0.5)
    yield "http://127.0.0.1:8765"
    server_proc.terminate()
    server_proc.wait()


# ---- Helpers ------------------------------------------------------------


def set_slider(p: Page, slider_id: str, value: float):
    p.evaluate(
        """([id, val]) => {
            const el = document.getElementById(id);
            if (!el) throw new Error(`Slider #${id} not found`);
            el.value = String(val);
            el.dispatchEvent(new Event('input', { bubbles: true }));
        }""",
        [slider_id, value],
    )


def get_verdict_class(p: Page, container_id: str) -> str:
    return p.evaluate(
        """(id) => {
        const c = document.getElementById(id);
        if (!c) return '';
        const v = c.classList.contains('verdict') ? c : c.querySelector('.verdict');
        if (!v) return '';
        for (const cls of ['converge', 'cycle', 'escape']) {
            if (v.classList.contains(cls)) return cls;
        }
        return v.className;
    }""",
        container_id,
    )


def get_verdict_text(p: Page, container_id: str) -> str:
    return p.evaluate(
        """(id) => {
        const c = document.getElementById(id);
        if (!c) return '';
        const v = c.querySelector('.verdict');
        return v ? v.textContent.trim() : c.textContent.trim();
    }""",
        container_id,
    )


def get_text(p: Page, el_id: str) -> str:
    return p.evaluate("(id) => (document.getElementById(id) || {}).textContent || ''", el_id)


# ---- Base class with shared fixture ------------------------------------


class BaseLabTest:
    BASE = ""

    @pytest.fixture
    def lab_page(self, page: Page, http_server: str):
        # These tests exercise the labs, not the first-visit lesson tour; a fresh browser
        # profile has never "seen" the tour, so TourEngine opens it and its tooltip can sit
        # over the control under test (2026-10-15: a title change moved the layout and the
        # continuation lab's tab became unclickable). Mark the page's tour as done before any
        # script runs, the same flag TourEngine sets when a visitor finishes or skips it.
        page.add_init_script(
            "try { var s = location.pathname.split('/').pop().replace('.html', '');"
            " localStorage.setItem('libertad-tour-lab-' + s + '-done', '1'); } catch (e) {}"
        )
        # The labs load a web-font stylesheet from fonts.googleapis.com, and `goto` waits for the
        # load event, so the tests depended on the internet: under load, three timed out at 30 s
        # in the 2026-11-26 authoritative run and passed alone. They test the page's own logic,
        # so every request that is not the local server is aborted (the fonts fall back).
        page.route(
            "**/*",
            lambda route: (
                route.continue_() if route.request.url.startswith(http_server) else route.abort()
            ),
        )
        page.goto(http_server + self.BASE)
        page.wait_for_load_state("networkidle")
        return page


# ═══════════════════════════════════════════════════════════════════════
# S/C lab — γ tricotomy (§3 / Proposition 8)
# ═══════════════════════════════════════════════════════════════════════


class TestScGammaTricotomy(BaseLabTest):
    """γ < 0.98 → converge (Zenón), γ ≈ 1 → cycle (Cinta), γ > 1.02 → escape (Reina Roja)."""

    BASE = "/sc-lab.html"

    def test_given_sc_lab_when_gamma_0_5_then_converge(self, lab_page: Page):
        set_slider(lab_page, "gamma-slider", 0.5)
        lab_page.wait_for_timeout(100)
        cls = get_verdict_class(lab_page, "gamma-verdict")
        text = get_verdict_text(lab_page, "gamma-verdict")
        assert cls == "converge", f"Expected converge, got {cls}: {text}"

    def test_given_sc_lab_when_gamma_1_then_cycle(self, lab_page: Page):
        set_slider(lab_page, "gamma-slider", 1.0)
        lab_page.wait_for_timeout(100)
        cls = get_verdict_class(lab_page, "gamma-verdict")
        text = get_verdict_text(lab_page, "gamma-verdict")
        assert cls == "cycle", f"Expected cycle, got {cls}: {text}"

    def test_given_sc_lab_when_gamma_1_5_then_escape(self, lab_page: Page):
        set_slider(lab_page, "gamma-slider", 1.5)
        lab_page.wait_for_timeout(100)
        cls = get_verdict_class(lab_page, "gamma-verdict")
        text = get_verdict_text(lab_page, "gamma-verdict")
        assert cls == "escape", f"Expected escape, got {cls}: {text}"


# ═══════════════════════════════════════════════════════════════════════
# Reglas lab — δ tricotomy (§4.5 / Proposition 8)
# ═══════════════════════════════════════════════════════════════════════


class TestReglasDeltaTricotomy(BaseLabTest):
    """δ = c₀ − a₀: δ < 2 → converge, δ ≈ 2 → cycle, δ > 2 → escape."""

    BASE = "/reglas-lab.html"

    def test_given_reglas_when_delta_under_2_then_converge(self, lab_page: Page):
        set_slider(lab_page, "a0-slider", 0.2)
        set_slider(lab_page, "c0-slider", 1.5)
        lab_page.wait_for_timeout(100)
        assert get_verdict_class(lab_page, "verdict") == "converge"

    def test_given_reglas_when_delta_eq_2_then_cycle(self, lab_page: Page):
        set_slider(lab_page, "a0-slider", 0)
        set_slider(lab_page, "c0-slider", 2.0)
        lab_page.wait_for_timeout(100)
        cls = get_verdict_class(lab_page, "verdict")
        omega = get_text(lab_page, "ro-omega")
        assert cls == "cycle", f"Expected cycle, got {cls}; ω={omega}"
        assert omega and omega != "—", f"Expected nonzero ω, got {omega}"

    def test_given_reglas_when_delta_over_2_then_escape(self, lab_page: Page):
        set_slider(lab_page, "a0-slider", 0)
        set_slider(lab_page, "c0-slider", 2.5)
        lab_page.wait_for_timeout(100)
        assert get_verdict_class(lab_page, "verdict") == "escape"


# ═══════════════════════════════════════════════════════════════════════
# Meta lab — pursuit γ tricotomy (§3 / Proposition 2)
# ═══════════════════════════════════════════════════════════════════════


class TestMetaGammaTricotomy(BaseLabTest):
    """γ < 0.98 → gap closes (ds/dt < 0), γ > 1.02 → gap grows (ds/dt > 0)."""

    BASE = "/meta-lab.html"

    @pytest.fixture
    def running_lab(self, lab_page: Page):
        lab_page.click("#run-btn")
        lab_page.wait_for_timeout(300)
        return lab_page

    def test_given_meta_when_gamma_under_1_then_dsdt_negative(self, running_lab: Page):
        set_slider(running_lab, "gamma-slider", 0.5)
        running_lab.wait_for_timeout(200)
        dsdt = float(get_text(running_lab, "ro-dsdt").strip())
        assert dsdt < 0, f"Expected ds/dt < 0 for γ=0.5, got {dsdt}"

    def test_given_meta_when_gamma_over_1_then_dsdt_positive(self, running_lab: Page):
        set_slider(running_lab, "gamma-slider", 1.5)
        running_lab.wait_for_timeout(200)
        dsdt = float(get_text(running_lab, "ro-dsdt").strip())
        assert dsdt > 0, f"Expected ds/dt > 0 for γ=1.5, got {dsdt}"


# ═══════════════════════════════════════════════════════════════════════
# Continuacion lab — bilateral γ axis (Corollary 1)
# ═══════════════════════════════════════════════════════════════════════


class TestContinuacionBilateral(BaseLabTest):
    """γ ∈ [0,1) → contrae, γ = 1 → filo, γ < -1 → escape oscilatorio."""

    BASE = "/continuacion-lab.html"

    @pytest.fixture
    def lab_bilateral(self, lab_page: Page):
        tab = lab_page.locator("button:has-text('Bilateral')")
        if tab.is_visible():
            tab.click()
            lab_page.wait_for_timeout(100)
        return lab_page

    def test_given_continuacion_when_gamma_under_1_then_contract(self, lab_bilateral: Page):
        set_slider(lab_bilateral, "bl-gamma", 0.5)
        lab_bilateral.wait_for_timeout(100)
        regime = get_text(lab_bilateral, "bl-regime")
        assert "contrae" in regime.lower(), f"Expected 'contrae', got '{regime}'"

    def test_given_continuacion_when_gamma_eq_1_then_edge(self, lab_bilateral: Page):
        set_slider(lab_bilateral, "bl-gamma", 1.0)
        lab_bilateral.wait_for_timeout(100)
        regime = get_text(lab_bilateral, "bl-regime")
        assert "filo" in regime.lower(), f"Expected 'filo', got '{regime}'"

    def test_given_continuacion_when_gamma_under_neg1_then_oscillatory_escape(
        self, lab_bilateral: Page
    ):
        set_slider(lab_bilateral, "bl-gamma", -1.5)
        lab_bilateral.wait_for_timeout(100)
        regime = get_text(lab_bilateral, "bl-regime")
        assert "escapa" in regime.lower() or "oscilación creciente" in regime.lower(), (
            f"Expected 'escape' or oscillation, got '{regime}'"
        )


# ═══════════════════════════════════════════════════════════════════════
# Soft CA — low T reproduces hard CA (Proposition 5/14)
# ═══════════════════════════════════════════════════════════════════════


class TestAcBlandoLowT(BaseLabTest):
    """At T≈0, soft CA output matches hard CA exactly. At high T, divergence > 0."""

    BASE = "/ac-blando-lab.html"

    def test_given_ac_blando_when_T_low_then_divergence_zero(self, lab_page: Page):  # noqa: N802 (BDD name; T is the paper's temperature)
        preset = lab_page.locator("[data-rule='90']")
        if preset.is_visible():
            preset.click()
        lab_page.wait_for_timeout(50)
        set_slider(lab_page, "t-slider", 0.01)
        lab_page.wait_for_timeout(50)
        lab_page.click("#run-btn")
        lab_page.wait_for_timeout(500)
        div = float(get_text(lab_page, "ro-div").strip())
        assert div < 0.01, f"Expected divergence ≈0 at T=0.01, got {div}"

    def test_given_ac_blando_when_T_high_then_divergence_positive(self, lab_page: Page):  # noqa: N802 (BDD name; T is the paper's temperature)
        preset = lab_page.locator("[data-rule='90']")
        if preset.is_visible():
            preset.click()
        lab_page.wait_for_timeout(50)
        set_slider(lab_page, "t-slider", 2.0)
        lab_page.wait_for_timeout(50)
        lab_page.click("#run-btn")
        lab_page.wait_for_timeout(500)
        div = float(get_text(lab_page, "ro-div").strip())
        assert div > 0.01, f"Expected divergence >0 at T=2.0, got {div}"


# ═══════════════════════════════════════════════════════════════════════
# Shannon — Blahut-Arimoto computes channel capacity (§2.1)
# ═══════════════════════════════════════════════════════════════════════


class TestShannonCapacity(BaseLabTest):
    """Blahut-Arimoto: capacity C > 0 for non-trivial channel, C ≤ log₂(4) = 2."""

    BASE = "/shannon-lab.html"

    def test_given_shannon_when_ba_run_then_capacity_positive_and_bounded(self, lab_page: Page):
        msgs = []
        lab_page.on("console", lambda msg: msgs.append(f"[{msg.type}] {msg.text}"))
        lab_page.wait_for_timeout(300)
        # Click directly via DOM (event listeners registered on DOMContentLoaded)
        lab_page.evaluate("document.getElementById('random-channel-btn').click()")
        lab_page.wait_for_timeout(200)
        lab_page.evaluate("document.getElementById('capacity-btn').click()")
        lab_page.wait_for_timeout(300)
        cap_text = get_text(lab_page, "capacity-value").strip()
        init_defined = lab_page.evaluate("typeof init")
        btn_count = lab_page.evaluate("document.querySelectorAll('#capacity-btn').length")
        assert cap_text != "—", (
            f"capacity-value still placeholder; "
            f"init={init_defined} cap-btns={btn_count} "
            f"logs:{[m for m in msgs if m.startswith('[error]')][:3]}"
        )
        cap = float(cap_text.replace(" bits", ""))
        assert 0 < cap <= 2.0, f"Expected 0 < C ≤ 2, got {cap}"
