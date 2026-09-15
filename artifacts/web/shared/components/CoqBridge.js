/** CoqBridge - Bidirectional communication between labs and Coq interactive proof.

Features:
- Get proof state for a given sentence ID
- Execute to a specific line in the proof
- Highlight corresponding lab parameters
- Phase 2 feature - requires Coq iframe to be loaded

Usage:
  const bridge = new CoqBridge({labSlug: 'attention-lab'});
  await bridge.connect();
  const proofState = await bridge.getProofState('theorem_123');
  bridge.highlightParam('cross-attention-weight');
*/

export class CoqBridge {
  constructor(options = {}) {
    this.labSlug = options.labSlug;
    this.coqUrl = options.coqUrl || '/coq/';
    this.mapping = options.mapping || {}; // {labParam: coqSentenceId}
    this.iframe = null;
    this.coqWindow = null;
    this.connected = false;
    this._messageHandlers = new Map();
    this._pendingRequests = new Map();
    this._requestId = 0;
  }

  async connect() {
    return new Promise((resolve, reject) => {
      // Create iframe for Coq page
      this.iframe = document.createElement('iframe');
      this.iframe.src = this.coqUrl;
      this.iframe.style.cssText = 'position: fixed; top: -9999px; left: -9999px; width: 1px; height: 1px; opacity: 0; pointer-events: none;';
      document.body.appendChild(this.iframe);

      const timeout = setTimeout(() => {
        reject(new Error('Coq iframe load timeout'));
      }, 30000);

      this.iframe.onload = () => {
        clearTimeout(timeout);
        this.coqWindow = this.iframe.contentWindow;
        this._setupMessageListener();
        this.connected = true;
        resolve();
      };

      this.iframe.onerror = () => {
        clearTimeout(timeout);
        reject(new Error('Coq iframe load failed'));
      };
    });
  }

  _setupMessageListener() {
    window.addEventListener('message', (event) => {
      if (event.source !== this.coqWindow) return;
      const msg = event.data;
      if (!msg || !msg.type) return;

      switch (msg.type) {
        case 'coq:ready':
          this.connected = true;
          this._sendMessage({type: 'bridge:init', labSlug: this.labSlug});
          break;
        case 'coq:proof_state':
          this._resolveRequest(msg.requestId, msg.payload);
          break;
        case 'coq:executed':
          this._resolveRequest(msg.requestId, msg.payload);
          break;
        case 'coq:error':
          this._rejectRequest(msg.requestId, new Error(msg.payload));
          break;
        case 'coq:highlight':
          this._onHighlight(msg.payload);
          break;
      }
    });
  }

  _sendMessage(msg) {
    if (this.coqWindow) {
      this.coqWindow.postMessage(msg, '*');
    }
  }

  _resolveRequest(requestId, payload) {
    const handler = this._pendingRequests.get(requestId);
    if (handler) {
      handler.resolve(payload);
      this._pendingRequests.delete(requestId);
    }
  }

  _rejectRequest(requestId, error) {
    const handler = this._pendingRequests.get(requestId);
    if (handler) {
      handler.reject(error);
      this._pendingRequests.delete(requestId);
    }
  }

  _onHighlight(payload) {
    // Emit highlight event for lab to respond
    this.dispatchEvent(new CustomEvent('coq:highlight', {detail: payload}));
  }

  async getProofState(sentenceId) {
    if (!this.connected) throw new Error('CoqBridge not connected');
    return this._sendRequest({type: 'get_proof_state', sentenceId});
  }

  async executeTo(sentenceId, upToLine) {
    if (!this.connected) throw new Error('CoqBridge not connected');
    return this._sendRequest({type: 'execute_to', sentenceId, upToLine});
  }

  async highlightParam(labParam) {
    const sentenceId = this.mapping[labParam];
    if (!sentenceId) {
      console.warn(`[CoqBridge] No mapping for param: ${labParam}`);
      return;
    }
    this._sendMessage({type: 'highlight', sentenceId, param: labParam});
  }

  _sendRequest(msg) {
    return new Promise((resolve, reject) => {
      const requestId = ++this._requestId;
      this._pendingRequests.set(requestId, {resolve, reject});
      this._sendMessage({...msg, requestId});
      // Timeout after 10 seconds
      setTimeout(() => {
        if (this._pendingRequests.has(requestId)) {
          this._pendingRequests.delete(requestId);
          reject(new Error('Request timeout'));
        }
      }, 10000);
    });
  }

  disconnect() {
    if (this.iframe) {
      this.iframe.remove();
      this.iframe = null;
    }
    this.connected = false;
    this.coqWindow = null;
  }

  // EventTarget-like interface
  addEventListener(type, listener) {
    if (!this._eventListeners) this._eventListeners = new Map();
    if (!this._eventListeners.has(type)) this._eventListeners.set(type, new Set());
    this._eventListeners.get(type).add(listener);
  }

  removeEventListener(type, listener) {
    if (this._eventListeners?.has(type)) {
      this._eventListeners.get(type).delete(listener);
    }
  }

  dispatchEvent(event) {
    if (this._eventListeners?.has(event.type)) {
      for (const listener of this._eventListeners.get(event.type)) {
        listener(event);
      }
    }
    return true;
  }
}