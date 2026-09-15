(**********************************************************************)
(* GeneralPureDelayGeneration.v                                        *)
(*                                                                      *)
(* "Simplify by generalizing" (this project's own named pattern, e.g.   *)
(* `PsdRepeller.v`'s `open_ball_repeller`) applied to                    *)
(* `DelayedCouplingLQ.v`'s own honest-scope gap: that file mechanizes     *)
(* ONLY k=1 for Proposicion 9's pure cross-coupling channel               *)
(* ($x_P^{t+1}=\alpha x_E^{t-k}$, no self-term) and says general-k needs   *)
(* "an indexed length-(k+1) history buffer type and induction on k, real   *)
(* additional infrastructure" -- named as the natural next step, not        *)
(* attempted. It turns out no such buffer is needed: the general-k claim     *)
(* is an instance of a MUCH simpler, purely abstract fact about ANY pure-     *)
(* delay real recursion, provable directly against a plain `nat -> R`         *)
(* sequence with an ordinary induction on GENERATION COUNT, not on the         *)
(* delay length itself.                                                        *)
(*                                                                        *)
(* THE ABSTRACT FACT: for x : nat -> R satisfying x(s+1) = b * x(s-m) for  *)
(* every s >= m (a length-m pure delay, no self-term -- exactly            *)
(* DelayedCouplingLQ.v's own Mstep0/Mstep1 shape, m=0 and m=1              *)
(* respectively, generalized to any m), SAMPLING EVERY (m+1) STEPS turns    *)
(* the recursion into a trivial scalar geometric sequence:                   *)
(*   x(n*(m+1) + r) = b^n * x(r),  for every generation n and every         *)
(*   residue r <= m.                                                        *)
(* Proof: induction on n alone (NOT on m), applying the recursion once at    *)
(* s := n*(m+1)+r+m each step -- five lines, no vectors, no indexed          *)
(* buffers, no case split on m at all.                                       *)
(*                                                                        *)
(* CONSEQUENCE, recovering DelayedCouplingLQ.v's own k=1 result AND its      *)
(* unattempted general-k conjecture in one theorem: |x(n*(m+1)+r)| =         *)
(* |b|^n * |x(r)| -> 0 as n -> infinity whenever |b| < 1, for EVERY m --      *)
(* the admissibility threshold |b|<1 never depends on the delay length m,     *)
(* only the RATE does (bigger m means fewer "generations" per unit time,      *)
(* i.e. slower convergence, matching |alpha*beta|^{1/(2(k+1))}'s own          *)
(* monotone-in-k slowdown, but the THRESHOLD itself is exactly m-independent, *)
(* proved once, for all m, instead of case-by-case for m=0,1 as before).      *)
(*                                                                        *)
(* CONNECTION TO Mstep0/Mstep1 (DelayedCouplingLQ.v): those files' own       *)
(* M0^2=alpha*beta*Id / M1^4=alpha*beta*Id identities are exactly this        *)
(* abstract fact's m=0 / m=1 instances, applied to the "crossing" channel     *)
(* p_{2t} (m=0) / the appropriate reindexed channel for m=1 -- see the        *)
(* header derivation in DelayedCouplingLQ.v itself for exactly how the two-   *)
(* channel (p,e) system reduces to one pure-delay scalar sequence with        *)
(* b:=alpha*beta. This file does NOT re-derive that reduction (it's           *)
(* already in DelayedCouplingLQ.v's own comments); it proves the general-m    *)
(* fact that reduction was missing.                                          *)
(*                                                                        *)
(* HONEST SCOPE: this closes DelayedCouplingLQ.v's general-k gap for the     *)
(* PURE cross-coupling family (Proposicion 9's own persecution-evasion       *)
(* channel) ONLY. `SatiatedDelayedCouplingLQ.v` (a concurrent session's      *)
(* file, k=1) is a DIFFERENT recursion shape (it has a nonzero self-term,    *)
(* (1-rho)*d_t - rho*d_{t-1}, not a pure delay) -- checked by hand before    *)
(* writing this file, and confirmed NOT an instance of the abstract fact     *)
(* proved here (see the general-vs-general comparison in the header of the   *)
(* accompanying sources/*.md write-up). Its own general-k gap needs a        *)
(* genuinely different argument (a self-term breaks the clean "one           *)
(* recursion step per generation" structure this file exploits) and stays    *)
(* open.                                                                     *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/GeneralPureDelayGeneration.v`.               *)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

Section GeneralPureDelayGeneration.

Variable m : nat.
Variable b : R.
Variable x : nat -> R.
Hypothesis Hrec : forall s : nat, (m <= s)%nat -> x (S s) = b * x (s - m)%nat.

(* THE key theorem: sampling every (m+1) steps collapses the recursion to
   a plain scalar geometric sequence, general m, general starting residue
   r -- proved by induction on the GENERATION count n only. *)
Theorem pure_delay_generation (r : nat) (Hr : (r <= m)%nat) (n : nat) :
  x (n * (m + 1) + r)%nat = b ^ n * x r.
Proof.
  induction n as [| n IH].
  - simpl. ring.
  - assert (Hs : (m <= n * (m + 1) + r + m)%nat) by lia.
    assert (Hstep := Hrec (n * (m + 1) + r + m)%nat Hs).
    assert (Hidx1 : (S (n * (m + 1) + r + m) = S n * (m + 1) + r)%nat) by lia.
    assert (Hidx2 : (n * (m + 1) + r + m - m = n * (m + 1) + r)%nat) by lia.
    rewrite Hidx1 in Hstep. rewrite Hidx2 in Hstep.
    rewrite Hstep, IH. simpl. ring.
Qed.

(* Consequence: the admissibility threshold |b|<1 gives decay to zero for
   EVERY delay length m, proved once instead of case-by-case. *)
Theorem pure_delay_generation_to_zero (r : nat) (Hr : (r <= m)%nat)
    (Hb : Rabs b < 1) :
  Un_cv (fun n => x (n * (m + 1) + r)%nat) 0.
Proof.
  assert (H := pow_lt_1_zero b Hb).
  unfold Un_cv, R_dist in *.
  destruct (Req_dec (x r) 0) as [Hxr0 | Hxr0].
  - intros eps Heps. exists 0%nat. intros n _.
    rewrite pure_delay_generation; [ | exact Hr].
    rewrite Hxr0, Rmult_0_r, Rminus_0_r, Rabs_R0. exact Heps.
  - intros eps Heps.
    assert (Hxrpos : Rabs (x r) > 0) by (apply Rlt_gt, Rabs_pos_lt, Hxr0).
    destruct (H (eps / Rabs (x r)) (Rdiv_lt_0_compat eps (Rabs (x r)) Heps Hxrpos)) as [N HN].
    exists N. intros n Hn.
    rewrite pure_delay_generation; [ | exact Hr].
    rewrite Rminus_0_r, Rabs_mult.
    assert (Hb' := HN n Hn).
    apply Rlt_le_trans with (Rabs (x r) * (eps / Rabs (x r))).
    + rewrite (Rmult_comm (Rabs (b^n)) (Rabs (x r))).
      apply Rmult_lt_compat_l; [exact Hxrpos | exact Hb'].
    + right. field. lra.
Qed.

End GeneralPureDelayGeneration.
