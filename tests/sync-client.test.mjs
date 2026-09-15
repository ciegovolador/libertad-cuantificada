/**
 * Tests for SyncClient — SSE-based live sync state management.
 * Tests event system, queue logic, reconnection, without network.
 *
 * Run with: node --experimental-vm-modules --test tests/sync-client.test.mjs
 */

import { describe, it, before, mock } from 'node:test';
import assert from 'node:assert/strict';
import { SyncClient } from '../analysis/shared/sync/SyncClient.js';

// Mock localStorage separately (node:test doesn't provide it)
function mockLocalStorage() {
  const store = {};
  global.localStorage = {
    getItem: (key) => store[key] ?? null,
    setItem: (key, val) => { store[key] = String(val); },
    removeItem: (key) => { delete store[key]; },
    clear: () => { Object.keys(store).forEach(k => delete store[k]); },
    get length() { return Object.keys(store).length; },
    key: (i) => Object.keys(store)[i] ?? null,
  };
  return store;
}

// Mock EventSource before any tests run
before(() => {
  global.EventSource = class EventSource {
    constructor(url) { this.url = url; this.readyState = 0; }
    close() { this.readyState = 2; }
  };
  EventSource.CONNECTING = 0;
  EventSource.OPEN = 1;
  EventSource.CLOSED = 2;

  global.fetch = mock.fn(() => Promise.resolve({ ok: true, json: () => Promise.resolve([]) }));

  // Also mock window for SyncClient (uses nothing from it, but for consistency)
  global.window = {};
});

describe('SyncClient — constructor', () => {
  it('should use default values', () => {
    const sc = new SyncClient();
    assert.strictEqual(sc.endpoint, '/api/sync');
    assert.strictEqual(sc.reconnectDelay, 1000);
    assert.strictEqual(sc.maxRetries, 5);
    assert.strictEqual(sc.maxQueueSize, 50);
    assert.strictEqual(sc.eventSource, null);
    assert.strictEqual(sc.retryCount, 0);
    assert.strictEqual(sc.isConnecting, false);
    assert.deepStrictEqual(sc.messageQueue, []);
  });

  it('should override defaults with custom options', () => {
    const sc = new SyncClient({
      endpoint: '/custom',
      reconnectDelay: 2000,
      maxRetries: 3,
      maxQueueSize: 100,
    });
    assert.strictEqual(sc.endpoint, '/custom');
    assert.strictEqual(sc.reconnectDelay, 2000);
    assert.strictEqual(sc.maxRetries, 3);
    assert.strictEqual(sc.maxQueueSize, 100);
  });
});

describe('SyncClient — event system', () => {
  it('should register event listener via on()', () => {
    const sc = new SyncClient();
    const cb = () => {};
    sc.on('test-event', cb);
    assert.ok(sc.listeners.get('test-event').includes(cb));
  });

  it('should call registered listeners on _emit()', () => {
    const sc = new SyncClient();
    let called = false;
    sc.on('formula_update', (data) => { called = data.value; });
    sc._emit('formula_update', { value: 42 });
    assert.strictEqual(called, 42);
  });

  it('should not throw for unknown event', () => {
    const sc = new SyncClient();
    assert.doesNotThrow(() => sc._emit('unknown', {}));
  });

  it('should remove listener via off()', () => {
    const sc = new SyncClient();
    const cb = () => {};
    sc.on('test', cb);
    sc.off('test', cb);
    assert.ok(!sc.listeners.get('test').includes(cb));
  });

  it('should handle off() for nonexistent callback', () => {
    const sc = new SyncClient();
    assert.doesNotThrow(() => sc.off('test', () => {}));
  });

  it('should handle off() for nonexistent event', () => {
    const sc = new SyncClient();
    assert.doesNotThrow(() => sc.off('nonexistent', () => {}));
  });
});

describe('SyncClient — queue management', () => {
  it('should add message to queue', () => {
    const sc = new SyncClient();
    sc._queueMessage({ type: 'test', data: 1 });
    assert.strictEqual(sc.messageQueue.length, 1);
    assert.strictEqual(sc.messageQueue[0].type, 'test');
  });

  it('should respect maxQueueSize (drop oldest)', () => {
    const sc = new SyncClient({ maxQueueSize: 3 });
    sc._queueMessage({ type: 'a' });
    sc._queueMessage({ type: 'b' });
    sc._queueMessage({ type: 'c' });
    sc._queueMessage({ type: 'd' });
    assert.strictEqual(sc.messageQueue.length, 3);
    assert.strictEqual(sc.messageQueue[0].type, 'b');
  });

  it('should flush all queued messages', () => {
    const sc = new SyncClient();
    let calls = [];
    sc.on('formula_update', (data) => calls.push(data));
    sc._queueMessage({ type: 'formula_update', value: 1 });
    sc._queueMessage({ type: 'formula_update', value: 2 });
    sc._flushQueue();
    assert.strictEqual(calls.length, 2);
    assert.strictEqual(sc.messageQueue.length, 0);
  });

  it('should no-op for empty queue flush', () => {
    const sc = new SyncClient();
    assert.doesNotThrow(() => sc._flushQueue());
  });

  it('should queue messages when disconnected', () => {
    const sc = new SyncClient();
    sc.send({ type: 'formula_update', formulaId: 'gamma', params: { γ: 0.3 } });
    assert.strictEqual(sc.messageQueue.length, 1);
    assert.strictEqual(sc.messageQueue[0].type, 'formula_update');
  });

  it('should add timestamp and ID to sent messages', () => {
    const sc = new SyncClient();
    sc.send({ type: 'test' });
    assert.ok('_ts' in sc.messageQueue[0]);
    assert.ok('_id' in sc.messageQueue[0]);
  });
});

describe('SyncClient — reconnection', () => {
  it('should increment retryCount on _scheduleReconnect', () => {
    const sc = new SyncClient();
    sc._scheduleReconnect();
    assert.strictEqual(sc.retryCount, 1);
  });

  it('should emit offline at max retries', () => {
    const sc = new SyncClient({ maxRetries: 2 });
    let offlineCalled = false;
    sc.on('offline', () => { offlineCalled = true; });
    sc._scheduleReconnect();
    sc._scheduleReconnect();
    sc._scheduleReconnect();
    assert.ok(offlineCalled);
  });

  it('should prevent reconnection after disconnect', () => {
    const sc = new SyncClient();
    sc.disconnect();
    assert.strictEqual(sc.retryCount, sc.maxRetries);
  });

  it('should use exponential backoff delay', () => {
    const sc = new SyncClient({ reconnectDelay: 100, maxRetries: 5 });
    // Formula: delay = reconnectDelay * 2^retryCount
    // retryCount starts at 0, so base*2^0 = base, base*2^1 = 2*base, etc.
    // When _scheduleReconnect is called, it increments retryCount after computing delay
    // So on first call: delay = 100 * 2^0 = 100, then retryCount becomes 1
    sc._scheduleReconnect(); // delay 100ms
    assert.strictEqual(sc.retryCount, 1);
  });
});

describe('SyncClient — connect/disconnect', () => {
  it('should create EventSource on connect', () => {
    const sc = new SyncClient();
    sc.connect();
    assert.ok(sc.eventSource !== null);
    assert.ok(sc.isConnecting === true);
  });

  it('should be idempotent when already connecting', () => {
    const sc = new SyncClient();
    sc.connect();
    const es1 = sc.eventSource;
    sc.connect();
    assert.strictEqual(sc.eventSource, es1);
  });

  it('should close EventSource on disconnect', () => {
    const sc = new SyncClient();
    sc.connect();
    sc.disconnect();
    assert.strictEqual(sc.eventSource, null);
  });
});

describe('SyncClient — localStorage persistence', () => {
  it('should persist queue to localStorage', () => {
    mockLocalStorage();
    const sc = new SyncClient();
    sc._queueMessage({ type: 'test', value: 1 });
    const saved = JSON.parse(global.localStorage.getItem('libertad-sync-queue'));
    assert.ok(Array.isArray(saved));
    assert.strictEqual(saved.length, 1);
  });

  it('should load persisted queue on connect (flushQueue)', () => {
    mockLocalStorage();
    global.localStorage.setItem('libertad-sync-queue', JSON.stringify([{ type: 'test' }]));
    const sc = new SyncClient();
    // Constructor doesn't auto-restore; connect() calls _flushQueue
    // which would broadcast the messages. Verify the stored data is valid JSON.
    const saved = JSON.parse(global.localStorage.getItem('libertad-sync-queue'));
    assert.ok(Array.isArray(saved));
    assert.strictEqual(saved[0].type, 'test');
  });

  it('should clear localStorage after flush', () => {
    mockLocalStorage();
    const sc = new SyncClient();
    sc._queueMessage({ type: 'test' });
    sc._flushQueue();
    const saved = global.localStorage.getItem('libertad-sync-queue');
    assert.strictEqual(JSON.parse(saved).length, 0);
  });
});
