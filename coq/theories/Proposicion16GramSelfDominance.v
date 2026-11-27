(**********************************************************************)
(* Proposicion16GramSelfDominance.v  (2026-10-25)                     *)
(*                                                                    *)
(* Proposicion 16 (orthonormality is not needed; the bivector sets    *)
(* the rate) and Proposicion 17 (the Kantorovich distance to the hard *)
(* shadow), read from Definicion 2.  With the query N = C_s of the    *)
(* Proposicion 1 construction the valences are alpha_k = <C_s, C_k>,  *)
(* the weights are softmax(alpha / T) (smw, the same Z(C) as in       *)
(* AggregateWedgeNormObservacion12.v) and b(T) = sum_k w_k V_k.       *)
(* Keys are ARBITRARY vectors of R^(d+1); m = n + 1 regions.          *)
(*                                                                    *)
(* Proposicion 16                                                     *)
(*  (i)   proposicion16_i: every key strictly self-dominates (g > 0)  *)
(*        IFF the CA bridge b(T) -> V_s holds at every key and for    *)
(*        every rule.  "If": an explicit T0 from e^(-g/T) < T/g, no   *)
(*        limit library.  "Only if": the binary rule V_s = 0, V_k = 1 *)
(*        misses by >= 1/2 at EVERY T (p16_witness_misses).  The      *)
(*        quantifier is over rules: for one fixed rule the "only if"  *)
(*        is false (proposicion16_fixed_rule_only_if_fails: equal     *)
(*        keys, constant rule).  proposicion16_i_alphabet: the same   *)
(*        iff over rules into any A with two distinct letters.        *)
(*        proposicion1_per_cell: one-hot keys, so Proposicion 1 per   *)
(*        cell is the case g = 1.                                     *)
(*        p16_unit_distinct_strict: distinct unit keys have g > 0,    *)
(*        without orthogonality; proposicion16_counterexample: the    *)
(*        paper's C1 = (1,0), C2 = (2,1/10), independent but not unit,*)
(*        with <C1,C1> < <C1,C2>.                                     *)
(*  (ii)  proposicion16_ii: |b(T) - V_s| <= 2 Vmax (m-1) e^(-g/T),    *)
(*        for every g that is a Gram gap (gap_at g; the paper's g,    *)
(*        a minimum over pairs, is one).  proposicion16_ii_wedge: for *)
(*        unit keys <a,a> - <a,b> >= 1/2 ||a wedge b||^2 (Lagrange's  *)
(*        identity of BivectorLagrange.v).                            *)
(*  (iii) proposicion16_iii: below T_star = g / ln(4 Vmax (m-1)/dA),  *)
(*        rounding b(T) to the nearest letter returns V_s exactly.    *)
(*        ln(...) > 0 is DERIVED, not assumed: it follows from one    *)
(*        virtue differing from V_s (dA <= 2 Vmax, m >= 2).  The      *)
(*        complementary case, all virtues equal, gives b(T) = V_s at  *)
(*        every T (proposicion16_iii_constant).                       *)
(*                                                                    *)
(* Proposicion 17                                                     *)
(*  (i)   proposicion17_i: every coupling of w(T) with the Dirac at s *)
(*        has cost sum_i w_i rho(i,s), so the infimum is attained     *)
(*        with no optimization gap; proposicion17_coupling_exists:    *)
(*        the set of couplings is not empty.                          *)
(*  (ii)  proposicion17_ii: d_rho(T) <= rho_max (m-1) e^(-g/T);       *)
(*        proposicion17_dominates: |b(T) - V_s| <= d_|.|(T);          *)
(*        proposicion17_sandwich: rho_min (1 - w_s) <= d_rho <=       *)
(*        rho_max (1 - w_s), the off-target mass of Observacion 12.   *)
(*        Of the metric axioms only rho(s,s) = 0 and rho >= 0 are     *)
(*        used.                                                       *)
(*                                                                    *)
(* Proposicion 18, analytic layer (section Proposicion18): with the  *)
(* union bound per step and E <= N P as hypotheses, the partial sums *)
(* of D_T are <= c/(1-c)^2 N^2 eps (proposicion18_partial_bound) and *)
(* D_T converges below that bound (proposicion18_converges), via the  *)
(* closed form of sum k c^k.  proposicion16_offtarget_mass gives the  *)
(* per-cell eps = (m-1) e^(-g/T).  NOT here: the probability model of  *)
(* the sampled chain (that its per-step divergence obeys the union  *)
(* bound); the project has no measure on trajectories.               *)
(* Coq.Reals + Lra + Lia; nothing admitted, no axioms of its own.    *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.AggregateWedgeNormObservacion12.
Open Scope R_scope.

(* ---------- generic finite-sum helpers ---------- *)

Lemma p16_sum_delta (f : nat -> R) (s n : nat) :
  (s <= n)%nat -> sum_f_R0 (fun k => delta s k * f k) n = f s.
Proof. intro Hs. pose proof (ip_delta_left s n f Hs) as H. unfold ip in H. exact H. Qed.

Lemma p16_delta_01 (s k : nat) : 0 <= delta s k <= 1.
Proof. unfold delta. destruct (Nat.eq_dec k s); lra. Qed.

Lemma p16_sum_off (f : nat -> R) (s n : nat) :
  (s <= n)%nat -> sum_f_R0 (fun k => f k * (1 - delta s k)) n = sum_f_R0 f n - f s.
Proof.
  intro Hs.
  rewrite (sum_eq (fun k => f k * (1 - delta s k)) (fun k => f k - delta s k * f k) n)
    by (intros; ring).
  rewrite sm_sum_sub, p16_sum_delta by exact Hs. reflexivity.
Qed.

(* a sum whose s-th term vanishes and whose other terms are at most c is at most n*c *)
Lemma p16_sum_offtarget (f : nat -> R) (c : R) (s n : nat) :
  (s <= n)%nat -> f s = 0 -> (forall k, (k <= n)%nat -> k <> s -> f k <= c) ->
  sum_f_R0 f n <= INR n * c.
Proof.
  intros Hs H0 Hc.
  apply Rle_trans with (sum_f_R0 (fun k => c * (1 - delta s k)) n).
  - apply sum_Rle. intros k Hk. destruct (Nat.eq_dec k s) as [-> | Hne].
    + rewrite H0, delta_diag. lra.
    + rewrite delta_offdiag by exact Hne. pose proof (Hc k Hk Hne). lra.
  - rewrite (p16_sum_off (fun _ => c) s n Hs), sum_cte, S_INR. lra.
Qed.

(* the k-th term of a nonnegative sum, and two distinct terms, are at most the sum *)
Lemma p16_two_terms_le_sum (f : nat -> R) (i j n : nat) :
  (forall k, (k <= n)%nat -> 0 <= f k) -> (i <= n)%nat -> (j <= n)%nat -> i <> j ->
  f i + f j <= sum_f_R0 f n.
Proof.
  intros Hf Hi Hj Hij.
  apply Rle_trans with (sum_f_R0 (fun k => delta i k * f k + delta j k * f k) n).
  - rewrite plus_sum, p16_sum_delta, p16_sum_delta by assumption. lra.
  - apply sum_Rle. intros k Hk. pose proof (Hf k Hk) as Hfk. unfold delta.
    destruct (Nat.eq_dec k i), (Nat.eq_dec k j); try lia; lra.
Qed.

(* an explicit finite minimum *)
Fixpoint p16_minR (f : nat -> R) (m : nat) : R :=
  match m with
  | O => f O
  | S m' => Rmin (p16_minR f m') (f (S m'))
  end.

Lemma p16_minR_le (f : nat -> R) (m k : nat) : (k <= m)%nat -> p16_minR f m <= f k.
Proof.
  induction m as [| m IH]; intro Hk; simpl.
  - assert (k = O) by lia. subst. lra.
  - destruct (Nat.eq_dec k (S m)) as [-> | Hne].
    + apply Rmin_r.
    + apply Rle_trans with (p16_minR f m); [apply Rmin_l | apply IH; lia].
Qed.

Lemma p16_minR_pos (f : nat -> R) (m : nat) :
  (forall k, (k <= m)%nat -> 0 < f k) -> 0 < p16_minR f m.
Proof.
  induction m as [| m IH]; intro Hf; simpl.
  - apply Hf. lia.
  - assert (0 < p16_minR f m) by (apply IH; intros; apply Hf; lia).
    assert (0 < f (S m)) by (apply Hf; lia).
    unfold Rmin. destruct (Rle_dec (p16_minR f m) (f (S m))); lra.
Qed.

(* e^{-g/T} < T/g, from e^x > 1 + x *)
Lemma p16_exp_neg_lt (g T : R) : 0 < g -> 0 < T -> exp (- g / T) < T / g.
Proof.
  intros Hg HT.
  assert (Hx : 0 < g / T) by (unfold Rdiv; apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]).
  assert (He : 1 + g / T < exp (g / T)) by (apply exp_ineq1; (lra || (apply Rgt_not_eq; lra))).
  assert (Hm : - g / T = - (g / T)) by (field; lra).
  rewrite Hm, exp_Ropp.
  assert (Hinv : T / g = / (g / T)) by (field; split; lra).
  rewrite Hinv. apply Rinv_lt_contravar; [apply Rmult_lt_0_compat; lra | lra].
Qed.

(* ---------- Proposicion 16 ---------- *)

Section Proposicion16.

Variables (n d : nat) (C : nat -> nat -> R).

(* valences of Definicion 2 with the query N = C_s *)
Definition p16a (s k : nat) : R := ip (C s) (C k) d.

(* b(T) of Definicion 2: sum_k w_k V_k, w = softmax(alpha / T) *)
Definition p16b (s : nat) (V : nat -> R) (T : R) : R :=
  sum_f_R0 (fun k => smw (p16a s) T n k * V k) n.

(* g is a Gram self-dominance gap: every key beats every other key by at least g *)
Definition gap_at (g : R) : Prop :=
  forall i j, (i <= n)%nat -> (j <= n)%nat -> i <> j -> ip (C i) (C j) d <= ip (C i) (C i) d - g.

Definition strict_self_dominance : Prop :=
  forall i j, (i <= n)%nat -> (j <= n)%nat -> i <> j -> ip (C i) (C j) d < ip (C i) (C i) d.

Lemma p16_weight_le_ratio (s k : nat) (T : R) :
  (s <= n)%nat -> 0 < T -> smw (p16a s) T n k <= exp ((p16a s k - p16a s s) / T).
Proof.
  intros Hs HT.
  assert (HZ : exp (p16a s s / T) <= smZ (p16a s) T n).
  { pose proof (obs12_term_le_sum (fun i => exp (p16a s i / T)) s n) as H. cbv beta in H.
    unfold smZ. apply H; [intros; apply Rlt_le, exp_pos | exact Hs]. }
  assert (Heq : exp ((p16a s k - p16a s s) / T) = exp (p16a s k / T) * / exp (p16a s s / T)).
  { rewrite <- exp_Ropp, <- exp_plus. f_equal. field. lra. }
  rewrite Heq. unfold smw.
  set (E1 := exp (p16a s k / T)). set (E2 := exp (p16a s s / T)). set (Z := smZ (p16a s) T n).
  assert (0 < E1) by apply exp_pos. assert (0 < E2) by apply exp_pos.
  unfold Rdiv. apply Rmult_le_compat_l; [lra |]. apply Rinv_le_contravar; assumption.
Qed.

Lemma p16_weight_gap (g : R) (s k : nat) (T : R) :
  gap_at g -> (s <= n)%nat -> (k <= n)%nat -> k <> s -> 0 < T ->
  smw (p16a s) T n k <= exp (- g / T).
Proof.
  intros Hgap Hs Hk Hks HT.
  apply Rle_trans with (exp ((p16a s k - p16a s s) / T)); [apply p16_weight_le_ratio; assumption |].
  assert (Hd : p16a s k - p16a s s <= - g).
  { unfold p16a. pose proof (Hgap s k Hs Hk (not_eq_sym Hks)). lra. }
  assert (Hq : (p16a s k - p16a s s) / T <= - g / T).
  { unfold Rdiv. apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; lra | lra]. }
  destruct (Rle_lt_or_eq_dec _ _ Hq) as [Hlt | Heq].
  - left. apply exp_increasing. exact Hlt.
  - right. rewrite Heq. reflexivity.
Qed.

Lemma p16_b_minus (s : nat) (V : nat -> R) (T : R) :
  p16b s V T - V s = sum_f_R0 (fun k => smw (p16a s) T n k * (V k - V s)) n.
Proof.
  unfold p16b.
  rewrite (sum_eq (fun k => smw (p16a s) T n k * (V k - V s))
                  (fun k => smw (p16a s) T n k * V k - smw (p16a s) T n k * V s) n)
    by (intros; ring).
  rewrite sm_sum_sub, (sm_sum_scal_r (smw (p16a s) T n) (V s) n), smw_sum. ring.
Qed.

(* the triangle step; for rho = |.| this is Proposicion 17's dominance |b - V_s| <= d_rho *)
Lemma p16_triangle (s : nat) (V : nat -> R) (T : R) :
  Rabs (p16b s V T - V s) <= sum_f_R0 (fun k => smw (p16a s) T n k * Rabs (V k - V s)) n.
Proof.
  rewrite p16_b_minus.
  apply Rle_trans with (sum_f_R0 (fun k => Rabs (smw (p16a s) T n k * (V k - V s))) n);
    [apply sum_f_R0_triangle |].
  apply sum_Rle. intros k Hk. rewrite Rabs_mult, (Rabs_pos_eq (smw (p16a s) T n k));
    [lra | left; apply smw_pos].
Qed.

(* (ii): |b(T) - V_s| <= 2 Vmax (m-1) e^{-g/T}, with m - 1 = n *)
Theorem proposicion16_ii (g Vmax : R) (s : nat) (V : nat -> R) (T : R) :
  gap_at g -> (s <= n)%nat -> 0 < T -> (forall k, (k <= n)%nat -> Rabs (V k) <= Vmax) ->
  Rabs (p16b s V T - V s) <= 2 * Vmax * INR n * exp (- g / T).
Proof.
  intros Hgap Hs HT HV.
  apply Rle_trans with (sum_f_R0 (fun k => smw (p16a s) T n k * Rabs (V k - V s)) n);
    [apply p16_triangle |].
  replace (2 * Vmax * INR n * exp (- g / T)) with (INR n * (exp (- g / T) * (2 * Vmax))) by ring.
  apply (p16_sum_offtarget _ _ s n); [exact Hs | cbv beta; unfold Rminus; rewrite Rplus_opp_r, Rabs_R0; ring |].
  intros k Hk Hks. cbv beta.
  assert (H1 : Rabs (V k - V s) <= 2 * Vmax).
  { unfold Rminus. apply Rle_trans with (Rabs (V k) + Rabs (- V s)); [apply Rabs_triang |].
    rewrite Rabs_Ropp. pose proof (HV k Hk). pose proof (HV s Hs). lra. }
  apply Rmult_le_compat; [left; apply smw_pos | apply Rabs_pos | | exact H1].
  apply (p16_weight_gap g s k T); assumption.
Qed.

(* the explicit Gram gap exists as soon as every key strictly self-dominates *)
Definition p16_pairgap (i j : nat) : R :=
  if Nat.eq_dec i j then 1 else ip (C i) (C i) d - ip (C i) (C j) d.

Lemma p16_strict_has_gap : strict_self_dominance -> exists g, 0 < g /\ gap_at g.
Proof.
  intro Hs.
  exists (p16_minR (fun i => p16_minR (p16_pairgap i) n) n). split.
  - apply p16_minR_pos. intros i Hi. apply p16_minR_pos. intros j Hj. unfold p16_pairgap.
    destruct (Nat.eq_dec i j) as [_ | Hne]; [lra |]. pose proof (Hs i j Hi Hj Hne). lra.
  - intros i j Hi Hj Hij.
    pose proof (p16_minR_le (fun i => p16_minR (p16_pairgap i) n) n i Hi) as H1. cbv beta in H1.
    pose proof (p16_minR_le (p16_pairgap i) n j Hj) as H2.
    assert (H3 : p16_pairgap i j = ip (C i) (C i) d - ip (C i) (C j) d).
    { unfold p16_pairgap. destruct (Nat.eq_dec i j) as [E | _]; [contradiction | reflexivity]. }
    lra.
Qed.

(* the CA bridge F_CA = lim_{T->0+} G_att(T) o enc at key s, for rule V *)
Definition p16_bridge (s : nat) (V : nat -> R) : Prop :=
  forall eps, 0 < eps -> exists T0, 0 < T0 /\
    forall T, 0 < T < T0 -> Rabs (p16b s V T - V s) < eps.

Lemma p16_bridge_from_gap (g : R) (s : nat) (V : nat -> R) :
  0 < g -> gap_at g -> (s <= n)%nat -> p16_bridge s V.
Proof.
  intros Hg Hgap Hs eps Heps.
  set (M := sum_f_R0 (fun k => Rabs (V k)) n).
  assert (HM : forall k, (k <= n)%nat -> Rabs (V k) <= M).
  { intros k Hk. pose proof (obs12_term_le_sum (fun k => Rabs (V k)) k n) as H. cbv beta in H.
    apply H; [intros; apply Rabs_pos | exact Hk]. }
  assert (HM0 : 0 <= M) by (apply Rle_trans with (Rabs (V s)); [apply Rabs_pos | apply HM; exact Hs]).
  set (K := 2 * M * INR n).
  assert (HK : 0 <= K) by (unfold K; pose proof (pos_INR n); apply Rmult_le_pos; [lra | exact H]).
  exists (eps * g / (K + 1)). split.
  - unfold Rdiv. apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat; lra | apply Rinv_0_lt_compat; lra].
  - intros T [HT HT0].
    apply Rle_lt_trans with (K * exp (- g / T)); [unfold K; apply proposicion16_ii; assumption |].
    assert (Hexp : exp (- g / T) < T / g) by (apply p16_exp_neg_lt; assumption).
    assert (H1 : K * exp (- g / T) <= K * (T / g)) by (apply Rmult_le_compat_l; lra).
    assert (H2 : (K + 1) * T < eps * g).
    { assert (HK1 : 0 < K + 1) by lra.
      apply Rmult_lt_compat_l with (r := K + 1) in HT0; [| exact HK1].
      replace ((K + 1) * (eps * g / (K + 1))) with (eps * g) in HT0 by (field; lra). exact HT0. }
    assert (H3 : K * (T / g) <= (K + 1) * T / g).
    { unfold Rdiv. assert (0 < / g) by (apply Rinv_0_lt_compat; lra).
      assert (0 <= T * / g) by (apply Rmult_le_pos; lra). nra. }
    assert (H4 : (K + 1) * T / g < eps).
    { apply Rmult_lt_reg_r with g; [exact Hg |].
      replace ((K + 1) * T / g * g) with ((K + 1) * T) by (field; lra). exact H2. }
    lra.
Qed.

(* (i), "if": strict self-dominance gives the bridge at every key, for EVERY rule *)
Theorem proposicion16_i_if :
  strict_self_dominance -> forall s V, (s <= n)%nat -> p16_bridge s V.
Proof.
  intros Hsd s V Hs. destruct (p16_strict_has_gap Hsd) as [g [Hg Hgap]].
  apply (p16_bridge_from_gap g); assumption.
Qed.

(* (i), "only if": if some key i does not strictly beat key j, the binary rule
   V_i = 0, V_k = 1 (k <> i) misses by at least 1/2 at EVERY temperature *)
Definition p16_witness_rule (i : nat) (k : nat) : R := if Nat.eq_dec k i then 0 else 1.

Lemma p16_witness_misses (i j : nat) (T : R) :
  (i <= n)%nat -> (j <= n)%nat -> i <> j -> ip (C i) (C i) d <= ip (C i) (C j) d -> 0 < T ->
  / 2 <= Rabs (p16b i (p16_witness_rule i) T - p16_witness_rule i i).
Proof.
  intros Hi Hj Hij Hle HT.
  assert (Hb : p16b i (p16_witness_rule i) T = 1 - smw (p16a i) T n i).
  { unfold p16b.
    rewrite (sum_eq (fun k => smw (p16a i) T n k * p16_witness_rule i k)
                    (fun k => smw (p16a i) T n k * (1 - delta i k)) n).
    - rewrite (p16_sum_off (smw (p16a i) T n) i n Hi), smw_sum. reflexivity.
    - intros k Hk. unfold p16_witness_rule. destruct (Nat.eq_dec k i) as [-> | Hne].
      + rewrite delta_diag. ring.
      + rewrite delta_offdiag by exact Hne. ring. }
  assert (Hwij : smw (p16a i) T n i <= smw (p16a i) T n j).
  { unfold smw, p16a. assert (HZ := smZ_pos (fun k => ip (C i) (C k) d) T n).
    unfold Rdiv. apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; exact HZ |].
    assert (Hq : ip (C i) (C i) d * / T <= ip (C i) (C j) d * / T).
    { apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; lra | exact Hle]. }
    destruct (Rle_lt_or_eq_dec _ _ Hq) as [Hlt | Heq].
    - left. apply exp_increasing. exact Hlt.
    - right. rewrite Heq. reflexivity. }
  assert (Hsum : smw (p16a i) T n i + smw (p16a i) T n j <= 1).
  { rewrite <- (smw_sum (p16a i) T n). apply p16_two_terms_le_sum; try assumption.
    intros; left; apply smw_pos. }
  assert (Hv : p16_witness_rule i i = 0).
  { unfold p16_witness_rule. destruct (Nat.eq_dec i i) as [_ | E]; [reflexivity | contradiction]. }
  rewrite Hb, Hv, Rminus_0_r, Rabs_pos_eq; lra.
Qed.

Theorem proposicion16_i_only_if :
  (forall s V, (s <= n)%nat -> p16_bridge s V) -> strict_self_dominance.
Proof.
  intros Hbr i j Hi Hj Hij.
  destruct (Rlt_dec (ip (C i) (C j) d) (ip (C i) (C i) d)) as [Hlt | Hge]; [exact Hlt | exfalso].
  apply Rnot_lt_le in Hge.
  destruct (Hbr i (p16_witness_rule i) Hi (/ 2)) as [T0 [HT0 HT]]; [lra |].
  assert (Hh : 0 < T0 / 2 < T0) by lra.
  pose proof (HT (T0 / 2) Hh) as Hlt.
  pose proof (p16_witness_misses i j (T0 / 2) Hi Hj Hij Hge (proj1 Hh)). lra.
Qed.

Theorem proposicion16_i :
  strict_self_dominance <-> (forall s V, (s <= n)%nat -> p16_bridge s V).
Proof. split; [apply proposicion16_i_if | apply proposicion16_i_only_if]. Qed.

(* (i) for an alphabet A: the "only if" needs only two distinct letters a, a' of A.
   With one letter every rule is constant and the "only if" fails. *)
Lemma p16_selfweight_half (i j : nat) (T : R) :
  (i <= n)%nat -> (j <= n)%nat -> i <> j -> ip (C i) (C i) d <= ip (C i) (C j) d -> 0 < T ->
  smw (p16a i) T n i <= / 2.
Proof.
  intros Hi Hj Hij Hle HT.
  assert (Hwij : smw (p16a i) T n i <= smw (p16a i) T n j).
  { unfold smw, p16a. assert (HZ := smZ_pos (fun k => ip (C i) (C k) d) T n).
    unfold Rdiv. apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; exact HZ |].
    assert (Hq : ip (C i) (C i) d * / T <= ip (C i) (C j) d * / T).
    { apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; lra | exact Hle]. }
    destruct (Rle_lt_or_eq_dec _ _ Hq) as [Hlt | Heq].
    - left. apply exp_increasing. exact Hlt.
    - right. rewrite Heq. reflexivity. }
  assert (Hsum : smw (p16a i) T n i + smw (p16a i) T n j <= 1).
  { rewrite <- (smw_sum (p16a i) T n). apply p16_two_terms_le_sum; try assumption.
    intros; left; apply smw_pos. }
  lra.
Qed.

(* the two-letter witness: V_i = a, every other virtue a' *)
Definition p16_letter_rule (a a' : R) (i k : nat) : R := a' + (a - a') * delta i k.

Lemma p16_letter_b (a a' : R) (i : nat) (T : R) : (i <= n)%nat ->
  p16b i (p16_letter_rule a a' i) T = a' + (a - a') * smw (p16a i) T n i.
Proof.
  intro Hi. unfold p16b, p16_letter_rule.
  rewrite (sum_eq (fun k => smw (p16a i) T n k * (a' + (a - a') * delta i k))
                  (fun k => smw (p16a i) T n k * a' +
                            (delta i k * smw (p16a i) T n k) * (a - a')) n)
    by (intros; ring).
  rewrite plus_sum, <- scal_sum, <- scal_sum, smw_sum,
          (p16_sum_delta (smw (p16a i) T n) i n Hi). ring.
Qed.

(* (i), "only if", for an alphabet A with two distinct letters a, a' *)
Theorem proposicion16_i_alphabet (inA : R -> Prop) (a a' : R) :
  inA a -> inA a' -> a <> a' ->
  (strict_self_dominance <->
   (forall s V, (s <= n)%nat -> (forall k, inA (V k)) -> p16_bridge s V)).
Proof.
  intros Ha Ha' Hne. split.
  - intros Hsd s V Hs _. apply proposicion16_i_if; assumption.
  - intros Hbr i j Hi Hj Hij.
    destruct (Rlt_dec (ip (C i) (C j) d) (ip (C i) (C i) d)) as [Hlt | Hge]; [exact Hlt | exfalso].
    apply Rnot_lt_le in Hge.
    assert (Hgap : 0 < Rabs (a' - a)) by (apply Rabs_pos_lt; lra).
    assert (HinA : forall k, inA (p16_letter_rule a a' i k)).
    { intro k. unfold p16_letter_rule, delta. destruct (Nat.eq_dec k i).
      - replace (a' + (a - a') * 1) with a by ring. exact Ha.
      - replace (a' + (a - a') * 0) with a' by ring. exact Ha'. }
    destruct (Hbr i (p16_letter_rule a a' i) Hi HinA (Rabs (a' - a) / 2)) as [T0 [HT0 HT]]; [lra |].
    assert (Hh : 0 < T0 / 2 < T0) by lra.
    pose proof (HT (T0 / 2) Hh) as Hlt.
    pose proof (p16_selfweight_half i j (T0 / 2) Hi Hj Hij Hge (proj1 Hh)) as Hw.
    pose proof (smw_pos (p16a i) (T0 / 2) n i) as Hw0.
    rewrite (p16_letter_b a a' i (T0 / 2) Hi) in Hlt.
    assert (Hv : p16_letter_rule a a' i i = a).
    { unfold p16_letter_rule. rewrite delta_diag. ring. }
    rewrite Hv in Hlt.
    replace (a' + (a - a') * smw (p16a i) (T0 / 2) n i - a)
      with ((a' - a) * (1 - smw (p16a i) (T0 / 2) n i)) in Hlt by ring.
    rewrite Rabs_mult, (Rabs_pos_eq (1 - _)) in Hlt by lra.
    assert (Rabs (a' - a) / 2 <= Rabs (a' - a) * (1 - smw (p16a i) (T0 / 2) n i)) by nra.
    lra.
Qed.

(* (iii): rounding to the nearest letter is exact below T* = g / ln(4 Vmax (m-1) / delta_A).
   ln(...) > 0 is not assumed: it follows as soon as some virtue differs from V_s. *)
Theorem proposicion16_iii (g Vmax dA : R) (inA : R -> Prop) (s : nat) (V : nat -> R) (T : R) :
  gap_at g -> 0 < g -> (s <= n)%nat -> 0 < T ->
  (forall k, (k <= n)%nat -> Rabs (V k) <= Vmax) ->
  (forall k, (k <= n)%nat -> inA (V k)) ->
  0 < dA -> (forall a a', inA a -> inA a' -> a <> a' -> dA <= Rabs (a - a')) ->
  (exists k, (k <= n)%nat /\ V k <> V s) ->
  T < g / ln (4 * Vmax * INR n / dA) ->
  1 < 4 * Vmax * INR n / dA /\
  forall a, inA a -> a <> V s -> Rabs (p16b s V T - V s) < Rabs (p16b s V T - a).
Proof.
  intros Hgap Hg Hs HT HV HA HdA Hsep [k [Hk Hks]] HTs.
  assert (Hnk : k <> s) by (intro E; subst; contradiction).
  assert (Hn1 : 1 <= INR n).
  { replace 1 with (INR 1) by reflexivity. apply le_INR.
    destruct (Nat.eq_dec k O); destruct (Nat.eq_dec s O); lia. }
  assert (HdV : dA <= 2 * Vmax).
  { apply Rle_trans with (Rabs (V k - V s)); [apply Hsep; auto |].
    unfold Rminus. apply Rle_trans with (Rabs (V k) + Rabs (- V s)); [apply Rabs_triang |].
    rewrite Rabs_Ropp. pose proof (HV k Hk). pose proof (HV s Hs). lra. }
  assert (HVm : 0 < Vmax) by lra.
  set (L := 4 * Vmax * INR n / dA).
  assert (HL : 1 < L).
  { unfold L. apply Rmult_lt_reg_r with dA; [exact HdA |].
    replace (4 * Vmax * INR n / dA * dA) with (4 * Vmax * INR n) by (field; lra).
    assert (4 * Vmax <= 4 * Vmax * INR n) by (rewrite <- (Rmult_1_r (4 * Vmax)) at 1;
      apply Rmult_le_compat_l; lra). lra. }
  split; [exact HL |].
  assert (HlnL : 0 < ln L) by (rewrite <- ln_1; apply ln_increasing; lra).
  assert (HTl : T * ln L < g).
  { change (ln (4 * Vmax * INR n / dA)) with (ln L) in HTs.
    apply Rmult_lt_compat_r with (r := ln L) in HTs; [| exact HlnL].
    replace (g / ln L * ln L) with g in HTs by (field; lra). exact HTs. }
  assert (Hq : - g / T < - ln L).
  { apply Rmult_lt_reg_r with T; [exact HT |].
    replace (- g / T * T) with (- g) by (field; lra). lra. }
  assert (He : exp (- g / T) < / L).
  { rewrite <- (exp_ln L) by lra. rewrite <- exp_Ropp. apply exp_increasing. exact Hq. }
  assert (Hhalf : 2 * Vmax * INR n * / L = dA / 2) by (unfold L; field; split; lra).
  assert (Hb : Rabs (p16b s V T - V s) < dA / 2).
  { apply Rle_lt_trans with (2 * Vmax * INR n * exp (- g / T)); [apply proposicion16_ii; assumption |].
    rewrite <- Hhalf. apply Rmult_lt_compat_l; [| exact He].
    apply Rmult_lt_0_compat; lra. }
  intros a Ha Hne.
  assert (Hsa : dA <= Rabs (V s - a)) by (apply Hsep; auto).
  assert (Htri : Rabs (V s - a) <= Rabs (V s - p16b s V T) + Rabs (p16b s V T - a)).
  { replace (V s - a) with ((V s - p16b s V T) + (p16b s V T - a)) by ring. apply Rabs_triang. }
  rewrite (Rabs_minus_sym (V s) (p16b s V T)) in Htri. lra.
Qed.

(* the trivial complement of (iii): if every virtue equals V_s, b(T) = V_s at every T *)
Lemma proposicion16_iii_constant (s : nat) (V : nat -> R) (T : R) :
  (forall k, (k <= n)%nat -> V k = V s) -> p16b s V T = V s.
Proof.
  intro HV. assert (H := p16_b_minus s V T).
  rewrite (sum_eq _ (fun _ => 0) n) in H by (intros k Hk; rewrite (HV k Hk); ring).
  rewrite sum_cte in H. lra.
Qed.

(* the per-cell off-target mass of Observacion 12 is at most eps(T) = (m-1) e^{-g/T};
   this is the eps(T) that Proposicion 18 feeds into its union bound *)
Theorem proposicion16_offtarget_mass (g : R) (s : nat) (T : R) :
  gap_at g -> (s <= n)%nat -> 0 < T -> 1 - smw (p16a s) T n s <= INR n * exp (- g / T).
Proof.
  intros Hgap Hs HT.
  rewrite <- (smw_sum (p16a s) T n), <- (p16_sum_off (smw (p16a s) T n) s n Hs).
  apply (p16_sum_offtarget _ _ s n); [exact Hs | cbv beta; rewrite delta_diag; ring |].
  intros k Hk Hks. cbv beta. rewrite delta_offdiag by exact Hks.
  apply Rle_trans with (smw (p16a s) T n k); [right; ring |].
  apply (p16_weight_gap g s k T); assumption.
Qed.

(* ---------- Proposicion 17: the Kantorovich distance to the hard shadow ---------- *)

(* a coupling of w(T) (first marginal) with the Dirac at index s (second marginal) *)
Definition p17_coupling (s : nat) (T : R) (pi : nat -> nat -> R) : Prop :=
  (forall i j, (i <= n)%nat -> (j <= n)%nat -> 0 <= pi i j) /\
  (forall i, (i <= n)%nat -> sum_f_R0 (fun j => pi i j) n = smw (p16a s) T n i) /\
  (forall j, (j <= n)%nat -> sum_f_R0 (fun i => pi i j) n = delta s j).

Definition p17_cost (pi rho : nat -> nat -> R) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => pi i j * rho i j) n) n.

(* d_rho(T) of Proposicion 17(i): the cost of every coupling *)
Definition p17_d (s : nat) (rho : nat -> nat -> R) (T : R) : R :=
  sum_f_R0 (fun i => smw (p16a s) T n i * rho i s) n.

Lemma p17_single (f : nat -> R) (s : nat) :
  (s <= n)%nat -> (forall k, (k <= n)%nat -> k <> s -> f k = 0) -> sum_f_R0 f n = f s.
Proof.
  intros Hs Hf. rewrite <- (p16_sum_delta f s n Hs).
  apply sum_eq. intros k Hk. destruct (Nat.eq_dec k s) as [-> | Hne].
  - rewrite delta_diag. ring.
  - rewrite delta_offdiag, (Hf k Hk Hne) by exact Hne. ring.
Qed.

(* (i): the coupling set has one cost, so the infimum is attained with no optimization gap *)
Theorem proposicion17_i (s : nat) (T : R) (pi rho : nat -> nat -> R) :
  (s <= n)%nat -> p17_coupling s T pi -> p17_cost pi rho = p17_d s rho T.
Proof.
  intros Hs [Hpos [Hrow Hcol]].
  assert (Hz : forall i j, (i <= n)%nat -> (j <= n)%nat -> j <> s -> pi i j = 0).
  { intros i j Hi Hj Hjs.
    assert (Hc : sum_f_R0 (fun i => pi i j) n = 0) by (rewrite (Hcol j Hj), delta_offdiag by exact Hjs; reflexivity).
    exact (sum_nonneg_all_zero (fun i => pi i j) n (fun i Hi' => Hpos i j Hi' Hj) Hc i Hi). }
  unfold p17_cost, p17_d. apply sum_eq. intros i Hi.
  rewrite (p17_single (fun j => pi i j * rho i j) s Hs)
    by (intros k Hk Hks; rewrite (Hz i k Hi Hk Hks); ring).
  assert (Hpi : pi i s = smw (p16a s) T n i).
  { rewrite <- (Hrow i Hi). symmetry. apply (p17_single (fun j => pi i j) s Hs).
    intros k Hk Hks. exact (Hz i k Hi Hk Hks). }
  rewrite Hpi. reflexivity.
Qed.

(* the coupling set is not empty: w(T) times the Dirac *)
Theorem proposicion17_coupling_exists (s : nat) (T : R) :
  (s <= n)%nat -> p17_coupling s T (fun i j => smw (p16a s) T n i * delta s j).
Proof.
  intro Hs. split; [| split].
  - intros i j _ _. apply Rmult_le_pos; [left; apply smw_pos | apply p16_delta_01].
  - intros i Hi. cbv beta.
    rewrite (sum_eq _ (fun j => delta s j * smw (p16a s) T n i) n) by (intros; ring).
    apply (p16_sum_delta (fun _ => smw (p16a s) T n i) s n Hs).
  - intros j Hj. cbv beta.
    rewrite (sm_sum_scal_r (smw (p16a s) T n) (delta s j) n), smw_sum. ring.
Qed.

(* (ii): d_rho(T) <= rho_max (m-1) e^{-g/T} *)
Theorem proposicion17_ii (g rmax : R) (s : nat) (rho : nat -> nat -> R) (T : R) :
  gap_at g -> (s <= n)%nat -> 0 < T -> rho s s = 0 ->
  (forall k, (k <= n)%nat -> k <> s -> 0 <= rho k s <= rmax) ->
  p17_d s rho T <= rmax * INR n * exp (- g / T).
Proof.
  intros Hgap Hs HT H0 Hr. unfold p17_d.
  replace (rmax * INR n * exp (- g / T)) with (INR n * (exp (- g / T) * rmax)) by ring.
  apply (p16_sum_offtarget _ _ s n); [exact Hs | cbv beta; rewrite H0; ring |].
  intros k Hk Hks. cbv beta. destruct (Hr k Hk Hks) as [Hr0 Hr1].
  apply Rmult_le_compat; [left; apply smw_pos | exact Hr0 | | exact Hr1].
  apply (p16_weight_gap g s k T); assumption.
Qed.

(* (ii), dominance: for rho = |.|, |b(T) - V_s| <= d_|.|(T) *)
Theorem proposicion17_dominates (s : nat) (V : nat -> R) (T : R) :
  Rabs (p16b s V T - V s) <= p17_d s (fun i j => Rabs (V i - V j)) T.
Proof. apply p16_triangle. Qed.

(* the Nota: rho_min (1 - w_s) <= d_rho <= rho_max (1 - w_s), the off-target mass of Observacion 12 *)
Theorem proposicion17_sandwich (rmin rmax : R) (s : nat) (rho : nat -> nat -> R) (T : R) :
  (s <= n)%nat -> rho s s = 0 ->
  (forall k, (k <= n)%nat -> k <> s -> rmin <= rho k s <= rmax) ->
  rmin * (1 - smw (p16a s) T n s) <= p17_d s rho T <= rmax * (1 - smw (p16a s) T n s).
Proof.
  intros Hs H0 Hr.
  assert (Hoff : forall c, sum_f_R0 (fun k => smw (p16a s) T n k * c * (1 - delta s k)) n
                           = c * (1 - smw (p16a s) T n s)).
  { intro c. rewrite (p16_sum_off (fun k => smw (p16a s) T n k * c) s n Hs).
    rewrite (sm_sum_scal_r (smw (p16a s) T n) c n), smw_sum. ring. }
  assert (Hpt : forall k, (k <= n)%nat ->
      smw (p16a s) T n k * rmin * (1 - delta s k) <= smw (p16a s) T n k * rho k s <=
      smw (p16a s) T n k * rmax * (1 - delta s k)).
  { intros k Hk. assert (Hw : 0 < smw (p16a s) T n k) by apply smw_pos.
    destruct (Nat.eq_dec k s) as [-> | Hne].
    - rewrite delta_diag, H0. lra.
    - rewrite delta_offdiag by exact Hne. destruct (Hr k Hk Hne). split; nra. }
  unfold p17_d. split.
  - rewrite <- Hoff. apply sum_Rle. intros k Hk. apply (Hpt k Hk).
  - rewrite <- Hoff. apply sum_Rle. intros k Hk. apply (Hpt k Hk).
Qed.

End Proposicion16.

(* ---------- keys: unit keys, the bivector, and the non-unit counterexample ---------- *)

Lemma p16_ip_diff (a b : nat -> R) (m : nat) :
  sum_f_R0 (fun i => (a i - b i) * (a i - b i)) m = ip a a m - 2 * ip a b m + ip b b m.
Proof. unfold ip. induction m as [| m IH]; simpl; [ring | rewrite IH; ring]. Qed.

(* distinct unit vectors: <a,b> < 1 = <a,a>, so any family of distinct unit keys strictly
   self-dominates (g > 0) with no orthogonality *)
Lemma p16_unit_distinct_strict (a b : nat -> R) (d : nat) :
  ip a a d = 1 -> ip b b d = 1 -> (exists k, (k <= d)%nat /\ a k <> b k) -> ip a b d < 1.
Proof.
  intros Ha Hb [k [Hk Hne]].
  assert (Hpos : 0 < (a k - b k) * (a k - b k)).
  { assert (a k - b k <> 0) by lra. pose proof (Rsqr_pos_lt _ H) as Hs. unfold Rsqr in Hs. exact Hs. }
  pose proof (obs12_term_le_sum (fun i => (a i - b i) * (a i - b i)) k d) as Ht. cbv beta in Ht.
  assert (Hle : (a k - b k) * (a k - b k) <= sum_f_R0 (fun i => (a i - b i) * (a i - b i)) d).
  { apply Ht; [intros i _; pose proof (Rle_0_sqr (a i - b i)) as Hq; unfold Rsqr in Hq; exact Hq | exact Hk]. }
  rewrite p16_ip_diff, Ha, Hb in Hle. lra.
Qed.

(* (ii), bivector half: for unit keys, <a,a> - <a,b> >= 1/2 ||a /\ b||^2 *)
Lemma proposicion16_ii_wedge (a b : nat -> R) (d : nat) :
  ip a a d = 1 -> ip b b d = 1 -> / 2 * wsq a b d <= ip a a d - ip a b d.
Proof.
  intros Ha Hb. pose proof (lagrange_identity a b d) as HL. rewrite Ha, Hb in HL.
  pose proof (Rle_0_sqr (1 - ip a b d)) as Hq. unfold Rsqr in Hq. rewrite Ha. nra.
Qed.

(* the paper's counterexample: C1 = (1,0), C2 = (2, 1/10), linearly independent but not unit,
   and C1 is beaten by C2 on its own query: <C1,C1> = 1 < 2 = <C1,C2> *)
Definition p16_cex1 (k : nat) : R := match k with O => 1 | _ => 0 end.
Definition p16_cex2 (k : nat) : R := match k with O => 2 | _ => / 10 end.

Lemma proposicion16_counterexample :
  p16_cex1 0 * p16_cex2 1 - p16_cex1 1 * p16_cex2 0 <> 0 /\
  ip p16_cex1 p16_cex1 1 = 1 /\ ip p16_cex1 p16_cex2 1 = 2 /\
  ip p16_cex1 p16_cex1 1 < ip p16_cex1 p16_cex2 1.
Proof. unfold ip, p16_cex1, p16_cex2. simpl. repeat split; lra. Qed.

(* Proposicion 1, per cell: one-hot keys delta_i have gap 1, so 16(i) gives
   b(T) -> V_s at every neighbourhood s, for every rule *)
Theorem proposicion1_per_cell (n : nat) :
  forall s V, (s <= n)%nat -> p16_bridge n n delta s V.
Proof.
  apply proposicion16_i_if. intros i j Hi Hj Hij.
  rewrite (ip_delta_diff i j n Hij), (ip_delta_self i n Hi). lra.
Qed.

(* Proposicion 1, the fixed-temperature clause: at any T0 > 0 every softmax weight is
   positive, so for a binary rule that is not constant (some neighbourhood gives 0, some 1)
   the soft output lies strictly between 0 and 1 and equals the hard output nowhere. *)
Lemma p1_sum_nonneg (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f n.
Proof.
  induction n as [|n IH]; intro Hnn; simpl.
  - apply Hnn; lia.
  - assert (0 <= f (S n)) by (apply Hnn; lia).
    assert (0 <= sum_f_R0 f n) by (apply IH; intros i Hi; apply Hnn; lia). lra.
Qed.

Lemma p1_sum_pos_term (f : nat -> R) (n k : nat) :
  (forall i, (i <= n)%nat -> 0 <= f i) -> (k <= n)%nat -> 0 < f k -> 0 < sum_f_R0 f n.
Proof.
  induction n as [|n IH]; intros Hnn Hk Hfk.
  - simpl. assert (k = 0%nat) by lia. subst k. exact Hfk.
  - simpl. destruct (Nat.eq_dec k (S n)) as [E | E].
    + subst k.
      assert (0 <= sum_f_R0 f n) by (apply p1_sum_nonneg; intros i Hi; apply Hnn; lia).
      lra.
    + assert (0 < sum_f_R0 f n) by (apply IH; [intros i Hi; apply Hnn; lia | lia | exact Hfk]).
      assert (0 <= f (S n)) by (apply Hnn; lia). lra.
Qed.

Theorem proposicion1_no_fixed_temperature (n : nat) (s : nat) (V : nat -> R) (T : R) (j k : nat) :
  (j <= n)%nat -> (k <= n)%nat -> V j = 0 -> V k = 1 ->
  (forall i, (i <= n)%nat -> V i = 0 \/ V i = 1) ->
  0 < p16b n n delta s V T < 1.
Proof.
  intros Hj Hk Vj Vk H01. unfold p16b.
  set (w := smw (p16a n delta s) T n).
  assert (Hw : forall i, 0 < w i) by (intro i; apply smw_pos).
  assert (HV : forall i, (i <= n)%nat -> 0 <= V i <= 1)
    by (intros i Hi; destruct (H01 i Hi) as [-> | ->]; lra).
  split.
  - apply (p1_sum_pos_term _ n k).
    + intros i Hi. specialize (HV i Hi). specialize (Hw i). nra.
    + exact Hk.
    + rewrite Vk. specialize (Hw k). lra.
  - assert (Hs1 : sum_f_R0 w n = 1) by apply smw_sum.
    assert (Hpos : 0 < sum_f_R0 (fun i => w i * (1 - V i)) n).
    { apply (p1_sum_pos_term _ n j).
      + intros i Hi. specialize (HV i Hi). specialize (Hw i). nra.
      + exact Hj.
      + rewrite Vj. specialize (Hw j). lra. }
    assert (Hsplit : sum_f_R0 (fun i => w i * (1 - V i)) n
                     = sum_f_R0 w n - sum_f_R0 (fun i => w i * V i) n).
    { rewrite <- sm_sum_sub. apply sum_eq. intros i _. ring. }
    lra.
Qed.

(* (i), the quantifier is load-bearing: for ONE fixed rule the "only if" is false.
   Two equal keys (no self-dominance) and a constant rule: b(T) = V_s at every T,
   because the weights sum to 1 *)
Definition p16_flat (k i : nat) : R := 1.

Lemma proposicion16_fixed_rule_only_if_fails :
  ~ strict_self_dominance 1 0 p16_flat /\
  forall s, (s <= 1)%nat -> p16_bridge 1 0 p16_flat s (fun _ => 1).
Proof.
  split.
  - intro H. specialize (H 0%nat 1%nat ltac:(lia) ltac:(lia) ltac:(lia)).
    unfold ip, p16_flat in H. simpl in H. lra.
  - intros s Hs eps Heps. exists 1. split; [lra |]. intros T HT. unfold p16b.
    rewrite (sum_eq (fun k => smw (p16a 0 p16_flat s) T 1 k * 1)
                    (smw (p16a 0 p16_flat s) T 1) 1) by (intros; ring).
    rewrite smw_sum. replace (1 - 1) with 0 by ring. rewrite Rabs_R0. exact Heps.
Qed.


(* ---------- Proposicion 18: the analytic layer of the trajectory bound ---------- *)

(* sum_{k<=K} k c^k times (1-c)^2, in closed form *)
Lemma p18_weighted_geometric (c : R) (K : nat) :
  sum_f_R0 (fun k => INR k * c ^ k) K * ((1 - c) * (1 - c)) =
  c - (INR K + 1) * c ^ (S K) + INR K * c ^ (S (S K)).
Proof.
  induction K as [| K IH].
  - simpl. ring.
  - rewrite tech5, Rmult_plus_distr_r, IH, S_INR.
    replace (c ^ S (S K)) with (c * c * c ^ K) by (simpl; ring).
    replace (c ^ S K) with (c * c ^ K) by (simpl; ring).
    replace (c ^ S (S (S K))) with (c * c * c * c ^ K) by (simpl; ring).
    ring.
Qed.

Lemma p18_weighted_geometric_bound (c : R) (K : nat) :
  0 <= c < 1 -> sum_f_R0 (fun k => INR k * c ^ k) K <= c / ((1 - c) * (1 - c)).
Proof.
  intros [Hc0 Hc1].
  assert (Hq : 0 < (1 - c) * (1 - c)) by (apply Rmult_lt_0_compat; lra).
  apply Rmult_le_reg_r with ((1 - c) * (1 - c)); [exact Hq |].
  rewrite p18_weighted_geometric.
  replace (c / ((1 - c) * (1 - c)) * ((1 - c) * (1 - c))) with c by (field; lra).
  assert (Hp : 0 <= c ^ S K) by (apply pow_le; exact Hc0).
  assert (HK : 0 <= INR K) by apply pos_INR.
  replace (c ^ S (S K)) with (c * c ^ S K) by reflexivity.
  assert (H1 : INR K * (c * c ^ S K) <= INR K * c ^ S K).
  { apply Rmult_le_compat_l; [exact HK |]. rewrite <- (Rmult_1_l (c ^ S K)) at 2.
    apply Rmult_le_compat_r; lra. }
  lra.
Qed.

(* Proposicion 18, analytic layer.  P k bounds the probability that the soft orbit has
   left the hard one by step k, E k bounds E[rho_tab(X_k, Y_k)].  The two modelling facts
   of the proof -- the union bound over the N cells for one step, P(S k) <= P k + N eps,
   and E k <= N P k since rho_tab <= N -- are the hypotheses; eps is the per-cell
   off-target mass, bounded by (m-1) e^{-g/T} in proposicion16_offtarget_mass. *)
Section Proposicion18.

Variables (N eps c : R) (P E : nat -> R).

Definition p18_partial (K : nat) : R := sum_f_R0 (fun k => c ^ k * E k) K.

Lemma p18_divergence_linear (Hstep : forall k, P (S k) <= P k + N * eps) (H0 : P O = 0) :
  forall k, P k <= INR k * (N * eps).
Proof.
  induction k as [| k IH]; [rewrite H0; simpl; lra |].
  rewrite S_INR. pose proof (Hstep k). lra.
Qed.

Theorem proposicion18_partial_bound :
  0 <= N -> 0 <= eps -> 0 <= c < 1 ->
  P O = 0 -> (forall k, P (S k) <= P k + N * eps) ->
  (forall k, 0 <= E k <= N * P k) ->
  forall K, p18_partial K <= c / ((1 - c) * (1 - c)) * (N * N) * eps.
Proof.
  intros HN He Hc H0 Hstep HE K.
  pose proof (p18_divergence_linear Hstep H0) as HP.
  apply Rle_trans with (sum_f_R0 (fun k => INR k * c ^ k * (N * N * eps)) K).
  - unfold p18_partial. apply sum_Rle. intros k _.
    assert (Hck : 0 <= c ^ k) by (apply pow_le; lra).
    destruct (HE k) as [HE0 HE1].
    assert (Hk : E k <= N * (INR k * (N * eps))).
    { apply Rle_trans with (N * P k); [exact HE1 | apply Rmult_le_compat_l; [exact HN | apply HP]]. }
    replace (INR k * c ^ k * (N * N * eps)) with (c ^ k * (N * (INR k * (N * eps)))) by ring.
    apply Rmult_le_compat_l; assumption.
  - rewrite (sm_sum_scal_r (fun k => INR k * c ^ k) (N * N * eps) K).
    assert (HNN : 0 <= N * N * eps) by (apply Rmult_le_pos; [apply Rmult_le_pos |]; assumption).
    pose proof (p18_weighted_geometric_bound c K Hc) as HB.
    replace (c / ((1 - c) * (1 - c)) * (N * N) * eps) with (c / ((1 - c) * (1 - c)) * (N * N * eps)) by ring.
    apply Rmult_le_compat_r; assumption.
Qed.

(* D_T(c0) converges, and its value obeys the same bound *)
Theorem proposicion18_converges :
  0 <= N -> 0 <= eps -> 0 <= c < 1 ->
  P O = 0 -> (forall k, P (S k) <= P k + N * eps) ->
  (forall k, 0 <= E k <= N * P k) ->
  exists l, Un_cv p18_partial l /\ l <= c / ((1 - c) * (1 - c)) * (N * N) * eps.
Proof.
  intros HN He Hc H0 Hstep HE.
  set (B := c / ((1 - c) * (1 - c)) * (N * N) * eps).
  assert (Hb : forall K, p18_partial K <= B) by (intro K; apply proposicion18_partial_bound; assumption).
  assert (Hg : Un_growing p18_partial).
  { intro K. unfold p18_partial. rewrite tech5.
    assert (0 <= c ^ S K * E (S K)).
    { apply Rmult_le_pos; [apply pow_le; lra | apply (HE (S K))]. }
    lra. }
  assert (Hub : has_ub p18_partial).
  { exists B. intros x [K ->]. apply Hb. }
  destruct (growing_cv p18_partial Hg Hub) as [l Hl].
  exists l. split; [exact Hl |].
  destruct (Rle_dec l B) as [Hle | Hgt]; [exact Hle | exfalso].
  apply Rnot_le_lt in Hgt.
  destruct (Hl (l - B)) as [K0 HK0]; [lra |].
  pose proof (HK0 K0 (le_n K0)) as Hd. unfold R_dist in Hd.
  pose proof (Hb K0). apply Rabs_def2 in Hd. lra.
Qed.

End Proposicion18.
