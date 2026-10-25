#!/usr/bin/env python3
"""Write artifacts/web/sc-lab.html — the S/C tricotomy + CA-bridge explorable.

The connective-tissue lab between campo-lab (where S=V·N and C are first
named, [[ref:794b329a-77e5-4c7e-ad97-6d70d7634ea3]]) and meta-lab (which dives straight into the gamma-tricotomy).
Scrollytelling page, six scenes, vanilla JS/canvas, self-contained — same
policy as every other build_*_lab.py.

Sources: [[ref:794b329a-77e5-4c7e-ad97-6d70d7634ea3]] eslogan (S/C=(V·N)/C), [[ref:feebe5cc-d460-4f50-a1c5-6f691d56e042]] and [[ref:35871d6b-82cf-4460-9e81-e050cfc4eb51]] (the
gamma-tricotomy: Zenón/cinta/Reina Roja), [[ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70]] and [[ref:f70f4550-1d54-4342-88d8-60c0ed1937bd]] ("la regla de un
autómata celular es su subjetividad S, su forma es C"), fig_tricotomia.py, fig_ca_regimes.py.

Two widgets are near-verbatim ports (cited inline, not re-derived):
  - Scene 2's gamma-curve canvas + verdictFor() <- build_meta_lab.py
  - Scene 3/4's 1D CA ruleTable()/step() <- build_ac_lab.py's AC1D tab
Scene 4 adds one genuinely new dimension ac-lab.html doesn't have: a
shape/boundary selector (anillo acotado / cinta abierta / ancho grande),
plus a cheap period-detector, worded to respect [[ref:e41510d1-c767-4a21-ad66-8f141ac7209b]] (a bounded CA is
always eventually periodic, so "no periodicity visible in N rows" is not
the same claim as literal unbounded escape).

Usage:
    python analysis/build_sc_lab.py
"""

from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "sc-lab.html"

LAB_CSS = r"""
  body { padding: 1.5rem 1.25rem 4rem; }
  .wrap { max-width: 760px; margin: 0 auto; }
  h1 { font-family: var(--font-display); font-size: 1.6rem; margin: 0 0 .2em; }
  h2 { font-family: var(--font-display); font-size: 1.2rem; margin: 2.4rem 0 .4em; scroll-margin-top: 64px; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 70ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 70ch; }
  section { scroll-margin-top: 64px; margin-bottom: 1.4rem; }
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; }
  .grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; }
  @media (max-width: 640px) { .grid2 { grid-template-columns: 1fr; } }
  .controls { display: flex; flex-wrap: wrap; gap: .6rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=number] { width: 4.5em; padding: .3em .4em; border-radius: 6px; border: 1px solid var(--rule);
    background: var(--bg); color: var(--ink); }
  input[type=range] { width: 100%; max-width: 12em; }
  select { padding: .3em .5em; border-radius: 6px; border: 1px solid var(--rule); background: var(--bg); color: var(--ink); }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent);
    color: #fff; cursor: pointer; font-size: .88rem; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  button.act:hover { opacity: .88; }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg);
    color: var(--ink); cursor: pointer; font-size: .82rem; }
  .preset:hover { background: var(--accent-soft); }
  .preset.active { background: var(--accent); color: #fff; border-color: var(--accent); }
  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; image-rendering: pixelated;
    background: var(--code-bg); display: block; touch-action: none; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .6rem; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(8em,1fr)); gap: .6rem; margin-top: .8rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.05rem; }
  .ratio { font-family: var(--font-display); font-size: 2rem; text-align: center; margin: .6rem 0; }
  .solo-tabs { display: flex; gap: .5rem; margin-top: .6rem; }
  .solo-btn { padding: .4em .8em; border-radius: 6px; border: 1px solid var(--rule); background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .85rem; }
  .solo-btn.active { background: var(--panel); color: var(--ink); }
  .verdict { font-weight: 700; padding: .5em .8em; border-radius: 6px; margin-top: .8rem; font-size: .92rem; }
  .verdict.converge { background: var(--verdict-converge-soft); color: var(--verdict-converge-text); }
  .verdict.cycle { background: var(--verdict-cycle-soft); color: var(--verdict-cycle); }
  .verdict.escape { background: var(--verdict-escape-soft); color: var(--verdict-escape-text); }
  .mini-pair { display: grid; grid-template-columns: 1fr 1fr; gap: .8rem; }
  .mini-pair canvas { height: 140px; }
  a { color: var(--accent); }
  /* scene-progress rail: supplementary wayfinding, not a navigation landmark */
  #scene-rail { position: fixed; right: .6rem; top: 50%; transform: translateY(-50%);
    display: flex; flex-direction: column; gap: .5rem; z-index: 40; }
  #scene-rail a { width: 8px; height: 8px; border-radius: 999px; background: var(--rule); display: block; }
  #scene-rail a.current { background: var(--ink); width: 10px; height: 10px; }
  @media (max-width: 640px) {
    #scene-rail { flex-direction: row; top: 52px; right: auto; left: 50%; transform: translateX(-50%); }
  }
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

  // ---------------- Scene 1: S/C ratio ----------------
  (function () {
    var sSlider = document.getElementById('s-slider'), sNum = document.getElementById('s-num');
    var cSlider = document.getElementById('c-slider'), cNum = document.getElementById('c-num');
    var out = document.getElementById('sc-ratio');
    var soloBtnS = document.getElementById('solo-s');
    var soloBtnC = document.getElementById('solo-c');
    var sFixed = 50, cFixed = 50; // fixed values for solo mode
    function update() {
      var s = parseFloat(sSlider.value);
      var c = parseFloat(cSlider.value);
      // if in S-solo mode, C is fixed; if in C-solo mode, S is fixed
      var sVal = soloBtnS.classList.contains('active') ? sFixed : s;
      var cVal = soloBtnC.classList.contains('active') ? cFixed : c;
      out.textContent = (sVal / cVal).toFixed(2);
    }
    sSlider.addEventListener('input', function () {
      sNum.value = sSlider.value;
      if (!soloBtnC.classList.contains('active')) update();
    });
    cSlider.addEventListener('input', function () {
      cNum.value = cSlider.value;
      if (!soloBtnS.classList.contains('active')) update();
    });
    sNum.addEventListener('input', function () {
      sSlider.value = sNum.value;
      if (!soloBtnC.classList.contains('active')) update();
    });
    cNum.addEventListener('input', function () {
      cSlider.value = cNum.value;
      if (!soloBtnS.classList.contains('active')) update();
    });
    // Solo buttons
    soloBtnS.addEventListener('click', function () {
      document.querySelectorAll('.solo-btn').forEach(function(b){b.classList.remove('active')});
      this.classList.add('active');
      // Hide C input when S solo is active
      cSlider.style.display = 'none';
      cNum.style.display = 'none';
      document.querySelector('#solo-c').parentElement.style.display = 'none';
      update();
    });
    soloBtnC.addEventListener('click', function () {
      document.querySelectorAll('.solo-btn').forEach(function(b){b.classList.remove('active')});
      this.classList.add('active');
      // Show C input when C solo is active
      cSlider.style.display = '';
      cNum.style.display = '';
      document.querySelector('#solo-c').parentElement.style.display = '';
      update();
    });
    // init: show S solo by default
    soloBtnS.classList.add('active');
    cSlider.style.display = 'none';
    cNum.style.display = 'none';
    document.querySelector('#solo-c').parentElement.style.display = 'none';
    update();
  })();

  // ---------------- Scene 2: gamma tricotomy (ported from build_meta_lab.py) ----------------
  (function () {
    var gSlider = document.getElementById('gamma-slider'), gVal = document.getElementById('gamma-val');
    var canvas = document.getElementById('gamma-canvas'), ctx = canvas.getContext('2d');
    if (!ctx) return;
    var verdictOut = document.getElementById('gamma-verdict');
    var presetButtons = document.querySelectorAll('#scene-2 .preset');

    function verdictFor(g) {
      if (g < 0.98) return { cls: 'converge', text: 'Zenón — la brecha se cierra, la persona alcanza la meta.' };
      if (g <= 1.02) return { cls: 'cycle', text: 'Cinta — brecha constante: cautivo, nunca alcanza ni pierde terreno.' };
      return { cls: 'escape', text: 'Reina Roja — la brecha crece sin cota pese al esfuerzo pleno.' };
    }

    function draw() {
      var g = parseFloat(gSlider.value);
      var w = canvas.width, h = canvas.height;
      ctx.fillStyle = cssVar('--code-bg'); ctx.fillRect(0, 0, w, h);
      ctx.strokeStyle = cssVar('--rule'); ctx.strokeRect(10, 10, w - 20, h - 20);
      // diagonal u = v
      ctx.strokeStyle = cssVar('--muted'); ctx.setLineDash([4, 4]);
      ctx.beginPath(); ctx.moveTo(10, h - 10); ctx.lineTo(w - 10, 10); ctx.stroke();
      ctx.setLineDash([]);
      // reaction curve u(v) = c0 + gamma*v, c0 = 0
      ctx.strokeStyle = cssVar('--accent'); ctx.lineWidth = 2;
      ctx.beginPath();
      var vMax = 2;
      for (var i = 0; i <= 100; i++) {
        var vv = (i / 100) * vMax;
        var uu = g * vv;
        var x = 10 + (vv / vMax) * (w - 20);
        var y = (h - 10) - Math.max(0, Math.min(1, uu / vMax)) * (h - 20);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      }
      ctx.stroke();
      ctx.lineWidth = 1;
    }

    function update() {
      var g = parseFloat(gSlider.value);
      gVal.textContent = 'γ=' + g.toFixed(2);
      draw();
      var vd = verdictFor(g);
      verdictOut.innerHTML = '<div class="verdict ' + vd.cls + '">' + vd.text + '</div>';
    }

    gSlider.addEventListener('input', function () {
      presetButtons.forEach(function (b) { b.classList.remove('active'); });
      update();
    });
    presetButtons.forEach(function (btn) {
      btn.addEventListener('click', function () {
        gSlider.value = btn.dataset.gamma;
        presetButtons.forEach(function (b) { b.classList.remove('active'); });
        btn.classList.add('active');
        update();
      });
    });
    update();
  })();

  // ---------------- Scene 3: dual mini CA strips (ported from build_ac_lab.py) ----------------
  (function () {
    function ruleTable(n) {
      var bits = [];
      for (var i = 0; i < 8; i++) bits.push((n >> i) & 1);
      return bits;
    }
    function runStrip(canvasId, rule) {
      var canvas = document.getElementById(canvasId);
      var ctx = canvas.getContext('2d');
      if (!ctx) return false;
      var w = 90, cellPx = Math.max(1, Math.floor(canvas.width / w));
      var rows = Math.floor(canvas.height / cellPx);
      var row = new Uint8Array(w);
      row[Math.floor(w / 2)] = 1;
      var table = ruleTable(rule);
      ctx.fillStyle = cssVar('--code-bg'); ctx.fillRect(0, 0, canvas.width, canvas.height);
      var y = 0;
      function drawRow() {
        ctx.fillStyle = cssVar('--accent');
        for (var i = 0; i < w; i++) if (row[i]) ctx.fillRect(i * cellPx, y * cellPx, cellPx, cellPx);
      }
      drawRow();
      function step() {
        var next = new Uint8Array(w);
        for (var i = 0; i < w; i++) {
          var l = row[(i - 1 + w) % w], c = row[i], r = row[(i + 1) % w];
          next[i] = table[(l << 2) | (c << 1) | r];
        }
        row = next; y++;
        if (y >= rows) return false;
        drawRow();
        return true;
      }
      if (reducedMotion) {
        while (step()) {}
      } else {
        (function loop() { if (step()) setTimeout(loop, 45); })();
      }
    }
    document.getElementById('mini-run').addEventListener('click', function () {
      runStrip('mini-90', 90);
      runStrip('mini-30', 30);
    });
  })();

  // ---------------- Scene 4: sandbox with rule + shape (new) ----------------
  (function () {
    var canvas = document.getElementById('sandbox-canvas'), ctx = canvas.getContext('2d');
    if (!ctx) return;
    var ruleNum = document.getElementById('rule-num'), ruleSlider = document.getElementById('rule-slider');
    var shapeSelect = document.getElementById('shape-select');
    var runBtn = document.getElementById('sandbox-run');
    var verdictOut = document.getElementById('sandbox-verdict');
    var running = false, timer = null;
    var row, y, cellPx, width, history;
    var targetRow = null;

    function ruleTable(n) {
      var bits = [];
      for (var i = 0; i < 8; i++) bits.push((n >> i) & 1);
      return bits;
    }

    function widthFor(shape) { return shape === 'wide' ? 400 : 121; }

    function hashRow(r) {
      var h = 2166136261;
      for (var i = 0; i < r.length; i++) { h ^= r[i]; h = (h * 16777619) >>> 0; }
      return h;
    }

    function reset() {
      var shape = shapeSelect.value;
      width = widthFor(shape);
      cellPx = Math.max(1, Math.floor(canvas.width / width));
      var rows = Math.floor(canvas.height / cellPx);
      row = new Uint8Array(width);
      row[Math.floor(width / 2)] = 1;
      y = 0;
      history = [];
      ctx.fillStyle = cssVar('--code-bg'); ctx.fillRect(0, 0, canvas.width, canvas.height);
      drawRow();
      verdictOut.innerHTML = '';
      updateTargetReadout();
    }

    function updateTargetReadout() {
      var out = document.getElementById('sandbox-target-readout');
      if (!targetRow) { out.textContent = ''; return; }
      if (targetRow.length !== row.length) {
        out.textContent = 'El objetivo fijado es de otro ancho (cambió la forma) — fijá uno nuevo.';
        return;
      }
      var dist = 0;
      for (var i = 0; i < row.length; i++) if (row[i] !== targetRow[i]) dist++;
      out.textContent = 'Distancia a la fila objetivo: ' + dist + ' celdas (Hamming — caso ' +
        'particular de la distancia de Levenshtein cuando ambas filas tienen el mismo ancho; ' +
        '[[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]]).';
    }

    function drawRow() {
      ctx.fillStyle = cssVar('--accent');
      for (var i = 0; i < row.length; i++) if (row[i]) ctx.fillRect(i * cellPx, y * cellPx, cellPx, cellPx);
    }

    function stepRow(shape, table) {
      var w = row.length;
      var next = new Uint8Array(w);
      for (var i = 0; i < w; i++) {
        var l, r;
        if (shape === 'open') {
          l = i === 0 ? 0 : row[i - 1];
          r = i === w - 1 ? 0 : row[i + 1];
        } else {
          l = row[(i - 1 + w) % w];
          r = row[(i + 1) % w];
        }
        var c = row[i];
        next[i] = table[(l << 2) | (c << 1) | r];
      }
      return next;
    }

    function classify() {
      var allZero = true;
      for (var i = 0; i < row.length; i++) if (row[i]) { allZero = false; break; }
      if (allZero) return { cls: 'converge', text: 'Convergente — el tablero llegó a vacío.' };
      var h = hashRow(row);
      var period = -1;
      for (var k = 0; k < history.length; k++) {
        if (history[k] === h) { period = history.length - k; break; }
      }
      if (period > 0) return { cls: 'cycle', text: 'Ciclo — período detectado: ' + period + ' filas.' };
      return { cls: 'escape', text: 'Sin período detectado en las ' + (y + 1) + ' filas visibles (no es escape literal — [[ref:e41510d1-c767-4a21-ad66-8f141ac7209b]]: un tablero acotado siempre termina siendo periódico).' };
    }

    function step() {
      var shape = shapeSelect.value;
      var table = ruleTable(parseInt(ruleNum.value, 10) || 0);
      var rows = Math.floor(canvas.height / cellPx);
      history.push(hashRow(row));
      if (history.length > 60) history.shift();
      row = stepRow(shape, table);
      y++;
      if (y >= rows) {
        running = false; runBtn.textContent = 'Correr';
        var vd = classify();
        verdictOut.innerHTML = '<div class="verdict ' + vd.cls + '">' + vd.text + '</div>';
        updateTargetReadout();
        return;
      }
      drawRow();
      updateTargetReadout();
    }

    function loop() {
      if (!running) return;
      if (document.visibilityState === 'hidden') return;
      step();
      if (running) timer = requestAnimationFrame(function() { setTimeout(loop, 30); });
    }

    runBtn.addEventListener('click', function () {
      running = !running;
      runBtn.textContent = running ? 'Pausar' : 'Correr';
      if (running) {
        if (reducedMotion) {
          while (running) step();
        } else {
          loop();
        }
      } else {
        clearTimeout(timer);
      }
    });
    document.getElementById('sandbox-reset').addEventListener('click', function () {
      running = false; runBtn.textContent = 'Correr'; clearTimeout(timer); reset();
    });
    document.getElementById('sandbox-target-set').addEventListener('click', function () {
      targetRow = row.slice(); updateTargetReadout();
    });
    document.getElementById('sandbox-target-clear').addEventListener('click', function () {
      targetRow = null; updateTargetReadout();
    });
    ruleSlider.addEventListener('input', function () { ruleNum.value = ruleSlider.value; reset(); });
    ruleNum.addEventListener('input', function () {
      var v = Math.max(0, Math.min(255, parseInt(ruleNum.value, 10) || 0));
      ruleNum.value = v; ruleSlider.value = v; reset();
    });
    shapeSelect.addEventListener('change', reset);
    document.querySelectorAll('#scene-4 .preset').forEach(function (btn) {
      btn.addEventListener('click', function () {
        ruleNum.value = btn.dataset.rule; ruleSlider.value = btn.dataset.rule; reset();
      });
    });

    reset();
  })();

  // ---------------- Scene-progress rail ----------------
  (function () {
    var links = document.querySelectorAll('#scene-rail a');
    var sections = Array.prototype.slice.call(document.querySelectorAll('section'));
    if (!('IntersectionObserver' in window) || !sections.length) return;
    var obs = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        var idx = sections.indexOf(entry.target);
        links.forEach(function (a) { a.classList.toggle('current', parseInt(a.dataset.scene, 10) === idx); });
      });
    }, { rootMargin: '-40% 0px -40% 0px' });
    sections.forEach(function (s) { obs.observe(s); });
  })();
})();
"""

LAB_BODY = r"""
<nav id="scene-rail" aria-hidden="true">
  <a href="#scene-0" data-scene="0" title="Introducción" tabindex="-1"></a>
  <a href="#scene-1" data-scene="1" title="S y C" tabindex="-1"></a>
  <a href="#scene-2" data-scene="2" title="Los tres destinos" tabindex="-1"></a>
  <a href="#scene-3" data-scene="3" title="El puente" tabindex="-1"></a>
  <a href="#scene-4" data-scene="4" title="El sandbox" tabindex="-1"></a>
  <a href="#scene-5" data-scene="5" title="Cierre" tabindex="-1"></a>
</nav>

<div class="wrap" tabindex="-1">
  <h1>Laboratorio de S/C — la fracción detrás de las dos libertades</h1>
  <p class="sub">S y C ([[ref:927c002a-30bf-48f6-8ce2-79bf659ecf36]], [[ref:71c3ff50-b662-4b20-a910-4687d21959e8]]) y el puente al autómata celular ([[ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70]],
  [[ref:f70f4550-1d54-4342-88d8-60c0ed1937bd]]). Bajá con scroll: cada escena agrega una pieza.</p>

  <section id="scene-0">
    <p class="eli5">Una fila de casillitas prendidas y apagadas puede perseguir, empatar o escapar — como vos corriendo atrás de una pelota. Esos tres destinos son dos tipos de libertad que vas a ver en la Escena 2.</p>
  </section>

  <section id="scene-1">
    <h2>Escena 1 · ¿Qué es S? ¿Qué es C?</h2>
    <p class="sub">S = V·N: cuántas cosas te importan y cuán enfocada está esa necesidad
    ("subjetividad": los bits, lo que hacés con lo que encontrás). C: lo que el mundo te presenta,
    tal como lo reconocés ("condiciones": los átomos; en un autómata, la forma). El
    eslogan del paper ([[ref:794b329a-77e5-4c7e-ad97-6d70d7634ea3]]): la libertad instantánea es S/C. Todavía no dice qué destino
    te espera — eso viene en la Escena 2.</p>
    <div class="grid2">
      <div class="card">
        <div class="controls">
          <label>S — cuánto querés <input type="range" id="s-slider" min="0" max="100" value="50"></label>
          <input type="number" id="s-num" min="0" max="100" value="50">
        </div>
        <div class="note">V·N: cuánto te importa y cuán enfocado está lo que querés.</div>
      </div>
      <div class="card">
        <div class="controls">
          <label>C — cuánto mundo encaja <input type="range" id="c-slider" min="1" max="100" value="50"></label>
          <input type="number" id="c-num" min="1" max="100" value="50">
        </div>
        <div class="note">Condiciones: cuánto de lo que hay encaja con lo que necesitás; tu S se reparte sobre eso.</div>
      </div>
    </div>
<div class="solo-tabs" style="display:flex; gap:.5rem; margin-top:.6rem;">
      <button class="solo-btn active" id="solo-s">S solo</button>
      <button class="solo-btn" id="solo-c">C solo</button>
    </div>
    <div class="card" style="margin-top:1rem">
      <div class="ratio">S/C = <span id="sc-ratio">1.00</span></div>
      <p class="note" style="text-align:center">Razón S/C con C fijada en 50. Luego podrás ver C solo.</p>
    </div>
</section>

<section id="scene-2">
    <h2>Escena 2 · Los tres destinos</h2>
    <p class="sub">Libertad-de-meta ([[ref:3680067f-018e-4eb9-9463-2700e93dbe6d]], [[ref:ecba2324-fd38-45c6-b2a8-36f6a53ed2d0]], Figura 1). La persona invierte esfuerzo
    <var>v</var>; el entorno reacciona con <var>u(v) = c + γv</var>. Si γ<1, la brecha se
    cierra (Zenón). Si γ=1, queda constante (cinta). Si γ>1, crece sin cota (Reina Roja).
    γ mide cuánto reacciona el otro cuando vos empujás un poco más — no es S ni C directamente,
    es lo que S y C, junto con la forma del tablero, terminan induciendo (Escena 3).</p>
    <div class="card">
      <div class="controls">
        <label>γ — cuánto reacciona el mundo <input type="range" id="gamma-slider" min="-0.5" max="2" step="0.02" value="0.5"></label>
        <span id="gamma-val" class="note" style="margin:0"></span>
      </div>
      <div class="controls">
        <span class="note" style="margin:0">Presets:</span>
        <button class="preset" data-gamma="0.5">Zenón (γ<1)</button>
        <button class="preset" data-gamma="1">Cinta (γ=1)</button>
        <button class="preset" data-gamma="1.5">Reina Roja (γ>1)</button>
      </div>
      <canvas id="gamma-canvas" width="700" height="260" role="img" aria-label="Curva del margen ℒ según γ: Zenón cierra, cinta cautiva, reina roja escapa"></canvas>
      <div id="gamma-verdict"></div>
    </div>
  </section>

  <section id="scene-3">
    <h2>Escena 3 · El puente: un autómata celular es S=regla, C=forma</h2>
    <p class="sub">[[ref:f70f4550-1d54-4342-88d8-60c0ed1937bd]]: "la regla [de un autómata celular] es su subjetividad S = V·N
    ... y su forma es C." La forma son átomos —configuraciones de celdas—; la regla, bits:
    qué hace con cada configuración. Misma forma, distinta regla, distinto destino — mirá dos reglas
    corriendo lado a lado sobre el mismo tablero.</p>
    <div class="mini-pair">
      <div>
        <canvas id="mini-90" width="360" height="140" class="w-full" role="img" aria-label="Autómata celular regla 90, franja fractal sobre un tablero pequeño"></canvas>
        <p class="note" style="text-align:center">Regla 90 · fractal</p>
      </div>
      <div>
        <canvas id="mini-30" width="360" height="140" class="w-full" role="img" aria-label="Autómata celular regla 30, caos acotado sobre un tablero pequeño"></canvas>
        <p class="note" style="text-align:center">Regla 30 · caos-acotado</p>
      </div>
    </div>
    <div class="controls" style="margin-top:.8rem">
      <button class="act secondary" id="mini-run">Correr las dos</button>
    </div>
  </section>

  <section id="scene-4">
    <h2>Escena 4 · El sandbox: elegí regla y forma</h2>
    <p class="sub">Ahora vos elegís S (la regla) y C (la forma del tablero) y ves qué
    destino emerge. Importante ([[ref:e41510d1-c767-4a21-ad66-8f141ac7209b]]): un tablero <em>acotado</em> siempre termina siendo
    periódico — nunca "escapa" en sentido literal. Por eso la lectura de más abajo dice "sin
    período visible en las filas renderizadas", no "escapó para siempre". Más abajo podés
    fijar una fila objetivo y medir la distancia ([[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]]) — y el
    <a href="ac-lab.html">laboratorio de autómatas celulares</a> tiene la misma idea en 2D,
    con un cañón de gliders incluido.</p>
    <div class="card">
      <div class="controls">
        <label>Regla <input type="number" id="rule-num" min="0" max="255" value="110"></label>
        <input type="range" id="rule-slider" min="0" max="255" value="110">
        <label>Forma
          <select id="shape-select">
            <option value="ring">anillo acotado</option>
            <option value="open">cinta abierta</option>
            <option value="wide">ancho grande (~cuasi-ilimitado)</option>
          </select>
        </label>
        <button class="act" id="sandbox-run">Correr</button>
        <button class="act secondary" id="sandbox-reset">Reiniciar</button>
      </div>
      <div class="controls">
        <span class="note" style="margin:0">Presets:</span>
        <button class="preset" data-rule="128">128 · vacío</button>
        <button class="preset" data-rule="90">90 · fractal</button>
        <button class="preset" data-rule="108">108 · ciclo</button>
        <button class="preset" data-rule="150">150 · aditiva</button>
        <button class="preset" data-rule="110">110 · Clase 4</button>
        <button class="preset" data-rule="30">30 · caos-acotado</button>
      </div>
      <div class="controls">
        <span class="note" style="margin:0">Forma objetivo — vos elegís una fila para medir
        contra ella, el tablero no "sabe" que existe ni la busca ([[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]]):</span>
        <button class="act secondary" id="sandbox-target-set">Fijar fila actual como objetivo</button>
        <button class="act secondary" id="sandbox-target-clear">Borrar objetivo</button>
      </div>
      <canvas id="sandbox-canvas" width="800" height="420" role="img" aria-label="Arenero bidimensional: la persona se mueve según el grafo de competencia S sobre la forma C"></canvas>
      <div id="sandbox-verdict"></div>
      <p class="note" id="sandbox-target-readout"></p>
    </div>
  </section>

  <section id="scene-5">
    <h2>Escena 5 · Cierre</h2>
    <p class="sub">La regla y la forma inducen un γ — cuánto responde el mundo cuando empujás
    un poco más — y ese γ decide el destino. En un autómata celular, la regla es S y la
    forma es C; la Reina Roja de reglas del laboratorio anterior y el autómata del laboratorio
    siguiente son las dos mitades de esta misma idea.</p>
    <p class="sub">Esto es lo que sentís cuando no sabés si vas a lograr lo que querés: no
    alcanza con mirar cuánto querés (S) ni lo que el mundo te presenta (C) por separado — importa cómo
    reacciona el mundo cuando empujás, y esa reacción es lo que este laboratorio te dejó ver
    en vivo. · v4</p>
  </section>
</div>
"""


def render() -> str:
    slug = "sc-lab"
    return template_base.render_lab_page(
        title="Laboratorio de S/C — las dos libertades y el puente al autómata",

        description="Laboratorio interactivo de S/C: cuánto querés y lo que el mundo te presenta, la fracción subjetividad/condiciones.",        body_html=LAB_BODY,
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