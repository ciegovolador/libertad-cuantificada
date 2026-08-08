(** * Teorema de tracking, núcleo cuantitativo (Lemas 2.1 y 2.2 de
    [sources/umbral-rapido-lento-tracking-pasos-constantes.md])

    Mecaniza el motor de la cota O(eta_s / eta) del Teorema T1 de *tracking*
    con pasos constantes: la recurrencia contractiva con fuente (Lema 2.1)
    —de la que sale el residuo estacionario de la capa rápida— y su análogo
    de Gronwall discreto elemental (Lema 2.2) —del que sale la cota del
    esquema de Euler perturbado sobre la capa lenta.

    El teorema T1 completo (contracción de la capa rápida + Euler perturbado
    + compacidad/Lipschitz de campos C^1) queda a nivel de análisis; aquí se
    mecanizan las dos desigualdades escalares que producen la constante
    cuantitativa O(eta_s / eta + eta_s). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq.
From mathcomp Require Import ssralg ssrnum order.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import Order.TTheory GRing.Theory Num.Theory.

Local Open Scope ring_scope.

(** Identidades de sustitución y geométricas del núcleo, probadas con [ring] en
    el [R_scope] de Coq — como en [OperatorNormAttention], mathcomp no expone un
    [ring] para [R] bajo [ring_scope]; las operaciones son definicionalmente las
    mismas, así que [exact:] transfiere al [ring_scope]. *)
Local Open Scope R_scope.

(** Sustitución:  a = 1 - (1 - a). *)
Lemma one_sub_sub (a : R) : 1 - (1 - a) = a.
Proof. ring. Qed.

(** Sustitución:  a = (1 + a) - 1. *)
Lemma one_add_sub (a : R) : 1 + a - 1 = a.
Proof. ring. Qed.

(** Casos base de las potencias, con el [1] del [R_scope] de Coq: [x^0 = 1] y
    [x^1 = x]. (Los [1]/[0] que introduce [expr0]/[expr1] son el [GRing.one]
    de la instancia canónica, que [ring] no reifica; por eso se reescriben
    primero con estas versiones.) *)
Lemma exp0_R (x : R) : GRing.exp x 0 = 1.
Proof. by []. Qed.

Lemma exp1_R (x : R) : GRing.exp x 1 = x.
Proof. by []. Qed.

(** Identidades puras de anillo que usa el paso de inducción de los lemas
    geométricos (con la potencia ya abstracta en [A]). *)
Lemma ring_step_aux (x A : R) : x * (1 - A) + (1 - x) = 1 - x * A.
Proof. ring. Qed.

Lemma ring_gronwall_aux (x A : R) : x * (A - 1) + (x - 1) = x * A - 1.
Proof. ring. Qed.

(** Paso algebraico de [Hbig] (Lema 2.1), con el exponente ya abstraído como
    [A] y despejado el cociente [b/a] vía [field] en vez de una cadena manual
    de [rewrite] sobre la estructura de mathcomp -- más robusto a cambios de
    forma normal. Requiere [a <> 0] en forma proposicional nativa. *)
Lemma field_tracking_step (a A d0 b : R) (ha : a <> 0) :
  (1 - a) * (A * d0 + (b / a) * (1 - A)) + b
  = ((1 - a) * A) * d0 + (b / a) * (1 - (1 - a) * A).
Proof. field. exact: ha. Qed.

(** Análogo para [Hbig] del Lema 2.2. *)
Lemma field_gronwall_step (a A e0 b : R) (ha : a <> 0) :
  (1 + a) * (A * e0 + (b / a) * (A - 1)) + b
  = ((1 + a) * A) * e0 + (b / a) * ((1 + a) * A - 1).
Proof. field. exact: ha. Qed.

(** [geom_step_id x k : x * (1 - x^k) + (1 - x) = 1 - x^(k+1)] — el álgebra
    del paso de inducción del Lema 2.1. *)
Lemma geom_step_id (x : R) k :
  x * (1 - GRing.exp x k) + (1 - x) = 1 - GRing.exp x k.+1.
Proof.
elim: k => [|k IH].
  rewrite exp0_R exp1_R.
  ring.
rewrite [GRing.exp x k.+2]exprS.
apply: (ring_step_aux x (GRing.exp x k.+1)).
Qed.

(** [geom_gronwall_id x k : x * (x^k - 1) + (x - 1) = x^(k+1) - 1] — el álgebra
    del paso de inducción del Lema 2.2. *)
Lemma geom_gronwall_id (x : R) k :
  x * (GRing.exp x k - 1) + (x - 1) = GRing.exp x k.+1 - 1.
Proof.
elim: k => [|k IH].
  rewrite exp0_R exp1_R.
  ring.
rewrite [GRing.exp x k.+2]exprS.
apply: (ring_gronwall_aux x (GRing.exp x k.+1)).
Qed.
Local Close Scope R_scope.

Local Open Scope ring_scope.

(** * Lema 2.1 (forma exacta): recurrencia contractiva con fuente.

    Si  d_{k+1} <= (1-a) d_k + b  con  0 < a <= 1, entonces
        d_k  <=  (1-a)^k d_0 + (b/a) * (1 - (1-a)^k).                  *)
Lemma tracking_step_bound (d : nat -> R) (a b : R) :
  0 < a -> a <= 1 ->
  (forall k, d k.+1 <= (1 - a) * d k + b) ->
  forall k, d k <= (1 - a) ^+ k * d 0 + (b / a) * (1 - (1 - a) ^+ k).
Proof.
move=> ha0 ha1 Hrec.
have ha0' : a != 0 := lt0r_neq0 ha0.
have ha1m : 0 <= 1 - a by rewrite subr_ge0.
elim=> [|k IH].
  rewrite expr0 mul1r subrr mulr0 addr0.
  exact: lexx.
have Hmul : (1 - a) * d k <= (1 - a) * ((1 - a) ^+ k * d 0 + (b / a) * (1 - (1 - a) ^+ k)).
  exact: (ler_wpM2l ha1m IH).
have Hd : (1 - a) * d k + b
        <= (1 - a) * ((1 - a) ^+ k * d 0 + (b / a) * (1 - (1 - a) ^+ k)) + b.
  exact: lerD Hmul (lexx b).
have ha0R : a <> 0. by move=> Heq; move: ha0'; rewrite Heq eqxx.
have Hbig : (1 - a) * ((1 - a) ^+ k * d 0 + (b / a) * (1 - (1 - a) ^+ k)) + b
          = (1 - a) ^+ k.+1 * d 0 + (b / a) * (1 - (1 - a) ^+ k.+1).
  rewrite exprS.
  apply: field_tracking_step; exact: ha0R.
apply: le_trans (Hrec k) _.
apply: le_trans Hd _.
by rewrite Hbig.
Qed.

(** Corolario (forma gruesa):  d_k <= (1-a)^k d_0 + b/a,  la que el paper
    escribe como  O(eta_s / eta). *)
Corollary tracking_step_bound_loose (d : nat -> R) (a b : R) :
  0 < a -> a <= 1 -> 0 <= b ->
  (forall k, d k.+1 <= (1 - a) * d k + b) ->
  forall k, d k <= (1 - a) ^+ k * d 0 + b / a.
Proof.
move=> ha0 ha1 hb0 Hrec k.
apply: le_trans (tracking_step_bound ha0 ha1 Hrec k) _.
apply: lerD (lexx ((1 - a) ^+ k * d 0)) _.
have hba : 0 <= b / a := divr_ge0 hb0 (ltW ha0).
have h1a : 0 <= 1 - a by rewrite subr_ge0.
rewrite -[X in _ <= X]mulr1.
apply: (ler_wpM2l hba).
by rewrite (lerBDr _).1 lerDl exprn_ge0.
Qed.

(** * Lema 2.2 (Gronwall discreto, caso elemental).

    Si  e_{k+1} <= (1+a) e_k + b  con  a > 0, entonces
        e_k  <=  (1+a)^k e_0 + (b/a) * ((1+a)^k - 1).                  *)
Lemma gronwall_bound (e : nat -> R) (a b : R) :
  0 < a ->
  (forall k, e k.+1 <= (1 + a) * e k + b) ->
  forall k, e k <= (1 + a) ^+ k * e 0 + (b / a) * ((1 + a) ^+ k - 1).
Proof.
move=> ha0 Hrec.
have ha0' : a != 0 := lt0r_neq0 ha0.
have h1p : 0 <= 1 + a := addr_ge0 ler01 (ltW ha0).
elim=> [|k IH].
  rewrite expr0 mul1r subrr mulr0 addr0.
  exact: lexx.
have Hmul : (1 + a) * e k <= (1 + a) * ((1 + a) ^+ k * e 0 + (b / a) * ((1 + a) ^+ k - 1)).
  exact: (ler_wpM2l h1p IH).
have Hd : (1 + a) * e k + b
        <= (1 + a) * ((1 + a) ^+ k * e 0 + (b / a) * ((1 + a) ^+ k - 1)) + b.
  exact: lerD Hmul (lexx b).
have ha0R : a <> 0. by move=> Heq; move: ha0'; rewrite Heq eqxx.
have Hbig : (1 + a) * ((1 + a) ^+ k * e 0 + (b / a) * ((1 + a) ^+ k - 1)) + b
          = (1 + a) ^+ k.+1 * e 0 + (b / a) * ((1 + a) ^+ k.+1 - 1).
  rewrite exprS.
  apply: field_gronwall_step; exact: ha0R.
apply: le_trans (Hrec k) _.
apply: le_trans Hd _.
by rewrite Hbig.
Qed.
