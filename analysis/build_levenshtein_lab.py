#!/usr/bin/env python3
"""Write artifacts/web/levenshtein-lab.html — Levenshtein + Economic Complexity Lab.

Interactive token sequence editor with live Levenshtein distance to a reference
sequence and Economic Complexity Index (ECI) computation for multiple sequences.

Grounded in [[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]] and [[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]]: Levenshtein as candidate for bisimulation metric
at T>0 and for [[ref:3627369e-ebb1-4a9f-aae7-4f51e084ed03]] reachability; ECI as empirical grounding for the conditions C.

Uses shared components: SequenceEditor, Heatmap, ExportManager, EmbedBuilder.
"""

from pathlib import Path

import lab_theme
import nav_map
import paper_refs
import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "levenshtein-lab.html"

# Default alphabets for different domains
ALPHABETS = {
    "binary": ["0", "1"],
    "dna": ["A", "T", "G", "C"],
    "rna": ["A", "U", "G", "C"],
    "amino": ["A", "R", "N", "D", "C", "Q", "E", "G", "H", "I", "L", "K", "M", "F", "P", "S", "T", "W", "Y", "V"],
    "ca-wolfram": [str(i) for i in range(8)],  # 0-7 for elementary CA neighborhoods
    "ca-rules": [str(i) for i in range(256)],  # 0-255 for rule numbers
}

# Preset sequences
PRESETS = {
    "ca-rule-30": {
        "name": "CA Regla 30 (caos)",
        "alphabet": "binary",
        "sequence": "0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000",
        "reference": "0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000",
    },
    "ca-rule-90": {
        "name": "CA Regla 90 (Sierpiński)",
        "alphabet": "binary",
        "sequence": "0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000",
        "reference": "0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000",
    },
    "ca-rule-110": {
        "name": "CA Regla 110 (universal)",
        "alphabet": "binary",
        "sequence": "0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000",
        "reference": "0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000",
    },
    "ca-rule-150": {
        "name": "CA Regla 150 (aditiva)",
        "alphabet": "binary",
        "sequence": "0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000",
        "reference": "0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000",
    },
    "dna-sequence": {
        "name": "Secuencia DNA (ATGC)",
        "alphabet": "dna",
        "sequence": "ATGCATGCATGCATGCATGCATGCATGC",
        "reference": "ATGCATGCATGCATGCATGCATGCATGC",
    },
    "rna-sequence": {
        "name": "Secuencia RNA (AUGC)",
        "alphabet": "rna",
        "sequence": "AUGCAUGCAUGCAUGCAUGCAUGCAUGC",
        "reference": "AUGCAUGCAUGCAUGCAUGCAUGCAUGC",
    },
    "protein-motif": {
        "name": "Motivo proteico (ejemplo)",
        "alphabet": "amino",
        "sequence": "MKTIIALSYIFCLVFADYKDDDDK",
        "reference": "MKTIIALSYIFCLVFADYKDDDDK",
    },
    "attention-heads": {
        "name": "Patrones de atención (simulado)",
        "alphabet": "ca-wolfram",
        "sequence": "31415926535897932384626433832795",
        "reference": "31415926535897932384626433832795",
    },
}

HTML = r"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="theme-color" content="#fbfaf7">
<meta name="description" content="Laboratorio de Levenshtein y complejidad económica: distancia entre secuencias de conducta.">
<meta property="og:title" content="Laboratorio de Levenshtein + Complejidad Económica — Libertad cuantificada">
<meta property="og:description" content="Laboratorio de Levenshtein y complejidad económica: distancia entre secuencias de conducta.">
<meta property="og:type" content="website">
<meta property="og:locale" content="es_ES">
<!--NAV_HEAD_JS-->
<title>Laboratorio de Levenshtein + Complejidad Económica — Libertad cuantificada</title>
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
  .layout { display: flex; gap: 1.5rem; flex-wrap: wrap; align-items: flex-start; }
  .panel { flex: 1 1 400px; min-width: 320px; }
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; margin-bottom: 1rem; }
  .controls { display: flex; flex-wrap: wrap; gap: .6rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=number], input[type=text], select { padding: .3em .5em; border-radius: 6px; border: 1px solid var(--rule); background: var(--bg); color: var(--ink); min-width: 44px; }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent); color: #fff; cursor: pointer; font-size: .88rem; min-width: 44px; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  button.act:hover { opacity: .88; }
  .preset { padding: .3em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg); color: var(--ink); cursor: pointer; font-size: .82rem; min-width: 44px; min-height: 44px; }
  .preset:hover { background: var(--accent-soft); }
  .seq-row { margin-bottom: .8rem; }
  .seq-label { font-weight: 600; font-size: .85rem; color: var(--muted); margin-bottom: .4rem; display: flex; justify-content: space-between; align-items: center; }
  .seq-tokens { display: flex; flex-wrap: wrap; gap: .2rem; min-height: 2.2rem; }
  .seq-token { display: inline-flex; align-items: center; justify-content: center; width: 1.8rem; height: 1.8rem; background: var(--code-bg); border: 1px solid var(--rule); border-radius: 4px; font-size: .85rem; cursor: pointer; transition: all .15s; min-width: 44px; min-height: 44px; }
  .seq-token:hover { background: var(--accent-soft); border-color: var(--accent); }
  .seq-token.ref { background: var(--wichi-soft); border-color: var(--wichi); }
  .seq-actions { display: flex; gap: .4rem; margin-top: .4rem; flex-wrap: wrap; }
  .seq-btn { padding: .25em .7em; border-radius: 999px; border: 1px solid var(--rule); background: var(--code-bg); color: var(--ink); cursor: pointer; font-size: .78rem; }
  .seq-btn:hover { background: var(--accent-soft); border-color: var(--accent); }
  .seq-btn.danger:hover { background: var(--verdict-escape-soft); border-color: var(--verdict-escape-text); color: var(--verdict-escape-text); }
  .results { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: .8rem; margin-top: 1rem; }
  .result-item { background: var(--code-bg); border: 1px solid var(--rule); border-radius: 6px; padding: .8rem 1rem; }
  .result-label { display: block; font-size: .78rem; color: var(--muted); margin-bottom: .3rem; }
  .tabs { display: flex; gap: .5rem; margin-bottom: 1rem; }
  .tabs button { padding: .5em 1em; border-radius: 8px 8px 0 0; border: 1px solid var(--rule); border-bottom: none; background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .9rem; }
  .tabs button.active { background: var(--panel); color: var(--ink); font-weight: 600; }
  .panel { display: none; }
  .panel.active { display: block; }
  .tabs { display: flex; gap: .5rem; margin-bottom: 1rem; }
  .tabs button { padding: .5em 1em; border-radius: 8px 8px 0 0; border: 1px solid var(--rule); border-bottom: none; background: var(--code-bg); color: var(--muted); cursor: pointer; font-size: .9rem; }
  .tabs button.active { background: var(--panel); color: var(--ink); font-weight: 600; }
  .panel { display: none; }
  .panel.active { display: block; }
  .result-value { font-family: var(--font-display); font-size: 1.2rem; color: var(--ink); }
  .result-value.warning { color: var(--ochre-text); }
  .result-value.danger { color: var(--accent); }
  .heatmap-wrap { margin-top: 1rem; }
  .heatmap-canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--panel); }
  .presets { margin-top: 1rem; }
  .presets label { font-size: .85rem; color: var(--muted); margin-right: .5rem; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .8rem; }
  .warning-banner { background: var(--verdict-escape-soft); border: 1px solid var(--verdict-escape-text); border-radius: 6px; padding: .6rem 1rem; margin-bottom: 1rem; font-size: .85rem; color: var(--verdict-escape-text); }
  a { color: var(--accent); }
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
<body data-nav-slug="levenshtein-lab">
<a class="skip-link" href="#contenido">Saltar al contenido</a>
<!--NAV-->
<div class="wrap" id="contenido" tabindex="-1">
  <!--KICKER-->
  <h1>Laboratorio de Levenshtein y complejidad económica</h1>
  <p class="eli5">Dos collares de cuentas: ¿cuántas cuentas tenés que cambiar, sacar o agregar para que uno quede igual al otro? Ese número es la distancia. Jugá con los collares y mirá el número cambiar.</p>
  <p class="sub">Fundamentado en <strong>[[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]] y [[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]]</strong>: Levenshtein como candidato para métrica de bisimulación a T>0 y para alcanzabilidad ([[ref:3627369e-ebb1-4a9f-aae7-4f51e084ed03]]); el índice de complejidad económica (ECI, Hidalgo–Hausmann) como anclaje empírico de las condiciones C. <span class="warning-banner">⚠ Esto es una <em>propuesta ilustrativa</em>, no un resultado probado: las dos lecturas son conjeturas abiertas (ver [[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]] y [[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]]).</span></p>

  <div class="layout">
    <div class="panel">
      <div class="card">
        <div class="controls">
          <label>Alfabeto
            <select id="alphabet-select">
              <option value="binary">Binario (0/1)</option>
              <option value="dna">DNA (A/T/G/C)</option>
              <option value="rna">RNA (A/U/G/C)</option>
              <option value="amino">Aminoácidos (20)</option>
              <option value="ca-wolfram">Wolfram CA (0-7)</option>
              <option value="ca-rules">Reglas CA (0-255)</option>
            </select>
          </label>
          <button class="act" id="load-preset-btn">Cargar preset</button>
        </div>
        <div class="presets">
          <label>Presets: <select id="preset-select"><option value="">— Seleccionar —</option></select></label>
        </div>
      </div>

      <div class="card">
        <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Secuencia principal</h3>
        <div class="seq-row" id="main-seq-row">
          <div class="seq-label">Tokens <button class="seq-btn" data-action="add-main">+ Insertar</button> <button class="seq-btn" data-action="clear-main">Limpiar</button></div>
          <div class="seq-tokens" id="main-tokens"></div>
        </div>
      </div>

      <div class="card">
        <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Secuencia de referencia</h3>
        <div class="seq-row" id="ref-seq-row">
          <div class="seq-label">Referencia (distancia = 0) <button class="seq-btn" data-action="use-main">Usar principal</button> <button class="seq-btn" data-action="clear-ref">Limpiar</button></div>
          <div class="seq-tokens" id="ref-tokens"></div>
        </div>
      </div>

      <div class="card">
        <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Secuencias adicionales (para ECI multi-secuencia)</h3>
        <div id="extra-seqs"></div>
        <button class="act secondary" id="add-seq-btn">+ Añadir secuencia</button>
        <p class="note">El índice de complejidad económica (ECI) calcula Diversidad × Ubicuidad estilo Hidalgo-Hausmann sobre todas las secuencias. Mínimo 2 secuencias.</p></div>

      <div class="card presets">
        <label>Presets: <select id="preset-select"><option value="">— Seleccionar —</option></select></label>
      </div>
    </div>

    <div class="panel">
      <div class="card results" id="results-panel">
        <div class="result-item">
          <span class="result-label">Distancia Levenshtein (principal vs referencia)</span>
          <span class="result-value" id="lev-distance">—</span>
        </div>
        <div class="result-item">
          <span class="result-label">Longitud principal / referencia</span>
          <span class="result-value" id="length-info">— / —</span>
        </div>
        <div class="result-item">
          <span class="result-label">ECI (Complejidad Económica)</span>
          <span class="result-value" id="eci-value">—</span>
        </div>
        <div class="result-item">
          <span class="result-label">Diversidad promedio</span>
          <span class="result-value" id="diversity-value">—</span>
        </div>
        <div class="result-item">
          <span class="result-label">Ubicuidad promedio</span>
          <span class="result-value" id="ubiquity-value">—</span>
        </div>
      </div>

      <div class="card heatmap-wrap">
        <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Matriz de distancias (Heatmap)</h3>
        <canvas class="heatmap-canvas" id="dist-heatmap" width="500" height="400" role="img" aria-label="Matriz de distancias de Levenshtein: color por distancia normalizada entre secuencias"></canvas>
        <p class="note">Filas/columnas = secuencias. Color = distancia de Levenshtein normalizada. Diagonal = 0 (misma secuencia).</p>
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
var mainSeq = [];
var refSeq = [];
var extraSeqs = [];
var currentAlphabet = 'binary';
var alphabetTokens = {binary:['0','1'], dna:['A','T','G','C'], rna:['A','U','G','C'], amino:['A','R','N','D','C','Q','E','G','H','I','L','K','M','F','P','S','T','W','Y','V'], 'ca-wolfram':['0','1','2','3','4','5','6','7'], 'ca-rules':Array.from({length:256},(_,i)=>String(i))};

const PRESETS = {
  "ca-rule-30": {name:"CA Regla 30 (caos)", alphabet:"binary", sequence:"0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000", reference:"0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000"},
  "ca-rule-90": {name:"CA Regla 90 (Sierpiński)", alphabet:"binary", sequence:"0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000", reference:"0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000"},
  "ca-rule-110": {name:"CA Regla 110 (universal)", alphabet:"binary", sequence:"0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000", reference:"0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000"},
  "ca-rule-150": {name:"CA Regla 150 (aditiva)", alphabet:"binary", sequence:"0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000", reference:"0000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000"},
  "dna-sequence": {name:"Secuencia DNA (ATGC)", alphabet:"dna", sequence:"ATGCATGCATGCATGCATGCATGCATGC", reference:"ATGCATGCATGCATGCATGCATGCATGC"},
  "rna-sequence": {name:"Secuencia RNA (AUGC)", alphabet:"rna", sequence:"AUGCAUGCAUGCAUGCAUGCAUGCAUGC", reference:"AUGCAUGCAUGCAUGCAUGCAUGCAUGC"},
  "protein-motif": {name:"Motivo proteico (ejemplo)", alphabet:"amino", sequence:"MKTIIALSYIFCLVFADYKDDDDK", reference:"MKTIIALSYIFCLVFADYKDDDDK"},
  "attention-heads": {name:"Patrones de atención (simulado)", alphabet:"ca-wolfram", sequence:"31415926535897932384626433832795", reference:"31415926535897932384626433832795"},
};

function cssVar(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }

function levenshtein(a, b) {
  const m = a.length, n = b.length;
  const dp = new Array(n + 1).fill(0).map((_, i) => i);
  for (let i = 1; i <= m; i++) {
    let prev = dp[0];
    dp[0] = i;
    for (let j = 1; j <= n; j++) {
      const temp = dp[j];
      if (a[i-1] === b[j-1]) dp[j] = prev;
      else dp[j] = 1 + Math.min(prev, dp[j], dp[j-1]);
      prev = temp;
    }
  }
  return dp[n];
}

function levenshteinMatrix(seqs) {
  const n = seqs.length;
  const mat = Array(n).fill(null).map(() => Array(n).fill(0));
  for (let i = 0; i < n; i++) {
    for (let j = 0; j < n; j++) {
      if (i === j) mat[i][j] = 0;
      else if (i < j) mat[i][j] = mat[j][i];
      else mat[i][j] = levenshtein(seqs[i], seqs[j]);
    }
  }
  return mat;
}

function computeECI(seqs) {
  if (seqs.length < 2) return {diversity:0, ubiquity:0, eci:0};
  const maxLen = Math.max(...seqs.map(s => s.length));
  let totalDiv = 0, totalUbi = 0, positions = 0;
  for (let pos = 0; pos < maxLen; pos++) {
    const tokens = seqs.map(s => s[pos]).filter(t => t !== undefined);
    if (tokens.length < 2) continue;
    const counts = {};
    for (const t of tokens) counts[t] = (counts[t] || 0) + 1;
    const probs = Object.values(counts).map(c => c / tokens.length);
    const entropy = -probs.reduce((sum, p) => sum + p * Math.log2(p), 0);
    const maxEntropy = Math.log2(Object.keys(counts).length);
    const diversity = maxEntropy > 0 ? entropy / maxEntropy : 0;
    const ubiquity = tokens.length / seqs.length;
    totalDiv += diversity;
    totalUbi += ubiquity;
    positions++;
  }
  const avgDiv = positions ? totalDiv / positions : 0;
  const avgUbi = positions ? totalUbi / positions : 0;
  return {diversity: avgDiv, ubiquity: avgUbi, eci: avgDiv * avgUbi};
}

function renderTokens(seq, containerId, isRef = false, editable = true) {
  const container = document.getElementById(containerId);
  container.innerHTML = '';
  seq.forEach((token, idx) => {
    const span = document.createElement('span');
    span.className = 'seq-token' + (isRef ? ' ref' : '');
    span.textContent = token;
    span.dataset.pos = idx;
    if (editable) {
      span.style.cursor = 'pointer';
      span.title = 'Click para cambiar';
      span.addEventListener('click', () => cycleToken(containerId, idx));
    }
    container.appendChild(span);
  });
  if (!seq.length && editable) {
    const hint = document.createElement('span');
    hint.className = 'seq-empty';
    hint.textContent = '(vacía — click para añadir)';
    hint.addEventListener('click', () => addToken(containerId, 0));
    container.appendChild(hint);
  }
}

function cycleToken(containerId, pos) {
  const isRef = containerId === 'ref-tokens';
  const seq = isRef ? refSeq : mainSeq;
  const current = seq[pos];
  const idx = alphabetTokens[currentAlphabet].indexOf(current);
  const nextIdx = (idx + 1) % alphabetTokens[currentAlphabet].length;
  seq[pos] = alphabetTokens[currentAlphabet][nextIdx];
  render();
}

function addToken(containerId, pos) {
  const isRef = containerId === 'ref-tokens';
  const seq = isRef ? refSeq : mainSeq;
  if (seq.length >= 500) return;
  seq.splice(pos, 0, alphabetTokens[currentAlphabet][0]);
  render();
}

function removeToken(containerId, pos) {
  const isRef = containerId === 'ref-tokens';
  const seq = isRef ? refSeq : mainSeq;
  seq.splice(pos, 1);
  render();
}

function clearSeq(containerId) {
  const isRef = containerId === 'ref-tokens';
  if (isRef) refSeq.length = 0;
  else mainSeq.length = 0;
  render();
}

function useMainAsRef() {
  refSeq = [...mainSeq];
  render();
}

function render() {
  renderTokens(mainSeq, 'main-tokens', false, true);
  renderTokens(refSeq, 'ref-tokens', true, true);
  renderExtraSeqs();
  updateResults();
  renderHeatmap();
  updatePresetSelect();
}

function renderExtraSeqs() {
  const container = document.getElementById('extra-seqs');
  container.innerHTML = '';
  extraSeqs.forEach((seq, idx) => {
    const div = document.createElement('div');
    div.className = 'seq-row';
    div.innerHTML = `
      <div class="seq-label">Secuencia ${idx + 2} <button class="seq-btn" data-action="remove-extra" data-idx="${idx}">🗑</button></div>
      <div class="seq-tokens" id="extra-tokens-${idx}"></div>
      <div class="seq-actions">
        <button class="seq-btn" data-action="add-extra" data-idx="${idx}">+ Insertar</button>
        <button class="seq-btn" data-action="clear-extra" data-idx="${idx}">Limpiar</button>
      </div>
    `;
    container.appendChild(div);
    renderTokens(extraSeqs[idx], `extra-tokens-${idx}`, false, true);
  });
  container.querySelectorAll('[data-action]').forEach(btn => {
    btn.addEventListener('click', () => {
      const action = btn.dataset.action;
      const idx = parseInt(btn.dataset.idx);
      if (action === 'remove-extra') { extraSeqs.splice(idx, 1); render(); }
      else if (action === 'clear-extra') { extraSeqs[idx].length = 0; render(); }
      else if (action === 'add-extra') { extraSeqs[idx].push(alphabetTokens[currentAlphabet][0]); render(); }
    });
  });
}

function updateResults() {
  const dist = levenshtein(mainSeq, refSeq);
  document.getElementById('lev-distance').textContent = dist;
  document.getElementById('length-info').textContent = `${mainSeq.length} / ${refSeq.length}`;

  const allSeqs = [mainSeq, refSeq, ...extraSeqs].filter(s => s.length > 0);
  const eci = computeECI(allSeqs);
  const eciItem = document.getElementById('eci-value');
  if (extraSeqs.length > 0) {
    eciItem.textContent = `ECI=${eci.eci.toFixed(3)} (D=${eci.diversity.toFixed(3)} × U=${eci.ubiquity.toFixed(3)})`;
  } else {
    eciItem.textContent = '—';
  }
  document.getElementById('diversity-value').textContent = eci.diversity.toFixed(3);
  document.getElementById('ubiquity-value').textContent = eci.ubiquity.toFixed(3);
}

const heatmapCanvas = document.getElementById('dist-heatmap');
const heatmapCtx = heatmapCanvas.getContext('2d');
if (!heatmapCtx) { throw new Error('canvas 2D no disponible'); }
let heatmapData = [];

function renderHeatmap() {
  const allSeqs = [mainSeq, refSeq, ...extraSeqs].filter(s => s.length > 0);
  if (allSeqs.length < 2) { heatmapCtx.clearRect(0, 0, heatmapCanvas.width, heatmapCanvas.height); return; }
  heatmapData = levenshteinMatrix(allSeqs);
  const maxDist = Math.max(...heatmapData.flat());
  const rows = heatmapData.length, cols = heatmapData[0].length;
  const cellW = heatmapCanvas.width / cols, cellH = heatmapCanvas.height / rows;
  const ctx = heatmapCanvas.getContext('2d');
  ctx.clearRect(0, 0, heatmapCanvas.width, heatmapCanvas.height);
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      const norm = maxDist > 0 ? heatmapData[r][c] / maxDist : 0;
      ctx.fillStyle = heatmapColor(norm);
      ctx.fillRect(c * cellW, r * cellH, cellW, cellH);
    }
  }
  // labels
  ctx.font = '9px sans-serif';
  ctx.fillStyle = 'rgba(0,0,0,0.6)';
  ctx.textAlign = 'center';
  for (let c = 0; c < cols; c++) ctx.fillText(`S${c}`, c * cellW + cellW/2, 10);
  ctx.textAlign = 'right'; ctx.textBaseline = 'middle';
  for (let r = 0; r < rows; r++) ctx.fillText(`S${r}`, 25, r * cellH + cellH/2);
}

function heatmapColor(norm) {
  const t = Math.max(0, Math.min(1, norm));
  // viridis
  const colors = ['#440154','#3b528b','#21918c','#5ec962','#fde725'];
  const idx = t * (colors.length - 1);
  const i = Math.floor(idx), f = idx - i;
  if (i >= colors.length - 1) return colors[colors.length - 1];
  const c1 = parseColor(colors[i]), c2 = parseColor(colors[i+1]);
  return `rgb(${Math.round(c1.r + (c2.r-c1.r)*f)},${Math.round(c1.g + (c2.g-c1.g)*f)},${Math.round(c1.b + (c2.b-c1.b)*f)})`;
}
function parseColor(hex) { const m = hex.match(/^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i); return m ? {r:parseInt(m[1],16),g:parseInt(m[2],16),b:parseInt(m[3],16)} : {r:0,g:0,b:0}; }

function loadPreset(name) {
  const p = PRESETS[name]; if (!p) return;
  currentAlphabet = p.alphabet;
  document.getElementById('alphabet-select').value = p.alphabet;
  mainSeq = p.sequence.split('');
  refSeq = p.reference.split('');
  extraSeqs.length = 0;
  alphabetTokens = alphabetTokensMap[currentAlphabet];
  render();
}

function updateAlphabet() {
  currentAlphabet = document.getElementById('alphabet-select').value;
  alphabetTokens = alphabetTokensMap[currentAlphabet];
  // reset sequences to first token
  mainSeq = mainSeq.length ? [alphabetTokens[0]] : [];
  refSeq = refSeq.length ? [alphabetTokens[0]] : [];
  extraSeqs.forEach(s => s.length = 1 && s[0] === alphabetTokens[0]);
  render();
}

function updatePresetSelect() {
  const sel = document.getElementById('preset-select');
  const currentVal = sel.value;
  sel.innerHTML = '<option value="">— Seleccionar —</option>';
  for (const [key, p] of Object.entries(PRESETS)) {
    if (p.alphabet === currentAlphabet || currentAlphabet === 'binary') {
      const opt = document.createElement('option'); opt.value = key; opt.textContent = p.name; sel.appendChild(opt);
    }
  }
  sel.value = currentVal;
}

function loadSelectedPreset() {
  const sel = document.getElementById('preset-select');
  if (sel.value) loadPreset(sel.value);
}

function init() {
  render();
  document.getElementById('alphabet-select').addEventListener('change', updateAlphabet);
  document.getElementById('load-preset-btn').addEventListener('click', loadSelectedPreset);
  document.getElementById('preset-select').addEventListener('change', loadSelectedPreset);
  document.getElementById('add-seq-btn').addEventListener('click', () => { extraSeqs.push([alphabetTokens[0]]); render(); });
  document.getElementById('export-json-btn').addEventListener('click', () => exportState('json'));
  document.getElementById('export-csv-btn').addEventListener('click', () => exportState('csv'));
  document.getElementById('export-nb-btn').addEventListener('click', () => exportState('notebook'));
  document.getElementById('export-obs-btn').addEventListener('click', () => exportState('observable'));
  document.getElementById('copy-iframe-btn').addEventListener('click', copyIframe);
  document.getElementById('copy-wc-btn').addEventListener('click', copyWebComponent);

  // Main seq actions
  document.getElementById('main-tokens').parentElement.addEventListener('click', e => {
    const btn = e.target.closest('[data-action]');
    if (!btn) return;
    const action = btn.dataset.action;
    if (action === 'add-main') { mainSeq.push(alphabetTokens[0]); render(); }
    else if (action === 'clear-main') { mainSeq.length = 0; render(); }
  });
  // Ref seq actions
  document.getElementById('ref-tokens').parentElement.addEventListener('click', e => {
    const btn = e.target.closest('[data-action]');
    if (!btn) return;
    const action = btn.dataset.action;
    if (action === 'use-main') { refSeq = [...mainSeq]; render(); }
    else if (action === 'clear-ref') { refSeq.length = 0; render(); }
  });

  // Handle token clicks on all containers
  document.querySelectorAll('.seq-tokens').forEach(container => {
    container.addEventListener('click', e => {
      const tokenEl = e.target.closest('.seq-token');
      if (!tokenEl) return;
      const row = tokenEl.closest('.seq-row');
      const containerId = tokenEl.parentElement.id;
      const pos = parseInt(tokenEl.dataset.pos);
      if (containerId === 'ref-tokens') cycleToken(refSeq, pos);
      else if (containerId === 'main-tokens') cycleToken(mainSeq, pos);
      else {
        const idx = parseInt(containerId.split('-').pop());
        cycleToken(extraSeqs[idx], pos);
      }
    });
  });

  render();
}

function cycleToken(seq, pos) {
  const current = seq[pos];
  const idx = alphabetTokens.indexOf(current);
  const nextIdx = (idx + 1) % alphabetTokens.length;
  seq[pos] = alphabetTokens[nextIdx];
  render();
}

function getAllSeqs() { return [mainSeq, refSeq, ...extraSeqs].filter(s => s.length > 0); }

function exportState(format) {
  const state = { main: mainSeq, reference: refSeq, extra: extraSeqs, alphabet: currentAlphabet };
  let content, mime, filename;
  const ts = new Date().toISOString().replace(/[:.]/g,'-').slice(0,19);
  if (format === 'json') { content = JSON.stringify(state, null, 2); mime = 'application/json'; filename = `levenshtein-state-${ts}.json`; }
  else if (format === 'csv') {
    const seqs = [mainSeq, refSeq, ...extraSeqs].filter(s => s.length);
    const lines = ['id,sequence']; seqs.forEach((s,i) => lines.push(`${i},${s.join('')}`));
    content = lines.join('\n'); mime = 'text/csv'; filename = `levenshtein-seqs-${ts}.csv`;
  } else if (format === 'notebook') {
    const nb = { nbformat: 4, nbformat_minor: 4, metadata: {kernelspec:{display_name:"JavaScript",language:"javascript",name:"javascript"}, language_info:{name:"javascript"}}, cells: [{cell_type:"markdown",metadata:{},source:[`# Levenshtein Lab State\nExported: ${new Date().toISOString()}`]},{cell_type:"code",metadata:{},source:[`const state = ${JSON.stringify(state, null, 2)};\nconsole.log('Estado:', state);`],outputs:[],execution_count:null}] };
    content = JSON.stringify(nb, null, 2); mime = 'application/json'; filename = `levenshtein-state-${ts}.ipynb`;
  } else if (format === 'observable') {
    content = `{\n  name: "Levenshtein Lab State",\n  inputs: ["state"],\n  value: (state) => ${JSON.stringify(state, null, 2)}\n}`;
    mime = 'application/javascript'; filename = `levenshtein-state-${ts}.js`;
  }
  const blob = new Blob([content], {type: mime});
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a'); a.href = url; a.download = filename; document.body.appendChild(a); a.click(); document.body.removeChild(a); URL.revokeObjectURL(url);
}

function generateEmbedCode() {
  const baseUrl = location.origin + location.pathname.replace(/[^/]*$/, '');
  const params = new URLSearchParams();
  if (currentAlphabet !== 'binary') params.set('alphabet', currentAlphabet);
  const mainStr = mainSeq.join('');
  if (mainStr) params.set('seq', mainStr);
  const refStr = refSeq.join('');
  if (refStr) params.set('ref', refStr);
  extraSeqs.forEach((s,i) => { if (s.length) params.set(`extra${i}`, s.join('')); });
  const url = `${baseUrl}/levenshtein-lab.html${params.toString() ? '?'+params.toString() : ''}`;
  return {iframe: `<iframe src="${url}" width="800" height="600" frameborder="0" style="border:1px solid #e3e1da;border-radius:8px;background:#fbfaf7;" title="Levenshtein Lab" allow="clipboard-write" sandbox="allow-scripts allow-same-origin allow-forms"></iframe>`, webComponent: `<libertad-levenshtein-lab preset="${document.getElementById('preset-select').value || ''}" alphabet="${currentAlphabet}" seq="${mainStr}" ref="${refStr}"></libertad-levenshtein-lab>\n<script type="module">import {defineLibertadLab} from '${location.origin}${location.pathname.replace(/[^/]*$/,'')}shared/components/LibertadLabElement.js'; defineLibertadLab('levenshtein-lab');<\/script>`};
}

function copyIframe() { const {iframe} = generateEmbedCode(); navigator.clipboard.writeText(iframe); alert('¡Iframe copiado!'); }
function copyWebComponent() { const {webComponent} = generateEmbedCode(); navigator.clipboard.writeText(webComponent); alert('¡Web Component copiado!'); }

document.querySelectorAll('.tabs button').forEach(function(btn){
  btn.addEventListener('click', function(){
    document.querySelectorAll('.tabs button').forEach(function(b){b.classList.remove('active')});
    document.querySelectorAll('.panel').forEach(function(p){p.classList.remove('active')});
    btn.classList.add('active');
    document.getElementById('panel-'+btn.dataset.tab).classList.add('active');
  });
});
document.addEventListener('DOMContentLoaded', init);
</script>
<!--FOOTER-->
</body></html>
"""

def render() -> str:
    """Return rendered HTML (for tests)."""
    entry = nav_map.entry_for("levenshtein-lab")
    prev_e = nav_map.prev_slug("levenshtein-lab")
    next_e = nav_map.next_slug("levenshtein-lab")
    prev_link = f'<a href="{prev_e}.html">← {nav_map.entry_for(prev_e)["title"]}</a>' if prev_e else ""
    next_link = f'<a href="{next_e}.html">Siguiente en la ruta → {nav_map.entry_for(next_e)["title"]}</a>' if next_e else ""
    footer = (
        '<p class="note">'
        + (prev_link + " · " if prev_link else "")
        + (next_link + " · " if next_link else "")
        + f'<a href="paper.html#{entry["paper_anchor"]}">volver a su sección del paper</a> · '
        + '<a href="paper.html#apéndice-i-glosario-de-términos-externos">glosario</a>'
        + " · v4 e090223</p>"
    )

    return paper_refs.resolve(
        HTML.replace("<!--FONT_LINKS-->", lab_theme.FONT_LINKS)
        .replace("/*__REGISTER_CSS__*/", lab_theme.REGISTER_CSS + lab_theme.STATION_CSS)
        .replace('href="site.css"', 'href="' + lab_theme.site_css_href() + '"')
        .replace("<!--KICKER-->", template_base.register_kicker("levenshtein-lab"))
        .replace("/*THEME*/", lab_theme.CSS_THEME)
        .replace("/*NAV_CSS*/", lab_theme.NAV_CSS)
        .replace("<!--NAV_HEAD_JS-->", lab_theme.NAV_HEAD_JS)
        .replace("<!--NAV-->", lab_theme.NAV_HTML("levenshtein-lab"))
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