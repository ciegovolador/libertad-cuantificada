/** CanvasLoop - Reusable canvas animation loop with rAF, visibility pause, and fps cap. */

export class CanvasLoop {
  constructor(options = {}) {
    this.stepFn = options.stepFn; // function(dt) -> true to continue, false to stop
    this.fps = options.fps || 30; // target FPS
    this.maxFPS = options.maxFPS || 60;
    this.running = false;
    this.rafId = null;
    this.lastTime = 0;
    this.accumulator = 0;
    this.frameTime = 1000 / this.fps;
    this.maxFrameTime = 1000 / this.maxFPS;
    this.paused = false;
    this._boundLoop = this._loop.bind(this);
    this._visibilityHandler = this._onVisibilityChange.bind(this);

    document.addEventListener('visibilitychange', this._visibilityHandler);
  }

  setStepFn(fn) {
    this.stepFn = fn;
  }

  setFPS(fps) {
    this.fps = fps;
    this.frameTime = 1000 / fps;
  }

  start() {
    if (this.running) return;
    this.running = true;
    this.lastTime = performance.now();
    this.accumulator = 0;
    this._loop();
  }

  stop() {
    this.running = false;
    if (this.rafId) {
      cancelAnimationFrame(this.rafId);
      this.rafId = null;
    }
  }

  pause() {
    this.paused = true;
  }

  resume() {
    this.paused = false;
    if (this.running && !this.rafId) {
      this._loop();
    }
  }

  toggle() {
    if (this.running) this.stop();
    else this.start();
  }

  _loop(currentTime) {
    if (!this.running || this.paused) return;

    // Cap frame rate
    const dt = currentTime - this.lastTime;
    if (dt < this.frameTime) {
      this.rafId = requestAnimationFrame(this._boundLoop);
      return;
    }

    this.lastTime = currentTime;

    // Run step
    const continueRunning = this.stepFn ? this.stepFn(dt / 1000) : true;
    if (!continueRunning) {
      this.stop();
      return;
    }

    // Schedule next frame with throttle
    this.rafId = requestAnimationFrame(time => {
      setTimeout(() => this._loop(time), this.frameTime - (performance.now() - currentTime));
    });
  }

  _onVisibilityChange() {
    if (document.visibilityState === 'hidden') {
      this.pause();
    } else {
      this.resume();
    }
  }

  destroy() {
    this.stop();
    document.removeEventListener('visibilitychange', this._visibilityHandler);
  }
}

/** Higher-order function to create a canvas loop from legacy setTimeout loop */
export function createCanvasLoop(stepFn, options = {}) {
  const loop = new CanvasLoop({
    stepFn: (dt) => stepFn(dt / 1000), // convert to seconds
    fps: options.fps || 30,
  });
  return loop;
}

/** Legacy-compatible loop for direct replacement of setTimeout loops */
export function legacyLoop(stepFn, options = {}) {
  const {
    fps = 30,
    throttle = 1000 / 30,
    visibilityPause = true,
    onFrame = null,
  } = options;

  let running = false;
  let rafId = null;
  let lastTime = 0;

  function loop(currentTime) {
    if (!running) return;

    // Visibility pause
    if (visibilityPause && document.visibilityState === 'hidden') {
      rafId = requestAnimationFrame(loop);
      return;
    }

    const dt = currentTime - lastTime;
    if (dt < throttle) {
      rafId = requestAnimationFrame(loop);
      return;
    }

    lastTime = currentTime;

    const continueRunning = stepFn(dt);
    if (continueRunning === false) {
      running = false;
      return;
    }

    if (onFrame) onFrame(currentTime - lastTime);

    rafId = requestAnimationFrame(loop);
  }

  return {
    start: () => { running = true; lastTime = performance.now(); rafId = requestAnimationFrame(loop); },
    stop: () => { running = false; if (rafId) cancelAnimationFrame(rafId); },
    pause: () => { running = false; },
    resume: () => { running = true; lastTime = performance.now(); rafId = requestAnimationFrame(loop); },
    isRunning: () => running,
  };
}

/** FPS counter utility */
export class FPSCounter {
  constructor(options = {}) {
    this.sampleSize = options.sampleSize || 60;
    this.frames = [];
    this.lastTime = 0;
    this.fps = 0;
    this.element = options.element || null;
  }

  tick() {
    const now = performance.now();
    if (this.lastTime) {
      const dt = now - this.lastTime;
      this.frames.push(dt);
      if (this.frames.length > this.sampleSize) this.frames.shift();
      this.fps = 1000 / (this.frames.reduce((a, b) => a + b, 0) / this.frames.length);
    }
    this.lastTime = now;
    if (this.element) this.element.textContent = `${Math.round(this.fps)} FPS`;
    return this.fps;
  }

  reset() {
    this.frames = [];
    this.lastTime = 0;
    this.fps = 0;
  }
}