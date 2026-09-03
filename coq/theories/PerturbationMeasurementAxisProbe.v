(**********************************************************************)
(* Principio (medicion por perturbacion, forma general), part (b):      *)
(* "medicion exacta, sondeo infinitesimal eje por eje" -- for l=1..p,    *)
(* lim_{Delta->0} (f(x0+Delta*e_l)-f(x0))/Delta gives exactly column l   *)
(* of Phi(x0); assembling the p columns gives Phi(x0) sin promediar.    *)
(*                                                                       *)
(* Direct generalization, one real variable to n, of                    *)
(* coq/theories/Pursuit.v's own scalar machinery (Definicion 4,          *)
(* Proposicion 1/2): a vector u:(nat->R)->(nat->R) is represented,       *)
(* same convention as BendixsonGeneralDim.v, as n+1 coordinate           *)
(* functions u_ k : (nat->R)->R. Restricting a coordinate function to    *)
(* a single axis through a point is nothing but an ordinary R->R         *)
(* function -- `along` below -- so the SAME derivable_pt_lim Pursuit.v    *)
(* already uses (Ranalysis1, no new library) applies directly, once per  *)
(* axis instead of once. No new differentiability primitive is built     *)
(* here; this is the "vector = finite family of scalar functions"        *)
(* convention already established by LyapunovQuadraticDerivative.v,      *)
(* applied to a family of INPUTS instead of a family of curve            *)
(* coordinates.                                                          *)
(*                                                                       *)
(* Content is intentionally thin: once Gamma's entries are taken to BE   *)
(* these per-axis limits (Hpartial -- the mechanized form of "u is C^1", *)
(* same import-not-rederive convention as Pursuit.v's own Hderiv), the   *)
(* "no promedio" claim is close to definitional. It is stated anyway,    *)
(* as the mechanized form of the paper's own claim, and because `along`  *)
(* and Gamma set up exactly the representation PerturbationMeasurementSegmentTFC.v *)
(* (part c, the vector TFC -- the substantive remaining content) needs.  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section PrincipioB.

Variable n : nat.

(* u, represented as its n+1 real-valued coordinate functions of a       *)
(* vector input (nat -> R), matching BendixsonGeneralDim.v's convention. *)
Variable u_ : nat -> (nat -> R) -> R.

(* the restriction of coordinate k to the line through v0 along axis l:  *)
(* a genuine R -> R function, nothing new needed to differentiate it.    *)
Definition along (k : nat) (v0 : nat -> R) (l : nat) (t : R) : R :=
  u_ k (fun i => if Nat.eq_dec i l then v0 i + t else v0 i).

(* Gamma(v0) := Du(v0), taken via its entries: Gamma v0 k l is exactly    *)
(* the axis-l derivative of coordinate k at v0 -- "u is C^1" mechanized   *)
(* through its consequence, matching Pursuit.v's Hderiv precedent.       *)
Variable Gamma : (nat -> R) -> nat -> nat -> R.
Hypothesis Hpartial :
  forall v0 k l, derivable_pt_lim (along k v0 l) 0 (Gamma v0 k l).

Theorem principio_b_axis_reconstruction (v0 : nat -> R) (k l : nat) :
  derivable_pt_lim (along k v0 l) 0 (Gamma v0 k l).
Proof. apply Hpartial. Qed.

(* the "sin promediar" content stated as a limit-of-difference-quotients *)
(* form (matching the Principio's own phrasing) rather than just         *)
(* restating Hpartial's derivable_pt_lim shape. *)
Theorem principio_b_no_averaging (v0 : nat -> R) (k l : nat) :
  forall eps : R, eps > 0 ->
  exists delta : R, delta > 0 /\
    forall h : R, h <> 0 -> Rabs h < delta ->
      Rabs ((along k v0 l h - along k v0 l 0) / h - Gamma v0 k l) < eps.
Proof.
  intros eps Heps.
  destruct (Hpartial v0 k l eps Heps) as [delta Hdelta].
  exists delta. split; [exact (cond_pos delta) |].
  intros h Hh0 Hhd.
  pose proof (Hdelta h Hh0 Hhd) as H.
  replace (0 + h) with h in H by ring.
  exact H.
Qed.

End PrincipioB.
