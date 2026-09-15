/**
 * Tests for TourEngine — guided walkthrough engine.
 * Tests state machine, missing-target fallbacks, and navigation
 * by testing the logic directly rather than through DOM rendering.
 *
 * Run with: node --experimental-vm-modules --test tests/tour-engine.test.mjs
 */

import { describe, it, before } from 'node:test';
import assert from 'node:assert/strict';
import { TourEngine } from '../analysis/shared/components/TourEngine.js';

/** Minimal DOM for TourEngine construction (avoids ReferenceError) */
function setupMinimalDom() {
  const makeEl = (customQuery) => ({
    tagName: 'DIV', className: '', innerHTML: '', textContent: '',
    style: {}, disabled: false, dataset: {},
    addEventListener: () => {},
    appendChild: () => {},
    remove: () => {},
    querySelector: (sel) => customQuery ? makeEl() : null,
    querySelectorAll: () => [makeEl()],
    getBoundingClientRect: () => ({ top: 0, left: 0, right: 100, bottom: 100, width: 100, height: 100 }),
  });
  global.window = { innerWidth: 1024, innerHeight: 768 };
  global.document = {
    body: { appendChild: () => {}, querySelector: () => null },
    createElement: () => makeEl(true),  // querySelector returns a nested mock
    querySelector: () => null,
  };
  const store = {};
  global.localStorage = {
    getItem: (k) => store[k] ?? null,
    setItem: (k, v) => { store[k] = String(v); },
    removeItem: (k) => { delete store[k]; },
    clear: () => { Object.keys(store).forEach(k => delete store[k]); },
  };
}

before(setupMinimalDom);

// ------------------------------------------------------------- constructor

describe('TourEngine — constructor', () => {
  it('should use default values', () => {
    const t = new TourEngine();
    assert.strictEqual(t.tourId, 'default');
    assert.deepStrictEqual(t.steps, []);
    assert.strictEqual(t.currentStep, -1);
    assert.strictEqual(t.paused, false);
    assert.strictEqual(t.autoAdvance, false);
    assert.strictEqual(t.autoAdvanceDelay, 5000);
  });

  it('should override defaults with options', () => {
    const t = new TourEngine({ tourId: 'my-tour', autoAdvance: true, autoAdvanceDelay: 3000 });
    assert.strictEqual(t.tourId, 'my-tour');
    assert.strictEqual(t.autoAdvance, true);
    assert.strictEqual(t.autoAdvanceDelay, 3000);
  });
});

// ------------------------------------------------------------- load

describe('TourEngine — load', () => {
  it('should set steps from data and reset position', () => {
    const t = new TourEngine();
    t.currentStep = 5;
    t.load({ steps: [{ target: '#foo' }, { target: '#bar' }] });
    assert.strictEqual(t.steps.length, 2);
    assert.strictEqual(t.currentStep, -1);
  });

  it('should handle empty steps', () => {
    const t = new TourEngine();
    t.load({ steps: [] });
    assert.strictEqual(t.steps.length, 0);
  });
});

describe('TourEngine — loadFromJSON', () => {
  it('should parse JSON string', () => {
    const t = new TourEngine();
    t.loadFromJSON('{"steps":[{"target":"#a"},{"target":"#b"}]}');
    assert.strictEqual(t.steps.length, 2);
  });

  it('should accept already-parsed object', () => {
    const t = new TourEngine();
    t.loadFromJSON({ steps: [{ target: '#x' }] });
    assert.strictEqual(t.steps.length, 1);
  });
});

// ------------------------------------------------------------- navigation

describe('TourEngine — goToStep', () => {
  it('should accept valid step index and set currentStep', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#a' }, { target: '#b' }];
    // Override _renderStep to avoid DOM
    t._renderStep = () => {};
    const result = t.goToStep(1);
    assert.strictEqual(result, true);
    assert.strictEqual(t.currentStep, 1);
  });

  it('should reject negative index', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#a' }];
    t._renderStep = () => {};
    const result = t.goToStep(-1);
    assert.strictEqual(result, false);
    assert.strictEqual(t.currentStep, -1);
  });

  it('should reject out-of-bounds index', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#a' }];
    t._renderStep = () => {};
    const result = t.goToStep(5);
    assert.strictEqual(result, false);
  });

  it('should call onStepChange callback', () => {
    let calledStep = -1;
    const t = new TourEngine({ onStepChange: (idx) => { calledStep = idx; } });
    t.steps = [{ target: '#a' }, { target: '#b' }];
    t._renderStep = () => {};
    t.goToStep(1);
    assert.strictEqual(calledStep, 1);
  });
});

describe('TourEngine — next', () => {
  it('should advance to next step', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#a' }, { target: '#b' }];
    t._renderStep = () => {};
    t.goToStep(0);
    t.next();
    assert.strictEqual(t.currentStep, 1);
  });

  it('should complete on last step', () => {
    let completed = false;
    const t = new TourEngine({ onComplete: () => { completed = true; } });
    t.steps = [{ target: '#a' }];
    t.currentStep = 0;
    t.next();
    assert.ok(completed);
  });

  it('should call onComplete on last step', () => {
    let completed = false;
    const t = new TourEngine({ onComplete: () => { completed = true; } });
    t.steps = [{ target: '#a' }];
    t.currentStep = 0;
    t.next();
    assert.ok(completed);
  });
});

describe('TourEngine — previous', () => {
  it('should go to previous step', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#a' }, { target: '#b' }];
    t._renderStep = () => {};
    t.currentStep = 1;
    t.previous();
    assert.strictEqual(t.currentStep, 0);
  });



  it('should not go below step 0', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#a' }];
    t.currentStep = 0;
    t.previous();
    assert.strictEqual(t.currentStep, 0);
  });
});

describe('TourEngine — skip', () => {
  it('should call onSkip callback with current step', () => {
    let skipStep = -1;
    const t = new TourEngine({ onSkip: (step) => { skipStep = step; } });
    t.steps = [{ target: '#a' }];
    t.currentStep = 0;
    t.skip();
    assert.strictEqual(skipStep, 0);
  });

  it('should end the tour (call onComplete)', () => {
    let completed = false;
    const t = new TourEngine({ onComplete: () => { completed = true; } });
    t.steps = [{ target: '#a' }];
    t.skip();
    assert.ok(completed);
  });
});

describe('TourEngine — end / complete', () => {
  it('should call onComplete on end', () => {
    let called = false;
    const t = new TourEngine({ onComplete: () => { called = true; } });
    t.end();
    assert.ok(called);
  });

  it('should reset currentStep to -1 on end', () => {
    const t = new TourEngine();
    t.currentStep = 3;
    t.end();
    assert.strictEqual(t.currentStep, -1);
  });

  it('should call onComplete on complete', () => {
    let called = false;
    const t = new TourEngine({ onComplete: () => { called = true; } });
    t.complete();
    assert.ok(called);
  });
});

// ------------------------------------------------------------- start

describe('TourEngine — start', () => {
  it('should warn but not crash with no steps', () => {
    const t = new TourEngine();
    t.start();
    assert.strictEqual(t.currentStep, -1);
  });

  it('should start with steps (no-op render in minimal DOM)', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#a' }];
    // _createUI will call document.createElement and appendChild
    // _renderStep will query tooltip elements (returns null) and hit missing target
    // This should not crash
    t.start();
    assert.strictEqual(t.currentStep, 0);
  });
});

// ------------------------------------------------------------- pause/resume

describe('TourEngine — pause/resume', () => {
  it('should set paused flag', () => {
    const t = new TourEngine();
    t.pause();
    assert.strictEqual(t.paused, true);
  });

  it('should clear paused flag on resume', () => {
    const t = new TourEngine();
    t.pause();
    t.resume();
    assert.strictEqual(t.paused, false);
  });
});

// ------------------------------------------------------------- _handleMissingTarget (unit)

describe('TourEngine — _handleMissingTarget', () => {
  it('should exist and handle "skip" mode', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#nonexistent', onMissing: 'skip' }, { target: '#b' }];
    t.currentStep = 0;
    // Mock _renderStep to avoid DOM dependency in goToStep
    t._renderStep = () => {};
    // Set up tooltip so _handleMissingTarget can query it
    const bodyEl = { innerHTML: '', style: {} };
    t.tooltip = {
      querySelector: (sel) => sel === '.tour-tooltip-body' ? bodyEl : null,
      style: {},
    };
    t.highlight = { style: {} };
    t._handleMissingTarget({ target: '#nonexistent', onMissing: 'skip' });
    assert.strictEqual(t.currentStep, 1);
  });

  it('should exist and handle "fallback" mode', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#x', onMissing: 'fallback' }];
    t.currentStep = 0;
    t.tooltip = {
      querySelector: () => null,
      style: {},
    };
    t.highlight = { style: {}, display: '' };
    t._handleMissingTarget({ target: '#x', onMissing: 'fallback' });
    // Should set centered position
    assert.strictEqual(t.highlight.style.display, 'none');
  });

  it('should exist and handle default mode (error + timeout)', () => {
    const t = new TourEngine();
    t.steps = [{ target: '#y' }];
    t.currentStep = 0;
    t.tooltip = {
      querySelector: () => {
        const el = { innerHTML: '', style: {} };
        return el;
      },
      style: {},
    };
    t.highlight = { style: {} };
    // Default mode: show error and schedule next() after 3s
    // We can't test timer timing, but verify no throw
    assert.doesNotThrow(() => t._handleMissingTarget({ target: '#y' }));
  });
});

// ------------------------------------------------------------- destroy

describe('TourEngine — destroy', () => {
  it('should clean up UI elements', () => {
    const t = new TourEngine();
    t.highlight = { remove: () => {} };
    t.tooltip = { remove: () => {} };
    t._destroyUI();
    assert.strictEqual(t.highlight, null);
    assert.strictEqual(t.tooltip, null);
    assert.strictEqual(t.currentTarget, null);
  });

  it('should handle no UI to destroy', () => {
    const t = new TourEngine();
    assert.doesNotThrow(() => t._destroyUI());
  });
});

// ------------------------------------------------------------- localStorage

describe('TourEngine — _savePosition / _restorePosition', () => {
  it('should save current step to localStorage', () => {
    const t = new TourEngine({ tourId: 'test-tour' });
    t.currentStep = 2;
    t.steps = [{}, {}, {}];
    t._savePosition();
    const saved = JSON.parse(global.localStorage.getItem('libertad-tour-test-tour'));
    assert.strictEqual(saved.step, 2);
  });

  it('should handle missing saved position', () => {
    const t = new TourEngine({ tourId: 'never-saved' });
    assert.doesNotThrow(() => t._restorePosition());
  });

  it('should handle corrupted saved position', () => {
    global.localStorage.setItem('libertad-tour-bad', 'corrupted{json');
    const t = new TourEngine({ tourId: 'bad' });
    assert.doesNotThrow(() => t._restorePosition());
  });
});

// ------------------------------------------------------------- default tours

describe('TourEngine — default tours', () => {
  it('should have paper-reader tour steps', () => {
    const tour = TourEngine.tours['paper-reader'];
    assert.ok(tour);
    assert.ok(tour.steps.length >= 2);
    assert.ok(tour.steps[0].target);
    assert.ok(tour.steps[0].content);
  });

  it('should have first-visit tour steps', () => {
    const tour = TourEngine.tours['first-visit'];
    assert.ok(tour);
    assert.ok(tour.steps.length >= 2);
  });

  it('should load default tour by ID', () => {
    const t = new TourEngine({ tourId: 'paper-reader' });
    t.load(TourEngine.tours['paper-reader']);
    assert.strictEqual(t.steps.length, TourEngine.tours['paper-reader'].steps.length);
  });
});
