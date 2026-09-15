(**********************************************************************)
(* SymmetricExpansionIsInstability.v                                  *)
(*                                                                    *)
(* An expanding direction of a SELF-ADJOINT linear map grows           *)
(* exponentially under iteration -- no spectral theorem needed        *)
(* (2026-09-11, night).  Closes the one gap the symmetry-breaking     *)
(* files left open: SharedRepertoireSymmetryBreaking.v produces a      *)
(* direction v with |J v| > |v| for the (symmetric) transverse         *)
(* linearization J = I - eta T; this file shows |J^k v| >= r^k |v|     *)
(* with r = |J v|^2 / |v|^2 > 1, so the linearized game leaves every   *)
(* neighbourhood of the shared identity along v.                       *)
(*                                                                    *)
(* The argument is LOG-CONVEXITY of k -> |J^k v| for symmetric J:      *)
(*     |J a|^2 = <J^2 a, a> <= |J^2 a| |a|         (adjointness + CS)   *)
(* so with a = J^k v:  |J^{k+1} v|^2 <= |J^{k+2} v| |J^k v|, i.e. the   *)
(* ratio |J^{k+1} v| / |J^k v| is nondecreasing; it starts at            *)
(* |J v| / |v| > 1 (nsq form: ratio of squares r > 1).                  *)
(* What remains outside: that linearized exponential growth is          *)
(* nonlinear instability (the standard unstable-manifold argument).     *)
(* Coq.Reals + BendixsonGeneralDim's dotp/nsq/mv/cauchy_schwarz.        *)
(**********************************************************************)

Require Import Reals Lra Lia ZArith.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section Growth.

Variable n : nat.
(* the linear map as an OPERATOR on vectors, self-adjoint for dotp: this covers
   any symmetric matrix (mv n J with J symmetric) and the transverse step
   operator of SharedRepertoireSymmetryBreaking.v, which is not written as a
   matrix *)
Variable A : (nat -> R) -> (nat -> R).
Hypothesis A_adjoint : forall u w, dotp n (A u) w = dotp n u (A w).

Fixpoint powJ (k : nat) (v : nat -> R) : nat -> R :=
  match k with
  | O => v
  | S k' => A (powJ k' v)
  end.

(* |A a|^2 = <A^2 a, a> *)
Lemma nsq_J_as_form (a : nat -> R) :
  nsq n (A a) = dotp n (A (A a)) a.
Proof. unfold nsq. symmetry. apply A_adjoint. Qed.

(* log-convexity: |A a|^4 <= |A^2 a|^2 |a|^2 *)
Lemma log_convex_step (a : nat -> R) :
  nsq n (A a) * nsq n (A a) <= nsq n (A (A a)) * nsq n a.
Proof.
  rewrite nsq_J_as_form. apply cauchy_schwarz.
Qed.

Variable v : nat -> R.
Hypothesis v_nonzero : 0 < nsq n v.
Definition ratio : R := nsq n (A v) / nsq n v.
Hypothesis expanding : nsq n v < nsq n (A v).

Lemma ratio_gt_one : 1 < ratio.
Proof.
  unfold ratio. apply Rmult_lt_reg_r with (nsq n v); [exact v_nonzero |].
  unfold Rdiv. rewrite Rmult_assoc, Rinv_l; lra.
Qed.

(* the joint induction: |J^k v|^2 >= r^k |v|^2  and  |J^{k+1} v|^2 >= r |J^k v|^2 *)
Lemma growth_joint (k : nat) :
  ratio ^ k * nsq n v <= nsq n (powJ k v)
  /\ ratio * nsq n (powJ k v) <= nsq n (powJ (S k) v).
Proof.
  induction k as [| k [IH1 IH2]].
  - simpl. split.
    + lra.
    + unfold ratio. right. field. lra.
  - assert (Hr := ratio_gt_one).
    assert (Hpos : 0 < nsq n (powJ k v)).
    { apply Rlt_le_trans with (ratio ^ k * nsq n v); [| exact IH1].
      apply Rmult_lt_0_compat; [apply pow_lt; lra | exact v_nonzero]. }
    split.
    + (* r^{k+1} |v|^2 = r (r^k |v|^2) <= r |J^k v|^2 <= |J^{k+1} v|^2 *)
      simpl. apply Rle_trans with (ratio * nsq n (powJ k v)); [| exact IH2].
      rewrite Rmult_assoc. apply Rmult_le_compat_l; [lra | exact IH1].
    + (* C A >= B^2 >= B r A  =>  C >= r B *)
      assert (Hlc := log_convex_step (powJ k v)).
      change (A (powJ k v)) with (powJ (S k) v) in Hlc.
      change (A (powJ (S k) v)) with (powJ (S (S k)) v) in Hlc.
      set (Pa := nsq n (powJ k v)) in *. set (Pb := nsq n (powJ (S k) v)) in *.
      set (Pc := nsq n (powJ (S (S k)) v)) in *.
      assert (HB : 0 <= Pb) by apply nsq_nonneg.
      apply Rmult_le_reg_l with Pa; [exact Hpos |].
      (* Pa (r Pb) <= Pb (r Pa) <= Pb Pb <= Pc Pa *)
      apply Rle_trans with (Pb * Pb); [| lra].
      replace (Pa * (ratio * Pb)) with (Pb * (ratio * Pa)) by ring.
      apply Rmult_le_compat_l; [exact HB | exact IH2].
Qed.

(* THE THEOREM: exponential growth along the expanding direction *)
Theorem symmetric_expansion_grows_exponentially (k : nat) :
  ratio ^ k * nsq n v <= nsq n (powJ k v).
Proof. exact (proj1 (growth_joint k)). Qed.

(* and the ratio really exceeds 1, so the bound is unbounded in k *)
Theorem expansion_is_unbounded :
  forall M : R, exists k : nat, M < nsq n (powJ k v).
Proof.
  intro M.
  assert (Hr := ratio_gt_one).
  (* ratio^k grows without bound: ratio^k >= 1 + k (ratio - 1) (Bernoulli) *)
  assert (Hbern : forall k, 1 + INR k * (ratio - 1) <= ratio ^ k).
  { induction k as [| k IH].
    - simpl. lra.
    - rewrite S_INR. simpl.
      assert (Hk : 0 <= INR k) by apply pos_INR.
      assert (H1 : ratio * (1 + INR k * (ratio - 1)) <= ratio * ratio ^ k)
        by (apply Rmult_le_compat_l; lra).
      assert (H2 : 0 <= (ratio - 1) * (INR k * (ratio - 1))) by (apply Rmult_le_pos; nra).
      nra. }
  (* choose k with 1 + k (r - 1) > M / |v|^2 *)
  destruct (archimed (M / nsq n v / (ratio - 1))) as [Hup _].
  set (z := up (M / nsq n v / (ratio - 1))) in *.
  destruct (Z_lt_le_dec z 0%Z) as [Hneg | Hnn].
  - exists 0%nat. simpl.
    (* M / |v|^2 / (r-1) < z < 0  =>  M < 0 < |v|^2 *)
    assert (Hz : IZR z < 0) by (apply IZR_lt in Hneg; exact Hneg).
    assert (H1 : M / nsq n v / (ratio - 1) < 0) by lra.
    assert (H2 : M < 0).
    { unfold Rdiv in H1.
      assert (Hi1 : 0 < / nsq n v) by (apply Rinv_0_lt_compat; exact v_nonzero).
      assert (Hi2 : 0 < / (ratio - 1)) by (apply Rinv_0_lt_compat; lra).
      destruct (Rlt_or_le M 0) as [HM | HM]; [exact HM |].
      exfalso. assert (Hge : 0 <= M * / nsq n v * / (ratio - 1)) by (repeat apply Rmult_le_pos; lra).
      lra. }
    lra.
  - exists (Z.to_nat z).
    assert (Hk : INR (Z.to_nat z) = IZR z) by (rewrite INR_IZR_INZ, Z2Nat.id; [reflexivity | exact Hnn]).
    apply Rlt_le_trans with (ratio ^ Z.to_nat z * nsq n v); [| apply symmetric_expansion_grows_exponentially].
    apply Rlt_le_trans with ((1 + INR (Z.to_nat z) * (ratio - 1)) * nsq n v).
    + rewrite Hk.
      (* M < (1 + z (r-1)) |v|^2  <=  M/|v|^2/(r-1) < z *)
      apply Rmult_lt_reg_r with (/ nsq n v); [apply Rinv_0_lt_compat; exact v_nonzero |].
      rewrite Rmult_assoc, Rinv_r; [| lra]. rewrite Rmult_1_r.
      apply Rmult_lt_reg_r with (/ (ratio - 1)); [apply Rinv_0_lt_compat; lra |].
      replace ((1 + IZR z * (ratio - 1)) * / (ratio - 1)) with (/ (ratio - 1) + IZR z) by (field; lra).
      unfold Rdiv in Hup.
      assert (Hi : 0 < / (ratio - 1)) by (apply Rinv_0_lt_compat; lra).
      lra.
    + apply Rmult_le_compat_r; [left; exact v_nonzero | apply Hbern].
Qed.

End Growth.
