/** TourEngine - Guided walkthrough engine for labs.

Features:
- Step-by-step guided tours with highlighted targets
- Inline tooltips anchored to elements (no modal overlays)
- Auto-scroll with smooth animation
- Resume from localStorage (inline prompt, no native dialogs)
- Skip/exit controls
- Per-lab first-visit tours (course spine): each lab teaches itself once

Usage:
  const tour = new TourEngine({tourId: 'paper-reader'});
  tour.load({steps: [...]});
  tour.start();
*/

export class TourEngine {
  constructor(options = {}) {
    this.tourId = options.tourId || 'default';
    this.steps = [];
    this.currentStep = -1;
    this.paused = false;
    this.autoAdvance = options.autoAdvance ?? false;
    this.autoAdvanceDelay = options.autoAdvanceDelay || 5000;
    this.onStepChange = options.onStepChange || (() => {});
    this.onComplete = options.onComplete || (() => {});
    this.onSkip = options.onSkip || (() => {});

    this.overlay = null;
    this.tooltip = null;
    this.controls = null;
    this.highlight = null;
    this.currentTarget = null;
    this.autoTimer = null;
  }

  load(tourData) {
    this.steps = tourData.steps || [];
    this.currentStep = -1;
  }

  loadFromJSON(json) {
    const data = typeof json === 'string' ? JSON.parse(json) : json;
    this.load(data);
  }

  async loadFromURL(url) {
    const resp = await fetch(url);
    if (!resp.ok) throw new Error(`Failed to load tour: ${resp.status}`);
    const data = await resp.json();
    this.load(data);
  }

  start(stepIndex = 0) {
    if (!this.steps.length) {
      console.warn('[TourEngine] No steps loaded');
      return;
    }
    this._createUI();
    this.goToStep(stepIndex);
  }

  goToStep(index) {
    if (index < 0 || index >= this.steps.length) return false;
    this.currentStep = index;
    this._renderStep();
    this.onStepChange(this.currentStep, this.steps[this.currentStep]);
    return true;
  }

  next() {
    if (this.currentStep < this.steps.length - 1) {
      this.goToStep(this.currentStep + 1);
    } else {
      this.complete();
    }
  }

  previous() {
    if (this.currentStep > 0) {
      this.goToStep(this.currentStep - 1);
    }
  }

  pause() {
    this.paused = true;
    this._clearAutoAdvance();
  }

  resume() {
    this.paused = false;
    this._maybeAutoAdvance();
  }

  skip() {
    this.onSkip(this.currentStep);
    this.end();
  }

  end() {
    this._clearAutoAdvance();
    this._destroyUI();
    this.currentStep = -1;
    this.onComplete();
  }

  complete() {
    this.end();
  }

  // Private methods

  _createUI() {
    // Highlight overlay
    this.highlight = document.createElement('div');
    this.highlight.className = 'tour-highlight';
    document.body.appendChild(this.highlight);

    // Tooltip
    this.tooltip = document.createElement('div');
    this.tooltip.className = 'tour-tooltip';
    this.tooltip.setAttribute('role', 'dialog');
    this.tooltip.setAttribute('aria-label', 'Tour guiado');
    this.tooltip.innerHTML = `
      <div class="tour-tooltip-header">
        <span class="tour-step-counter"></span>
        <button class="tour-close" aria-label="Cerrar tour">✕</button>
      </div>
      <div class="tour-tooltip-body"></div>
      <div class="tour-dots"></div>
      <div class="tour-tooltip-footer">
        <button class="tour-prev">← Anterior</button>
        <button class="tour-next">Siguiente →</button>
        <button class="tour-skip">Saltar tour</button>
      </div>
    `;
    document.body.appendChild(this.tooltip);

    // Bind events
    this.tooltip.querySelector('.tour-close').addEventListener('click', () => this.end());
    this.tooltip.querySelector('.tour-skip').addEventListener('click', () => this.skip());
    this.tooltip.querySelector('.tour-prev').addEventListener('click', () => this.previous());
    this.tooltip.querySelector('.tour-next').addEventListener('click', () => this.next());
  }

  _renderStep() {
    const step = this.steps[this.currentStep];
    if (!step) return;

    // Find target element
    this.currentTarget = this._findTarget(step.target);
    if (!this.currentTarget) {
      console.warn(`[TourEngine] Target not found: ${step.target}`);
      this._handleMissingTarget(step);
      return;
    }

    // Update tooltip content
    const body = this.tooltip.querySelector('.tour-tooltip-body');
    body.innerHTML = step.content || '';

    // Update counter
    this.tooltip.querySelector('.tour-step-counter').textContent =
      `Paso ${this.currentStep + 1} de ${this.steps.length}`;

    // Update step dots
    var dotsContainer = this.tooltip.querySelector('.tour-dots');
    dotsContainer.innerHTML = '';
    for (var i = 0; i < this.steps.length; i++) {
      var dot = document.createElement('span');
      dot.className = 'tour-dot' + (i === this.currentStep ? ' current' : '') + (i < this.currentStep ? ' done' : '');
      dotsContainer.appendChild(dot);
    }

    // Update button states
    this.tooltip.querySelector('.tour-prev').disabled = this.currentStep === 0;
    const isLast = this.currentStep === this.steps.length - 1;
    this.tooltip.querySelector('.tour-next').textContent = isLast ? 'Finalizar' : 'Siguiente →';
    this.tooltip.querySelector('.tour-next').disabled = false;
    this.tooltip.querySelector('.tour-skip').textContent = 'Saltar tour';

    // Position tooltip
    this._positionTooltip(step.position || 'bottom');

    // Highlight target
    this._highlightTarget();

    // Scroll into view
    this.currentTarget.scrollIntoView({behavior: 'smooth', block: 'center'});

    // Save position
    this._savePosition();

    // Auto-advance
    this._maybeAutoAdvance();
  }

  _findTarget(selector) {
    if (!selector) return null;
    if (typeof selector === 'function') return selector();
    if (typeof selector === 'string') return document.querySelector(selector);
    return selector;
  }

  _handleMissingTarget(step) {
    if (step.onMissing === 'skip') {
      console.warn(`[TourEngine] Target missing, skipping: ${step.target}`);
      this.next();
    } else if (step.onMissing === 'fallback') {
      // Show tooltip centered in viewport
      this.currentTarget = null;
      this.tooltip.style.top = '50%';
      this.tooltip.style.left = '50%';
      this.tooltip.style.transform = 'translate(-50%, -50%)';
      this.highlight.style.display = 'none';
    } else {
      // Default: show error in tooltip
      const body = this.tooltip.querySelector('.tour-tooltip-body');
      body.innerHTML = `
        <p class="tour-error">No se encontró el elemento: <code>${step.target}</code></p>
        <p class="tour-error">El tour continuará en 3 segundos...</p>
      `;
      setTimeout(() => this.next(), 3000);
    }
  }

  _positionTooltip(position) {
    if (!this.currentTarget) {
      // Centered fallback
      this.tooltip.style.top = '50%';
      this.tooltip.style.left = '50%';
      this.tooltip.style.transform = 'translate(-50%, -50%)';
      return;
    }

    const rect = this.currentTarget.getBoundingClientRect();
    const tooltipRect = this.tooltip.getBoundingClientRect();
    const gap = 12;

    let top, left;

    switch (position) {
      case 'top':
        top = rect.top - tooltipRect.height - 10;
        left = rect.left + rect.width / 2 - tooltipRect.width / 2;
        break;
      case 'bottom':
        top = rect.bottom + 10;
        left = rect.left + rect.width / 2 - tooltipRect.width / 2;
        break;
      case 'left':
        top = rect.top + rect.height / 2 - tooltipRect.height / 2;
        left = rect.left - tooltipRect.width - 10;
        break;
      case 'right':
        top = rect.top + rect.height / 2 - tooltipRect.height / 2;
        left = rect.right + 10;
        break;
      default:
        top = rect.bottom + 10;
        left = rect.left + rect.width / 2 - tooltipRect.width / 2;
    }

    // Keep in viewport
    const vw = window.innerWidth, vh = window.innerHeight;
    left = Math.max(10, Math.min(vw - tooltipRect.width - 10, left));
    top = Math.max(10, Math.min(vh - tooltipRect.height - 10, top));

    this.tooltip.style.top = `${top}px`;
    this.tooltip.style.left = `${left}px`;
    this.tooltip.style.transform = 'none';
  }

  _highlightTarget() {
    if (!this.currentTarget) {
      this.highlight.style.display = 'none';
      return;
    }

    const rect = this.currentTarget.getBoundingClientRect();
    const vw = document.documentElement.clientWidth;
    const vh = document.documentElement.clientHeight;
    const top = Math.max(0, rect.top - 4);
    const left = Math.max(0, rect.left - 4);
    this.highlight.style.display = 'block';
    this.highlight.style.top = `${top}px`;
    this.highlight.style.left = `${left}px`;
    this.highlight.style.width = `${Math.min(rect.width + 8, vw - left)}px`;
    this.highlight.style.height = `${Math.min(rect.height + 8, vh - top)}px`;
  }

  _maybeAutoAdvance() {
    if (!this.autoAdvance || this.paused) return;
    this._clearAutoAdvance();
    const step = this.steps[this.currentStep];
    const delay = step.autoAdvanceDelay || this.autoAdvanceDelay;
    this.autoTimer = setTimeout(() => {
      if (!this.paused) this.next();
    }, delay);
  }

  _clearAutoAdvance() {
    if (this.autoTimer) {
      clearTimeout(this.autoTimer);
      this.autoTimer = null;
    }
  }

  _savePosition() {
    try {
      localStorage.setItem(`libertad-tour-${this.tourId}`, JSON.stringify({
        step: this.currentStep,
        timestamp: Date.now()
      }));
    } catch (e) { /* ignore */ }
  }

  _renderResumePrompt(savedStep) {
    // Inline, design-system resume card — never a native confirm().
    const body = this.tooltip.querySelector('.tour-tooltip-body');
    body.innerHTML = `
      <p class="tour-resume-text">¿Continuar el tour desde el paso ${savedStep + 1}?</p>
      <div class="tour-resume-actions">
        <button class="tour-resume-yes">Continuar</button>
        <button class="tour-resume-no">Empezar de nuevo</button>
      </div>
    `;
    body.querySelector('.tour-resume-yes').addEventListener('click', () => this.goToStep(savedStep));
    body.querySelector('.tour-resume-no').addEventListener('click', () => {
      try { localStorage.removeItem(`libertad-tour-${this.tourId}`); } catch (e) {}
      this.goToStep(0);
    });
    this.tooltip.querySelector('.tour-step-counter').textContent = '';
    this.tooltip.querySelector('.tour-dots').innerHTML = '';
    this.tooltip.querySelector('.tour-prev').disabled = true;
    this.tooltip.querySelector('.tour-next').disabled = true;
    this.tooltip.querySelector('.tour-next').textContent = '';
    this.tooltip.querySelector('.tour-skip').textContent = 'Saltar tour';
    // Center the card.
    this.currentTarget = null;
    this.highlight.style.display = 'none';
    this.tooltip.style.top = '50%';
    this.tooltip.style.left = '50%';
    this.tooltip.style.transform = 'translate(-50%, -50%)';
    this.tooltip.style.maxWidth = '22rem';
  }

  _restorePosition() {
    try {
      const saved = localStorage.getItem(`libertad-tour-${this.tourId}`);
      if (!saved) return;
      const {step} = JSON.parse(saved);
      if (typeof step !== 'number' || step < 0 || step >= this.steps.length) return;
      // Show the resume card inside the (already visible) tooltip.
      this._renderResumePrompt(step);
    } catch (e) { /* ignore */ }
  }

  _destroyUI() {
    if (this.highlight) { this.highlight.remove(); this.highlight = null; }
    if (this.tooltip) { this.tooltip.remove(); this.tooltip = null; }
    this.currentTarget = null;
  }
}

/** Auto-start a first-visit tour for a lab. Fires once per lab (per course
 *  lesson), building steps from the page structure: eli5/canvas, the primary
 *  run control, the readout/verdict, and the "siguiente en la ruta" link.
 *  Returns the TourEngine instance or null if not started.
 *
 *  Storage split: the *done* marker (`libertad-tour-lab-<slug>-done`) is
 *  written only on complete/skip; the *position* blob
 *  (`libertad-tour-lab-<slug>`) is written on every step by _savePosition.
 *  A page return from an unfinished tour restarts once and shows the inline
 *  resume prompt at the last visited step. */
TourEngine.maybeAutoStartForLab = function(slug, extraSteps) {
  try {
    if (!slug) return null;
    var DONE_KEY = 'libertad-tour-lab-' + slug + '-done';
    var POS_KEY = 'libertad-tour-lab-' + slug;
    if (localStorage.getItem(DONE_KEY)) return null;
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return null;
    var steps = TourEngine._labSteps(slug);
    if (extraSteps && extraSteps.length) steps = steps.concat(extraSteps);
    if (!steps.length) return null;
    var tour = new TourEngine({tourId: 'lab-' + slug,
      onComplete: function () {
        try {
          localStorage.setItem(DONE_KEY, '1');
          localStorage.removeItem(POS_KEY);
        } catch (e) {}
      },
      onSkip: function () {
        try {
          localStorage.setItem(DONE_KEY, '1');
          localStorage.removeItem(POS_KEY);
        } catch (e) {}
      }
    });
    tour.load({steps: steps});
    // Capture the saved position *before* start() overwrites it (the first
    // rendered step calls _savePosition).
    var saved = null;
    try { saved = JSON.parse(localStorage.getItem(POS_KEY)); } catch (e) {}
    setTimeout(function() {
      tour.start(0);
      if (saved && typeof saved.step === 'number' && saved.step >= 0 && saved.step < steps.length) {
        tour._renderResumePrompt(saved.step);
      }
    }, 900);
    return tour;
  } catch (e) { return null; }
};

/** Build a generic per-lab tour from the page DOM. Selectors mirror the
 *  shared lab structure (h1, .eli5, canvas, primary run control, .readout,
 *  footer "siguiente" link). Content stays short — the toddler reads the
 *  shape, the reader the word. */
TourEngine._labSteps = function(slug) {
  var steps = [];
  var title = document.querySelector('h1');
  var eli5 = document.querySelector('.eli5');
  var canvas = document.querySelector('canvas');
  var runId = TourEngine._primaryRunId();
  var run = runId ? document.getElementById(runId) : null;
  var readout = document.querySelector('.readout');
  var nextLink = document.querySelector('a[href]');
  // Find the footer "siguiente en la ruta" link by text.
  var footerLinks = document.querySelectorAll('.note a');
  for (var i = 0; i < footerLinks.length; i++) {
    if (/siguiente en la ruta/i.test(footerLinks[i].textContent)) { nextLink = footerLinks[i]; break; }
  }

  if (eli5) {
    steps.push({
      target: eli5, position: 'bottom', onMissing: 'skip',
      content: '<p><strong>Bienvenido.</strong> Cada parada de la ruta es una lección: mirá, tocá, y los números te cuentan qué pasó.</p>'
    });
  } else if (canvas) {
    steps.push({ target: canvas, position: 'bottom', onMissing: 'skip',
      content: '<p><strong>Esta parada</strong> es un laboratorio. Se anima solo — mirá lo que pasa.</p>' });
  }

  if (canvas) {
    steps.push({ target: canvas, position: 'bottom', onMissing: 'skip',
      content: '<p><strong>El tablero</strong> se mueve solo. Tocá cualquier punto para probar vos.</p>' });
  }

  if (run) {
    steps.push({ target: run, position: 'bottom', onMissing: 'skip',
      content: '<p>Este botón <strong>corre y pausa</strong> la simulación. Tocalo para jugar.</p>' });
  }

  if (readout) {
    steps.push({ target: readout, position: 'top', onMissing: 'skip',
      content: '<p><strong>Estos números</strong> cambian solos y te dicen qué pasó en la lección.</p>' });
  }

  if (nextLink) {
    steps.push({ target: nextLink, position: 'top', onMissing: 'skip',
      content: '<p>¿Listo? <strong>Seguí la ruta</strong> y andá a la próxima parada.</p>' });
  }

  return steps;
};

/** Primary run control ids in the order they appear across labs. */
TourEngine._primaryRunIds = [
  'run-btn', 'step-btn', 'ev-run', 'bl-run', 'ac1d-run', 'life-run',
  'mini-run', 'sandbox-run', 'capacity-btn'
];

TourEngine._primaryRunId = function() {
  for (var i = 0; i < TourEngine._primaryRunIds.length; i++) {
    if (document.getElementById(TourEngine._primaryRunIds[i])) return TourEngine._primaryRunIds[i];
  }
  return null;
};

/** Legacy global first-visit tour (portada / paper). Kept for backward
 *  compatibility; new pages should use maybeAutoStartForLab(). */
TourEngine.maybeAutoStart = function(extraSteps) {
  try {
    var seen = JSON.parse(localStorage.getItem('libertad-visitado') || '{}');
    var currentSlug = document.body && document.body.dataset.navSlug;
    delete seen.portada;
    if (currentSlug) delete seen[currentSlug];
    if (Object.keys(seen).length > 0) return null;
    var tour = new TourEngine({tourId: 'first-visit'});
    var tours = JSON.parse(JSON.stringify(TourEngine.tours));
    if (extraSteps && extraSteps.length) {
      tours['first-visit'].steps = tours['first-visit'].steps.concat(extraSteps);
    }
    tour.load(tours['first-visit']);
    setTimeout(function() { tour.start(0); }, 600);
    return tour;
  } catch (e) { return null; }
};

/** Default tours */
TourEngine.tours = {
  'paper-reader': {
    steps: [
      {target: '.formula-widget[data-formula="gamma-margin"]', content: '<p>Arrastra <strong>γ</strong> para ver cómo cambia el margen de libertad-de-meta ℒ=1−γ.</p>', position: 'bottom'},
      {target: '.lab-chip[data-lab="sc-lab"]', content: '<p>Haz clic en <strong>▶ probalo en el lab</strong> para abrir el laboratorio S/C.</p>', position: 'top'},
      {target: '#site-nav', content: '<p>Usa la <strong>barra de navegación</strong> para moverte entre laboratorios.</p>', position: 'bottom'},
    ]
  },

  'first-visit': {
    steps: [
      {target: 'body', content: '<p>¡Bienvenido a <strong>Libertad Cuantificada</strong>! Esta web combina un paper riguroso con laboratorios interactivos.</p>', position: 'bottom'},
      {target: '.eli5', content: '<p>Busca los textos en <strong>itálica con fondo cálido</strong>: son explicaciones en lenguaje llano.</p>', position: 'bottom'},
      {target: '.formula-widget', content: '<p>Los <strong>widgets de fórmula</strong> (con deslizadores) sincronizan los laboratorios abiertos.</p>', position: 'bottom'},
    ]
  },};
