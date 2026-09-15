(**********************************************************************)
(* Delta Rule Sequence Layer — 1D scalar formalization                 *)
(*                                                                     *)
(* Corresponds to sources/delta-rule-sequence-layers.md                *)
(*                                                                     *)
(* Formalizes:                                                         *)
(*   1. The delta rule as one-step SGD on the regression loss          *)
(*   2. Convergence of the scalar delta rule recurrence                *)
(*   3. Gated delta rule with forgetting factor                        *)
(*   4. Mapping between delta-rule fast weights and project's S        *)
(*                                                                     *)
(* This is the minimal 1D case in Coq.Reals; a full matrix treatment   *)
(* needs a linear algebra library beyond the jsCoq toolchain.          *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via ./check.sh, 0 Admitted,     *)
(* 2026-07-27. Both `Admitted`s originally left in this file (the      *)
(* geometric-decay limit in convergent_limit, and the nonzero-         *)
(* denominator step in equilibrium_is_fixed_point) are now proved:     *)
(* the former via Coq.Reals' own `pow_lt_1_zero` (confirmed present in *)
(* this jsCoq build) plus the algebraic identity                       *)
(* S_seq n - L = coeff^n * (S0 - L) derived from closed_form; the      *)
(* latter via a plain Rcase_abs split on the Rabs hypothesis. Neither  *)
(* needed a real-analysis library beyond what Coq.Reals already        *)
(* ships.                                                              *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(********************************************************************)
(* 1. Standard Delta Rule as one-step SGD                            *)
(*                                                                   *)
(* Loss: L(S) = 1/2 * (S * k - v)^2                                  *)
(* Gradient: dL/dS = (S*k - v) * k                                   *)
(* SGD: S_t = S_{t-1} - beta * dL/dS|_{S=S_{t-1}}                    *)
(*      = S_{t-1} + beta * (v - S_{t-1}*k) * k                      *)
(********************************************************************)

Section StandardDeltaRule.

Variables S_prev k v beta : R.

Hypothesis beta_pos : beta > 0.

Definition loss (S : R) : R := 1/2 * (S * k - v)^2.

Definition gradient (S : R) : R := (S * k - v) * k.

Definition delta_rule_update : R :=
  S_prev + beta * (v - S_prev * k) * k.

Theorem delta_rule_is_sgd :
  delta_rule_update = S_prev - beta * gradient S_prev.
Proof.
  unfold delta_rule_update, gradient.
  ring.
Qed.

Theorem loss_gradient_at_prev :
  loss S_prev = 1/2 * (gradient S_prev / k)^2
  \/ k = 0.
Proof.
  destruct (Req_dec k 0) as [Hk | Hk].
  - right; exact Hk.
  - left. unfold loss, gradient.
    field_simplify; try lra; try ring.
Qed.

(* The optimal S minimizes loss: S* = v/k when k != 0 *)
Theorem optimal_S (Hk : k <> 0) : loss (v / k) = 0.
Proof.
  unfold loss.
  replace (v / k * k) with v by (field; exact Hk).
  ring.
Qed.

End StandardDeltaRule.

(********************************************************************)
(* 2. Recurrence analysis: S_t = alpha * S_{t-1}                     *)
(*                              + beta * (v - S_{t-1}*k) * k         *)
(*                                                                   *)
(* For constant alpha, beta, k, v: this is a linear recurrence       *)
(*   S_t = (alpha - beta*k^2) * S_{t-1} + beta*v*k                  *)
(* Converges iff |alpha - beta*k^2| < 1                              *)
(********************************************************************)

Section DeltaRuleRecurrence.

Variables alpha beta k v : R.
Variable S0 : R.

Definition recurrence_coeff : R := alpha - beta * k^2.

Definition recurrence_offset : R := beta * v * k.

Definition S_seq : nat -> R :=
  fix f (n : nat) : R :=
    match n with
    | 0 => S0
    | S n' => recurrence_coeff * f n' + recurrence_offset
    end.

(* Closed form: S_n = coeff^n * S0 + offset * (1 - coeff^n) / (1 - coeff) *)
Theorem closed_form (Hcoeff : recurrence_coeff <> 1) (n : nat) :
  S_seq n = recurrence_coeff ^ n * S0
            + recurrence_offset * (1 - recurrence_coeff ^ n) / (1 - recurrence_coeff).
Proof.
  assert (Hden : 1 - recurrence_coeff <> 0) by (intro H; apply Hcoeff; lra).
  induction n.
  - simpl S_seq. simpl pow. field. exact Hden.
  - simpl S_seq. rewrite IHn. simpl pow. field. exact Hden.
Qed.

(* Convergence condition *)
Definition converges : Prop :=
  Rabs recurrence_coeff < 1.

Theorem convergent_limit (Hc : converges) :
  exists (L : R), forall (eps : R), eps > 0 ->
    exists N : nat, forall n : nat, (n >= N)%nat ->
      Rabs (S_seq n - L) < eps.
Proof.
  (* L = offset/(1-coeff). Key algebraic fact (from closed_form):
     S_seq n - L = coeff^n * (S0 - L) exactly -- so convergence reduces
     to coeff^n -> 0, which Coq.Reals' pow_lt_1_zero gives directly from
     |coeff| < 1 (`converges`). The eps/(C+1) trick avoids a case split
     on whether S0 = L (i.e. C = 0). *)
  assert (Hcoeff_ne1 : recurrence_coeff <> 1).
  { unfold converges, Rabs in Hc. destruct (Rcase_abs recurrence_coeff); lra. }
  pose (L := recurrence_offset / (1 - recurrence_coeff)).
  exists L.
  intros eps Heps.
  pose (C := Rabs (S0 - L)).
  assert (HCnn : C >= 0) by (unfold C; apply Rle_ge, Rabs_pos).
  assert (HCp1 : C + 1 > 0) by lra.
  assert (Heps' : eps / (C + 1) > 0) by (apply Rdiv_lt_0_compat; lra).
  destruct (pow_lt_1_zero recurrence_coeff Hc (eps / (C + 1)) Heps') as [N HN].
  exists N.
  intros n Hn.
  assert (Hcf := closed_form Hcoeff_ne1 n).
  assert (Hden : 1 - recurrence_coeff <> 0) by (intro H; apply Hcoeff_ne1; lra).
  assert (Hrewrite : S_seq n - L = recurrence_coeff ^ n * (S0 - L)).
  { rewrite Hcf. unfold L. field. exact Hden. }
  rewrite Hrewrite, Rabs_mult.
  fold C.
  assert (HN' := HN n Hn).
  assert (Hstep1 : Rabs (recurrence_coeff ^ n) * C <= Rabs (recurrence_coeff ^ n) * (C + 1)).
  { apply Rmult_le_compat_l; [apply Rabs_pos | lra]. }
  assert (Hstep2 : Rabs (recurrence_coeff ^ n) * (C + 1) < eps / (C + 1) * (C + 1)).
  { apply Rmult_lt_compat_r; [lra | exact HN']. }
  assert (Heq : eps / (C + 1) * (C + 1) = eps) by (field; lra).
  lra.
Qed.

End DeltaRuleRecurrence.

(********************************************************************)
(* 3. Gated Delta Rule (with forgetting factor alpha)                *)
(*                                                                   *)
(* S_t = alpha * S_{t-1} + beta * (v - S_{t-1}*k) * k              *)
(*                                                                   *)
(* Equivalent to standard delta rule with weight decay toward 0:     *)
(* S_t = S_{t-1} + beta*(v - S_{t-1}*k)*k - (1-alpha)*S_{t-1}       *)
(********************************************************************)

Section GatedDeltaRule.

Variables S_prev k v alpha beta : R.

Hypothesis alpha_pos : alpha > 0.
Hypothesis alpha_lt1 : alpha < 1.
Hypothesis beta_pos : beta > 0.

Definition gated_update : R :=
  alpha * S_prev + beta * (v - S_prev * k) * k.

(* Re-expressed as SGD + weight decay *)
Definition weight_decay_term : R := (1 - alpha) * S_prev.

Theorem gated_is_sgd_plus_decay :
  gated_update = S_prev + beta * (v - S_prev * k) * k - weight_decay_term.
Proof.
  unfold gated_update, weight_decay_term. ring.
Qed.

(* When alpha = 1, recovers standard delta rule *)
Theorem alpha_one_recovers_standard (Halpha1 : alpha = 1) :
  gated_update = S_prev + beta * (v - S_prev * k) * k.
Proof.
  unfold gated_update. rewrite Halpha1. ring.
Qed.

End GatedDeltaRule.

(********************************************************************)
(* 4. Mapping to the Project's S (subjective value)                 *)
(*                                                                   *)
(* In the project: S = V·N (subjective value = dot of value & need)  *)
(* In delta rule:  S_t = fast-weight matrix updated via SGD          *)
(*                                                                   *)
(* Bridge: the delta-rule update closed loop converges to            *)
(*   S* = beta*v*k / (1 - alpha + beta*k^2)                          *)
(* which is a scalar analog of the project's S = Σ w_i V_i           *)
(* where w_i = softmax(⟨N, C_i⟩/√d) = f(k, v).                      *)
(********************************************************************)

Section BridgeToProject.

Variables alpha beta k v : R.

Hypothesis convergent : Rabs (alpha - beta * k^2) < 1.

Definition delta_equilibrium : R :=
  beta * v * k / (1 - (alpha - beta * k^2)).

(* The project's S = softmax(QK^T/√d)·V in 1D reduces to w*v         *)
(* where w = sigmoid or similar depending on normalization.          *)
(* In delta rule equilibrium, S* = beta*v*k / (1 - alpha + beta*k^2) *)
(* This IS a form of V weighted by (key, learning rate, forgetting)  *)

(* Checking that the equilibrium satisfies S* = alpha*S* + beta*(v - S**k)*k *)
Theorem equilibrium_is_fixed_point :
  delta_equilibrium = alpha * delta_equilibrium + beta * (v - delta_equilibrium * k) * k.
Proof.
  unfold delta_equilibrium.
  (* From `convergent` (Rabs (alpha - beta*k^2) < 1), unfold Rabs to get
     -1 < alpha - beta*k^2 < 1, hence 1 - (alpha - beta*k^2) > 0, so the
     denominator 1 - (alpha - beta*k^2) is nonzero -- the missing step
     the original admit flagged, now closed with a plain Rcase_abs split
     instead of a direct field/lra call (which can't see through Rabs). *)
  assert (Hden : 1 - (alpha - beta * k ^ 2) <> 0).
  { unfold Rabs in convergent.
    destruct (Rcase_abs (alpha - beta * k ^ 2)) as [Hneg | Hpos]; lra. }
  field. exact Hden.
Qed.

End BridgeToProject.

(********************************************************************)
(* 5. OSDN: diagonal preconditioner as per-dimension learning rate   *)
(*                                                                   *)
(* In 1D, D_t reduces to scalar d_t, giving:                         *)
(*   S_t = alpha*S_{t-1} + (v - S_{t-1}*k) * d_t * k                *)
(* which is same as standard delta rule with beta = d_t              *)
(* The key difference: d_t is learned via hypergradient.             *)
(********************************************************************)

Section OSDN.

Variables S_prev k v alpha : R.
Variable d_t : R.  (* learned preconditioner, d_t > 0 *)

Hypothesis d_t_pos : d_t > 0.
Hypothesis alpha_pos : alpha > 0.

Definition osdn_update : R :=
  alpha * S_prev + (v - S_prev * k) * d_t * k.

(* OSDN = gated delta rule with beta = d_t, provably *)
Theorem osdn_is_gated_delta :
  osdn_update = alpha * S_prev + d_t * (v - S_prev * k) * k.
Proof.
  unfold osdn_update. ring.
Qed.

(* So in 1D, OSDN reduces exactly to the gated delta rule.
   The novelty of OSDN is the hypergradient learning rule for d_t,
   which requires a second timescale and is not formalized here. *)

End OSDN.

(********************************************************************)
(* 6. Gated DeltaNet-2: scalar erase/write gate pair (one coordinate) *)
(*                                                                    *)
(* Full form (sources/delta-rule-sequence-layers.md §4):              *)
(*   S_t[i,j] = alpha_t[i]*S_prev[i,j]                                *)
(*              + w_t[i]*e_t[i]*b_t[j]*k_t[j]                         *)
(* Scalar reduction to one (i,j) entry, decay omitted (isolates the   *)
(* write term to check the "only substitute is literal" claim from    *)
(* the review log: does (b=1,w=0) really erase, and (b=0,w=1) really  *)
(* insert, as a naive four-quadrant reading would suggest?            *)
(********************************************************************)

Section GatedDeltaNet2Gates.

Variables e k : R.  (* e = prediction error at this entry, k = key value *)
Variables b w : R.  (* erase gate (key axis), write gate (value axis) *)

Definition gdn2_write_term : R := w * e * b * k.

(* The write term is the gate PRODUCT times the error: it vanishes    *)
(* whenever EITHER gate is off, not just when both are off.           *)
Theorem gdn2_write_is_product : gdn2_write_term = (w * b) * (e * k).
Proof. unfold gdn2_write_term. ring. Qed.

(* Erase gate on with write gate off: naive reading says "delete".    *)
(* Actual algebra: the entry does not change at all.                  *)
Theorem erase_without_write_is_noop (Hw : w = 0) : gdn2_write_term = 0.
Proof. unfold gdn2_write_term. rewrite Hw. ring. Qed.

(* Write gate on with erase gate off: naive reading says "insert".    *)
(* Actual algebra: the entry does not change at all either.           *)
Theorem write_without_erase_is_noop (Hb : b = 0) : gdn2_write_term = 0.
Proof. unfold gdn2_write_term. rewrite Hb. ring. Qed.

(* Only the "substitute" cell (both gates on) produces the naive      *)
(* full update e*k; this is the one literal cell of the four-quadrant *)
(* table in sources/delta-rule-sequence-layers.md §7.2.               *)
Theorem substitute_is_the_only_literal_cell (Hb : b = 1) (Hw : w = 1) :
  gdn2_write_term = e * k.
Proof. unfold gdn2_write_term. rewrite Hb, Hw. ring. Qed.

End GatedDeltaNet2Gates.

(********************************************************************)
(* 6bis. Where delete and insert actually live: decay, and the       *)
(* vacío/occupied distinction (Definición 6: vacío = "el origen").   *)
(*                                                                    *)
(* Full entry, decay restored:                                       *)
(*   S_t = alpha*S_prev + w*e*b*k                                    *)
(*                                                                    *)
(* DELETE lives in alpha (decay), not in (b,w): full decay to 0       *)
(* regardless of any write, iff the write term is also silenced.      *)
(*                                                                    *)
(* INSERT vs SUBSTITUTE are NOT distinguished by the gate pattern —   *)
(* both fire on (b=1,w=1) — they are distinguished by whether the     *)
(* target entry was already vacío (S_prev=0) before the write.        *)
(********************************************************************)

Section DeleteInsertSubstitute.

Variables alpha e k S_prev : R.
Variables b w : R.

Definition gdn2_full_entry : R := alpha * S_prev + w * e * b * k.

(* DELETE: full decay (alpha=0) with no write silences the entry to   *)
(* vacío (Definición 6's "el origen") regardless of what was there.   *)
Theorem delete_is_decay_to_vacio (Ha : alpha = 0) (Hw : w = 0) :
  gdn2_full_entry = 0.
Proof. unfold gdn2_full_entry. rewrite Ha, Hw. ring. Qed.

(* INSERT: target was vacío (S_prev=0) before the write; both gates   *)
(* fire; content appears where there was none.                        *)
Theorem insert_from_vacio (Hs : S_prev = 0) (Hb : b = 1) (Hw : w = 1)
  (Hnz : e * k <> 0) :
  gdn2_full_entry <> 0 /\ gdn2_full_entry = e * k.
Proof.
  unfold gdn2_full_entry. rewrite Hs, Hb, Hw.
  assert (Heq : alpha * 0 + 1 * e * 1 * k = e * k) by ring.
  rewrite Heq. split; [exact Hnz | reflexivity].
Qed.

(* SUBSTITUTE: target was already occupied (S_prev<>0) before the     *)
(* write; both gates fire; existing content is overwritten/updated,   *)
(* not created from nothing — same gate pattern as insert, disjoint   *)
(* precondition on S_prev is what separates the two cases.            *)
Theorem substitute_on_occupied (Hs : S_prev <> 0) (Hb : b = 1) (Hw : w = 1) :
  gdn2_full_entry = alpha * S_prev + e * k.
Proof. unfold gdn2_full_entry. rewrite Hb, Hw. ring. Qed.

(* MATCH/no-op: alpha=1 (no decay) and no write (w=0 or b=0) leaves   *)
(* the entry exactly as it was — the fourth, uncontested cell.        *)
Theorem match_is_full_retention (Ha : alpha = 1) (Hw : w = 0) :
  gdn2_full_entry = S_prev.
Proof. unfold gdn2_full_entry. rewrite Ha, Hw. ring. Qed.

End DeleteInsertSubstitute.

(********************************************************************)
(* 7. Summary of proven equivalences                                 *)
(*                                                                   *)
(* Delta rule          = SGD on regression loss   §1 (proved)        *)
(* Gated delta (α<1)   = SGD + weight decay       §3 (proved)        *)
(* OSDN (1D)           = gated delta with β=d_t   §5 (proved)        *)
(* Convergence         = |α - βk²| < 1            §2 (proved)        *)
(* Equilibrium (1D)    = βvk / (1-α+βk²)          §4 (proved)        *)
(*                                                                   *)
(* 0 Admitted, all sections proved -- see file header for how the    *)
(* two admits originally here (§2, §4) were closed (2026-07-27).     *)
(********************************************************************)
