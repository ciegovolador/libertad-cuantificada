# Aplicado: 16-verificacion y COQ-NUEVO (2026-11-26)

Cada fila se verificó contra su `.v` o su pasaje antes de editar. Los nombres de teorema citados existen
y enuncian lo que dice la fila (grep de `Theorem|Lemma` en los cinco archivos, enunciados leídos).

## Apéndice O, tablas y TEST_SUMMARY

| Fila | Decisión | Antes → después |
|---|---|---|
| Proposición 1 | aplicado, ◐ → ⊢ | «∅ que las trayectorias coincidan» → la cláusula con `stl_trajectory_rate`, `stl_trajectory_limit`, las dos instancias y el contraejemplo. Corrección a la frase propuesta: la cota vale **una vez que** $2m\sum_i\vert V_i\vert e^{-1/(2T)}$ cae bajo el radio de continuidad (hipótesis `stl_B T < rho` del teorema), no a toda $T$. $V$ suelto se escribió $\sum_i\vert V_i\vert$ (la letra tiene dueño). |
| Proposición 11 | aplicado, sigue ◐ | ∅ del paso $\sigma_{\min}$ → `p11s_*`; ∅ sólo el teorema espectral. |
| Observación 10 | aplicado, ◐ → ⊢ | $W_{cv}$ es $d_p\times d$ (Definición 1: $p\in\mathbb R^{d_p}$, $d_v=d_p$), no $n\times d$ como decía la propuesta. |
| Observación 12 | aplicado, ◐ → ⊢ | la cota de norma cita `off_target_norm_le_mass`; la guarda pidió nombrar el archivo de cada teorema (`AggregateWedgeNormObservacion12.v`, `Proposicion16GramSelfDominance.v`). |
| Apéndice K.14 | aplicado, sigue ◐ | ◐ sólo la existencia de $P\succ0$ para la rama de la Proposición 9. Clase: la frase «La cadena mecanizada usa la cota más gruesa…» del enunciado de K.14 se borró; Teorema 1 («con arranque rápido en equilibrio») y N.1(a) ajustados. |

`sources/coq-verification-table.md`: las cinco celdas de estado y la columna de archivos. `coq/TEST_SUMMARY.md`:
cuatro filas nuevas (27, 30, 14, 16 `Qed`). Plan: ítems 59, 61, 62 hechos; 60 y 64 hechos en parte.

## Prosa

- §2.3 Proposición 1 y G.11: la condición de continuidad y el contraejemplo, dentro del texto.
- Observación 10: $W_{cv}\in\mathbb R^{d_p\times d}$.

## 16-verificacion

| Hallazgo | Decisión | Razón |
|---|---|---|
| E1 | aplicado | G.13 pide $0<\eta\le1$; con $1<\eta<2$, $1-\vert\lambda\vert=2-\eta$. «y, con $0<\eta\le1$,». La fila de O no afirma $\vert\lambda\vert$: sin cambio. |
| E2, E7, G3 | aplicado | Proposición 24(iv) es de tiempo continuo; la recursión pide el paso bajo el umbral de (i): se agregó además eso. Partido en frases de menos de 40 palabras (techo de apéndices). |
| E3 | aplicado (NUCLEO) | Observación 6 y K.11 verificados; enlaces por id. |
| E4 | aplicado (volumen 4) | |
| E5 | aplicado (§1, Observación 26, volumen 3) | El título «mover cuesta lo que costó descongelar» queda: es nombre de resultado (§XIII). |
| E6 | aplicado (§1 y el ancla de §4, misma clase) | |
| E8 | aplicado | partido en dos frases (techo de frases largas del cuerpo, 1,4 %). |
| E9 | aplicado | NUCLEO ya decía «un modo lento». |
| G1, G2 | aplicado | hogar: el ancla de §4. |
| G4, G6, G7, G8, G9, G10 | aplicado | hogares verificados: K.4 arriba, K.13 (retardo y radio numérico), Proposición 13, §6.2, Proposición 16(ii), tabla de hipótesis de K.13. |
| G5 | aplicado | hogar: Apéndice J (unidad de tiempo; Observaciones 23 y 24). |
| G11 | rechazado | raíz «seguir jugando» en la puerta; el resumen la dice en otra frase, pero §1 es donde la mide el piso de esencia. |

## Plan, ítem 49

Dos filas más comprimidas: el acoplamiento cruzado (queda la razón de la alineación de diseño, cuyo único
hogar era la fila) y retardo y signo. Se quedan enteras repertorio compartido («no silla espectral
completa») y el optimizador (corrimiento rígido): grep, sólo en §5.

## Pruebas

`counts.py`, `donde_refutarlo.py`, `build_result_registry.py` (la guarda del registro lo pidió). 392 pasan.
Falla una, **pendiente para la sesión principal**: `test_layers.py::test_coq_naming_the_paper_only_goes_down`,
220 contra techo 219. La suma es `Observacion12KantorovichSandwich.v`: su nombre, su `Require Import` de
`AggregateWedgeNormObservacion12` y su uso de `proposicion17_sandwich` nombran el paper en código, no en
comentario. Renombrar el archivo no basta: el import y el identificador siguen nombrándolo. El arreglo
que respeta el techo es quitar la mención del paper del comentario de otro `.v` que sólo la tenga en
comentario, o renombrar los lemas importados. Las dos cosas tocan `.v`, fuera del tramo de este aplicador.
