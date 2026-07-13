/**
 * Pure simulation logic for AC 1D and Game of Life.
 * Extracted from build_ac_lab.py for unit testing.
 * Run with: npx jest tests/simulation.test.js
 */

/**
 * Rule table for elementary CA (0-255).
 * bits[pattern 0..7] -> next state
 * @param {number} n - rule number (0-255)
 * @returns {number[]} 8-bit array
 */
function ruleTable(n) {
  const bits = [];
  for (let i = 0; i < 8; i++) bits.push((n >> i) & 1);
  return bits;
}

/**
 * Hash a row for distinct-row counting (FNV-1a).
 * @param {Uint8Array} r
 * @returns {number}
 */
function hashRow(r) {
  let h = 2166136261;
  for (let i = 0; i < r.length; i++) {
    h ^= r[i];
    h = (h * 16777619) >>> 0;
  }
  return h;
}

/**
 * Step AC 1D by one generation.
 * @param {Uint8Array} row - current row
 * @param {number[]} table - rule table from ruleTable()
 * @returns {Uint8Array} next row
 */
function stepAC1D(row, table) {
  const w = row.length;
  const next = new Uint8Array(w);
  for (let i = 0; i < w; i++) {
    const l = row[(i - 1 + w) % w];
    const c = row[i];
    const r = row[(i + 1) % w];
    const idx = (l << 2) | (c << 1) | r;
    next[i] = table[idx];
  }
  return next;
}

/**
 * Hamming distance between two equal-length rows.
 * @param {Uint8Array} a
 * @param {Uint8Array} b
 * @returns {number}
 */
function hammingDistance(a, b) {
  let d = 0;
  for (let i = 0; i < a.length; i++) if (a[i] !== b[i]) d++;
  return d;
}

/**
 * Hash a grid for distinct-state counting (FNV-1a).
 * @param {Uint8Array} g
 * @returns {number}
 */
function hashGrid(g) {
  let h = 2166136261;
  for (let i = 0; i < g.length; i++) {
    h ^= g[i];
    h = (h * 16777619) >>> 0;
  }
  return h;
}

/**
 * Compute next generation for Game of Life (Moore neighborhood, toroidal).
 * @param {Uint8Array} grid - flat n*n grid
 * @param {number} n - grid dimension
 * @returns {Uint8Array} next generation
 */
function stepLife(grid, n) {
  const next = new Uint8Array(n * n);
  const idx = (x, y) => ((y % n) + n) % n * n + ((x % n) + n) % n;
  for (let y = 0; y < n; y++) {
    for (let x = 0; x < n; x++) {
      let count = 0;
      for (let dy = -1; dy <= 1; dy++) {
        for (let dx = -1; dx <= 1; dx++) {
          if (dx || dy) count += grid[idx(x + dx, y + dy)];
        }
      }
      const alive = grid[idx(x, y)];
      next[idx(x, y)] = (alive && (count === 2 || count === 3)) || (!alive && count === 3) ? 1 : 0;
    }
  }
  return next;
}

/**
 * Hamming distance between two equal-length grids.
 * @param {Uint8Array} a
 * @param {Uint8Array} b
 * @returns {number}
 */
function hammingDistanceGrid(a, b) {
  let d = 0;
  for (let i = 0; i < a.length; i++) if (a[i] !== b[i]) d++;
  return d;
}

module.exports = {
  ruleTable,
  hashRow,
  stepAC1D,
  hammingDistance,
  hashGrid,
  stepLife,
  hammingDistanceGrid,
};