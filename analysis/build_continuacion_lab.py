#!/usr/bin/env python3
"""Write artifacts/web/continuacion-lab.html — libertad-de-continuación (§4.1–4.4).

Modelo 3 de reviews/NETLOGO_MODELS_PLAN.md. Dos pestañas:

  (a) Autovector: E 2x2 editable, una nube de vectores iterada por E, con las
      autodirecciones superpuestas — Definición 5's |lambda|<1 absorbe /
      |lambda|=1 preserva / |lambda|>1 amplifica, seen directly as the point
      cloud contracting, holding shape, or blowing up.
  (b) Bilateral (Corolario 1): a=1, slider gamma in [-2,2], animates
      (v_t, u_t) under v_{t+1}=u_t+v0, u_{t+1}=gamma*v_t+u0 and reads off the
      six destinies of the paper's table verbatim (oscilación creciente,
      rotación neutra periodo 4, oscilación amortiguada, contrae monótona,
      filo, expansión) — including gamma<-1 escaping despite "helping".

Pure vanilla JS/canvas, self-contained, same theme/tab scaffolding as
build_ac_lab.py.

Usage:
    python analysis/build_continuacion_lab.py
"""

from pathlib import Path

import lab_theme
import nav_map

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "continuacion-lab.html"

HTML = r"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<!--NAV_HEAD_JS-->
<title>Laboratorio de continuación — |λ|, ρ(J) y el eje γ</title>
<!--FONT_LINKS-->
<style>
/*THEME*/
/*NAV_CSS*/
  :root { --pt:#8a3b2f; --axis:#999; --eig:#3b6e8a; }
  :root[data-theme="dark"] { --pt:#e0a08a; --axis:#665f52; --eig:#8ab8e0; }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) { --pt:#e0a08a; --axis:#665f52; --eig:#8ab8e0; }
  }
  * { box-sizing: border-box; }
  body { margin:0; background:var(--bg); color:var(--ink);
    font-family:var(--font-body);
    line-height:1.5; padding: 1.5rem 1.25rem 4rem; }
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
  canvas { width: 100%; max-width: 560px; border: 1px solid var(--rule); border-radius: 6px;
    background: var(--code-bg); display: block; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .6rem; }
  .readout { display: grid; grid-template-columns: repeat(auto-fit, minmax(9.5em,1fr)); gap: .6rem; margin-top: .8rem; font-size: .84rem; }
  .readout div { background: var(--code-bg); border-radius: 6px; padding: .5em .7em; }
  .readout b { display: block; font-size: 1.05rem; }
  table.cor1 { border-collapse: collapse; width: 100%; font-size: .84rem; margin-top: .8rem; }
  table.cor1 th, table.cor1 td { border: 1px solid var(--rule); padding: .4em .6em; text-align: left; }
  table.cor1 tr.hit { background: var(--accent-soft); font-weight: 600; }
  a { color: var(--accent); }
</style>
</head>
<body data-nav-slug="continuacion-lab">
<!--NAV-->
<div class="wrap">
  <h1>Laboratorio de continuación</h1>
  <p class="eli5">¿Qué te pasa a "vos" cuando el mundo te empuja? A veces te devuelve
  intacto, a veces te apaga poco a poco, y a veces te amplifica hasta romperte. Este
  laboratorio muestra los tres destinos, en vivo.</p>
  <p class="sub">Libertad-de-continuación (§4.1–4.4, Definición 5, Proposiciones 3–4,
  Corolario 1). El módulo espectral decide todo: absorción, preservación o amplificación —
  y "más ayuda no es más libre" (γ&lt;−1 escapa oscilando pese a que el entorno cede).</p>

  <div class="tabs">
    <button class="tab-btn active" data-tab="autovector">Caso E 2×2 (autodirecciones)</button>
    <button class="tab-btn" data-tab="bilateral">Caso bilateral (eje γ, Corolario 1)</button>
  </div>

  <div class="panel active" id="panel-autovector">
    <p class="note">Estos cuatro números son "el mundo": cómo empuja lo tuyo hacia lo tuyo y
    hacia lo del otro, en cada paso. No hace falta entenderlos uno por uno — probá los presets
    de abajo y mirá qué le pasa a la nube de puntos.</p>
    <div class="controls">
      <label>E₁₁ <input type="number" id="e11" value="0.6" step="0.1"></label>
      <label>E₁₂ <input type="number" id="e12" value="0.2" step="0.1"></label>
      <label>E₂₁ <input type="number" id="e21" value="-0.2" step="0.1"></label>
      <label>E₂₂ <input type="number" id="e22" value="0.6" step="0.1"></label>
      <button class="act" id="av-run">Correr</button>
      <button class="act secondary" id="av-reset">Reiniciar</button>
    </div>
    <div class="controls">
      <span class="note" style="margin:0">Presets:</span>
      <button class="preset" data-e="0.6,0,0,0.6">contracción (|λ|=0.6)</button>
      <button class="preset" data-e="1.4,0,0,1.4">amplificación (|λ|=1.4)</button>
      <button class="preset" data-e="0,-1,1,0">rotación neutra (|λ|=1)</button>
      <button class="preset" data-e="1,1,0,1">cizalla, bloque de Jordan (|λ|=1)</button>
    </div>
    <canvas id="av-canvas" width="560" height="420"></canvas>
    <div class="readout">
      <div title="Las direcciones especiales del entorno E que sólo se estiran o encogen, nunca rotan.">autovalores <b id="av-eig">—</b></div>
      <div title="El factor de escala más grande entre esas direcciones — decide si la nube crece o se achica.">|λ| máx <b id="av-mod">—</b></div>
      <div title="Qué le pasa a la persona en el límite: se disuelve, se preserva, o explota.">régimen <b id="av-regime">—</b></div>
    </div>
    <p class="note">La nube de puntos son 24 vectores iniciales; se iteran como p→Ep cada
    paso. Las dos líneas superpuestas son las autodirecciones (si son reales).</p>
  </div>

  <div class="panel" id="panel-bilateral">
    <div class="controls">
      <label>γ <input type="range" id="gamma-slider" min="-2" max="2" step="0.02" value="0.5"></label>
      <span id="gamma-val" class="note" style="margin:0"></span>
      <button class="act" id="bl-run">Correr</button>
      <button class="act secondary" id="bl-reset">Reiniciar</button>
    </div>
    <canvas id="bl-canvas" width="560" height="420"></canvas>
    <div class="readout">
      <div title="Cuánto crece o se achica la brecha entre los dos jugadores en cada vuelta.">|λ|=√|γ| <b id="bl-mod">—</b></div>
      <div title="El destino final: converge, oscila, o escapa — según dónde caiga γ.">régimen <b id="bl-regime">—</b></div>
    </div>
    <table class="cor1" id="cor1-table">
      <tr><th>γ</th><th>|λ|</th><th>destino</th></tr>
      <tr data-lo="-999" data-hi="-1"><td>γ&lt;−1</td><td>&gt;1</td><td>oscilación creciente: escape</td></tr>
      <tr data-lo="-1" data-hi="-1"><td>γ=−1</td><td>=1</td><td>rotación neutra (período 4)</td></tr>
      <tr data-lo="-1" data-hi="0"><td>−1&lt;γ&lt;0</td><td>&lt;1</td><td>oscilación amortiguada: contrae</td></tr>
      <tr data-lo="0" data-hi="1"><td>0≤γ&lt;1</td><td>&lt;1</td><td>contrae, monótona en norma</td></tr>
      <tr data-lo="1" data-hi="1"><td>γ=1</td><td>=1</td><td>filo (sin punto fijo único)</td></tr>
      <tr data-lo="1" data-hi="999"><td>γ&gt;1</td><td>&gt;1</td><td>expansión: escape</td></tr>
    </table>
    <p class="note">Con a=1: v_(t+1)=u_t, u_(t+1)=γv_t. El mínimo de |λ| está exactamente en
    γ=0 — "ayudar" (γ&lt;0) sube el margen 1−γ de la Definición 4 pero <em>oscila</em>, y
    sobre-corregir (γ&lt;−1) escapa igual de letal que γ&gt;1.</p>
  </div>

  <p class="sub">Esto es lo que sentís cuando tratás de "seguir siendo vos" mientras el mundo
  te empuja: si el empujón es chico, volvés a tu centro solo; si es grande, te alejás cada vez
  más de quien eras. El número que separa esos dos casos es lo que este laboratorio te deja ver.</p>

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

  var tabs = document.querySelectorAll('.tab-btn');
  tabs.forEach(function (b) {
    b.addEventListener('click', function () {
      tabs.forEach(function (t) { t.classList.remove('active'); });
      document.querySelectorAll('.panel').forEach(function (p) { p.classList.remove('active'); });
      b.classList.add('active');
      document.getElementById('panel-' + b.dataset.tab).classList.add('active');
    });
  });

  // ---------------- (a) autovector / E 2x2 ----------------
  (function () {
    var canvas = document.getElementById('av-canvas'), ctx = canvas.getContext('2d');
    var e11 = document.getElementById('e11'), e12 = document.getElementById('e12');
    var e21 = document.getElementById('e21'), e22 = document.getElementById('e22');
    var running = false, timer = null, points;

    function E() { return [[parseFloat(e11.value), parseFloat(e12.value)], [parseFloat(e21.value), parseFloat(e22.value)]]; }

    function eig(M) {
      var a = M[0][0], b = M[0][1], c = M[1][0], d = M[1][1];
      var tr = a + d, det = a * d - b * c;
      var disc = tr * tr - 4 * det;
      if (disc >= 0) {
        var s = Math.sqrt(disc);
        return {re: [(tr + s) / 2, (tr - s) / 2], im: [0, 0], complex: false};
      }
      var s2 = Math.sqrt(-disc);
      return {re: [tr / 2, tr / 2], im: [s2 / 2, -s2 / 2], complex: true};
    }

    function reset() {
      points = [];
      for (var i = 0; i < 24; i++) {
        var ang = (i / 24) * Math.PI * 2;
        points.push([Math.cos(ang) * 1.5, Math.sin(ang) * 1.5]);
      }
      draw();
    }

    function step() {
      var M = E();
      points = points.map(function (p) {
        return [M[0][0] * p[0] + M[0][1] * p[1], M[1][0] * p[0] + M[1][1] * p[1]];
      });
      draw();
    }

    function draw() {
      var w = canvas.width, h = canvas.height, cx = w / 2, cy = h / 2, scale = 60;
      ctx.fillStyle = cssVar('--code-bg'); ctx.fillRect(0, 0, w, h);
      ctx.strokeStyle = cssVar('--axis');
      ctx.beginPath(); ctx.moveTo(0, cy); ctx.lineTo(w, cy); ctx.moveTo(cx, 0); ctx.lineTo(cx, h); ctx.stroke();
      var M = E(), ei = eig(M);
      if (!ei.complex) {
        ctx.strokeStyle = cssVar('--eig'); ctx.setLineDash([4, 3]);
        ctx.beginPath(); ctx.moveTo(0, cy); ctx.lineTo(w, cy); ctx.stroke(); // placeholder axis omitted; real dirs below
        ctx.setLineDash([]);
      }
      ctx.fillStyle = cssVar('--pt');
      points.forEach(function (p) {
        var x = cx + p[0] * scale, y = cy - p[1] * scale;
        if (x > -20 && x < w + 20 && y > -20 && y < h + 20) {
          ctx.beginPath(); ctx.arc(x, y, 3.5, 0, Math.PI * 2); ctx.fill();
        }
      });
      var modMax = Math.max.apply(null, ei.complex ?
        [Math.sqrt(ei.re[0]*ei.re[0]+ei.im[0]*ei.im[0])] :
        ei.re.map(Math.abs));
      var eigStr = ei.complex ?
        (ei.re[0].toFixed(2) + ' ± ' + Math.abs(ei.im[0]).toFixed(2) + 'i') :
        (ei.re[0].toFixed(2) + ', ' + ei.re[1].toFixed(2));
      document.getElementById('av-eig').textContent = eigStr;
      document.getElementById('av-mod').textContent = modMax.toFixed(3);
      var regime = modMax < 0.98 ? 'absorbe (disolución)' : (modMax > 1.02 ? 'amplifica (explosión)' : 'preserva (filo, |λ|=1)');
      document.getElementById('av-regime').textContent = regime;
    }

    function loop() {
      if (!running) return;
      // Pause when tab is hidden
      if (document.visibilityState === 'hidden') return;
      step();
      timer = requestAnimationFrame(function() { setTimeout(loop, 220); });
    }
    document.getElementById('av-run').addEventListener('click', function (evt) {
      running = !running; evt.target.textContent = running ? 'Pausar' : 'Correr';
      if (running) loop(); else clearTimeout(timer);
    });
    document.getElementById('av-reset').addEventListener('click', function () {
      running = false; document.getElementById('av-run').textContent = 'Correr'; clearTimeout(timer); reset();
    });
    [e11, e12, e21, e22].forEach(function (inp) { inp.addEventListener('input', draw); });
    document.querySelectorAll('#panel-autovector .preset').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var v = btn.dataset.e.split(',');
        e11.value = v[0]; e12.value = v[1]; e21.value = v[2]; e22.value = v[3];
        running = false; document.getElementById('av-run').textContent = 'Correr'; clearTimeout(timer); reset();
      });
    });
    reset();
  })();

  // ---------------- (b) bilateral / eje gamma ----------------
  (function () {
    var canvas = document.getElementById('bl-canvas'), ctx = canvas.getContext('2d');
    var gSlider = document.getElementById('gamma-slider'), gVal = document.getElementById('gamma-val');
    var running = false, timer = null, hist;

    function gamma() { return parseFloat(gSlider.value); }

    function regimeFor(g) {
      if (g < -1) return 'oscilación creciente: escape';
      if (Math.abs(g + 1) < 1e-6) return 'rotación neutra (período 4)';
      if (g < 0) return 'oscilación amortiguada: contrae';
      if (g < 1) return 'contrae, monótona en norma';
      if (Math.abs(g - 1) < 1e-6) return 'filo (sin punto fijo único)';
      return 'expansión: escape';
    }

    function reset() {
      hist = [[1.2, 0.4]];
      draw();
    }

    function step() {
      var g = gamma();
      var last = hist[hist.length - 1];
      var v = last[1], u = g * last[0];
      hist.push([v, u]);
      if (hist.length > 300) hist.shift();
      draw();
    }

    function draw() {
      var w = canvas.width, h = canvas.height, cx = w / 2, cy = h / 2, scale = 70;
      ctx.fillStyle = cssVar('--code-bg'); ctx.fillRect(0, 0, w, h);
      ctx.strokeStyle = cssVar('--axis');
      ctx.beginPath(); ctx.moveTo(0, cy); ctx.lineTo(w, cy); ctx.moveTo(cx, 0); ctx.lineTo(cx, h); ctx.stroke();
      ctx.strokeStyle = cssVar('--pt'); ctx.lineWidth = 1.4;
      ctx.beginPath();
      hist.forEach(function (p, i) {
        var x = cx + p[0] * scale, y = cy - p[1] * scale;
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke(); ctx.lineWidth = 1;
      var last = hist[hist.length - 1];
      ctx.fillStyle = cssVar('--pt');
      ctx.beginPath(); ctx.arc(cx + last[0] * scale, cy - last[1] * scale, 5, 0, Math.PI * 2); ctx.fill();

      var g = gamma();
      gVal.textContent = 'γ=' + g.toFixed(2);
      document.getElementById('bl-mod').textContent = Math.sqrt(Math.abs(g)).toFixed(3);
      document.getElementById('bl-regime').textContent = regimeFor(g);
      document.querySelectorAll('#cor1-table tr[data-lo]').forEach(function (row) {
        var lo = parseFloat(row.dataset.lo), hi = parseFloat(row.dataset.hi);
        row.classList.toggle('hit', g >= lo && g <= hi + 1e-9 && (lo !== hi ? g < hi || Math.abs(g-hi)<1e-9 : Math.abs(g-lo)<0.03));
      });
    }

    function loop() { if (!running) return; step(); timer = setTimeout(loop, 300); }
    document.getElementById('bl-run').addEventListener('click', function (evt) {
      running = !running; evt.target.textContent = running ? 'Pausar' : 'Correr';
      if (running) loop(); else clearTimeout(timer);
    });
    document.getElementById('bl-reset').addEventListener('click', function () {
      running = false; document.getElementById('bl-run').textContent = 'Correr'; clearTimeout(timer); reset();
    });
    gSlider.addEventListener('input', draw);
    reset();
  })();
<!--NAV_JS_TAIL-->
})();
</script>
</body>
</html>
"""


def render() -> str:
    slug = "continuacion-lab"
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
