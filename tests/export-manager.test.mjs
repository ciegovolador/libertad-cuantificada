/**
 * Tests for ExportManager — lab state export to JSON/CSV/ipynb.
 * Uses Node's built-in test runner.
 *
 * Run with: node --experimental-vm-modules --test tests/export-manager.test.mjs
 */

import { describe, it, before } from 'node:test';
import assert from 'node:assert/strict';
import { ExportManager } from '../analysis/shared/components/ExportManager.js';

const labId = 'test-lab';
const testState = {
  x: 0.5,
  labels: ['A', 'B'],
  tables: [
    { headers: ['x', 'y'], rows: [[1, 2], [3, 4]] }
  ]
};

describe('ExportManager — constructor', () => {
  it('should store labId and getState function', () => {
    const e = new ExportManager(labId, () => testState);
    assert.strictEqual(e.labId, labId);
    assert.strictEqual(typeof e.getState, 'function');
  });
});

describe('ExportManager — toJSON', () => {
  it('should produce valid JSON with lab, timestamp, version, state', () => {
    const e = new ExportManager(labId, () => testState);
    const json = JSON.parse(e.toJSON());
    assert.strictEqual(json.lab, labId);
    assert.strictEqual(json.version, '1.0');
    assert.ok(json.timestamp);
    assert.deepStrictEqual(json.state, testState);
  });
});

describe('ExportManager — toCSV', () => {
  it('should return CSV from tabular state', () => {
    const e = new ExportManager(labId, () => testState);
    const csv = e.toCSV();
    assert.ok(csv.includes('x,y'));
    assert.ok(csv.includes('1,2'));
    assert.ok(csv.includes('3,4'));
  });

  it('should throw if no tables in state', () => {
    const e = new ExportManager(labId, () => ({ x: 1 }));
    assert.throws(() => e.toCSV(), /No tabular data/);
  });

  it('should handle empty tables gracefully', () => {
    const e = new ExportManager(labId, () => ({ tables: [{ headers: [], rows: [] }] }));
    const csv = e.toCSV();
    assert.strictEqual(typeof csv, 'string');
  });
});

describe('ExportManager — toNotebook', () => {
  it('should produce valid .ipynb with nbformat 4', () => {
    const e = new ExportManager(labId, () => testState);
    const nb = JSON.parse(e.toNotebook());
    assert.strictEqual(nb.nbformat, 4);
    assert.strictEqual(nb.nbformat_minor, 4);
    assert.ok(nb.metadata.kernelspec);
    assert.strictEqual(nb.metadata.kernelspec.language, 'javascript');
  });

  it('should include a markdown cell and a code cell', () => {
    const e = new ExportManager(labId, () => testState);
    const nb = JSON.parse(e.toNotebook());
    assert.strictEqual(nb.cells.length, 2);
    assert.strictEqual(nb.cells[0].cell_type, 'markdown');
    assert.strictEqual(nb.cells[1].cell_type, 'code');
    assert.ok(nb.cells[1].source[0].includes('const state ='));
  });
});

describe('ExportManager — toObservable', () => {
  it('should produce an Observable notebook snippet', () => {
    const e = new ExportManager(labId, () => testState);
    const obs = e.toObservable();
    assert.ok(obs.includes('name:'));
    assert.ok(obs.includes('test-lab state'));
    assert.ok(obs.includes('inputs:'));
  });
});

describe('ExportManager — _csvEscape', () => {
  it('should return empty string for null/undefined', () => {
    const e = new ExportManager(labId, () => ({}));
    assert.strictEqual(e._csvEscape(null), '');
    assert.strictEqual(e._csvEscape(undefined), '');
  });

  it('should quote values containing commas', () => {
    const e = new ExportManager(labId, () => ({}));
    assert.strictEqual(e._csvEscape('a,b'), '"a,b"');
  });

  it('should quote values containing quotes', () => {
    const e = new ExportManager(labId, () => ({}));
    assert.strictEqual(e._csvEscape('a"b'), '"a""b"');
  });

  it('should not quote simple values', () => {
    const e = new ExportManager(labId, () => ({}));
    assert.strictEqual(e._csvEscape(42), '42');
    assert.strictEqual(e._csvEscape('hello'), 'hello');
  });
});

describe('ExportManager — _tableToCSV', () => {
  it('should return empty string for empty table', () => {
    const e = new ExportManager(labId, () => ({}));
    assert.strictEqual(e._tableToCSV({}), '');
  });

  it('should join headers and rows into CSV', () => {
    const e = new ExportManager(labId, () => ({}));
    const csv = e._tableToCSV({ headers: ['a', 'b'], rows: [[1, 2]] });
    assert.strictEqual(csv, 'a,b\n1,2');
  });
});

describe('ExportManager — exportAndDownload', () => {
  it('should default to ipynb format', () => {
    const e = new ExportManager(labId, () => testState);
    let captured = null;
    e.download = (content, filename, mimeType) => {
      captured = { content, filename, mimeType };
    };
    e.exportAndDownload();
    assert.ok(captured.filename.endsWith('.ipynb'));
    assert.strictEqual(captured.mimeType, 'application/json');
  });

  it('should throw for unknown format', () => {
    const e = new ExportManager(labId, () => testState);
    assert.throws(() => e.exportAndDownload('xyz'), /Unknown format/);
  });
});
