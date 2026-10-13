(**********************************************************************)
(* SatiatedDelayedGeneralK.v                                          *)
(*                                                                    *)
(* General-k closure of the SATIATED-branch direction (c) begun in   *)
(* SatiatedDelayedCouplingLQ.v (k=1). For k in N, k >= 1:            *)
(*                                                                    *)
(*   k-step-lagged difference channel of the one-region satiated LQ  *)
(*   (two-link normalized dynamo p' = (1-rho)p + rho*e_-k,            *)
(*   e' = (1-rho)e + rho*p_-k, d = p - e):                           *)
(*     d' = (1-rho)*d - rho*d_-k                                      *)
(*   characteristic polynomial of the companion matrix:              *)
(*     lambda^(k+1) - (1-rho)*lambda^k + rho                          *)
(*                                                                    *)
(* Theorems (0 < rho, 1 <= k):                                        *)
(*   inside   : Cpow l (S k) = (1-rho)*Cpow l k - rho  ->  Cabs2 l<1 *)
(*     -- every root of the char poly is STRICTLY inside the unit    *)
(*        disk for 0 < rho < 1 (no Hopf crossing on the satiated     *)
(*        branch, all k >= 1), generalizing the k=1 file.            *)
(*   boundary : Cpow l (S k) = -1  (rho = 1)  ->  Cabs2 l = 1        *)
(*     -- at the endpoint rho = 1 roots lie ON the unit circle,      *)
(*        consistent with the k=1 result lambda^2 = -1.              *)
(*                                                                    *)
(* Dependency-free: Require Import Reals Lra only.                    *)
(**********************************************************************)

Require Import Reals Lra.

Open Scope R_scope.

(* ============================================================ *)
(* minimal complex pair                                            *)
(* ============================================================ *)

Definition Cplx := (R * R)%type.
Definition Cpnt (c : R) : Cplx := (c, 0).
Definition Cplus (a b : Cplx) : Cplx := (fst a + fst b, snd a + snd b).
Definition Cmult (a b : Cplx) : Cplx :=
  (fst a * fst b - snd a * snd b, fst a * snd b + snd a * fst b).
Definition Cscal (a : R) (z : Cplx) : Cplx := (a * fst z, a * snd z).
Definition Cabs2 (z : Cplx) : R := fst z * fst z + snd z * snd z.
Definition Cdoteq (a b : Cplx) : R := fst a * fst b + snd a * snd b.

Fixpoint Cpow (a : Cplx) (n : nat) : Cplx :=
  match n with
  | O => Cpnt 1
  | S m => Cmult a (Cpow a m)
  end.

Definition amp (z : Cplx) : R := sqrt (Cabs2 z).

(* ============================================================ *)
(* algebraic identities                                          *)
(* ============================================================ *)

Lemma cabs2_nonneg (z : Cplx) : 0 <= Cabs2 z.
Proof.
  unfold Cabs2.
  apply Rplus_le_le_0_compat.
  - exact (Rle_0_sqr (fst z)).
  - exact (Rle_0_sqr (snd z)).
Qed.

Lemma cabs2_pnt (c : R) : Cabs2 (Cpnt c) = c * c.
Proof. unfold Cabs2, Cpnt. cbn. ring. Qed.

Lemma cabs2_mul (a b : Cplx) : Cabs2 (Cmult a b) = Cabs2 a * Cabs2 b.
Proof.
  destruct a as [a1 a2]. destruct b as [b1 b2].
  unfold Cabs2, Cmult. cbn. ring.
Qed.

Lemma cabs2_add (a b : Cplx) :
  Cabs2 (Cplus a b) = Cabs2 a + Cabs2 b + 2 * Cdoteq a b.
Proof.
  destruct a as [a1 a2]. destruct b as [b1 b2].
  unfold Cabs2, Cplus, Cdoteq. cbn. ring.
Qed.

Lemma cabs2_scal (a : R) (z : Cplx) : Cabs2 (Cscal a z) = a * a * Cabs2 z.
Proof.
  destruct z as [z1 z2].
  unfold Cabs2, Cscal. cbn. ring.
Qed.

Lemma cdoteq_scal (a : R) (z w : Cplx) : Cdoteq (Cscal a z) w = a * Cdoteq z w.
Proof.
  destruct z as [z1 z2]. destruct w as [w1 w2].
  unfold Cdoteq, Cscal. cbn. ring.
Qed.

Lemma cdoteq_pnt (w : Cplx) (c : R) : Cdoteq w (Cpnt c) = c * fst w.
Proof.
  destruct w as [w1 w2].
  unfold Cdoteq, Cpnt. cbn. ring.
Qed.

(* ============================================================ *)
(* modulus / polar lemmas                                        *)
(* ============================================================ *)

Lemma amp_pos (z : Cplx) : 0 <= amp z.
Proof. unfold amp. apply sqrt_pos. Qed.

Lemma amp_mul_self (z : Cplx) : amp z * amp z = Cabs2 z.
Proof. unfold amp. apply sqrt_sqrt. apply cabs2_nonneg. Qed.

Lemma amp_pnt (c : R) : 0 <= c -> amp (Cpnt c) = c.
Proof.
  intros Hc.
  unfold amp.
  rewrite cabs2_pnt.
  change (c * c) with (Rsqr c).
  rewrite sqrt_Rsqr_abs.
  apply Rabs_right. apply Rle_ge. exact Hc.
Qed.

Lemma amp_pnt_minus (c : R) : 0 <= c -> amp (Cpnt (- c)) = c.
Proof.
  intros Hc.
  unfold amp.
  rewrite cabs2_pnt.
  replace ((- c) * (- c)) with (c * c) by ring.
  change (c * c) with (Rsqr c).
  rewrite sqrt_Rsqr_abs.
  apply Rabs_right. apply Rle_ge. exact Hc.
Qed.

Lemma amp_pnt_one : amp (Cpnt 1) = 1.
Proof. apply amp_pnt. lra. Qed.

Lemma amp_mul (a b : Cplx) : amp (Cmult a b) = amp a * amp b.
Proof.
  unfold amp.
  rewrite cabs2_mul.
  apply sqrt_mult_alt.
  apply cabs2_nonneg.
Qed.

Lemma amp_scal (a : R) (z : Cplx) : 0 <= a -> amp (Cscal a z) = a * amp z.
Proof.
  intros Ha.
  unfold amp.
  rewrite cabs2_scal.
  rewrite (sqrt_mult_alt (a * a) (Cabs2 z) (Rle_0_sqr a)).
  change (sqrt (a * a)) with (sqrt (Rsqr a)).
  rewrite sqrt_Rsqr_abs.
  rewrite (Rabs_right a (Rle_ge 0 a Ha)).
  reflexivity.
Qed.

Lemma amp_pow (l : Cplx) (n : nat) : amp (Cpow l n) = amp l ^ n.
Proof.
  induction n.
  - change (amp (Cpow l 0)) with (amp (Cpnt 1)).
    change (amp l ^ 0) with 1.
    exact amp_pnt_one.
  - change (amp (Cpow l (S n))) with (amp (Cmult l (Cpow l n))).
    rewrite amp_mul.
    rewrite IHn.
    change (amp l ^ S n) with (amp l * amp l ^ n).
    reflexivity.
Qed.

Lemma cmult_pnt_minus_one (l : Cplx) : Cmult l (Cpnt (- 1)) = Cscal (- 1) l.
Proof.
  destruct l as [a b].
  unfold Cmult, Cpnt, Cscal. cbn. f_equal; ring.
Qed.

Lemma cpow_pnt_one (k : nat) : Cpow (Cpnt 1) k = Cpnt 1.
Proof.
  induction k.
  - reflexivity.
  - change (Cpow (Cpnt 1) (S k)) with (Cmult (Cpnt 1) (Cpow (Cpnt 1) k)).
    rewrite IHk.
    unfold Cmult, Cpnt. cbn. f_equal; ring.
Qed.

(* Cauchy--Schwarz for the dot product, in modulus terms. *)
Lemma cdoteq_le_amp (a b : Cplx) : Cdoteq a b <= amp a * amp b.
Proof.
  apply Rle_trans with (Rabs (Cdoteq a b)).
  - apply Rle_abs.
  - assert (Hnz : amp a * amp b >= 0).
    { apply Rle_ge. apply Rmult_le_pos; apply amp_pos. }
    rewrite <- (Rabs_right (amp a * amp b) Hnz).
    apply Rsqr_le_abs_0.
    unfold Rsqr.
    assert (Hs : 0 <= amp a * amp a * (amp b * amp b) - Cdoteq a b * Cdoteq a b).
    { rewrite (amp_mul_self a). rewrite (amp_mul_self b).
      destruct a as [a1 a2]. destruct b as [b1 b2].
      unfold Cabs2, Cdoteq. cbn.
      replace ((a1 * a1 + a2 * a2) * (b1 * b1 + b2 * b2)
               - (a1 * b1 + a2 * b2) * (a1 * b1 + a2 * b2))
        with ((a1 * b2 - a2 * b1) * (a1 * b2 - a2 * b1)) by ring.
      apply Rle_0_sqr. }
    nra.
Qed.

(* ============================================================ *)
(* the satiated bound: |(1-rho)*w - rho|^2 <= ((1-rho)*|w|+rho)^2 *)
(* ============================================================ *)

Lemma cabs2_delayed_expand (rho : R) (l : Cplx) (k : nat) :
  Cabs2 (Cplus (Cscal (1 - rho) (Cpow l k)) (Cpnt (- rho)))
  = (1 - rho) * (1 - rho) * Cabs2 (Cpow l k)
    + Cabs2 (Cpnt (- rho))
    + 2 * ((1 - rho) * Cdoteq (Cpow l k) (Cpnt (- rho))).
Proof.
  rewrite cabs2_add.
  rewrite cabs2_scal.
  rewrite cdoteq_scal.
  reflexivity.
Qed.

Lemma cabs2_delayed_satiated_bound (rho : R) (l : Cplx) (k : nat) :
  0 <= rho -> rho <= 1 ->
  Cabs2 (Cplus (Cscal (1 - rho) (Cpow l k)) (Cpnt (- rho))) <=
  Rsqr ((1 - rho) * amp l ^ k + rho).
Proof.
  intros Hrho0 Hrho1.
  rewrite (cabs2_delayed_expand rho l k).
  assert (Hc : Cabs2 (Cpnt (- rho)) = rho * rho) by (rewrite cabs2_pnt; ring).
  rewrite Hc.
  assert (Hpow : Cabs2 (Cpow l k) = amp l ^ k * amp l ^ k).
  { rewrite <- (amp_mul_self (Cpow l k)). rewrite amp_pow. reflexivity. }
  rewrite Hpow.
  assert (Hcross : 2 * ((1 - rho) * Cdoteq (Cpow l k) (Cpnt (- rho)))
              <= 2 * ((1 - rho) * (amp l ^ k * rho))).
  { apply Rmult_le_compat_l; [lra |].
    apply Rmult_le_compat_l; [lra |].
    replace (amp l ^ k * rho) with (amp (Cpow l k) * amp (Cpnt (- rho))).
    - apply cdoteq_le_amp.
    - rewrite amp_pow. rewrite (amp_pnt_minus rho Hrho0). reflexivity. }
  unfold Rsqr.
  nra.
Qed.

(* ============================================================ *)
(* real power facts                                              *)
(* ============================================================ *)

Lemma pow_one (n : nat) : (1 : R) ^ n = 1.
Proof.
  induction n.
  - reflexivity.
  - change (1 ^ S n) with (1 * 1 ^ n).
    rewrite IHn. ring.
Qed.

Lemma t_ge_1_pow_ge (t : R) (n : nat) : 1 <= t -> 1 <= t ^ n.
Proof.
  intros Ht.
  induction n.
  - change (t ^ 0) with 1. exact (Rle_refl 1).
  - change (t ^ S n) with (t * t ^ n).
    apply Rle_trans with (t ^ n).
    + exact IHn.
    + apply Rle_trans with (1 * t ^ n).
      * rewrite Rmult_1_l. apply Rle_refl.
      * apply Rmult_le_compat_r; [apply pow_le; lra | exact Ht].
Qed.

Lemma pow_le_base (x : R) (m : nat) : 0 <= x -> x <= 1 -> x ^ (S m) <= x.
Proof.
  intros Hx0 Hx1.
  induction m.
  - change (x ^ 1) with (x * 1).
    rewrite Rmult_1_r.
    apply Rle_refl.
  - change (x ^ S (S m)) with (x * x ^ S m).
    apply Rle_trans with (x * x).
    + apply Rmult_le_compat_l; [exact Hx0 | exact IHm].
    + apply Rle_trans with (x * 1); [apply Rmult_le_compat_l; [exact Hx0 | exact Hx1] | rewrite Rmult_1_r; apply Rle_refl].
Qed.

Lemma pow_lt_one (x : R) (n : nat) :
  0 <= x -> x < 1 -> (0 < n)%nat -> x ^ n < 1.
Proof.
  intros Hx0 Hx1 Hn.
  destruct n as [|m].
  - exfalso. inversion Hn.
  - apply Rle_lt_trans with x.
    + apply pow_le_base; [exact Hx0 | apply Rlt_le; exact Hx1].
    + exact Hx1.
Qed.

Lemma pow_eq_1_nonneg (x : R) (n : nat) :
  0 <= x -> (0 < n)%nat -> x ^ n = 1 -> x = 1.
Proof.
  intros Hx0 Hn Hxn.
  apply Rle_antisym.
  - destruct (Rlt_le_dec 1 x) as [H1x | Hxle].
    + exfalso.
      assert (H : 1 < x ^ n) by (apply Rlt_pow_R1; [exact H1x | exact Hn]).
      lra.
    + exact Hxle.
  - destruct (Rlt_le_dec x 1) as [Hx1 | H1le].
    + exfalso.
      assert (H : x ^ n < 1) by (apply pow_lt_one; [exact Hx0 | exact Hx1 | exact Hn]).
      lra.
    + exact H1le.
Qed.

(* ============================================================ *)
(* polynomial inequalities on the modulus t := amp l             *)
(* ============================================================ *)

Lemma tri_poly_bound (rho t : R) (k : nat) :
  0 <= rho -> 1 <= t -> (1 - rho) * t ^ k + rho <= t ^ (S k).
Proof.
  intros Hrho0 Ht1.
  assert (Htk : 1 <= t ^ k) by (apply t_ge_1_pow_ge; exact Ht1).
  assert (Htgeq : t ^ k <= t * t ^ k).
  { apply Rle_trans with (t ^ k * 1).
    - replace (t ^ k * 1) with (t ^ k) by ring. apply Rle_refl.
    - replace (t * t ^ k) with (t ^ k * t) by ring.
      apply Rmult_le_compat_l; [apply pow_le; lra | exact Ht1]. }
  apply Rle_trans with (((1 - rho) + rho) * t ^ k).
  - replace (((1 - rho) + rho) * t ^ k) with ((1 - rho) * t ^ k + rho * t ^ k) by ring.
    apply Rplus_le_compat_l.
    apply Rle_trans with (rho * 1).
    * replace (rho * 1) with rho by ring. apply Rle_refl.
    * apply Rmult_le_compat_l; [exact Hrho0 | exact Htk].
  - change (t ^ S k) with (t * t ^ k).
    replace (((1 - rho) + rho) * t ^ k) with (t ^ k) by ring.
    exact Htgeq.
Qed.

Lemma tri_poly_eq_forces (rho t : R) (k : nat) :
  0 < rho -> (1 <= k)%nat -> 1 <= t ->
  t ^ (S k) = (1 - rho) * t ^ k + rho -> t = 1.
Proof.
  intros Hrho0 Hk Ht1 Heq.
  assert (Htk : 1 <= t ^ k) by (apply t_ge_1_pow_ge; exact Ht1).
  assert (Hkpos : 0 < t ^ k) by (apply Rlt_le_trans with 1; [exact Rlt_0_1 | exact Htk]).
  assert (Hmul : t * t ^ k = t ^ k).
  { apply Rle_antisym.
    - change (t * t ^ k) with (t ^ S k).
      rewrite Heq.
      apply Rle_trans with ((1 - rho) * t ^ k + rho * t ^ k).
      + apply Rplus_le_compat_l.
        apply Rle_trans with (rho * 1).
        * replace (rho * 1) with rho by ring. apply Rle_refl.
        * apply Rmult_le_compat_l; [lra | exact Htk].
      + replace ((1 - rho) * t ^ k + rho * t ^ k) with (t ^ k) by ring.
        apply Rle_refl.
    - rewrite <- (Rmult_1_l (t ^ k)) at 1.
      apply Rmult_le_compat_r.
      apply Rlt_le. exact Hkpos.
      exact Ht1.
  }
  apply Rmult_eq_reg_l with (r := t ^ k).
  - replace (t ^ k * t) with (t * t ^ k) by ring.
    replace (t ^ k * 1) with (t ^ k) by ring.
    exact Hmul.
  - apply Rgt_not_eq.
    lra.
Qed.

(* ============================================================ *)
(* boundary rho = 1: roots of lambda^(k+1) + 1 on the unit circle *)
(* ============================================================ *)

Theorem satiated_delay_general_k_boundary_roots_unit (l : Cplx) (k : nat) :
  (1 <= k)%nat -> Cpow l (S k) = Cpnt (- 1) -> Cabs2 l = 1.
Proof.
  intros Hk Heq.
  assert (Hself : amp l ^ S k * amp l ^ S k = Cabs2 (Cpow l (S k))).
  { rewrite <- (amp_mul_self (Cpow l (S k))). rewrite amp_pow. reflexivity. }
  assert (Hc : Cabs2 (Cpow l (S k)) = Cabs2 (Cpnt (- 1))) by (rewrite Heq; reflexivity).
  assert (Hrhs : Cabs2 (Cpnt (- 1)) = 1) by (rewrite cabs2_pnt; ring).
  rewrite <- Hself in Hc.
  rewrite Hrhs in Hc.
  assert (HR : Rsqr (amp l ^ S k) = Rsqr 1).
  { unfold Rsqr.
    rewrite Hc.
    ring. }
  assert (Habs : Rabs (amp l ^ S k) <= Rabs 1).
  { apply Rsqr_le_abs_0.
    rewrite HR. apply Rle_refl. }
  assert (Habs2 : Rabs 1 <= Rabs (amp l ^ S k)).
  { apply Rsqr_le_abs_0.
    rewrite <- HR. apply Rle_refl. }
  rewrite Rabs_R1 in Habs.
  rewrite Rabs_R1 in Habs2.
  assert (Hnz : 0 <= amp l ^ S k).
  { apply pow_le. apply amp_pos. }
  rewrite (Rabs_right (amp l ^ S k) (Rle_ge 0 (amp l ^ S k) Hnz)) in Habs.
  rewrite (Rabs_right (amp l ^ S k) (Rle_ge 0 (amp l ^ S k) Hnz)) in Habs2.
  assert (HeqN : amp l ^ S k = 1).
  { apply Rle_antisym; [exact Habs | exact Habs2]. }
  assert (Hamp1 : amp l = 1).
  { apply (pow_eq_1_nonneg (amp l) (S k)).
    - apply amp_pos.
    - apply le_n_S. exact (le_0_n k).
    - exact HeqN. }
  rewrite <- (amp_mul_self l).
  rewrite Hamp1.
  ring.
Qed.

(* ============================================================ *)
(* the strict-inside certificates (0 < rho < 1)                   *)
(* ============================================================ *)

Lemma root_unit_none (l : Cplx) (rho : R) (k : nat) :
  0 < rho -> rho < 1 ->
  Cpow l (S k) = Cplus (Cscal (1 - rho) (Cpow l k)) (Cpnt (- rho)) ->
  Cabs2 l = 1 -> False.
Proof.
  intros Hrho0 Hrho1 Heq Hc2.
  assert (Ht1 : amp l = 1).
  { unfold amp. rewrite Hc2. exact sqrt_1. }
  assert (Htk1 : amp l ^ k = 1).
  { rewrite Ht1. apply pow_one. }
  assert (HtS : amp l ^ S k = 1).
  { rewrite Ht1. apply pow_one. }
  assert (Hc3 : Cabs2 (Cplus (Cscal (1 - rho) (Cpow l k)) (Cpnt (- rho))) = 1).
  { apply Rle_antisym.
    - apply Rle_trans with (Rsqr ((1 - rho) * amp l ^ k + rho)).
      + apply cabs2_delayed_satiated_bound;
          [apply Rlt_le; exact Hrho0 | apply Rlt_le; exact Hrho1].
      + rewrite Htk1. unfold Rsqr. ring_simplify. lra.
    - rewrite <- Heq.
      rewrite <- (amp_mul_self (Cpow l (S k))).
      rewrite amp_pow.
      rewrite HtS.
      ring_simplify.
      lra.
  }
  assert (Hck1 : Cabs2 (Cpow l k) = 1).
  { rewrite <- (amp_mul_self (Cpow l k)).
    rewrite amp_pow.
    rewrite Htk1.
    ring. }
  assert (Hcrexp : (1 - rho) * (1 - rho) * Cabs2 (Cpow l k) + rho * rho
                   + 2 * ((1 - rho) * Cdoteq (Cpow l k) (Cpnt (- rho))) = 1).
  { rewrite (cabs2_delayed_expand rho l k) in Hc3.
    rewrite cabs2_pnt in Hc3.
    rewrite Hck1 in Hc3.
    nra. }
  assert (Hring : (1 - rho) * (1 - rho) + rho * rho + 2 * ((1 - rho) * rho) = 1).
  { ring. }
  assert (Hcross : 2 * ((1 - rho) * Cdoteq (Cpow l k) (Cpnt (- rho)))
                 = 2 * ((1 - rho) * rho)).
  { nra. }
  assert (Hxeq : Cdoteq (Cpow l k) (Cpnt (- rho)) = rho).
  {
    replace (2 * ((1 - rho) * Cdoteq (Cpow l k) (Cpnt (- rho))))
      with ((2 * (1 - rho)) * Cdoteq (Cpow l k) (Cpnt (- rho))) in Hcross by ring.
    replace (2 * ((1 - rho) * rho))
      with ((2 * (1 - rho)) * rho) in Hcross by ring.
    apply Rmult_eq_reg_l with (r := 2 * (1 - rho)).
    + exact Hcross.
    + lra.
  }
  assert (Hfu : fst (Cpow l k) = - 1).
  {
    rewrite cdoteq_pnt in Hxeq.
    replace ((- rho) * fst (Cpow l k)) with (rho * (- fst (Cpow l k))) in Hxeq by ring.
    assert (Hrho_ne : rho <> 0) by lra.
    assert (Hf0 : rho * fst (Cpow l k) = rho * (- 1)) by nra.
    apply Rmult_eq_reg_l with (r := rho); [exact Hf0 | exact Hrho_ne].
  }
  assert (Hcp : Cpow l k = Cpnt (- 1)).
  {
    destruct (Cpow l k) as [u v].
    cbn in Hfu.
    assert (Hv : v * v = 0).
    { unfold Cabs2 in Hck1. cbn in Hck1. rewrite Hfu in Hck1.
      ring_simplify in Hck1. lra. }
    assert (Hv0 : v = 0).
    { apply Rsqr_eq_0. unfold Rsqr. exact Hv. }
    unfold Cpnt. f_equal; [exact Hfu | exact Hv0].
  }
  assert (Hrhs : Cplus (Cscal (1 - rho) (Cpnt (- 1))) (Cpnt (- rho)) = Cpnt (- 1)).
  { unfold Cplus, Cscal, Cpnt. cbn. f_equal; ring. }
  rewrite Hcp in Heq.
  rewrite Hrhs in Heq.
  assert (Heq2 : Cmult l (Cpnt (- 1)) = Cpnt (- 1)).
  { change (Cpow l (S k)) with (Cmult l (Cpow l k)) in Heq.
    rewrite Hcp in Heq.
    exact Heq. }
  rewrite cmult_pnt_minus_one in Heq2.
  assert (Hl1 : l = Cpnt 1).
  {
    destruct l as [a b].
    unfold Cscal, Cpnt in Heq2. cbn in Heq2.
    injection Heq2 as Ha Hb.
    unfold Cpnt. f_equal.
    + lra.
    + lra.
  }
  assert (Hcp1 : Cpow l k = Cpnt 1).
  { rewrite Hl1. apply cpow_pnt_one. }
  rewrite Hcp in Hcp1.
  unfold Cpnt in Hcp1. cbn in Hcp1.
  apply (f_equal fst) in Hcp1.
  cbn in Hcp1.
  lra.
Qed.

Theorem satiated_delay_general_k_root_inside (l : Cplx) (rho : R) (k : nat) :
  0 < rho -> rho < 1 -> (1 <= k)%nat ->
  Cpow l (S k) = Cplus (Cscal (1 - rho) (Cpow l k)) (Cpnt (- rho)) ->
  Cabs2 l < 1.
Proof.
  intros Hrho0 Hrho1 Hk Heq.
  destruct (Rlt_le_dec (Cabs2 l) 1) as [Hlt | Hge].
  - exact Hlt.
  - exfalso.
    assert (Ht1le : 1 <= amp l).
    { unfold amp.
      replace 1 with (sqrt 1) by exact sqrt_1.
      apply sqrt_le_1; [lra | exact (cabs2_nonneg l) | exact Hge]. }
    assert (HeqT : amp l ^ S k = (1 - rho) * amp l ^ k + rho).
    { apply Rle_antisym.
      - assert (Heqc : Cabs2 (Cpow l (S k)) = Cabs2 (Cplus (Cscal (1 - rho) (Cpow l k)) (Cpnt (- rho)))).
        { rewrite Heq. reflexivity. }
        assert (Hdel : Cabs2 (Cplus (Cscal (1 - rho) (Cpow l k)) (Cpnt (- rho))) <= Rsqr ((1 - rho) * amp l ^ k + rho)).
        { apply cabs2_delayed_satiated_bound;
            [apply Rlt_le; exact Hrho0 | apply Rlt_le; exact Hrho1]. }
        assert (Hself : amp l ^ S k * amp l ^ S k = Cabs2 (Cpow l (S k))).
        { rewrite <- (amp_mul_self (Cpow l (S k))). rewrite amp_pow. reflexivity. }
        rewrite <- Heqc in Hdel.
        rewrite <- Hself in Hdel.
        assert (Hnonneg : 0 <= (1 - rho) * amp l ^ k + rho).
        { apply Rplus_le_le_0_compat.
          - apply Rmult_le_pos; [lra | apply pow_le; apply amp_pos].
          - lra. }
        assert (Habs : Rabs (amp l ^ S k) <= Rabs ((1 - rho) * amp l ^ k + rho)).
        { apply Rsqr_le_abs_0.
          change (amp l ^ S k * amp l ^ S k) with (Rsqr (amp l ^ S k)).
          exact Hdel. }
        rewrite (Rabs_right (amp l ^ S k) (Rle_ge 0 (amp l ^ S k) (pow_le (amp l) (S k) (amp_pos l)))) in Habs.
        rewrite (Rabs_right ((1 - rho) * amp l ^ k + rho) (Rle_ge 0 ((1 - rho) * amp l ^ k + rho) Hnonneg)) in Habs.
        exact Habs.
      - apply tri_poly_bound; [lra | exact Ht1le].
    }
    assert (Hamp1 : amp l = 1).
    { apply (tri_poly_eq_forces rho (amp l) k); [exact Hrho0 | exact Hk | exact Ht1le | exact HeqT]. }
    assert (Hc1 : Cabs2 l = 1).
    { rewrite <- (amp_mul_self l). rewrite Hamp1. ring. }
    apply (root_unit_none l rho k Hrho0 Hrho1 Heq Hc1).
Qed.

(* ============================================================ *)
(* bounded rho-perturbation robustness (bridges Observación 11bis's   *)
(* bounded-Delta mechanism onto this file's own scalar rho threshold: *)
(* satiated_delay_general_k_root_inside above is already stated for   *)
(* ARBITRARY rho in (0,1), not tied to one value from the exact       *)
(* satiated line -- so any V-perturbation of the one-channel LQ       *)
(* reduction that keeps the local rho inside an explicit margin of    *)
(* (0,1) is automatically covered, with no new spectral argument.)    *)
(* ============================================================ *)

Lemma rho_perturbed_in_open_interval (rho delta margin : R) :
  0 < rho -> rho < 1 -> 0 < margin -> margin <= rho -> margin <= 1 - rho ->
  Rabs delta < margin -> 0 < rho + delta < 1.
Proof.
  intros Hrho0 Hrho1 Hmarg Hm1 Hm2 Hdelta.
  apply Rabs_def2 in Hdelta.
  destruct Hdelta as [Hd1 Hd2].
  lra.
Qed.

Corollary satiated_delay_general_k_root_inside_perturbed
  (l : Cplx) (rho delta margin : R) (k : nat) :
  0 < rho -> rho < 1 -> 0 < margin -> margin <= rho -> margin <= 1 - rho ->
  Rabs delta < margin -> (1 <= k)%nat ->
  Cpow l (S k) = Cplus (Cscal (1 - (rho + delta)) (Cpow l k)) (Cpnt (- (rho + delta))) ->
  Cabs2 l < 1.
Proof.
  intros Hrho0 Hrho1 Hmarg Hm1 Hm2 Hdelta Hk Heq.
  assert (Hrange : 0 < rho + delta < 1)
    by (apply (rho_perturbed_in_open_interval rho delta margin); assumption).
  destruct Hrange as [Hr0 Hr1].
  exact (satiated_delay_general_k_root_inside l (rho + delta) k Hr0 Hr1 Hk Heq).
Qed.
