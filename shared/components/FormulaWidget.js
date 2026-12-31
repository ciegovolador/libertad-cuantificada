/** FormulaWidget - Interactive formula widget for paper.html.

Mounts inline sliders for mathematical parameters that sync across
open lab pages via SyncClient.

Usage:
  const widget = new FormulaWidget({
    container: document.querySelector('#gamma-margin-widget'),
    formulaId: 'gamma-margin',
    param: 'γ',
    min: 0, max: 10, step: 0.01,
    defaultValue: 0.3,
    onChange: (value) => { console.log('γ =', value); }
  });
  widget.mount();
*/

import { SyncClient } from '../sync/SyncClient.js';
import { withRetry } from '../utils.js';

export class FormulaWidget {
  constructor(options = {}) {
    this.container = options.container;
    this.formulaId = options.formulaId || 'formula';
    this.param = options.param || 'x';
    this.min = options.min ?? 0;
    this.max = options.max ?? 10;
    this.step = options.step ?? 0.01;
    this.defaultValue = options.defaultValue ?? 0;
    this.unit = options.unit || '';
    this.label = options.label || this.param;
    this.onChange = options.onChange || (() => {});
    this.syncEnabled = options.syncEnabled !== false;

    this.value = this.defaultValue;
    this.element = null;
    this.slider = null;
    this.output = null;
    this.syncClient = null;
    this._localOnly = false;
    this._mounted = false;
  }

  mount() {
    if (this._mounted) return;
    this._buildUI();
    this._bindEvents();
    this._initSync();
    this._restoreState();
    this._mounted = true;
  }

  _buildUI() {
    this.element = document.createElement('div');
    this.element.className = 'formula-widget';
    this.element.innerHTML = `
      <label class="fw-label">
        <span class="fw-param">${this.label}</span>
        <span class="fw-value" data-value>${this.value.toFixed(this.step.toString().split('.')[1]?.length || 2)}</span>
        <span class="fw-unit">${this.unit}</span>
      </label>
      <div class="fw-slider-wrap">
        <input type="range" class="fw-slider" min="${this.min}" max="${this.max}" step="${this.step}" value="${this.value}">
        <div class="fw-hint">Arrastra para cambiar</div>
      </div>
    `;
    this.container.appendChild(this.element);

    this.slider = this.element.querySelector('.fw-slider');
    this.output = this.element.querySelector('[data-value]');
  }

  _bindEvents() {
    let rafId = null;
    this.slider.addEventListener('input', (e) => {
      const val = parseFloat(e.target.value);
      this._updateValue(val);
    });

    this.slider.addEventListener('change', (e) => {
      const val = parseFloat(e.target.value);
      this._commitValue(val);
    });

    // Keyboard support
    this.slider.addEventListener('keydown', (e) => {
      const step = e.shiftKey ? this.step * 10 : this.step;
      let val = this.value;
      if (e.key === 'ArrowRight' || e.key === 'ArrowUp') val += step;
      else if (e.key === 'ArrowLeft' || e.key === 'ArrowDown') val -= step;
      else return;
      val = Math.max(this.min, Math.min(this.max, val));
      this.slider.value = val;
      this._updateValue(val);
      this._commitValue(val);
    });

    // First interaction hint
    let hintShown = false;
    this.slider.addEventListener('mousedown', () => {
      if (!hintShown && !localStorage.getItem('libertad-formula-hint')) {
        this._showHint('Arrastra para ver sincronización en vivo');
        localStorage.setItem('libertad-formula-hint', '1');
        hintShown = true;
      }
    });
  }

  _updateValue(val) {
    this.value = val;
    this.slider.value = val;
    if (this.output) this.output.textContent = val.toFixed(this._decimals());
  }

  _commitValue(val) {
    this.value = val;
    this.onChange(val, this.formulaId);

    if (this.syncEnabled && !this._localOnly) {
      this._sendSync();
    }
    this._saveState();
  }

  _decimals() {
    const s = this.step.toString();
    return s.includes('.') ? s.split('.')[1].length : 0;
  }

  _initSync() {
    if (!this.syncEnabled) return;
    this.syncClient = new SyncClient({endpoint: '/api/sync'});
    this.syncClient.on('connected', () => {
      this._localOnly = false;
      this._updateSyncIndicator('live');
    });
    this.syncClient.on('disconnected', () => {
      this._localOnly = true;
      this._updateSyncIndicator('offline');
    });
    this.syncClient.on('formula_update', (data) => {
      if (data.formulaId === this.formulaId && data.params[this.param] !== undefined) {
        const val = data.params[this.param];
        if (val !== this.value) {
          this._updateValue(val);
          this.onChange(val, this.formulaId, true); // fromSync=true
        }
      }
    });
    this.syncClient.connect();
  }

  _sendSync() {
    if (!this.syncClient) return;
    withRetry(() => this.syncClient.send({
      type: 'formula_update',
      formulaId: this.formulaId,
      params: {[this.param]: this.value}
    }), {maxRetries: 3, baseDelay: 50})
      .catch(() => { this._localOnly = true; this._updateSyncIndicator('offline'); });
  }

  _saveState() {
    try {
      localStorage.setItem(`libertad-formula-${this.formulaId}`, JSON.stringify({
        value: this.value,
        ts: Date.now()
      }));
    } catch (e) { /* ignore */ }
  }

  _restoreState() {
    try {
      const saved = localStorage.getItem(`libertad-formula-${this.formulaId}`);
      if (saved) {
        const {value} = JSON.parse(saved);
        if (typeof value === 'number' && value >= this.min && value <= this.max) {
          this._updateValue(value);
        }
      }
    } catch (e) { /* ignore */ }
  }

  _updateSyncIndicator(status) {
    if (!this.element) return;
    let badge = this.element.querySelector('.fw-sync-badge');
    if (!badge) {
      badge = document.createElement('span');
      badge.className = 'fw-sync-badge';
      this.element.querySelector('.fw-label').appendChild(badge);
    }
    badge.className = 'fw-sync-badge ' + status;
    badge.textContent = status === 'live' ? '●' : status === 'offline' ? '✕' : '⏳';
  }

  _showHint(text) {
    const hint = document.createElement('div');
    hint.className = 'fw-hint-toast';
    hint.textContent = text;
    document.body.appendChild(hint);
    setTimeout(() => hint.classList.add('show'), 10);
    setTimeout(() => {
      hint.classList.remove('show');
      setTimeout(() => hint.remove(), 300);
    }, 3000);
  }

  destroy() {
    if (this.syncClient) this.syncClient.disconnect();
    if (this.element) this.element.remove();
    this._mounted = false;
  }
}

/** Static factory for common formulas */
FormulaWidget.create = {
  gammaMargin: (container, onChange) => new FormulaWidget({
    container, formulaId: 'gamma-margin', param: 'γ',
    label: 'γ', min: 0, max: 5, step: 0.01, defaultValue: 0.3,
    label: 'γ (reacción)', onChange
  }),

  temperature: (container, onChange) => new FormulaWidget({
    container, formulaId: 'attention-temp', param: 'T',
    label: 'T', min: 0.05, max: 5, step: 0.05, defaultValue: 1,
    label: 'Temperatura', onChange
  }),

  eigenvalue: (container, onChange) => new FormulaWidget({
    container, formulaId: 'continuation-eig', param: 'λ',
    label: 'λ', min: 0, max: 3, step: 0.01, defaultValue: 1,
    label: 'Autovalor |λ|', onChange
  }),

  gamma: (container, onChange) => new FormulaWidget({
    container, formulaId: 'pursuit-gamma', param: 'γ',
    label: 'γ', min: -2, max: 3, step: 0.01, defaultValue: 0.5,
    label: 'γ (reacción)', onChange
  }),
};