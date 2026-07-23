/**
 * Tests for FormulaWidget — interactive formula widget for paper.html.
 * Tests constructor, state management, callbacks, and localStorage
 * without requiring DOM (the widget is created but never mounted).
 *
 * Run with: node --experimental-vm-modules --test tests/formula-widget.test.mjs
 */

import { describe, it, before } from 'node:test';
import assert from 'node:assert/strict';
import { FormulaWidget } from '../analysis/shared/components/FormulaWidget.js';

before(() => {
  global.window = {};
  // Mock localStorage (not available in Node)
  const store = {};
  global.localStorage = {
    getItem: (key) => store[key] ?? null,
    setItem: (key, val) => { store[key] = String(val); },
    removeItem: (key) => { delete store[key]; },
    clear: () => { Object.keys(store).forEach(k => delete store[k]); },
    get length() { return Object.keys(store).length; },
    key: (i) => Object.keys(store)[i] ?? null,
  };
});

describe('FormulaWidget — constructor', () => {
  it('should use default values', () => {
    const fw = new FormulaWidget({ container: null });
    assert.strictEqual(fw.formulaId, 'formula');
    assert.strictEqual(fw.param, 'x');
    assert.strictEqual(fw.min, 0);
    assert.strictEqual(fw.max, 10);
    assert.strictEqual(fw.step, 0.01);
    assert.strictEqual(fw.defaultValue, 0);
    assert.strictEqual(fw.value, 0);
    assert.strictEqual(fw.syncEnabled, true);
    assert.strictEqual(fw._mounted, false);
    assert.strictEqual(fw.element, null);
  });

  it('should override defaults with custom options', () => {
    const onChange = (v) => {};
    const fw = new FormulaWidget({
      container: null,
      formulaId: 'gamma-margin',
      param: 'γ',
      min: -5,
      max: 10,
      step: 0.5,
      defaultValue: 2.5,
      unit: 'rad',
      label: 'Gamma',
      onChange,
      syncEnabled: false,
    });
    assert.strictEqual(fw.formulaId, 'gamma-margin');
    assert.strictEqual(fw.param, 'γ');
    assert.strictEqual(fw.min, -5);
    assert.strictEqual(fw.max, 10);
    assert.strictEqual(fw.step, 0.5);
    assert.strictEqual(fw.defaultValue, 2.5);
    assert.strictEqual(fw.value, 2.5);
    assert.strictEqual(fw.unit, 'rad');
    assert.strictEqual(fw.label, 'Gamma');
    assert.strictEqual(fw.onChange, onChange);
    assert.strictEqual(fw.syncEnabled, false);
  });
});

describe('FormulaWidget — _decimals', () => {
  it('should return correct decimal count from step', () => {
    const fw = new FormulaWidget({ container: null, step: 0.01 });
    assert.strictEqual(fw._decimals(), 2);
  });

  it('should return 0 for integer step', () => {
    const fw = new FormulaWidget({ container: null, step: 1 });
    assert.strictEqual(fw._decimals(), 0);
  });

  it('should handle step like 0.05', () => {
    const fw = new FormulaWidget({ container: null, step: 0.05 });
    assert.strictEqual(fw._decimals(), 2);
  });
});

describe('FormulaWidget — _updateValue', () => {
  it('should update internal value', () => {
    const fw = new FormulaWidget({ container: null, step: 0.1 });
    fw.slider = { value: 0 }; // mount usually sets this
    fw.output = { textContent: '' };
    fw._updateValue(3.5);
    assert.strictEqual(fw.value, 3.5);
    assert.strictEqual(fw.slider.value, 3.5);
  });

  it('should handle null output gracefully', () => {
    const fw = new FormulaWidget({ container: null, step: 0.1 });
    fw.slider = { value: 0 };
    fw.output = null;
    fw._updateValue(2.0); // should not throw
    assert.strictEqual(fw.value, 2.0);
  });
});

describe('FormulaWidget — _commitValue', () => {
  it('should call onChange with value and formulaId', () => {
    let calledValue, calledId;
    const fw = new FormulaWidget({
      container: null,
      formulaId: 'test-id',
      onChange: (v, id) => { calledValue = v; calledId = id; },
    });
    fw._commitValue(42);
    assert.strictEqual(calledValue, 42);
    assert.strictEqual(calledId, 'test-id');
  });

  it('should call onChange with default callback', () => {
    const fw = new FormulaWidget({ container: null });
    assert.doesNotThrow(() => fw._commitValue(5));
  });

  it('should save to localStorage after commit', () => {
    const fw = new FormulaWidget({ container: null, formulaId: 'gamma', step: 0.01 });
    fw._commitValue(0.75);
    const saved = JSON.parse(global.localStorage.getItem('libertad-formula-gamma'));
    assert.strictEqual(saved.value, 0.75);
  });

  it('should not send sync when sync disabled', () => {
    const fw = new FormulaWidget({ container: null, syncEnabled: false });
    fw._commitValue(3); // should not create SyncClient
    assert.strictEqual(fw.syncClient, null);
  });
});

describe('FormulaWidget — _saveState and _restoreState', () => {
  it('should write value to localStorage', () => {
    const fw = new FormulaWidget({ container: null, formulaId: 'temp', step: 0.1 });
    fw.value = 37.5;
    fw._saveState();
    const saved = JSON.parse(global.localStorage.getItem('libertad-formula-temp'));
    assert.strictEqual(saved.value, 37.5);
  });

  it('should restore value from localStorage', () => {
    global.localStorage.setItem('libertad-formula-restore-test', JSON.stringify({ value: 8.5 }));
    const fw = new FormulaWidget({ container: null, formulaId: 'restore-test', min: 0, max: 10, step: 0.1 });
    fw._restoreState();
    assert.strictEqual(fw.value, 8.5);
  });

  it('should reject out-of-range restored values', () => {
    global.localStorage.setItem('libertad-formula-out', JSON.stringify({ value: 99 }));
    const fw = new FormulaWidget({ container: null, formulaId: 'out', min: 0, max: 10 });
    fw._restoreState();
    assert.strictEqual(fw.value, 0);
  });

  it('should reject NaN restored values', () => {
    global.localStorage.setItem('libertad-formula-nan', JSON.stringify({ value: 'not-a-number' }));
    const fw = new FormulaWidget({ container: null, formulaId: 'nan', min: 0, max: 10 });
    fw._restoreState();
    assert.strictEqual(fw.value, 0);
  });

  it('should handle corrupted localStorage gracefully', () => {
    global.localStorage.setItem('libertad-formula-bad', '{corrupted');
    const fw = new FormulaWidget({ container: null, formulaId: 'bad' });
    assert.doesNotThrow(() => fw._restoreState());
  });
});

describe('FormulaWidget — destroy', () => {
  it('should not throw when never mounted', () => {
    const fw = new FormulaWidget({ container: null });
    assert.doesNotThrow(() => fw.destroy());
  });

  it('should set _mounted to false', () => {
    const fw = new FormulaWidget({ container: null });
    fw._mounted = true;
    fw.destroy();
    assert.strictEqual(fw._mounted, false);
  });
});

describe('FormulaWidget — static factory create', () => {
  it('should have gammaMargin factory', () => {
    const fw = FormulaWidget.create.gammaMargin(null, () => {});
    assert.strictEqual(fw.formulaId, 'gamma-margin');
    assert.strictEqual(fw.param, 'γ');
    assert.strictEqual(fw.min, 0);
    assert.strictEqual(fw.max, 5);
  });

  it('should have temperature factory', () => {
    const fw = FormulaWidget.create.temperature(null, () => {});
    assert.strictEqual(fw.formulaId, 'attention-temp');
    assert.strictEqual(fw.param, 'T');
    assert.strictEqual(fw.min, 0.05);
    assert.strictEqual(fw.max, 5);
  });

  it('should have eigenvalue factory', () => {
    const fw = FormulaWidget.create.eigenvalue(null, () => {});
    assert.strictEqual(fw.formulaId, 'continuation-eig');
    assert.strictEqual(fw.param, 'λ');
    assert.strictEqual(fw.min, 0);
    assert.strictEqual(fw.max, 3);
  });

  it('should have gamma factory', () => {
    const fw = FormulaWidget.create.gamma(null, () => {});
    assert.strictEqual(fw.formulaId, 'pursuit-gamma');
    assert.strictEqual(fw.param, 'γ');
    assert.strictEqual(fw.min, -2);
    assert.strictEqual(fw.max, 3);
  });
});
