/**
 * Tests for EmbedBuilder — embed snippet generation.
 * Uses Node's built-in test runner.
 *
 * Run with: node --experimental-vm-modules --test tests/embed-builder.test.mjs
 */

import { describe, it, before } from 'node:test';
import assert from 'node:assert/strict';
import { EmbedBuilder } from '../analysis/shared/components/EmbedBuilder.js';

// Mock window.location for Node environment
before(() => {
  global.window = { location: { origin: 'https://libertad.lat' } };
});

describe('EmbedBuilder — constructor', () => {
  it('should default to window.location.origin', () => {
    const eb = new EmbedBuilder();
    assert.strictEqual(eb.baseUrl, 'https://libertad.lat');
  });

  it('should use custom baseUrl when provided', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://example.com' });
    assert.strictEqual(eb.baseUrl, 'https://example.com');
  });

  it('should override default dimensions', () => {
    const eb = new EmbedBuilder({ defaultWidth: 1024, defaultHeight: 768 });
    assert.strictEqual(eb.defaultWidth, 1024);
    assert.strictEqual(eb.defaultHeight, 768);
  });
});

describe('EmbedBuilder — generate()', () => {
  it('should return url, iframe, webComponent, html keys', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('ac-lab');
    assert.ok('url' in result);
    assert.ok('iframe' in result);
    assert.ok('webComponent' in result);
    assert.ok('html' in result);
  });

  it('should generate correct URL for a lab', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    assert.strictEqual(
      eb.generate('campo-lab').url,
      'https://libertad.lat/campo-lab.html'
    );
  });

  it('should include query params when preset provided', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('ac-lab', { preset: 'regla-110', rule: 110 });
    assert.ok(result.url.includes('?'));
    assert.ok(result.url.includes('rule=110'));
  });

  it('should include embed=1 when embed flag set', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('ac-lab', { embed: 'true' });
    assert.ok(result.url.includes('embed=1'));
  });

  it('should generate valid iframe HTML tag', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const { iframe } = eb.generate('meta-lab');
    assert.ok(iframe.startsWith('<iframe '));
    assert.ok(iframe.endsWith('</iframe>'));
    assert.ok(iframe.includes('src="'));
    assert.ok(iframe.includes('meta-lab.html'));
  });

  it('should have allow="fullscreen" in iframe', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    assert.ok(eb.generate('reglas-lab').iframe.includes('allow="fullscreen"'));
  });

  it('should generate webComponent with custom element tag', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const { webComponent } = eb.generate('sc-lab');
    assert.ok(webComponent.includes('libertad-sc-lab'));
    assert.ok(webComponent.includes('<script'));
  });

  it('should generate html with both iframe and webComponent', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const { html } = eb.generate('continuacion-lab');
    assert.ok(html.includes('<!-- Libertad Lab Embed'));
    assert.ok(html.includes('<!-- Iframe version'));
    assert.ok(html.includes('<!-- Web Component version'));
  });

  it('should handle unknown slugs without crashing', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('does-not-exist');
    assert.ok(result.url.includes('does-not-exist.html'));
  });

  it('should include lazy loading attribute when specified', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('ac-lab', { loading: 'lazy' });
    assert.ok(result.iframe.includes('loading="lazy"'));
  });

  it('should pick up theme param when non-auto', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('campo-lab', { theme: 'dark' });
    assert.ok(result.url.includes('theme=dark'));
  });
});

describe('EmbedBuilder — generateAll()', () => {
  it('should return array of all labs', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const all = eb.generateAll();
    assert.ok(Array.isArray(all));
    assert.ok(all.length >= 10);
  });

  it('should include slug, embed, and presets per entry', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    for (const entry of eb.generateAll()) {
      assert.ok('slug' in entry);
      assert.ok('embed' in entry);
      assert.ok('presets' in entry);
      assert.ok('url' in entry.embed);
      assert.ok('iframe' in entry.embed);
    }
  });

  it('should include all known lab slugs', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const slugs = eb.generateAll().map(e => e.slug);
    ['ac-lab', 'campo-lab', 'meta-lab', 'shannon-lab', 'levenshtein-lab'].forEach(
      s => assert.ok(slugs.includes(s), `missing ${s}`)
    );
  });
});

describe('EmbedBuilder — presets', () => {
  it('ac-lab should have rule presets', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const ac = eb.generateAll().find(e => e.slug === 'ac-lab');
    assert.ok(ac.presets.length > 0);
    assert.ok('name' in ac.presets[0]);
    assert.ok('params' in ac.presets[0]);
    assert.ok(ac.presets.some(p => 'rule' in p.params));
  });

  it('meta-lab should have gamma presets', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const meta = eb.generateAll().find(e => e.slug === 'meta-lab');
    assert.ok(meta.presets.length > 0);
    assert.ok(meta.presets.some(p => 'gamma' in p.params));
  });
});

describe('EmbedBuilder — toMarkdown()', () => {
  it('should generate markdown with embed snippets', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const md = eb.toMarkdown('campo-lab');
    assert.ok(md.includes('## Embed: campo-lab'));
    assert.ok(md.includes('**URL directa:**'));
    assert.ok(md.includes('### Iframe'));
    assert.ok(md.includes('### Web Component'));
    assert.ok(md.includes('```html'));
  });

  it('should include the full iframe in code block', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const md = eb.toMarkdown('meta-lab');
    assert.ok(md.includes('<iframe '));
    assert.ok(md.includes('</iframe>'));
  });
});
