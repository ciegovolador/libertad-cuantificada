# artifacts/

Figuras, tablas y reportes exportados desde Claude Science o generados por Claude Code
como material de referencia (no se citan como resultados por sí mismos; el resultado
vive en `manuscript/paper.md`).

- `paper.pdf` — el paper renderizado (on-demand, ver `CLAUDE.md`).
- `fig1_tricotomia.*`, `fig2_ca_regimes.*` — figuras regenerables desde `analysis/`.
- `tabla-periodica.html` — tabla periódica interactiva (bloques discreto/continuo,
  Λ↔λ↔γ), standalone.
- `mapa-conceptual.html` — versión **interactiva** (grafo arrastrable, tooltips, filtros
  por estado/racimo) del mapa de relaciones del proyecto: 52 nodos, 69 aristas, mismo
  vocabulario epistémico que el paper (`⊢`/`~`/`≈`/`∅`/`—`). **No es la fuente de
  verdad** — está generado a mano desde `../MAPA_CONCEPTUAL.md` (la tabla en texto plano,
  fácil de diffear y de editar); si divergen, vale `MAPA_CONCEPTUAL.md`, y este archivo
  queda pendiente de regenerar. Autocontenido (fuentes embebidas), abrir directo en el
  navegador.
