src: investigación propia (Claude Code, sesión 2026-09-02), en respuesta a "what about the
  things you did not address or just partially address? explore 1 and 2" tras el cierre
  de Corolario 6 para una instancia concreta (commit `ae96630`).
title: Proposición 21(i) — la identidad de factorización, probada (no asumida) para
  Regla 30, T=2; retroescrita a `Corolario6InstanciaRegla30.v` para dejarlo libre de
  hipótesis.
o/: Claude Code (sesión 2026-09-02)
coq: `coq/theories/Proposicion21iInstanciaRegla30.v` — 0 `Admitted`, `check.sh` código 0.

# Proposición 21(i), instancia concreta — Hfactor cerrado, no asumido

## 1. El hueco

`Corolario6InstanciaRegla30.v`, tal como se cerró primero (commit `ae96630`), tomaba la
identidad de factorización de la Proposición 21(i) —$b(T)=\rho(n,T)\cdot B_g(T)$— como
hipótesis asumida (`Hfactor`), no como algo probado en Coq. El resto de esa demostración
(la cota $e^{1/3}<2$ vía `exp_le_3`, la positividad de $\rho(3,2)$) sí estaba mecanizado;
sólo la propia identidad de factorización quedaba fuera, citada en prosa.

## 2. Derivación a mano, antes de tocar Coq

Para Regla 30, $T=2$, vecindario de consulta `istar=4` (binario `100`), tabla de regla
`[0,1,1,1,1,0,0,0]` → valores `[-1,+1,+1,+1,+1,-1,-1,-1]`: agrupando la suma softmax de 8
términos por exponente compartido, con $x:=\exp(1/6)$, el cociente de atención colapsa a

$$\frac{x^3-3x+1/x+1/x^3}{x^3+3x+3/x+1/x^3}.$$

Verificado numéricamente en Python antes de escribir Coq: esto es exactamente
$\rho(3,2)\cdot B_g(T{=}2)$. La identidad se reduce a álgebra polinómica pura una vez
expresada en potencias de $\exp(1/6)$ — sin ninguna desigualdad numérica —: expandiendo a
mano, $(x^2-1)(x^4-2x^2-1)=x^6-3x^4+x^2+1$ coincide exactamente con el numerador
agrupado una vez despejados los denominadores, y $(x^2+1)^3=x^6+3x^4+3x^2+1$ coincide con
el denominador agrupado.

## 3. Qué se cerró en Coq

`coq/theories/Proposicion21iInstanciaRegla30.v`: `exp_pow_identities` (relaciones entre
$\exp(1/6)$, $\exp(1/3)$ y sus inversos), `inv_from_product` (ayudante explícito para
evitar ambigüedad de unificación en `apply` hacia atrás), `factorization_rule30_T2` (la
identidad completa, cerrada con `field` tras reescribir todo en potencias de
$\exp(1/6)$). `Corolario6InstanciaRegla30.v` reescrito para *consumir* este teorema en
vez de asumirlo: `corolario6_rule30_instance_T2` ya no toma `Hfactor` como parámetro — es
un teorema completamente libre de hipótesis sobre el valor real de atención.

Tres lecciones de depuración nuevas de esta sesión, ya trasladadas a
`.claude/skills/attack-coq-gap/SKILL.md` §5: (1) `assert (H:T) := term.` no es sintaxis
Coq válida — usar `pose proof (term) as H.`; (2) la dirección de `rewrite H` importa, si
el objetivo tiene el lado derecho de `H` hace falta `rewrite <- H`; (3) `let x := expr in
...` dentro de un enunciado de Lemma no se despliega confiablemente sólo con `simpl`.

## 4. Qué es esto y qué no es

No cierra el caso general $n$ de (i) ni de (iii) — misma laguna que siempre: haría falta
una librería de análisis de Fourier-Walsh de funciones booleanas finitas, ausente en este
proyecto. Tampoco registra (iii) como su propio teorema nombrado: su contenido queda
demostrado como subproducto dentro de `Bg_at_T2_negative` (para esta $g$ concreta), pero
deliberadamente no se le da nombre propio en la tabla de verificación, para no
sobreclamar un resultado que nunca se presentó ni se probó por separado como (iii).

## 5. Integración

Ya integrado en `manuscript/paper.md` (§6.4 y la nota de verificación de la Proposición
21 en el Apéndice L.4) y en las cinco ubicaciones de registro estándar (`coq/_CoqProject`,
`coq/README.md`, `coq/TEST_SUMMARY.md`, `sources/coq-verification-table.md`, `NUCLEO.md`),
commit `0c7ffb5`. Este documento cierra retroactivamente el paso 1 del proceso de
`attack-coq-gap` (documentar antes o junto al trabajo en Coq), que se saltó en el momento
del cierre original.
