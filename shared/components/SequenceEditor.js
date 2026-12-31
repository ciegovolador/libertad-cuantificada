/** SequenceEditor - Token sequence editor with live Levenshtein distance and ECI computation. */

export class SequenceEditor {
  constructor(options = {}) {
    this.container = options.container;
    this.alphabet = options.alphabet || ['0', '1'];
    this.alphabetLabels = options.alphabetLabels || null;
    this.maxLength = options.maxLength || 500;
    this.initialSequence = options.initialSequence || [];
    this.referenceSequence = options.referenceSequence || null;
    this.showECI = options.showECI !== false;
    this.multiSequence = options.multiSequence || false;
    this.maxSequences = options.maxSequences || 5;
    this.onChange = options.onChange || (() => {});
    this.onLevenshteinChange = options.onLevenshteinChange || (() => {});
    this.onECIChange = options.onECIChange || (() => {});

    this.sequences = [];
    this.reference = this.referenceSequence || [];
    this.worker = null;
    this._initWorker();
    this._initSequences();
    this._render();
    this._bindEvents();
  }

  _initWorker() {
    // Levenshtein worker for off-main-thread computation
    const workerCode = `
      self.onmessage = function(e) {
        const {seqA, seqB} = e.data;
        const m = seqA.length, n = seqB.length;
        const dp = new Array(n + 1).fill(0).map((_, i) => i);
        for (let i = 1; i <= m; i++) {
          let prev = dp[0];
          dp[0] = i;
          for (let j = 1; j <= n; j++) {
            const temp = dp[j];
            if (seqA[i-1] === seqB[j-1]) {
              dp[j] = prev;
            } else {
              dp[j] = 1 + Math.min(prev, dp[j], dp[j-1]);
            }
            prev = temp;
          }
        }
        // Also return edit script
        const ops = [];
        let i = m, k = n;
        while (i > 0 || k > 0) {
          if (i > 0 && k > 0 && seqA[i-1] === seqB[k-1]) {
            i--; k--;
          } else if (i > 0 && k > 0 && dp[k-1] >= dp[k] && dp[k-1] >= dp[k]) {
            ops.push({op: 'substitute', pos: i-1, from: seqA[i-1], to: seqB[k-1]});
            i--; k--;
          } else if (i > 0 && (k === 0 || dp[k] >= dp[k])) {
            ops.push({op: 'delete', pos: i-1, char: seqA[i-1]});
            i--;
          } else if (k > 0) {
            ops.push({op: 'insert', pos: i, char: seqB[k-1]});
            k--;
          }
        }
        self.postMessage({distance: dp[seqB.length], ops: ops.reverse()});
      };
    `;

    const blob = new Blob([workerCode], {type: 'application/javascript'});
    this.worker = new Worker(URL.createObjectURL(blob));
    this.worker.onmessage = (e) => {
      this._lastLevenshtein = e.data;
      this.onLevenshteinChange(e.data.distance, e.data.ops);
    };
  }

  _initSequences() {
    if (this.multiSequence) {
      this.sequences = this.initialSequence.length ?
        [this.initialSequence] :
        Array(this.maxSequences).fill(null).map(() => []);
    } else {
      this.sequences = [this.initialSequence];
    }
    if (!this.referenceSequence) {
      this.reference = this.sequences[0].slice();
    }
  }

  _render() {
    const isMulti = this.multiSequence;
    let html = `<div class="sequence-editor">`;

    // Alphabet selector
    html += `<div class="seq-alphabet">`;
    for (const token of this.alphabet) {
      const label = this.alphabetLabels?.[token] || token;
      html += `<button class="seq-token" data-token="${token}" title="${label}">${token}</button>`;
    }
    html += `</div>`;

    // Sequence rows
    for (let i = 0; i < this.sequences.length; i++) {
      const seq = this.sequences[i];
      const isRef = i === 0 && !this.multiSequence;
      html += `<div class="seq-row" data-index="${i}">`;
      html += `<span class="seq-label">${isRef ? 'Referencia' : `Secuencia ${i+1}`}</span>`;
      html += `<div class="seq-tokens">`;
      for (let j = 0; j < seq.length; j++) {
        html += `<span class="seq-token-display" data-pos="${j}" data-token="${seq[j]}">${seq[j]}</span>`;
      }
      if (!seq.length) {
        html += `<span class="seq-empty">(vacía — click para añadir)</span>`;
      }
      html += `</div>`;
      html += `<div class="seq-actions">`;
      html += `<button class="seq-btn seq-btn-insert" data-action="insert">+</button>`;
      html += `<button class="seq-btn seq-btn-delete" data-action="delete">−</button>`;
      html += `<button class="seq-btn seq-btn-clear" data-action="clear">✕</button>`;
      if (this.multiSequence) {
        html += `<button class="seq-btn seq-btn-dup" data-action="duplicate">📋</button>`;
        html += `<button class="seq-btn seq-btn-remove" data-action="remove">🗑</button>`;
      }
      html += `</div>`;
      html += `</div>`;
    }

    if (this.multiSequence && this.sequences.length < this.maxSequences) {
      html += `<button class="seq-btn seq-btn-add-seq">+ Añadir secuencia</button>`;
    }

    // Reference sequence (if not multi)
    if (!this.multiSequence) {
      html += `<div class="seq-reference">`;
      html += `<h4>Secuencia de referencia</h4>`;
      html += `<div class="seq-tokens">`;
      for (let j = 0; j < this.reference.length; j++) {
        html += `<span class="seq-token-display" data-pos="${j}" data-token="${this.reference[j]}">${this.reference[j]}</span>`;
      }
      if (!this.reference.length) {
        html += `<span class="seq-empty">(vacía — click para definir)</span>`;
      }
      html += `</div>`;
      html += `<div class="seq-actions">`;
      html += `<button class="seq-btn" data-action="set-ref-from-main">Usar principal</button>`;
      html += `<button class="seq-btn" data-action="clear-ref">Limpiar</button>`;
      html += `</div>`;
      html += `</div>`;
    }

    // Results panel
    html += `<div class="seq-results">`;
    html += `<div class="result-item">`;
    html += `<span class="result-label">Distancia Levenshtein:</span>`;
    html += `<span class="result-value" id="lev-distance">—</span>`;
    html += `</div>`;
    if (this.showECI) {
      html += `<div class="result-item">`;
      html += `<span class="result-label">ECI (Diversidad × Ubicuidad):</span>`;
      html += `<span class="result-value" id="eci-value">—</span>`;
      html += `</div>`;
    }
    html += `</div>`;

    // Presets
    html += `<div class="seq-presets">`;
    html += `<label>Presets: <select id="seq-preset">`;
    html += `<option value="">— Seleccionar —</option>`;
    const presets = {
      'ca-rule-30': [0,0,0,0,0,1,0,0,0,0,0,0,0,0,0],
      'ca-rule-90': [0,0,0,0,0,1,0,0,0,0,0,0,0,0,0],
      'ca-rule-110': [0,0,0,0,0,1,0,0,0,0,0,0,0,0,0],
      'ca-rule-150': [0,0,0,0,0,1,0,0,0,0,0,0,0,0,0],
      'dna': ['A','T','G','C','A','T','G','C'],
      'binary-random': Array(50).fill(0).map(() => Math.random() > 0.5 ? '1' : '0'),
    };
    for (const [key, val] of Object.entries(presets)) {
      html += `<option value="${key}">${key}</option>`;
    }
    html += `</select></label>`;
    html += `</div>`;

    this.container.innerHTML = html;
    this._bindEvents();
    this._updateResults();
  }

  _bindEvents() {
    // Token clicks
    this.container.querySelectorAll('.seq-token').forEach(btn => {
      btn.addEventListener('click', () => this._insertToken(btn.dataset.token));
    });

    // Sequence actions
    this.container.querySelectorAll('.seq-btn').forEach(btn => {
      btn.addEventListener('click', () => {
        const action = btn.dataset.action;
        const row = btn.closest('.seq-row');
        const idx = row ? parseInt(row.dataset.index) : null;
        this._handleAction(action, idx);
      });
    });

    // Token display clicks (edit)
    this.container.querySelectorAll('.seq-token-display').forEach(span => {
      span.addEventListener('click', () => {
        const pos = parseInt(span.dataset.pos);
        const row = span.closest('.seq-row');
        const idx = row ? parseInt(row.dataset.index) : 0;
        this._cycleToken(idx, pos);
      });
    });

    // Empty area clicks
    this.container.querySelectorAll('.seq-empty').forEach(span => {
      span.addEventListener('click', () => {
        const row = span.closest('.seq-row');
        const idx = row ? parseInt(row.dataset.index) : 0;
        this._insertToken(this.alphabet[0], idx, this.sequences[idx].length);
      });
    });

    // Preset selector
    const presetSel = this.container.querySelector('#seq-preset');
    if (presetSel) {
      presetSel.addEventListener('change', (e) => {
        if (e.target.value) this._loadPreset(e.target.value);
        e.target.value = '';
      });
    }

    // Add sequence
    const addBtn = this.container.querySelector('.seq-btn-add-seq');
    if (addBtn) {
      addBtn.addEventListener('click', () => this._addSequence());
    }
  }

  _handleAction(action, idx) {
    const seq = this.sequences[idx];
    switch (action) {
      case 'insert':
        this._insertToken(this.alphabet[0], idx, seq.length);
        break;
      case 'delete':
        if (seq.length > 0) seq.pop();
        break;
      case 'clear':
        seq.length = 0;
        break;
      case 'duplicate':
        this.sequences.splice(idx + 1, 0, [...seq]);
        break;
      case 'remove':
        if (this.sequences.length > 1) this.sequences.splice(idx, 1);
        break;
      case 'set-ref-from-main':
        this.reference = [...this.sequences[0]];
        break;
      case 'clear-ref':
        this.reference = [];
        break;
    }
    this._render();
    this._updateResults();
    this.onChange(this.getState());
  }

  _insertToken(token, seqIdx, pos) {
    if (this.sequences[seqIdx].length >= this.maxLength) return;
    this.sequences[seqIdx].splice(pos, 0, token);
    this._render();
    this._updateResults();
    this.onChange(this.getState());
  }

  _cycleToken(seqIdx, pos) {
    const current = this.sequences[seqIdx][pos];
    const currentIdx = this.alphabet.indexOf(current);
    const nextIdx = (currentIdx + 1) % this.alphabet.length;
    this.sequences[seqIdx][pos] = this.alphabet[nextIdx];
    this._render();
    this._updateResults();
    this.onChange(this.getState());
  }

  _loadPreset(name) {
    const presets = {
      'ca-rule-30': [0,0,0,0,0,1,0,0,0,0,0,0,0,0,0],
      'ca-rule-90': [0,0,0,0,0,1,0,0,0,0,0,0,0,0,0],
      'ca-rule-110': [0,0,0,0,0,1,0,0,0,0,0,0,0,0,0],
      'ca-rule-150': [0,0,0,0,0,1,0,0,0,0,0,0,0,0,0],
      'dna': ['A','T','G','C','A','T','G','C'],
      'binary-random': Array(50).fill(0).map(() => Math.random() > 0.5 ? '1' : '0'),
    };
    if (presets[name]) {
      this.sequences[0] = [...presets[name]];
      if (this.multiSequence && this.sequences.length > 1) {
        this.reference = [...this.sequences[0]];
      }
      this._render();
      this._updateResults();
      this.onChange(this.getState());
    }
  }

  _addSequence() {
    if (this.sequences.length < this.maxSequences) {
      this.sequences.push([]);
      this._render();
    }
  }

  _updateResults() {
    // Compute Levenshtein
    const main = this.sequences[0] || [];
    const ref = this.reference;
    this._computeLevenshtein(main, ref);

    // ECI
    if (this.showECI) {
      this._computeECI();
    }
  }

  _computeLevenshtein(seqA, seqB) {
    if (this.worker) {
      this.worker.postMessage({seqA, seqB});
    } else {
      // Fallback synchronous
      const distance = this._levenshteinSync(seqA, seqB);
      this.onLevenshteinChange(distance, []);
      this._updateDistanceDisplay(distance);
    }
  }

  _levenshteinSync(a, b) {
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

  _updateDistanceDisplay(dist) {
    const el = document.getElementById('lev-distance');
    if (el) el.textContent = dist;
  }

  _computeECI() {
    // Simplified ECI: diversity × ubiquity
    if (this.sequences.length < 2) {
      this._updateECIDisplay(0, 0, 0);
      return;
    }

    // Compute token diversity per position
    const maxLen = Math.max(...this.sequences.map(s => s.length));
    let totalDiversity = 0;
    let totalUbiquity = 0;
    let positions = 0;

    for (let pos = 0; pos < maxLen; pos++) {
      const tokens = this.sequences.map(s => s[pos]).filter(t => t !== undefined);
      if (tokens.length < 2) continue;

      // Diversity: entropy
      const counts = {};
      for (const t of tokens) counts[t] = (counts[t] || 0) + 1;
      const probs = Object.values(counts).map(c => c / tokens.length);
      const entropy = -probs.reduce((sum, p) => sum + p * Math.log2(p), 0);
      const maxEntropy = Math.log2(Object.keys(counts).length);
      const diversity = maxEntropy > 0 ? entropy / maxEntropy : 0;

      // Ubiquity: how many sequences have this position
      const ubiquity = tokens.length / this.sequences.length;

      totalDiversity += diversity;
      totalUbiquity += ubiquity;
      positions++;
    }

    const avgDiversity = positions ? totalDiversity / positions : 0;
    const avgUbiquity = positions ? totalUbiquity / positions : 0;
    const eci = avgDiversity * avgUbiquity;

    this._updateECIDisplay(avgDiversity, avgUbiquity, eci);
    this.onECIChange({diversity: avgDiversity, ubiquity: avgUbiquity, eci});
  }

  _updateECIDisplay(div, ubi, eci) {
    const el = document.getElementById('eci-value');
    if (el) el.textContent = `ECI=${eci.toFixed(3)} (D=${div.toFixed(3)} × U=${ubi.toFixed(3)})`;
  }

  getState() {
    return {
      sequences: this.sequences.map(s => [...s]),
      reference: [...this.reference],
      alphabet: [...this.alphabet],
      maxLength: this.maxLength,
    };
  }

  destroy() {
    if (this.worker) {
      this.worker.terminate();
      this.worker = null;
    }
    this.container.innerHTML = '';
  }
}