/** ExportManager - Export lab state to various formats.

Supported formats:
- JSON (raw state)
- CSV (tabular data)
- Jupyter Notebook (.ipynb)
- Observable notebook (for embedding)
- PNG/CSV via canvas/data tables
*/

class ExportManager {
  constructor(labId, getStateFn) {
    this.labId = labId;
    this.getState = getStateFn; // function returning serializable state
  }

  /** Export as JSON */
  toJSON() {
    const state = this.getState();
    const data = {
      lab: this.labId,
      timestamp: new Date().toISOString(),
      version: '1.0',
      state
    };
    return JSON.stringify(data, null, 2);
  }

  /** Export as CSV (for tabular data) */
  toCSV() {
    const state = this.getState();
    if (!state.tables || !Array.isArray(state.tables)) {
      throw new Error('No tabular data available for CSV export');
    }
    return state.tables.map(table => this._tableToCSV(table)).join('\n\n');
  }

  _tableToCSV(table) {
    if (!table.headers || !table.rows) return '';
    const lines = [table.headers.join(',')];
    for (const row of table.rows) {
      lines.push(row.map(v => this._csvEscape(v)).join(','));
    }
    return lines.join('\n');
  }

  _csvEscape(val) {
    if (val === null || val === undefined) return '';
    const str = String(val);
    if (str.includes(',') || str.includes('"') || str.includes('\n')) {
      return '"' + str.replace(/"/g, '""') + '"';
    }
    return str;
  }

  /** Export as Jupyter Notebook (.ipynb) */
  toNotebook() {
    const state = this.getState();
    const notebook = {
      nbformat: 4,
      nbformat_minor: 4,
      metadata: {
        kernelspec: {
          display_name: "JavaScript (Node.js)",
          language: "javascript",
          name: "javascript"
        },
        language_info: {name: "javascript"}
      },
      cells: [
        {
          cell_type: "markdown",
          metadata: {},
          source: [
            `# ${this.labId} - Estado exportado\n`,
            `Exportado: ${new Date().toISOString()}\n`,
            `Lab: ${this.labId}`
          ]
        },
        {
          cell_type: "code",
          metadata: {},
          source: [
            `const state = ${JSON.stringify(state, null, 2)};\n`,
            "console.log('Estado del laboratorio:', state);"
          ],
          outputs: [],
          execution_count: null
        }
      ]
    };
    return JSON.stringify(notebook, null, 2);
  }

  /** Export as Observable notebook snippet */
  toObservable() {
    const state = this.getState();
    return `{
  name: "${this.labId} state",
  inputs: ["${this.labId}State"],
  value: (${this.labId}State) => {
    // ${this.labId} state exported from web lab
    return ${JSON.stringify(state, null, 2)};
  }
}`;
  }

  /** Download file */
  download(content, filename, mimeType = 'text/plain') {
    const blob = new Blob([content], {type: mimeType});
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
  }

  /** Export and download in one call. Default: .ipynb */
  exportAndDownload(format = 'ipynb') {
    const timestamp = new Date().toISOString().replace(/[:.]/g, '-').slice(0, 19);
    const base = `${this.labId}-${timestamp}`;

    switch (format) {
      case 'json':
        this.download(this.toJSON(), `${base}.json`, 'application/json');
        break;
      case 'csv':
        this.download(this.toCSV(), `${base}.csv`, 'text/csv');
        break;
      case 'notebook':
      case 'ipynb':
        this.download(this.toNotebook(), `${base}.ipynb`, 'application/json');
        break;
      case 'observable':
        this.download(this.toObservable(), `${base}.js`, 'application/javascript');
        break;
      default:
        throw new Error(`Unknown format: ${format}`);
    }
  }
}

export { ExportManager };