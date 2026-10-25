#!/usr/bin/env python3
"""Write artifacts/web/attention-lab.html — laboratorio de atención codificador-decodificador.

Visualizes the encoder-decoder attention mechanism from [[ref:66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8]] / [[ref:4190e4b7-2f98-4bd1-ac26-b6b13b51217c]].
Shows encoder self-attention, cross-attention, and decoder self-attention with
interactive step-through visualization.

Uses shared components: Heatmap, TourEngine, ExportManager.
"""

from pathlib import Path

import lab_theme
import nav_map
import paper_refs
import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "attention-lab.html"

HTML = r"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="theme-color" content="#fbfaf7">
<meta name="description" content="Laboratorio de atención codificador-decodificador: la atención como variable de libertad.">
<meta property="og:title" content="Laboratorio de atención codificador-decodificador — Libertad cuantificada">
<meta property="og:description" content="Laboratorio de atención codificador-decodificador: la atención como variable de libertad.">
<meta property="og:type" content="website">
<meta property="og:locale" content="es_ES">
<!--NAV_HEAD_JS-->
<title>Laboratorio de atención codificador-decodificador — Libertad cuantificada</title>
<!--FONT_LINKS-->
<link rel="stylesheet" href="site.css">
<style>
  body { padding: 1.5rem 1.25rem 4rem; }
  .wrap { max-width: 1100px; margin: 0 auto; }
  h1 { font-family: var(--font-display); font-size: 1.5rem; margin: 0 0 .2em; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 70ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 70ch; }
  .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem; }
  @media (max-width: 900px) { .grid { grid-template-columns: 1fr; } }
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; }
  .controls { display: flex; flex-wrap: wrap; gap: .7rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=number] { width: 4.5em; min-width: 44px; padding: .3em .4em; border-radius: 6px; border: 1px solid var(--rule); background: var(--bg); color: var(--ink); }
  select { min-width: 44px; padding: .3em .5em; border-radius: 6px; border: 1px solid var(--rule); background: var(--bg); color: var(--ink); }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent); color: #fff; cursor: pointer; font-size: .88rem; min-width: 44px; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  button.act:hover { opacity: .88; }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg); color: var(--ink); cursor: pointer; font-size: .82rem; }
  .preset:hover { background: var(--accent-soft); }
  .attention-panel { margin-bottom: 1.5rem; }
  .attention-panel h3 { margin: 0 0 .6rem; font-size: 1rem; color: var(--ink); }
  .heatmap-wrap { position: relative; }
  .heatmap-canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--panel); display: block; touch-action: none; }
  .heatmap-labels { display: flex; justify-content: space-between; font-size: .7rem; color: var(--muted); margin-top: .4rem; }
  .controls-row { display: flex; gap: .6rem; flex-wrap: wrap; align-items: center; margin-bottom: .8rem; }
  .step-controls { display: flex; gap: .4rem; }
  .step-btn { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--code-bg); color: var(--ink); cursor: pointer; font-size: .88rem; min-width: 44px; min-height: 44px; }
  .step-btn:hover { background: var(--accent-soft); }
  .step-btn:disabled { opacity: .4; cursor: not-allowed; }
  .results { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: .8rem; margin-top: 1rem; }
  .result-item { background: var(--code-bg); border: 1px solid var(--rule); border-radius: 6px; padding: .8rem 1rem; }
  .result-label { display: block; font-size: .78rem; color: var(--muted); margin-bottom: .3rem; }
  .result-value { font-family: var(--font-display); font-size: 1.1rem; color: var(--ink); }
  .note { font-size: .82rem; color: var(--muted); margin-top: .8rem; }
  .warning-banner { background: var(--verdict-escape-soft); border: 1px solid var(--verdict-escape-text); border-radius: 6px; padding: .6rem 1rem; margin-bottom: 1rem; font-size: .85rem; color: var(--verdict-escape-text); }
  a { color: var(--accent); }
  .tabs { display: flex; gap: .5rem; margin-bottom: 1rem; }
  .tabs button { padding: .5em 1em; border-radius: 8px 8px 0 0; border: 1px solid var(--rule); border-bottom: none; background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .9rem; min-height: 44px; display: inline-flex; align-items: center; justify-content: center; }
  .tabs button.active { background: var(--panel); color: var(--ink); font-weight: 600; }
  .panel { display: none; }
  .panel.active { display: block; }
  @media (max-width: 640px) {
    body { padding: 1.25rem .75rem 3.5rem; }
    h1 { font-size: 1.3rem; }
    .tabs { flex-wrap: wrap; }
    input[type=range] { width: 100%; }
    .readout { grid-template-columns: repeat(2, 1fr); }
  }
/*__REGISTER_CSS__*/
</style>
</head>
<body data-nav-slug="attention-lab">
<a class="skip-link" href="#contenido">Saltar al contenido</a>
<!--NAV-->
<div class="wrap" id="contenido" tabindex="-1">
  <!--KICKER-->
  <h1>Laboratorio de atención codificador-decodificador</h1>
  <p class="eli5">El codificador lee la entrada; el decodificador escribe la salida paso a paso, mirando lo que el codificador vio — así es como el traductor o el generador de texto decide qué escribir a continuación.
  <p class="sub">Basado en <strong>[[ref:66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8]]</strong> y <strong>[[ref:4190e4b7-2f98-4bd1-ac26-b6b13b51217c]]</strong>: la atención de producto escalar escalado <var>softmax(QK<sup>⊤</sup>/T)V</var> es exactamente la conducta <var>b = f(P,E)</var> del campo de Lewin. Este lab visualiza los tres bloques: autoatención del codificador, atención cruzada y autoatención del decodificador.
  <div class="warning-banner">⚠ Este laboratorio muestra la arquitectura codificador-decodificador. La identidad conducta=atención ([[ref:794b329a-77e5-4c7e-ad97-6d70d7634ea3]]) está demostrada; la estabilidad rápida de la instancia softmax libre ([[ref:e2d1392b-3925-4686-b533-e54eed710af3]]) queda abierta.
  <div class="tabs" style="display:flex; gap:.5rem; margin-bottom:1rem;">
    <button class="tab-btn active" data-tab="enc">Codificador</button>
    <button class="tab-btn" data-tab="cross">Cross</button>
    <button class="tab-btn" data-tab="dec">Decodificador</button>
  </div>
  <div class="grid">
    <div class="panel active" id="panel-enc">
      <h3>Autoatención del codificador</h3>
      <div class="controls-row">
        <label>Longitud <input type="number" id="enc-len" min="4" max="32" value="8"></label>
        <label>Heads <input type="number" id="enc-heads" min="1" max="8" value="4"></label>
        <label>Temperatura <input type="number" id="enc-temp" min="0.1" max="5" step="0.1" value="1.0"></label>
      </div>
      <div class="heatmap-wrap">
        <canvas class="heatmap-canvas" id="enc-heatmap" width="480" height="480" role="img" aria-label="Mapa de atención del codificador: pesos softmax entre posiciones query y key"></canvas>
        <div class="heatmap-labels"><span>Query positions</span><span>Key positions</span></div>
      </div>
    </div>
    <div class="panel" id="panel-cross">
      <h3>Atención cruzada (codificador → decodificador)</h3>
      <div class="controls-row">
        <label>Largo del decodificador <input type="number" id="cross-dec-len" min="4" max="24" value="6"></label>
        <label>Largo del codificador <input type="number" id="cross-enc-len" min="4" max="24" value="8"></label>
        <label>Heads <input type="number" id="cross-heads" min="1" max="8" value="4"></label>
      </div>
      <div class="heatmap-wrap">
        <canvas class="heatmap-canvas" id="cross-heatmap" width="480" height="360" role="img" aria-label="Mapa de atención cruzada entre posiciones del decodificador y del codificador"></canvas>
        <div class="heatmap-labels"><span>Consultas del decodificador</span><span>Claves del codificador</span></div>
      </div>
    </div>
    <div class="panel" id="panel-dec">
      <h3>Autoatención del decodificador (causal)</h3>
      <div class="controls-row">
        <label>Largo del decodificador <input type="number" id="dec-len" min="4" max="24" value="6"></label>
        <label>Heads <input type="number" id="dec-heads" min="1" max="8" value="4"></label>
        <label>Temperatura <input type="number" id="dec-temp" min="0.1" max="5" step="0.1" value="1.0"></label>
      </div>
      <div class="heatmap-wrap">
        <canvas class="heatmap-canvas" id="dec-heatmap" width="480" height="480" role="img" aria-label="Mapa de atención del decodificador: pesos softmax con enmascaramiento causal"></canvas>
        <div class="heatmap-labels"><span>Query positions</span><span>Key positions</span></div>
      </div>
    </div>
  </div>

  <div class="card">
    <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Paso a paso (step-through)</h3>
    <div class="controls-row">
      <button class="step-btn" id="step-prev" disabled>← Anterior</button>
      <button class="step-btn" id="step-next">Siguiente →</button>
      <span style="margin-left:auto; font-size:.85rem; color:var(--muted);" id="step-counter">Paso 0 / 0</span>
    </div>
    <div class="step-controls" style="margin-top:.6rem; display:flex; gap:.4rem; flex-wrap:wrap;">
      <label>Capa <input type="number" id="step-layer" min="0" max="5" value="0" style="width:4em;"></label>
      <label>Head <input type="number" id="step-head" min="0" max="7" value="0" style="width:4em;"></label>
      <label><input type="checkbox" id="step-show-weights"> Mostrar pesos</label>
    </div>
    <div id="step-display" style="margin-top:.8rem; min-height:60px; background:var(--code-bg); border:1px solid var(--rule); border-radius:6px; padding:1rem; font-family:monospace; font-size:.8rem; color:var(--ink); white-space:pre-wrap;">Selecciona un paso para ver los pesos de atención.</div>
  </div>

  <div class="card">
    <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Exportar</h3>
    <div class="controls">
      <button class="act" id="export-json-btn">JSON</button>
      <button class="act secondary" id="export-csv-btn">CSV</button>
      <button class="act secondary" id="export-nb-btn">Notebook (.ipynb)</button>
      <button class="act secondary" id="export-obs-btn">Observable</button>
    </div>
  </div>

  <div class="card">
    <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Insertar en tu web</h3>
    <div class="controls">
      <button class="act secondary" id="copy-iframe-btn">Copiar iframe</button>
      <button class="act secondary" id="copy-wc-btn">Copiar Web Component</button>
    </div>
    <textarea id="embed-code" style="width:100%; min-height:80px; margin-top:.5rem; font-family:monospace; font-size:.75rem; padding:.5rem; background:var(--code-bg); border:1px solid var(--rule); border-radius:6px; color:var(--ink);" readonly></textarea>
  </div>
</div>
<!--FOOTER-->
<script>
(function () {
  var canvases = document.querySelectorAll('canvas');
  for (var i = 0; i < canvases.length; i++) {
    var c = canvases[i];
    var ok = false;
    try { ok = !!c.getContext('2d'); } catch (e) { ok = false; }
    if (!ok) {
      c.style.display = 'none';
      var fb = document.createElement('div');
      fb.className = 'canvas-fallback';
      fb.textContent = 'Este laboratorio necesita un navegador con soporte de canvas 2D.';
      c.parentNode.insertBefore(fb, c.nextSibling);
    }
  }
})();
(function () {
  var ICONS = {
    play: '<svg class="btn-ic" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M8 5.5v13l11-6.5z" fill="currentColor"/></svg>',
    pause: '<svg class="btn-ic" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="7" y="6" width="3.6" height="12" rx="1" fill="currentColor"/><rect x="13.4" y="6" width="3.6" height="12" rx="1" fill="currentColor"/></svg>',
    reset: '<svg class="btn-ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false"><path d="M4 12a8 8 0 1 1 2.34 5.66"/><path d="M4 4v5h5"/></svg>',
    step: '<svg class="btn-ic" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M6 6v12l7-6z" fill="currentColor"/><path d="M15.5 6v12" stroke="currentColor" stroke-width="2.2"/></svg>'
  };
  function iconFor(btn) {
    var id = btn.id || '';
    if (/reset|clear/.test(id) || /reiniciar|limpiar/.test(btn.textContent)) return ICONS.reset;
    if (/step/.test(id) || /dar un paso|^paso/.test(btn.textContent.trim())) return ICONS.step;
    if (/pause|pausar/.test(btn.textContent)) return ICONS.pause;
    if (/run|play/.test(id) || /correr|seguir|continuar|ejecutar/.test(btn.textContent)) return ICONS.play;
    return '';
  }
  function decorate(btn) {
    if (!btn || btn.querySelector('.btn-ic') || btn.getAttribute('data-no-ic')) return;
    var ic = iconFor(btn);
    if (ic) btn.insertAdjacentHTML('afterbegin', ic);
  }
  var btns = document.querySelectorAll('button.act, button.preset, .seq-btn, .step-btn, button[class*="tab"], .tabs button');
  for (var i = 0; i < btns.length; i++) decorate(btns[i]);
  var obs = new MutationObserver(function (mut) {
    for (var j = 0; j < mut.length; j++) {
      if (mut[j].type === 'characterData') {
        var b = mut[j].target.parentNode;
        while (b && b.nodeName !== 'BUTTON') b = b.parentNode;
        if (b && b.querySelector('.btn-ic')) { b.querySelector('.btn-ic').remove(); decorate(b); }
      }
    }
  });
  var target = document.body || document.documentElement;
  obs.observe(target, { childList: true, subtree: true, characterData: true });
})();
document.addEventListener('DOMContentLoaded', function() {
  // Tab switching for attention panels (Montessori isolation: one heatmap at a time)
  document.querySelectorAll('.tabs button').forEach(function(btn){
    btn.addEventListener('click', function(){
      document.querySelectorAll('.tabs button').forEach(function(b){b.classList.remove('active')});
      document.querySelectorAll('.panel').forEach(function(p){p.classList.remove('active')});
      btn.classList.add('active');
      document.getElementById('panel-'+btn.dataset.tab).classList.add('active');
    });
  });
  console.log('Attention lab loaded');
   });
</script>
<!--FOOTER-->
</body></html>
"""


def render() -> str:
    """Return rendered HTML (for tests)."""
    entry = nav_map.entry_for("attention-lab")
    prev_e = nav_map.prev_slug("attention-lab")
    next_e = nav_map.next_slug("attention-lab")
    prev_link = f'<a href="{prev_e}.html">← {nav_map.entry_for(prev_e)["title"]}</a>' if prev_e else ""
    next_link = f'<a href="{next_e}.html">Siguiente en la ruta → {nav_map.entry_for(next_e)["title"]}</a>' if next_e else ""
    VERSION = Path('artifacts/VERSION').read_text().strip() if Path('artifacts/VERSION').exists() else '0'
    import subprocess
    try:
        HASH = subprocess.check_output(['git', 'rev-parse', '--short', 'HEAD']).decode().strip()
    except:
        HASH = 'unknown'
    footer = (
        '<p class="note">'
        + (prev_link + " · " if prev_link else "")
        + (next_link + " · " if next_link else "")
        + f'<a href="paper.html#{entry["paper_anchor"]}">volver a su sección del paper</a> · '
        + '<a href="paper.html#apéndice-i-glosario-de-términos-externos">glosario</a> · '
        + f'v{VERSION} {HASH}'
        + " · v4 e090223</p>"
    )

    return paper_refs.resolve(
        HTML.replace("<!--FONT_LINKS-->", lab_theme.FONT_LINKS)
        .replace("/*__REGISTER_CSS__*/", lab_theme.REGISTER_CSS + lab_theme.STATION_CSS)
        .replace('href="site.css"', 'href="' + lab_theme.site_css_href() + '"')
        .replace("<!--KICKER-->", template_base.register_kicker("attention-lab"))
        .replace("/*THEME*/", lab_theme.CSS_THEME)
        .replace("/*NAV_CSS*/", lab_theme.NAV_CSS)
        .replace("<!--NAV_HEAD_JS-->", lab_theme.NAV_HEAD_JS)
        .replace("<!--NAV-->", lab_theme.NAV_HTML("attention-lab"))
        .replace("<!--NAV_JS_TAIL-->", lab_theme.NAV_JS_TAIL)
        .replace("<!--FOOTER-->", footer)
    )


def build() -> int:
    html = render()
    OUT.write_text(html, encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(build())