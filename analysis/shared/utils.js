/** withRetry - Generic retry utility with exponential backoff.

Usage:
  await withRetry(fn, {maxRetries: 3, baseDelay: 100, maxDelay: 5000});
  await withRetry(() => fetch(...), {retryIf: (err) => err.status >= 500});
*/

export async function withRetry(fn, options = {}) {
  const {
    maxRetries = 3,
    baseDelay = 100,
    maxDelay = 5000,
    factor = 2,
    jitter = 0.1,
    retryIf = () => true,
    onRetry = (err, attempt) => console.log(`Retry ${attempt}: ${err.message}`),
  } = options;

  let lastError;
  for (let attempt = 0; attempt <= maxRetries; attempt++) {
    try {
      return await fn();
    } catch (err) {
      lastError = err;
      if (attempt === maxRetries || !retryIf(err)) {
        throw err;
      }
      const delay = Math.min(
        baseDelay * Math.pow(2, attempt) + Math.random() * baseDelay * jitter,
        maxDelay
      );
      onRetry(err, attempt + 1);
      await new Promise(r => setTimeout(r, delay));
    }
  }
  throw lastError; // should never reach
}

/** Promise-aware sleep */
export function sleep(ms) {
  return new Promise(r => setTimeout(r, ms));
}

/** Simple debounce */
export function debounce(fn, wait) {
  let timeout;
  return (...args) => {
    clearTimeout(timeout);
    timeout = setTimeout(() => fn(...args), wait);
  };
}

/** Simple throttle */
export function throttle(fn, limit) {
  let inThrottle;
  return (...args) => {
    if (!inThrottle) {
      fn(...args);
      inThrottle = true;
      setTimeout(() => inThrottle = false, limit);
    }
  };
}