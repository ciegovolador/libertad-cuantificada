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
(* SCOPE: both halves of Observacion 12. The EQUALITY above, and       *)
(* (2026-10-24) the bound <= 1 - w_{i*}, the off-target mass:          *)
(* `observacion12_off_target_bound`, for any probability vector w      *)
(* (softmax weights are one), via `obs12_term_le_sum` applied to       *)
(* f_i = w_i (1 - w_i) >= 0. And (2026-10-25) the entropy half,       *)
(* observacion12_entropy_collapse: for the real softmax weights of the *)
(* construction, eps = 1 - w_istar <= (m-1) e^(-1/T), the degree-2     *)
(* norm is exactly eps/sqrt(m-1), and H(w) = ln(1+r) + eps/T exactly,  *)
(* r = (m-1) e^(-1/T): same mass, with an extra 1/T in the entropy.   *)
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

(* the bound <= 1 - w_{i*} (2026-10-24): it only needs that the weights are a probability
   vector, which softmax weights are. One term of a nonnegative sum is at most the sum, applied
   to f_i = w_i (1 - w_i) >= 0, gives w_{i*} - w_{i*}^2 <= 1 - ||w||^2. *)
Lemma obs12_sum_nonneg (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intro Hf; simpl.
  - apply Hf. lia.
  - assert (0 <= sum_f_R0 f n) by (apply IH; intros i Hi; apply Hf; lia).
    assert (0 <= f (S n)) by (apply Hf; lia). lra.
Qed.

Lemma obs12_term_le_sum (f : nat -> R) (istar n : nat) :
  (forall i, (i <= n)%nat -> 0 <= f i) -> (istar <= n)%nat -> f istar <= sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intros Hf Hi.
  - assert (istar = 0%nat) by lia. subst. simpl. lra.
  - simpl. destruct (Nat.eq_dec istar (S n)) as [-> | Hne].
    + assert (0 <= sum_f_R0 f n) by (apply obs12_sum_nonneg; intros i Hi'; apply Hf; lia).
      lra.
    + assert (f istar <= sum_f_R0 f n) by (apply IH; [intros i Hi'; apply Hf; lia | lia]).
      assert (0 <= f (S n)) by (apply Hf; lia). lra.
Qed.

Theorem observacion12_off_target_bound (istar n : nat) (w : nat -> R)
    (Histar : (istar <= n)%nat) :
  (forall i, (i <= n)%nat -> 0 <= w i) ->
  sum_f_R0 w n = 1 ->
  wsq (delta istar) w n <= 1 - w istar.
Proof.
  intros Hw Hsum.
  rewrite (observacion12_aggregate_wedge_norm istar n w Histar).
  assert (Hle1 : forall i, (i <= n)%nat -> w i <= 1).
  { intros i Hi. rewrite <- Hsum. apply obs12_term_le_sum; assumption. }
  assert (Hf : forall i, (i <= n)%nat -> 0 <= w i - w i * w i).
  { intros i Hi. pose proof (Hw i Hi). pose proof (Hle1 i Hi). nra. }
  pose proof (obs12_term_le_sum (fun i => w i - w i * w i) istar n Hf Histar) as Ht.
  cbv beta in Ht.
  assert (Es : sum_f_R0 (fun i => w i - w i * w i) n = 1 - ip w w n).
  { unfold ip. rewrite <- Hsum.
    clear. induction n as [| m IHm]; simpl; [ring | rewrite IHm; ring]. }
  lra.
Qed.

(* ---- the entropy half (2026-10-25) ----
   Definition 2's softmax weights w_i = exp(alpha_i/T)/Z satisfy the free-energy identity
   H(w) = ln Z - <alpha>_w / T for ANY valences (softmax_entropy_free_energy): -ln w_i =
   ln Z - alpha_i/T. In Observacion 12's construction the valences are <delta_istar,
   delta_i> (o12val), so Z = e^(1/T) + (m-1) and everything is exact
   (observacion12_entropy_collapse): eps := 1 - w_istar <= (m-1) e^(-1/T) (the gap is
   g = 1), the degree-2 norm satisfies (m-1) ||.||^2 = eps^2, and H(w) = ln(1+r) + eps/T
   with r = (m-1) e^(-1/T), so eps/T <= H(w) <= r (1 + 1/T). Same mass, but H carries an
   extra 1/T: it collapses with the same exponent and is NOT O(e^(-1/T)). *)

(* ---- the softmax weights of Definition 2 and their entropy, for any valences ---- *)

Definition smZ (alpha : nat -> R) (T : R) (n : nat) : R :=
  sum_f_R0 (fun i => exp (alpha i / T)) n.
Definition smw (alpha : nat -> R) (T : R) (n i : nat) : R :=
  exp (alpha i / T) / smZ alpha T n.
Definition smH (alpha : nat -> R) (T : R) (n : nat) : R :=
  - sum_f_R0 (fun i => smw alpha T n i * ln (smw alpha T n i)) n.

Lemma smZ_pos (alpha : nat -> R) (T : R) (n : nat) : 0 < smZ alpha T n.
Proof.
  unfold smZ. induction n as [|n IH]; simpl; [apply exp_pos |].
  pose proof (exp_pos (alpha (S n) / T)). lra.
Qed.

Lemma smw_pos (alpha : nat -> R) (T : R) (n i : nat) : 0 < smw alpha T n i.
Proof.
  unfold smw, Rdiv. apply Rmult_lt_0_compat; [apply exp_pos |].
  apply Rinv_0_lt_compat, smZ_pos.
Qed.

Lemma sm_sum_scal_r (f : nat -> R) (c : R) (n : nat) :
  sum_f_R0 (fun i => f i * c) n = sum_f_R0 f n * c.
Proof. induction n as [|n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma sm_sum_sub (f g : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f i - g i) n = sum_f_R0 f n - sum_f_R0 g n.
Proof. induction n as [|n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma smw_sum (alpha : nat -> R) (T : R) (n : nat) : sum_f_R0 (smw alpha T n) n = 1.
Proof.
  assert (HZ := smZ_pos alpha T n).
  unfold smw.
  rewrite (sum_eq (fun i => exp (alpha i / T) / smZ alpha T n)
                  (fun i => exp (alpha i / T) * / smZ alpha T n) n)
    by (intros; reflexivity).
  rewrite (sm_sum_scal_r (fun i => exp (alpha i / T)) (/ smZ alpha T n) n).
  change (sum_f_R0 (fun i => exp (alpha i / T)) n) with (smZ alpha T n).
  field. lra.
Qed.

Lemma ln_smw (alpha : nat -> R) (T : R) (n i : nat) :
  ln (smw alpha T n i) = alpha i / T - ln (smZ alpha T n).
Proof.
  assert (HZ := smZ_pos alpha T n).
  unfold smw, Rdiv.
  rewrite ln_mult; [| apply exp_pos | apply Rinv_0_lt_compat; exact HZ].
  rewrite ln_exp, ln_Rinv by exact HZ. ring.
Qed.

(* the free-energy identity: H(w) = ln Z - <alpha>_w / T, for every choice of valences *)
Theorem softmax_entropy_free_energy (alpha : nat -> R) (T : R) (n : nat) :
  smH alpha T n = ln (smZ alpha T n) - sum_f_R0 (fun i => smw alpha T n i * alpha i) n / T.
Proof.
  unfold smH.
  rewrite (sum_eq (fun i => smw alpha T n i * ln (smw alpha T n i))
                  (fun i => smw alpha T n i * alpha i * / T
                            - smw alpha T n i * ln (smZ alpha T n)) n)
    by (intros i Hi; rewrite ln_smw; unfold Rdiv; ring).
  rewrite sm_sum_sub.
  rewrite (sm_sum_scal_r (fun i => smw alpha T n i * alpha i) (/ T) n).
  rewrite (sm_sum_scal_r (smw alpha T n) (ln (smZ alpha T n)) n), smw_sum.
  unfold Rdiv. ring.
Qed.

(* ---- Observacion 12's construction: one-hot keys C_i = delta_i, query N = delta_istar ---- *)

Section OneHot.
Variables (istar n : nat) (T : R).
Hypothesis Histar : (istar <= n)%nat.
Hypothesis T_pos : 0 < T.

(* Definition 2's valence <N, C_i> *)
Definition o12val (i : nat) : R := ip (delta istar) (delta i) n.
Definition o12oh (i : nat) : R := delta istar i.
Definition o12E : R := exp (/ T).
Definition o12r : R := INR n * exp (- / T).
Definition o12eps : R := 1 - smw o12val T n istar.

Lemma o12_delta_cases (i : nat) : delta istar i = 1 \/ delta istar i = 0.
Proof. unfold delta. destruct (Nat.eq_dec i istar); auto. Qed.

Lemma o12val_is_oh (i : nat) : (i <= n)%nat -> o12val i = o12oh i.
Proof.
  intro Hi. unfold o12val, o12oh.
  destruct (Nat.eq_dec i istar) as [-> | Hne].
  - rewrite delta_diag. apply ip_delta_self. exact Histar.
  - rewrite (delta_offdiag istar i Hne). apply ip_delta_diff. intro H. apply Hne. symmetry. exact H.
Qed.

Lemma smZ_ext (a b : nat -> R) : (forall i, (i <= n)%nat -> a i = b i) -> smZ a T n = smZ b T n.
Proof. intro H. unfold smZ. apply sum_eq. intros i Hi. rewrite (H i Hi). reflexivity. Qed.

Lemma smw_ext (a b : nat -> R) (i : nat) : (forall j, (j <= n)%nat -> a j = b j) -> (i <= n)%nat ->
  smw a T n i = smw b T n i.
Proof. intros H Hi. unfold smw. rewrite (smZ_ext a b H), (H i Hi). reflexivity. Qed.

Lemma smH_ext (a b : nat -> R) : (forall i, (i <= n)%nat -> a i = b i) -> smH a T n = smH b T n.
Proof.
  intro H. unfold smH. f_equal. apply sum_eq. intros i Hi.
  rewrite (smw_ext a b i H Hi). reflexivity.
Qed.

Lemma exp_oh (i : nat) : exp (o12oh i / T) = 1 + (o12E - 1) * o12oh i.
Proof.
  unfold o12oh, o12E. destruct (o12_delta_cases i) as [H | H]; rewrite H.
  - unfold Rdiv. rewrite Rmult_1_l. ring.
  - unfold Rdiv. rewrite Rmult_0_l, exp_0. ring.
Qed.

Lemma sum_affine_oh (k q : R) :
  sum_f_R0 (fun i => k * (1 + q * o12oh i)) n = k * (INR (S n) + q).
Proof.
  rewrite (sum_eq (fun i => k * (1 + q * o12oh i)) (fun i => k + delta istar i * (k * q)) n)
    by (intros; unfold o12oh; ring).
  rewrite plus_sum, sum_cte.
  pose proof (ip_delta_left istar n (fun _ => k * q) Histar) as Hd. unfold ip in Hd.
  rewrite Hd. ring.
Qed.

Lemma o12E_pos : 0 < o12E.
Proof. apply exp_pos. Qed.

Lemma smZ_oh : smZ o12oh T n = INR n + o12E.
Proof.
  unfold smZ.
  rewrite (sum_eq (fun i => exp (o12oh i / T)) (fun i => 1 * (1 + (o12E - 1) * o12oh i)) n)
    by (intros; rewrite exp_oh; ring).
  rewrite sum_affine_oh, S_INR. ring.
Qed.

Lemma Zoh_pos : 0 < INR n + o12E.
Proof. pose proof (pos_INR n). pose proof o12E_pos. lra. Qed.

Lemma Zoh_neq : INR n + o12E <> 0.
Proof. pose proof Zoh_pos. lra. Qed.

Lemma smw_oh (i : nat) : smw o12oh T n i = (1 + (o12E - 1) * o12oh i) * / (INR n + o12E).
Proof. unfold smw. rewrite exp_oh, smZ_oh. reflexivity. Qed.

Lemma smw_oh_target : smw o12oh T n istar = o12E * / (INR n + o12E).
Proof. rewrite smw_oh. unfold o12oh. rewrite delta_diag. ring. Qed.

Lemma eps_formula : o12eps = INR n * / (INR n + o12E).
Proof.
  unfold o12eps. rewrite (smw_ext o12val o12oh istar o12val_is_oh Histar), smw_oh_target.
  field. exact Zoh_neq.
Qed.

Lemma o12E_inv : o12E * exp (- / T) = 1.
Proof. unfold o12E. rewrite exp_Ropp. field. apply Rgt_not_eq, exp_pos. Qed.

Lemma Z_factor : INR n + o12E = o12E * (1 + o12r).
Proof.
  unfold o12r. replace (o12E * (1 + INR n * exp (- / T))) with (o12E + INR n * (o12E * exp (- / T)))
    by ring.
  rewrite o12E_inv. ring.
Qed.

Lemma r_nonneg : 0 <= o12r.
Proof. unfold o12r. apply Rmult_le_pos; [apply pos_INR | apply Rlt_le, exp_pos]. Qed.

Lemma expm_inv : exp (- / T) = / o12E.
Proof. unfold o12E. apply exp_Ropp. Qed.

Lemma eps_times : o12eps * (1 + o12r) = o12r.
Proof.
  rewrite eps_formula, Z_factor.
  pose proof o12E_pos. pose proof r_nonneg.
  assert (Hne : 1 + o12r <> 0) by lra.
  unfold o12r in *. rewrite expm_inv in *.
  assert (HE0 : o12E <> 0) by lra.
  assert (HEn : o12E + INR n <> 0) by (pose proof (pos_INR n); lra).
  assert (HnE : INR n + o12E <> 0) by (pose proof (pos_INR n); lra).
  field; repeat split; assumption.
Qed.

Lemma one_r_pos : 0 < 1 + o12r.
Proof. pose proof r_nonneg. lra. Qed.

Lemma ln_Z_oh : ln (INR n + o12E) = / T + ln (1 + o12r).
Proof.
  rewrite Z_factor, ln_mult; [| exact o12E_pos | exact one_r_pos].
  unfold o12E. rewrite ln_exp. reflexivity.
Qed.

Lemma weighted_valence_oh : sum_f_R0 (fun i => smw o12oh T n i * o12oh i) n = smw o12oh T n istar.
Proof.
  rewrite (sum_eq (fun i => smw o12oh T n i * o12oh i) (fun i => delta istar i * smw o12oh T n i) n)
    by (intros; unfold o12oh; ring).
  exact (ip_delta_left istar n (smw o12oh T n) Histar).
Qed.

Lemma target_val_oh : smw o12val T n istar = smw o12oh T n istar.
Proof. exact (smw_ext o12val o12oh istar o12val_is_oh Histar). Qed.

Lemma entropy_exact : smH o12val T n = ln (1 + o12r) + o12eps / T.
Proof.
  rewrite (smH_ext o12val o12oh o12val_is_oh), softmax_entropy_free_energy.
  rewrite weighted_valence_oh, smZ_oh, ln_Z_oh.
  unfold o12eps. rewrite target_val_oh. unfold Rdiv. ring.
Qed.

Lemma eps_nonneg : 0 <= o12eps.
Proof.
  rewrite eps_formula. apply Rmult_le_pos; [apply pos_INR |].
  apply Rlt_le, Rinv_0_lt_compat, Zoh_pos.
Qed.

Lemma eps_le_r : o12eps <= o12r.
Proof.
  pose proof eps_times. pose proof eps_nonneg. pose proof r_nonneg.
  assert (0 <= o12eps * o12r) by (apply Rmult_le_pos; assumption). lra.
Qed.

Lemma ln_one_r_bounds : 0 <= ln (1 + o12r) <= o12r.
Proof.
  destruct (Rle_lt_or_eq_dec 0 o12r r_nonneg) as [Hp | H0].
  - split.
    + rewrite <- ln_1. left. apply ln_increasing; lra.
    + left. rewrite <- (ln_exp o12r) at 2. apply ln_increasing; [lra | apply exp_ineq1; (lra || (apply Rgt_not_eq; lra))].
  - rewrite <- H0. replace (1 + 0) with 1 by ring. rewrite ln_1. lra.
Qed.

Lemma oh_sq (i : nat) : o12oh i * o12oh i = o12oh i.
Proof. unfold o12oh. destruct (o12_delta_cases i) as [H | H]; rewrite H; ring. Qed.

Lemma ip_smw_oh :
  ip (smw o12oh T n) (smw o12oh T n) n
  = (/ (INR n + o12E) * / (INR n + o12E)) * (INR (S n) + (2 * (o12E - 1) + (o12E - 1) * (o12E - 1))).
Proof.
  unfold ip.
  rewrite (sum_eq (fun k => smw o12oh T n k * smw o12oh T n k)
             (fun k => (/ (INR n + o12E) * / (INR n + o12E))
                       * (1 + (2 * (o12E - 1) + (o12E - 1) * (o12E - 1)) * o12oh k)) n).
  - apply sum_affine_oh.
  - intros k Hk. rewrite smw_oh.
    replace ((1 + (o12E - 1) * o12oh k) * / (INR n + o12E) * ((1 + (o12E - 1) * o12oh k) * / (INR n + o12E)))
      with ((/ (INR n + o12E) * / (INR n + o12E))
            * (1 + 2 * (o12E - 1) * o12oh k + (o12E - 1) * (o12E - 1) * (o12oh k * o12oh k))) by ring.
    rewrite oh_sq. ring.
Qed.

Lemma wedge_exact : INR n * wsq (delta istar) (smw o12val T n) n = o12eps * o12eps.
Proof.
  rewrite (observacion12_aggregate_wedge_norm istar n (smw o12val T n) Histar).
  assert (Hip : ip (smw o12val T n) (smw o12val T n) n = ip (smw o12oh T n) (smw o12oh T n) n).
  { unfold ip. apply sum_eq. intros k Hk. rewrite (smw_ext o12val o12oh k o12val_is_oh Hk). reflexivity. }
  rewrite Hip, ip_smw_oh, target_val_oh, smw_oh_target, eps_formula, S_INR.
  field. exact Zoh_neq.
Qed.

(* Observacion 12, both halves, in its own construction: the SAME off-target mass
   eps = 1 - w_istar governs the degree-2 term and the entropy; eps <= (m-1) e^(-1/T)
   (g = 1 for one-hot keys); the degree-2 norm is exactly eps / sqrt(m-1); the entropy is
   exactly ln(1 + r) + eps / T, so it carries an extra factor 1/T: it collapses with the
   same exponent but is NOT O(e^(-1/T)). *)
Theorem observacion12_entropy_collapse :
  sum_f_R0 (smw o12val T n) n = 1 /\
  o12eps <= o12r /\
  INR n * wsq (delta istar) (smw o12val T n) n = o12eps * o12eps /\
  smH o12val T n = ln (1 + o12r) + o12eps / T /\
  o12eps / T <= smH o12val T n /\
  smH o12val T n <= o12r * (1 + / T).
Proof.
  pose proof ln_one_r_bounds as [Hl0 Hl1].
  pose proof eps_le_r as Her. pose proof eps_nonneg as He0.
  assert (HTi : 0 < / T) by (apply Rinv_0_lt_compat; exact T_pos).
  assert (Hq : o12eps / T <= o12r / T)
    by (unfold Rdiv; apply Rmult_le_compat_r; [lra | exact Her]).
  repeat split.
  - apply smw_sum.
  - exact Her.
  - exact wedge_exact.
  - exact entropy_exact.
  - rewrite entropy_exact. lra.
  - rewrite entropy_exact. unfold Rdiv in *.
    replace (o12r * (1 + / T)) with (o12r + o12r * / T) by ring. lra.
Qed.

End OneHot.
