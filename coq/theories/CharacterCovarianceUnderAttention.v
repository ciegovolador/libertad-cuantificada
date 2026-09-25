(* ==================================================================== *)
(* CharacterCovarianceUnderAttention.v                                  *)
(*                                                                      *)
(* EL MECANISMO DE LA OBSERVACION 16, en forma mas general que ella.     *)
(*                                                                      *)
(* La Observacion 16 afirma que sobre claves de cubo la covarianza que   *)
(* decide la estabilidad rapida tiene forma cerrada                      *)
(*     Cov_w(V,C)_l = ((1-rho^2)/sqrt n) (T_rho D_l V)(istar),           *)
(* con D_l la derivada discreta. Su fila estaba en cero, y el bloqueo    *)
(* se reclasifico el 2026-09-24: ya no falta la libreria de              *)
(* Fourier-Walsh —esa se construyo— sino esta identidad concreta.        *)
(*                                                                      *)
(* LO QUE SE PRUEBA ACA, y es mas general que el enunciado:              *)
(*                                                                      *)
(*   covariance_of_two_characters: bajo la medida de atencion en claves  *)
(*   de cubo, para DOS caracteres cualesquiera,                          *)
(*       Cov(chi_U, chi_W) = (rho^|U xor W| - rho^(|U|+|W|)) chi_{U xor W}(a).*)
(*   La Observacion 16 es su instancia W = {l}.                          *)
(*                                                                      *)
(*   disjoint_characters_are_uncorrelated: si U y W son DISJUNTOS        *)
(*   (|U xor W| = |U|+|W|) la covarianza es EXACTAMENTE cero.            *)
(*                                                                      *)
(* POR QUE ESO ES EL MECANISMO. En la derivacion a mano de la            *)
(* Observacion 16 los terminos con l fuera de U llevan coeficiente       *)
(* rho^(|U|+1) - rho^(|U|+1) = 0 y los terminos con l dentro llevan      *)
(* rho^(|U|-1)(1-rho^2). Esa CANCELACION EXACTA es la razon de que       *)
(* aparezca la derivada discreta D_l y no la funcion entera: la          *)
(* covarianza con la coordenada l solo ve la parte del espectro que      *)
(* CONTIENE a l. El corolario de disjuncion es esa cancelacion, aislada  *)
(* y en general.                                                        *)
(*                                                                      *)
(* UNA HIPOTESIS QUE HUBO QUE AGREGAR, y que las numericas no atrapaban: *)
(* fwchi_xor pide length u = length w. Sin eso `xorl` trunca al mas      *)
(* corto y la identidad chi_{U xor W} = chi_U chi_W es FALSA. Las        *)
(* verificaciones numericas usaban subconjuntos de igual largo, asi que  *)
(* no lo veian; lo encontro Coq.                                        *)
(*                                                                      *)
(* ALCANCE, sin inflar. Esto NO cierra la Observacion 16 entera: su      *)
(* forma cerrada pide ademas la instancia del singleton W={l}, la        *)
(* normalizacion 1/sqrt n de las claves de cubo, y la suma sobre la      *)
(* expansion de la regla por linealidad. La fila pasa de cero a          *)
(* parcial: su MECANISMO esta demostrado, y en forma mas general.        *)
(*                                                                      *)
(* 4 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                            *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Coq.Lists.List.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.FourierWalshAtomosCoordenada.
Require Import Libertad.FourierWalshGeneralN.
Import ListNotations.
Open Scope R_scope.

Fixpoint xorl (u w : list bool) : list bool :=
  match u, w with
  | ul :: u', wl :: w' => xorb ul wl :: xorl u' w'
  | _, _ => []
  end.

Lemma fwchi_xor (a : list R) (u w : list bool) :
  Forall fwpm1 a -> length u = length w ->
  fwchi a (xorl u w) = fwchi a u * fwchi a w.
Proof.
  revert u w. induction a as [| al a IH]; intros u w Ha Hl.
  - destruct u as [| ul u]; destruct w as [| wl w]; simpl in *;
      try discriminate; ring.
  - assert (Hal : fwpm1 al) by (inversion Ha; assumption).
    assert (Ha' : Forall fwpm1 a) by (inversion Ha; assumption).
    destruct u as [| ul u]; destruct w as [| wl w]; simpl in Hl;
      try discriminate.
    + simpl. ring.
    + injection Hl as Hl. simpl. rewrite (IH u w Ha' Hl).
      unfold fwpm1 in Hal.
      destruct ul, wl; simpl; try ring;
        destruct Hal as [H1 | H1]; rewrite H1; ring.
Qed.

Lemma xorl_length (u w : list bool) :
  length u = length w -> length (xorl u w) = length u.
Proof.
  revert w. induction u as [| ul u IH]; intros w H; destruct w; simpl in *;
    try discriminate; [reflexivity |].
  injection H as H. rewrite (IH w H). reflexivity.
Qed.

(* the normalized attention expectation of a character *)
Definition fwE (t : R) (a : list R) (u : list bool) : R :=
  fwcubesum (fwgs t a u) / fwcubesum (fwgs t a (fwallfalse (length a))).

(* THE TWO-CHARACTER COVARIANCE LAW under the attention measure on cube keys. *)
Theorem covariance_of_two_characters (t : R) (a : list R) (u w : list bool) :
  Forall fwpm1 a -> length a = length u -> length a = length w ->
  fwE t a (xorl u w) - fwE t a u * fwE t a w
  = (mytanh t ^ (fwcountU (xorl u w))
     - mytanh t ^ (fwcountU u + fwcountU w)) * fwchi a (xorl u w).
Proof.
  intros Ha Hu Hw.
  assert (Hlw : length u = length w) by (rewrite <- Hu, <- Hw; reflexivity).
  assert (Hx : length a = length (xorl u w))
    by (rewrite (xorl_length u w Hlw); exact Hu).
  unfold fwE.
  rewrite (prop21i_general_n t a (xorl u w) Ha Hx).
  rewrite (prop21i_general_n t a u Ha Hu).
  rewrite (prop21i_general_n t a w Ha Hw).
  rewrite pow_add.
  rewrite (fwchi_xor a u w Ha Hlw).
  ring.
Qed.

(* THE CANCELLATION, which is the mechanism of Observacion 16: characters supported
   on DISJOINT coordinate sets are exactly uncorrelated under the attention measure.
   (Disjoint means |U xor W| = |U| + |W|.)  Observacion 16's "l not in U" case is the
   instance W = {l}: the covariance of the rule with coordinate l sees only the part
   of the spectrum that CONTAINS l -- i.e. the discrete derivative D_l. *)
Corollary disjoint_characters_are_uncorrelated
  (t : R) (a : list R) (u w : list bool) :
  Forall fwpm1 a -> length a = length u -> length a = length w ->
  fwcountU (xorl u w) = (fwcountU u + fwcountU w)%nat ->
  fwE t a (xorl u w) - fwE t a u * fwE t a w = 0.
Proof.
  intros Ha Hu Hw Hdisj.
  rewrite (covariance_of_two_characters t a u w Ha Hu Hw), Hdisj. ring.
Qed.
