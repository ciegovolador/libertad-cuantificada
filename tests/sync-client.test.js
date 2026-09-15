/**
 * Tests for SyncClient — SSE-based live sync.
 * Tests the state management, event system, and queue logic
 * without requiring actual EventSource connection.
 *
 * Run with: npx jest tests/sync-client.test.js
 */

// Mock EventSource before importing SyncClient
global.EventSource = class EventSource {
  constructor(url) {
    this.url = url;
    this.readyState = 0; // CONNECTING
  }
  close() { this.readyState = 2; } // CLOSED
};
EventSource.CONNECTING = 0;
EventSource.OPEN = 1;
EventSource.CLOSED = 2;

// Mock fetch for polling fallback
global.fetch = jest.fn();

let SyncClient;

beforeAll(async () => {
  const mod = await import('../analysis/shared/sync/SyncClient.js');
  SyncClient = mod.SyncClient;
});

beforeEach(() => {
  jest.clearAllMocks();
  // Clear localStorage between tests
  if (typeof localStorage !== 'undefined') {
    localStorage.clear();
  }
});

describe('SyncClient — constructor', () => {
  test('default values', () => {
    const sc = new SyncClient();
    expect(sc.endpoint).toBe('/api/sync');
    expect(sc.reconnectDelay).toBe(1000);
    expect(sc.maxRetries).toBe(5);
    expect(sc.maxQueueSize).toBe(50);
    expect(sc.eventSource).toBeNull();
    expect(sc.retryCount).toBe(0);
    expect(sc.isConnecting).toBe(false);
    expect(sc.messageQueue).toEqual([]);
  });

  test('custom options override defaults', () => {
    const sc = new SyncClient({
      endpoint: '/custom/sync',
      reconnectDelay: 2000,
      maxRetries: 3,
      maxQueueSize: 100,
    });
    expect(sc.endpoint).toBe('/custom/sync');
    expect(sc.reconnectDelay).toBe(2000);
    expect(sc.maxRetries).toBe(3);
    expect(sc.maxQueueSize).toBe(100);
  });
});

describe('SyncClient — event system', () => {
  test('on() registers event listener', () => {
    const sc = new SyncClient();
    const cb = jest.fn();
    sc.on('test-event', cb);
    expect(sc.listeners.get('test-event')).toContain(cb);
  });

  test('_emit calls registered listeners', () => {
    const sc = new SyncClient();
    const cb = jest.fn();
    sc.on('formula_update', cb);
    sc._emit('formula_update', { formulaId: 'gamma', value: 0.5 });
    expect(cb).toHaveBeenCalledWith({ formulaId: 'gamma', value: 0.5 });
  });

  test('_emit does not throw for unknown event', () => {
    const sc = new SyncClient();
    expect(() => sc._emit('unknown', {})).not.toThrow();
  });

  test('off() removes listener', () => {
    const sc = new SyncClient();
    const cb = jest.fn();
    sc.on('test', cb);
    sc.off('test', cb);
    expect(sc.listeners.get('test')).not.toContain(cb);
  });

  test('off() handles nonexistent callback gracefully', () => {
    const sc = new SyncClient();
    expect(() => sc.off('test', () => {})).not.toThrow();
  });
});

describe('SyncClient — queue management', () => {
  test('_queueMessage adds to queue', () => {
    const sc = new SyncClient();
    sc._queueMessage({ type: 'test', data: 1 });
    expect(sc.messageQueue.length).toBe(1);
    expect(sc.messageQueue[0].type).toBe('test');
  });

  test('_queueMessage respects maxQueueSize (drops oldest)', () => {
    const sc = new SyncClient({ maxQueueSize: 3 });
    sc._queueMessage({ type: 'a' });
    sc._queueMessage({ type: 'b' });
    sc._queueMessage({ type: 'c' });
    sc._queueMessage({ type: 'd' }); // should drop 'a'
    expect(sc.messageQueue.length).toBe(3);
    expect(sc.messageQueue[0].type).toBe('b');
  });

  test('_flushQueue processes all queued messages', () => {
    const sc = new SyncClient();
    const cb = jest.fn();
    sc.on('formula_update', cb);
    sc._queueMessage({ type: 'formula_update', value: 1 });
    sc._queueMessage({ type: 'formula_update', value: 2 });
    sc._flushQueue();
    expect(cb).toHaveBeenCalledTimes(2);
    expect(sc.messageQueue.length).toBe(0);
  });

  test('_flushQueue is no-op for empty queue', () => {
    const sc = new SyncClient();
    expect(() => sc._flushQueue()).not.toThrow();
  });

  test('send queues message when disconnected', () => {
    const sc = new SyncClient();
    sc.send({ type: 'formula_update', formulaId: 'gamma', params: { γ: 0.3 } });
    // Should queue since EventSource isn't connected
    expect(sc.messageQueue.length).toBe(1);
    expect(sc.messageQueue[0].type).toBe('formula_update');
  });

  test('send adds timestamp and id', () => {
    const sc = new SyncClient();
    sc.send({ type: 'test' });
    expect(sc.messageQueue[0]).toHaveProperty('_ts');
    expect(sc.messageQueue[0]).toHaveProperty('_id');
  });
});

describe('SyncClient — reconnection logic', () => {
  test('_scheduleReconnect increments retryCount', () => {
    jest.useFakeTimers();
    const sc = new SyncClient();
    sc._scheduleReconnect();
    expect(sc.retryCount).toBe(1);
    jest.useRealTimers();
  });

  test('_scheduleReconnect emits offline at max retries', () => {
    jest.useFakeTimers();
    const sc = new SyncClient({ maxRetries: 2 });
    const cb = jest.fn();
    sc.on('offline', cb);

    sc._scheduleReconnect(); // retry 1
    sc._scheduleReconnect(); // retry 2
    sc._scheduleReconnect(); // retry 3 > maxRetries -> offline

    expect(cb).toHaveBeenCalledWith(expect.objectContaining({ queued: 0 }));
    jest.useRealTimers();
  });

  test('disconnect prevents reconnection', () => {
    const sc = new SyncClient();
    sc.disconnect();
    expect(sc.retryCount).toBe(sc.maxRetries);
  });
});

describe('SyncClient — connect/disconnect', () => {
  test('connect creates EventSource', () => {
    const sc = new SyncClient({ endpoint: '/api/sync' });
    sc.connect();
    expect(sc.eventSource).not.toBeNull();
    expect(sc.isConnecting).toBe(true);
  });

  test('connect is idempotent when already connecting', () => {
    const sc = new SyncClient();
    sc.connect();
    const es1 = sc.eventSource;
    sc.connect(); // should no-op
    expect(sc.eventSource).toBe(es1);
  });

  test('disconnect closes EventSource', () => {
    const sc = new SyncClient();
    sc.connect();
    sc.disconnect();
    expect(sc.eventSource).toBeNull();
  });
});
