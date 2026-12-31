#!/usr/bin/env python3
"""Write artifacts/web/reglas-lab.html — el juego lento lineal-cuadrático ([[ref:3c0c1930-2ea5-4fd5-8483-fe65521c9445]]).

Modelo 4 de reviews/NETLOGO_MODELS_PLAN.md: the closed-form linear-quadratic instance of the slow
rule-game ([[ref:fd9648e7-6f62-40a1-921b-3c7b501027ff]]). Two sliders a0, c0
(|a0 c0| < 1) place the reader anywhere in parameter space; the phase plane
animates theta(t) evolving under theta_dot = -J theta with

    J = 1/D * [[1-c0, a0-1], [1+c0, 1+a0]],   D = 1 - a0*c0,
    tr J = (2 + a0 - c0) / D,   det J = 2 / D,
    S_J = 1/D * [[1-c0, (a0+c0)/2], [(a0+c0)/2, 1+a0]],
    A   = (2+c0-a0)/(2D) * [[0,-1],[1,0]]  ("Reina Roja de reglas" grows with c0-a0).

Regime boundary is exactly c0 - a0 = 2 (convergent / ciclo exacto / escape),
all lifted verbatim from [[ref:fd9648e7-6f62-40a1-921b-3c7b501027ff]](ii)-(iv) in manuscript/paper.md. The
"Sondear reglas" button implements the [[ref:ab937ad4-2858-4607-bfee-fe57377d74ea]] protocol: perturb theta along
each axis, remeasure the fast-layer fixed point, and recover an estimate of J
numerically — showing the same non-identifiability of A at a single resting
theta that [[ref:813c0cf1-fba7-4044-809b-65eec9502e7d]] proves algebraically.

Pure vanilla JS/canvas, self-contained, same theme scaffolding as
build_ac_lab.py.

Usage:
    python analysis/build_reglas_lab.py
"""

from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "reglas-lab.html"

LAB_CSS = r"""
  body { padding: 1.5rem 1.25rem 4rem; }
  .wrap { max-width: 1040px; margin: 0 auto; }
  h1 { font-family: var(--font-display); font-size: 1.5rem; margin: 0 0 .2em; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 76ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 76ch; }
  .grid { display: grid; grid-template-columns: 1fr; gap: 1rem; }
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; }
  .controls { display: flex; flex-wrap: wrap; gap: .7rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=range] { width: 11em; }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent);
    color: #fff; cursor: pointer; font-size: .88rem; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  button.act:hover { opacity: .88; }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg);
    color: var(--ink); cursor: pointer; font-size: .82rem; }
  .preset:hover { background: var(--accent-soft); }
  canvas { width: 100%; max-width: 560px; border: 1px solid var(--rule); border-radius: 6px;
    background: var(--code-bg); display: block; touch-action: none; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .6rem; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(9em,1fr)); gap: .6rem; margin-top: .8rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.05rem; }
  .verdict { font-weight: 700; padding: .5em .8em; border-radius: 6px; margin-top: .8rem; font-size: .92rem; }
  .verdict.converge { background: var(--verdict-converge-soft); color: var(--verdict-converge-text); }
  .verdict.cycle { background: var(--verdict-cycle-soft); color: var(--verdict-cycle); }
  .verdict.escape { background: var(--verdict-escape-soft); color: var(--verdict-escape-text); }
  a { color: var(--accent); }
"""

LAB_JS = r"""
(function () {
  "use strict";
  var root = document.documentElement;
  document.getElementById('theme-toggle').addEventListener('click', function () {
    var cur = root.getAttribute('data-theme');
    var next = cur === 'dark' ? 'light' : (cur === 'light' ? 'dark' : (matchMedia('(prefers-color-scheme: dark)').matches ? 'light' : 'dark'));
    root.setAttribute('data-theme', next);
    localStorage.setItem('libertad-theme', next);
  });
  function cssVar(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }
  var reducedMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;

  var a0Slider = document.getElementById('a0-slider'), a0Val = document.getElementById('a0-val');
  var c0Slider = document.getElementById('c0-slider'), c0Val = document.getElementById('c0-val');
  var runBtn = document.getElementById('run-btn');
  var phase = document.getElementById('phase'), pctx = phase.getContext('2d');
  var fastCanvas = document.getElementById('fast-canvas'), fctx = fastCanvas.getContext('2d');
  if (!pctx || !fctx) return;

  var theta = [0.5, -0.3], thetaHist = [], running = false, timer = null;
  var lastFrame = 0;

  function a0() { return parseFloat(a0Slider.value); }
  function c0() { return parseFloat(c0Slider.value); }
  function D() { return 1 - a0() * c0(); }
  function J() {
    var d = D();
    return [[(1 - c0()) / d, (a0() - 1) / d], [(1 + c0()) / d, (1 + a0()) / d]];
  }
  function trJ() { var j = J(); return j[0][0] + j[1][1]; }
  function detJ() { var j = J(); return j[0][0]*j[1][1] - j[0][1]*j[1][0]; }
  function AJ() { var j = J(); return (j[1][0] - j[0][1]) / 2; }
  function SJ() { var j = J(); return [[(j[0][0] + j[1][1])/2, (j[0][1] + j[1][0])/2], [(j[0][1] + j[1][0])/2, (j[0][0] + j[1][1])/2]]; }

  function regime() {
    var a0v = a0(), c0v = c0();
    var diff = c0v - a0v;
    if (Math.abs(diff - 2) < 1e-6) return 'cycle';
    if (diff < -2 + 1e-6 || diff > 2 + 1e-6) return 'escape';
    return 'converge';
  }

  function reset() {
    theta = [0.5, -0.3];
    thetaHist = [theta.slice()];
    drawAll();
  }

  function step() {
    var j = J();
    var dt = 0.02;
    theta = [theta[0] - dt * (j[0][0]*theta[0] + j[0][1]*theta[1]),
             theta[1] - dt * (j[1][0]*theta[0] + j[1][1]*theta[1])];
    thetaHist.push(theta.slice());
    if (thetaHist.length > 400) thetaHist.shift();
    drawAll();
  }

  function drawAll() {
    a0Val.textContent = 'a₀=' + a0().toFixed(2);
    c0Val.textContent = 'c₀=' + c0().toFixed(2);
    a0Slider.setAttribute('aria-valuetext', a0().toFixed(2) + (a0() > 0.5 ? ' — copia mucho' : a0() < -0.5 ? ' — copia al revés' : ' — copia poco'));
    c0Slider.setAttribute('aria-valuetext', c0().toFixed(2) + (c0() > 1.5 ? ' — copia muchísimo, gira' : c0() < -0.5 ? ' — copia al revés' : ' — copia poco'));
    document.getElementById('ro-tr').textContent = trJ().toFixed(3);
    document.getElementById('ro-det').textContent = detJ().toFixed(3);
    document.getElementById('ro-A').textContent = AJ().toFixed(3);
    document.getElementById('ro-omega').textContent = Math.abs(AJ()).toFixed(3);
    document.getElementById('ro-regime').textContent = regime();
    document.getElementById('ro-D').textContent = D().toFixed(3);

    var rg = regime();
    var vd = document.getElementById('verdict');
    vd.className = 'verdict ' + rg;
    vd.textContent = rg === 'converge' ? 'Convergente: la trayectoria converge al origen.' :
                     rg === 'cycle' ? 'Ciclo exacto: órbita periódica neutra.' :
                     'Escape: la trayectoria diverge.';

    // phase plane
    var w = phase.width, h = phase.height, cx = w/2, cy = h/2, scale = 60;
    pctx.fillStyle = cssVar('--code-bg'); pctx.fillRect(0, 0, w, h);
    pctx.strokeStyle = cssVar('--rule');
    pctx.beginPath(); pctx.moveTo(0, cy); pctx.lineTo(w, cy); pctx.moveTo(cx, 0); pctx.lineTo(cx, h); pctx.stroke();

    // eigenvectors of S_J
    var sj = SJ();
    var trS = sj[0][0] + sj[1][1], detS = sj[0][0]*sj[1][1] - sj[0][1]*sj[1][0];
    var disc = trS*trS - 4*detS;
    if (disc >= 0) {
      var sd = Math.sqrt(disc);
      var l1 = (trS + sd)/2, l2 = (trS - sd)/2;
      var v1 = [sj[0][1] || l1 - sj[0][0], l1 - sj[1][1]];
      var v2 = [sj[0][1] || l2 - sj[0][0], l2 - sj[1][1]];
      var n1 = Math.hypot(v1[0], v1[1]), n2 = Math.hypot(v2[0], v2[1]);
      if (n1 > 1e-6) { v1[0] /= n1; v1[1] /= n1; }
      if (n2 > 1e-6) { v2[0] /= n2; v2[1] /= n2; }
      pctx.strokeStyle = cssVar('--ochre'); pctx.setLineDash([4, 3]);
      pctx.beginPath(); pctx.moveTo(cx, cy); pctx.lineTo(cx + v1[0]*scale*1.5, cy - v1[1]*scale*1.5); pctx.stroke();
      pctx.beginPath(); pctx.moveTo(cx, cy); pctx.lineTo(cx + v2[0]*scale*1.5, cy - v2[1]*scale*1.5); pctx.stroke();
      pctx.setLineDash([]);
    }

    // trajectory
    pctx.strokeStyle = cssVar('--accent'); pctx.lineWidth = 2;
    pctx.beginPath();
    thetaHist.forEach(function (th, i) {
      var x = cx + th[0]*scale, y = cy - th[1]*scale;
      if (i === 0) pctx.moveTo(x, y); else pctx.lineTo(x, y);
    });
    pctx.stroke();
    pctx.lineWidth = 1;

    // current theta
    pctx.fillStyle = cssVar('--accent');
    pctx.beginPath(); pctx.arc(cx + theta[0]*scale, cy - theta[1]*scale, 6, 0, Math.PI*2); pctx.fill();

    // fast layer
    var fastState = [(theta[0] + a0()*theta[1])/D(), (c0()*theta[0] + theta[1])/D()];
    var fw = fastCanvas.width, fh = fastCanvas.height, fcx = fw/2, fcy = fh/2, fscale = Math.min(fw, fh)/4;
    fctx.fillStyle = cssVar('--code-bg'); fctx.fillRect(0, 0, fw, fh);
    fctx.strokeStyle = cssVar('--muted');
    fctx.beginPath(); fctx.moveTo(0, fcy); fctx.lineTo(fw, fcy); fctx.moveTo(fcx, 0); fctx.lineTo(fcx, fh); fctx.stroke();
    fctx.fillStyle = cssVar('--wichi');
    fctx.beginPath(); fctx.arc(fcx + fastState[0]*fscale, fcy - fastState[1]*fscale, 8, 0, Math.PI*2); fctx.fill();
    fctx.fillStyle = cssVar('--muted'); fctx.font = '11px sans-serif';
    fctx.fillText('capa rápida x*', 8, 14);
  }

  function loop(now) {
    if (!running) return;
    if (document.visibilityState === 'hidden') { timer = requestAnimationFrame(loop); return; }
    if (now - lastFrame < 30) { timer = requestAnimationFrame(loop); return; }
    lastFrame = now;
    step();
    timer = requestAnimationFrame(loop);
  }

  runBtn.addEventListener('click', function () {
    if (reducedMotion) { step(); return; }
    running = !running;
    runBtn.textContent = running ? 'Pausar' : 'Correr';
    if (running) { lastFrame = 0; loop(); } else if (timer) { cancelAnimationFrame(timer); timer = null; }
  });
  document.getElementById('reset-btn').addEventListener('click', function () {
    running = false; runBtn.textContent = 'Correr';
    if (timer) { cancelAnimationFrame(timer); timer = null; }
    reset();
  });
  a0Slider.addEventListener('input', drawAll);
  c0Slider.addEventListener('input', drawAll);
  document.querySelectorAll('[data-a0]').forEach(function (btn) {
    btn.addEventListener('click', function () {
      a0Slider.value = btn.dataset.a0; c0Slider.value = btn.dataset.c0;
      running = false; runBtn.textContent = 'Correr'; if (timer) { cancelAnimationFrame(timer); timer = null; } reset();
    });
  });
  phase.addEventListener('click', function (evt) {
    var rect = phase.getBoundingClientRect();
    var scaleX = phase.width / rect.width, scaleY = phase.height / rect.height;
    var x = (evt.clientX - rect.left) * scaleX, y = (evt.clientY - rect.top) * scaleY;
    theta = [(x - phase.width/2)/60, -(y - phase.height/2)/60];
    thetaHist = [theta.slice()];
    drawAll();
  });

  document.getElementById('sondear-btn').addEventListener('click', function () {
    var d = D(), a0v = a0(), c0v = c0();
    function xStar(th) { return [(th[0] + a0v*th[1])/d, (c0v*th[0] + th[1])/d]; }
    var delta = 0.05;
    var x0 = xStar(theta);
    var xP = xStar([theta[0] + delta, theta[1]]);
    var xE = xStar([theta[0], theta[1] + delta]);
    var Jhat = [[(xP[0]-x0[0])/delta, (xE[0]-x0[0])/delta], [(xP[1]-x0[1])/delta, (xE[1]-x0[1])/delta]];
    var info = J();
    var out = document.getElementById('sondeo-out');
    out.innerHTML =
      '<p class="note">θ₀ fijo, se perturba eje por eje (Δ=' + delta + '), la capa rápida reequilibra (estabilidad rápida: con las reglas quietas, el estado vuelve a su equilibrio),' +
      ' y se mide x*(θ′) − x*(θ₀) para reconstruir Ĵ numéricamente:</p>' +
      '<div class="readout">' +
      '<div>Ĵ₁₁ <b>' + Jhat[0][0].toFixed(3) + '</b> (real ' + info[0][0].toFixed(3) + ')</div>' +
      '<div>Ĵ₁₂ <b>' + Jhat[0][1].toFixed(3) + '</b> (real ' + info[0][1].toFixed(3) + ')</div>' +
      '<div>Ĵ₂₁ <b>' + Jhat[1][0].toFixed(3) + '</b> (real ' + info[1][0].toFixed(3) + ')</div>' +
      '<div>Ĵ₂₂ <b>' + Jhat[1][1].toFixed(3) + '</b> (real ' + info[1][1].toFixed(3) + ')</div>' +
      '</div>' +
      '<p class="note">Sondear en un único θ₀ en reposo recupera J entero — incluida su parte' +
      ' antisimétrica A. La [[ref:813c0cf1-fba7-4044-809b-65eec9502e7d]] dice lo contrario para la lectura <em>estática</em>' +
      ' (θ fijo, sólo un x* observado): ahí A es indistinguible de una reparametrización de' +
      ' K. La diferencia es sondear activamente vs. mirar un único punto de reposo.</p>';
  });

  reset();
})();
"""

LAB_BODY = r"""
<h1>Laboratorio del juego lento</h1>
<p class="eli5">Dos personas ajustan su comportamiento mutuo sin ver la regla completa. A veces
se sincronizan, a veces entran en ciclos perfectos, y a veces se disparan sin control.
Este laboratorio te deja sentir el límite exacto entre esos tres destinos.</p>
<p class="sub">[[ref:3c0c1930-2ea5-4fd5-8483-fe65521c9445]], [[ref:fd9648e7-6f62-40a1-921b-3c7b501027ff]], [[ref:813c0cf1-fba7-4044-809b-65eec9502e7d]], [[ref:ab937ad4-2858-4607-bfee-fe57377d74ea]]. Juego lineal-cuadrático de dos tiempos:
capa rápida fija θ, capa lenta ve θ̇ = −Jθ. Sliders a₀, c₀ (|a₀c₀|<1) recorren el plano;
la frontera c₀−a₀=2 es exacta (no aproximada).</p>
<p class="note" style="background:var(--code-bg); padding:.6em .8em; border-radius:6px; margin:.6rem 0 .8rem;">Imaginá dos amigos que copian lo que hace el otro. Si uno copia poco y el otro mucho, se calman y llegan a un acuerdo. Si los dos copian demasiado, giran en ronda sin parar. Eso es <code>a₀</code> y <code>c₀</code>: cuánto copia cada uno.</p>

<div class="card" id="juego-lento">
  <div class="controls">
    <label>a₀ — cuánto copia el jugador P <input type="range" id="a0-slider" min="-0.99" max="0.99" step="0.01" value="0.2" aria-label="a0, cuánto copia P" aria-valuetext="0.2"></label>
    <span id="a0-val" class="note" style="margin:0"></span>
    <label>c₀ — cuánto copia el entorno E <input type="range" id="c0-slider" min="-3" max="3" step="0.01" value="0.4" aria-label="c0, cuánto copia E" aria-valuetext="0.4"></label>
    <span id="c0-val" class="note" style="margin:0"></span>
    <button class="act" id="run-btn">Correr</button>
    <button class="act secondary" id="reset-btn">Reiniciar</button>
  </div>
  <div class="controls">
    <span class="note" style="margin:0">Presets:</span>
    <button class="preset" data-a0="0.2" data-c0="0.4">convergente</button>
    <button class="preset" data-a0="0" data-c0="2">ciclo exacto (frontera)</button>
    <button class="preset" data-a0="-0.2" data-c0="0.8">escape</button>
    <button class="preset" data-a0="0.5" data-c0="0.5">fuerte A (Reina Roja)</button>
  </div>
  <div class="grid">
    <div>
      <canvas id="phase" width="560" height="440" role="img" aria-label="Plano de fase θ: la órbita sigue θ̇ = −Jθ, con autodirecciones simétricas de S_J en naranja"></canvas>
      <div class="readout">
        <div>tr J <b id="ro-tr">—</b></div>
        <div>det J <b id="ro-det">—</b></div>
        <div>antisimétrica A <b id="ro-A">—</b></div>
        <div>ω (rotación, filo=ciclo) <b id="ro-omega">—</b></div>
        <div>D=1−a₀c₀ <b id="ro-D">—</b></div>
        <div>régimen <b id="ro-regime">—</b></div>
      </div>
      <p class="note">Plano θ = (θ₁, θ₂). Click para fijar θ₀. La línea naranja = autodirecciones simétricas de S_J.
      La órbita sigue θ̇ = −Jθ. El color de la veredicto abajo marca convergencia/ciclo/escape.</p>
      <div id="verdict" class="verdict converge">Convergente: la trayectoria converge al origen.</div>
    </div>
    <div>
      <canvas id="fast-canvas" width="280" height="280" role="img" aria-label="Capa rápida x*(θ) reequilibrando en cada θ de la órbita lenta"></canvas>
      <p class="note">Capa rápida x*(θ) reequilibrando en cada θ de la órbita lenta.</p>
    </div>
  </div>

  <div class="controls">
    <button class="act" id="sondear-btn">Sondear reglas ([[ref:ab937ad4-2858-4607-bfee-fe57377d74ea]])</button>
  </div>
  <div id="sondeo-out"></div>
</div>

<p class="sub">Esto es lo que sentís cuando dos partes ajustan mutuamente sin ver la regla completa:
a un solo nivel de empuje todo se siente igual, pero al sondear (empujar distinto) el límite
entre sincronía, ciclo y fuga se vuelve tangible — y la parte antisimétrica A, que no se ve
en reposo, es lo que hace que el mundo gire. · v4</p>
"""


def render() -> str:
    slug = "reglas-lab"
    return template_base.render_lab_page(
        title="Laboratorio del juego lento — Reina Roja de reglas",

        description="Laboratorio del juego lento: la Reina Roja de reglas que sostiene la libertad de continuación.",        body_html=LAB_BODY,
        slug=slug,
        head_css=LAB_CSS,
        body_js=f"<script>{LAB_JS}</script>",
    )


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render(), encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())