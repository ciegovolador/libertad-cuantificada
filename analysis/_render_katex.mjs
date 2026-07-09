// Server-side batch KaTeX renderer, invoked as a subprocess from build_pdf.py.
// Reads a JSON array of {type: "inline"|"display", tex: string} from stdin,
// writes a JSON array of rendered HTML strings to stdout.
//
// Server-side rendering (vs. loading katex.js + auto-render in the browser and
// letting it re-scan the page for $...$ pairs) sidesteps a real bug class: the
// browser-side delimiter scanner can mis-pair $ across unrelated spans in a
// math-dense document, silently swallowing content with no error shown.
import { createRequire } from 'module';
const require = createRequire(import.meta.url);
const katex = require('katex');

let input = '';
for await (const chunk of process.stdin) input += chunk;
const items = JSON.parse(input);

const out = items.map(({ type, tex }) => {
  try {
    return katex.renderToString(tex, {
      displayMode: type === 'display',
      throwOnError: false,
      strict: 'ignore',
    });
  } catch (e) {
    return `<span class="katex-error" title="${String(e.message).replace(/"/g, '&quot;')}">${tex}</span>`;
  }
});

process.stdout.write(JSON.stringify(out));
