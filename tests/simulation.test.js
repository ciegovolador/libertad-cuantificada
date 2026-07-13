/**
 * Unit tests for pure simulation logic (analysis/simulation.js).
 * Run with: npx jest tests/simulation.test.js
 */

const {
  ruleTable,
  hashRow,
  stepAC1D,
  hammingDistance,
  hashGrid,
  stepLife,
  hammingDistanceGrid,
} = require('../analysis/simulation.js');

describe('AC 1D — ruleTable', () => {
  test('rule 0 -> all zeros', () => {
    expect(ruleTable(0)).toEqual([0, 0, 0, 0, 0, 0, 0, 0]);
  });

  test('rule 255 -> all ones', () => {
    expect(ruleTable(255)).toEqual([1, 1, 1, 1, 1, 1, 1, 1]);
  });

  test('rule 90 (Sierpiński) -> pattern', () => {
    // 90 = 0b01011010 -> bits[0]=0, bits[1]=1, bits[2]=0, bits[3]=1, bits[4]=1, bits[5]=0, bits[6]=1, bits[7]=0
    expect(ruleTable(90)).toEqual([0, 1, 0, 1, 1, 0, 1, 0]);
  });

  test('rule 110 (Class 4) -> pattern', () => {
    // 110 = 0b01101110
    expect(ruleTable(110)).toEqual([0, 1, 1, 1, 0, 1, 1, 0]);
  });

  test('rule 30 (chaos) -> pattern', () => {
    expect(ruleTable(30)).toEqual([0, 1, 1, 1, 1, 0, 0, 0]);
  });
});

describe('AC 1D — hashRow', () => {
  test('deterministic', () => {
    const row = new Uint8Array([1, 0, 1, 0, 1]);
    expect(hashRow(row)).toBe(hashRow(row));
  });

  test('different rows -> different hashes (usually)', () => {
    const a = new Uint8Array([1, 0, 0]);
    const b = new Uint8Array([0, 1, 0]);
    expect(hashRow(a)).not.toBe(hashRow(b));
  });

  test('empty row', () => {
    expect(hashRow(new Uint8Array(0))).toBe(2166136261);
  });
});

describe('AC 1D — stepAC1D', () => {
  test('rule 0 -> all zeros', () => {
    const row = new Uint8Array([1, 1, 1, 1]);
    const table = ruleTable(0);
    const next = stepAC1D(row, table);
    expect(next).toEqual(new Uint8Array([0, 0, 0, 0]));
  });

  test('rule 255 -> all ones', () => {
    const row = new Uint8Array([0, 0, 0, 0]);
    const table = ruleTable(255);
    const next = stepAC1D(row, table);
    expect(next).toEqual(new Uint8Array([1, 1, 1, 1]));
  });

  test('rule 90 (Sierpiński) from single seed', () => {
    const row = new Uint8Array(7);
    row[3] = 1; // single 1 in middle
    const table = ruleTable(90);
    const next = stepAC1D(row, table);
    // 90: pattern 111->0, 110->1, 101->0, 100->1, 011->1, 010->0, 001->1, 000->0
    // With seed 0010000: left=0,c=0,r=1->1; left=0,c=1,r=0->0; left=1,c=0,r=0->1
    expect(next[2]).toBe(1);
    expect(next[3]).toBe(0); // 010 -> 0
    expect(next[4]).toBe(1);
  });

  test('preserves length', () => {
    const row = new Uint8Array([1, 0, 1, 0, 1, 0, 1, 0]);
    const next = stepAC1D(row, ruleTable(110));
    expect(next.length).toBe(8);
  });
});

describe('AC 1D — hammingDistance', () => {
  test('identical rows -> 0', () => {
    const a = new Uint8Array([1, 0, 1, 0]);
    const b = new Uint8Array([1, 0, 1, 0]);
    expect(hammingDistance(a, b)).toBe(0);
  });

  test('all different -> length', () => {
    const a = new Uint8Array([1, 1, 1, 1]);
    const b = new Uint8Array([0, 0, 0, 0]);
    expect(hammingDistance(a, b)).toBe(4);
  });

  test('partial difference', () => {
    const a = new Uint8Array([1, 0, 1, 0]);
    const b = new Uint8Array([1, 1, 1, 0]);
    expect(hammingDistance(a, b)).toBe(1);
  });
});

describe('Game of Life — hashGrid', () => {
  test('deterministic', () => {
    const grid = new Uint8Array([1, 0, 0, 1, 0, 1, 1, 0, 0]);
    expect(hashGrid(grid)).toBe(hashGrid(grid));
  });
});

describe('Game of Life — stepLife', () => {
  test('block (still life) stays unchanged', () => {
    // 2x2 block in 4x4 grid
    const n = 4;
    const grid = new Uint8Array(n * n);
    grid[1 * n + 1] = 1;
    grid[1 * n + 2] = 1;
    grid[2 * n + 1] = 1;
    grid[2 * n + 2] = 1;
    const next = stepLife(grid, n);
    expect(next).toEqual(grid);
  });

  test('blinker (period 2) flips', () => {
    const n = 5;
    // Horizontal blinker at center
    const grid = new Uint8Array(n * n);
    grid[2 * n + 1] = 1;
    grid[2 * n + 2] = 1;
    grid[2 * n + 3] = 1;
    const next = stepLife(grid, n);
    // Should become vertical
    expect(next[1 * n + 2]).toBe(1);
    expect(next[2 * n + 2]).toBe(1);
    expect(next[3 * n + 2]).toBe(1);
    // Original horizontal should be dead
    expect(next[2 * n + 1]).toBe(0);
    expect(next[2 * n + 3]).toBe(0);
  });

  test('glider moves diagonally', () => {
    const n = 10;
    const grid = new Uint8Array(n * n);
    // Glider at (1,1)
    const cells = [[1, 2], [2, 3], [3, 1], [3, 2], [3, 3]];
    cells.forEach(([y, x]) => { grid[y * n + x] = 1; });
    const next = stepLife(grid, n);
    // After 1 step, glider moves down-right
    expect(next[2 * n + 3]).toBe(1); // new head
  });

  test('dead grid stays dead', () => {
    const n = 5;
    const grid = new Uint8Array(n * n);
    const next = stepLife(grid, n);
    expect(next).toEqual(grid);
  });
});

describe('Game of Life — hammingDistanceGrid', () => {
  test('identical -> 0', () => {
    const a = new Uint8Array([1, 0, 1, 0]);
    const b = new Uint8Array([1, 0, 1, 0]);
    expect(hammingDistanceGrid(a, b)).toBe(0);
  });

  test('all different -> length', () => {
    const a = new Uint8Array([1, 1, 1, 1]);
    const b = new Uint8Array([0, 0, 0, 0]);
    expect(hammingDistanceGrid(a, b)).toBe(4);
  });
});