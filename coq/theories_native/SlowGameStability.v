(** * Teorema 1 (estabilidad local del juego lento), dimensión general: el
    núcleo algebraico del certificado de Lyapunov

    [sources/coq-verification-table.md] marca el Teorema 1 como [◐] — sólo el
    caso 2×2 (Routh-Hurwitz, [SlowRuleGameLQ.v]) está mecanizado; la dimensión general
    es [∅]. Este archivo cierra la parte de ese hueco que es *álgebra lineal
    pura*, con el mismo alcance honesto que [OperatorNormAttention.v] ya
    estableció para el hueco gemelo de K.3: se mecaniza el certificado
    algebraico, no la derivación analítica completa.

    La vía estándar para el Teorema 1(i) (J positivo-estable ⟹ estabilidad
    exponencial local de la EDO lenta) es el método indirecto de Lyapunov: si
    existe P ≻ 0 con J^T P + P J = Q ≻ 0 (la ecuación de Lyapunov), entonces
    V(x) := x^T P x es una función de Lyapunov cuadrática y el argumento
    estándar da la tasa de decaimiento exacta a partir del *sandwich* de
    Rayleigh entre P y Q — sin necesitar la forma de Jordan ni el espectro de
    J, que es justo lo que ha bloqueado la dimensión general en el resto de
    este proyecto (Proposición 5, Proposición 7(i)/(vi), también [◐]/[∅] por
    la misma razón).

    Lo que este archivo mecaniza: dado un certificado (P, Q, J) con la
    ecuación de Lyapunov y cotas cuadráticas explícitas (P acotada por arriba
    por b, Q acotada por abajo por c, ambas dadas como hipótesis explícitas —
    mismo estilo que [opnorm2_le] en [OperatorNormAttention.v], no derivadas
    de un análisis espectral), la desigualdad de Rayleigh
    [quad Q x >= (c/b) * quad P x] para todo x, y que la tasa [c/b] es
    positiva cuando b,c > 0. Esta es exactamente la cantidad que, combinada
    con el paso analítico de abajo, certificaría
    [d/dt (θ(t)^T P θ(t)) <= -(c/b) * θ(t)^T P θ(t)] a lo largo de una
    trayectoria de la EDO linealizada δθ̇ = -J δθ, y de ahí el decaimiento
    exponencial por un argumento de Grönwall estándar.

    ALCANCE HONESTO, sin suavizar: **no** se mecanizan aquí (a) la existencia
    de P ≻ 0 resolviendo la ecuación de Lyapunov para J positivo-estable
    general (hecho estándar de teoría de control, importado con el mismo
    estatus epistémico que el Hecho 5/Borkar en el resto del proyecto — no
    "citado y probado en otro lado", sino asumido como hecho conocido); (b) la
    derivada de [t ↦ θ(t)^T P θ(t)] a lo largo de una curva que satisface la
    EDO (necesitaría el aparato de diferenciación de mathcomp-analysis para
    curvas ['cV_m]-valuadas, no usado en ningún archivo de este proyecto
    todavía); (c) el paso de Grönwall que convierte la desigualdad diferencial
    en la cota exponencial; (d) la reducción de Lyapunov (estabilidad de la
    EDO no lineal cerca de θ* a partir de la estabilidad de su linealización).
    Teorema 1(ii) (inestabilidad) tampoco se ataca aquí: un certificado de
    Lyapunov positivo no certifica inestabilidad por construcción — necesita
    un argumento distinto (subespacio expansivo), no intentado.

    REQUIERE el toolchain nativo Coq + mathcomp (opam switch [libertad-coq]).
    No compila bajo [coq/check.sh] (bundle jsCoq/WASM) — mismo estatus que
    [OperatorNormAttention.v] y [DisonanciaRankChain.v] en este directorio. *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop tuple order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import Order.TTheory GRing.Theory Num.Theory.

Local Open Scope ring_scope.

Section LyapunovCertificate.

Variable m : nat.
Local Notation cV := 'cV[R]_m.

(** Norma al cuadrado, mismo patrón que [nsq] en [OperatorNormAttention.v]. *)
Definition nsq (x : cV) : R := (x^T *m x) 0 0.

Lemma nsq_ge0 (x : cV) : 0 <= nsq x.
Proof.
rewrite /nsq !mxE; apply: sumr_ge0 => i _.
by rewrite !mxE -expr2 sqr_ge0.
Qed.

(** Forma cuadrática x^T M x, como escalar (matriz 1x1 desempaquetada). *)
Definition quad (M : 'M[R]_m) (x : cV) : R := (x^T *m M *m x) 0 0.

(** Cotas explícitas, dadas como hipótesis — no derivadas de autovalores.
    Mismo estilo que [opnorm2_le] en [OperatorNormAttention.v]. *)
Definition quad_lb (M : 'M[R]_m) (a : R) := forall x : cV, a * nsq x <= quad M x.
Definition quad_ub (M : 'M[R]_m) (b : R) := forall x : cV, quad M x <= b * nsq x.

(** ** El sandwich de Rayleigh: el resultado central de este archivo *)

Lemma lyap_rayleigh_sandwich (P Q : 'M[R]_m) (b c : R) :
  0 < b -> 0 <= c -> quad_ub P b -> quad_lb Q c ->
  forall x : cV, (c / b) * quad P x <= quad Q x.
Proof.
move=> hb hc hPub hQlb x.
have hb0 : b != 0 := lt0r_neq0 hb.
have hcb : 0 <= c / b := divr_ge0 hc (ltW hb).
have step1 : (c / b) * quad P x <= (c / b) * (b * nsq x) :=
  ler_wpM2l hcb (hPub x).
have step2 : (c / b) * (b * nsq x) = c * nsq x.
  by rewrite mulrA (mulfVK hb0).
rewrite step2 in step1; exact: le_trans step1 (hQlb x).
Qed.

(** La tasa certificada c/b es positiva exactamente cuando b,c lo son —
    la cantidad que, en el argumento no mecanizado de Grönwall (ver la nota
    de alcance arriba), da la tasa de decaimiento exponencial. *)
Definition lyap_rate (b c : R) : R := c / b.

Lemma lyap_rate_pos (b c : R) : 0 < b -> 0 < c -> 0 < lyap_rate b c.
Proof. by move=> hb hc; rewrite /lyap_rate divr_gt0. Qed.

(** ** Empaquetado: certificado de Lyapunov para J

    [J^T P + P J = Q] es la ecuación de Lyapunov (con signo tal que, para la
    EDO linealizada δθ̇ = -J δθ del Teorema 1, d/dt(δθ^T P δθ) = -δθ^T Q δθ —
    ver la nota de alcance: esta derivada NO se mecaniza aquí, sólo se
    documenta la relación con la ecuación algebraica). Dado tal certificado
    con cotas explícitas, [lyap_rayleigh_sandwich] da la tasa exacta. *)

Record lyap_certificate (J P Q : 'M[R]_m) (b c : R) : Prop := LyapCertificate {
  lyap_eq   : J^T *m P + P *m J = Q;
  lyap_ub_P : quad_ub P b;
  lyap_lb_Q : quad_lb Q c;
  lyap_b_pos : 0 < b;
  lyap_c_pos : 0 < c;
}.

(** El resultado empaquetado: un certificado de Lyapunov para J da una tasa
    de decaimiento positiva y certificada, sin pasar por el espectro de J. *)
Theorem lyap_certificate_rate (J P Q : 'M[R]_m) (b c : R) :
  lyap_certificate J P Q b c ->
  0 < lyap_rate b c /\ forall x : cV, lyap_rate b c * quad P x <= quad Q x.
Proof.
case=> _ hub hlb hb hc; split.
  exact: lyap_rate_pos.
exact: lyap_rayleigh_sandwich (ltW hc) hub hlb.
Qed.

End LyapunovCertificate.
