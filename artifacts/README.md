# artifacts/

Figuras, tablas y reportes exportados desde Claude Science o generados por Claude Code
como material de referencia (no se citan como resultados por sí mismos; el resultado
vive en `manuscript/paper.md`).

- `paper.pdf` — el paper renderizado (on-demand, ver `CLAUDE.md`).
- `fig1_tricotomia.*`, `fig2_ca_regimes.*` — figuras regenerables desde `analysis/`.
- `web/` — el sitio: paper interactivo, laboratorios, portada y, entre otros:
  - `web/tabla-periodica.html` — tabla periódica interactiva (bloques discreto/continuo,
    Λ↔λ↔γ), generada por `analysis/build_tabla.py` desde `sources/tabla-periodica-extensiva.md`.
  - `web/mapa-conceptual.html` — versión **interactiva** (grafo arrastrable, tooltips, filtros
    por estado/racimo) del mapa de relaciones del proyecto, con el mismo vocabulario
    epistémico que las tablas del Apéndice E del paper (`✓`/`~`/`≈`/`∅`/`—`; el `⊢` del Apéndice O
    es otra cosa: mecanizado en Coq). **No es la fuente de verdad**: la genera
    `analysis/build_mapa.py` desde `../MAPA_CONCEPTUAL.md` (la tabla en texto plano, fácil de
    diffear y de editar); si divergen, vale `MAPA_CONCEPTUAL.md` y se regenera.
