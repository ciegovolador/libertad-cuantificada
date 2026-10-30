# Checklist: qué definición del paper implementa cada laboratorio

No es un test ejecutable — es un mapa comentado para detectar drift entre
`artifacts/web/*.html` (generados por `analysis/build_*_lab.py`) y
`manuscript/paper.md`. Actualizar esta tabla cuando cambie una definición referenciada
o se agregue/renombre un lab. Origen: `reviews/coherence-review-2026-07-28.md`
finding J.

| Lab (`artifacts/web/`) | Implementa | Riesgo de *drift* si cambia |
|---|---|---|
| `campo-lab.html` | Definición 1 (campo y conducta), Observación 1 (conducta=atención) | Cambios en la fórmula de valencia $\alpha_i=\langle N,C_i\rangle$ o en $w_i=\exp(\alpha_i/T)/Z$ |
| `meta-lab.html` | Definición 4 (γ), Observación 2 (no identificabilidad), Proposición 2 (sondeo dos niveles), §3 | Cambios en la definición de $\gamma=u'(v)$ o en el protocolo de dos niveles |
| `continuacion-lab.html` | Definición 5 ($\vert\lambda\vert$, caso ideal), Proposición 3 (caso lineal bilateral), Proposición 4, §4.4 (relación γ/$\vert\lambda\vert$) | Cambios en $\lvert\lambda_\pm\rvert=\sqrt{\lvert\gamma\rvert}$ o en los tres regímenes absorbe/preserva/amplifica |
| `reglas-lab.html` | Definición 8/9 (estacionario, Reina Roja de reglas), Proposición 6/7/8, Teorema 1, §4.5 | Cambios en $J=S_J+A$, en el umbral $c_0-a_0=2$, o en (H1)–(H4) |
| `ac-lab.html` | Proposición 5 (puente CA↔atención, $T\to0$), Definición 6 (destinos), Apéndice E/F | Cambios en la clasificación de Wolfram o en la alineación heurística con los seis destinos |
| `ac-blando-lab.html` | Proposición 5 (mismo puente, régimen $T>0$), Apéndice F | Cambios en cómo se interpola entre AC duro y atención blanda |
| `attention-lab.html` | Definición 1 (atención Vaswani), Apéndice C (tabla de tres lecturas) | Cambios en la correspondencia campo↔atención↔física estadística de la tabla |
| `levenshtein-lab.html` | Apéndice H.8 (complejidad combinatoria), H.9 (Levenshtein/alcanzabilidad) | Cambios en la lectura de "productos complejos = combinación de building blocks" |
| `sc-lab.html` | §2.1 (partición $S/C$, ver "La identidad tiene dos partes..."), §3, §4 (las dos libertades) | Cambios en la partición numerador/denominador o en su tabla de dos rutas (§4) |
| `shannon-lab.html` | Apéndice C ($H(w)$, Shannon), Observación 8 (diagnóstico de vitalidad $(H(w),d)$) | Cambios en la fórmula de entropía o en el diagnóstico de 4 casos |
| `mapa-conceptual.html` | `NUCLEO.md` como backbone conceptual completo, no una definición puntual | Cualquier reorganización grande de `NUCLEO.md` |
| `tabla-periodica.html` | Grilla F1–F8 de Apéndice E (sistemas acoplados por reglas) | Cambios en las filas/columnas de la clasificación teoría-independiente |

## Cómo usar esto

Al editar una Definición/Proposición/Observación numerada en `manuscript/paper.md`,
grep esta tabla por su número para ver qué lab(s) podrían quedar desactualizados.
Revisión manual, no automática — no hay hoy un mecanismo que falle en CI si un lab
diverge del paper (ver `reviews/coherence-review-2026-07-28.md` finding J: gap de
proceso reconocido, no resuelto por este archivo, sólo documentado).
