# Publicabilidad: veredicto del 2026-09-06 (full project review)

Fuente: revisión completa del proyecto a petición "Full project review, is publish ready
on top math journal?" — lectura directa de `manuscript/paper.md`, `NUCLEO.md`,
`sources/coq-verification-table.md`, `TESTS`, y síntesis de las revisiones recientes
(referee report, revision-independiente-opus 2026-09-05, auditoria-legibilidad-rigor
2026-09-06, contrarian-audit 2026-09-05, dos-meses-sin-reflejar 2026-09-05,
auditoria-perdida-de-informacion 2026-09-06, insights-ultimos-dias 2026-09-05).

## Veredicto

**No** — el paper no está listo para publicación en una revista de matemática de primer
nivel (Annals, Inventiones, JAMS, Acta, IHES, Publ. IHES), y la brecha es **estructural**,
no de pulido. El paper lo declara él mismo (§6.1): *"El resultado es el marco, no los
teoremas. Cada resultado formal es, tomado por separado, elemental."* Eso es honesto y
correcto para un paper de marco; es incompatible con el requisito de una cima matemática
(teoremas nuevos y difíciles, inglés, estructura compacta).

Es, en cambio, **candidato viable** para una revista aplicada / dinámica no lineal /
interdisciplinaria de nivel alto (SIAM Review, Physica D, J. Nonlinear Sci., Chaos)
**después** del replanteo que el referee report ya prescribe. Nada aquí fuerza a
abandonar el trabajo: el sustrato es inusualmente riguroso.

## Evidencia (priorizada: P0, P1, P2)

### P0 — La hipótesis del teorema insignia no cubre su objeto insignia

- El Teorema 1 es **condicional a (H1)**, y (H1) es *el* problema abierto que motivó todo
  el marco. §1.1/§5 lo marcan abierto para el campo **libre** —donde es **falso en una
  bola abierta** (Observaciones 8, `paper.md:3781`, Coq `PsdRepeller.v`), no sólo en `V=C`.
- El referee report (M2) es el golpe decisivo: la teoría demostrada aplica a un **modelo
  modificado** (atención lineal), no al transformer motivador; Observación 9 da
  `F'(0)=1+η/T>1` (repulsor) para el *softmax* real.
- El único cierre global de (H1) (rama saciada, Observación 11) vive sobre la línea
  cablada `V=cW_q^T C`, un régimen especial, no el campo libre.

### P0 — El Teorema 1 es una *especialización*, no una *generalización*

- §6.2 lo dice textual: "es una especialización, no una generalización, de
  Mazumdar–Ratliff–Sastry (2020)"; el referee report (M1) añade que el delta a nivel de
  teorema frente a Ratliff–Sastry nunca se enuncia. La contribución es el marco
  (definiciones operativas + mapa epistémico), no uno o varios teoremas nuevos de peso.

### P1 — Incoherencia viva en la afirmación central de (H1) para R=2

- La tabla de K.13 (`paper.md:3695`) dice (H1) "refutada para R=2 … sólo lo mínimo para
  falsear (H1)", mientras la Observación 7 (`paper.md:3763`) reclama una **resolución
  completa** de (H1) para R=2 —existencia, dirección $V_+<V_-$ y estabilidad asintótica
  **global** vía Lyapunov sobre la recta—. No pueden valer ambas. Es el P0 de
  `revision-independiente-opus-2026-09-05`, aún vivo en el working tree (el texto de la
  Observación 7 es autoconsistente; la fila de la tabla no se actualizó a la par).
  Corrección de una línea, pero es la afirmación epistemicamente central del paper.

### P1 — Formato y género: incompatibles con una cima

- 5.392 líneas; cuerpo (§1–§7) = 26% del paper; solo el Apéndice K = 31% (más que todo
  el cuerpo). Abstract = 1.275 palabras (~5× el máximo habitual de 150–250).
- 109 referencias hacia delante en el cuerpo; 1.284 em-dashes. (auditoria-legibilidad).
- Idioma `lang: es` — el español es rechazo automático en todo venue de nivel 1.

### P2 — Infraestructura de estado

- Conteos de Coq divergentes entre `NUCLEO.md`, §6.4 y `TEST_SUMMARY.md`.
- 46/136 teorías no compilan con `coqc` nativo (sólo `check.sh` inlineándolas las salva);
  un clonador que corra `coqc` ve 46 fallos.
- "Cero `Admitted`" es real pero acompañado de 2 `Axiom` con contenido + 73 `Hypothesis`
  externas; §6.4 ya lo divulga bien (mejora reciente).

## Lo que es genuinamente fuerte (contrapeso)

- Etiquetado epistémico por resultado (⊢/◐/∅/≈/~) y §5 (once problemas abiertos con
  prescripción) son de calidad sobresaliente.
- Mecanización Coq inusualmente amplia — para un venue aplicado es un punto de venta.
- Ninguna revisión halló error aritmético/algebraico: todas las afirmaciones de forma
  cerrada se re-derivan limpias.

## Bloqueador restante, por categoría

- **(b) genuinamente abierto, con blanco nombrado:** (H1) global para el campo libre; el
  coeficiente cúbico de Hopf exacto (Apéndice K.1, procedimiento estándar sin el cálculo
  hecho). Cerrar cualquiera de los dos cambia el techo del paper. La librería de
  Fourier–Walsh finito del general-$n$ (Proposición 21) es un blanco acotado (**a**).
- **(a) acotado, con nombre:** alinear K.13/Observación 7; el replanteo del referee
  (atención lineal como objeto primario + Observación 9 promovida a resultado negativo
  explícito); traducir al inglés y reestructurar (~cuerpo corto + apéndices compactos).

## Recomendación

- Meta = **revista de matemática de primer nivel**: elegir UN blanco profundo —(H1)
  global, o el coeficiente de Hopf, o un teorema espectral genuinamente nuevo para el
  campo *softmax*— y dejar que el marco sea su aplicación. El marco elemental deja de
  estar al frente.
- Meta = **publicar**: apuntar a un venue aplicado de primer nivel ahora; hacer los
  fixes P0/P1 y traducir.

## Plan propuesto (si se autoriza tocar `paper.md`)

1. P0: alinear la fila K.13 con la Observación 7 (una línea).
2. P0: enunciar el delta Teorema 1 vs. Ratliff–Sastry + replanteo atención-lineal como
   objeto primario.
3. P1: traducir a inglés y reestructurar (abstract → ~220 palabras; disolver §6.3; mover
   §6.4 a suplemento).

--- 

*Nota de seguimiento 2026-09-06: por decisión del usuario, el foco del trabajo se mueve
al plataforma web (`artifacts/web/`). Este veredicto queda persistido para retomarlo.*