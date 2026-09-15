(**********************************************************************)
(* AggregateWedgeNormObservacion12.v                                   *)
(*                                                                      *)
(* A third blocker the 2026-08-28 full-project audit found (after the   *)
(* two Observacion 11 passes earlier that day): `sources/coq-           *)
(* verification-table.md`'s Observacion 12 row was marked `∅ no         *)
(* intentado`, but its own words say it depends ONLY on Proposicion     *)
(* 15(i)/15(ii) -- already `⊢` via `BivectorLagrange.v`                 *)
(* (`wedge_sq_zero_at_self_hit`/`wedge_sq_unit_at_miss`) -- "pero el     *)
(* ensamblaje no esta hecho." This file does that assembly.             *)
(*                                                                        *)
(* THE CLAIM (Observacion 12, paper.md): with one-hot orthonormal keys   *)
(* C_i=delta_i and query N=delta_{i*}, the AGGREGATE degree-2 term of     *)
(* the multivector valence, weighted by the softmax weights w,            *)
(*   <alpha_mv>_2^agr := sum_i w_i (N /\ C_i) = sum_i w_i (delta_{i*} /\   *)
(*                        delta_i),                                        *)
(* satisfies ||<alpha_mv>_2^agr||^2 = sum_{i!=i*} w_i^2 = ||w||^2-w_{i*}^2.  *)
(*                                                                        *)
(* THE ASSEMBLY, simpler than the paper's own "Pythagoras over the        *)
(* orthonormal Lambda^2 basis" demonstration: wedge is BILINEAR, and       *)
(* `BivectorLagrange.v`'s `delta i` IS the standard one-hot basis, so       *)
(* `sum_i w_i * delta_i` (as an ordinary `nat -> R` function) is exactly    *)
(* the weight vector `w` itself -- meaning the AGGREGATE bivector             *)
(* `sum_i w_i (delta_{i*} /\ delta_i)` is literally the SINGLE wedge          *)
(* `delta_{i*} /\ w` (bilinearity is already baked into `wcoef`/`wsq`'s        *)
(* component formula, no extra lemma needed to move between the two           *)
(* representations). That collapses the whole assembly to ONE application     *)
(* of `lagrange_identity` (already `⊢`, Proposicion 17) to the pair            *)
(* `(delta i*, w)`, plus one new three-line "picking" lemma                    *)
(* (`ip_delta_left`, the mirror image of the file's own `ip_delta_self`):       *)
(* `<delta_{i*}, w> = w_{i*}` -- an inner product against a one-hot vector       *)
(* just reads off that one coordinate. `lagrange_identity` then gives          *)
(* `w_{i*}^2 + ||delta_{i*} /\ w||^2 = 1 * ||w||^2`, i.e. exactly the claim.    *)
(*                                                                        *)
(* HONEST SCOPE: proves the EQUALITY half of Observacion 12 -- the part     *)
(* the audit named as the gap ("el ensamblaje"). The paper's follow-on       *)
(* bound (the same quantity is also `<= 1-w_{i*}`, the "masa fuera de        *)
(* blanco") is a SEPARATE, elementary probability-simplex fact (needs a       *)
(* "single term of a nonnegative sum is bounded by the sum restricted to      *)
(* the OTHER indices" lemma this file doesn't build) -- not attempted here,   *)
(* not claimed closed.                                                    *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/AggregateWedgeNormObservacion12.v`.          *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BivectorLagrange.
Open Scope R_scope.

(* mirror image of BivectorLagrange.v's own ip_delta_self: an inner
   product against a one-hot vector just reads off that one coordinate. *)
Lemma ip_delta_left (istar n : nat) (w : nat -> R) (Histar : (istar <= n)%nat) :
  ip (delta istar) w n = w istar.
Proof.
  unfold ip. induction n as [| n IH].
  - assert (Histar0 : istar = 0%nat) by lia. subst. simpl. rewrite delta_diag. ring.
  - simpl. destruct (Nat.eq_dec istar (S n)) as [-> | Hne].
    + assert (Hz : sum_f_R0 (fun k => delta (S n) k * w k) n = 0).
      { apply sum_all_zero. intros k Hk. rewrite (delta_offdiag (S n) k); [ring | lia]. }
      rewrite Hz, delta_diag. ring.
    + assert (Hile : (istar <= n)%nat) by lia.
      rewrite (IH Hile). rewrite (delta_offdiag istar (S n)); [ring | lia].
Qed.

(* Observacion 12's headline identity, assembled from lagrange_identity
   (Proposicion 17) plus ip_delta_left/ip_delta_self above -- the
   aggregate bivector sum_i w_i (delta_{i*} /\ delta_i) IS the single
   wedge delta_{i*} /\ w, by wedge bilinearity already implicit in
   wcoef's component formula. *)
Theorem observacion12_aggregate_wedge_norm (istar n : nat) (w : nat -> R)
    (Histar : (istar <= n)%nat) :
  wsq (delta istar) w n = ip w w n - w istar * w istar.
Proof.
  assert (Hlag := lagrange_identity (delta istar) w n).
  rewrite (ip_delta_left istar n w Histar) in Hlag.
  rewrite (ip_delta_self istar n Histar) in Hlag.
  lra.
Qed.
