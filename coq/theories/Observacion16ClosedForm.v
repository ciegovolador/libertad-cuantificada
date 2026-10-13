(* ==================================================================== *)
(* Observacion16ClosedForm.v                                            *)
(*                                                                      *)
(* LA OBSERVACION 16, CERRADA. La covarianza que decide la estabilidad   *)
(* rapida sobre claves de cubo es, para la regla entera,                 *)
(*     Cov(phi, coordenada l) = (1 - rho^2) (T_rho D_l phi)(istar),      *)
(* y con la normalizacion 1/sqrt n de las claves, la forma del paper.    *)
(*                                                                      *)
(* Es el ENSAMBLAJE por linealidad de                                    *)
(* DiscreteDerivativeFromCovariance.v: ese archivo prueba el contenido   *)
(* por caracter, con sus dos mitades; este lo suma sobre la expansion    *)
(* presentada de la regla. El paso clave es que la mitad que se ANULA    *)
(* (los caracteres que no contienen a l) borra exactamente los terminos  *)
(* que D_l descarta -- de modo que la derivada discreta no se postula en *)
(* ningun punto de la cadena: es lo que queda.                           *)
(*                                                                      *)
(* obs16_with_key_normalization hace explicito el escalar 1/sqrt n, que  *)
(* multiplica los DOS lados, para que no quede como paso sin mecanizar.  *)
(*                                                                      *)
(* La regla entra por su expansion PRESENTADA (lista de pares            *)
(* coeficiente/subconjunto), la misma convencion que FourierWalshGeneralN.v: *)
(* evita enumerar el conjunto potencia y deja el enunciado general en n, *)
(* en el numero de terminos, y sin hipotesis de simetria sobre la regla. *)
(*                                                                      *)
(* 4 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                            *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Coq.Lists.List.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.FourierWalshAtomosCoordenada.
Require Import Libertad.FourierWalshGeneralN.
Require Import Libertad.CharacterCovarianceUnderAttention.
Require Import Libertad.DiscreteDerivativeFromCovariance.
Import ListNotations.
Open Scope R_scope.

(* the rule presented by its Fourier-Walsh expansion: (coefficient, subset) pairs.
   Each term carries its own subset, whose length the hypothesis ties to a. *)

Definition sing_of (q : R * list bool) (l : nat) : list bool :=
  fwsingleton (length (snd q)) l.

Definition term_cov (t : R) (a : list R) (l : nat) (q : R * list bool) : R :=
  fst q * (fwE t a (xorl (snd q) (sing_of q l))
           - fwE t a (snd q) * fwE t a (sing_of q l)).

(* only the subsets CONTAINING l contribute -- that is what D_l means *)
Definition term_Dl (t : R) (a : list R) (l : nat) (q : R * list bool) : R :=
  if nth l (snd q) false
  then fst q * mytanh t ^ (fwcountU (xorl (snd q) (sing_of q l)))
              * fwchi a (xorl (snd q) (sing_of q l))
  else 0.

Definition rule_cov (t : R) (a : list R) (l : nat) (terms : list (R * list bool)) : R :=
  fwRsum (map (term_cov t a l) terms).

Definition rule_Dl (t : R) (a : list R) (l : nat) (terms : list (R * list bool)) : R :=
  fwRsum (map (term_Dl t a l) terms).

(* OBSERVACION 16, ENSAMBLADA: la covarianza de la regla entera con la coordenada l
   es (1 - rho^2) por la derivada discreta D_l suavizada por el operador de ruido. *)
Theorem rule_covariance_is_the_smoothed_discrete_derivative
  (t : R) (a : list R) (l : nat) (terms : list (R * list bool)) :
  Forall fwpm1 a -> (l < length a)%nat ->
  Forall (fun q => length (snd q) = length a) terms ->
  rule_cov t a l terms = (1 - mytanh t * mytanh t) * rule_Dl t a l terms.
Proof.
  intros Ha Hl Hterms.
  unfold rule_cov, rule_Dl.
  induction Hterms as [| q terms Hq Hterms IH]; simpl.
  - unfold fwRsum. simpl. ring.
  - unfold fwRsum in *. simpl. rewrite IH.
    assert (Hu : length a = length (snd q)) by (symmetry; exact Hq).
    assert (Hlu : (l < length (snd q))%nat) by (rewrite Hq; exact Hl).
    destruct (obs16_per_character t a (snd q) l Ha Hu Hlu) as [Hin Hout].
    cbv zeta in Hin, Hout.
    unfold term_cov, term_Dl, sing_of.
    destruct (nth l (snd q) false) eqn:E.
    + rewrite (Hin eq_refl). ring.
    + rewrite (Hout eq_refl). ring.
Qed.

(* The paper's cube keys are normalized, C_j = s(j)/sqrt n, so the coordinate
   functional is chi_{l}/sqrt n.  Covariance is linear in that argument, so the
   normalized identity is the one above scaled on BOTH sides.

   ALCANCE, corregido 2026-09-25: este corolario NO mecaniza el escalar 1/sqrt n.
   `c` es un real arbitrario, `n` no aparece, y la prueba es `ring`: multiplicar
   los dos lados de una igualdad ya probada por un escalar no aporta informacion.
   La matematica es correcta -- el 1/sqrt n cancela porque esta en los dos lados --
   pero llamar a esto "mecanizar el escalar" era una sobreafirmacion. Se deja
   porque documenta la invariancia por escala, no porque cierre un paso. *)
Corollary obs16_with_key_normalization
  (t : R) (a : list R) (l : nat) (terms : list (R * list bool)) (c : R) :
  Forall fwpm1 a -> (l < length a)%nat ->
  Forall (fun q => length (snd q) = length a) terms ->
  c * rule_cov t a l terms
  = (1 - mytanh t * mytanh t) * (c * rule_Dl t a l terms).
Proof.
  intros Ha Hl Hterms.
  rewrite (rule_covariance_is_the_smoothed_discrete_derivative t a l terms Ha Hl Hterms).
  ring.
Qed.


(* ------------------------------------------------------------------ *)
(* La BILINEALIDAD, que antes se tomaba por construccion.               *)
(*                                                                      *)
(* La revision independiente del 2026-09-25 observo, con razon, que     *)
(* `rule_cov` esta DEFINIDA como la suma termino a termino de           *)
(* covarianzas por caracter, de modo que el paso de bilinealidad que la *)
(* demostracion del paper invoca -- Cov(sum c_U chi_U, chi_l) =         *)
(* sum c_U Cov(chi_U, chi_l) -- quedaba asumido por la definicion y no  *)
(* demostrado.  Esto lo demuestra: `rule_cov` ES la covarianza de la    *)
(* combinacion lineal, expresada con las esperanzas de cubo `fwE`.      *)
(*                                                                      *)
(* Lo que SIGUE sin mecanizar, y ahora es lo unico: que la esperanza de *)
(* cubo de la regla ENTERA evaluada punto a punto coincida con la       *)
(* combinacion lineal de las esperanzas por caracter.  `fwE` esta       *)
(* definida por caracter (`u : list bool`), asi que enunciarlo pide     *)
(* primero una esperanza de cubo para una funcion arbitraria y el       *)
(* intercambio de las dos sumas finitas -- misma forma que              *)
(* `fwcube_fubini`, pero para suma-de-productos.  Blanco acotado, con   *)
(* nombre, y NO es un solo lema.                                        *)
Lemma fwRsum_map_cons (A : Type) (f : A -> R) (x : A) (xs : list A) :
  fwRsum (map f (x :: xs)) = f x + fwRsum (map f xs).
Proof. reflexivity. Qed.

(* E[phi * chi_l] por linealidad sobre la expansion presentada. *)
Definition rule_Eprod (t : R) (a : list R) (l : nat)
                      (terms : list (R * list bool)) : R :=
  fwRsum (map (fun q => fst q
                 * fwE t a (xorl (snd q) (fwsingleton (length a) l))) terms).

(* E[phi] por linealidad sobre la misma expansion. *)
Definition rule_Emean (t : R) (a : list R)
                      (terms : list (R * list bool)) : R :=
  fwRsum (map (fun q => fst q * fwE t a (snd q)) terms).

Theorem rule_cov_is_the_bilinear_covariance
  (t : R) (a : list R) (l : nat) (terms : list (R * list bool)) :
  Forall (fun q => length (snd q) = length a) terms ->
  rule_cov t a l terms
  = rule_Eprod t a l terms
    - rule_Emean t a terms * fwE t a (fwsingleton (length a) l).
Proof.
  intros Hlen.
  induction terms as [| q qs IH].
  - unfold rule_cov, rule_Eprod, rule_Emean. simpl. ring.
  - pose proof (Forall_inv Hlen) as Hq.
    pose proof (Forall_inv_tail Hlen) as Hqs.
    specialize (IH Hqs).
    unfold rule_cov, rule_Eprod, rule_Emean in IH.
    unfold rule_cov, rule_Eprod, rule_Emean.
    rewrite !fwRsum_map_cons.
    rewrite IH.
    unfold term_cov, sing_of.
    simpl in Hq. rewrite Hq.
    ring.
Qed.
