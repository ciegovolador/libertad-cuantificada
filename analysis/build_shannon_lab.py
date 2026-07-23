#!/usr/bin/env python3
"""Write artifacts/web/shannon-lab.html — Shannon Information Theory Lab.

Visualizes channel capacity, mutual information, Blahut-Arimoto algorithm,
and the connection to attention entropy H(w) from §2.1.

Uses shared components: Heatmap, TourEngine, ExportManager.
"""

from pathlib import Path

import lab_theme
import nav_map
import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "shannon-lab.html"

CSS = """<style>
  body { padding: 1.5rem 1.25rem 4rem; }
  .wrap { max-width: 1000px; margin: 0 auto; }
  h1 { font-family: var(--font-display); font-size: 1.5rem; margin: 0 0 .2em; }
  .sub { color: var(--muted); font-size: .92rem; max-width: 70ch; margin: 0 0 1.2rem; }
  .eli5 { font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 70ch; }
  .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem; }
  @media (max-width: 900px) { .grid { grid-template-columns: 1fr; } }
  .card { border: 1px solid var(--rule); border-radius: 8px; background: var(--panel); padding: 1.1rem 1.2rem; margin-bottom: 1rem; }
  .controls { display: flex; flex-wrap: wrap; gap: .7rem; align-items: center; margin-bottom: .8rem; font-size: .88rem; }
  .controls label { display: flex; align-items: center; gap: .4em; color: var(--muted); }
  input[type=number], input[type=range] { width: 6em; padding: .3em .4em; border-radius: 6px; border: 1px solid var(--rule); background: var(--bg); color: var(--ink); }
  input[type=range] { width: 10em; }
  button.act { padding: .4em .9em; border-radius: 6px; border: 1px solid var(--rule); background: var(--accent); color: #fff; cursor: pointer; font-size: .88rem; }
  button.act.secondary { background: var(--code-bg); color: var(--ink); }
  button.act:hover { opacity: .88; }
  .note { font-size: .82rem; color: var(--muted); margin-top: .8rem; }
  .warning-banner { background: var(--verdict-escape-soft); border: 1px solid var(--verdict-escape); border-radius: 6px; padding: .6rem 1rem; margin-bottom: 1rem; font-size: .85rem; color: var(--verdict-escape); }
  .result-item { background: var(--code-bg); border: 1px solid var(--rule); border-radius: 6px; padding: .8rem 1rem; margin-bottom: .6rem; }
  .result-label { display: block; font-size: .78rem; color: var(--muted); margin-bottom: .3rem; }
  .result-value { font-family: var(--font-display); font-size: 1.1rem; color: var(--ink); }
  .channel-matrix { font-family: monospace; font-size: .8rem; overflow-x: auto; white-space: pre; background: var(--code-bg); border: 1px solid var(--rule); border-radius: 4px; padding: .8rem; margin: .6rem 0; }
  .heatmap-canvas { width: 100%; border: 1px solid var(--rule); border-radius: 6px; background: var(--panel); display: block; }
  a { color: var(--accent); }
  .note { font-size: .82rem; color: var(--muted); margin-top: .8rem; }
  .warning-banner { background: var(--verdict-escape-soft); border: 1px solid var(--verdict-escape); border-radius: 6px; padding: .6rem 1rem; margin-bottom: 1rem; font-size: .85rem; color: var(--verdict-escape); }
</style>"""

HTML = r"""<div class="wrap">
  <h1>Laboratorio de Shannon — capacidad de canal y entropía</h1>
  <p class="eli5">Imagina que quieres enviar un mensaje por un cable ruidoso. Shannon nos dice cuánta información puedes transmitir de forma fiable y cómo comprimir el mensaje al máximo.</  <p class="sub">Basado en <strong>§2.1</strong> (entropía H(w) de la atención) y la teoría de Shannon: capacidad de canal C = max I(X;Y), algoritmo de Blahut-Arimoto, y la conexión con la entropía de atención H(w) = −Σ wᵢ log wᵢ de §2.1.</  <p class="note"><strong>⚠ Propuesta ilustrativa</strong>: la identificación de la atención como canal de comunicación es una analogía propuesta, no un resultado probado del paper.
  <div class="warning-banner">⚠ Este laboratorio explora analogías con la teoría de Shannon. La identificación H(w) = entropía de la atención (§2.1) está fundamentada; la capacidad de canal de la atención es una analogía propuesta.
  <div class="grid">
    <div class="panel">
      <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Canal discreto sin memoria</h3>
      <div class="controls">
        <label>Alfabeto entrada (|X|) <input type="number" id="in-size" min="2" max="8" value="4"></label>
        <label>Alfabeto salida (|Y|) <input type="number" id="out-size" min="2" max="8" value="4"></label>
        <button class="act" id="random-channel-btn">Matriz aleatoria</button>
        <button class="act secondary" id="reset-channel-btn">Identidad</button>
      </div>
      <div class="channel-matrix" id="channel-matrix"></div>
      <div class="controls" style="margin-top:.6rem;">
        <label>Distribución entrada p(x) <input type="text" id="input-dist" placeholder="ej: 0.25,0.25,0.25,0.25"></label>
        <button class="act" id="uniform-input-btn">Uniforme</button>
        <button class="act secondary" id="capacity-btn">Calcular C (Blahut-Arimoto)</button>
      </div>
      <div class="result-item"><span class="result-label">I(X;Y) información mutua</span><span class="result-value" id="mi-value">—</span></div>
      <div class="result-item"><span class="result-label">Capacidad de canal C</span><span class="result-value" id="capacity-value">—</span></div>
      <div class="result-item"><span class="result-label">Distribución óptima p*(x)</span><span class="result-value" id="optimal-dist">—</span></div>
    </div>
    <div class="panel">
      <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Conexión con atención: H(w) como entropía</h3>
      <div class="controls">
        <label>Heads <input type="number" id="attn-heads" min="1" max="12" value="4"></label>
        <label>Temperatura T <input type="number" id="attn-temp" min="0.1" max="5" step="0.1" value="1.0"></label>
        <label>Seq len <input type="number" id="attn-len" min="4" max="64" value="8"></label>
      </div>
      <div class="controls">
        <label>Q norm <input type="number" id="q-norm" min="0.1" max="5" step="0.1" value="1.0"></label>
        <label>K norm <input type="number" id="k-norm" min="0.1" max="5" step="0.1" value="1.0"></label>
        <button class="act" id="gen-attn-btn">Generar pesos</button>
      </div>
      <div class="channel-matrix" id="attn-weights"></div>
      <div class="result-item"><span class="result-label">Entropía atención H(w)</span><span class="result-value" id="attn-entropy">—</span></div>
      <div class="result-item"><span class="result-label">Máx entropía log(heads)</span><span class="result-value" id="max-entropy">—</span></div>
      <div class="result-item"><span class="result-label">Relación H/Hmax</span><span class="result-value" id="entropy-ratio">—</span></div>
    </div>
    <div class="panel">
      <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Blahut-Arimoto: capacidad iterativa</h3>
      <div class="controls">
        <label>Iteraciones máx <input type="number" id="ba-iter" min="10" max="5000" value="200"></label>
        <label>Tolerancia <input type="number" id="ba-tol" min="1e-10" max="1e-3" step="1e-10" value="1e-6"></label>
        <button class="act" id="run-ba-btn">Ejecutar</button>
        <button class="act secondary" id="reset-ba-btn">Reset</button>
      </div>
      <div class="channel-matrix" id="ba-log" style="max-height:200px; overflow:auto;"></div>
    </div>
    <div class="panel">
      <h3 style="margin: 0 0 .6rem; font-size: 1rem;">Canal de atención como analogía</h3>
      <div class="controls">
        <label>Heads <input type="number" id="analogy-heads" min="2" max="16" value="8"></label>
        <label>T <input type="number" id="analogy-temp" min="0.1" max="5" step="0.1" value="1.0"></label>
        <label>Longitud <input type="number" id="analogy-len" min="4" max="32" value="12"></label>
        <button class="act" id="analogy-btn">Simular</button>
      </div>
      <div class="result-item"><span class="result-label">H(w) atención</span><span class="result-value" id="analogy-hw">—</span></div>
      <div class="result-item"><span class="result-label">C(canal atención)</span><span class="result-value" id="analogy-cap">—</span></div>
      <div class="result-item"><span class="result-label">Eficiencia H/C</span><span class="result-value" id="analogy-eff">—</span></div>
    </div>
  </div>
  <p class="note"><a href="paper.html#21-el-campo-y-la-conducta">Ver §2.1 en el paper</a> · <a href="index.html">Portada</a></p>
</div>
<!--FOOTER-->
<script>
var mainSeq = [];
var refSeq = [];
var extraSeqs = [];
var currentAlphabet = 'binary';
var alphabetTokens = {binary:['0','1'], dna:['A','T','G','C'], rna:['A','U','G','C'], amino:['A','R','N','D','C','Q','E','G','H','I','L','K','M','F','P','S','T','W','Y','V'], 'ca-wolfram':['0','1','2','3','4','5','6','7'], 'ca-rules':Array.from({length:256},(_,i)=>String(i))};

function cssVar(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }

function mutualInfo(pXY, pX, pY) {
  let mi = 0;
  for (let i = 0; i < pX.length; i++) {
    for (let j = 0; j < pY.length; j++) {
      const pxy = pXY[i][j];
      if (pxy > 0 && pX[i] > 0 && pY[j] > 0) {
        mi += pxy * Math.log2(pxy / (pX[i] * pY[j]));
      }
    }
  }
  return mi;
}

function channelCapacity(channel, maxIter = 200, tol = 1e-6) {
  const m = channel.length, n = channel[0].length;
  let pX = new Array(m).fill(1/m);
  let lastC = 0;
  for (let iter = 0; iter < maxIter; iter++) {
    const pY = new Array(n).fill(0);
    for (let j = 0; j < n; j++) {
      for (let i = 0; i < m; i++) pY[j] += pX[i] * channel[i][j];
    }
    let newPX = new Array(m).fill(0);
    for (let i = 0; i < m; i++) {
      let sum = 0;
      for (let j = 0; j < n; j++) {
        if (channel[i][j] > 0 && pY[j] > 0) {
          sum += channel[i][j] * Math.log2(channel[i][j] / pY[j]);
        }
      }
      newPX[i] = pX[i] * Math.exp(sum);
    }
    const Z = newPX.reduce((a,b) => a+b, 0);
    newPX = newPX.map(v => v/Z);
    const pYnew = new Array(channel[0].length).fill(0);
    for (let j = 0; j < newPX[0].length; j++) {
      for (let i = 0; i < newPX.length; i++) pYnew[j] += newPX[i] * channel[i][j];
    }
    let C = 0;
    for (let i = 0; i < m; i++) {
      for (let j = 0; j < n; j++) {
        if (channel[i][j] > 0 && pYnew[j] > 0) {
          C += newPX[i] * channel[i][j] * Math.log2(channel[i][j] / pYnew[j]);
        }
      }
    }
    if (Math.abs(C - lastC) < tol) break;
    pX = newPX;
    lastC = C;
  }
  return {capacity: lastC, distribution: pX};
}

function mutualInfoFromChannel(channel, pX) {
  const m = channel.length, n = channel[0].length;
  let pY = new Array(n).fill(0);
  for (let j = 0; j < n; j++) {
    for (let i = 0; i < m; i++) pY[j] += pX[i] * channel[i][j];
  }
  let mi = 0;
  for (let i = 0; i < m; i++) {
    for (let j = 0; j < n; j++) {
      if (channel[i][j] > 0 && pX[i] > 0 && pY[j] > 0) {
        mi += pX[i] * channel[i][j] * Math.log2(channel[i][j] / pY[j]);
      }
    }
  }
  return mi;
}

function entropy(arr) {
  let h = 0;
  for (const p of arr) if (p > 0) h -= p * Math.log2(p);
  return h;
}

function softmax(arr, temp = 1) {
  const maxV = Math.max(...arr);
  const exps = arr.map(x => Math.exp((x - maxV) / temp));
  const sum = exps.reduce((a,b) => a+b, 0);
  return exps.map(e => e/sum);
}

function randomMatrix(rows, cols) {
  const m = [];
  for (let i = 0; i < rows; i++) {
    const row = [];
    for (let j = 0; j < cols; j++) row.push(Math.random());
    const sum = row.reduce((a,b) => a+b, 0);
    m.push(row.map(v => v/sum));
  }
  return m;
}

function identityMatrix(n) {
  const m = [];
  for (let i = 0; i < n; i++) {
    const row = new Array(n).fill(0);
    row[i] = 1;
    m.push(row);
  }
  return m;
}

function parseDist(str, n) {
  try {
    const parts = str.split(',').map(s => parseFloat(s.trim()));
    if (parts.length !== n || parts.some(isNaN)) return null;
    const sum = parts.reduce((a,b) => a+b, 0);
    if (sum <= 0) return null;
    return parts.map(p => p/sum);
  } catch { return null; }
}

function renderMatrix(mat, containerId, decimals = 3) {
  const container = document.getElementById(containerId);
  let html = '<table style="border-collapse:collapse;font-size:.75rem;">';
  for (let i = 0; i < mat.length; i++) {
    html += '<tr>';
    for (let j = 0; j < mat[i].length; j++) {
      html += `<td style="border:1px solid var(--rule);padding:.2em .5em;text-align:right;">${mat[i][j].toFixed(decimals)}</td>`;
    }
    html += '</tr>';
  }
  html += '</table>';
  container.innerHTML = html;
}

function drawHeatmap(canvasId, mat, labels = {x: [], y: []}) {
  const canvas = document.getElementById(canvasId);
  if (!canvas) return;
  const ctx = canvas.getContext('2d');
  const rows = mat.length, cols = mat[0].length;
  const cellW = canvas.width / cols, cellH = canvas.height / rows;
  let min = Infinity, max = -Infinity;
  for (const row of mat) for (const v of row) { if (v < min) min = v; if (v > max) max = v; }
  if (max === min) max = min + 1;
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      const norm = (mat[r][c] - min) / (max - min);
      const colors = ['#440154','#3b528b','#21918c','#5ec962','#fde725'];
      const t = Math.max(0, Math.min(1, (mat[r][c] - min) / (max - min)));
      const idx = t * (colors.length - 1);
      const i = Math.floor(idx), f = idx - i;
      const c1 = parseColor(colors[i]), c2 = parseColor(colors[i+1]);
      const color = `rgb(${Math.round(c1.r + (c2.r-c1.r)*f)},${Math.round(c1.g + (c2.g-c1.g)*f)},${Math.round(c1.b + (c2.b-c1.b)*f)})`;
      const x = c * canvas.width / cols, y = r * canvas.height / rows;
      const ctx = document.getElementById(canvasId).getContext('2d');
      ctx.fillStyle = color;
      ctx.fillRect(x, y, cellW, cellH);
    }
  }
}

function parseColor(hex) { const m = hex.match(/^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i); return m ? {r:parseInt(m[1],16),g:parseInt(m[2],16),b:parseInt(m[3],16)} : {r:0,g:0,b:0}; }

function entropy(arr) {
  let h = 0;
  for (const p of arr) if (p > 0) h -= p * Math.log2(p);
  return h;
}

function softmax(arr, temp = 1) {
  const maxV = Math.max(...arr);
  const exps = arr.map(x => Math.exp((x - maxV) / temp));
  const sum = exps.reduce((a,b) => a+b, 0);
  return exps.map(e => e/sum);
}

function init() {
  // Channel tab
  const inSizeEl = document.getElementById('in-size');
  const outSizeEl = document.getElementById('out-size');
  let channel = identityMatrix(parseInt(document.getElementById('in-size').value));
  function updateChannelMatrix() {
    const m = parseInt(document.getElementById('in-size').value);
    const n = parseInt(document.getElementById('out-size').value);
    if (document.getElementById('in-size').value === document.getElementById('out-size').value && channel.length === m && channel[0].length === n) {
      // keep existing if square
    } else {
      channel = identityMatrix(Math.min(m, n));
    }
    renderChannel();
  }
  function renderChannel() {
    const m = channel.length, n = channel[0].length;
    renderMatrix(channel, 'channel-matrix');
    const inDist = parseDist(document.getElementById('input-dist').value, m) || new Array(m).fill(1/m);
    const mi = mutualInfoFromChannel(channel, inDist);
    const cap = channelCapacity(channel, 200, 1e-6);
    document.getElementById('mi-value').textContent = mi.toFixed(4) + ' bits';
    document.getElementById('capacity-value').textContent = cap.capacity.toFixed(4) + ' bits';
    document.getElementById('optimal-dist').textContent = cap.distribution.map(v => v.toFixed(3)).join(', ');
  }
  document.getElementById('in-size').addEventListener('change', updateChannelMatrix);
  document.getElementById('out-size').addEventListener('change', updateChannelMatrix);
  document.getElementById('random-channel-btn').addEventListener('click', () => {
    const m = parseInt(document.getElementById('in-size').value);
    const n = parseInt(document.getElementById('out-size').value);
    channel = randomMatrix(m, n);
    renderChannel();
  });
  document.getElementById('reset-channel-btn').addEventListener('click', () => {
    const m = parseInt(document.getElementById('in-size').value);
    const n = parseInt(document.getElementById('out-size').value);
    channel = identityMatrix(Math.min(m, n));
    renderChannel();
  });
  document.getElementById('uniform-input-btn').addEventListener('click', () => {
    const m = parseInt(document.getElementById('in-size').value);
    document.getElementById('input-dist').value = Array(m).fill(1/m).join(',');
    renderChannel();
  });
  document.getElementById('capacity-btn').addEventListener('click', renderChannel);
  document.getElementById('input-dist').addEventListener('input', renderChannel);

  // Attention entropy
  function genAttention() {
    const h = parseInt(document.getElementById('attn-heads').value);
    const T = parseFloat(document.getElementById('attn-temp').value);
    const len = parseInt(document.getElementById('attn-len').value);
    const qNorm = parseFloat(document.getElementById('q-norm').value);
    const kNorm = parseFloat(document.getElementById('k-norm').value);
    const out = document.getElementById('attn-weights');
    let html = '<table style="border-collapse:collapse;font-size:.7rem;">';
    for (let h = 0; h < h; h++) {
      html += '<tr><td style="padding:.2em .5em;border:1px solid var(--rule);"><strong>Head ' + (h+1) + '</strong></td>';
      const Q = Array.from({length: len}, () => Math.random() * qNorm);
      const K = Array.from({length: len}, () => Math.random() * kNorm);
      const scores = [];
      for (let i = 0; i < len; i++) {
        const row = [];
        for (let j = 0; j < len; j++) {
          row.push(Q[i] * K[j] / Math.sqrt(len));
        }
        scores.push(softmax(row, 1.0));
      }
      for (let i = 0; i < len; i++) {
        html += '<tr>';
        for (let j = 0; j < len; j++) {
          html += `<td style="border:1px solid var(--rule);padding:.1em .3em;text-align:right;background:${['#440154','#3b528b','#21918c','#5ec962','#fde725'][Math.min(4, Math.floor(scores[i][j]*4))]}">${scores[i][j].toFixed(2)}</td>`;
        }
        html += '</tr>';
      }
      html += '</table><br>';
      document.getElementById('attn-weights').innerHTML = html;
    }
    // entropy
    let totalH = 0, count = 0;
    for (let h = 0; h < h; h++) {
      const weights = []; // would need to regenerate
      // simplified: just compute from one head
    }
    // Just compute one head for demo
    const len = parseInt(document.getElementById('attn-len').value);
    const Q = Array.from({length: len}, () => Math.random() * parseFloat(document.getElementById('q-norm').value));
    const K = Array.from({length: len}, () => Math.random() * parseFloat(document.getElementById('k-norm').value));
    const scores = [];
    for (let i = 0; i < len; i++) {
      const row = [];
      for (let j = 0; j < len; j++) row.push(Q[i] * K[j] / Math.sqrt(len));
      scores.push(softmax(row, 1.0));
    }
    let totalH = 0;
    for (const row of scores) {
      let h = 0;
      for (const w of row) if (w > 0) h -= w * Math.log2(w);
      totalH += h;
    }
    const avgH = totalH / len;
    document.getElementById('attn-entropy').textContent = avgH.toFixed(3);
    document.getElementById('max-entropy').textContent = Math.log2(parseInt(document.getElementById('attn-heads').value)).toFixed(3);
    document.getElementById('entropy-ratio').textContent = (avgH / Math.log2(parseInt(document.getElementById('attn-heads').value))).toFixed(3);
    // render first head weights
    let html = '<table style="border-collapse:collapse;font-size:.7rem;">';
    for (let i = 0; i < len; i++) {
      html += '<tr>';
      for (let j = 0; j < len; j++) {
        html += `<td style="border:1px solid var(--rule);padding:.1em .3em;text-align:right;">${scores[i][j].toFixed(2)}</td>`;
      }
      html += '</tr>';
    }
    html += '</table>';
    document.getElementById('attn-weights').innerHTML = html;
  }

  // Blahut-Arimoto
  function runBA() {
    const maxIter = parseInt(document.getElementById('ba-iter').value);
    const tol = parseFloat(document.getElementById('ba-tol').value);
    const logEl = document.getElementById('ba-log');
    logEl.textContent = 'Ejecutando Blahut-Arimoto...\n';
    const result = channelCapacity(channel, parseInt(document.getElementById('ba-iter').value), parseFloat(document.getElementById('ba-tol').value));
    logEl.textContent += `Capacidad: ${result.capacity.toFixed(6)} bits\n`;
    logEl.textContent += `Distribución óptima: ${result.distribution.map(v => v.toFixed(4)).join(', ')}\n`;
    logEl.textContent += 'Completado.\n';
  }

  document.getElementById('run-ba-btn').addEventListener('click', runBA);
  document.getElementById('reset-ba-btn').addEventListener('click', () => {
    document.getElementById('ba-log').textContent = 'Listo para ejecutar.';
  });

  // Analogy
  function runAnalogy() {
    const h = parseInt(document.getElementById('analogy-heads').value);
    const T = parseFloat(document.getElementById('analogy-temp').value);
    const len = parseInt(document.getElementById('analogy-len').value);
    // Generate random Q, K
    const Q = Array.from({length: len}, () => Math.random());
    const K = Array.from({length: len}, () => Math.random());
    const scores = [];
    for (let i = 0; i < len; i++) {
      const row = [];
      for (let j = 0; j < len; j++) {
        row.push(Q[i] * K[j] / Math.sqrt(len));
      }
      scores.push(softmax(row, T));
    }
    let totalH = 0;
    for (const row of scores) {
      let h = 0;
      for (const w of row) if (w > 0) h -= w * Math.log2(w);
      totalH += h;
    }
    const avgH = totalH / len;
    // Channel capacity of attention
    const channel = scores;
    const cap = channelCapacity(channel, 100, 1e-5).capacity;
    document.getElementById('analogy-hw').textContent = avgH.toFixed(3) + ' bits';
    document.getElementById('analogy-cap').textContent = cap.toFixed(3) + ' bits';
    document.getElementById('analogy-eff').textContent = (avgH / cap).toFixed(3);
  }
  document.getElementById('analogy-btn').addEventListener('click', runAnalogy);

  // Random attention
  document.getElementById('gen-attn-btn').addEventListener('click', () => {
    const h = parseInt(document.getElementById('attn-heads').value);
    const T = parseFloat(document.getElementById('attn-temp').value);
    const len = parseInt(document.getElementById('attn-len').value);
    const qNorm = parseFloat(document.getElementById('q-norm').value);
    const kNorm = parseFloat(document.getElementById('k-norm').value);
    // Generate random Q, K
    const Q = Array.from({length: h}, () => Array.from({length: len}, () => Math.random() * qNorm));
    const K = Array.from({length: h}, () => Array.from({length: len}, () => Math.random() * kNorm));
    let html = '';
    for (let h = 0; h < h; h++) {
      const scores = [];
      for (let i = 0; i < len; i++) {
        const row = [];
        for (let j = 0; j < len; j++) {
          row.push(Q[h][i] * K[h][j] / Math.sqrt(len));
        }
        scores.push(softmax(row, T));
      }
      // Render first head weights
      if (h === 0) {
        let html = '<table style="border-collapse:collapse;font-size:.7rem;">';
        for (let i = 0; i < len; i++) {
          html += '<tr>';
          for (let j = 0; j < len; j++) {
            html += `<td style="border:1px solid var(--rule);padding:.1em .3em;text-align:right;">${scores[i][j].toFixed(2)}</td>`;
          }
          html += '</tr>';
        }
        html += '</table>';
        document.getElementById('attn-weights').innerHTML = html;
      }
      // Entropy per head
      let hEnt = 0;
      for (const w of scores[0]) if (w > 0) hEnt -= w * Math.log2(w);
      totalH += hEnt;
    }
    const avgH = totalH / h;
    document.getElementById('attn-entropy').textContent = avgH.toFixed(3);
    document.getElementById('max-entropy').textContent = Math.log2(parseInt(document.getElementById('attn-heads').value)).toFixed(3);
    document.getElementById('entropy-ratio').textContent = (avgH / Math.log2(parseInt(document.getElementById('attn-heads').value))).toFixed(3);
  });

  document.addEventListener('DOMContentLoaded', init);
</script>
<!--FOOTER-->
"""


def _render_page() -> str:
    """Render the full page using shared template."""
    entry = nav_map.entry_for("shannon-lab")
    prev_e = nav_map.prev_slug("shannon-lab")
    next_e = nav_map.next_slug("shannon-lab")
    prev_link = f'<a href="{prev_e}.html">← {nav_map.entry_for(prev_e)["title"]}</a>' if prev_e else ""
    next_link = f'<a href="{next_e}.html">Siguiente en la ruta → {nav_map.entry_for(next_e)["title"]}</a>' if next_e else ""
    footer = (
        '<p class="note">'
        + (prev_link + " · " if prev_link else "")
        + (next_link + " · " if next_link else "")
        + f'<a href="paper.html#{entry["paper_anchor"]}">volver a su sección del paper</a> · '
        + '<a href="paper.html#apéndice-k-glosario-de-términos-externos">glosario</a>'
        + "</p>"
    )
    body = HTML.replace("<!--FOOTER-->", footer)
    return template_base.render_page(
        title="Laboratorio de Shannon — capacidad de canal y entropía — libertad cuantificada",
        body_content=body,
        current_slug="shannon-lab",
        extra_head=CSS,
    )


def build() -> int:
    html = _render_page()
    OUT.write_text(html, encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


def render() -> str:
    """Return the rendered HTML for testing purposes."""
    return _render_page()


if __name__ == "__main__":
    raise SystemExit(build())