# Ediciones y erratas

**Cómo se publica** (decisión del autor, 2026-11-06; `reviews/division/estrategia-editorial-2026-11-06.md`, §2):

- **Una edición es una etiqueta de git**, `edicion-N`, sobre `main`. El PDF del paper y el de cada
  volumen llevan impresa la etiqueta (`analysis/build_pdf_typst.py`, `git_revision`).
- **Cada edición tiene un DOI.** La etiqueta se publica como *release* de GitHub, y Zenodo archiva
  esa versión y le asigna un DOI propio. El DOI de concepto apunta siempre a la última edición; el de
  versión, a una edición fija. Quien refuta cita el de versión.
- **Qué abre una edición nueva:** un cambio en un enunciado, en una hipótesis o en una marca del
  Apéndice O, o en un resultado de un volumen. Una errata de redacción que no toca ninguno de los tres se anota abajo y espera a la
  edición siguiente.
- **La web y el papel.** El sitio puede corregirse todos los días. El PDF descargable y el impreso
  son siempre los de la última edición etiquetada, impresos bajo demanda.
- **El borrador, en local.** Cada construcción con PDF lo copia al sitio local, y cada página dice
  «Borrador, no es una edición» hasta que haya etiqueta. `analysis/publish_web.py` se niega a publicar
  un PDF que no sea de una edición. Antes del 2026-11-13 la copia esperaba una etiqueta que nunca
  existió, y el sitio local mostraba un PDF del 2026-10-30.

Una errata que toca un enunciado también entra en `CHANGELOG.md`.

## Edición 1

Todavía sin etiquetar. Qué falta lo dice `python3 analysis/edition_check.py`: HEAD en `main` y sin
cambios, CI en verde, el DOI en `CITATION.cff`, y en esta sección una línea «Lecturas:» con la lectura de
recién llegado y la de árbitro hostil de cada pieza.
