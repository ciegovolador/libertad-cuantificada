(*
 * Pursuit & Coupling
 * Corresponds to Section 3 of the paper (Definicion 3-4, Observacion 2,
 * Proposicion 2).
 *
 * Modeling simplification: the paper's u(.) is C^1 only on a neighborhood
 * of the operating point; here u is taken derivable everywhere, which is
 * all Observacion 2 and Proposicion 2 actually use.
 *)

Require Import Reals Lra.
Open Scope R_scope.

Section Pursuit.

Variable u : R -> R.
Variable u' : R -> R.
Hypothesis Hderiv : forall x, derivable_pt_lim u x (u' x).

(* --- Definicion 3: curva de reaccion y acoplamiento --- *)

Definition closure_rate (v : R) : R := v - u v.
Definition coupling (v : R) : R := u' v.

(* --- Definicion 4: libertad-de-meta --- *)

Definition margin (v : R) : R := 1 - coupling v.

(* --- Observacion 2: no identificabilidad a esfuerzo constante --- *)

Theorem non_identifiability (v0 g : R) :
  exists utilde : R -> R,
    utilde v0 = u v0 /\
    (forall v, utilde v = u v0 + g * (v - v0)) /\
    derivable_pt_lim utilde v0 g.
Proof.
  exists (fun v => u v0 + g * (v - v0)).
  split; [| split].
  - lra.
  - intro v. reflexivity.
  - assert (H : derivable_pt_lim (fun v => u v0 + g * (v - v0)) v0
                  (0 + g * (1 - 0))).
    { apply derivable_pt_lim_plus.
      - apply derivable_pt_lim_const.
      - apply derivable_pt_lim_scal.
        apply derivable_pt_lim_minus.
        + apply derivable_pt_lim_id.
        + apply derivable_pt_lim_const. }
    replace (0 + g * (1 - 0)) with g in H by ring.
    exact H.
Qed.

(* --- Proposicion 2: el test de dos niveles --- *)

Theorem two_level_estimator (v1 v2 : R) (Hv : v1 < v2) :
  exists xi : R,
    v1 < xi < v2 /\ coupling xi = (u v2 - u v1) / (v2 - v1).
Proof.
  assert (Hne : v2 - v1 <> 0) by (intro Hz; lra).
  pose (pr := fun x => exist (fun l => derivable_pt_lim u x l) (u' x) (Hderiv x)
              : derivable_pt u x).
  destruct (MVT_cor1 u v1 v2 pr Hv) as [xi [Heq Hxi]].
  exists xi. split.
  - exact Hxi.
  - unfold coupling.
    assert (Hd : derive_pt u xi (pr xi) = u' xi)
      by (apply derive_pt_eq; apply Hderiv).
    rewrite <- Hd, Heq.
    field.
    exact Hne.
Qed.

End Pursuit.
