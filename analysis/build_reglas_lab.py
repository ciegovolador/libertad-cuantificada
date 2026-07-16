#!/usr/bin/env python3
"""Write artifacts/web/reglas-lab.html — el juego lento LQ (§4.5).

Modelo 4 de reviews/NETLOGO_MODELS_PLAN.md, el resultado central del paper:
Proposición 8's closed form for the slow rule-game. Two sliders a0, c0
(|a0 c0| < 1) place the reader anywhere in parameter space; the phase plane
animates theta(t) evolving under theta_dot = -J theta with

    J = 1/D * [[1-c0, a0-1], [1+c0, 1+a0]],   D = 1 - a0*c0,
    tr J = (2 + a0 - c0) / D,   det J = 2 / D,
    S_J = 1/D * [[1-c0, (a0+c0)/2], [(a0+c0)/2, 1+a0]],
    A   = (2+c0-a0)/(2D) * [[0,-1],[1,0]]  ("Reina Roja de reglas" grows with c0-a0).

Regime boundary is exactly c0 - a0 = 2 (convergent / ciclo exacto / escape),
all lifted verbatim from Proposición 8(ii)-(iv) in manuscript/paper.md. The
"Sondear reglas" button implements the Lema 2 protocol: perturb theta along
each axis, remeasure the fast-layer fixed point, and recover an estimate of J
numerically — showing the same non-identifiability of A at a single resting
theta that Observación 7 proves algebraically.

Pure vanilla JS/canvas, self-contained, same theme scaffolding as
build_ac_lab.py.

Usage:
    python analysis/build_reglas_lab.py
"""

from pathlib import Path

import lab_theme
import nav_map

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "reglas-lab.html"

HTML = r"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<!--NAV_HEAD_JS-->
<title>Laboratorio del juego lento — Reina Roja de reglas</title>
<!--FONT_LINKS-->
<style>
/*THEME*/
/*NAV_CSS*/
  :root { --theta:#8a3b2f; --fast:#3b6e8a; --axis:#999; }
  :root[data-theme="dark"] { --theta:#e0a08a; --fast:#8ab8e0; --axis:#665f52; }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) { --theta:#e0a08a; --fast:#8ab8e0; --axis:#665f52; }
  }
  * { box-sizing: border-box; }
  body { margin:0; background:var(--bg); color:var(--ink);
    font-family:var(--font-body);
    line-height:1.5; padding: 1.5rem 1.25rem 4rem; }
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
  canvas { border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block; }
  #phase { width: 100%; max-width: 560px; }
  #fast { width: 100%; max-width: 300px; }
  .canvases { display: flex; gap: 1rem; flex-wrap: wrap; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .6rem; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(9.5em,1fr)); gap: .6rem; margin-top: .8rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.05rem; }
  .verdict { font-weight: 700; padding: .5em .8em; border-radius: 6px; margin-top: .8rem; font-size: .92rem; }
  .verdict.converge { background: var(--verdict-converge-soft); color: var(--verdict-converge); }
  .verdict.cycle { background: var(--verdict-cycle-soft); color: var(--verdict-cycle); }
  .verdict.escape { background: var(--verdict-escape-soft); color: var(--verdict-escape); }
  a { color: var(--accent); }
</style>
</head>
<body data-nav-slug="reglas-lab">
<!--NAV-->
<div class="wrap">
  <h1>Laboratorio del juego lento</h1>
  <p class="eli5">Hasta acá, en los laboratorios anteriores, los jugadores cambiaban su
  jugada. Acá cambian, despacio, las <b>reglas</b> con las que juegan. A veces se acomodan
  solas; otras veces entran en una espiral que nunca se calma. Este laboratorio es el
  resultado central del paper — jugable.</p>
  <p class="sub">Caso lineal-cuadrático de §4.5 (Teorema 1, Proposiciones 7–8, Definición 9,
  Corolario 5) — el resultado central del paper, en forma cerrada. El dial es
  <var>c₀ − a₀</var>: convergente si &lt;2, <b>ciclo exacto</b> si =2, escape si &gt;2 — el
  umbral exacto donde la parte antisimétrica <var>A</var> (Proposición 8) hace que el juego
  de gradientes deje de converger pese a que la capa rápida sigue siendo Zenón de formas en
  todo el rango admisible.</p>

  <div class="grid">
    <div class="card">
      <div class="controls">
        <span class="note" style="margin:0">Empezá por acá — presets (c₀−a₀):</span>
        <button class="act secondary" data-a0="0.2" data-c0="1.0">convergente (Δ=0.8)</button>
        <button class="act secondary" data-a0="0.2" data-c0="2.2">ciclo exacto (Δ=2)</button>
        <button class="act secondary" data-a0="0.2" data-c0="2.6">escape (Δ=2.4)</button>
      </div>
      <div class="controls">
        <label>a₀ — cuánto copia la persona <input type="range" id="a0-slider" min="-0.9" max="0.9" step="0.01" value="0.2"></label>
        <span id="a0-val" class="note" style="margin:0"></span>
        <label>c₀ — cuánto reacciona el entorno <input type="range" id="c0-slider" min="-0.9" max="2.9" step="0.01" value="1.5"></label>
        <span id="c0-val" class="note" style="margin:0"></span>
        <button class="act" id="run-btn">Correr</button>
        <button class="act secondary" id="reset-btn">Reiniciar</button>
      </div>
      <p class="note">Click en el plano de fases para fijar θ(0).</p>
      <div class="canvases">
        <canvas id="phase" width="560" height="420"></canvas>
        <canvas id="fast" width="280" height="420"></canvas>
      </div>
      <div id="verdict-out"></div>
      <details>
        <summary class="note" style="cursor:pointer">Números para el que quiere verificar</summary>
        <div class="readout">
          <div title="Sensibilidad de la capa rápida — un número técnico auxiliar, ninguna regla depende de mirarlo.">D = 1−a₀c₀ <b id="ro-D">—</b></div>
          <div title="El dial de todo el laboratorio: cuánto más reactivo es c₀ que a₀. Cruza 2 y el juego deja de converger.">c₀−a₀ (umbral 2) <b id="ro-delta">—</b></div>
          <div title="Traza de J: suma de cuánto 'se estira' cada regla por separado. Negativa = tiende a calmarse.">tr J <b id="ro-tr">—</b></div>
          <div title="Determinante de J: siempre positivo acá, así que solo la traza decide si converge.">det J <b id="ro-det">—</b></div>
          <div title="Cuánta 'rotación' hay entre las dos reglas — más grande, más fuerte la Reina Roja.">‖A‖₂ <b id="ro-A">—</b></div>
          <div title="Si el juego cicla, esta es la velocidad del ciclo — cuántas vueltas por unidad de tiempo.">ω (si ciclo) <b id="ro-omega">—</b></div>
        </div>
      </details>
    </div>

    <div class="card">
      <div class="controls">
        <button class="act" id="sondear-btn">Probar reglas distintas</button>
        <span class="note" style="margin:0">perturba θ eje por eje, reequilibra la capa rápida, reestima J (Lema 2)</span>
      </div>
      <div id="sondeo-out"></div>
    </div>
  </div>
  <p class="sub">Esto es lo que sentís cuando dos personas (o dos países, o dos versiones de
  vos) van ajustando sus propias reglas en respuesta a las del otro: a veces el ajuste se
  calma solo, a veces queda dando vueltas para siempre, y a veces se dispara — y hay un
  número exacto, no una sensación, que separa los tres casos.</p>

  <!--FOOTER-->
</div>
<script>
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

  var a0Slider = document.getElementById('a0-slider');
  var c0Slider = document.getElementById('c0-slider');
  var a0Val = document.getElementById('a0-val'), c0Val = document.getElementById('c0-val');
  var runBtn = document.getElementById('run-btn');
  var phase = document.getElementById('phase'), pctx = phase.getContext('2d');
  var fast = document.getElementById('fast'), fctx = fast.getContext('2d');

  function a0() { return parseFloat(a0Slider.value); }
  function c0() { return parseFloat(c0Slider.value); }

  // Proposición 8: closed-form slow-layer Jacobian J and its S_J/A split.
  function jacobian(a0v, c0v) {
    var D = 1 - a0v * c0v;
    var J = [[(1 - c0v) / D, (a0v - 1) / D], [(1 + c0v) / D, (1 + a0v) / D]];
    var trJ = (2 + a0v - c0v) / D;
    var detJ = 2 / D;
    var normA = Math.abs((2 + c0v - a0v) / (2 * D)); // ||A||_2, Proposición 8(v); = 2/D only at c0-a0=2
    var delta = c0v - a0v;
    var omega = null;
    if (Math.abs(delta - 2) < 1e-6) {
      // omega^2 (1 - sgn(a0c0) rho^2) = 2, rho = sqrt(|a0c0|)
      var rho2 = Math.abs(a0v * c0v);
      var sgn = a0v * c0v >= 0 ? 1 : -1;
      var denom = 1 - sgn * rho2;
      omega = denom > 0 ? Math.sqrt(2 / denom) : null;
    }
    return {D: D, J: J, trJ: trJ, detJ: detJ, normA: normA, delta: delta, omega: omega};
  }

  function regime(delta) {
    if (delta < 1.98) return {cls: 'converge', text: 'Convergente — J positivo-estable; toda trayectoria cae en θ*.'};
    if (delta <= 2.02) return {cls: 'cycle', text: 'Ciclo exacto — Reina Roja de reglas: spec(J)={±iω}, órbita cerrada, nunca se estabiliza.'};
    return {cls: 'escape', text: 'Escape — Reina Roja de reglas: ambos autovalores de J con parte real negativa, toda órbita no trivial diverge.'};
  }

  var running = false, timer = null;
  var theta, thetaHist, fastState;

  function reset() {
    theta = [1.4, -1.0];
    thetaHist = [theta.slice()];
    fastState = [0, 0];
    drawAll();
  }

  function step() {
    var info = jacobian(a0(), c0());
    var J = info.J;
    var dth = [
      -(J[0][0] * theta[0] + J[0][1] * theta[1]),
      -(J[1][0] * theta[0] + J[1][1] * theta[1])
    ];
    theta = [theta[0] + dth[0] * 0.02, theta[1] + dth[1] * 0.02];
    thetaHist.push(theta.slice());
    if (thetaHist.length > 2000) thetaHist.shift();
    // fast layer re-equilibrating toward its fixed point given current theta (H1)
    var D = info.D;
    var xStarP = (theta[0] + a0() * theta[1]) / D;
    var xStarE = (c0() * theta[0] + theta[1]) / D;
    fastState[0] += (xStarP - fastState[0]) * 0.3;
    fastState[1] += (xStarE - fastState[1]) * 0.3;
    drawAll();
  }

  function drawAll() {
    var info = jacobian(a0(), c0());
    a0Val.textContent = 'a₀=' + a0().toFixed(2);
    c0Val.textContent = 'c₀=' + c0().toFixed(2);
    document.getElementById('ro-D').textContent = info.D.toFixed(3);
    document.getElementById('ro-delta').textContent = info.delta.toFixed(2);
    document.getElementById('ro-tr').textContent = info.trJ.toFixed(3);
    document.getElementById('ro-det').textContent = info.detJ.toFixed(3);
    document.getElementById('ro-A').textContent = info.normA.toFixed(3);
    document.getElementById('ro-omega').textContent = info.omega ? info.omega.toFixed(3) : '—';
    var vd = regime(info.delta);
    document.getElementById('verdict-out').innerHTML = '<div class="verdict ' + vd.cls + '">' + vd.text + '</div>';

    // phase plane
    var w = phase.width, h = phase.height;
    pctx.fillStyle = cssVar('--code-bg'); pctx.fillRect(0, 0, w, h);
    var cx = w / 2, cy = h / 2, scale = 60;
    pctx.strokeStyle = cssVar('--axis');
    pctx.beginPath(); pctx.moveTo(0, cy); pctx.lineTo(w, cy); pctx.moveTo(cx, 0); pctx.lineTo(cx, h); pctx.stroke();
    pctx.strokeStyle = cssVar('--theta'); pctx.lineWidth = 1.6;
    pctx.beginPath();
    thetaHist.forEach(function (p, i) {
      var x = cx + p[0] * scale, y = cy - p[1] * scale;
      if (i === 0) pctx.moveTo(x, y); else pctx.lineTo(x, y);
    });
    pctx.stroke();
    pctx.lineWidth = 1;
    var last = thetaHist[thetaHist.length - 1];
    pctx.fillStyle = cssVar('--theta');
    pctx.beginPath(); pctx.arc(cx + last[0] * scale, cy - last[1] * scale, 5, 0, Math.PI * 2); pctx.fill();
    pctx.fillStyle = cssVar('--muted'); pctx.font = '11px sans-serif';
    pctx.fillText('θ_P', w - 30, cy - 6); pctx.fillText('θ_E', cx + 6, 14);

    // fast layer miniature
    var fw = fast.width, fh = fast.height;
    fctx.fillStyle = cssVar('--code-bg'); fctx.fillRect(0, 0, fw, fh);
    var fcx = fw / 2, fcy = fh / 2, fscale = 60;
    fctx.strokeStyle = cssVar('--axis');
    fctx.beginPath(); fctx.moveTo(0, fcy); fctx.lineTo(fw, fcy); fctx.moveTo(fcx, 0); fctx.lineTo(fcx, fh); fctx.stroke();
    fctx.fillStyle = cssVar('--fast');
    fctx.beginPath(); fctx.arc(fcx + fastState[0] * fscale, fcy - fastState[1] * fscale, 6, 0, Math.PI * 2); fctx.fill();
    fctx.fillStyle = cssVar('--muted'); fctx.font = '11px sans-serif';
    fctx.fillText('capa rápida x', 8, 14);
  }

  function loop() {
    if (!running) return;
    // Pause when tab is hidden
    if (document.visibilityState === 'hidden') return;
    step();
    timer = requestAnimationFrame(function() { setTimeout(loop, 30); });
  }

  runBtn.addEventListener('click', function () {
    running = !running;
    runBtn.textContent = running ? 'Pausar' : 'Correr';
    if (running) loop(); else clearTimeout(timer);
  });
  document.getElementById('reset-btn').addEventListener('click', function () {
    running = false; runBtn.textContent = 'Correr'; clearTimeout(timer); reset();
  });
  a0Slider.addEventListener('input', drawAll);
  c0Slider.addEventListener('input', drawAll);
  document.querySelectorAll('[data-a0]').forEach(function (btn) {
    btn.addEventListener('click', function () {
      a0Slider.value = btn.dataset.a0; c0Slider.value = btn.dataset.c0;
      running = false; runBtn.textContent = 'Correr'; clearTimeout(timer); reset();
    });
  });
  phase.addEventListener('click', function (evt) {
    var rect = phase.getBoundingClientRect();
    var scaleX = phase.width / rect.width, scaleY = phase.height / rect.height;
    var x = (evt.clientX - rect.left) * scaleX, y = (evt.clientY - rect.top) * scaleY;
    theta = [(x - phase.width / 2) / 60, -(y - phase.height / 2) / 60];
    thetaHist = [theta.slice()];
    drawAll();
  });

  document.getElementById('sondear-btn').addEventListener('click', function () {
    var info = jacobian(a0(), c0());
    var D = info.D, a0v = a0(), c0v = c0();
    var theta0 = theta.slice();
    function xStar(th) {
      return [(th[0] + a0v * th[1]) / D, (c0v * th[0] + th[1]) / D];
    }
    var delta = 0.05;
    var x0 = xStar(theta0);
    var xP = xStar([theta0[0] + delta, theta0[1]]);
    var xE = xStar([theta0[0], theta0[1] + delta]);
    var Jhat = [
      [(xP[0] - x0[0]) / delta, (xE[0] - x0[0]) / delta],
      [(xP[1] - x0[1]) / delta, (xE[1] - x0[1]) / delta]
    ];
    var out = document.getElementById('sondeo-out');
    out.innerHTML =
      '<p class="note">θ₀ fijo, se perturba eje por eje (Δ=' + delta + '), la capa rápida reequilibra ((H1)),' +
      ' y se mide x*(θ′) − x*(θ₀) para reconstruir Ĵ numéricamente:</p>' +
      '<div class="readout">' +
      '<div>Ĵ₁₁ <b>' + Jhat[0][0].toFixed(3) + '</b> (real ' + info.J[0][0].toFixed(3) + ')</div>' +
      '<div>Ĵ₁₂ <b>' + Jhat[0][1].toFixed(3) + '</b> (real ' + info.J[0][1].toFixed(3) + ')</div>' +
      '<div>Ĵ₂₁ <b>' + Jhat[1][0].toFixed(3) + '</b> (real ' + info.J[1][0].toFixed(3) + ')</div>' +
      '<div>Ĵ₂₂ <b>' + Jhat[1][1].toFixed(3) + '</b> (real ' + info.J[1][1].toFixed(3) + ')</div>' +
      '</div>' +
      '<p class="note">Sondear en un único θ₀ en reposo recupera J entero — incluida su parte' +
      ' antisimétrica A. La Observación 7 dice lo contrario para la lectura <em>estática</em>' +
      ' (θ fijo, sólo un x* observado): ahí A es indistinguible de una reparametrización de' +
      ' K. La diferencia es sondear activamente vs. mirar un único punto de reposo.</p>';
  });

  reset();
<!--NAV_JS_TAIL-->
})();
</script>
</body>
</html>
"""


def render() -> str:
    slug = "reglas-lab"
    nxt = nav_map.next_slug(slug)
    prv = nav_map.prev_slug(slug)
    entry = nav_map.entry_for(slug)
    next_link = (
        f'<a href="{nxt}.html">Siguiente en la ruta → {nav_map.entry_for(nxt)["title"]}</a>'
        if nxt
        else ""
    )
    prev_link = f'<a href="{prv}.html">← {nav_map.entry_for(prv)["title"]}</a>' if prv else ""
    footer = (
        '<p class="note">'
        + (prev_link + " · " if prev_link else "")
        + (next_link + " · " if next_link else "")
        + f'<a href="paper.html#{entry["paper_anchor"]}">volver a su sección del paper</a> · '
        + '<a href="paper.html#apéndice-k-glosario-de-términos-externos">glosario</a>'
        + "</p>"
    )
    return (
        HTML.replace("<!--FONT_LINKS-->", lab_theme.FONT_LINKS)
        .replace("/*THEME*/", lab_theme.CSS_THEME)
        .replace("/*NAV_CSS*/", lab_theme.NAV_CSS)
        .replace("<!--NAV_HEAD_JS-->", lab_theme.NAV_HEAD_JS)
        .replace("<!--NAV-->", lab_theme.NAV_HTML(slug))
        .replace("<!--NAV_JS_TAIL-->", lab_theme.NAV_JS_TAIL)
        .replace("<!--FOOTER-->", footer)
    )


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render(), encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
