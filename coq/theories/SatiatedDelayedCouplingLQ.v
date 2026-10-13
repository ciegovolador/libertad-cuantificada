(**********************************************************************)
(* SatiatedDelayedCouplingLQ.v                                        *)
(*                                                                    *)
(* Closes the SATIATED-branch half of direction (c) from             *)
(* sources/coupling-modification-exploration-2026-08-28.md §2(c):    *)
(* "does observing the other player's state with a k-step delay      *)
(* induce instability -- possibly a Hopf bifurcation -- EVEN ON THE  *)
(* SATIATED BRANCH, where the k=0 update converges unconditionally?" *)
(*                                                                    *)
(* The prior 7th-pass file DelayedCouplingLQ.v already answered the  *)
(* CROSSING closure (Proposicion 9's x'=alpha*x_E, k=1: M1^4=ab*Id   *)
(* keeps threshold |ab|<1). That file's own scope says it does NOT   *)
(* address the satiated branch. This file does.                      *)
(*                                                                    *)
(* FAITHFUL SATIATED LQ REDUCTION.  Definicion 1's fast layer is     *)
(* p_{t+1} = p_t + eta*b_t with the satiated behavior b = -grad phi. *)
(* In the one-region LQ closure the potential is quadratic in the    *)
(* gap p - e to the other player's state (e := region held by the    *)
(* other agent), so grad phi = (rho/eta) * (p - e) and, writing      *)
(* rho := eta * slope = the dimensionless step/coupling:             *)
(*                                                                    *)
(*   k=0 : p' = (1-rho)*p + rho*e,  e' = (1-rho)*e + rho*p           *)
(*   diff channel d = p - e :  d' = (1 - 2*rho)*d                    *)
(*                                                                    *)
(*   k=1 (read with one extra step lag):                             *)
(*   p' = (1-rho)*p + rho*e_-1,  e' = (1-rho)*e + rho*p_-1           *)
(*   diff channel:  d' = (1-rho)*d - rho*d_-1                         *)
(*   char poly of the k=1 difference channel:                        *)
(*     lambda^2 - (1-rho)*lambda + rho   (companion [[1-r, -r],[1,0]]) *)
(*                                                                    *)
(* RESULT (verified by hand and numerically for k=1,2,3 before any   *)
(* Coq was written): the Schur stable region of the k=1 channel is   *)
(* EXACTLY 0<rho<1, the SAME as k=0 (|1-2rho|<1 <-> 0<rho<1). Delay  *)
(* does NOT shrink the admissible step. At the SHARED boundary rho=1 *)
(* the two closures differ in the TYPE of the marginal mode: k=0 has *)
(* the real eigenvalue -1 (period-2), k=1 has the characteristic     *)
(* polynomial lambda^2+1 with the complex-conjugate pair (0,+-1) ON  *)
(* the unit circle -- the linear (Neimark-Sacker / discrete-Hopf)    *)
(* signature the exploration named. So delay does change the         *)
(* oscillation structure at the boundary, but not the location of    *)
(* the boundary.                                                     *)
(*                                                                    *)
(* HONEST SCOPE. (i) k=1 mechanized + numeric k=1,2,3 (general k     *)
(* would need an indexed history buffer); (ii) linear/LQ level only  *)
(* (Schur conditions as the working definition of stability, exactly *)
(* BivectorDiscreteSchurCohn.v's convention -- no eigenvalue-        *)
(* existence import); (iii) the nonlinear cocoercivity re-derivation *)
(* for the augmented delayed map is a separate, harder undertaking,  *)
(* still open (the exploration's own flag).                          *)
(*                                                                    *)
(* Coq.Reals-only (Require Reals Lra, nothing else), per the WASM    *)
(* toolchain discipline. Style follows DelayedCouplingLQ.v /         *)
(* BivectorDiscreteSchurCohn.v.                                      *)
(**********************************************************************)

Require Import Reals Lra.

Open Scope R_scope.

Definition k0_gain (rho : R) : R := 1 - 2 * rho.
Definition k0_stable (rho : R) : Prop := Rabs (k0_gain rho) < 1.

Definition k1_tr (rho : R) : R := 1 - rho.
Definition k1_det (rho : R) : R := rho.

Definition k1_stable (rho : R) : Prop :=
  Rabs (k1_det rho) < 1 /\ Rabs (k1_tr rho) < 1 + k1_det rho.

(* ---- k=0 admissible region: |1-2rho| < 1  <->  0 < rho < 1 ---- *)

Lemma k0_stable_iff (rho : R) :
  k0_stable rho <-> 0 < rho /\ rho < 1.
Proof.
  unfold k0_stable, k0_gain.
  split.
  - intros H. apply Rabs_def2 in H. lra.
  - intros [Hp Hl]. apply Rabs_def1; lra.
Qed.

(* ---- k=1 delayed channel: Schur-Cohn pair (det, tr) = (rho, 1-rho).
        stable iff |det|<1 /\ |tr|<1+det  <->  0 < rho < 1 ---- *)

Lemma k1_stable_iff (rho : R) :
  k1_stable rho <-> 0 < rho /\ rho < 1.
Proof.
  unfold k1_stable, k1_det, k1_tr.
  split.
  - intros [Hd Ht].
    apply Rabs_def2 in Hd.
    apply Rabs_def2 in Ht.
    destruct Hd as [Hdl Hdh]. destruct Ht as [Htl Hth].
    split; lra.
  - intros [Hp Hl].
    split.
    + apply Rabs_def1; lra.
    + apply Rabs_def1; lra.
Qed.

(* ---- The main theorem: delay preserves the admissible region        *)
(*      exactly, in the satiated LQ closure. *)

Theorem satiated_delay_preserves_admissible_region (rho : R) :
  k0_stable rho <-> k1_stable rho.
Proof.
  split; intro H.
  - rewrite k0_stable_iff in H. rewrite k1_stable_iff. tauto.
  - rewrite k1_stable_iff in H. rewrite k0_stable_iff. tauto.
Qed.

(* ---- Threshold form, on the physically relevant rho > 0 half-line ---- *)

Theorem satiated_delay_threshold (rho : R) (Hrho : 0 < rho) :
  k0_stable rho <-> rho < 1.
Proof.
  split.
  - intros H. rewrite k0_stable_iff in H. destruct H as [_ Hl]. exact Hl.
  - intros Hl. rewrite k0_stable_iff. split; [lra | exact Hl].
Qed.

Theorem satiated_delay_threshold_k1 (rho : R) (Hrho : 0 < rho) :
  k1_stable rho <-> rho < 1.
Proof.
  split.
  - intros H. rewrite k1_stable_iff in H. destruct H as [_ Hl]. exact Hl.
  - intros Hl. rewrite k1_stable_iff. split; [lra | exact Hl].
Qed.

(* ---- Neutral ("course") mode of the coupled fast pair.             *)
(*      At k=0 the sum p+e is EXACTLY preserved; at k=1 the constant  *)
(*      history p=e=p_-1=e_-1=s is a fixed point -- the unity mode   *)
(*      survives the delay. *)

Lemma k0_sum_preserved (rho x y : R) :
  ((1 - rho) * x + rho * y) + ((1 - rho) * y + rho * x) = x + y.
Proof. ring. Qed.

Lemma k1_constant_history_fixed (rho s : R) :
  (1 - rho) * s + rho * s = s.
Proof. ring. Qed.

(* ---- The accompanying 2x2 companion of the k=1 difference channel  *)
(*      has exactly the Schur pair (tr,det) = (1-rho, rho):          *)
(*      char poly lambda^2 - (1-rho)*lambda + rho.                    *)

Lemma companion_pairs (rho : R) :
  (1 - rho) = k1_tr rho /\ rho = k1_det rho.
Proof. unfold k1_tr, k1_det. split; reflexivity. Qed.

(* ---- Boundary rho=1. k=0 is marginal via the REAL eigenvalue -1     *)
(*      (period-2 at the boundary).                                   *)

Lemma k0_gain_at_one : k0_gain 1 = -1.
Proof. unfold k0_gain. ring. Qed.

Lemma k0_marginal_at_one : Rabs (k0_gain 1) = 1.
Proof.
  assert (H : k0_gain 1 < 0) by (unfold k0_gain; lra).
  rewrite (Rabs_left (k0_gain 1) H).
  unfold k0_gain. ring.
Qed.

Lemma k0_not_stable_at_one : ~ k0_stable 1.
Proof. intros H. unfold k0_stable in H. rewrite k0_marginal_at_one in H. lra. Qed.

(* ---- Boundary rho=1, k=1: char poly lambda^2 + 1. The roots are    *)
(*      the complex-conjugate pair (0,1),(0,-1): both solve the       *)
(*      quadratic (reported through real and imaginary parts) and     *)
(*      both lie ON the unit circle (square modulus 1). This is the   *)
(*      Neimark-Sacker / discrete-Hopf linear signature, at the SAME  *)
(*      rho=1 boundary as the k=0 real eigenvalue crossing.           *)

Definition pair_solves_lambda2_plus_one (z : R * R) : Prop :=
  let u := fst z in
  let v := snd z in
  (u * u - v * v + 1 = 0 /\ 2 * u * v = 0).

Definition pair_sqmod (z : R * R) : R := fst z * fst z + snd z * snd z.

Lemma lambda2_one_plus_solves : pair_solves_lambda2_plus_one (0, 1).
Proof.
  unfold pair_solves_lambda2_plus_one. cbn. split; ring.
Qed.

Lemma lambda2_one_minus_solves : pair_solves_lambda2_plus_one (0, -1).
Proof.
  unfold pair_solves_lambda2_plus_one. cbn. split; ring.
Qed.

Lemma lambda2_one_pair_on_unit_circle :
  pair_sqmod (0, 1) = 1 /\ pair_sqmod (0, -1) = 1.
Proof.
  unfold pair_sqmod. cbn. split; ring.
Qed.

Lemma k1_not_stable_at_one : ~ k1_stable 1.
Proof.
  intros [Hd _]. unfold k1_det in Hd. rewrite Rabs_R1 in Hd. lra.
Qed.

(* ---- Boundary-type theorem: same boundary parameter (rho=1),       *)
(*      different marginal mode (real -1 vs complex pair on the       *)
(*      unit circle).                                                 *)

Theorem satiated_delay_boundary :
  Rabs (k0_gain 1) = 1 /\
  ~ k0_stable 1 /\
  ~ k1_stable 1 /\
  pair_solves_lambda2_plus_one (0, 1) /\
  pair_solves_lambda2_plus_one (0, -1) /\
  pair_sqmod (0, 1) = 1 /\
  pair_sqmod (0, -1) = 1.
Proof.
  split; [exact k0_marginal_at_one |].
  split; [exact k0_not_stable_at_one |].
  split; [exact k1_not_stable_at_one |].
  split; [exact lambda2_one_plus_solves |].
  split; [exact lambda2_one_minus_solves |].
  split; [exact (proj1 lambda2_one_pair_on_unit_circle) |].
  exact (proj2 lambda2_one_pair_on_unit_circle).
Qed.
