(* ==================================================================== *)
(* DiscreteDerivativeFromCovariance.v                                   *)
(*                                                                      *)
(* OBSERVACION 16, POR CARACTER: por que aparece la derivada discreta.   *)
(*                                                                      *)
(* La Observacion 16 afirma que la covarianza que decide la estabilidad  *)
(* rapida, sobre claves de cubo, es                                      *)
(*     Cov_w(V,C)_l = ((1-rho^2)/sqrt n) (T_rho D_l V)(istar).           *)
(* Lo que este archivo prueba es su contenido POR CARACTER, con las dos  *)
(* mitades:                                                              *)
(*                                                                      *)
(*   l EN U      -> Cov = rho^|U menos l| (1 - rho^2) chi_{U menos l}    *)
(*   l NO en U   -> Cov = EXACTAMENTE cero                               *)
(*                                                                      *)
(* La segunda mitad es la que explica el enunciado: si la covarianza con *)
(* la coordenada l se anula en todo caracter que no contiene a l,        *)
(* entonces sobre la expansion de la regla sobrevive exactamente la      *)
(* parte que SI la contiene -- y esa parte es, por definicion, la        *)
(* derivada discreta D_l. La derivada no se postula: sale de una         *)
(* cancelacion.                                                          *)
(*                                                                      *)
(* Se apoya en CharacterCovarianceUnderAttention.v (la ley de covarianza *)
(* de dos caracteres) mas las dos relaciones de conteo que se prueban    *)
(* aca: xorear con {l} mueve |U| en exactamente uno, abajo si l esta en  *)
(* U y arriba si no.                                                    *)
(*                                                                      *)
(* ALCANCE, sin inflar. Para la forma cerrada COMPLETA de la             *)
(* Observacion 16 faltan dos piezas, ambas de ensamblaje y ninguna       *)
(* conceptual: (a) sumar por linealidad sobre la expansion presentada de *)
(* la regla, que convierte la suma de los caracteres con l dentro en     *)
(* (T_rho D_l phi)(istar); (b) el escalar 1/sqrt n de la normalizacion   *)
(* de las claves de cubo. La fila de la Observacion 16 sigue ◐, con ese  *)
(* resto nombrado.                                                       *)
(*                                                                      *)
(* 6 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                            *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Coq.Lists.List.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.FourierWalshAtomosCoordenada.
Require Import Libertad.FourierWalshGeneralN.
Require Import Libertad.CharacterCovarianceUnderAttention.
Import ListNotations.
Open Scope R_scope.

(* the indicator of the singleton {l} inside [n] *)
Fixpoint fwsingleton (n l : nat) : list bool :=
  match n with
  | O => []
  | S m => match l with
           | O => true :: fwallfalse m
           | S l' => false :: fwsingleton m l'
           end
  end.

Lemma fwcountU_allfalse (n : nat) : fwcountU (fwallfalse n) = 0%nat.
Proof. induction n as [| n IH]; simpl; [reflexivity | exact IH]. Qed.

Lemma fwsingleton_length (n l : nat) : length (fwsingleton n l) = n.
Proof.
  revert l. induction n as [| n IH]; intro l; simpl; [reflexivity |].
  destruct l; simpl; [rewrite fwallfalse_len | rewrite IH]; reflexivity.
Qed.

Lemma fwcountU_singleton (n l : nat) :
  (l < n)%nat -> fwcountU (fwsingleton n l) = 1%nat.
Proof.
  revert l. induction n as [| n IH]; intros l Hl; [lia |].
  destruct l; simpl.
  - rewrite fwcountU_allfalse. reflexivity.
  - apply IH. lia.
Qed.

(* xor with the all-false set is the identity *)
Lemma xorl_allfalse (u : list bool) :
  xorl u (fwallfalse (length u)) = u.
Proof.
  induction u as [| ul u IH]; simpl; [reflexivity |].
  rewrite IH. destruct ul; reflexivity.
Qed.

(* THE TWO COUNT RELATIONS: xoring with {l} moves the count by exactly one,
   down if l is in U and up if it is not. *)
Lemma fwcountU_xor_singleton_in (u : list bool) (l : nat) :
  (l < length u)%nat -> nth l u false = true ->
  (fwcountU (xorl u (fwsingleton (length u) l)) + 1)%nat = fwcountU u.
Proof.
  revert l. induction u as [| ul u IH]; intros l Hl Hn; simpl in *; [lia |].
  destruct l.
  - simpl in Hn. subst ul. simpl. rewrite xorl_allfalse. lia.
  - simpl in Hn. specialize (IH l). simpl in IH.
    assert (Hl' : (l < length u)%nat) by lia.
    destruct ul; simpl; rewrite <- (IH Hl' Hn); lia.
Qed.

Lemma fwcountU_xor_singleton_out (u : list bool) (l : nat) :
  (l < length u)%nat -> nth l u false = false ->
  fwcountU (xorl u (fwsingleton (length u) l)) = (fwcountU u + 1)%nat.
Proof.
  revert l. induction u as [| ul u IH]; intros l Hl Hn; simpl in *; [lia |].
  destruct l.
  - simpl in Hn. subst ul. simpl. rewrite xorl_allfalse. lia.
  - simpl in Hn. specialize (IH l). simpl in IH.
    assert (Hl' : (l < length u)%nat) by lia.
    destruct ul; simpl; rewrite (IH Hl' Hn); lia.
Qed.

(* OBSERVACION 16, per character: the covariance of chi_U with coordinate l is
   rho^|U\{l}| (1 - rho^2) chi_{U\{l}}  when l IS in U, and EXACTLY ZERO when it
   is not.  That is the statement "the covariance sees only the discrete
   derivative D_l", with the vanishing half proved rather than asserted. *)
Theorem obs16_per_character (t : R) (a : list R) (u : list bool) (l : nat) :
  Forall fwpm1 a -> length a = length u -> (l < length u)%nat ->
  let s := fwsingleton (length u) l in
  let cov := fwE t a (xorl u s) - fwE t a u * fwE t a s in
  (nth l u false = true ->
     cov = mytanh t ^ (fwcountU (xorl u s)) * (1 - mytanh t * mytanh t)
           * fwchi a (xorl u s))
  /\ (nth l u false = false -> cov = 0).
Proof.
  intros Ha Hu Hl s cov.
  assert (Hs : length a = length s)
    by (unfold s; rewrite fwsingleton_length; exact Hu).
  assert (Hcs : fwcountU s = 1%nat)
    by (unfold s; apply fwcountU_singleton; lia).
  assert (Hcov : cov = (mytanh t ^ (fwcountU (xorl u s))
                        - mytanh t ^ (fwcountU u + fwcountU s)) * fwchi a (xorl u s))
    by (unfold cov; apply covariance_of_two_characters; assumption).
  split; intro Hn.
  - rewrite Hcov, Hcs.
    assert (Hk : (fwcountU u = fwcountU (xorl u s) + 1)%nat).
    { unfold s. rewrite <- (fwcountU_xor_singleton_in u l Hl Hn). lia. }
    rewrite Hk.
    replace (fwcountU (xorl u s) + 1 + 1)%nat
      with (fwcountU (xorl u s) + 2)%nat by lia.
    rewrite pow_add. simpl. ring.
  - rewrite Hcov, Hcs.
    assert (Hk : fwcountU (xorl u s) = (fwcountU u + 1)%nat)
      by (unfold s; apply fwcountU_xor_singleton_out; assumption).
    rewrite Hk. ring.
Qed.
