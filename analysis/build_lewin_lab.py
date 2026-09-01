#!/usr/bin/env python3
"""Write artifacts/web/lewin-lab.html — Live Empirical Slow-Game (Lewin-former).

Interactive S-curve simulator of the identity-transmission slow game, the
empirical instance of §4.6 ("La instancia softmax, medida") and Appendix K.13:

    d(u)/dt = lambda' * u * (1 - u/cap) - mu' * u ,   cap = 1
    fixed point  u* = max(0, 1 - mu'/lambda')
    realized transmission gain  |lambda| = gamma_hat = lambda' - mu'

Regime trichotomy by |lambda| (Section 5 / K.10): |lambda| < 1 socialization,
= 1 equilibrium, > 1 leadership.  The evolution of u(t) is a bounded logistic
S-curve (leadership SATURATES at a finite carrying capacity; it is not an
explosion).  mu' actively dissolves the adopted identity (identity vs norm).

The JS reimplements this scalar ODE exactly; a real PyTorch reference sweep
(precomputed offline by run_sweep.py) is baked in for cross-checking.

Uses the DESIGN.md 3-accent regime language: socialization = ochre,
equilibrium = verdict green (stable), leadership = rust (identity transmits).
"""

from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "lewin-lab.html"

# Reference points extracted from the precomputed real-PyTorch sweep
# (artifacts/lewin_sweep_lambda_prime.json). Each entry is
# [lambda', mu', realized |lambda| = gamma_hat, phase].
REFERENCE = [
    [1.0, 0.5, 0.5, "socialization"],
    [1.2, 0.5, 0.7, "socialization"],
    [1.4, 0.5, 0.9, "socialization"],
    [1.5, 0.5, 1.0, "equilibrium"],
    [1.6, 0.5, 1.1, "leadership"],
    [1.8, 0.5, 1.3, "leadership"],
    [2.0, 0.5, 1.5, "leadership"],
]

LAB_CSS = r"""
  .wrap { max-width: 1100px; margin: 0 auto; }
  h1 { font-family: var(--font-display); font-size: 1.5rem; margin: 0 0 .2em; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 76ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 76ch; }
  .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem; }
  @media (max-width: 900px) { .grid { grid-template-columns: 1fr; } }
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; }
  .controls { display: flex; flex-wrap: wrap; gap: .7rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  .controls .sl { display: flex; flex-direction: column; gap: .15rem; flex: 1 1 220px; }
  .controls .sl b { font-size: .82rem; color: var(--ink); }
  input[type=range] { width: 100%; accent-color: var(--accent); }
  .val { font-family: var(--font-display); font-size: 1.05rem; color: var(--ink); }
  .preset-row { display: flex; flex-wrap: wrap; gap: .5rem; margin: .6rem 0 1rem; }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg);
    color: var(--ink); cursor: pointer; font-size: .82rem; }
  .preset:hover { background: var(--accent-soft); }
  .preset.active { background: var(--accent); color: #fff; border-color: var(--accent); }
  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block; touch-action: none; }
  .legend { display: flex; flex-wrap: wrap; gap: 1rem; font-size: .8rem; color: var(--muted); margin-top: .4rem; }
  .legend i { font-style: normal; }
  .legend .sw { display: inline-block; width: .7rem; height: .7rem; border-radius: 2px; margin-right: .3rem; vertical-align: -1px; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(9em,1fr)); gap: .6rem; margin-top: .8rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.05rem; }
  .verdict { font-weight: 700; padding: .5em .8em; border-radius: 6px; margin-top: .8rem; font-size: .92rem; }
  .verdict.converge { background: var(--verdict-converge-soft); color: var(--verdict-converge-text); }
  .verdict.cycle { background: var(--verdict-cycle-soft); color: var(--verdict-cycle); }
  .verdict.escape { background: var(--verdict-escape-soft); color: var(--verdict-escape-text); }
  .note { font-size: .82rem; color: var(--muted); margin-top: .8rem; }
  .warning-banner { background: var(--verdict-cycle-soft); border: 1px solid var(--verdict-cycle); border-radius: 6px; padding: .6rem 1rem;
    margin-bottom: 1rem; font-size: .85rem; color: var(--verdict-cycle); }
  a { color: var(--accent); }
"""

LAB_BODY = r"""
  <h1>Laboratorio del juego lento — la identidad que se transmite</h1>
  <p class="eli5">Cuando tu identidad empieza a cambiar el entorno y el entorno empieza a cambiarte a vos,
  ¿quién gana? Esta simulación muestra cómo una identidad se transmite a la cultura que la rodea y se satura
  en forma de S — nunca explota, se asienta.</p>
  <p class="sub">Basado en la <strong>instancia softmax, medida</strong> (§4.6) y el <strong>juego lento</strong>
  (Apéndice K.13): la identidad <var>λ′</var> del jugador se transmite al entorno <var>u′</var> con un techo de
  capacidad <var>cap</var>, mientras la norma del entorno <var>μ′</var> disuelve activamente esa identidad adoptada.
  El régimen se lee en la ganancia de transmisión realizada
  <var>|λ| = γ̂ = λ′ − μ′</var>: por debajo de la frontera <var>|λ| = 1</var> la identidad se socializa (se desvanece
  en el entorno); en la frontera hay equilibrio; por encima, liderazgo — la identidad se transmite y <em>se satura</em>
  en una curva-S acotada, con capacidad finita, no como una explosión.
  <div class="warning-banner">⚠ Resultado empírico, no teorema: esta es la primera instancia <em>softmax real</em>
  donde se leen los tres regímenes desde <var>|λ| = γ̂</var> en el estacionario de atención (§4.6). Estatus en §6.1.

  <div class="controls card">
    <div class="sl">
      <label for="lam-slider"><b>Identidad <var>λ′</var> — fuerza con que tu identidad se transmite al entorno</b></label>
      <input type="range" id="lam-slider" min="0.2" max="3.0" step="0.05" value="1.8" aria-label="Identidad λ′" aria-valuetext="1.8">
    </div>
    <div class="sl">
      <label for="mu-slider"><b>Norma <var>μ′</var> — con qué fuerza el entorno disuelve la identidad adoptada</b></label>
      <input type="range" id="mu-slider" min="0.0" max="2.0" step="0.05" value="0.5" aria-label="Norma μ′" aria-valuetext="0.5">
    </div>
    <div class="sl" style="flex:0 0 auto;">
      <b>&nbsp;</b>
      <span class="val" aria-live="polite">λ′ <span id="lam-val">1.80</span> · μ′ <span id="mu-val">0.50</span></span>
    </div>
  </div>

  <div class="preset-row">
    <button class="preset" data-lam="1.0" data-mu="0.5">Socialización (λ′−μ′ &lt; 1)</button>
    <button class="preset" data-lam="1.5" data-mu="0.5">Equilibrio (λ′−μ′ = 1)</button>
    <button class="preset" data-lam="2.0" data-mu="0.5">Liderazgo (λ′−μ′ &gt; 1)</button>
    <button class="preset" data-lam="2.0" data-mu="1.5">Norma fuerte (μ′ alta)</button>
  </div>

  <div class="grid">
    <div class="card">
      <h3 style="margin:0 0 .6rem; font-size:1rem;">Cultura adoptada <var>u(t)</var> — curva-S</h3>
      <canvas id="ts-canvas" width="900" height="360" role="img" aria-label="Curva-S de cultura adoptada u(t) en el tiempo, con techo de capacidad"></canvas>
      <div class="legend">
        <span><i class="sw" style="background:var(--accent);"></i>identidad transmitida <var>u(t)</var></span>
        <span><i class="sw" style="background:var(--muted);"></i>techo de capacidad <var>cap</var></span>
        <span><i class="sw" style="background:var(--ochre);"></i>frontera <var>|λ|=1</var></span>
      </div>
       <div class="readout" id="ts-readout" aria-live="polite">
        <div>u* (estacionario)<b id="ro-ustar">—</b></div>
        <div>γ̂ = λ′−μ′<b id="ro-gamma">—</b></div>
        <div>|λ|<b id="ro-lam">—</b></div>
        <div>régimen<b id="ro-phase">—</b></div>
      </div>
    </div>
    <div class="card">
      <h3 style="margin:0 0 .6rem; font-size:1rem;">Diagrama de fases — plano <var>λ′ × μ′</var></h3>
      <canvas id="phase-canvas" width="900" height="360" role="img" aria-label="Diagrama de fases plano λ′ por μ′ con frontera |λ|=1 y punto actual"></canvas>
      <div class="legend">
        <span><i class="sw" style="background:var(--accent);"></i>tu punto (λ′, μ′)</span>
        <span><i class="sw" style="background:var(--ochre);"></i>frontera <var>|λ| = 1</var></span>
        <span><i class="sw" style="background:var(--verdict-converge);"></i>referencia real (PyTorch)</span>
      </div>
      <div class="note">El área bajo la diagonal punteada recupera la lectura S/C: cuando la norma del entorno
      iguala a la identidad (<var>μ′=λ′</var>), <var>u* = 0</var> y no se establece cultura alguna.</div>
    </div>
  </div>

  <div class="card">
    <div id="verdict">Arrastrá los controles para ver el régimen.</div>
    <p class="note"><strong>Qué mide esto.</strong> El instrumento (el <em>Lewin-former</em>, §4.6) entrena un
    campo de atención <var>softmax</var> real y lee, en su punto fijo, la ganancia de transmisión
    <var>|λ| = γ̂ = λ′ − μ′</var>. El trazado punteado del diagrama de fases muestra siete puntos de ese barrido
    real (PyTorch, <var>run_sweep.py</var>): la identidad se establece si y sólo si <var>λ′ &gt; μ′</var>, y la
    frontera de liderazgo (<var>|λ|=1</var>) coincide con la frontera ideal <var>γ = 1 ⇔ |λ| = 1</var> del §4.4.</p>
  </div>
"""

LAB_JS = r"""
(function () {
  "use strict";
  var CAP = 1.0;             // carrying capacity (unit)
  var DT = 0.05;             // integration step
  var MAXT = 60;             // simulation horizon

  var lamSlider = document.getElementById('lam-slider');
  var lamVal = document.getElementById('lam-val');
  var muSlider = document.getElementById('mu-slider');
  var muVal = document.getElementById('mu-val');
  var tsCanvas = document.getElementById('ts-canvas');
  var phCanvas = document.getElementById('phase-canvas');
  var phaseEl = document.getElementById('ro-phase');
  var verdictEl = document.getElementById('verdict');

  function cssVar(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }

  function lam() { return parseFloat(lamSlider.value); }
  function mu() { return parseFloat(muSlider.value); }
  function gammaHat() { return lam() - mu(); }   // realized |lambda| = lambda' - mu'
  function uStar() { var g = gammaHat(); return g > 0 ? (1 - mu() / lam()) : 0; }

  function regimeFor(g) {
    // g = realized |lambda| = gamma_hat
    if (g > 1.02) return { cls: 'escape',  text: 'Liderazgo — tu identidad se transmite al entorno y se satura en una curva-S, con capacidad finita.' };
    if (g >= 0.98) return { cls: 'converge', text: 'Equilibrio — tu identidad ni se desvanece ni crece: cultura estable en la frontera. (γ = 1 ⇔ |λ| = 1, §4.4)' };
    if (g > 0) return { cls: 'cycle', text: 'Socialización — tu identidad se transmite pero se desvanece en la norma del entorno: se socializa.' };
    return { cls: 'cycle', text: 'Sin establecimiento — la norma del entorno (μ′) iguala o supera tu identidad: ninguna cultura se funda (u* = 0).' };
  }

  function simSeries() {
    // scalar logistic adoption in the identity direction with norm dissolution
    var u = 0.02, out = [];
    for (var t = 0; t <= MAXT; t += DT) {
      out.push([t, u]);
      var sat = Math.max(0, 1 - u / CAP);
      var du = lam() * u * sat - mu() * u;   // d(u)/dt
      u += du * DT;
      if (u < 0) u = 0;
    }
    return out;
  }

  function draw() {
    drawTS();
    drawPhase();
    updateReadout();
  }

  function drawTS() {
    var ctx = tsCanvas.getContext('2d');
    if (!ctx) return;
    var W = tsCanvas.width, H = tsCanvas.height, pad = 44;
    var x0 = pad, x1 = W - 16, y0 = H - pad, y1 = 16;
    var tmax = MAXT, utop = 1.1 * CAP;
    function X(t) { return x0 + (x1 - x0) * (t / tmax); }
    function Y(u) { return y0 - (y0 - y1) * (u / utop); }

    ctx.clearRect(0, 0, W, H);
    // grid + axis
    ctx.strokeStyle = 'rgba(128,128,128,.18)';
    ctx.fillStyle = cssVar('--muted');
    ctx.font = '10px "DM Sans", sans-serif';
    ctx.lineWidth = 1;
    for (var g = 0; g <= 4; g++) {
      var gy = Y(utop * g / 4);
      ctx.beginPath(); ctx.moveTo(x0, gy); ctx.lineTo(x1, gy); ctx.stroke();
      ctx.fillText((utop * g / 4).toFixed(2), 4, gy + 3);
    }
    for (var tt = 0; tt <= tmax; tt += 10) {
      ctx.beginPath(); ctx.moveTo(X(tt), y0); ctx.lineTo(X(tt), y1); ctx.stroke();
      ctx.fillText(tt + 's', X(tt) - 6, H - 8);
    }
    ctx.strokeStyle = cssVar('--muted');
    ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y0); ctx.stroke();

    // capacity ceiling
    ctx.strokeStyle = cssVar('--muted');
    ctx.setLineDash([4, 4]);
    ctx.beginPath(); ctx.moveTo(x0, Y(CAP)); ctx.lineTo(x1, Y(CAP)); ctx.stroke();
    ctx.setLineDash([]);
    ctx.fillText('cap', x1 - 24, Y(CAP) - 4);

    // frontier |lambda| = 1 marker (steady state where gamma_hat == 1)
    var ufront = uStar();
    if (Math.abs(gammaHat() - 1) < 0.05) {
      ctx.fillStyle = cssVar('--ochre');
      ctx.beginPath(); ctx.arc(X(MAXT), Y(ufront), 5, 0, 7); ctx.fill();
    }

    // S-curve
    var s = simSeries();
    ctx.strokeStyle = cssVar('--accent');
    ctx.lineWidth = 2.5;
    ctx.beginPath();
    for (var i = 0; i < s.length; i++) {
      var px = X(s[i][0]), py = Y(s[i][1]);
      if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
    }
    ctx.stroke();

    // actual fixed-point dot
    ctx.fillStyle = cssVar('--accent');
    ctx.beginPath();
    var fy = Y(uStar());
    ctx.arc(X(MAXT), fy, 6, 0, 7); ctx.fill();
    ctx.fillStyle = '#fff';
    ctx.font = '11px "DM Sans", sans-serif';
    ctx.fillText('u*', X(MAXT) - 14, fy - 10);

    ctx.strokeStyle = cssVar('--muted');
    ctx.fillStyle = cssVar('--muted');
    ctx.strokeText('cultura u(t)', 12, y1 + 10);
  }

  function drawPhase() {
    var ctx = phCanvas.getContext('2d');
    if (!ctx) return;
    var W = phCanvas.width, H = phCanvas.height, pad = 44;
    var x0 = pad, x1 = W - 18, y0 = H - pad, y1 = 14;
    var LMAX = 3.0, MMAX = 2.0;
    function X(l) { return x0 + (x1 - x0) * (l / LMAX); }
    function Y(m) { return y0 - (y0 - y1) * (m / MMAX); }

    ctx.clearRect(0, 0, W, H);
    ctx.strokeStyle = 'rgba(128,128,128,.18)';
    ctx.fillStyle = cssVar('--muted');
    ctx.font = '10px "DM Sans", sans-serif';
    ctx.lineWidth = 1;
    for (var l = 0; l <= LMAX; l += 1) { ctx.beginPath(); ctx.moveTo(X(l), y1); ctx.lineTo(X(l), y0); ctx.stroke(); ctx.fillText(l.toFixed(0), X(l) - 3, y0 + 14); }
    for (var m = 0; m <= MMAX; m += 0.5) { ctx.beginPath(); ctx.moveTo(x0, Y(m)); ctx.lineTo(x1, Y(m)); ctx.stroke(); ctx.fillText(m.toFixed(1), 4, Y(m) + 3); }
    ctx.save(); ctx.translate(8, (y0 + y1) / 2); ctx.rotate(-Math.PI / 2); ctx.fillText('μ′ (norma)', 0, 0); ctx.restore();
    ctx.fillText('λ′ (identidad)', x1 - 90, y0 + 22);

    // frontier |lambda| = 1  ->  mu = lambda - 1
    ctx.strokeStyle = cssVar('--ochre');
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(X(1), Y(0));
    ctx.lineTo(X(3), Y(2));
    ctx.stroke();
    ctx.fillStyle = cssVar('--ochre');
    ctx.fillText('|λ|=1', X(2.6), Y(1.4) - 6);

    // diagonal u* = 0  ->  mu = lambda
    ctx.strokeStyle = 'rgba(128,128,128,.4)';
    ctx.setLineDash([4, 4]);
    ctx.beginPath(); ctx.moveTo(X(LMAX), Y(LMAX - 1)); ctx.lineTo(X(0.1), Y(0.1)); ctx.stroke();
    ctx.setLineDash([]);
    ctx.fillStyle = cssVar('--muted');
    ctx.fillText('μ′=λ′', X(1.7), Y(1.7) - 6);

    // real PyTorch reference points
    var REF = %(ref_json)s;
    for (var i = 0; i < REF.length; i++) {
      var r = REF[i];
      ctx.fillStyle = cssVar('--verdict-converge');
      ctx.beginPath(); ctx.arc(X(r[0]), Y(r[1]), 4, 0, 7); ctx.fill();
    }

    // current point
    ctx.fillStyle = cssVar('--accent');
    ctx.beginPath(); ctx.arc(X(lam()), Y(mu()), 7, 0, 7); ctx.fill();
    ctx.strokeStyle = '#fff'; ctx.lineWidth = 2;
    ctx.beginPath(); ctx.arc(X(lam()), Y(mu()), 7, 0, 7); ctx.stroke();
    ctx.strokeStyle = 'rgba(138,59,47,.35)';
    ctx.setLineDash([2, 3]);
    ctx.beginPath();
    ctx.moveTo(X(lam()), Y(mu()));
    ctx.lineTo(X(lam()), Y(0));
    ctx.moveTo(X(0), Y(mu()));
    ctx.lineTo(X(lam()), Y(mu()));
    ctx.stroke();
    ctx.setLineDash([]);
  }

  function updateReadout() {
    var g = gammaHat(), us = uStar();
    var vd = regimeFor(g);
    function set(id, txt) { var el = document.getElementById(id); if (el) el.textContent = txt; }
    set('ro-ustar', us.toFixed(2));
    set('ro-gamma', g.toFixed(2));
    set('ro-lam', Math.abs(g).toFixed(2));
    phaseEl.textContent = vd.text.split(' —')[0];
    verdictEl.className = 'verdict ' + vd.cls;
    verdictEl.textContent = vd.text;
  }

  function syncLabels() {
    lamVal.textContent = lam().toFixed(2);
    muVal.textContent = mu().toFixed(2);
  }

  var presets = document.querySelectorAll('.preset');
  function applyPreset(b) {
    lamSlider.value = b.getAttribute('data-lam');
    muSlider.value = b.getAttribute('data-mu');
    for (var i = 0; i < presets.length; i++) presets[i].classList.remove('active');
    b.classList.add('active');
    syncLabels(); draw();
  }
  for (var i = 0; i < presets.length; i++) {
    presets[i].addEventListener('click', function () { applyPreset(this); });
  }
  lamSlider.addEventListener('input', function () { syncLabels(); draw(); });
  muSlider.addEventListener('input', function () { syncLabels(); draw(); });

  syncLabels();
  draw();
})();
"""


def render() -> str:
    slug = "lewin-lab"
    js = LAB_JS % {"ref_json": str(REFERENCE)}
    return template_base.render_lab_page(
        title="Laboratorio del juego lento — la identidad que se transmite",
        description=(
            "La instancia softmax medida: cómo la identidad (λ′) se transmite al entorno y se satura en una "
            "curva-S frente a la norma (μ′). Socialización, equilibrio y liderazgo en |λ| = γ̂ = λ′ − μ′."
        ),
        body_html=LAB_BODY,
        slug=slug,
        head_css=LAB_CSS,
        body_js=f"<script>{js}</script>",
    )


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render(), encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
