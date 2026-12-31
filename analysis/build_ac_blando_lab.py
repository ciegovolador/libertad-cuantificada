#!/usr/bin/env python3
"""Write artifacts/web/ac-blando-lab.html — el autómata a temperatura T ([[ref:b4d563a4-f4b6-4e96-a42d-92019cee816d]] y [[ref:4cc3f233-fedc-4cde-8247-31c484c1f32f]]).

Modelo 5 de reviews/NETLOGO_MODELS_PLAN.md. Reusa la regla elemental 0-255 de
ac-lab.html, pero cada celda es continua (b in [0,1]) y su próximo valor es
un promedio pesado por softmax sobre los 8 patrones binarios posibles de
vecindario, con la distancia euclídea al patrón como logit y T como
temperatura — la misma mecánica de atención de campo-lab.html, aplicada
vecindario-por-vecindario en vez de región-por-región. En T->0 el softmax
colapsa al patrón más cercano y, sobre una condición inicial binaria, el autómata
blando reproduce exactamente la regla dura (el puente de la [[ref:b4d563a4-f4b6-4e96-a42d-92019cee816d]] y
la [[ref:4cc3f233-fedc-4cde-8247-31c484c1f32f]]: semi-conjugación en el límite, con umbral T* de
conjugación puntual). No duplica ac-lab.html — ahí está el autómata duro
"congelado"; esto es su descongelamiento.

Pure vanilla JS/canvas, self-contained, same theme scaffolding as
build_ac_lab.py.

Usage:
    python analysis/build_ac_blando_lab.py
"""

from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "ac-blando-lab.html"

LAB_CSS = r"""
  body { padding: 1.5rem 1.25rem 4rem; }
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
  canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block; touch-action: none; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .6rem; }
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

  var ruleNum = document.getElementById('rule-num'), ruleSlider = document.getElementById('rule-slider');
  var tSlider = document.getElementById('t-slider'), tVal = document.getElementById('t-val');
  var roundBox = document.getElementById('round-box');
  var runBtn = document.getElementById('run-btn');
  var hardCanvas = document.getElementById('hard-canvas'), hctx = hardCanvas.getContext('2d');
  var softCanvas = document.getElementById('soft-canvas'), sctx = softCanvas.getContext('2d');
  if (!hctx || !sctx) return;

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
    if (reducedMotion) { step(); return; }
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
  document.getElementById('t-zero-btn').addEventListener('click', function () {
    tSlider.value = '0.01';
    updateReadout();
    reset();
  });
  document.querySelectorAll('.preset').forEach(function (btn) {
    btn.addEventListener('click', function () {
      ruleNum.value = btn.dataset.rule; ruleSlider.value = btn.dataset.rule; reset();
    });
  });

  reset();
})();
"""

LAB_BODY = r"""
  <h1>Laboratorio del autómata blando</h1>
  <p class="eli5">Una foto puede estar nítida o desenfocada. Este laboratorio muestra cómo
  una de las reglas de casillas del laboratorio anterior se "desenfoca" con la temperatura —
  y cómo, al enfocar de nuevo, vuelve a ser exactamente la misma regla de siempre.</p>
  <p class="sub">[[ref:b4d563a4-f4b6-4e96-a42d-92019cee816d]] ([[ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70]]) y [[ref:4cc3f233-fedc-4cde-8247-31c484c1f32f]] ([[ref:a6c36731-9442-42b9-accb-18a347274c1b]]): un autómata celular clásico es la misma
  computación de atención a temperatura cero. Cada celda blanda promedia por softmax sobre
  los 8 patrones de vecindario posibles (igual mecánica que campo-lab.html, aplicada a un
  vecindario 3-celdas); bajando T el softmax colapsa al patrón más cercano y, desde una
  semilla binaria, el autómata blando reproduce el duro exactamente por debajo de un umbral T*.</p>

  <div class="card" id="redondeo">
    <div class="controls">
      <label>Regla <input type="number" id="rule-num" min="0" max="255" value="110"></label>
      <input type="range" id="rule-slider" min="0" max="255" value="110">
      <label>T <input type="range" id="t-slider" min="0.01" max="2" step="0.01" value="0.5"></label>
      <span id="t-val" class="note" style="margin:0"></span>
      <button class="act secondary" id="t-zero-btn" title="Baja T al mínimo para ver el puente T→0 (duro)">Ver a T→0 (duro)</button>
      <label><input type="checkbox" id="round-box"> redondear salida ([[ref:63d1f692-786f-4cd6-8873-cb2f79a4a405]])</label>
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
        <h3>Autómata duro (T=0 exacto)</h3>
        <canvas id="hard-canvas" width="440" height="360" role="img" aria-label="Autómata celular duro, temperatura exacta T=0"></canvas>
      </div>
      <div class="col">
        <h3>Autómata blando (temperatura T)</h3>
        <canvas id="soft-canvas" width="440" height="360" role="img" aria-label="Autómata celular blando, con temperatura T que suaviza las transiciones"></canvas>
      </div>
    </div>
    <div class="readout">
      <div>fila <b id="ro-row">—</b></div>
      <div>divergencia media |duro−blando| <b id="ro-div">—</b></div>
      <div>umbral T* aprox. <b id="ro-tstar">—</b></div>
    </div>
    <p class="note">La divergencia media entre columnas es una versión casera (L1, no la
    definición formal) de la métrica de bisimulación a T>0: el paper la da en forma cerrada
    para un paso ([[ref:932ae7c9-744f-488e-b42d-017742047896]]) y para trayectorias de tablero acotado ([[ref:6a944442-c4ce-488f-9b12-f76cfeafdad0]]);
    el tablero no acotado queda abierto ([[ref:c8ccb8bd-bf4e-441d-8e03-260b16e452a7]], ítem 2). Acá: con T bajo debería
    mantenerse en cero (semi-conjugación exacta); al subir T crece. T* es donde deja de ser
    exactamente cero en esta corrida.</p>
  </div>


  <div class="card" id="vol8" style="margin-top:1.5rem">
    <h2 style="margin:0 0 .3em;font-size:1.15rem;">Sortear en vez de redondear</h2>
    <p class="note" style="max-width:70ch">Un ejemplo para correr: tres
    celdas, ocho vecindarios (m = 8), separación g = 2/3, la regla 90. En vez de redondear, cada celda
    sortea su valor con los pesos de la atención. Un tablero de 100 celdas corre sorteado y exacto a la
    vez, y se cuenta en cuántas celdas difieren. Las cotas son de [[ref:932ae7c9-744f-488e-b42d-017742047896]]
    y [[ref:6a944442-c4ce-488f-9b12-f76cfeafdad0]]; lo medido sale de la corrida.</p>
    <div class="controls">
      <label>Temperatura T <input type="range" id="v8-t" min="0.03" max="0.5" step="0.01" value="0.1"></label>
      <span id="v8-t-val" class="note" style="margin:0"></span>
      <button class="act" id="v8-run">Correr de nuevo</button>
    </div>
    <div class="readout">
      <div>Una celda se equivoca, a lo sumo, con probabilidad <b id="v8-one">—</b></div>
      <div>Celdas equivocadas por paso, cota <b id="v8-step">—</b> · medido <b id="v8-step-m">—</b></div>
      <div>Suma con descuento ½ por paso, cota <b id="v8-sum">—</b> · máximo posible 100 · medido <b id="v8-sum-m">—</b></div>
    </div>
    <p class="note" style="max-width:70ch">Las cotas son condiciones suficientes: a T = 0,1 la de la suma
    vale 178, por encima del máximo posible, y no informa; a T = 0,05 vale 0,23.</p>
  </div>

  <div class="card" id="empujon" style="margin-top:1.5rem">
    <h2 style="margin:0 0 .3em;font-size:1.15rem;">Empujar lo que una regla lee</h2>
    <p class="note" style="max-width:70ch">Tres celdas, y la regla fija: se mueve un poco lo que lee,
    hacia una celda, y se mide cuánto cambia lo que devuelve. Con claves de cubo, esa derivada es
    $t(1-\rho^2)$ por la derivada discreta de la regla promediada por el operador de ruido, con
    $t=1/(3T)$ y $\rho=\tanh t$ ([[ref:d69b169c-9f5c-4d56-9a0a-14b19b4c7e3a]]). La última columna
    la mide por diferencias finitas sobre la lectura misma.</p>
    <div class="controls">
      <label>Regla <select id="pu-rule"><option value="maj">mayoría</option><option value="par">paridad (izquierda · derecha)</option></select></label>
      <button class="act secondary" id="pu-c0">izquierda +1</button>
      <button class="act secondary" id="pu-c1">centro +1</button>
      <button class="act secondary" id="pu-c2">derecha −1</button>
      <label>Temperatura T <input type="range" id="pu-t" min="0.05" max="2" step="0.01" value="0.61"></label>
      <span id="pu-t-val" class="note" style="margin:0"></span>
    </div>
    <table class="readout-table">
      <thead><tr><th>celda</th><th>cambio al darla vuelta</th><th>promediado por el ruido</th><th>derivada, fórmula</th><th>derivada, medida</th></tr></thead>
      <tbody id="pu-body"></tbody>
    </table>
    <p class="note" style="max-width:70ch">Con la mayoría en (+1, +1, −1), la celda de la derecha no
    cambia la regla, y sin embargo la derivada no es cero: el ruido mezcla vecindarios donde esa celda
    decide. Con T muy baja la derivada se apaga, porque una lectura sin duda no responde a un empujón chico.</p>
  </div>

  <p class="sub">Esto es lo que conecta con el resto del sitio: una regla puede ser exacta o
  "aproximada de a poco" y seguir siendo, en el fondo, la misma regla — la diferencia entre
  pensar de golpe y pensar con matices es una cuestión de grados, no de dos mundos separados. · v4</p>
"""


PUSH_JS = r"""
(function () {
  const $ = (id) => document.getElementById(id);
  const X = [];
  for (const a of [1, -1]) for (const b of [1, -1]) for (const c of [1, -1]) X.push([a, b, c]);
  const RULES = { maj: (x) => (x[0] + x[1] + x[2] > 0 ? 1 : -1), par: (x) => x[0] * x[2] };
  const nb = [1, 1, -1];
  const D = (f, l, x) => { const u = x.slice(), d = x.slice(); u[l] = 1; d[l] = -1; return (f(u) - f(d)) / 2; };
  const smooth = (g, rho, a) => X.reduce((s, y) => s + g(y) * y.reduce((p, yi, i) => p * (yi === a[i] ? (1 + rho) / 2 : (1 - rho) / 2), 1), 0);
  const read = (f, t, a) => { let z = 0, s = 0; for (const x of X) { const w = Math.exp(t * (a[0] * x[0] + a[1] * x[1] + a[2] * x[2])); z += w; s += w * f(x); } return s / z; };
  const fmt = (v) => (Math.abs(v) < 5e-5 ? "0" : v.toFixed(4)).replace(".", ",");
  function draw() {
    const T = parseFloat($("pu-t").value), t = 1 / (3 * T), rho = Math.tanh(t), f = RULES[$("pu-rule").value];
    $("pu-t-val").textContent = "T = " + T.toFixed(2).replace(".", ",") + " · ρ = " + rho.toFixed(3).replace(".", ",");
    const names = ["izquierda", "centro", "derecha"], h = 1e-5;
    $("pu-body").innerHTML = names.map((name, l) => {
      const sm = smooth((y) => D(f, l, y), rho, nb), formula = t * (1 - rho * rho) * sm;
      const up = nb.slice(), dn = nb.slice(); up[l] += h; dn[l] -= h;
      const measured = (read(f, t, up) - read(f, t, dn)) / (2 * h);
      return "<tr><td>" + name + "</td><td>" + fmt(D(f, l, nb)) + "</td><td>" + fmt(sm) + "</td><td>" + fmt(formula) + "</td><td>" + fmt(measured) + "</td></tr>";
    }).join("");
  }
  [0, 1, 2].forEach((l) => $("pu-c" + l).addEventListener("click", () => {
    nb[l] = -nb[l];
    $("pu-c" + l).textContent = ["izquierda", "centro", "derecha"][l] + (nb[l] > 0 ? " +1" : " −1");
    draw();
  }));
  $("pu-rule").addEventListener("change", draw);
  $("pu-t").addEventListener("input", draw);
  draw();
})();
"""


VOL8_JS = r"""
(function () {
  const $ = (id) => document.getElementById(id);
  const L = 100, M = 8, G = 2 / 3, MU = 0.5, STEPS = 30;
  const fmt = (x) => (x >= 100 ? x.toFixed(0) : x >= 1 ? x.toFixed(2) : x.toPrecision(2)).replace(".", ",");
  const bits = (j) => [(j >> 2) & 1, (j >> 1) & 1, j & 1];
  const rule90 = (j) => { const b = bits(j); return b[0] ^ b[2]; };
  const index = (board, i) => (board[(i - 1 + L) % L] << 2) | (board[i] << 1) | board[(i + 1) % L];
  function weights(t, star) {
    const bs = bits(star), w = [];
    for (let j = 0; j < M; j++) { const h = bits(j).reduce((a, x, k) => a + (x !== bs[k]), 0); w.push(Math.exp((1 - 2 * h / 3) / t)); }
    const z = w.reduce((a, x) => a + x, 0); return w.map((x) => x / z);
  }
  function sample(w) { let u = Math.random(); for (let j = 0; j < M; j++) { u -= w[j]; if (u <= 0) return j; } return M - 1; }
  function run() {
    const t = parseFloat($("v8-t").value);
    $("v8-t-val").textContent = fmt(t);
    const one = (M - 1) * Math.exp(-G / t);
    $("v8-one").textContent = fmt(one);
    $("v8-step").textContent = fmt(L * one);
    $("v8-sum").textContent = fmt((MU / ((1 - MU) * (1 - MU))) * L * L * one);
    let exact = Array.from({ length: L }, () => (Math.random() < 0.5 ? 1 : 0)), sampled = exact.slice();
    let perStep = 0, sum = 0;
    for (let s = 1; s <= STEPS; s++) {
      const nextExact = exact.map((_, i) => rule90(index(exact, i)));
      const nextSampled = sampled.map((_, i) => rule90(sample(weights(t, index(sampled, i)))));
      // errors this step alone: the sampled step against the exact step from the same board
      perStep += sampled.reduce((a, _, i) => a + (rule90(sample(weights(t, index(sampled, i)))) !== rule90(index(sampled, i))), 0);
      exact = nextExact; sampled = nextSampled;
      sum += Math.pow(MU, s) * exact.reduce((a, x, i) => a + (x !== sampled[i]), 0);
    }
    $("v8-step-m").textContent = fmt(perStep / STEPS);
    $("v8-sum-m").textContent = fmt(sum);
  }
  $("v8-t").addEventListener("input", run);
  $("v8-run").addEventListener("click", run);
  run();
})();
"""


def render() -> str:
    slug = "ac-blando-lab"
    return template_base.render_lab_page(
        title="Laboratorio del autómata blando — el puente a temperatura T",

        description="Laboratorio del autómata blando: el puente entre reglas discretas y temperatura.",        body_html=LAB_BODY,
        slug=slug,
        head_css=LAB_CSS,
        body_js=f"<script>{LAB_JS}</script><script>{VOL8_JS}</script><script>{PUSH_JS}</script>",
    )


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render(), encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())