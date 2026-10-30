#!/usr/bin/env python3
"""Write artifacts/web/continuacion-lab.html — libertad-de-continuación ([[ref:05638003-1e15-4d0b-a1c2-74ceb340a599]]–[[ref:196f61aa-1cae-4a97-b660-5b160800d6ec]]).

Modelo 3 de reviews/NETLOGO_MODELS_PLAN.md. Dos pestañas:

  (a) Autovector: E 2x2 editable, una nube de vectores iterada por E, con las
      autodirecciones superpuestas — [[ref:a63e28d0-0f17-4805-8dc2-1264b499e795]]'s |lambda|<1 absorbe /
      |lambda|=1 preserva / |lambda|>1 amplifica, seen directly as the point
      cloud contracting, holding shape, or blowing up.
  (b) Bilateral ([[ref:35871d6b-82cf-4460-9e81-e050cfc4eb51]]): a=1, slider gamma in [-2,2], animates
      (v_t, u_t) under v_{t+1}=u_t+v0, u_{t+1}=gamma*v_t+u0 and reads off the
      six destinies of the paper's table verbatim (oscilación creciente,
      rotación neutra periodo 4, oscilación amortiguada, contrae monótona,
      contrae, expansión) — including gamma<-1 escaping despite "helping".

Pure vanilla JS/canvas, self-contained, same theme/tab scaffolding as
build_ac_lab.py.

Usage:
    python analysis/build_continuacion_lab.py
"""

from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "continuacion-lab.html"

LAB_CSS = r"""
  body { padding: 1.5rem 1.25rem 4rem; }
  .wrap { max-width: 1000px; margin: 0 auto; }
  h1 { font-family: var(--font-display); font-size: 1.5rem; margin: 0 0 .2em; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 74ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 74ch; }
  .tabs { display: flex; gap: .5rem; margin-bottom: 1rem; }
  .tabs button { padding: .5em 1em; border-radius: 8px 8px 0 0; border: 1px solid var(--rule);
    border-bottom: none; background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .9rem; }
  .tabs button.active { background: var(--panel); color: var(--ink); font-weight: 600; }
  .panel { display: none; border: 1px solid var(--rule); border-radius: 0 8px 8px 8px;
    background: var(--panel); padding: 1.2rem; }
  .panel.active { display: block; }
  .controls { display: flex; flex-wrap: wrap; gap: .7rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=range] { width: 9em; }
  input[type=number] { width: 4.2em; padding: .3em .4em; border-radius: 6px; border: 1px solid var(--rule);
    background: var(--bg); color: var(--ink); }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent);
    color: #fff; cursor: pointer; font-size: .88rem; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  button.act:hover { opacity: .88; }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg);
    color: var(--ink); cursor: pointer; font-size: .82rem; }
  .preset:hover { background: var(--accent-soft); }
  .solo-tabs { display: flex; gap: .5rem; margin-top: .6rem; }
  .solo-btn { padding: .4em .8em; border-radius: 6px; border: 1px solid var(--rule); background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .85rem; }
  .solo-btn.active { background: var(--panel); color: var(--ink); }
  canvas { width: 100%; max-width: 560px; border: 1px solid var(--rule); border-radius: 6px;
    background: var(--code-bg); touch-action: none; display: block; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .6rem; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(9.5em,1fr)); gap: .6rem; margin-top: .8rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.05rem; }
  table.cor1 { border-collapse: collapse; width: 100%; font-size: .84rem; margin-top: .8rem; }
  table.cor1 th, table.cor1 td { border: 1px solid var(--rule); padding: .4em .6em; text-align: left; }
  table.cor1 tr.hit { background: var(--accent-soft); font-weight: 600; }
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

  // Tab switching
  document.querySelectorAll('.tab-btn').forEach(function (btn) {
    btn.addEventListener('click', function () {
      document.querySelectorAll('.tab-btn').forEach(function (b) { b.classList.remove('active'); });
      document.querySelectorAll('.panel').forEach(function (p) { p.classList.remove('active'); });
      btn.classList.add('active');
      document.getElementById('panel-' + btn.dataset.tab).classList.add('active');
    });
  });

  // --- pestaña Autovector ---
  var e11 = document.getElementById('e11'), e12 = document.getElementById('e12');
  var e21 = document.getElementById('e21'), e22 = document.getElementById('e22');
  var runBtn = document.getElementById('ev-run'), resetBtn = document.getElementById('ev-reset');
  var canvas = document.getElementById('ev-canvas'), ctx = canvas.getContext('2d');
  if (!ctx) return;
  var evPoints, running = false, timer = null, stepCount = 0;
  var eigenReadout = document.getElementById('ev-eigen'), regimeReadout = document.getElementById('ev-regime');

  function resetEv() {
    evPoints = [];
    for (var i = 0; i < 120; i++) evPoints.push([(Math.random() - 0.5) * 6, (Math.random() - 0.5) * 6]);
    stepCount = 0;
    drawEv();
    updateEvReadout();
  }

  function E() { return [[parseFloat(e11.value), parseFloat(e12.value)], [parseFloat(e21.value), parseFloat(e22.value)]]; }
  function det(m) { return m[0][0]*m[1][1] - m[0][1]*m[1][0]; }
  function trace(m) { return m[0][0] + m[1][1]; }
  function eigenvals(m) {
    var t = trace(m), d = det(m), disc = t*t - 4*d;
    if (disc >= 0) { var sd = Math.sqrt(disc); return [(t+sd)/2, (t-sd)/2]; }
    else { var sd = Math.sqrt(-disc); return [{re: t/2, im: sd/2}, {re: t/2, im: -sd/2}]; }
  }
  function eigenvecs(m, ev) {
    // approximate: return two directions for real eigenvalues, or rotation for complex
    var t = trace(m), d = det(m), disc = t*t - 4*d;
    var out = [];
    if (disc >= 0) {
      var sd = Math.sqrt(disc);
      var l1 = (t+sd)/2, l2 = (t-sd)/2;
      out.push([m[0][1] || (l1 - m[0][0]), l2 - m[1][1]]);
      out.push([m[0][1] || (l2 - m[0][0]), l1 - m[1][1]]);
    } else {
      out.push([1, 0]); out.push([0, 1]);
    }
    return out;
  }

  function stepEv() {
    var m = E();
    var next = [];
    for (var i = 0; i < evPoints.length; i++) {
      var x = evPoints[i][0], y = evPoints[i][1];
      next.push([m[0][0]*x + m[0][1]*y, m[1][0]*x + m[1][1]*y]);
    }
    evPoints = next;
    stepCount++;
    drawEv();
    updateEvReadout();
  }

  function updateEvReadout() {
    var m = E();
    var ev = eigenvals(m);
    var mod1 = Array.isArray(ev[0]) ? Math.sqrt(ev[0].re*ev[0].re + ev[0].im*ev[0].im) : Math.abs(ev[0]);
    var mod2 = Array.isArray(ev[1]) ? Math.sqrt(ev[1].re*ev[1].re + ev[1].im*ev[1].im) : Math.abs(ev[1]);
    var r = Math.max(mod1, mod2);
    eigenReadout.textContent = 'λ₁, λ₂: ' + (Array.isArray(ev[0]) ? (ev[0].re.toFixed(2) + '±' + ev[0].im.toFixed(2) + 'i') : ev[0].toFixed(2)) +
      ', ' + (Array.isArray(ev[1]) ? (ev[1].re.toFixed(2) + '±' + ev[1].im.toFixed(2) + 'i') : ev[1].toFixed(2));
    if (r < 0.95) regimeReadout.textContent = 'Régimen: absorción (|λ|<1) — la nube colapsa al origen.';
    else if (r <= 1.05) regimeReadout.textContent = 'Régimen: preservación (|λ|≈1) — la nube mantiene forma/rotación.';
    else regimeReadout.textContent = 'Régimen: amplificación (|λ|>1) — la nube explota.';
  }

  function drawEv() {
    var w = canvas.width, h = canvas.height;
    ctx.fillStyle = cssVar('--code-bg'); ctx.fillRect(0, 0, w, h);
    ctx.strokeStyle = cssVar('--rule');
    ctx.strokeRect(0, 0, w, h);
    var scale = Math.min(w, h) * 0.4, cx = w/2, cy = h/2;
    ctx.strokeStyle = cssVar('--muted');
    ctx.beginPath(); ctx.moveTo(cx, 0); ctx.lineTo(cx, h); ctx.moveTo(0, cy); ctx.lineTo(w, cy); ctx.stroke();
    // eigenvectors
    var m = E(), disc = trace(m)*trace(m) - 4*det(m);
    if (disc >= 0) {
      var evs = eigenvecs(m, eigenvals(m));
      ctx.strokeStyle = cssVar('--ochre');
      ctx.lineWidth = 2;
      evs.forEach(function (v) {
        var nx = v[0], ny = v[1], n = Math.hypot(nx, ny);
        if (n > 1e-6) { nx /= n; ny /= n; }
        ctx.beginPath(); ctx.moveTo(cx, cy); ctx.lineTo(cx + nx * scale * 1.2, cy - ny * scale * 1.2); ctx.stroke();
      });
      ctx.lineWidth = 1;
    }
    // points
    evPoints.forEach(function (p) {
      ctx.fillStyle = cssVar('--accent');
      ctx.beginPath(); ctx.arc(cx + p[0]*scale, cy - p[1]*scale, 2, 0, Math.PI*2); ctx.fill();
    });
    drawMini();
  }

  // Mini p → L_E·p — toddler-readable: two arrows, same origin
  var miniCanvas = document.getElementById('mini-pq');
  var miniCtx = miniCanvas ? miniCanvas.getContext('2d') : null;
  function drawMini() {
    if (!miniCtx || !miniCanvas) return;
    var w = miniCanvas.width, h = miniCanvas.height;
    miniCtx.fillStyle = cssVar('--code-bg'); miniCtx.fillRect(0, 0, w, h);
    miniCtx.strokeStyle = cssVar('--rule'); miniCtx.strokeRect(0, 0, w, h);
    var cx = w * 0.25, cy = h/2;
    var cx2 = w * 0.75;
    // Fixed p for demo: unit vector 45°
    var px = 0.7, py = 0.7;
    var m = E();
    var qx = m[0][0]*px + m[0][1]*py;
    var qy = m[1][0]*px + m[1][1]*py;
    var sc = 38;
    // p arrow (rust)
    miniCtx.strokeStyle = cssVar('--accent'); miniCtx.lineWidth = 3;
    miniCtx.beginPath(); miniCtx.moveTo(cx, cy); miniCtx.lineTo(cx + px*sc, cy - py*sc); miniCtx.stroke();
    miniCtx.fillStyle = cssVar('--accent'); miniCtx.beginPath(); miniCtx.arc(cx + px*sc, cy - py*sc, 4, 0, Math.PI*2); miniCtx.fill();
    miniCtx.fillStyle = cssVar('--ink'); miniCtx.font = '11px sans-serif'; miniCtx.fillText('p', cx + px*sc + 6, cy - py*sc - 6);
    // q arrow (wichi)
    miniCtx.strokeStyle = cssVar('--wichi'); miniCtx.lineWidth = 3;
    miniCtx.beginPath(); miniCtx.moveTo(cx2, cy); miniCtx.lineTo(cx2 + qx*sc, cy - qy*sc); miniCtx.stroke();
    miniCtx.fillStyle = cssVar('--wichi'); miniCtx.beginPath(); miniCtx.arc(cx2 + qx*sc, cy - qy*sc, 4, 0, Math.PI*2); miniCtx.fill();
    miniCtx.fillStyle = cssVar('--ink'); miniCtx.fillText('L_E·p', cx2 + qx*sc + 6, cy - qy*sc - 6);
    // scale readout
    var lam = Math.hypot(qx,qy) / Math.hypot(px,py);
    var ang = Math.atan2(py,px) - Math.atan2(qy,qx);
    var deg = Math.abs(ang * 180 / Math.PI);
    var ml = document.getElementById('mini-lam');
    var md = document.getElementById('mini-dir');
    if (ml) ml.textContent = lam.toFixed(2) + (lam < 0.95 ? ' — se achica' : lam <= 1.05 ? ' — igual' : ' — se agranda');
    if (md) md.textContent = deg < 12 ? 'misma dirección' : deg > 35 ? 'gira' : 'casi misma dirección';
  }

  var lastFrame = 0;
  function loopEv(now) {
    if (!running) return;
    if (document.visibilityState === 'hidden') { timer = requestAnimationFrame(loopEv); return; }
    if (now - lastFrame < 220) { timer = requestAnimationFrame(loopEv); return; }
    lastFrame = now;
    stepEv();
    timer = requestAnimationFrame(loopEv);
  }

  runBtn.addEventListener('click', function () {
    if (reducedMotion) { stepEv(); return; }
    running = !running; runBtn.textContent = running ? 'Pausar' : 'Correr';
    if (running) { lastFrame = 0; loopEv(); } else if (timer) { cancelAnimationFrame(timer); timer = null; }
  });
  resetBtn.addEventListener('click', resetEv);
  [e11, e12, e21, e22].forEach(function (el) { el.addEventListener('input', resetEv); });

  // --- pestaña Bilateral ([[ref:35871d6b-82cf-4460-9e81-e050cfc4eb51]]) ---
  var gSlider = document.getElementById('bl-gamma'), gVal = document.getElementById('bl-gamma-val');
  var v0 = document.getElementById('bl-v0'), u0 = document.getElementById('bl-u0');
  var runBtn2 = document.getElementById('bl-run'), resetBtn2 = document.getElementById('bl-reset');
  var canvas2 = document.getElementById('bl-canvas'), ctx2 = canvas2.getContext('2d');
  if (!ctx2) return;
  var v, u, history, running2 = false, timer2 = null;
  var modReadout = document.getElementById('bl-mod'), regimeReadout2 = document.getElementById('bl-regime');

  function resetBl() {
    v = parseFloat(v0.value); u = parseFloat(u0.value);
    history = [[v, u]];
    drawBl();
  }

  function stepBl() {
    var g = parseFloat(gSlider.value);
    var vnext = u + parseFloat(v0.value);
    var unext = g * v + parseFloat(u0.value);
    v = vnext; u = unext;
    history.push([v, u]);
    if (history.length > 400) history.shift();
    drawBl();
  }

  function regimeFor(g) {
    if (g < -1) return 'oscilación creciente: escape';
    if (g === -1) return 'rotación neutra (período 4)';
    if (g < 0) return 'oscilación amortiguada: contrae';
    if (g === 0) return 'contrae, monótona en norma (γ=0: M²=0, converge en dos pasos)';
    if (g < 1) return 'contrae, monótona en norma';
    if (g === 1) return 'filo (sin punto fijo único)';
    return 'expansión: escape';
  }

  function drawBl() {
    var w = canvas2.width, h = canvas2.height;
    ctx2.fillStyle = cssVar('--code-bg'); ctx2.fillRect(0, 0, w, h);
    ctx2.strokeStyle = cssVar('--rule'); ctx2.strokeRect(0, 0, w, h);
    var maxA = 1; history.forEach(function (p) { maxA = Math.max(maxA, Math.abs(p[0]), Math.abs(p[1])); });
    var scale = Math.min(w, h) * 0.4 / maxA;
    var cx = w/2, cy = h/2;
    ctx2.strokeStyle = cssVar('--muted');
    ctx2.beginPath(); ctx2.moveTo(cx, 0); ctx2.lineTo(cx, h); ctx2.moveTo(0, cy); ctx2.lineTo(w, cy); ctx2.stroke();
    ctx2.strokeStyle = cssVar('--ochre'); ctx2.lineWidth = 2;
    ctx2.beginPath();
    history.forEach(function (p, i) {
      var x = cx + p[0] * scale, y = cy - p[1] * scale;
      if (i === 0) ctx2.moveTo(x, y); else ctx2.lineTo(x, y);
    });
    ctx2.stroke();
    ctx2.lineWidth = 1;
    var g = parseFloat(gSlider.value);
    gVal.textContent = 'γ=' + g.toFixed(2);
    modReadout.textContent = Math.sqrt(Math.abs(g)).toFixed(3);
    regimeReadout2.textContent = regimeFor(g);
    document.querySelectorAll('#cor1-table tr[data-lo]').forEach(function (row) {
      var lo = parseFloat(row.dataset.lo), hi = parseFloat(row.dataset.hi);
      row.classList.toggle('hit', g >= lo && g <= hi + 1e-9 && (lo !== hi ? g < hi || Math.abs(g-hi)<1e-9 : Math.abs(g-lo)<0.03));
    });
  }

  function loopBl(now) {
    if (!running2) return;
    if (document.visibilityState === 'hidden') { timer2 = requestAnimationFrame(loopBl); return; }
    if (now - lastFrame < 550) { timer2 = requestAnimationFrame(loopBl); return; }
    lastFrame = now;
    stepBl();
    timer2 = requestAnimationFrame(loopBl);
  }

  runBtn2.addEventListener('click', function (evt) {
    if (reducedMotion) { stepBl(); return; }
    running2 = !running2; evt.target.textContent = running2 ? 'Pausar' : 'Correr';
    if (running2) { lastFrame = 0; loopBl(); } else if (timer2) { cancelAnimationFrame(timer2); timer2 = null; }
  });
  resetBtn2.addEventListener('click', function () {
    running2 = false; runBtn2.textContent = 'Correr';
    if (timer2) { cancelAnimationFrame(timer2); timer2 = null; }
    resetBl();
  });
  // preset buttons set the matrix values
  document.querySelectorAll('.preset').forEach(function(btn){
    btn.addEventListener('click', function() {
      document.getElementById('e11').value = btn.dataset.e11;
      document.getElementById('e12').value = btn.dataset.e12;
      document.getElementById('e21').value = btn.dataset.e21;
      document.getElementById('e22').value = btn.dataset.e22;
    });
  });
  // solo toggle for matrix isolation (Montessori: one difficulty at a time)
  // when a solo button is active, enable its input and disable the other 3
  document.querySelectorAll('.solo-btn').forEach(function(btn){
    btn.addEventListener('click', function(){
      document.querySelectorAll('.solo-btn').forEach(function(b){b.classList.remove('active')});
      this.classList.add('active');
      // disable all 4 inputs
      document.getElementById('e11').disabled=true;
      document.getElementById('e12').disabled=true;
      document.getElementById('e21').disabled=true;
      document.getElementById('e22').disabled=true;
      // enable the one matching data-which
      var w = this.dataset.which;
      if (w) document.getElementById(w).disabled=false;
    });
  });
  gSlider.addEventListener('input', drawBl);
  v0.addEventListener('input', resetBl);
  u0.addEventListener('input', resetBl);
  resetBl();
})();
"""

LAB_BODY = r"""
<h1>Laboratorio de continuación</h1>
<p class="eli5">¿Qué te pasa a "vos" cuando el mundo te empuja? A veces te devuelve
intacto, a veces te apaga poco a poco, y a veces te amplifica hasta romperte. Este
laboratorio muestra los tres destinos, en vivo.</p>
<p class="sub">Libertad-de-continuación ([[ref:05638003-1e15-4d0b-a1c2-74ceb340a599]]–[[ref:196f61aa-1cae-4a97-b660-5b160800d6ec]], [[ref:a63e28d0-0f17-4805-8dc2-1264b499e795]], [[ref:08e54d89-7bb5-4e0b-87e2-66107ff8b84f]] y [[ref:3dcb503c-93d8-4dbb-95cf-871040121ebf]],
[[ref:35871d6b-82cf-4460-9e81-e050cfc4eb51]]). El módulo espectral decide todo: absorción, preservación o amplificación —
y "más ayuda no es más libre" (γ<−1 escapa oscilando pese a que el entorno cede).</p>

<div class="tabs">
  <button class="tab-btn active" data-tab="autovector">Caso L<sub>E</sub> 2×2 (autodirecciones)</button>
  <button class="tab-btn" data-tab="bilateral">Caso bilateral (eje γ, [[ref:35871d6b-82cf-4460-9e81-e050cfc4eb51]])</button>
</div>

<div class="panel active" id="panel-autovector">
  <p class="note">Estos cuatro números son "el mundo": cómo empuja lo tuyo hacia lo tuyo y
  hacia lo del otro, en cada paso. No hace falta entenderlos uno por uno — probá los presets
  de abajo y mirá qué le pasa a la nube de puntos. La tarjetita de abajo te muestra “vos → lo que el mundo te devuelve” con dos flechas.</p>
  <div class="card" style="margin-top:.6rem; background: var(--code-bg);">
    <h3 style="margin:0 0 .4em;font-size:.95rem; font-family:var(--font-display);">Vos → el mundo te devuelve</h3>
    <canvas id="mini-pq" width="320" height="120" role="img" aria-label="Flecha roja sos vos (p), flecha azul es lo que el mundo te devuelve (L_E por p), factor |λ| como escala"></canvas>
    <p class="note" style="margin:.4rem 0 0;">Flecha <span style="color:var(--accent)">roja sos vos (p)</span>, flecha <span style="color:var(--wichi)">azul es L<sub>E</sub>·p</span>: lo que el entorno hace con vos. Si van en misma dirección y miden igual, |λ|=1 — te preserva. Si la azul se achica, te absorbe; si se agranda, te amplifica.</p>
    <div class="readout" style="margin-top:.4rem;"><div>Escala |λ| aprox <b id="mini-lam">—</b></div><div>Dirección <b id="mini-dir">—</b></div></div>
  </div>
  <div class="controls" style="margin-top:.8rem;">
    <label>L<sub>E</sub>[1,1] <input type="number" id="e11" value="0.6" step="0.1" aria-label="L_E fila 1 columna 1"></label>
    <label>L<sub>E</sub>[1,2] <input type="number" id="e12" value="0.2" step="0.1" aria-label="L_E fila 1 columna 2"></label>
    <label>L<sub>E</sub>[2,1] <input type="number" id="e21" value="0.3" step="0.1" aria-label="L_E fila 2 columna 1"></label>
    <label>L<sub>E</sub>[2,2] <input type="number" id="e22" value="0.4" step="0.1" aria-label="L_E fila 2 columna 2"></label>
    <button class="act" id="ev-run">Correr</button>
    <button class="act secondary" id="ev-reset">Reiniciar</button>
  </div>
<div class="controls">
    <span class="note" style="margin:0">Presets:</span>
    <button class="preset" data-e11="0.6" data-e12="0.2" data-e21="0.3" data-e22="0.4">Absorción (|λ|<1)</button>
    <button class="preset" data-e11="0" data-e12="-1" data-e21="1" data-e22="0">Rotación neutra (|λ|=1)</button>
    <div class="solo-tabs" style="display:flex; gap:.5rem; margin-top:.6rem; margin-bottom:0;">
      <button class="solo-btn active" data-which="e11">Absorción</button>
      <button class="solo-btn" data-which="e12">Rotación</button>
    </div>
</div>
  <canvas id="ev-canvas" width="560" height="440" role="img" aria-label="Retrato de fase iterativo de la evolución unidimensional (λ₁ λ₂)</canvas>
  <div class="readout">
    <div>λ₁, λ₂ <b id="ev-eigen">—</b></div>
    <div>régimen <b id="ev-regime">—</b></div>
  </div>
</div>

<div class="panel" id="panel-bilateral">
  <p class="note">[[ref:35871d6b-82cf-4460-9e81-e050cfc4eb51]]: a=1 fijo, γ variable. La tabla del paper dice seis destinos;
  arrastrá γ y mirá cuál se enciende (fila .hit).</p>
  <div class="controls">
    <label>γ <input type="range" id="bl-gamma" min="-2" max="2" step="0.05" value="-0.5"></label>
    <span id="bl-gamma-val" class="note" style="margin:0"></span>
    <label>v₀ <input type="number" id="bl-v0" value="0.3" step="0.1"></label>
    <label>u₀ <input type="number" id="bl-u0" value="0.1" step="0.1"></label>
    <button class="act" id="bl-run">Correr</button>
    <button class="act secondary" id="bl-reset">Reiniciar</button>
  </div>
  <canvas id="bl-canvas" width="560" height="440" role="img" aria-label="Dinámica iterada de la órbita bilateral según γ (corolario 1)"></canvas>
  <div class="readout">
    <div>módulo √|γ| <b id="bl-mod">—</b></div>
    <div>régimen <b id="bl-regime">—</b></div>
  </div>
  <table class="cor1" id="cor1-table">
    <thead>
      <tr><th>γ range</th><th>Destino ([[ref:35871d6b-82cf-4460-9e81-e050cfc4eb51]])</th></tr>
    </thead>
    <tbody>
      <tr data-lo="-2" data-hi="-1.01"><td>γ < −1</td><td>oscilación creciente: escape</td></tr>
      <tr data-lo="-1" data-hi="-1"><td>γ = −1</td><td>rotación neutra (período 4)</td></tr>
      <tr data-lo="-0.99" data-hi="-0.01"><td>−1 < γ < 0</td><td>oscilación amortiguada: contrae</td></tr>
      <tr data-lo="0" data-hi="0.99"><td>0 ≤ γ < 1</td><td>contrae, monótona en norma (γ=0: converge en dos pasos)</td></tr>
      <tr data-lo="1" data-hi="1"><td>γ = 1</td><td>filo (sin punto fijo único)</td></tr>
      <tr data-lo="1.01" data-hi="2"><td>γ > 1</td><td>expansión: escape</td></tr>
    </tbody>
  </table>
</div>

<p class="sub">Esto es lo que sentís cuando algo te sigue empujando: o se apaga, o se mantiene,
o te amplifica hasta romper — y "más ayuda" (γ<−1) no es más libre, es inestabilidad
oscilante que escapa.</p>
"""


def render() -> str:
    slug = "continuacion-lab"
    return template_base.render_lab_page(
        title="Laboratorio de continuación — |λ|, el radio espectral y el eje γ",

        description="Laboratorio de continuación: |λ|, el radio espectral y el eje γ para medir si seguís siendo vos.",        body_html=LAB_BODY,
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