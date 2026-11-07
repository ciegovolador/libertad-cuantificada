#!/usr/bin/env python3
"""Write artifacts/web/ac-lab.html — autómata elemental 1D + Juego de la Vida.

Dos pestañas:
  - autómata elemental 1D (regla 0-255, diagrama espacio-tiempo, presets 30/90/108/110/128/150)
  - Juego de la Vida 2D (click para dibujar, presets glider/blinker/block/pulsar/sopa)

Vanilla JS/canvas, sin dependencias, funciona abriendo el archivo directo.

Usage:
    python analysis/build_ac_lab.py
"""

from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "ac-lab.html"

LAB_CSS = r"""
  h1 { font-family: var(--font-display); font-size: 1.5rem; margin: 0 0 .2em; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 70ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 70ch; }
  .tabs { display: flex; gap: .5rem; margin-bottom: 1rem; }
  .tabs button { padding: .5em 1em; border-radius: 8px 8px 0 0; border: 1px solid var(--rule);
    border-bottom: none; background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .9rem; }
  .tabs button.active { background: var(--panel); color: var(--ink); font-weight: 600; }
  .panel { display: none; border: 1px solid var(--rule); border-radius: 0 8px 8px 8px;
    background: var(--panel); padding: 1.2rem; }
  .panel.active { display: block; }
  .controls { display: flex; flex-wrap: wrap; gap: .7rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=number] { width: 4.5em; padding: .3em .4em; border-radius: 6px; border: 1px solid var(--rule);
    background: var(--bg); color: var(--ink); }
  input[type=range] { width: 10em; }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent);
    color: #fff; cursor: pointer; font-size: .88rem; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  button.act:hover { opacity: .88; }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg);
    color: var(--ink); cursor: pointer; font-size: .82rem; }
  .preset:hover { background: var(--accent-soft); }
  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; image-rendering: pixelated;
    background: var(--code-bg); display: block; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .8rem; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(9em,1fr)); gap: .6rem; margin-top: .8rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.05rem; }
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

  // ---------------- autómata 1D ----------------
  (function () {
    var canvas = document.getElementById('ac1d-canvas'), ctx = canvas.getContext('2d');
    if (!ctx) return;
    var ruleNum = document.getElementById('rule-num'), ruleSlider = document.getElementById('rule-slider');
    var widthInput = document.getElementById('ac1d-width');
    var randomBox = document.getElementById('ac1d-random');
    var runBtn = document.getElementById('ac1d-run');
    var info = document.getElementById('ac1d-info');
    var running = false, rafId = null, lastFrame = 0;
    var row, y, cellPx, startRow, visitedRows, genCount;
    var combineBox = document.getElementById('ac1d-combine');
    var ruleBInput = document.getElementById('ac1d-ruleB');
    var alternateInput = document.getElementById('ac1d-alternate');

    function hashRow(r) {
      var h = 2166136261;
      for (var i = 0; i < r.length; i++) { h ^= r[i]; h = (h * 16777619) >>> 0; }
      return h;
    }
    function ruleForGen(gen) {
      if (!combineBox.checked) return parseInt(ruleNum.value, 10) || 0;
      var period = Math.max(1, parseInt(alternateInput.value, 10) || 4);
      var half = Math.floor(gen / period) % 2 === 0;
      return half ? (parseInt(ruleNum.value, 10) || 0) : (parseInt(ruleBInput.value, 10) || 0);
    }
    function ruleTable(n) {
      var bits = [];
      for (var i = 0; i < 8; i++) bits.push((n >> i) & 1);
      return bits;
    }
    function reset() {
      var w = Math.max(20, Math.min(400, parseInt(widthInput.value, 10) || 160));
      widthInput.value = w;
      cellPx = Math.max(1, Math.floor(canvas.width / w));
      var rows = Math.floor(canvas.height / cellPx);
      row = new Uint8Array(w);
      if (randomBox.checked) {
        for (var i = 0; i < w; i++) row[i] = Math.random() < 0.5 ? 1 : 0;
      } else {
        row[Math.floor(w / 2)] = 1;
      }
      y = 0;
      startRow = row.slice();
      visitedRows = {};
      genCount = 0;
      ctx.fillStyle = cssVar('--code-bg');
      ctx.fillRect(0, 0, canvas.width, canvas.height);
      drawRow();
      info.textContent = 'Regla ' + ruleNum.value + ' — fila 0 de ' + rows + ' (ancho ' + w + ')';
      updateShapeReadout();
    }
    function drawRow() {
      ctx.fillStyle = cssVar('--accent');
      for (var i = 0; i < row.length; i++) {
        if (row[i]) ctx.fillRect(i * cellPx, y * cellPx, cellPx, cellPx);
      }
    }
    function updateShapeReadout() {
      var out = document.getElementById('ac1d-shape-readout');
      if (!out) return;
      var dist = 0;
      for (var i = 0; i < row.length; i++) if (row[i] !== startRow[i]) dist++;
      var options = Object.keys(visitedRows).length;
      out.textContent = 'complejidad: ' + dist + ' celdas distintas de la fila inicial · ' +
        'opcionalidad: ' + options + ' filas distintas visitadas (contador simple; no validado ' +
        'como métrica de complejidad combinatoria — ver [[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]] y TODOS.md)';
    }
    function step() {
      var table = ruleTable(ruleForGen(y));
      var w = row.length;
      var next = new Uint8Array(w);
      for (var i = 0; i < w; i++) {
        var l = row[(i - 1 + w) % w], c = row[i], r = row[(i + 1) % w];
        var idx = (l << 2) | (c << 1) | r;
        next[i] = table[idx];
      }
      row = next;
      y++;
      genCount++;
      visitedRows[hashRow(row)] = true;
      var rows = Math.floor(canvas.height / cellPx);
      if (y >= rows) { running = false; runBtn.textContent = 'Correr'; updateShapeReadout(); return; }
      drawRow();
      info.textContent = 'Regla ' + (combineBox.checked ? ruleForGen(y) + ' (alternando)' : ruleNum.value) +
        ' — fila ' + y + ' de ' + rows;
      updateShapeReadout();
    }
    var lastFrame1d = 0;
    function loop1d(now) {
      if (!running) return;
      if (document.visibilityState === 'hidden') { rafId = requestAnimationFrame(loop1d); return; }
      if (now - lastFrame1d < 33) { rafId = requestAnimationFrame(loop1d); return; }
      lastFrame1d = now;
      step();
      rafId = requestAnimationFrame(loop1d);
    }
    runBtn.addEventListener('click', function () {
      if (reducedMotion) { step(); return; }
      running = !running;
      runBtn.textContent = running ? 'Pausar' : 'Correr';
      if (running) { lastFrame1d = 0; loop1d(); }
      else if (rafId) { cancelAnimationFrame(rafId); rafId = null; }
    });
    document.getElementById('ac1d-reset').addEventListener('click', function () {
      running = false; runBtn.textContent = 'Correr';
      if (rafId) { cancelAnimationFrame(rafId); rafId = null; }
      reset();
    });
    ruleSlider.addEventListener('input', function () { ruleNum.value = ruleSlider.value; reset(); });
    ruleNum.addEventListener('input', function () {
      var v = Math.max(0, Math.min(255, parseInt(ruleNum.value, 10) || 0));
      ruleNum.value = v; ruleSlider.value = v; reset();
    });
    widthInput.addEventListener('change', reset);
    randomBox.addEventListener('change', reset);
    combineBox.addEventListener('change', reset);
    ruleBInput.addEventListener('input', reset);
    alternateInput.addEventListener('input', reset);
    document.querySelectorAll('#panel-ac1d .preset').forEach(function (btn) {
      btn.addEventListener('click', function () {
        ruleNum.value = btn.dataset.rule; ruleSlider.value = btn.dataset.rule; reset();
      });
    });
    reset();
  })();

  // ---------------- Juego de la Vida ----------------
  (function () {
    var canvas = document.getElementById('life-canvas');
    var ctx = canvas.getContext('2d');
    if (!ctx) return;
    var sizeInput = document.getElementById('life-size');
    var speedInput = document.getElementById('life-speed');
    var runBtn = document.getElementById('life-run');
    var running = false, rafId = null, lastFrame = 0;
    var n, cellPx, grid, startGrid, visitedShapes, genCount;
    var pendingAction = null; // {name: string}

    function makeGrid() {
      n = Math.max(10, Math.min(120, parseInt(sizeInput.value, 10) || 50));
      sizeInput.value = n;
      cellPx = Math.max(1, Math.floor(canvas.width / n));
      grid = new Uint8Array(n * n);
      startGrid = null;
      visitedShapes = {};
      genCount = 0;
      draw();
    }
    function idx(x, y) { return (x + n * y) % (n * n); }
    function hashGrid(g) {
      var h = 2166136261;
      for (var i = 0; i < g.length; i++) { h ^= g[i]; h = (h * 16777619) >>> 0; }
      return h;
    }
    var PATTERNS = {
      glider: [[0,1],[1,2],[2,0],[2,1],[2,2]],
      blinker: [[0,0],[0,1],[0,2]],
      block: [[0,0],[0,1],[1,0],[1,1]],
      pulsar: (function () {
        var offs = [[0,2],[0,3],[0,4],[5,2],[5,3],[5,4],[7,2],[7,3],[7,4],[12,2],[12,3],[12,4],
                    [2,0],[3,0],[4,0],[2,5],[3,5],[4,5],[2,7],[3,7],[4,7],[2,12],[3,12],[4,12]];
        return offs;
      })(),
      ggg: [
        [4,0],[5,0],[4,1],[5,1],
        [4,10],[5,10],[6,10],
        [3,11],[7,11],
        [2,12],[8,12],
        [2,13],[8,13],
        [5,14],
        [3,15],[7,15],
        [4,16],[5,16],[6,16],
        [5,17],
        [2,20],[3,20],[4,20],
        [2,21],[3,21],[4,21],
        [1,22],[5,22],
        [0,24],[1,24],[5,24],[6,24],
        [2,34],[3,34],
        [2,35],[3,35]
      ]
    };
    function draw() {
      ctx.fillStyle = cssVar('--code-bg');
      ctx.fillRect(0, 0, canvas.width, canvas.height);
      ctx.fillStyle = cssVar('--accent');
      for (var y = 0; y < n; y++) {
        for (var x = 0; x < n; x++) {
          if (grid[idx(x, y)]) ctx.fillRect(x * cellPx, y * cellPx, cellPx, cellPx);
        }
      }
    }
    function updateShapeReadout() {
      var out = document.getElementById('life-shape-readout');
      if (!out) return;
      if (!startGrid) { out.textContent = ''; return; }
      var dist = 0;
      for (var i = 0; i < grid.length; i++) if (grid[i] !== startGrid[i]) dist++;
      var options = Object.keys(visitedShapes).length;
      out.textContent = 'Generación ' + genCount + ' — complejidad: ' + dist + ' celdas ' +
        'distintas de la forma inicial (Hamming/Levenshtein, [[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]]) · opcionalidad: ' +
        options + ' formas distintas visitadas ([[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]]). Ninguna forma es "la meta" —' +
        ' son versiones posibles del mismo espacio vital.';
    }
    function step() {
      if (!startGrid) startGrid = grid.slice();
      var next = new Uint8Array(n * n);
      for (var y = 0; y < n; y++) {
        for (var x = 0; x < n; x++) {
          var count = 0;
          for (var dy = -1; dy <= 1; dy++)
            for (var dx = -1; dx <= 1; dx++)
              if (dx || dy) count += grid[idx(x + dx, y + dy)];
          var alive = grid[idx(x, y)];
          next[idx(x, y)] = (alive && (count === 2 || count === 3)) || (!alive && count === 3) ? 1 : 0;
        }
      }
      grid = next;
      genCount++;
      visitedShapes[hashGrid(grid)] = true;
      draw();
    }
    var lastFrameLife = 0;
    function loopLife(now) {
      if (!running) return;
      if (document.visibilityState === 'hidden') { rafId = requestAnimationFrame(loopLife); return; }
      if (now - lastFrameLife < 33) { rafId = requestAnimationFrame(loopLife); return; }
      lastFrameLife = now;
      step();
      rafId = requestAnimationFrame(loopLife);
    }
    runBtn.addEventListener('click', function () {
      if (reducedMotion) { step(); return; }
      running = !running;
      runBtn.textContent = running ? 'Pausar' : 'Correr';
      if (running) { lastFrameLife = 0; loopLife(); }
      else if (rafId) { cancelAnimationFrame(rafId); rafId = null; }
    });
    document.getElementById('life-step').addEventListener('click', function () {
      if (!running) step();
    });
    document.getElementById('life-clear').addEventListener('click', function () {
      running = false; runBtn.textContent = 'Correr';
      if (rafId) { cancelAnimationFrame(rafId); rafId = null; }
      grid = new Uint8Array(n * n); startGrid = null; visitedShapes = {}; genCount = 0; draw();
    });
    sizeInput.addEventListener('change', makeGrid);
    canvas.addEventListener('click', function (evt) {
      var rect = canvas.getBoundingClientRect();
      var scaleX = canvas.width / rect.width, scaleY = canvas.height / rect.height;
      var px = Math.floor((evt.clientX - rect.left) * scaleX / cellPx);
      var py = Math.floor((evt.clientY - rect.top) * scaleY / cellPx);
      if (pendingAction && pendingAction.name === 'random') {
        for (var i = 0; i < grid.length; i++) grid[i] = Math.random() < 0.35 ? 1 : 0;
      } else if (pendingAction && PATTERNS[pendingAction.name]) {
        PATTERNS[pendingAction.name].forEach(function (off) {
          grid[idx(px + off[1], py + off[0])] = 1;
        });
      } else {
        grid[idx(px, py)] ^= 1;
      }
      pendingAction = null;
      draw();
    });
    document.querySelectorAll('#panel-life .preset').forEach(function (btn) {
      btn.addEventListener('click', function () { pendingAction = { name: btn.dataset.pattern }; });
    });
    makeGrid();
  })();
})();
"""

LAB_BODY = r"""
  <h1>Laboratorio de autómatas celulares — elementales 1D y Juego de la Vida</h1>
  <div class="tabs">
    <button class="tab-btn active" data-tab="ac1d">Autómata elemental 1D</button>
    <button class="tab-btn" data-tab="life">Juego de la Vida</button>
  </div>

  <div class="panel active" id="panel-ac1d">
    <p class="eli5">256 reglas, un tablero. Algunas se apagan, otras ciclan, otras explotan en fractales.
    Este laboratorio te deja ver el destino de cada regla, en vivo.</p>
    <p class="sub">Cada una de estas reglas es una atención llevada a temperatura cero
    ([[ref:b4d563a4-f4b6-4e96-a42d-92019cee816d]]): cada vecindario es una clave, la regla es la
    virtud que la clave lee, y la celda nueva reemplaza a la vieja. Lo que comparten con el resto
    del marco es esa lectura, no la actualización. Si subís la temperatura, la regla se
    difumina: eso es el <a href="ac-blando-lab.html">laboratorio de autómatas blandos</a>.</p>
    <p class="sub">[[ref:23ca5e33-9ad7-4f87-bccd-3429537c1d69]] y [[ref:e6b97a10-1dbd-4782-931c-105661bbea16]]: regímenes de Wolfram (ordenado, periódico, caótico, Clase 4).
    Regla 110 (Clase 4) es universal — cualquier computación cabe aquí. La regla "combinar" alterna
    dos reglas cada N filas ([[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]]).</p>
    <div class="controls">
      <label>Regla <input type="number" id="rule-num" min="0" max="255" value="110"></label>
      <input type="range" id="rule-slider" min="0" max="255" value="110">
      <label>Ancho <input type="number" id="ac1d-width" min="20" max="400" value="160"></label>
      <label><input type="checkbox" id="ac1d-random"> fila 0 aleatoria</label>
      <label>
        <input type="checkbox" id="ac1d-combine"> combinar con
        <input type="number" id="ac1d-ruleB" min="0" max="255" value="90" style="width:4em">
        alternando cada <input type="number" id="ac1d-alternate" min="1" max="20" value="4" style="width:3em"> filas
      </label>
      <button class="act" id="ac1d-run">Correr</button>
      <button class="act secondary" id="ac1d-reset">Reiniciar</button>
    </div>
    <div class="controls">
      <span class="note" style="margin:0">Presets:</span>
      <button class="preset" data-rule="128">128</button>
      <button class="preset" data-rule="30">30</button>
      <button class="preset" data-rule="90">90</button>
      <button class="preset" data-rule="110">110</button>
      <button class="preset" data-rule="108">108</button>
      <button class="preset" data-rule="150">150</button>
    </div>
    <canvas id="ac1d-canvas" width="1000" height="480" role="img" aria-label="Tablero del autómata celular elemental 1D, reglas de Wolfram"></canvas>
    <p class="note">Click en "Correr" pinta fila a fila. La fila actual usa el color de acento.
    "Combinar" alterna entre dos reglas para ver complejidad combinatoria ([[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]]).</p>
    <p id="ac1d-shape-readout" class="readout"></p>
    <p class="note">complejidad = distancia (Hamming/Levenshtein, [[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]]) a la fila 0;
    opcionalidad = filas distintas visitadas (contador simple; no validado — ver [[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]]).</p>
  </div>

  <div class="panel" id="panel-life">
    <p class="eli5">El juego más famoso de Conway: cuatro reglas simples, infinitos destinos.
    Dibujá con el mouse, elegí un preset, y mirá si la vida se apaga, cicla, o escapa.</p>
    <p class="sub">[[ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70]] y [[ref:23ca5e33-9ad7-4f87-bccd-3429537c1d69]]: patrones canónicos (glider, blinker, block, pulsar, sopa).
    La complejidad y opcionalidad son métricas caseras ([[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]]) — no demuestran la tesis del [[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]]
    (saturan en caos, fallan en regla 128+90), sirven solo como lectura ilustrativa.</p>
    <div class="controls">
      <label>Tamaño <input type="number" id="life-size" min="10" max="120" value="50"></label>
      <label>Velocidad <input type="range" id="life-speed" min="0" max="20" value="10"></label>
      <button class="act" id="life-run">Correr</button>
      <button class="act secondary" id="life-step">Paso</button>
      <button class="act secondary" id="life-clear">Limpiar</button>
    </div>
    <div class="controls">
      <span class="note" style="margin:0">Presets (click para seleccionar, luego dibujá en el canvas):</span>
      <button class="preset" data-pattern="glider">glider</button>
      <button class="preset" data-pattern="blinker">blinker</button>
      <button class="preset" data-pattern="block">block</button>
      <button class="preset" data-pattern="pulsar">pulsar</button>
      <button class="preset" data-pattern="ggg">Cañón de Gosper</button>
      <button class="preset" data-pattern="random">sopa aleatoria</button>
    </div>
    <canvas id="life-canvas" width="600" height="600" role="img" aria-label="Tablero del Juego de la Vida de Conway"></canvas>
    <p class="note">Click y arrastrá para dibujar. "Paso" avanza una generación. Velocidad controla fps.</p>
    <p id="life-shape-readout" class="readout"></p>
    <p class="note">complejidad = celdas distintas de la forma inicial; opcionalidad = formas distintas visitadas.
    (contador simple; no validado como métrica — ver [[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]]) · v4</p>
  </div>
"""


def render() -> str:
    slug = "ac-lab"
    return template_base.render_lab_page(
        title="Laboratorio de autómatas celulares — elementales 1D y Juego de la Vida",

        description="Laboratorio de autómatas celulares: reglas elementales 1D y el Juego de la Vida.",        body_html=LAB_BODY,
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