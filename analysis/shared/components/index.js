/** Shared Components - Barrel Export */

export { FormulaWidget } from './FormulaWidget.js';
export { SequenceEditor } from './SequenceEditor.js';
export { Heatmap } from './Heatmap.js';
export { TourEngine } from './TourEngine.js';
export { ExportManager } from './ExportManager.js';
export { EmbedBuilder } from './EmbedBuilder.js';
export { withRetry, sleep, debounce, throttle } from './utils.js';
export { SyncClient } from '../sync/SyncClient.js';

// Component factory for lazy loading
export const Components = {
  FormulaWidget: () => import('./FormulaWidget.js').then(m => m.FormulaWidget),
  SequenceEditor: () => import('./SequenceEditor.js').then(m => m.SequenceEditor),
  Heatmap: () => import('./Heatmap.js').then(m => m.Heatmap),
  TourEngine: () => import('./TourEngine.js').then(m => m.TourEngine),
  ExportManager: () => import('./ExportManager.js').then(m => m.ExportManager),
  EmbedBuilder: () => import('./EmbedBuilder.js').then(m => m.EmbedBuilder),
};

/** Helper to create a component instance with defaults */
export function createComponent(type, options = {}) {
  const factory = Components[type];
  if (!factory) throw new Error(`Unknown component type: ${type}`);
  return factory().then(Module => new Module.default(options));
}

/** Pre-configured component presets */
export const Presets = {
  formula: {
    gammaMargin: (container, onChange) =>
      FormulaWidget.create.gammaMargin(container, onChange),
    temperature: (container, onChange) =>
      FormulaWidget.create.temperature(container, onChange),
    eigenvalue: (container, onChange) =>
      FormulaWidget.create.eigenvalue(container, onChange),
    gamma: (container, onChange) =>
      FormulaWidget.create.gamma(container, onChange),
  },

  tour: {
    'paper-reader': TourEngine.tours['paper-reader'],
    'first-visit': TourEngine.tours['first-visit'],
  },

  embed: {
    iframe: (labSlug, opts) => new EmbedBuilder().generateIframe(labSlug, opts),
    webComponent: (labSlug, opts) => new EmbedBuilder().generateWebComponent(labSlug, opts),
    oembed: (labSlug, opts) => new EmbedBuilder().generateOEmbed(labSlug, opts),
    all: (labSlug, opts) => new EmbedBuilder().generateAll(labSlug, opts),
  },
};

export default {
  FormulaWidget,
  SequenceEditor,
  Heatmap,
  TourEngine,
  ExportManager,
  EmbedBuilder,
  SyncClient,
  withRetry,
  sleep,
  debounce,
  throttle,
  Components,
  Presets,
  createComponent,
};