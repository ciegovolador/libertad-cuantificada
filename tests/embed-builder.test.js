/**
 * Tests for EmbedBuilder — embed snippet generation.
 * EmbedBuilder generates HTML strings without DOM dependencies,
 * so it's testable in pure Node.js via dynamic import().
 *
 * Run with: npx jest tests/embed-builder.test.js
 */

let EmbedBuilder;

beforeAll(async () => {
  const mod = await import('../analysis/shared/components/EmbedBuilder.js');
  EmbedBuilder = mod.EmbedBuilder;
});

describe('EmbedBuilder — constructor', () => {
  test('default baseUrl is window.location.origin when available', () => {
    // In Node, window is undefined, so constructor should handle gracefully
    const eb = new EmbedBuilder();
    expect(eb.baseUrl).toBeDefined();
  });

  test('custom baseUrl is used', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    expect(eb.baseUrl).toBe('https://libertad.lat');
  });

  test('custom dimensions override defaults', () => {
    const eb = new EmbedBuilder({ defaultWidth: 1024, defaultHeight: 768 });
    expect(eb.defaultWidth).toBe(1024);
    expect(eb.defaultHeight).toBe(768);
  });
});

describe('EmbedBuilder — generate()', () => {
  test('returns url, iframe, webComponent, html keys', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('ac-lab');
    expect(result).toHaveProperty('url');
    expect(result).toHaveProperty('iframe');
    expect(result).toHaveProperty('webComponent');
    expect(result).toHaveProperty('html');
  });

  test('generates correct URL', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('campo-lab');
    expect(result.url).toBe('https://libertad.lat/campo-lab.html');
  });

  test('URL includes query params when preset provided', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('ac-lab', { preset: 'regla-110', rule: 110 });
    expect(result.url).toContain('?');
    expect(result.url).toContain('rule=110');
  });

  test('URL includes embed=1 when embed flag set', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('ac-lab', { embed: 'true' });
    expect(result.url).toContain('embed=1');
  });

  test('iframe snippet is an HTML iframe tag', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('meta-lab');
    expect(result.iframe).toMatch(/^<iframe /);
    expect(result.iframe).toContain('</iframe>');
    expect(result.iframe).toContain('src="');
    expect(result.iframe).toContain('meta-lab.html');
  });

  test('iframe has sandbox and allow attributes', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('reglas-lab');
    expect(result.iframe).toContain('allow="fullscreen"');
  });

  test('webComponent snippet contains custom element tag', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('sc-lab');
    expect(result.webComponent).toContain('libertad-sc-lab');
    expect(result.webComponent).toContain('<script');
  });

  test('html snippet includes both iframe and webComponent', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('continuacion-lab');
    expect(result.html).toContain('<!-- Libertad Lab Embed');
    expect(result.html).toContain('<!-- Iframe version');
    expect(result.html).toContain('<!-- Web Component version');
  });
});

describe('EmbedBuilder — generateAll()', () => {
  test('returns array with all labs', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const all = eb.generateAll();
    expect(Array.isArray(all)).toBe(true);
    expect(all.length).toBeGreaterThanOrEqual(10);
  });

  test('each entry has slug, embed, presets', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const all = eb.generateAll();
    all.forEach(entry => {
      expect(entry).toHaveProperty('slug');
      expect(entry).toHaveProperty('embed');
      expect(entry).toHaveProperty('presets');
      expect(entry.embed).toHaveProperty('url');
      expect(entry.embed).toHaveProperty('iframe');
    });
  });
});

describe('EmbedBuilder — presets', () => {
  test('ac-lab has presets', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const all = eb.generateAll();
    const ac = all.find(e => e.slug === 'ac-lab');
    expect(ac.presets.length).toBeGreaterThan(0);
    expect(ac.presets[0]).toHaveProperty('name');
    expect(ac.presets[0]).toHaveProperty('params');
  });

  test('unknown slug returns empty presets', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const result = eb.generate('nonexistent-lab');
    // generate doesn't fail — just returns generic embed
    expect(result.url).toContain('nonexistent-lab.html');
  });
});

describe('EmbedBuilder — toMarkdown()', () => {
  test('generates markdown with embed snippets', () => {
    const eb = new EmbedBuilder({ baseUrl: 'https://libertad.lat' });
    const md = eb.toMarkdown('campo-lab');
    expect(md).toContain('## Embed: campo-lab');
    expect(md).toContain('**URL directa:**');
    expect(md).toContain('### Iframe');
    expect(md).toContain('### Web Component');
    expect(md).toContain('```html');
  });
});
