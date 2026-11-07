# Ediciones y erratas

**Cómo se publica** (decisión del autor, 2026-11-06; `reviews/division/estrategia-editorial-2026-11-06.md`, §2):

- **Una edición es una etiqueta de git**, `edicion-N`, sobre `main`. El PDF del paper y los de los
  ocho volúmenes llevan impresa la etiqueta (`analysis/build_pdf_typst.py`, `git_revision`).
- **Cada edición tiene un DOI.** La etiqueta se publica como *release* de GitHub, y Zenodo archiva
  esa versión y le asigna un DOI propio. El DOI de concepto apunta siempre a la última edición; el de
  versión, a una edición fija. Quien refuta cita el de versión.
- **Qué abre una edición nueva:** un cambio en un enunciado, en una hipótesis o en una marca del
  Apéndice O, o en un resultado de un volumen. Una errata de redacción que no toca ninguno de los tres se anota abajo y espera a la
  edición siguiente.
- **La web y el papel.** El sitio puede corregirse todos los días. El PDF descargable y el impreso
  son siempre los de la última edición etiquetada, impresos bajo demanda.

Una errata que toca un enunciado también entra en `CHANGELOG.md`.

## Edición 1

Todavía sin etiquetar.
