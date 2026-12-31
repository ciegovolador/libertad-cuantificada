/** Heatmap - Canvas-based heatmap visualization for attention weights, CA states, etc. */

export class Heatmap {
  constructor(options = {}) {
    this.canvas = options.canvas || document.createElement('canvas');
    this.width = options.width || 400;
    this.height = options.height || 300;
    this.data = options.data || [[]];
    this.colorScheme = options.colorScheme || 'viridis'; // 'viridis', 'plasma', 'diverging', 'custom'
    this.customColors = options.customColors || null;
    this.showAxes = options.showAxes !== false;
    this.showValues = options.showValues || false;
    this.valueFormat = options.valueFormat || (v => v.toFixed(2));
    this.minValue = options.minValue;
    this.maxValue = options.maxValue;
    this.onHover = options.onHover || null;
    this.onClick = options.onClick || null;
    this.cellPadding = options.cellPadding || 0;
    this.showGrid = options.showGrid !== false;

    // Ensure canvas is in DOM if not provided
    if (!options.canvas) {
      this.canvas.style.display = 'block';
    }

    this.canvas.width = this.width * window.devicePixelRatio;
    this.canvas.height = this.height * window.devicePixelRatio;
    this.canvas.style.width = `${this.width}px`;
    this.canvas.style.height = `${this.height}px`;

    this.ctx = this.canvas.getContext('2d');
    this.ctx.scale(window.devicePixelRatio, window.devicePixelRatio);

    this._hoverCell = null;
    this._min = 0;
    this._max = 1;
    this._setupEvents();
    this._computeRange();
    this.render();
  }

  setData(data) {
    this.data = data || [[]];
    this._computeRange();
    this.render();
  }

  setColorScheme(scheme) {
    this.colorScheme = scheme;
    this.render();
  }

  _computeRange() {
    if (!this.data.length || !this.data[0].length) {
      this._min = 0;
      this._max = 1;
      return;
    }
    let min = Infinity, max = -Infinity;
    for (const row of this.data) {
      for (const val of row) {
        if (typeof val === 'number' && isFinite(val)) {
          min = Math.min(min, val);
          max = Math.max(max, val);
        }
      }
    }
    this._min = this.minValue !== undefined ? this.minValue : min;
    this._max = this.maxValue !== undefined ? this.maxValue : max;
    if (this._min === this._max) this._max = this._min + 1;
  }

  _setupEvents() {
    this.canvas.addEventListener('mousemove', e => this._onMouseMove(e));
    this.canvas.addEventListener('mouseleave', () => this._onMouseLeave());
    this.canvas.addEventListener('click', e => this._onClick(e));
  }

  _onMouseMove(e) {
    const rect = this.canvas.getBoundingClientRect();
    const x = e.clientX - rect.left;
    const y = e.clientY - rect.top;

    const cell = this._getCellAt(x, y);
    if (cell) {
      this._hoverCell = cell;
      this.canvas.style.cursor = 'pointer';
      if (this.onHover) this.onHover(cell, this.data[cell.row][cell.col]);
    } else {
      this._hoverCell = null;
      this.canvas.style.cursor = 'default';
    }
    this.render();
  }

  _onMouseLeave() {
    this._hoverCell = null;
    this.canvas.style.cursor = 'default';
    this.render();
  }

  _onClick(e) {
    const rect = this.canvas.getBoundingClientRect();
    const x = e.clientX - rect.left;
    const y = e.clientY - rect.top;
    const cell = this._getCellAt(x, y);
    if (cell && this.onClick) this.onClick(cell, this.data[cell.row][cell.col]);
  }

  _getCellAt(x, y) {
    if (!this.data.length) return null;
    const rows = this.data.length;
    const cols = this.data[0].length;
    const cellW = this.width / cols;
    const cellH = this.height / rows;
    const col = Math.floor(x / cellW);
    const row = Math.floor(y / cellH);
    if (row >= 0 && row < rows && col >= 0 && col < cols) {
      return {row, col, x: col * cellW, y: row * cellH, w: cellW, h: cellH};
    }
    return null;
  }

  render() {
    if (!this.data.length) return;

    const rows = this.data.length;
    const cols = this.data[0].length;
    const cellW = this.width / cols;
    const cellH = this.height / rows;

    this.ctx.clearRect(0, 0, this.width, this.height);

    // Draw cells
    for (let r = 0; r < rows; r++) {
      for (let c = 0; c < cols; c++) {
        const val = this.data[r][c];
        if (typeof val !== 'number' || !isFinite(val)) continue;

        const norm = (val - this._min) / (this._max - this._min);
        const color = this._getColor(norm);

        const x = c * (this.width / cols);
        const y = r * (this.height / rows);

        this.ctx.fillStyle = color;
        this.ctx.fillRect(x, y, cellW, cellH);

        // Highlight hovered cell
        if (this._hoverCell && this._hoverCell.row === r && this._hoverCell.col === c) {
          this.ctx.strokeStyle = 'rgba(255,255,255,0.8)';
          this.ctx.lineWidth = 2;
          this.ctx.strokeRect(x, y, cellW, cellH);
        }

        // Show value
        if (this.showValues) {
          this.ctx.fillStyle = this._getTextColor(norm);
          this.ctx.font = '10px sans-serif';
          this.ctx.textAlign = 'center';
          this.ctx.textBaseline = 'middle';
          this.ctx.fillText(this.valueFormat(val), x + cellW/2, y + cellH/2);
        }
      }
    }

    // Grid
    if (this.showGrid) {
      this.ctx.strokeStyle = 'rgba(0,0,0,0.1)';
      this.ctx.lineWidth = 0.5;
      for (let c = 0; c <= cols; c++) {
        const x = c * this.width / cols;
        this.ctx.beginPath();
        this.ctx.moveTo(x, 0);
        this.ctx.lineTo(x, this.height);
        this.ctx.stroke();
      }
      for (let r = 0; r <= rows; r++) {
        const y = r * this.height / rows;
        this.ctx.beginPath();
        this.ctx.moveTo(0, y);
        this.ctx.lineTo(this.width, y);
        this.ctx.stroke();
      }
    }
  }

  _getColor(norm) {
    const clamped = Math.max(0, Math.min(1, norm));

    if (this.customColors && this.customColors.length) {
      return this._interpolateColor(clamped, this.customColors);
    }

    switch (this.colorScheme) {
      case 'plasma':
        return this._interpolateColor(clamped, ['#0d0887', '#47039f', '#7301a8', '#a01983', '#cb4679', '#f06f55', '#f89441', '#f0f921']);
      case 'diverging':
        if (clamped < 0.5) {
          return this._interpolateColor(clamped * 2, ['#2166ac', '#67a9cf', '#d1e5f0', '#f7f7f7']);
        } else {
          return this._interpolateColor((clamped - 0.5) * 2, ['#f7f7f7', '#fddbc7', '#ef8a62', '#b2182b']);
        }
      case 'viridis':
      default:
        return this._interpolateColor(clamped, ['#440154', '#3b528b', '#21918c', '#5ec962', '#fde725']);
    }
  }

  _interpolateColor(t, colors) {
    if (t <= 0) return colors[0];
    if (t >= 1) return colors[colors.length - 1];
    const idx = t * (colors.length - 1);
    const i = Math.floor(idx);
    const f = idx - i;
    const c1 = this._parseColor(colors[i]);
    const c2 = this._parseColor(colors[i + 1]);
    return `rgb(${Math.round(c1.r + (c2.r - c1.r) * f)},${Math.round(c1.g + (c2.g - c1.g) * f)},${Math.round(c1.b + (c2.b - c1.b) * f)})`;
  }

  _parseColor(hex) {
    const m = hex.match(/^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i);
    return m ? {
      r: parseInt(m[1], 16),
      g: parseInt(m[2], 16),
      b: parseInt(m[3], 16)
    } : {r: 0, g: 0, b: 0};
  }

  _getTextColor(norm) {
    // White text on dark, black on light
    return norm > 0.5 ? '#ffffff' : '#000000';
  }

  destroy() {
    this.canvas.removeEventListener('mousemove', this._onMouseMove);
    this.canvas.removeEventListener('mouseleave', this._onMouseLeave);
    this.canvas.removeEventListener('click', this._onClick);
  }
}