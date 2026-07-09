// Print a self-contained HTML file to PDF with Chromium (Playwright).
// Waits for KaTeX (window.__ready) so equations are typeset before printing.
//   node analysis/_render_pdf.mjs <input.html> <output.pdf>
// Uses the Chromium already cached by gstack's Playwright; no install needed.
import { createRequire } from 'module';
import { pathToFileURL } from 'url';
import { existsSync } from 'fs';

const require = createRequire('/home/m/.claude/skills/gstack/');
const { chromium } = require('playwright-core');

const [input, output] = process.argv.slice(2);
if (!input || !output) {
  console.error('usage: node _render_pdf.mjs <input.html> <output.pdf>');
  process.exit(1);
}

// Locate the cached Playwright Chromium (fall back to PLAYWRIGHT/CHROME env).
const candidates = [
  process.env.CHROME,
  `${process.env.HOME}/.cache/ms-playwright/chromium-1208/chrome-linux64/chrome`,
].filter(Boolean);
const exe = candidates.find(existsSync);
if (!exe) {
  console.error('Chromium not found; set $CHROME to a chrome binary');
  process.exit(4);
}

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const page = await browser.newPage();
await page.goto(pathToFileURL(input).href, { waitUntil: 'networkidle', timeout: 60000 });
await page.waitForFunction(() => window.__ready === true, { timeout: 30000 }).catch(() => {
  console.error('warning: KaTeX ready flag not seen; printing anyway');
});
// KaTeX's web fonts (@font-face from the CDN stylesheet) load asynchronously and
// are not tied to window.load or __ready; without this wait, glyphs print blank.
await page.evaluate(() => document.fonts.ready).catch(() => {});
await page.waitForTimeout(300);

const footer =
  '<div style="width:100%;font-family:Georgia,serif;font-size:8pt;color:#888;' +
  'text-align:center;padding-top:2px;">' +
  '<span class="pageNumber"></span> / <span class="totalPages"></span></div>';

await page.pdf({
  path: output,
  format: 'Letter',
  printBackground: true,
  displayHeaderFooter: true,
  headerTemplate: '<div></div>',
  footerTemplate: footer,
  margin: { top: '1in', bottom: '1in', left: '1in', right: '1in' },
});

await browser.close();
console.log(output);
