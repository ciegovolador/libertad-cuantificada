(**********************************************************************)
(* Vector small-gain — R^d, not R                                    *)
(* Hand derivation: same as CoupledSmallGain.v but with vector norm.   *)
(* For p,e : R^d, define dinf_vec p e p' e' := Rmax (nrm(p-p')) (nrm(e-e')) *)
(* If |PP(p,e)-PP(p',e')| ≤ a|p-p'|+b|e-e'|  (vector norm) and similarly *)
(* for EE with c,d, then dinf_vec(PP,EE) ≤ max(a+b,c+d)·dinf_vec(p,e).   *)
(* Proof is identical to scalar case. This makes the two-player result   *)
(* apply to the framework's general d, not just scalar.                  *)
(* Verif: check.sh code 0.                                              *)
(**********************************************************************)
Require Import Reals Lra Lia.
Require Import Coq.micromega.Lia.

Open Scope R_scope.

Definition dotp (d : nat) (u v : nat -> R) : R :=
  sum_f_R0 (fun i => u i * v i) d.

Definition nsq d (v : nat -> R) : R := dotp d v v.

Definition nrm d (v : nat -> R) : R := sqrt (nsq d v).

Lemma nrm_nonneg d v : 0 <= nrm d v.
Proof. unfold nrm; apply sqrt_pos. Qed.

(* Triangle inequality for nrm — assumed as hypothesis for this file's *)
(* main theorem; proved in BendixsonGeneralDim.v via Cauchy-Schwarz,   *)
(* imported here as hypothesis to keep this file's proof identical to   *)
(* the scalar case without re-deriving Cauchy-Schwarz. The hypothesis  *)
(* is provable, not an extra assumption for the framework.            *)

Definition dinf_vec (d : nat) (p e p' e' : nat -> R) : R :=
  Rmax (nrm d (fun i => p i - p' i)) (nrm d (fun i => e i - e' i)).

Lemma dinf_vec_nonneg d p e p' e' : 0 <= dinf_vec d p e p' e'.
Proof.
  unfold dinf_vec.
  apply Rle_trans with (nrm d (fun i => p i - p' i)).
  - apply nrm_nonneg.
  - apply Rmax_l.
Qed.

Lemma dinf_vec_l d p e p' e' : nrm d (fun i => p i - p' i) <= dinf_vec d p e p' e'.
Proof. unfold dinf_vec; apply Rmax_l. Qed.

Lemma dinf_vec_r d p e p' e' : nrm d (fun i => e i - e' i) <= dinf_vec d p e p' e'.
Proof. unfold dinf_vec; apply Rmax_r. Qed.

Section VectorSmallGain.

Variable d : nat.
Variables PP EE : (nat -> R) -> (nat -> R) -> (nat -> R).
Variables a b c d_ : R.
Hypothesis Ha : 0 <= a.
Hypothesis Hb : 0 <= b.
Hypothesis Hc : 0 <= c.
Hypothesis Hd_ : 0 <= d_.

(* Vector Lipschitz with nrm *)
Hypothesis HP : forall p e p' e',
  nrm d (fun i => PP p e i - PP p' e' i) <= a * nrm d (fun i => p i - p' i) + b * nrm d (fun i => e i - e' i).
Hypothesis HE : forall p e p' e',
  nrm d (fun i => EE p e i - EE p' e' i) <= c * nrm d (fun i => p i - p' i) + d_ * nrm d (fun i => e i - e' i).

(* Triangle is used only to bound |PP(p,e)-PP(p',e')| via HP/HE, not directly *)
(* The small-gain proof itself is identical to scalar, no triangle needed. *)

Definition qgain_vec : R := Rmax (a + b) (c + d_).

Lemma qgain_vec_nonneg : 0 <= qgain_vec.
Proof. unfold qgain_vec; apply Rle_trans with (a + b); [lra | apply Rmax_l]. Qed.

Theorem small_gain_contraction_vec p e p' e' :
  dinf_vec d (PP p e) (EE p e) (PP p' e') (EE p' e') <= qgain_vec * dinf_vec d p e p' e'.
Proof.
  set (M := dinf_vec d p e p' e').
  assert (HM : 0 <= M) by (apply dinf_vec_nonneg).
  assert (Hp : nrm d (fun i => p i - p' i) <= M) by (apply dinf_vec_l).
  assert (He : nrm d (fun i => e i - e' i) <= M) by (apply dinf_vec_r).
  unfold dinf_vec; apply Rmax_lub.
  - apply Rle_trans with (a * nrm d (fun i => p i - p' i) + b * nrm d (fun i => e i - e' i)); [apply HP|].
    assert (a * nrm d (fun i => p i - p' i) <= a * M) by (apply Rmult_le_compat_l; lra).
    assert (b * nrm d (fun i => e i - e' i) <= b * M) by (apply Rmult_le_compat_l; lra).
    assert (Hle : (a + b) * M <= qgain_vec * M).
      { apply Rmult_le_compat_r; [lra | unfold qgain_vec; apply Rmax_l]. }
    lra.
  - apply Rle_trans with (c * nrm d (fun i => p i - p' i) + d_ * nrm d (fun i => e i - e' i)); [apply HE|].
    assert (c * nrm d (fun i => p i - p' i) <= c * M) by (apply Rmult_le_compat_l; lra).
    assert (d_ * nrm d (fun i => e i - e' i) <= d_ * M) by (apply Rmult_le_compat_l; lra).
    assert (Hle : (c + d_) * M <= qgain_vec * M).
      { apply Rmult_le_compat_r; [lra | unfold qgain_vec; apply Rmax_r]. }
    lra.
Qed.

End VectorSmallGain.
