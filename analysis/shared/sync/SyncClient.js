/** SyncClient - SSE-based live sync for paper↔lab formula widgets.

Usage:
  const sync = new SyncClient({endpoint: '/api/sync'});
  sync.connect();
  sync.on('formula_update', (data) => { ... });
  sync.send({type: 'formula_update', formulaId: 'gamma-margin', params: {γ: 0.3}});
*/

export class SyncClient {
  constructor(options = {}) {
    this.endpoint = options.endpoint || '/api/sync';
    this.reconnectDelay = options.reconnectDelay || 1000;
    this.maxRetries = options.maxRetries || 5;
    this.maxQueueSize = options.maxQueueSize || 50;

    this.eventSource = null;
    this.retryCount = 0;
    this.isConnecting = false;
    this.messageQueue = [];
    this.listeners = new Map();

    // LocalStorage fallback for offline
    this.queueKey = 'libertad-sync-queue';
    this.lastSyncKey = 'libertad-last-sync';
  }

  connect() {
    if (this.eventSource || this.isConnecting) return;
    this.isConnecting = true;

    // Flush any queued messages from previous session
    this._flushQueue();

    try {
      this.eventSource = new EventSource(this.endpoint);
    } catch (e) {
      console.warn('[SyncClient] EventSource not supported, using polling fallback');
      this._startPolling();
      return;
    }

    this.eventSource.onopen = () => {
      this.isConnecting = false;
      this.retryCount = 0;
      this._emit('connected', {});
      this._flushQueue();
    };

    this.eventSource.onmessage = (event) => {
      try {
        const data = JSON.parse(event.data);
        this._emit(data.type, data.payload);
      } catch (e) {
        console.warn('[SyncClient] Failed to parse message:', e);
      }
    };

    this.eventSource.onerror = (err) => {
      this.isConnecting = false;
      this.eventSource.close();
      this.eventSource = null;
      this._emit('disconnected', {error: err});
      this._scheduleReconnect();
    };
  }

  disconnect() {
    if (this.eventSource) {
      this.eventSource.close();
      this.eventSource = null;
    }
    this.retryCount = this.maxRetries; // prevent reconnect
  }

  send(message) {
    // Add timestamp and unique ID
    const enriched = {
      ...message,
      _ts: Date.now(),
      _id: Math.random().toString(36).slice(2, 10),
    };

    if (this.eventSource && this.eventSource.readyState === EventSource.OPEN) {
      // In a real implementation, this would POST to the server
      // For now, we simulate by broadcasting locally
      this._broadcastLocal(enriched);
    } else {
      this._queueMessage(enriched);
    }
  }

  on(event, callback) {
    if (!this.listeners.has(event)) this.listeners.set(event, []);
    this.listeners.get(event).push(callback);
  }

  off(event, callback) {
    const cbs = this.listeners.get(event);
    if (cbs) {
      const idx = cbs.indexOf(callback);
      if (idx >= 0) cbs.splice(idx, 1);
    }
  }

  _emit(event, payload) {
    const cbs = this.listeners.get(event) || [];
    cbs.forEach(cb => {
      try { cb(payload); } catch (e) { console.error('[SyncClient] listener error:', e); }
    });
  }

  _scheduleReconnect() {
    if (this.retryCount >= this.maxRetries) {
      console.warn('[SyncClient] Max retries reached, staying offline');
      this._emit('offline', {queued: this.messageQueue.length});
      return;
    }
    const delay = this.reconnectDelay * Math.pow(2, this.retryCount);
    this.retryCount++;
    console.log(`[SyncClient] Reconnecting in ${delay}ms (attempt ${this.retryCount})`);
    setTimeout(() => this.connect(), delay);
  }

  _queueMessage(msg) {
    this.messageQueue.push(msg);
    if (this.messageQueue.length > this.maxQueueSize) {
      this.messageQueue.shift(); // drop oldest
    }
    this._persistQueue();
  }

  _flushQueue() {
    if (!this.messageQueue.length) return;
    const queue = [...this.messageQueue];
    this.messageQueue = [];
    this._persistQueue();
    queue.forEach(msg => this._broadcastLocal(msg));
  }

  _persistQueue() {
    try {
      localStorage.setItem(this.queueKey, JSON.stringify(this.messageQueue));
    } catch (e) { /* ignore quota/private mode */ }
  }

  _broadcastLocal(msg) {
    // Broadcast to other tabs via localStorage event
    try {
      localStorage.setItem('libertad-sync-broadcast', JSON.stringify({
        ...msg,
        _source: 'local',
        _tabId: this._tabId,
      }));
    } catch (e) { /* ignore */ }

    // Also emit locally
    this._emit(msg.type, msg.payload || msg);
  }

  _startPolling() {
    // Fallback for browsers without EventSource
    this.pollInterval = setInterval(async () => {
      try {
        const resp = await fetch(this.endpoint + '/poll');
        if (resp.ok) {
          const data = await resp.json();
          data.forEach(msg => this._emit(msg.type, msg.payload));
        }
      } catch (e) { /* ignore */ }
    }, 5000);
  }

  // Generate a tab ID for deduplication
  get _tabId() {
    if (!this._cachedTabId) {
      this._cachedTabId = Math.random().toString(36).slice(2, 10);
    }
    return this._cachedTabId;
  }
}

// Singleton instance for convenience
export const syncClient = new SyncClient();