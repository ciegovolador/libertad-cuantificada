(**********************************************************************)
(* MyopicNashFirstOrder.v  (2026-10-25)                               *)
(*                                                                    *)
(* Definicion 8 and Proposicion 6 (primer orden: necesario, no      *)
(* suficiente).  definicion8_stationary, definicion8_myopic_local_ *)
(* nash: Definicion 8 as Coq definitions; a myopic local Nash point *)
(* minimizes each player's objective with the fast state frozen at  *)
(* its equilibrium.  proposicion6_i_def8: (i) in those terms.        *)
(*   (i)  proposicion6_i: in any dimension, every partial derivative  *)
(*        vanishes there (Fermat on each axis).                       *)
(*   (ii) proposicion6_ii_saddle: the converse fails, a saddle is     *)
(*        stationary and not a local minimum;                         *)
(*        proposicion6_ii_second_order: for a scalar rule, f'(0) = 0  *)
(*        and f'' > 0 near 0 give a STRICT local minimum.  The        *)
(*        general-dimension Hessian version needs multivariate        *)
(*        Taylor, not available in Coq.Reals; not here.               *)
(*   (iii) proposicion6_iii: with x*(theta) = theta and              *)
(*        F = (x-1)^2/2 + theta^2/2 the myopic gradient is 0 at 0 and *)
(*        the reduced objective's derivative is -1: the missing term  *)
(*        is (d x*/d theta) dF/dx.                                    *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra Lia FunctionalExtensionality.
Open Scope R_scope.

(* the coordinate vector e_k, kept local so this file imports no other Libertad module *)
Definition p6_delta (k i : nat) : R := if Nat.eq_dec i k then 1 else 0.

(* ---------- Proposicion 6 (i): every myopic local Nash point is stationary ---------- *)

(* Fermat on a line: a local minimum where the derivative exists has derivative 0 *)
Lemma p6_fermat (g : R -> R) (l rr : R) :
  0 < rr -> (forall s, - rr < s < rr -> g 0 <= g s) -> derivable_pt_lim g 0 l -> l = 0.
Proof.
  intros Hrr Hmin Hd.
  assert (pr : derivable_pt g 0) by (exists l; exact Hd).
  rewrite <- (derive_pt_eq_0 g 0 l pr Hd).
  apply (deriv_minimum g (- rr) rr 0 pr); [lra | lra |].
  intros x Hx1 Hx2. apply Hmin. lra.
Qed.

Section Proposicion6i.

(* one player: rule theta_X in R^(d+1), objective with the fast state frozen at its equilibrium *)
Variables (d : nat) (Fobj : (nat -> R) -> R) (th : nat -> R) (grad : nat -> R).

(* grad k is the partial derivative along axis k *)
Hypothesis Hgrad : forall k, (k <= d)%nat ->
  derivable_pt_lim (fun s => Fobj (fun i => th i + s * p6_delta k i)) 0 (grad k).

(* th is a local minimum of the frozen objective: Definicion 8's myopic local Nash *)
Hypothesis Hmin : exists rr, 0 < rr /\
  forall theta, (forall i, (i <= d)%nat -> Rabs (theta i - th i) < rr) -> Fobj th <= Fobj theta.

Theorem proposicion6_i : forall k, (k <= d)%nat -> grad k = 0.
Proof.
  intros k Hk. destruct Hmin as [rr [Hrr Hm]].
  apply (p6_fermat (fun s => Fobj (fun i => th i + s * p6_delta k i)) (grad k) rr Hrr); [| exact (Hgrad k Hk)].
  intros s Hs.
  replace (fun i => th i + 0 * p6_delta k i) with th by (apply functional_extensionality; intro i; ring).
  apply Hm. intros i Hi. replace (th i + s * p6_delta k i - th i) with (s * p6_delta k i) by ring.
  unfold p6_delta. destruct (Nat.eq_dec i k); rewrite ?Rmult_1_r, ?Rmult_0_r, ?Rabs_R0; [apply Rabs_def1; lra | lra].
Qed.

End Proposicion6i.

(* ---------- Definicion 8, as Coq definitions ---------- *)

(* stationary: every partial derivative of the frozen objective vanishes *)
Definition definicion8_stationary (d : nat) (grad : nat -> R) : Prop := forall k, (k <= d)%nat -> grad k = 0.

(* myopic local Nash: th minimizes the objective with the fast state frozen, on a box around it *)
Definition definicion8_myopic_local_nash (d : nat) (Fobj : (nat -> R) -> R) (th : nat -> R) : Prop :=
  exists rr, 0 < rr /\
  forall theta, (forall i, (i <= d)%nat -> Rabs (theta i - th i) < rr) -> Fobj th <= Fobj theta.

(* Proposicion 6(i) in Definicion 8's terms, for each player *)
Corollary proposicion6_i_def8 (d : nat) (Fobj : (nat -> R) -> R) (th grad : nat -> R) :
  (forall k, (k <= d)%nat -> derivable_pt_lim (fun s => Fobj (fun i => th i + s * p6_delta k i)) 0 (grad k)) ->
  definicion8_myopic_local_nash d Fobj th -> definicion8_stationary d grad.
Proof. intros Hg Hm k Hk. exact (proposicion6_i d Fobj th grad Hg Hm k Hk). Qed.

(* ---------- (ii): the converse fails; second order is sufficient for scalar rules ---------- *)

Definition p6_saddle (theta : nat -> R) : R := theta 0%nat * theta 0%nat - theta 1%nat * theta 1%nat.

Lemma p6_saddle_line (k : nat) (s : R) :
  p6_saddle (fun i => 0 + s * p6_delta k i) =
  (if Nat.eq_dec 0 k then s * s else 0) - (if Nat.eq_dec 1 k then s * s else 0).
Proof. unfold p6_saddle, p6_delta. destruct (Nat.eq_dec 0 k), (Nat.eq_dec 1 k); ring. Qed.

(* the saddle is stationary at 0 (both partials vanish) and is not a local minimum there *)
Theorem proposicion6_ii_saddle :
  (forall k, derivable_pt_lim (fun s => p6_saddle (fun i => 0 + s * p6_delta k i)) 0 0) /\
  ~ (exists rr, 0 < rr /\ forall theta, (forall i, (i <= 1)%nat -> Rabs (theta i - 0) < rr) ->
       p6_saddle (fun _ => 0) <= p6_saddle theta).
Proof.
  split.
  - intro k.
    replace (fun s => p6_saddle (fun i => 0 + s * p6_delta k i))
      with (fun s => (if Nat.eq_dec 0 k then 1 else 0) * (s * s) - (if Nat.eq_dec 1 k then 1 else 0) * (s * s))
      by (apply functional_extensionality; intro s; rewrite p6_saddle_line;
          destruct (Nat.eq_dec 0 k), (Nat.eq_dec 1 k); ring).
    assert (Hsq : derivable_pt_lim (fun s => s * s) 0 0).
    { pose proof (derivable_pt_lim_mult (fun s => s) (fun s => s) 0 1 1 (derivable_pt_lim_id 0) (derivable_pt_lim_id 0)) as H.
      unfold mult_fct in H. cbv beta in H. replace (1 * 0 + 0 * 1) with 0 in H by ring. exact H. }
    pose proof (derivable_pt_lim_minus _ _ 0 _ _
                  (derivable_pt_lim_scal (fun s => s * s) (if Nat.eq_dec 0 k then 1 else 0) 0 0 Hsq)
                  (derivable_pt_lim_scal (fun s => s * s) (if Nat.eq_dec 1 k then 1 else 0) 0 0 Hsq)) as H.
    replace ((if Nat.eq_dec 0 k then 1 else 0) * 0 - (if Nat.eq_dec 1 k then 1 else 0) * 0) with 0 in H by ring.
    exact H.
  - intros [rr [Hrr H]].
    specialize (H (fun i => if Nat.eq_dec i 1 then rr / 2 else 0)).
    unfold p6_saddle in H. simpl in H.
    assert (Hne : p6_saddle (fun _ => 0) <= 0 * 0 - rr / 2 * (rr / 2)).
    { apply H. intros i Hi. destruct (Nat.eq_dec i 1); rewrite Rminus_0_r.
      - rewrite Rabs_pos_eq; lra.
      - rewrite Rabs_R0. lra. }
    unfold p6_saddle in Hne. assert (0 < rr / 2 * (rr / 2)) by (apply Rmult_lt_0_compat; lra). lra.
Qed.

(* scalar rules: f'(0) = 0 and f'' > 0 near 0 give a STRICT local minimum *)
Theorem proposicion6_ii_second_order (f f1 f2 : R -> R) (r : R) :
  0 < r ->
  (forall s, - r < s < r -> derivable_pt_lim f s (f1 s)) ->
  (forall s, - r < s < r -> derivable_pt_lim f1 s (f2 s)) ->
  f1 0 = 0 -> 0 < f2 0 -> continuity_pt f2 0 ->
  exists rho, 0 < rho /\ forall s, 0 < Rabs s < rho -> f 0 < f s.
Proof.
  intros Hr Hf Hf1 H10 H20 Hcont2.
  destruct (Hcont2 (f2 0) H20) as [alp [Halp Hcont]].
  set (rho := Rmin alp r).
  assert (Hrho : 0 < rho) by (apply Rmin_pos; lra).
  assert (Hra : rho <= alp) by apply Rmin_l. assert (Hrr : rho <= r) by apply Rmin_r.
  (* f2 > 0 on (-rho, rho) *)
  assert (Hpos : forall u, Rabs u < rho -> 0 < f2 u).
  { intros u Hu. destruct (Req_dec u 0) as [-> | Hu0]; [exact H20 |].
    assert (Hd : R_dist (f2 u) (f2 0) < f2 0).
    { apply Hcont. split; [split; [exact I | auto] | simpl; unfold R_dist; rewrite Rminus_0_r; lra]. }
    unfold R_dist in Hd. apply Rabs_def2 in Hd. lra. }
  (* the sign of f1: negative left of 0, positive right *)
  assert (Hsign : forall u, 0 < Rabs u < rho -> 0 < f1 u * u).
  { intros u [Hu0 Hu].
    destruct (Rlt_le_dec 0 u) as [Hp | Hn].
    - rewrite Rabs_pos_eq in Hu by lra.
      destruct (MVT_cor2 f1 f2 0 u Hp) as [c [Hc1 Hc2]].
      + intros c Hc. apply Hf1. lra.
      + rewrite H10, Rminus_0_r, Rminus_0_r in Hc1.
        assert (0 < f2 c) by (apply Hpos; rewrite Rabs_pos_eq; lra).
        assert (0 < f1 u) by (rewrite Hc1; apply Rmult_lt_0_compat; lra). nra.
    - assert (Hun : u < 0) by (destruct (Req_dec u 0) as [E | E]; [rewrite E, Rabs_R0 in Hu0; lra | lra]).
      rewrite Rabs_left in Hu by exact Hun.
      destruct (MVT_cor2 f1 f2 u 0 Hun) as [c [Hc1 Hc2]].
      + intros c Hc. apply Hf1. lra.
      + rewrite H10 in Hc1.
        assert (0 < f2 c) by (apply Hpos; rewrite Rabs_left by lra; lra).
        assert (f1 u < 0) by nra. nra. }
  exists rho. split; [exact Hrho |]. intros s [Hs0 Hs].
  destruct (Rlt_le_dec 0 s) as [Hp | Hn].
  - rewrite Rabs_pos_eq in Hs by lra.
    destruct (MVT_cor2 f f1 0 s Hp) as [c [Hc1 Hc2]]; [intros c Hc; apply Hf; lra |].
    assert (0 < f1 c * c) by (apply Hsign; rewrite Rabs_pos_eq; lra).
    assert (0 < f1 c) by nra. assert (0 < f1 c * (s - 0)) by (apply Rmult_lt_0_compat; lra). lra.
  - assert (Hsn : s < 0) by (destruct (Req_dec s 0) as [E | E]; [rewrite E, Rabs_R0 in Hs0; lra | lra]).
    rewrite Rabs_left in Hs by exact Hsn.
    destruct (MVT_cor2 f f1 s 0 Hsn) as [c [Hc1 Hc2]]; [intros c Hc; apply Hf; lra |].
    assert (0 < f1 c * c) by (apply Hsign; rewrite Rabs_left by lra; lra).
    assert (f1 c < 0) by nra. assert (0 < 0 - s) by lra.
    assert (f1 c * (0 - s) < 0) by nra.
    lra.
Qed.


(* ---------- (iii): stationary for the flow is not stationary for the reduced objective ---------- *)

(* fast layer x*(theta) = theta, objective F(x; theta) = (x - 1)^2/2 + theta^2/2.  The myopic
   gradient (state frozen) is theta, zero at theta = 0; the reduced objective
   Fbar(theta) = F(x*(theta); theta) has derivative -1 there: the term
   (d x*/d theta) * dF/dx = 1 * (0 - 1) that the myopic algorithm does not compute *)
Definition p6_F (x theta : R) : R := (x - 1) * (x - 1) / 2 + theta * theta / 2.
Definition p6_xstar (theta : R) : R := theta.

Lemma p6_sq_half (c t : R) : derivable_pt_lim (fun s => (s - c) * (s - c) / 2) t (t - c).
Proof.
  assert (Hl : derivable_pt_lim (fun s => s - c) t 1).
  { pose proof (derivable_pt_lim_minus (fun s => s) (fun _ => c) t 1 0 (derivable_pt_lim_id t) (derivable_pt_lim_const c t)) as H.
    replace (1 - 0) with 1 in H by ring. exact H. }
  pose proof (derivable_pt_lim_mult _ _ t 1 1 Hl Hl) as Hm.
  pose proof (derivable_pt_lim_scal _ (/ 2) t _ Hm) as Hs.
  unfold mult_real_fct, mult_fct in Hs.
  replace (fun s => (s - c) * (s - c) / 2) with (fun s => / 2 * ((s - c) * (s - c)))
    by (apply functional_extensionality; intro s; unfold Rdiv; ring).
  replace (t - c) with (/ 2 * (1 * (t - c) + (t - c) * 1)) by field. exact Hs.
Qed.

Theorem proposicion6_iii :
  derivable_pt_lim (fun theta => p6_F (p6_xstar 0) theta) 0 0 /\
  derivable_pt_lim (fun theta => p6_F (p6_xstar theta) theta) 0 (-1).
Proof.
  split.
  - unfold p6_F, p6_xstar.
    pose proof (derivable_pt_lim_plus (fun _ => (0 - 1) * (0 - 1) / 2) (fun s => (s - 0) * (s - 0) / 2) 0 0 (0 - 0)
                  (derivable_pt_lim_const _ 0) (p6_sq_half 0 0)) as H.
    unfold plus_fct in H. replace (0 + (0 - 0)) with 0 in H by ring.
    replace (fun theta => (0 - 1) * (0 - 1) / 2 + theta * theta / 2)
      with (fun theta => (0 - 1) * (0 - 1) / 2 + (theta - 0) * (theta - 0) / 2)
      by (apply functional_extensionality; intro s; unfold Rdiv; ring).
    exact H.
  - unfold p6_F, p6_xstar.
    pose proof (derivable_pt_lim_plus _ _ 0 _ _ (p6_sq_half 1 0) (p6_sq_half 0 0)) as H.
    unfold plus_fct in H. replace (0 - 1 + (0 - 0)) with (-1) in H by ring.
    replace (fun theta => (theta - 1) * (theta - 1) / 2 + theta * theta / 2)
      with (fun theta => (theta - 1) * (theta - 1) / 2 + (theta - 0) * (theta - 0) / 2)
      by (apply functional_extensionality; intro s; unfold Rdiv; ring).
    exact H.
Qed.
