#!/usr/bin/env python3
"""Write artifacts/web/ac-blando-lab.html — el AC a temperatura T (Apéndice I).

Modelo 5 de reviews/NETLOGO_MODELS_PLAN.md. Reusa la regla elemental 0-255 de
ac-lab.html, pero cada celda es continua (b in [0,1]) y su próximo valor es
un promedio pesado por softmax sobre los 8 patrones binarios posibles de
vecindario, con la distancia euclídea al patrón como logit y T como
temperatura — la misma mecánica de atención de campo-lab.html, aplicada
vecindario-por-vecindario en vez de región-por-región. En T->0 el softmax
colapsa al patrón más cercano y, sobre una condición inicial binaria, el AC
blando reproduce exactamente la regla dura (el puente de la Proposición 5 y
la Proposición 14: semi-conjugación en el límite, con umbral T* de
conjugación puntual). No duplica ac-lab.html — ahí está el AC duro
"congelado"; esto es su descongelamiento.

Pure vanilla JS/canvas, self-contained, same theme scaffolding as
build_ac_lab.py.

Usage:
    python analysis/build_ac_blando_lab.py
"""

from pathlib import Path

import lab_theme
import nav_map

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "ac-blando-lab.html"

HTML = r"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<!--NAV_HEAD_JS-->
<title>Laboratorio del AC blando — el puente a temperatura T</title>
<!--FONT_LINKS-->
<style>
/*THEME*/
/*NAV_CSS*/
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
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; }
  .controls { display: flex; flex-wrap: wrap; gap: .7rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=number] { width: 4.5em; padding: .3em .4em; border-radius: 6px; border: 1px solid var(--rule);
    background: var(--bg); color: var(--ink); }
  input[type=range] { width: 10em; }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent);
    color: #fff; cursor: pointer; font-size: .88rem; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg);
    color: var(--ink); cursor: pointer; font-size: .82rem; }
  .preset:hover { background: var(--accent-soft); }
  .cols { display: flex; gap: 1rem; flex-wrap: wrap; }
  .col { flex: 1 1 260px; }
  .col h3 { font-size: .9rem; margin: 0 0 .4em; color: var(--muted); }
  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .6rem; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(9em,1fr)); gap: .6rem; margin-top: .8rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.05rem; }
  a { color: var(--accent); }
</style>
</head>
<body data-nav-slug="ac-blando-lab">
<!--NAV-->
<div class="wrap">
  <h1>Laboratorio del AC blando</h1>
  <p class="eli5">Una foto puede estar nítida o desenfocada. Este laboratorio muestra cómo
  una de las reglas de casillas del laboratorio anterior se "desenfoca" con la temperatura —
  y cómo, al enfocar de nuevo, vuelve a ser exactamente la misma regla de siempre.</p>
  <p class="sub">Apéndice I, Proposiciones 5 y 14: un autómata celular clásico es la misma
  computación de atención a temperatura cero. Cada celda blanda promedia por softmax sobre
  los 8 patrones de vecindario posibles (igual mecánica que campo-lab.html, aplicada a un
  vecindario 3-celdas); bajando T el softmax colapsa al patrón más cercano y, desde una
  semilla binaria, el AC blando reproduce el duro exactamente por debajo de un umbral T*.</p>

  <div class="card">
    <div class="controls">
      <label>Regla <input type="number" id="rule-num" min="0" max="255" value="110"></label>
      <input type="range" id="rule-slider" min="0" max="255" value="110">
      <label>T <input type="range" id="t-slider" min="0.01" max="2" step="0.01" value="0.5"></label>
      <span id="t-val" class="note" style="margin:0"></span>
      <label><input type="checkbox" id="round-box"> redondear salida (Prop. 14)</label>
      <button class="act" id="run-btn">Correr</button>
      <button class="act secondary" id="reset-btn">Reiniciar</button>
    </div>
    <div class="controls">
      <span class="note" style="margin:0">Presets:</span>
      <button class="preset" data-rule="90">90</button>
      <button class="preset" data-rule="30">30</button>
      <button class="preset" data-rule="110">110</button>
      <button class="preset" data-rule="150">150</button>
    </div>
    <div class="cols">
      <div class="col">
        <h3>AC duro (T=0 exacto)</h3>
        <canvas id="hard-canvas" width="440" height="360"></canvas>
      </div>
      <div class="col">
        <h3>AC blando (temperatura T)</h3>
        <canvas id="soft-canvas" width="440" height="360"></canvas>
      </div>
    </div>
    <div class="readout">
      <div>fila <b id="ro-row">—</b></div>
      <div>divergencia media |duro−blando| <b id="ro-div">—</b></div>
      <div>umbral T* aprox. <b id="ro-tstar">—</b></div>
    </div>
    <p class="note">La divergencia media entre columnas es una versión casera (L1, no la
    definición formal) de la distancia que el problema abierto 2 (§5) pide definir en serio
    — la "métrica de bisimulación a T&gt;0" queda abierta en el paper. Acá: con T bajo debería
    mantenerse en cero (semi-conjugación exacta); al subir T crece. T* es donde deja de ser
    exactamente cero en esta corrida.</p>
  </div>

  <p class="sub">Esto es lo que conecta con el resto del sitio: una regla puede ser exacta o
  "aproximada de a poco" y seguir siendo, en el fondo, la misma regla — la diferencia entre
  pensar de golpe y pensar con matices es una cuestión de grados, no de dos mundos separados.</p>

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

  var ruleNum = document.getElementById('rule-num'), ruleSlider = document.getElementById('rule-slider');
  var tSlider = document.getElementById('t-slider'), tVal = document.getElementById('t-val');
  var roundBox = document.getElementById('round-box');
  var runBtn = document.getElementById('run-btn');
  var hardCanvas = document.getElementById('hard-canvas'), hctx = hardCanvas.getContext('2d');
  var softCanvas = document.getElementById('soft-canvas'), sctx = softCanvas.getContext('2d');

  var W = 90, cellPx, rowsMax;
  var hardRow, softRow, y, running = false, timer = null;
  var minDiverged = null;

  var PATTERNS = [];
  for (var k = 0; k < 8; k++) PATTERNS.push([(k >> 2) & 1, (k >> 1) & 1, k & 1]);

  function ruleTable(n) {
    var bits = [];
    for (var i = 0; i < 8; i++) bits.push((n >> i) & 1);
    return bits;
  }

  function reset() {
    cellPx = Math.max(2, Math.floor(hardCanvas.width / W));
    rowsMax = Math.floor(hardCanvas.height / cellPx);
    hardRow = new Float64Array(W);
    softRow = new Float64Array(W);
    hardRow[Math.floor(W / 2)] = 1;
    softRow[Math.floor(W / 2)] = 1;
    y = 0;
    minDiverged = null;
    hctx.fillStyle = cssVar('--code-bg'); hctx.fillRect(0, 0, hardCanvas.width, hardCanvas.height);
    sctx.fillStyle = cssVar('--code-bg'); sctx.fillRect(0, 0, softCanvas.width, softCanvas.height);
    drawRow();
    updateReadout();
  }

  function drawRow() {
    for (var i = 0; i < W; i++) {
      var hv = hardRow[i];
      hctx.fillStyle = hv > 0.5 ? cssVar('--accent') : cssVar('--code-bg');
      hctx.fillRect(i * cellPx, y * cellPx, cellPx, cellPx);
      var sv = softRow[i];
      var gray = Math.round(255 - sv * 200);
      sctx.fillStyle = 'rgb(' + gray + ',' + Math.round(gray * 0.85) + ',' + Math.round(gray * 0.8) + ')';
      sctx.fillRect(i * cellPx, y * cellPx, cellPx, cellPx);
    }
  }

  function stepHard(table) {
    var next = new Float64Array(W);
    for (var i = 0; i < W; i++) {
      var l = hardRow[(i - 1 + W) % W], c = hardRow[i], r = hardRow[(i + 1) % W];
      var idx = (l << 2) | (c << 1) | r;
      next[i] = table[idx];
    }
    return next;
  }

  function stepSoft(table, T) {
    var next = new Float64Array(W);
    for (var i = 0; i < W; i++) {
      var l = softRow[(i - 1 + W) % W], c = softRow[i], r = softRow[(i + 1) % W];
      var logits = PATTERNS.map(function (p) {
        var d2 = (l - p[0]) * (l - p[0]) + (c - p[1]) * (c - p[1]) + (r - p[2]) * (r - p[2]);
        return -d2 / T;
      });
      var m = Math.max.apply(null, logits);
      var exps = logits.map(function (lg) { return Math.exp(lg - m); });
      var Z = exps.reduce(function (s, e) { return s + e; }, 0);
      var val = 0;
      for (var k = 0; k < 8; k++) val += (exps[k] / Z) * table[k];
      next[i] = roundBox.checked ? Math.round(val) : val;
    }
    return next;
  }

  function step() {
    var table = ruleTable(parseInt(ruleNum.value, 10) || 0);
    var T = parseFloat(tSlider.value);
    hardRow = stepHard(table);
    softRow = stepSoft(table, T);
    y++;
    if (y >= rowsMax) { running = false; runBtn.textContent = 'Correr'; return; }
    drawRow();
    updateReadout();
  }

  function updateReadout() {
    tVal.textContent = 'T=' + parseFloat(tSlider.value).toFixed(2);
    document.getElementById('ro-row').textContent = y + ' / ' + rowsMax;
    var div = 0;
    for (var i = 0; i < W; i++) div += Math.abs(hardRow[i] - softRow[i]);
    div /= W;
    document.getElementById('ro-div').textContent = div.toFixed(4);
    if (div > 1e-6 && minDiverged === null) minDiverged = parseFloat(tSlider.value);
    document.getElementById('ro-tstar').textContent = minDiverged === null ? '(sin divergencia aún)' : ('≤ ' + minDiverged.toFixed(2));
  }

  function loop() { if (!running) return; step(); timer = setTimeout(loop, 45); }

  runBtn.addEventListener('click', function () {
    running = !running; runBtn.textContent = running ? 'Pausar' : 'Correr';
    if (running) loop(); else clearTimeout(timer);
  });
  document.getElementById('reset-btn').addEventListener('click', function () {
    running = false; runBtn.textContent = 'Correr'; clearTimeout(timer); reset();
  });
  ruleSlider.addEventListener('input', function () { ruleNum.value = ruleSlider.value; reset(); });
  ruleNum.addEventListener('input', function () {
    var v = Math.max(0, Math.min(255, parseInt(ruleNum.value, 10) || 0));
    ruleNum.value = v; ruleSlider.value = v; reset();
  });
  tSlider.addEventListener('input', updateReadout);
  roundBox.addEventListener('change', reset);
  document.querySelectorAll('.preset').forEach(function (btn) {
    btn.addEventListener('click', function () {
      ruleNum.value = btn.dataset.rule; ruleSlider.value = btn.dataset.rule; reset();
    });
  });

  reset();
<!--NAV_JS_TAIL-->
})();
</script>
</body>
</html>
"""


def render() -> str:
    slug = "ac-blando-lab"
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
