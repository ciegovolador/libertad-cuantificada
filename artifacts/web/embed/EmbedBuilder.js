/** EmbedBuilder - Generates embed snippets for labs.

Generates:
- iframe embeds (always work)
- Web Component embeds (Shadow DOM, modern browsers)
- Fallback chain

Usage:
  const embed = new EmbedBuilder({baseUrl: 'https://example.com'});
  const {iframe, webComponent} = embed.generate('ac-lab', {preset: 'rule-110'});
  document.body.appendChild(iframe);
*/

export class EmbedBuilder {
  constructor(options = {}) {
    this.baseUrl = options.baseUrl || window.location.origin;
    this.defaultWidth = options.defaultWidth || 800;
    this.defaultHeight = options.defaultHeight || 600;
    this.theme = options.theme || 'auto'; // 'light', 'dark', 'auto'
    this.cors = options.cors || true;
  }

  /**
   * Generate embed snippets for a lab.
   * @param {string} labSlug - Lab slug (e.g., 'ac-lab', 'campo-lab')
   * @param {Object} config - Embed configuration
   * @returns {Object} {iframe, webComponent, html, url}
   */
  generate(labSlug, config = {}) {
    const url = this._buildUrl(labSlug, config);
    const width = config.width || this.defaultWidth;
    const height = config.height || this.defaultHeight;

    return {
      url,
      iframe: this._generateIframe(url, width, height, config),
      webComponent: this._generateWebComponent(labSlug, width, height, config),
      html: this._generateHTML(labSlug, width, height, config),
    };
  }

  /**
   * Generate embed snippets for ALL labs.
   * @returns {Array} Array of {slug, embed} objects
   */
  generateAll() {
    const labs = [
      'campo-lab', 'sc-lab', 'meta-lab', 'continuacion-lab',
      'reglas-lab', 'ac-lab', 'ac-blando-lab',
      'levenshtein-lab', 'attention-lab', 'shannon-lab',
      'tabla-periodica', 'mapa-conceptual', 'coq'
    ];

    return labs.map(slug => ({
      slug,
      embed: this.generate(slug),
      presets: this._getPresets(slug),
    }));
  }

  // Private methods

  _buildUrl(labSlug, config) {
    const base = `${this.baseUrl}/${labSlug}.html`;
    const params = new URLSearchParams();

    if (config.preset) params.set('preset', config.preset);
    if (config.rule) params.set('rule', config.rule);
    if (config.gamma) params.set('gamma', config.gamma);
    if (config.temperature) params.set('temperature', config.temperature);
    if (config.theme && config.theme !== 'auto') params.set('theme', config.theme);
    if (config.embed === 'true') params.set('embed', '1');

    const query = params.toString();
    return query ? `${base}?${query}` : base;
  }

  _generateIframe(url, width, height, config) {
    const attrs = {
      src: url,
      width: config.width || width,
      height: config.height || height,
      frameborder: '0',
      scrolling: 'no',
      allow: 'fullscreen',
      title: config.title || 'Libertad Lab Embed',
      style: 'border: 1px solid var(--rule, #e3e1da); border-radius: 8px; background: var(--panel, white);',
    };

    if (config.loading === 'lazy') attrs.loading = 'lazy';

    const attrStr = Object.entries(attrs)
      .map(([k, v]) => `${k}="${v}"`)
      .join(' ');

    return `<iframe ${attrStr}></iframe>`;
  }

  _generateWebComponent(labSlug, width, height, config) {
    const url = this._buildUrl(labSlug, config);

    return `<libertad-${labSlug}
  width="${config.width || width}"
  height="${config.height || height}"
  ${config.preset ? `preset="${config.preset}"` : ''}
  ${config.rule ? `rule="${config.rule}"` : ''}
  ${config.gamma ? `gamma="${config.gamma}"` : ''}
  ${config.temperature ? `temperature="${config.temperature}"` : ''}
  theme="${config.theme || 'auto'}">
</libertad-${labSlug}>

<script type="module">
  import { defineLibertadLab } from '${this.baseUrl}/shared/components/LibertadLabElement.js';
  defineLibertadLab('${labSlug}');
</script>`;
  }

  _generateHTML(labSlug, width, height, config) {
    const url = this._buildUrl(labSlug, config);
    const iframe = this._generateIframe(url, width, height, config);
    const wc = this._generateWebComponent(labSlug, width, height, config);

    return `<!-- Libertad Lab Embed: ${labSlug} -->
<!-- Iframe version (works everywhere) -->
${iframe}

<!-- Web Component version (modern browsers with Shadow DOM) -->
${wc}

<!-- Include this script once per page for Web Component support -->
<script type="module">
  import { defineAllLibertadLabs } from '${this.baseUrl}/shared/components/LibertadLabElement.js';
  defineAllLibertadLabs();
</script>`;
  }

  _getPresets(labSlug) {
    const presets = {
      'ac-lab': [
        {name: 'Regla 30 (caos)', params: {rule: 30}},
        {name: 'Regla 90 (Sierpiński)', params: {rule: 90}},
        {name: 'Regla 110 (universal)', params: {rule: 110}},
        {name: 'Regla 150 (aditiva)', params: {rule: 150}},
        {name: 'Glider Gun (Vida)', params: {tab: 'life', preset: 'glider-gun'}},
      ],
      'campo-lab': [
        {name: 'Bajo T (colapso)', params: {temperature: 0.1}},
        {name: 'T=1 (equilibrio)', params: {temperature: 1}},
        {name: 'Alto T (difuso)', params: {temperature: 4}},
      ],
      'meta-lab': [
        {name: 'Zenón (γ<1)', params: {gamma: 0.5}},
        {name: 'Cinta (γ=1)', params: {gamma: 1}},
        {name: 'Reina Roja (γ>1)', params: {gamma: 1.5}},
        {name: 'Ayuda (γ<0)', params: {gamma: -0.5}},
      ],
      'continuacion-lab': [
        {name: 'Autovector |λ|<1', params: {tab: 'eig', matrix: [[0.5,0.1],[0.1,0.5]]}},
        {name: 'Bilateral γ=0.5', params: {tab: 'bilateral', gamma: 0.5}},
        {name: 'Bilateral γ=-0.5', params: {tab: 'bilateral', gamma: -0.5}},
      ],
      'reglas-lab': [
        {name: 'Convergente', params: {a0: 0.2, c0: 0.1}},
        {name: 'Ciclo exacto', params: {a0: 0.5, c0: 2.5}},
        {name: 'Escape', params: {a0: 0.8, c0: 3.0}},
      ],
    };

    return presets[labSlug] || [];
  }

  /**
   * Generate copy-paste markdown for documentation.
   */
  toMarkdown(labSlug, config = {}) {
    const {iframe, webComponent, url} = this.generate(labSlug, config);
    return `## Embed: ${labSlug}

**URL directa:** \`${url}\`

### Iframe (funciona en todas partes)
\`\`\`html
${iframe}
\`\`\`

### Web Component (navegadores modernos, Shadow DOM)
\`\`\`html
${webComponent}
\`\`\`

> **Nota:** Para el Web Component, incluye este script una vez por página:
\`\`\`html
<script type="module">
  import { defineAllLibertadLabs } from '${this.baseUrl}/shared/components/LibertadLabElement.js';
  defineAllLibertadLabs();
</script>
\`\`\``;
  }
}