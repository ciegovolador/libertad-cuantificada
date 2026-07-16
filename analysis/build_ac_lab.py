#!/usr/bin/env python3
"""Write artifacts/web/ac-lab.html — an interactive cellular-automaton lab.

A NetLogo-style playground for the two automata families the paper actually
uses (Apéndice I, Apéndice H, fig_ca_regimes.py): elementary 1D CA (rule
0-255 — regla 30/90/108/110/128 get one-click presets, matching the paper's
Wolfram-class discussion) and Conway's Game of Life (2D, with the still-life
/blinker/glider presets the paper names in §2.1/Apéndice G). Pure vanilla
JS/canvas, no dependencies, self-contained — same policy as build_web.py.

This is static content (no markdown source to parse), so "build" just means
"write the file" — kept as its own script anyway so it's wired into
build_all.sh like everything else in artifacts/, instead of being the one
hand-maintained leftover.

Usage:
    python analysis/build_ac_lab.py
"""

from pathlib import Path

import lab_theme
import nav_map

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "ac-lab.html"

HTML = r"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<!--NAV_HEAD_JS-->
<title>Laboratorio de autómatas celulares — libertad cuantificada</title>
<!--FONT_LINKS-->
<style>
/*THEME*/
/*NAV_CSS*/
  :root { --alive:#8a3b2f; --dead:#f1efe9; }
  :root[data-theme="dark"] { --alive:#e0a08a; --dead:#211f1a; }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) { --alive:#e0a08a; --dead:#211f1a; }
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
  .tabs { display: flex; gap: .5rem; margin-bottom: 1rem; }
  .tabs button { padding: .5em 1em; border-radius: 8px 8px 0 0; border: 1px solid var(--rule);
    border-bottom: none; background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .9rem; }
  .tabs button.active { background: var(--panel); color: var(--ink); font-weight: 600; }
  .panel { display: none; border: 1px solid var(--rule); border-radius: 0 8px 8px 8px;
    background: var(--panel); padding: 1.2rem; }
  .panel.active { display: block; }
  .controls { display: flex; flex-wrap: wrap; gap: .6rem; align-items: center; margin-bottom: 1rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=number] { width: 4.5em; padding: .3em .4em; border-radius: 6px; border: 1px solid var(--rule);
    background: var(--bg); color: var(--ink); }
  input[type=range] { width: 8em; }
  select { padding: .3em .5em; border-radius: 6px; border: 1px solid var(--rule); background: var(--bg); color: var(--ink); }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent);
    color: #fff; cursor: pointer; font-size: .88rem; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  button.act:hover { opacity: .88; }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg);
    color: var(--ink); cursor: pointer; font-size: .82rem; }
  .preset:hover { background: var(--accent-soft); }
  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; image-rendering: pixelated;
    background: var(--dead); display: block; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .8rem; }
  a { color: var(--accent); }
</style>
</head>
<body data-nav-slug="ac-lab">
<!--NAV-->
<div class="wrap">
  <h1>Laboratorio de autómatas celulares</h1>
  <p class="eli5">Una fila de casillas prendidas y apagadas, repetida miles de veces con una
  regla bien simple, puede dibujar fractales, ciclos perfectos o puro caos. Elegí una regla
  abajo y mirá qué dibuja.</p>
  <p class="sub">Los dos ejemplos vivos del paper (Apéndice I, §2.1, Apéndice G, Apéndice H):
  un autómata celular elemental 1D (256 reglas posibles — Wolfram, 1984) y el Juego de la
  Vida de Conway (2D). Corré, pausá, cambiá la regla. Cada preset de la fila superior
  corresponde a una regla nombrada en el texto.</p>

  <div class="tabs">
    <button class="tab-btn active" data-tab="ac1d">AC elemental 1D</button>
    <button class="tab-btn" data-tab="life">Juego de la Vida (2D)</button>
  </div>

  <div class="panel active" id="panel-ac1d">
    <div class="controls">
      <label>Regla <input type="number" id="rule-num" min="0" max="255" value="110"></label>
      <input type="range" id="rule-slider" min="0" max="255" value="110">
      <label>Ancho <input type="number" id="ac1d-width" min="20" max="400" value="160"></label>
      <label><input type="checkbox" id="ac1d-random"> semilla aleatoria</label>
      <button class="act" id="ac1d-run">Correr</button>
      <button class="act secondary" id="ac1d-reset">Reiniciar</button>
    </div>
    <div class="controls">
      <span class="note" style="margin:0">Presets:</span>
      <button class="preset" data-rule="128">128 · vacío</button>
      <button class="preset" data-rule="90">90 · fractal (Sierpiński)</button>
      <button class="preset" data-rule="108">108 · ciclo</button>
      <button class="preset" data-rule="150">150 · aditiva</button>
      <button class="preset" data-rule="110">110 · Clase 4, universal</button>
      <button class="preset" data-rule="30">30 · caos-acotado</button>
    </div>
    <div class="controls">
      <label><input type="checkbox" id="ac1d-combine"> combinar con Regla B (Apéndice J.8)</label>
      <label>Regla B <input type="number" id="ac1d-ruleB" min="0" max="255" value="90"></label>
      <label>cada <input type="number" id="ac1d-alternate" min="1" max="50" value="4"> filas alternar</label>
    </div>
    <canvas id="ac1d-canvas" width="800" height="480"></canvas>
    <p class="note" id="ac1d-info"></p>
    <p class="note" id="ac1d-shape-readout"></p>
  </div>

  <div class="panel" id="panel-life">
    <div class="controls">
      <label>Tamaño <input type="number" id="life-size" min="10" max="120" value="50"></label>
      <label>Velocidad <input type="range" id="life-speed" min="1" max="20" value="8"></label>
      <button class="act" id="life-run">Correr</button>
      <button class="act secondary" id="life-step">Paso</button>
      <button class="act secondary" id="life-clear">Limpiar</button>
    </div>
    <div class="controls">
      <span class="note" style="margin:0">Presets (click y después click en el tablero para colocar):</span>
      <button class="preset" data-pattern="glider">Glider</button>
      <button class="preset" data-pattern="ggg">Cañón de gliders (Gosper)</button>
      <button class="preset" data-pattern="blinker">Blinker</button>
      <button class="preset" data-pattern="block">Block (still-life)</button>
      <button class="preset" data-pattern="pulsar">Pulsar</button>
      <button class="preset" data-pattern="random">Sopa aleatoria</button>
    </div>
    <canvas id="life-canvas" width="800" height="480"></canvas>
    <p class="note">Click en una celda para prenderla/apagarla a mano. Un patrón elegido
    arriba se coloca centrado en el próximo click.</p>
    <p class="note" id="life-shape-readout"></p>
  </div>

  <p class="sub">Esto es lo que conecta con el resto del sitio: la regla de estas casillas es
  la misma idea que "cuánto querés" (S) en el laboratorio de S/C, y el tablero donde corre es
  "cuánto podés" (C) — reglas simples, corridas muchas veces, alcanzan para producir vacío,
  ciclos perfectos o puro caos.</p>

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

  var tabs = document.querySelectorAll('.tab-btn');
  tabs.forEach(function (b) {
    b.addEventListener('click', function () {
      tabs.forEach(function (t) { t.classList.remove('active'); });
      document.querySelectorAll('.panel').forEach(function (p) { p.classList.remove('active'); });
      b.classList.add('active');
      document.getElementById('panel-' + b.dataset.tab).classList.add('active');
    });
  });

  function cssVar(name) {
    return getComputedStyle(document.documentElement).getPropertyValue(name).trim();
  }

  // ---------------- AC elemental 1D ----------------
  (function () {
    var canvas = document.getElementById('ac1d-canvas');
    var ctx = canvas.getContext('2d');
    var ruleNum = document.getElementById('rule-num');
    var ruleSlider = document.getElementById('rule-slider');
    var widthInput = document.getElementById('ac1d-width');
    var randomBox = document.getElementById('ac1d-random');
    var runBtn = document.getElementById('ac1d-run');
    var info = document.getElementById('ac1d-info');
    var running = false, rafId = null;
    var row, y, cellPx, startRow, visitedRows, genCount;
    var combineBox = document.getElementById('ac1d-combine');
    var ruleBInput = document.getElementById('ac1d-ruleB');
    var alternateInput = document.getElementById('ac1d-alternate');

    function ruleTable(n) {
      var bits = [];
      for (var i = 0; i < 8; i++) bits.push((n >> i) & 1);
      return bits; // bits[pattern 0..7] -> next state
    }

    function hashRow(r) {
      var h = 2166136261;
      for (var i = 0; i < r.length; i++) { h ^= r[i]; h = (h * 16777619) >>> 0; }
      return h;
    }

    // Qué regla corre en la fila `gen` — si "combinar" está activo, alterna Regla A y
    // Regla B cada N filas: dos reglas-tokens simples, combinadas, para mostrar en vivo
    // la idea de Apéndice J.8 (complejidad combinatoria) sobre autómatas de Wolfram.
    function ruleForGen(gen) {
      if (!combineBox.checked) return parseInt(ruleNum.value, 10) || 0;
      var period = Math.max(1, parseInt(alternateInput.value, 10) || 4);
      var half = Math.floor(gen / period) % 2 === 0;
      return half ? (parseInt(ruleNum.value, 10) || 0) : (parseInt(ruleBInput.value, 10) || 0);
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
      ctx.fillStyle = cssVar('--dead');
      ctx.fillRect(0, 0, canvas.width, canvas.height);
      drawRow();
      info.textContent = 'Regla ' + ruleNum.value + ' — fila 0 de ' + rows + ' (ancho ' + w + ')';
      updateShapeReadout();
    }

    function drawRow() {
      ctx.fillStyle = cssVar('--alive');
      for (var i = 0; i < row.length; i++) {
        if (row[i]) ctx.fillRect(i * cellPx, y * cellPx, cellPx, cellPx);
      }
    }

    // Misma lectura que la pestaña de Vida: complejidad = distancia (Hamming/Levenshtein,
    // Apéndice J.9) desde la fila inicial; optionalidad = cuántas filas distintas se
    // visitaron — NOTA: la "optionalidad" aquí es un contador simple de filas distintas;
    // un experimento controlado (TODOS.md, 2026-07-12) mostró que NO discrimina en
    // regímenes caóticos (satura) y falla en regla 128+90 — no sostiene la tesis de
    // Apéndice J.8; se mantiene como lectura ilustrativa, no probada.
    function updateShapeReadout() {
      var out = document.getElementById('ac1d-shape-readout');
      if (!out) return;
      var dist = 0;
      for (var i = 0; i < row.length; i++) if (row[i] !== startRow[i]) dist++;
      var options = Object.keys(visitedRows).length;
      out.textContent = 'complejidad: ' + dist + ' celdas distintas de la fila inicial · ' +
        'optionalidad: ' + options + ' filas distintas visitadas (contador simple; no validado ' +
        'como métrica de complejidad combinatoria — ver Apéndice J.8 y TODOS.md)';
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

    function loop() {
      if (!running) return;
      // Pause when tab is hidden (visibility API)
      if (document.visibilityState === 'hidden') return;
      step();
      // Use rAF with 35ms throttle for smoother animation
      rafId = requestAnimationFrame(function() { setTimeout(loop, 35); });
    }

    runBtn.addEventListener('click', function () {
      running = !running;
      runBtn.textContent = running ? 'Pausar' : 'Correr';
      if (running) loop();
      else clearTimeout(rafId);
    });
    document.getElementById('ac1d-reset').addEventListener('click', function () {
      running = false; runBtn.textContent = 'Correr'; clearTimeout(rafId); reset();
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
    var sizeInput = document.getElementById('life-size');
    var speedInput = document.getElementById('life-speed');
    var runBtn = document.getElementById('life-run');
    var running = false, timer = null;
    var n, cellPx, grid, startGrid, visitedShapes, genCount;
    var pendingAction = null; // {name: string}

    var PATTERNS = {
      glider: [[0, 1], [1, 2], [2, 0], [2, 1], [2, 2]],
      blinker: [[0, 0], [0, 1], [0, 2]],
      block: [[0, 0], [0, 1], [1, 0], [1, 1]],
      pulsar: (function () {
        var offs = [[0,2],[0,3],[0,4],[5,2],[5,3],[5,4],[7,2],[7,3],[7,4],[12,2],[12,3],[12,4],
                    [2,0],[3,0],[4,0],[2,5],[3,5],[4,5],[2,7],[3,7],[4,7],[2,12],[3,12],[4,12]];
        return offs;
      })(),
      // Gosper Glider Gun (Gardner, 1970) — the canonical "rule that keeps producing new
      // shapes forever" pattern; 36 live cells, [row, col] offsets from the top-left corner.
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

    function makeGrid() {
      n = Math.max(10, Math.min(120, parseInt(sizeInput.value, 10) || 50));
      sizeInput.value = n;
      cellPx = Math.max(2, Math.floor(canvas.width / n));
      grid = new Uint8Array(n * n);
      startGrid = null;
      visitedShapes = {};
      genCount = 0;
      draw();
    }

    function idx(x, y) { return ((y % n) + n) % n * n + ((x % n) + n) % n; }

    function hashGrid(g) {
      var h = 2166136261;
      for (var i = 0; i < g.length; i++) { h ^= g[i]; h = (h * 16777619) >>> 0; }
      return h;
    }

    function draw() {
      ctx.fillStyle = cssVar('--dead');
      ctx.fillRect(0, 0, canvas.width, canvas.height);
      ctx.fillStyle = cssVar('--alive');
      for (var y = 0; y < n; y++)
        for (var x = 0; x < n; x++)
          if (grid[idx(x, y)]) ctx.fillRect(x * cellPx, y * cellPx, cellPx - 1, cellPx - 1);
      updateShapeReadout();
    }

    // "Posibles formas" del tablero como espacio vital (Lewin, §2.1): cada estado del
    // tablero es una versión posible de la misma forma — no hay una forma "correcta" (esa
    // lectura queda explícitamente descartada, Apéndice J.9). Dos lecturas, ninguna postula
    // una meta externa: (a) complejidad — cuántas celdas cambiaron desde el inicio (Hamming,
    // caso particular de Levenshtein cuando el tablero no cambia de tamaño); (b)
    // optionalidad — cuántas formas distintas visitó esta corrida (economía: diversidad de
    // capacidades expresadas, Apéndice J.8). NOTA: "optionalidad" aquí = contador de
    // formas distintas; un experimento (TODOS.md 2026-07-12) mostró que NO valida la
    // tesis de J.8 (satura en caos, falla en regla 128+90) — lectura ilustrativa.
    function updateShapeReadout() {
      var out = document.getElementById('life-shape-readout');
      if (!startGrid) { out.textContent = ''; return; }
      var dist = 0;
      for (var i = 0; i < grid.length; i++) if (grid[i] !== startGrid[i]) dist++;
      var options = Object.keys(visitedShapes).length;
      out.textContent = 'Generación ' + genCount + ' — complejidad: ' + dist + ' celdas ' +
        'distintas de la forma inicial (Hamming/Levenshtein, Apéndice J.9) · optionalidad: ' +
        options + ' formas distintas visitadas (Apéndice J.8). Ninguna forma es "la meta" —' +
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

    function loop() {
      if (!running) return;
      // Pause when tab is hidden
      if (document.visibilityState === 'hidden') return;
      step();
      timer = requestAnimationFrame(function() { setTimeout(loop, 550 - parseInt(speedInput.value, 10) * 25); });
    }

    runBtn.addEventListener('click', function () {
      running = !running;
      runBtn.textContent = running ? 'Pausar' : 'Correr';
      if (running) loop(); else clearTimeout(timer);
    });
    document.getElementById('life-step').addEventListener('click', function () {
      if (!running) step();
    });
    document.getElementById('life-clear').addEventListener('click', function () {
      running = false; runBtn.textContent = 'Correr'; clearTimeout(timer);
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
<!--NAV_JS_TAIL-->
})();
</script>
</body>
</html>
"""


def render() -> str:
    slug = "ac-lab"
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
