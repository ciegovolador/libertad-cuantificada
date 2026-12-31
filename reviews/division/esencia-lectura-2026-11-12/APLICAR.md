# Aplicar los cortes de la lectura por relevo (2026-11-13)

Ítem 37 del plan de la esencia (`../plan-esencia-2026-11-07.md`). Cada tramo `NN-*.md` de este
directorio propone cortes con línea y palabras. Esas líneas son de antes de las ediciones del
2026-11-12, y de tres propuestas verificadas, dos estaban mal:
- H.2 y H.3 no tenían desarrollo en `sources/`;
- el *denoiser* del Apéndice C es el contraejemplo que usa K.14.

Por eso **ninguna propuesta se aplica sin verificarla**. El autor firmó el cambio del paper
(«fix them all», 2026-11-13).

## Para cada propuesta, en orden

1. **Encontrar el pasaje por su texto**, no por el número de línea.
2. **Leerlo entero**, con el párrafo de antes y el de después.
3. **Buscar sus usos**:
   - quién lo cita: `§n`, «Apéndice X.n», el nombre del resultado, el *id* si tiene `<!-- id: -->`, con
     `grep -rn` sobre `manuscript/`, `analysis/`, `NUCLEO.md`, `MAPA_CONCEPTUAL.md` y `sources/`;
   - y si es el único hogar de alguna afirmación, número, hipótesis o cita.
4. **Decidir:**
   - **aplicar**: duplicado, historia del proceso, resumen de estado, puntero que no gana su lugar, o
     prosa que no sirve a ningún hilo y no tiene usos;
   - **mover y después cortar**: la afirmación tiene un solo hogar y ése es el pasaje. Va a su
     resultado o sección, no a un resumen;
   - **rechazar**: el pasaje se usa, o la propuesta estaba mal.
5. **Anotar la decisión** en una tabla nueva al final del archivo de notas del tramo, «## Aplicado
   (2026-11-13)», con columnas propuesta | decisión | razón | palabras. Las decisiones que no se anotan
   se pierden (`review-notes-live-in-the-repo`).

## Nunca

- Tocar un enunciado numerado (las líneas `> **Proposición…**`), una demostración, una hipótesis, un
  `<!-- id: … -->` o una fila del Apéndice O fuera de su celda de prosa.
- Renumerar algo (STYLE_GUIDE §XIII).
- Subir un techo de `tests/` para que pase un corte: si un techo de proporción falla, se corta más.
- Partir un argumento en viñetas para que parezca más corto (STYLE_GUIDE §XXIII).
- Editar fuera del propio tramo, salvo para mover allí una afirmación que se corta.
- Correr `coqc`, `check.sh` o la suite entera.

## Después de cada lote

```
/usr/bin/python3 analysis/build_result_registry.py
/usr/bin/python3 analysis/counts.py
/usr/bin/python3 analysis/doc_refs.py
/usr/bin/python3 analysis/donde_refutarlo.py
/usr/bin/python3 -m pytest -q -p no:warnings tests/test_essence.py tests/test_paper_readability.py \
  tests/test_paper_restated_facts.py tests/test_result_registry.py tests/test_coq_table_drift.py \
  tests/test_paper_references.py tests/test_acronyms_spelled_out.py tests/test_paper_notation.py \
  tests/test_doc_refs.py tests/test_series_refutation.py tests/test_layers.py
```

Al terminar el tramo, no sólo después de cada lote, correr **todas** las pruebas que leen el paper,
no una lista elegida a mano:
```
/usr/bin/python3 -m pytest -q -p no:warnings $(grep -lE "paper\.md|PAPER" tests/test_*.py) --deselect tests/test_lab_bdd.py
```
El 2026-11-13 la lista corta de arriba dejó pasar dos cortes que una guarda leía: el alcance «estado
rápido fijo, fuera del equilibrio rápido» de la regla nula (`test_floor_and_reading_claims.py`) y la
frase del conteo de axiomas (`test_guards_are_healthy.py`). Los encontró recién la corrida completa.

Sin pipe: redirigir a un archivo y leerlo. Un rojo se arregla desde la causa:
- una sigla o un puntero de apéndice que perdió su primera mención se reintroduce en la nueva primera
  mención;
- un techo de proporción que falla se baja cortando, no subiéndolo.

## Al terminar el tramo

Correr la auditoría de pérdida por oraciones contra la copia previa al corte:
```
/usr/bin/python3 -c "import sys; sys.path.insert(0,'analysis'); import loss_audit as L; \
old=open(sys.argv[1]).read(); new=open('manuscript/paper.md').read(); \
[print('---', c[:300]) for c in L.lost_chunks(old,new,{})]" <copia>
```
Clasificar cada pérdida en: reformulada, duplicado, redundante con destino, **pérdida real** o
afirmación falsa. Las pérdidas reales vuelven a su resultado.
