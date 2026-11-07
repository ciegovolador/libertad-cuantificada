#!/usr/bin/env python3
"""Write artifacts/web/campo-lab.html — el campo es atención ([[ref:603d8e61-c6a6-4e3f-ad64-59b56a1a0ca0]], [[ref:66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8]]–[[ref:35dbd699-649e-49cc-9e73-bf265112f2d8]], [[ref:4190e4b7-2f98-4bd1-ac26-b6b13b51217c]]).

Modelo 1 de reviews/NETLOGO_MODELS_PLAN.md. Un plano 2D con la persona p
(arrastrable) y R regiones e_i (arrastrables), cada una con una etiqueta de
"valor" V_i fija; la valencia alpha_i = <p, e_i> (producto interno como
proxy directo de la lectura Q/K de la [[ref:66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8]], con W_q=W_k=I para que
arrastrar sea legible), los pesos softmax w_i = exp(alpha_i/T)/Z, y la
conducta b = sum w_i V_i se recalculan en vivo mientras se arrastra —
[[ref:4190e4b7-2f98-4bd1-ac26-b6b13b51217c]]'s "la conducta es atención" hecha táctil: bajar T hace que
los pesos colapsen al argmax (softmax -> arg max), subir T los empareja.

Pure vanilla JS/canvas, self-contained, same theme scaffolding as
build_ac_lab.py.

Usage:
    python analysis/build_campo_lab.py
"""

from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "campo-lab.html"

LAB_CSS = r"""
  body { padding: 1.5rem 1.25rem 4rem; }
  .wrap { max-width: 1040px; margin: 0 auto; }
  h1 { font-family: var(--font-display); font-size: 1.5rem; margin: 0 0 .2em; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 76ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 76ch; }
  .layout { display: flex; gap: 1.2rem; flex-wrap: wrap; align-items: flex-start; }
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; }
  .controls { display: flex; flex-wrap: wrap; gap: .7rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=range] { width: 9em; }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent);
    color: #fff; cursor: pointer; font-size: .88rem; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  canvas { border: 1px solid var(--rule); border-radius: 6px; background: var(--code-bg); display: block;
    touch-action: none; }
  #campo { width: 100%; max-width: 560px; }
  .side { flex: 1 1 260px; min-width: 240px; }
  .weights { display: flex; flex-direction: column; gap: .4rem; margin-top: .6rem; }
  .wrow { display: flex; align-items: center; gap: .5rem; font-size: .82rem; }
  .wrow .bar { flex: 1; height: 10px; background: var(--code-bg); border-radius: 5px; overflow: hidden; }
  .wrow .fill { height: 100%; background: var(--region); }
  .note { font-size: .82rem; color: var(--muted); margin-top: .6rem; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(8em,1fr)); gap: .5rem; margin-top: .7rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.02rem; }
  a { color: var(--accent); }
  .tabs { display: flex; gap: .5rem; margin-bottom: 1rem; }
  .tabs button { padding: .5em 1em; border-radius: 8px 8px 0 0; border: 1px solid var(--rule); border-bottom: none; background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .9rem; }
  .tabs button.active { background: var(--panel); color: var(--ink); font-weight: 600; }
  .panel { display: none; }
  .panel.active { display: block; }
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

  var canvas = document.getElementById('campo'), ctx = canvas.getContext('2d');
  if (!ctx) return;
  var tSlider = document.getElementById('t-slider'), tVal = document.getElementById('t-val');
  var etaSlider = document.getElementById('eta-slider');
  var scale = 55, ox = canvas.width / 2, oy = canvas.height / 2;

  var persona, regions;

  function reset() {
    persona = {x: 0, y: 0};
    regions = [
      {x: 2.0, y: 1.2, v: [1.5, 0.2]},
      {x: -1.8, y: 1.5, v: [-1.0, 0.6]},
      {x: 0.5, y: -2.2, v: [0.2, -1.3]},
      {x: -2.0, y: -1.0, v: [-0.8, -0.6]}
    ];
    draw();
  }

  function toCanvas(x, y) { return [ox + x * scale, oy - y * scale]; }
  function toWorld(px, py) { return [(px - ox) / scale, (oy - py) / scale]; }

  function compute() {
    var T = parseFloat(tSlider.value);
    var alphas = regions.map(function (r) { return persona.x * r.x + persona.y * r.y; });
    var m = Math.max.apply(null, alphas);
    var exps = alphas.map(function (a) { return Math.exp((a - m) / T); });
    var Z = exps.reduce(function (s, e) { return s + e; }, 0);
    var w = exps.map(function (e) { return e / Z; });
    var b = [0, 0];
    regions.forEach(function (r, i) { b[0] += w[i] * r.v[0]; b[1] += w[i] * r.v[1]; });
    var H = -w.reduce(function (s, wi) { return s + (wi > 1e-12 ? wi * Math.log(wi) : 0); }, 0);
    return {alphas: alphas, w: w, Z: Z, b: b, H: H};
  }

  function draw() {
    var w = canvas.width, h = canvas.height;
    ctx.fillStyle = cssVar('--code-bg'); ctx.fillRect(0, 0, w, h);
    ctx.strokeStyle = cssVar('--rule');
    ctx.beginPath(); ctx.moveTo(0, oy); ctx.lineTo(w, oy); ctx.moveTo(ox, 0); ctx.lineTo(ox, h); ctx.stroke();

    var info = compute();

    // regions, sized by weight
    regions.forEach(function (r, i) {
      var c = toCanvas(r.x, r.y);
      ctx.fillStyle = cssVar('--wichi');
      ctx.globalAlpha = 0.35 + 0.65 * info.w[i];
      ctx.beginPath(); ctx.arc(c[0], c[1], 8 + info.w[i] * 18, 0, Math.PI * 2); ctx.fill();
      ctx.globalAlpha = 1;
      ctx.fillStyle = cssVar('--muted'); ctx.font = '11px sans-serif';
      ctx.fillText('e' + (i + 1) + ' (w=' + info.w[i].toFixed(2) + ')', c[0] + 12, c[1] - 10);
    });

    // persona
    var pc = toCanvas(persona.x, persona.y);
    ctx.fillStyle = cssVar('--accent');
    ctx.beginPath(); ctx.arc(pc[0], pc[1], 9, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = cssVar('--ink'); ctx.font = '12px sans-serif'; ctx.fillText('p', pc[0] + 12, pc[1] + 4);

    // b arrow from persona
    var bend = toCanvas(persona.x + info.b[0], persona.y + info.b[1]);
    ctx.strokeStyle = cssVar('--ochre'); ctx.lineWidth = 2.4;
    ctx.beginPath(); ctx.moveTo(pc[0], pc[1]); ctx.lineTo(bend[0], bend[1]); ctx.stroke();
    ctx.lineWidth = 1;

    updateSide(info);
  }

  function updateSide(info) {
    tVal.textContent = 'T=' + parseFloat(tSlider.value).toFixed(2);
    var box = document.getElementById('weights');
    box.innerHTML = '';
    info.w.forEach(function (wi, i) {
      var row = document.createElement('div');
      row.className = 'wrow';
      row.innerHTML = '<span>e' + (i + 1) + '</span><span class="bar"><span class="fill" style="width:' +
        (wi * 100).toFixed(1) + '%"></span></span><span>' + wi.toFixed(3) + '</span>';
      box.appendChild(row);
    });
    document.getElementById('ro-z').textContent = info.Z.toFixed(3);
    document.getElementById('ro-h').textContent = info.H.toFixed(3) + ' / ln(' + regions.length + ')=' + Math.log(regions.length).toFixed(2);
    document.getElementById('ro-b').textContent = Math.hypot(info.b[0], info.b[1]).toFixed(3);
  }

  tSlider.addEventListener('input', draw);
  document.getElementById('step-btn').addEventListener('click', function () {
    var info = compute();
    var eta = parseFloat(etaSlider.value);
    persona.x += eta * info.b[0];
    persona.y += eta * info.b[1];
    draw();
  });
  document.getElementById('reset-btn').addEventListener('click', reset);

  // tab switching for Montessori isolation: Básico shows T only; Avanzado adds η
  document.querySelectorAll('.tabs button').forEach(function(btn){
    btn.addEventListener('click', function(){
      document.querySelectorAll('.tabs button').forEach(function(b){b.classList.remove('active')});
      document.querySelectorAll('.panel').forEach(function(p){p.classList.remove('active')});
      btn.classList.add('active');
      document.getElementById('panel-'+btn.dataset.tab).classList.add('active');
      // show/hide eta field
      var etaLabel = document.querySelector('#panel-'+btn.dataset.tab + ' label[style*="display:none"]');
      if (etaLabel) etaLabel.style.display = btn.dataset.tab === 'avanzado' ? 'block' : 'none';
    });
  });

  // drag handling
  var dragging = null;
  function hitTest(px, py) {
    var pc = toCanvas(persona.x, persona.y);
    if (Math.hypot(px - pc[0], py - pc[1]) < 14) return {kind: 'persona'};
    for (var i = 0; i < regions.length; i++) {
      var c = toCanvas(regions[i].x, regions[i].y);
      if (Math.hypot(px - c[0], py - c[1]) < 20) return {kind: 'region', i: i};
    }
    return null;
  }
  function pos(evt) {
    var rect = canvas.getBoundingClientRect();
    var sx = canvas.width / rect.width, sy = canvas.height / rect.height;
    var cx = evt.touches ? evt.touches[0].clientX : evt.clientX;
    var cy = evt.touches ? evt.touches[0].clientY : evt.clientY;
    return [(cx - rect.left) * sx, (cy - rect.top) * sy];
  }
  canvas.addEventListener('mousedown', function (evt) {
    var p = pos(evt); dragging = hitTest(p[0], p[1]);
  });
  window.addEventListener('mousemove', function (evt) {
    if (!dragging) return;
    var p = pos(evt); var wpt = toWorld(p[0], p[1]);
    if (dragging.kind === 'persona') { persona.x = wpt[0]; persona.y = wpt[1]; }
    else { regions[dragging.i].x = wpt[0]; regions[dragging.i].y = wpt[1]; }
    draw();
  });
  window.addEventListener('mouseup', function () { dragging = null; });

  reset();
})();
"""

LAB_BODY = r"""
<h1>Laboratorio del campo</h1>
<p class="eli5">¿Alguna vez giraste la cabeza hacia lo que más te llamó la atención en una
fiesta llena de gente? Eso es exactamente lo que vas a manejar acá: la bolita
<span style="color:var(--accent)">●</span> sos vos; las bolitas
<span style="color:var(--wichi)">●</span> son las cosas que compiten por tu atención.</p>
<p class="note" style="max-width:70ch">Empezá acá: arrastrá la bolita
<span style="color:var(--accent)">●</span> (vos) más cerca de una de las
<span style="color:var(--wichi)">●</span> (una cosa que te llama la atención) y mirá cómo
cambian los pesos de la derecha — después probá "Dar un paso".</p>
<p class="sub">[[ref:794b329a-77e5-4c7e-ad97-6d70d7634ea3]]–[[ref:71c3ff50-b662-4b20-a910-4687d21959e8]], [[ref:66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8]] y [[ref:35dbd699-649e-49cc-9e73-bf265112f2d8]], [[ref:4190e4b7-2f98-4bd1-ac26-b6b13b51217c]]: la conducta <var>b = (V·N)/C</var>
es, sin cambiar nada, la atención de producto escalar escalado. Arrastrá la persona
<span style="color:var(--accent)">●</span> y las regiones <span style="color:var(--wichi)">●</span>
— la valencia α<sub>i</sub> = ⟨p, e<sub>i</sub>⟩ (con W<sub>q</sub>=W<sub>k</sub>=I) decide
los pesos w<sub>i</sub> por softmax, y la conducta b (flecha dorada) es su promedio pesado
de los valores V<sub>i</sub>.</p>

<div class="layout">
  <div class="card">
    <div class="controls">
      <label>Temperatura T <input type="range" id="t-slider" min="0.05" max="4" step="0.05" value="1"></label>
      <span id="t-val" class="note" style="margin:0"></span>
      <label style="display:none;">η — tamaño del paso <input type="range" id="eta-slider" min="0" max="0.6" step="0.02" value="0.15"></label>
      <button class="act" id="step-btn">Dar un paso</button>
      <button class="act secondary" id="reset-btn">Reiniciar</button>
    </div>
    <canvas id="campo" width="560" height="480" role="img" aria-label="Tablero del campo: la bolita (persona) se mueve por la dirección de conducta b en un campo de seis competidores"></canvas>
    <p class="note">Click y arrastrá cualquier punto. "Paso" mueve la persona en la dirección
    de b — con T bajo colapsa hacia la región más afín (argmax); con T alto reparte el paso
    entre varias.</p>
  </div>
  <div class="side card">
    <h3 style="margin:0 0 .4em;font-size:1rem;">Pesos w<sub>i</sub> (softmax)</h3>
    <div class="weights" id="weights"></div>
    <div class="readout">
      <div title="Qué tan repartida está la atención: cero = fija en una sola región, máximo = pareja entre todas.">Atención repartida (H) <b id="ro-h">—</b></div>
    </div>
    <p class="note">La entropía H(w) mide cuán repartida está la atención ([[ref:ab92906d-5b40-408a-b2e0-c4d40190b7fa]]): 0 =
    colapsada en una región, log R = uniforme.</p>
  </div>
</div>


<div class="card" id="vol5" style="margin-top:1.5rem">
<h2 style="margin:0 0 .3em;font-size:1.15rem;">Una persona sola, en una dimensión</h2>
<p class="note" style="max-width:70ch">Un ejemplo para correr: dos regiones
con claves +1 y −1, la consulta es tu estado p, la temperatura es 1, y el valor de cada región es c
veces su clave. La conducta es b = c·tanh p, y cada paso suma η·b al estado. La energía libre es
F = ln(2 cosh p). Probá c = −1, η = 0,25 desde p = 2: el estado baja a 1,76, 1,52, 1,30…</p>
<div class="controls">
  <label>c, el lazo <input type="range" id="v5-c" min="-1.5" max="1.5" step="0.05" value="-1"></label>
  <span id="v5-c-val" class="note" style="margin:0"></span>
  <label>η, el paso <input type="range" id="v5-eta" min="0.05" max="2.5" step="0.05" value="0.25"></label>
  <span id="v5-eta-val" class="note" style="margin:0"></span>
  <label>p al arrancar <input type="range" id="v5-p0" min="-3" max="3" step="0.1" value="2"></label>
  <span id="v5-p0-val" class="note" style="margin:0"></span>
</div>
<div class="readout">
  <div>El lazo <b id="v5-loop">—</b></div>
  <div>Llegada garantizada ([[ref:f642847a-f06b-420c-9f9a-ce45ff377422]]) si η &lt; <b id="v5-bound">—</b></div>
  <div>Lo que pasa en 20 pasos <b id="v5-verdict">—</b></div>
</div>
<table class="steps" id="v5-table" style="margin-top:.6em"><thead><tr><th>paso</th><th>p</th><th>F = ln(2 cosh p)</th></tr></thead><tbody></tbody></table>
<p class="note" style="max-width:70ch">La garantía es una condición suficiente: el ejemplo llega
también con pasos más grandes, y la simulación muestra dónde. Con c &gt; 0 el lazo expande y la
energía libre sólo sube: nadie se acerca al origen.</p>
</div>

<p class="sub">Esto es lo que sentís cuando algo te llama la atención sin que lo decidas:
varias cosas compiten por vos, una "gana" más que las otras, y eso empuja lo que hacés
después — antes de que puedas ponerlo en palabras.</p>
"""


VOL5_JS = r"""
(function () {
  const $ = (id) => document.getElementById(id);
  const fmt = (x) => (Math.abs(x) < 1e-3 && x !== 0 ? x.toExponential(1) : x.toFixed(3)).replace(".", ",");
  function run() {
    const c = parseFloat($("v5-c").value), eta = parseFloat($("v5-eta").value), p0 = parseFloat($("v5-p0").value);
    $("v5-c-val").textContent = fmt(c); $("v5-eta-val").textContent = fmt(eta); $("v5-p0-val").textContent = fmt(p0);
    const orbit = [p0];
    for (let k = 0; k < 20; k++) { const p = orbit[orbit.length - 1]; orbit.push(p + eta * c * Math.tanh(p)); }
    $("v5-loop").textContent = c < 0 ? "disipa (c < 0)" : c > 0 ? "expande (c > 0)" : "es nulo";
    // Resultado 2 in this example: kappa = |c|, ||W|| = |c|, R_C = 1, so eta < min{1/(2|c|), 1/(2|c|)}
    $("v5-bound").textContent = c < 0 ? fmt(1 / (2 * Math.abs(c))) : "no hay garantía";
    const last = orbit[orbit.length - 1];
    $("v5-verdict").textContent = !isFinite(last) || Math.abs(last) > 1e6 ? "se escapa"
      : Math.abs(last) < 1e-2 ? "llega al origen (p₂₀ = " + fmt(last) + ")" : "no llega (p₂₀ = " + fmt(last) + ")";
    const rows = orbit.filter((_, k) => k <= 5 || k === 20).map((p, i, a) => {
      const k = i <= 5 ? i : 20;
      return "<tr><td>" + k + "</td><td>" + fmt(p) + "</td><td>" + fmt(Math.log(2 * Math.cosh(p))) + "</td></tr>";
    });
    $("v5-table").querySelector("tbody").innerHTML = rows.join("");
  }
  ["v5-c", "v5-eta", "v5-p0"].forEach((id) => $(id).addEventListener("input", run));
  run();
})();
"""


def render() -> str:
    slug = "campo-lab"
    entry = template_base.nav_map.entry_for(slug)
    nxt = template_base.nav_map.next_slug(slug)
    prv = template_base.nav_map.prev_slug(slug)

    next_link = (
        f'<a href="{nxt}.html">Siguiente en la ruta → {template_base.nav_map.entry_for(nxt)["title"]}</a>'
        if nxt
        else ""
    )
    prev_link = f'<a href="{prv}.html">← {template_base.nav_map.entry_for(prv)["title"]}</a>' if prv else ""

    footer = (
        '<p class="note">'
        + (prev_link + " · " if prev_link else "")
        + (next_link + " · " if next_link else "")
        + f'<a href="paper.html#{entry["paper_anchor"]}">volver a su sección del paper</a> · '
        + '<a href="paper.html#apéndice-i-glosario-de-términos-externos">glosario</a>'
        + " · v4 e090223</p>"
    )

    return template_base.render_lab_page(
        title="Laboratorio del campo — la conducta es atención",

        description="Laboratorio del campo: el escenario base de Libertad cuantificada.",        body_html=LAB_BODY,
        slug=slug,
        head_css=LAB_CSS,
        body_js=f"<script>{LAB_JS}</script><script>{VOL5_JS}</script>",
        footer_html=footer,
    )


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render(), encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())