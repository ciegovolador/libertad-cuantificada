#!/usr/bin/env python3
"""Write artifacts/web/meta-lab.html — persecución y libertad-de-meta (§3).

Modelo 2 de reviews/NETLOGO_MODELS_PLAN.md. Deja correr una persecución 1D
donde la persona invierte esfuerzo v y el entorno reacciona con u(v) = c + γv
(la curva de reacción de la Definición 4); la brecha s(t) evoluciona como
ds/dt = u(v) - v. A v fijo, Zenón (γ<1), cinta (γ=1) y Reina Roja (γ>1) se
*sienten* igual — el botón "Sondear" corre el test de dos niveles de la
Proposición 2 (mueve v, mide Δ(ds/dt)/Δv) y estima γ̂, exponiendo lo que el
tacto de un único nivel de esfuerzo no puede distinguir.

Pure vanilla JS/canvas, self-contained, same theme/tab scaffolding as
build_ac_lab.py.

Usage:
    python analysis/build_meta_lab.py
"""
from pathlib import Path

import lab_theme
import nav_map

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "meta-lab.html"

HTML = r"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<!--NAV_HEAD_JS-->
<title>Laboratorio de persecución — libertad-de-meta</title>
<!--FONT_LINKS-->
<style>
/*THEME*/
/*NAV_CSS*/
  :root { --persona:#8a3b2f; --meta:#3b6e8a; --gap:#c99a3a; }
  :root[data-theme="dark"] { --persona:#e0a08a; --meta:#8ab8e0; --gap:#e0c27a; }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) { --persona:#e0a08a; --meta:#8ab8e0; --gap:#e0c27a; }
  }
  * { box-sizing: border-box; }
  body { margin:0; background:var(--bg); color:var(--ink);
    font-family:var(--font-body);
    line-height:1.5; padding: 1.5rem 1.25rem 4rem; }
  .wrap { max-width: 980px; margin: 0 auto; }
  h1 { font-family: var(--font-display); font-size: 1.5rem; margin: 0 0 .2em; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 70ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 70ch; }
  .grid { display: grid; grid-template-columns: 1fr; gap: 1rem; }
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; }
  .controls { display: flex; flex-wrap: wrap; gap: .7rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=range] { width: 10em; }
  input[type=number] { width: 4.5em; padding: .3em .4em; border-radius: 6px; border: 1px solid var(--rule);
    background: var(--bg); color: var(--ink); }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent);
    color: #fff; cursor: pointer; font-size: .88rem; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  button.act:hover { opacity: .88; }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg);
    color: var(--ink); cursor: pointer; font-size: .82rem; }
  .preset:hover { background: var(--accent-soft); }
  .preset.active { background: var(--accent); color: #fff; border-color: var(--accent); }
  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .6rem; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(9em,1fr)); gap: .6rem; margin-top: .8rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.05rem; }
  .verdict { font-weight: 700; padding: .5em .8em; border-radius: 6px; margin-top: .8rem; font-size: .92rem; }
  .verdict.zenon { background: var(--wichi-soft); color: var(--wichi); }
  .verdict.cinta { background: var(--ochre-soft); color: var(--ochre); }
  .verdict.reina { background: var(--accent-soft); color: var(--accent); }
  a { color: var(--accent); }
</style>
</head>
<body data-nav-slug="meta-lab">
<!--NAV-->
<div class="wrap">
  <h1>Laboratorio de persecución</h1>
  <p class="eli5">Perseguís algo que se aleja: a veces lo alcanzás, a veces empatan para
  siempre, y a veces —por más que corras— se aleja cada vez más rápido. Este laboratorio
  te deja sentir la diferencia entre las tres.</p>
  <p class="sub">Libertad-de-meta (§3, Definiciones 3–4, Observación 2, Proposición 2, Figura 1).
  La persona invierte esfuerzo <var>v</var>; el entorno reacciona con una curva
  <var>u(v) = c + γv</var>. A un único nivel de esfuerzo, Zenón, cinta y Reina Roja
  <em>se sienten idénticos</em> — sólo variar el esfuerzo y medir la respuesta
  (el sondeo de la Proposición 2) revela γ.</p>

  <div class="grid">
    <div class="card">
      <div class="controls">
        <label>Esfuerzo propio v <input type="range" id="v-slider" min="0" max="2" step="0.02" value="1"></label>
        <span id="v-val" class="note" style="margin:0"></span>
        <label>γ — cuánto reacciona el mundo <input type="range" id="gamma-slider" min="-1.5" max="2.5" step="0.05" value="0.5"></label>
        <span id="gamma-val" class="note" style="margin:0"></span>
        <label>ruido <input type="checkbox" id="noise-box"></label>
        <button class="act" id="run-btn">Correr</button>
        <button class="act secondary" id="reset-btn">Reiniciar</button>
      </div>
      <div class="controls">
        <span class="note" style="margin:0">Presets:</span>
        <button class="preset" data-gamma="0.5">Zenón (γ&lt;1) · cierra</button>
        <button class="preset" data-gamma="1">Cinta (γ=1) · cautivo</button>
        <button class="preset" data-gamma="1.5">Reina Roja (γ&gt;1) · escapa</button>
        <button class="preset" data-gamma="-0.5">Ayuda (γ&lt;0) · el entorno cede</button>
      </div>
      <canvas id="canvas" width="900" height="360"></canvas>
      <div class="readout">
        <div>brecha s(t) <b id="ro-s">—</b></div>
        <div>ds/dt actual <b id="ro-dsdt">—</b></div>
        <div>u(v) <b id="ro-uv">—</b></div>
        <div>t <b id="ro-t">—</b></div>
      </div>
      <p class="note">La curva superior del gráfico es la brecha s(t) en el tiempo; la
      franja inferior anima al perseguidor (persona, <span style="color:var(--persona)">●</span>)
      contra la meta (<span style="color:var(--meta)">●</span>) sobre una recta.</p>
    </div>

    <div class="card">
      <div class="controls">
        <button class="act" id="sondear-btn">Probar empujando distinto</button>
        <span class="note" style="margin:0">corre a v y a v+Δv, mide Δ(ds/dt)/Δv (Proposición 2)</span>
      </div>
      <div id="sondeo-out"></div>
    </div>
  </div>

  <p class="sub">Esto es lo que sentís cuando perseguís algo que se mueve: a un solo ritmo de
  esfuerzo, alcanzar, empatar y perder terreno para siempre se sienten exactamente igual — hace
  falta empujar distinto para notar la diferencia, en la vida como en este laboratorio.</p>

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

  var vSlider = document.getElementById('v-slider');
  var vVal = document.getElementById('v-val');
  var gSlider = document.getElementById('gamma-slider');
  var gVal = document.getElementById('gamma-val');
  var noiseBox = document.getElementById('noise-box');
  var runBtn = document.getElementById('run-btn');
  var canvas = document.getElementById('canvas');
  var ctx = canvas.getContext('2d');

  var C0 = 0; // curve intercept: u(v) = C0 + gamma*v
  var running = false, timer = null;
  var t, s, history, persona, meta;
  var presetButtons = document.querySelectorAll('.preset');

  function gamma() { return parseFloat(gSlider.value); }
  function v() { return parseFloat(vSlider.value); }
  function uOf(vv) { return C0 + gamma() * vv; }

  function verdictFor(g) {
    if (g < 0.98) return {cls: 'zenon', text: 'Zenón — la brecha se cierra, la persona alcanza la meta.'};
    if (g <= 1.02) return {cls: 'cinta', text: 'Cinta — brecha constante: cautivo, nunca alcanza ni pierde terreno.'};
    return {cls: 'reina', text: 'Reina Roja — la brecha crece sin cota pese al esfuerzo pleno.'};
  }

  function reset() {
    t = 0; s = 3; history = [s]; persona = 0; meta = persona + s;
    draw();
    updateReadout();
  }

  function step() {
    var vv = v();
    var noise = noiseBox.checked ? (Math.random() - 0.5) * 0.15 : 0;
    var ds = uOf(vv) - vv + noise;
    s += ds * 0.15;
    if (s < 0) s = 0;
    persona += vv * 0.15;
    meta = persona + s;
    t += 0.15;
    history.push(s);
    if (history.length > 400) history.shift();
    draw();
    updateReadout(ds);
  }

  function updateReadout(ds) {
    vVal.textContent = 'v=' + v().toFixed(2);
    gVal.textContent = 'γ=' + gamma().toFixed(2);
    document.getElementById('ro-s').textContent = s.toFixed(2);
    document.getElementById('ro-dsdt').textContent = (ds === undefined ? (uOf(v()) - v()) : ds).toFixed(3);
    document.getElementById('ro-uv').textContent = uOf(v()).toFixed(2);
    document.getElementById('ro-t').textContent = t.toFixed(1);
  }

  function draw() {
    var w = canvas.width, h = canvas.height;
    ctx.fillStyle = cssVar('--code-bg');
    ctx.fillRect(0, 0, w, h);

    // top: s(t) curve
    var plotH = h * 0.6, plotTop = 10;
    ctx.strokeStyle = cssVar('--rule');
    ctx.strokeRect(10, plotTop, w - 20, plotH);
    var maxS = Math.max(4, Math.max.apply(null, history));
    ctx.strokeStyle = cssVar('--gap');
    ctx.lineWidth = 2;
    ctx.beginPath();
    history.forEach(function (val, i) {
      var x = 10 + (i / 400) * (w - 20);
      var y = plotTop + plotH - (val / maxS) * (plotH - 10) - 5;
      if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
    });
    ctx.stroke();
    ctx.lineWidth = 1;

    // bottom: persecution animation on a line
    var laneY = h - 60;
    ctx.strokeStyle = cssVar('--rule');
    ctx.beginPath(); ctx.moveTo(10, laneY); ctx.lineTo(w - 10, laneY); ctx.stroke();
    var scale = 18;
    var originX = 30;
    var px = Math.min(w - 40, originX + persona * scale);
    var mx = Math.min(w - 20, originX + meta * scale);
    ctx.fillStyle = cssVar('--persona');
    ctx.beginPath(); ctx.arc(px, laneY, 8, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = cssVar('--meta');
    ctx.beginPath(); ctx.arc(mx, laneY, 8, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = cssVar('--muted');
    ctx.font = '12px sans-serif';
    ctx.fillText('persona', px - 20, laneY + 25);
    ctx.fillText('meta', mx - 12, laneY + 25);

    // verdict banner drawn as DOM below, not canvas
  }

  function loop() {
    if (!running) return;
    // Pause when tab is hidden (visibility API)
    if (document.visibilityState === 'hidden') return;
    step();
    timer = requestAnimationFrame(function() { setTimeout(loop, 40); });
  }

  runBtn.addEventListener('click', function () {
    running = !running;
    runBtn.textContent = running ? 'Pausar' : 'Correr';
    if (running) loop(); else clearTimeout(timer);
  });
  document.getElementById('reset-btn').addEventListener('click', function () {
    running = false; runBtn.textContent = 'Correr'; clearTimeout(timer); reset();
  });
  vSlider.addEventListener('input', updateReadout);
  gSlider.addEventListener('input', function () {
    presetButtons.forEach(function (b) { b.classList.remove('active'); });
    updateReadout();
    showVerdict();
  });
  presetButtons.forEach(function (btn) {
    btn.addEventListener('click', function () {
      gSlider.value = btn.dataset.gamma;
      presetButtons.forEach(function (b) { b.classList.remove('active'); });
      btn.classList.add('active');
      updateReadout();
      showVerdict();
    });
  });

  function showVerdict() {
    var g = gamma();
    var vv = verdictFor(g);
    var out = document.getElementById('sondeo-out');
    // leave sondeo-out for the probe result; verdict shown near controls instead
  }

  document.getElementById('sondear-btn').addEventListener('click', function () {
    var v1 = Math.max(0.1, v() - 0.4), v2 = v() + 0.4;
    var noise = function () { return noiseBox.checked ? (Math.random() - 0.5) * 0.1 : 0; };
    var ds1 = uOf(v1) - v1 + noise();
    var ds2 = uOf(v2) - v2 + noise();
    var gammaHat = 1 + (ds2 - ds1) / (v2 - v1);
    var vd = verdictFor(gammaHat);
    var out = document.getElementById('sondeo-out');
    out.innerHTML =
      '<div class="readout">' +
      '<div>v₁, v₂ <b>' + v1.toFixed(2) + ', ' + v2.toFixed(2) + '</b></div>' +
      '<div>ds/dt en v₁ <b>' + ds1.toFixed(3) + '</b></div>' +
      '<div>ds/dt en v₂ <b>' + ds2.toFixed(3) + '</b></div>' +
      '<div>γ̂ estimado <b>' + gammaHat.toFixed(2) + '</b> (real: ' + gamma().toFixed(2) + ')</div>' +
      '</div>' +
      '<div class="verdict ' + vd.cls + '">' + vd.text + '</div>';
  });

  reset();
  showVerdict();
<!--NAV_JS_TAIL-->
})();
</script>
</body>
</html>
"""


def render() -> str:
    slug = "meta-lab"
    nxt = nav_map.next_slug(slug)
    prv = nav_map.prev_slug(slug)
    entry = nav_map.entry_for(slug)
    next_link = (
        f'<a href="{nxt}.html">Siguiente en la ruta → {nav_map.entry_for(nxt)["title"]}</a>'
        if nxt else ""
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
