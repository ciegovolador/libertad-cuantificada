#!/usr/bin/env python3
"""Write artifacts/web/meta-lab.html — persecución y libertad-de-meta ([[ref:3680067f-018e-4eb9-9463-2700e93dbe6d]], [[ref:c619d486-e34b-46c7-a0f2-6c39104510a3]]).

Modelo 2 de reviews/NETLOGO_MODELS_PLAN.md. Dos pestañas:

  (a) Escalar ([[ref:d3826d50-5363-4b67-8da6-008ff5eee5ce]] y [[ref:ecba2324-fd38-45c6-b2a8-36f6a53ed2d0]], [[ref:b207168f-0c50-49be-9ff5-405ed65f722b]]): persecución 1D donde la
      persona invierte esfuerzo v y el entorno reacciona con u(v) = c + γv;
      la brecha s(t) evoluciona como ds/dt = u(v) - v. A v fijo, Zenón
      (γ<1), cinta (γ=1) y Reina Roja (γ>1) se *sienten* igual — el botón
      "Sondear" corre el test de dos niveles (mueve v, mide Δ(ds/dt)/Δv) y
      estima γ̂.
  (b) Vectorial ([[ref:4b07ec5c-e9ee-4b60-aea4-33aa18e942ca]], [[ref:c619d486-e34b-46c7-a0f2-6c39104510a3]]): mismo principio en R², donde
      u(v) ya no es una curva sino un campo Γ(v)=Du(v) que puede variar
      punto a punto. Sondeo eje por eje en v0 reconstruye Γ(v0) exacto (2
      sondeos, una columna cada uno); un único par (v0,v2) fuera de eje
      sólo da el promedio direccional Γ̄·(v2-v0) — insuficiente por sí solo
      para reconstruir la matriz completa. Se muestra también la partición
      Γ=S+A (contracción/rotación) del Jacobiano reconstruido.

Pure vanilla JS/canvas, self-contained, same theme/tab scaffolding as
build_ac_lab.py.

Usage:
    python analysis/build_meta_lab.py
"""

from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "meta-lab.html"

LAB_CSS = r"""
  body { padding: 1.5rem 1.25rem 4rem; }
  .wrap { max-width: 980px; margin: 0 auto; }
  h1 { font-family: var(--font-display); font-size: 1.5rem; margin: 0 0 .2em; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 70ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 70ch; }
  .tabs { display: flex; gap: .5rem; margin-bottom: 1rem; }
  .tabs button { padding: .5em 1em; border-radius: 8px 8px 0 0; border: 1px solid var(--rule);
    border-bottom: none; background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .9rem; }
  .tabs button.active { background: var(--panel); color: var(--ink); font-weight: 600; }
  .tab-panel { display: none; }
  .tab-panel.active { display: block; }
  .grid { display: grid; grid-template-columns: 1fr; gap: 1rem; }
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; }
  .mat { display: inline-grid; grid-template-columns: repeat(2, minmax(3.4em, 1fr)); gap: .2em .5em;
    font-family: monospace; font-size: .92rem; vertical-align: middle;
    border-left: 2px solid var(--ink); border-right: 2px solid var(--ink); padding: .2em .5em; }
  .mat span { text-align: right; }
  .mat-row { display: flex; align-items: center; gap: .6em; flex-wrap: wrap; margin: .4em 0; }
  .mat-label { font-size: .84rem; color: var(--muted); min-width: 11em; }
  .mat-S span { color: var(--verdict-converge-text); }
  .mat-A span { color: var(--wichi); }
  .warn-box { background: var(--verdict-escape-soft); color: var(--verdict-escape-text);
    border-radius: 6px; padding: .6em .9em; font-size: .86rem; margin-top: .6rem; }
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
  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block; touch-action: none; }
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

  document.querySelectorAll('.tab-btn').forEach(function (btn) {
    btn.addEventListener('click', function () {
      document.querySelectorAll('.tab-btn').forEach(function (b) { b.classList.remove('active'); });
      document.querySelectorAll('.tab-panel').forEach(function (p) { p.classList.remove('active'); });
      btn.classList.add('active');
      document.getElementById('panel-' + btn.dataset.tab).classList.add('active');
    });
  });

  var vSlider = document.getElementById('v-slider');
  var vVal = document.getElementById('v-val');
  var gSlider = document.getElementById('gamma-slider');
  var gVal = document.getElementById('gamma-val');
  var noiseBox = document.getElementById('noise-box');
  var runBtn = document.getElementById('run-btn');
  var canvas = document.getElementById('canvas');
  var ctx = canvas.getContext('2d');
  if (!ctx) return;

  var C0 = 0; // curve intercept: u(v) = C0 + gamma*v
  var running = false, timer = null;
  var t, s, history, persona, meta;
  var presetButtons = document.querySelectorAll('.preset');

  function gamma() { return parseFloat(gSlider.value); }
  function v() { return parseFloat(vSlider.value); }
  function uOf(vv) { return C0 + gamma() * vv; }

  function verdictFor(g) {
    if (g < 0.98) return {cls: 'converge', text: 'Zenón — la brecha se cierra, la persona alcanza la meta.'};
    if (g <= 1.02) return {cls: 'cycle', text: 'Cinta — brecha constante: cautivo, nunca alcanza ni pierde terreno.'};
    return {cls: 'escape', text: 'Reina Roja — la brecha crece sin cota pese al esfuerzo pleno.'};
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
    ctx.strokeStyle = cssVar('--ochre');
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
    ctx.fillStyle = cssVar('--accent');
    ctx.beginPath(); ctx.arc(px, laneY, 8, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = cssVar('--wichi');
    ctx.beginPath(); ctx.arc(mx, laneY, 8, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = cssVar('--muted');
    ctx.font = '12px sans-serif';
    ctx.fillText('persona', px - 20, laneY + 25);
    ctx.fillText('meta', mx - 12, laneY + 25);

    // verdict banner drawn as DOM below, not canvas
  }

  var lastFrame = 0;
  function loop(now) {
    if (!running) return;
    if (document.visibilityState === 'hidden') { timer = requestAnimationFrame(loop); return; }
    if (now - lastFrame < 40) { timer = requestAnimationFrame(loop); return; }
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
  vSlider.addEventListener('input', updateReadout);
  gSlider.addEventListener('input', function () {
    presetButtons.forEach(function (b) { b.classList.remove('active'); });
    updateReadout();
  });
  presetButtons.forEach(function (btn) {
    btn.addEventListener('click', function () {
      gSlider.value = btn.dataset.gamma;
      presetButtons.forEach(function (b) { b.classList.remove('active'); });
      btn.classList.add('active');
      updateReadout();
    });
  });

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
      '<div class="verdict ' + vd.cls + '" aria-live="polite">' + vd.text + '</div>';
  });

  reset();
})();
"""

VEC_JS = r"""
(function () {
  "use strict";
  function cssVar(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }
  var canvas = document.getElementById('vec-canvas');
  var ctx = canvas.getContext('2d');
  if (!ctx) return;

  var ids = ['m11', 'm12', 'm21', 'm22', 'k-slider', 'v0x', 'v0y', 'v2x', 'v2y'];
  var els = {};
  ids.forEach(function (id) { els[id] = document.getElementById(id); });

  function M() { return [parseFloat(els.m11.value), parseFloat(els.m12.value), parseFloat(els.m21.value), parseFloat(els.m22.value)]; }
  function k() { return parseFloat(els['k-slider'].value); }
  function v0() { return [parseFloat(els.v0x.value), parseFloat(els.v0y.value)]; }
  function v2() { return [parseFloat(els.v2x.value), parseFloat(els.v2y.value)]; }

  // u(v) = M*v + k*(v1^2 - v2^2, 2*v1*v2)
  function uOf(v) {
    var m = M(), kk = k();
    var v1 = v[0], v2c = v[1];
    return [
      m[0] * v1 + m[1] * v2c + kk * (v1 * v1 - v2c * v2c),
      m[2] * v1 + m[3] * v2c + kk * (2 * v1 * v2c)
    ];
  }

  // exact analytic Jacobian at v
  function gammaTrue(v) {
    var m = M(), kk = k();
    var v1 = v[0], v2c = v[1];
    return [
      m[0] + 2 * kk * v1, m[1] - 2 * kk * v2c,
      m[2] + 2 * kk * v2c, m[3] + 2 * kk * v1
    ];
  }

  function matHTML(mat, cls, labels) {
    labels = labels || ['', '', '', ''];
    return '<div class="mat ' + (cls || '') + '">' +
      '<span>' + mat[0].toFixed(2) + labels[0] + '</span><span>' + mat[1].toFixed(2) + labels[1] + '</span>' +
      '<span>' + mat[2].toFixed(2) + labels[2] + '</span><span>' + mat[3].toFixed(2) + labels[3] + '</span>' +
      '</div>';
  }

  function matVecMul(mat, v) {
    return [mat[0] * v[0] + mat[1] * v[1], mat[2] * v[0] + mat[3] * v[1]];
  }

  function vecText(v) {
    return '(' + v[0].toFixed(3) + ', ' + v[1].toFixed(3) + ')';
  }

  function splitSA(mat) {
    var b = mat[1], c = mat[2];
    var S = [mat[0], (b + c) / 2, (b + c) / 2, mat[3]];
    var A = [0, (b - c) / 2, -(b - c) / 2, 0];
    return {S: S, A: A};
  }

  // path-averaged Jacobian from v0 to v2c via numeric quadrature (Simpson, 20 intervals)
  function gammaBar(a, b) {
    var n = 20, sum = [0, 0, 0, 0];
    for (var i = 0; i <= n; i++) {
      var t = i / n;
      var pt = [a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])];
      var g = gammaTrue(pt);
      var w = (i === 0 || i === n) ? 1 : (i % 2 === 1 ? 4 : 2);
      for (var j = 0; j < 4; j++) sum[j] += w * g[j];
    }
    var h = 1 / n / 3;
    return sum.map(function (s) { return s * h; });
  }

  function toPx(v, w, h, scale) {
    return [w / 2 + v[0] * scale, h / 2 - v[1] * scale];
  }

  function draw() {
    var w = canvas.width, h = canvas.height, scale = 110;
    ctx.fillStyle = cssVar('--code-bg');
    ctx.fillRect(0, 0, w, h);
    ctx.strokeStyle = cssVar('--rule');
    ctx.beginPath(); ctx.moveTo(0, h / 2); ctx.lineTo(w, h / 2);
    ctx.moveTo(w / 2, 0); ctx.lineTo(w / 2, h); ctx.stroke();

    // quiver field of u(v) sampled on a grid
    ctx.strokeStyle = cssVar('--muted');
    for (var gx = -1.5; gx <= 1.5; gx += 0.3) {
      for (var gy = -1.5; gy <= 1.5; gy += 0.3) {
        var p = toPx([gx, gy], w, h, scale);
        var uu = uOf([gx, gy]);
        var arrowScale = 0.12;
        var tip = toPx([gx + uu[0] * arrowScale, gy + uu[1] * arrowScale], w, h, scale);
        ctx.beginPath(); ctx.moveTo(p[0], p[1]); ctx.lineTo(tip[0], tip[1]); ctx.stroke();
      }
    }

    var a = v0(), b = v2();
    var pa = toPx(a, w, h, scale), pb = toPx(b, w, h, scale);
    ctx.strokeStyle = cssVar('--ochre');
    ctx.setLineDash([4, 4]);
    ctx.beginPath(); ctx.moveTo(pa[0], pa[1]); ctx.lineTo(pb[0], pb[1]); ctx.stroke();
    ctx.setLineDash([]);

    ctx.fillStyle = cssVar('--accent');
    ctx.beginPath(); ctx.arc(pa[0], pa[1], 7, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = cssVar('--wichi');
    ctx.beginPath(); ctx.arc(pb[0], pb[1], 7, 0, Math.PI * 2); ctx.fill();
  }

  ids.forEach(function (id) { els[id].addEventListener('input', function () {
    document.getElementById('k-val').textContent = 'k=' + k().toFixed(2);
    draw();
  }); });

  document.getElementById('axis-probe-btn').addEventListener('click', function () {
    var a = v0(), d = 0.001;
    var col1 = uOf([a[0] + d, a[1]]).map(function (x, i) { return (x - uOf(a)[i]) / d; });
    var col2 = uOf([a[0], a[1] + d]).map(function (x, i) { return (x - uOf(a)[i]) / d; });
    var gammaHat = [col1[0], col2[0], col1[1], col2[1]];
    var gammaExact = gammaTrue(a);
    var sa = splitSA(gammaHat);
    var out = document.getElementById('axis-out');
    out.innerHTML =
      '<div class="mat-row"><span class="mat-label">Γ̂(v₀) — dos sondeos infinitesimales:</span>' + matHTML(gammaHat) + '</div>' +
      '<div class="mat-row"><span class="mat-label">Γ(v₀) analítico (para comparar):</span>' + matHTML(gammaExact) + '</div>' +
      '<p class="note">Coinciden a precisión numérica — el sondeo eje por eje reconstruye el Jacobiano exacto en v₀, sin promediar (parte (b) del Principio).</p>' +
      '<div class="mat-row"><span class="mat-label">S (contrae/expande, simétrica):</span>' + matHTML(sa.S, 'mat-S') + '</div>' +
      '<div class="mat-row"><span class="mat-label">A (rota, antisimétrica):</span>' + matHTML(sa.A, 'mat-A') + '</div>';
  });

  document.getElementById('pair-probe-btn').addEventListener('click', function () {
    var a = v0(), b = v2();
    var dv = [b[0] - a[0], b[1] - a[1]];
    var du = [uOf(b)[0] - uOf(a)[0], uOf(b)[1] - uOf(a)[1]];
    var gBar = gammaBar(a, b);
    var check = matVecMul(gBar, dv);
    // an alternate matrix that reproduces the SAME measurement: add p (x) n with n·dv = 0
    var n = [-dv[1], dv[0]];
    var p = [1, 1];
    var alt = [gBar[0] + p[0] * n[0], gBar[1] + p[0] * n[1], gBar[2] + p[1] * n[0], gBar[3] + p[1] * n[1]];
    var checkAlt = matVecMul(alt, dv);
    var out = document.getElementById('pair-out');
    out.innerHTML =
      '<p class="note">Δv = v₂-v₀ = ' + vecText(dv) + ' · Δu = u(v₂)-u(v₀) = ' + vecText(du) + '</p>' +
      '<div class="mat-row"><span class="mat-label">Γ̄ promedio (por cuadratura, correcto):</span>' + matHTML(gBar) + '</div>' +
      '<p class="note">Γ̄·Δv = ' + vecText(check) + ' — coincide con Δu: la identidad vale exacta.</p>' +
      '<div class="mat-row"><span class="mat-label">Γ\' alternativo, mismo par:</span>' + matHTML(alt) + '</div>' +
      '<p class="note">Γ\'·Δv = ' + vecText(checkAlt) + ' — también reproduce Δu exacto. Un único par no distingue Γ̄ de Γ\': hacen falta n=2 sondeos independientes (pestaña de arriba), no uno.</p>' +
      '<div class="warn-box">Un solo par (v₀,v₂) fuera de eje da <em>una</em> ecuación vectorial (2 números) para <em>cuatro</em> incógnitas de Γ̄ — está subdeterminado por construcción, no por mala suerte de esta elección de v₀,v₂.</div>';
  });

  document.getElementById('k-val').textContent = 'k=' + k().toFixed(2);
  draw();
})();
"""

LAB_BODY = r"""
  <h1>Laboratorio de persecución</h1>
  <div class="tabs">
    <button class="tab-btn active" data-tab="escalar">Escalar ([[ref:3680067f-018e-4eb9-9463-2700e93dbe6d]], [[ref:b207168f-0c50-49be-9ff5-405ed65f722b]])</button>
    <button class="tab-btn" data-tab="vectorial">Vectorial ([[ref:c619d486-e34b-46c7-a0f2-6c39104510a3]], [[ref:4b07ec5c-e9ee-4b60-aea4-33aa18e942ca]])</button>
  </div>

  <div class="tab-panel active" id="panel-escalar">
  <p class="eli5">Perseguís algo que se aleja: a veces lo alcanzás, a veces empatan para
  siempre, y a veces —por más que corras— se aleja cada vez más rápido. Este laboratorio
  te deja sentir la diferencia entre las tres.</p>
  <p class="sub">Libertad-de-meta ([[ref:3680067f-018e-4eb9-9463-2700e93dbe6d]], [[ref:d3826d50-5363-4b67-8da6-008ff5eee5ce]] y [[ref:ecba2324-fd38-45c6-b2a8-36f6a53ed2d0]], [[ref:35364ed1-13ac-413e-abb4-b55e4dc26f5a]], [[ref:b207168f-0c50-49be-9ff5-405ed65f722b]], Figura 1).
  La persona invierte esfuerzo <var>v</var>; el entorno reacciona con una curva
  <var>u(v) = c + γv</var>. A un único nivel de esfuerzo, Zenón, cinta y Reina Roja
  <em>se sienten idénticos</em> — sólo variar el esfuerzo y medir la respuesta
  (el sondeo de la [[ref:b207168f-0c50-49be-9ff5-405ed65f722b]]) revela γ.</p>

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
        <button class="preset" data-gamma="0.5">Zenón (γ<1) · cierra</button>
        <button class="preset" data-gamma="1">Cinta (γ=1) · cautivo</button>
        <button class="preset" data-gamma="1.5">Reina Roja (γ>1) · escapa</button>
        <button class="preset" data-gamma="-0.5">Ayuda (γ<0) · el entorno cede</button>
      </div>
      <canvas id="canvas" width="900" height="360" role="img" aria-label="Gráfico de brecha s(t): trayectoria temporal de la libertad común bajo presets Zenón, cinta, reina roja y ayuda"></canvas>
      <div class="readout">
        <div>brecha s(t) <b id="ro-s">—</b></div>
        <div>ds/dt actual <b id="ro-dsdt">—</b></div>
        <div>u(v) <b id="ro-uv">—</b></div>
        <div>t <b id="ro-t">—</b></div>
      </div>
      <p class="note">La curva superior del gráfico es la brecha s(t) en el tiempo; la
      franja inferior anima al perseguidor (persona, <span style="color:var(--accent)">●</span>)
      contra la meta (<span style="color:var(--wichi)">●</span>) sobre una recta.</p>
    </div>

    <div class="card">
      <div class="controls">
        <button class="act" id="sondear-btn">Probar empujando distinto</button>
        <span class="note" style="margin:0">corre a v y a v+Δv, mide Δ(ds/dt)/Δv ([[ref:b207168f-0c50-49be-9ff5-405ed65f722b]])</span>
      </div>
      <div id="sondeo-out"></div>
    </div>
  </div>

  <p class="sub">Esto es lo que sentís cuando perseguís algo que se mueve: a un solo ritmo de
  esfuerzo, alcanzar, empatar y perder terreno para siempre se sienten exactamente igual — hace
  falta empujar distinto para notar la diferencia, en la vida como en este laboratorio.</p>
  </div>

  <div class="tab-panel" id="panel-vectorial">
  <p class="eli5">Acá el esfuerzo no es un solo número: empujás en dos direcciones a la vez, y
  el mundo puede responder distinto según hacia dónde empujás — y esa respuesta puede cambiar
  según dónde estés parado. Con un solo empujón no alcanza para saber cómo reacciona el mundo;
  con dos empujones bien elegidos, sí.</p>
  <p class="sub">Caso vectorial ([[ref:c619d486-e34b-46c7-a0f2-6c39104510a3]], [[ref:4b07ec5c-e9ee-4b60-aea4-33aa18e942ca]]). El acoplamiento escalar
  <var>γ=u'(v)</var> generaliza a un Jacobiano <var>Γ(v)=Du(v)∈ℝ<sup>2×2</sup></var> que ya
  no es un número sino una matriz — y que, si <var>u</var> no es lineal, cambia de punto a
  punto. <strong>Sondear eje por eje</strong> en un punto <var>v₀</var> (mover sólo la
  primera coordenada, después sólo la segunda) reconstruye <var>Γ(v₀)</var> exacto, columna
  por columna — dos sondeos, sin promediar (parte (b) del Principio). <strong>Sondear con un
  solo par</strong> fuera de eje, en cambio, sólo entrega el Jacobiano <em>promediado a lo
  largo del segmento</em>, <var>Γ̄</var> — una identidad exacta, pero una sola ecuación
  vectorial con cuatro incógnitas: no alcanza para determinar la matriz completa (parte (c)
  del Principio). Reconstruido <var>Γ</var>, se muestra su partición <var>Γ=S+A</var> —parte
  simétrica (contrae/expande, sin girar) y antisimétrica (rota, sin cambiar tamaño)— la misma
  dicotomía que gobierna el juego de reglas, aplicada acá al esfuerzo.</p>

  <div class="grid">
    <div class="card">
      <div class="controls">
        <span class="mat-label">Γ verdadero (M) — parte lineal:</span>
        <label>m₁₁ <input type="range" id="m11" min="-2" max="2" step="0.1" value="0.6"></label>
        <label>m₁₂ <input type="range" id="m12" min="-2" max="2" step="0.1" value="-0.9"></label>
        <label>m₂₁ <input type="range" id="m21" min="-2" max="2" step="0.1" value="0.3"></label>
        <label>m₂₂ <input type="range" id="m22" min="-2" max="2" step="0.1" value="0.6"></label>
      </div>
      <div class="controls">
        <label>curvatura k (0 = Γ constante) <input type="range" id="k-slider" min="0" max="1" step="0.05" value="0.4"></label>
        <span id="k-val" class="note" style="margin:0"></span>
      </div>
      <div class="controls">
        <label>v₀ = (probe eje-por-eje) <input type="range" id="v0x" min="-1.5" max="1.5" step="0.05" value="0.4">
          <input type="range" id="v0y" min="-1.5" max="1.5" step="0.05" value="0.2"></label>
      </div>
      <div class="controls">
        <label>v₂ = (segundo punto, par general) <input type="range" id="v2x" min="-1.5" max="1.5" step="0.05" value="1.1">
          <input type="range" id="v2y" min="-1.5" max="1.5" step="0.05" value="-0.7"></label>
      </div>
      <canvas id="vec-canvas" width="560" height="420" role="img" aria-label="Campo vectorial u(v) en la grilla, con los dos puntos v₀ y v₂ sobre el plano de esfuerzo"></canvas>
      <p class="note">Campo <var>u(v)</var> muestreado en grilla (flechas), <var>v₀</var>
      (<span style="color:var(--accent)">●</span>) y <var>v₂</var>
      (<span style="color:var(--wichi)">●</span>) sobre el plano de esfuerzo.</p>
    </div>

    <div class="card">
      <div class="controls">
        <button class="act" id="axis-probe-btn">Sondear eje por eje en v₀</button>
      </div>
      <div id="axis-out"></div>

      <div class="controls" style="margin-top:1rem">
        <button class="act secondary" id="pair-probe-btn">Sondear con el par (v₀, v₂)</button>
      </div>
      <div id="pair-out"></div>
    </div>
  </div>

  <p class="sub">La versión escalar de este mismo sondeo (pestaña anterior) es exacta con
  cualquier par de niveles porque ahí sólo hay una dirección posible. En dos dimensiones,
  la dirección importa: el mismo par de sondeos que alcanza en un eje deja de alcanzar
  apenas se sale de él. · v4</p>
  </div>
"""


def render() -> str:
    slug = "meta-lab"
    return template_base.render_lab_page(
        title="Laboratorio de persecución — libertad-de-meta",

        description="Laboratorio de persecución: la libertad de meta como fuga al infinito en el juego acoplado.",        body_html=LAB_BODY,
        slug=slug,
        head_css=LAB_CSS,
        body_js=f"<script>{LAB_JS}</script><script>{VEC_JS}</script>",
    )


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render(), encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())