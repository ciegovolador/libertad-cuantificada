(**********************************************************************)
(* ZZZSatiatedDelayLyapunovK1.v                                       *)
(*                                                                    *)
(* The satiated-branch delayed difference channel of the one-region  *)
(* LQ closure (see SatiatedDelayedGeneralK.v), k = 1:                *)
(*                                                                    *)
(*     d_{t+1} = (1-rho)*d_t - rho*d_{t-1},    0 < rho < 1            *)
(*                                                                    *)
(* Roadmap/coupling-exploration item (c)'s named-open half: la       *)
(* cocoercividad habria que re-derivarla para el mapa aumentado.     *)
(* The by-hand check says the delay-augmented map is NOT a gradient: *)
(* its Jacobian [[1-rho,-rho],[1,0]] is symmetric only if rho = -1   *)
(* (augmented_map_not_gradient).  Cocoercivity (a gradient-flavoured *)
(* notion) therefore does not transfer; the correct analogue is a    *)
(* discrete Lyapunov certificate.  V below is (1+rho) times the      *)
(* clean 2-term form                                                  *)
(*   a^2 + rho^2*b^2 - [2*rho*(1-rho)/(1+rho)]*a*b                   *)
(* (rescaled so the certificate is a division-free polynomial, the   *)
(* required shape to run natively in the jsCoq/WASM bundle that      *)
(* cannot load the ring plugin):                                     *)
(*                                                                    *)
(*   V(a,b) := (1+rho)*a^2 + (1+rho)*rho^2*b^2 - 2*rho*(1-rho)*a*b   *)
(*                                                                    *)
(* Exact decrement (delay_map_lyapunov_decrement):                    *)
(*   V(d_{t+1},d_t) = V(d_t,d_{t-1}) - 4*rho*(1-rho)*d_t^2           *)
(* with coefficient > 0 for 0<rho<1 (delay_map_lyapunov_decreasing), *)
(* i.e. strict energy decay per step, telescoping to Sum d_t^2 < oo  *)
(* (monotone bounded V below by its quadratic-form definiteness --   *)
(* by-hand, same argument as Observacion 11's descent lemma) and     *)
(* d_t -> 0.  At rho = 1 the coefficient vanishes and V is exactly   *)
(* CONSERVED (delay_map_lyapunov_conserved_rho_eq_one):              *)
(* V = (1+rho)*(d_t^2 + d_{t-1}^2), the marginal 4-cycle already     *)
(* seen at the LQ level (lambda2_one_pair_on_unit_circle in          *)
(* SatiatedDelayedCouplingLQ.v).                                     *)
(*                                                                    *)
(* Two-step content (this extension's new half):                     *)
(*  1. The exact finite-horizon energy budget (telescoping, an       *)
(*     EQUALITY): for any trajectory d0=a, d1=map(a,b),              *)
(*     d_{t+2} = map(d_{t+1},d_t):                                   *)
(*     4*rho*(1-rho) * Sum_{t=0..N} d_{t+1}^2                        *)
(*       = V(d_1,d_0) - V(d_{N+2}, d_{N+1})                          *)
(*     (delay_map_lyapunov_energy_telescoping).  This makes the      *)
(*     monitored budget Sum d^2 <= V_0 / (4*rho*(1-rho)) a computed  *)
(*     identity out of the box, with only the V > 0 bound on the     *)
(*     terminal value left by-hand (same definiteness argument as    *)
(*     the header's Sum d_t^2 < oo line).                            *)
(*  2. The uniform two-step contraction                             *)
(*     V(z,w) <= (1 - 2*rho^4*(1-rho)) * V(a,b)                      *)
(*     (delay_map_lyapunov_two_step_contraction).  NOT a pointwise   *)
(*     geometric rate per step (the pointwise decrement only sees    *)
(*     d_t^2, not V_t); the rate is uniform over pairs of steps.     *)
(*     Derived from V <= 2(a^2+b^2) (lyapunov_state_upper) and       *)
(*     a^2 + map(a,b)^2 >= rho^3(a^2+b^2) (two_variable_form_pow3_   *)
(*     lower); both are sum-of-squares identities, stated as squares *)
(*     + Rmult_le_pos so the proofs stay ring/field-free for the     *)
(*     WASM bundle.                                                  *)
(*                                                                    *)
(* Scope: k=1 mechanized (the closed-form V is 2-dim and fits);      *)
(* general-k root-location is in SatiatedDelayedGeneralK.v; the      *)
(* closed-form Lyapunov for general k is not attempted here.         *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Definition SatiatedDelayV (rho a b : R) : R :=
  (1 + rho) * (a * a)
  + (1 + rho) * (rho * rho) * (b * b)
  - 2 * rho * (1 - rho) * a * b.

Definition SatiatedDelayMap (rho a b : R) : R :=
  (1 - rho) * a - rho * b.

Lemma delay_map_lyapunov_decrement (rho a b : R) :
  0 < rho -> rho < 1 ->
  SatiatedDelayV rho (SatiatedDelayMap rho a b) a
  = SatiatedDelayV rho a b - 4 * rho * (1 - rho) * (a * a).
Proof.
  intros Hrho0 Hrho1.
  unfold SatiatedDelayV, SatiatedDelayMap.
  nra.
Qed.

Lemma delay_map_lyapunov_decreasing (rho a b : R) :
  0 < rho -> rho < 1 ->
  SatiatedDelayV rho (SatiatedDelayMap rho a b) a
  <= SatiatedDelayV rho a b.
Proof.
  intros Hrho0 Hrho1.
  rewrite delay_map_lyapunov_decrement; [| exact Hrho0 | exact Hrho1].
  assert (Hrho1pos : 0 < 1 - rho) by lra.
  assert (Hcq : 0 <= 4 * rho * (1 - rho)).
  {
    assert (Hc1 : 0 <= 4 * rho).
    { apply Rmult_le_pos; [lra | apply Rlt_le; exact Hrho0]. }
    assert (Hc2 : 0 <= 1 - rho) by (apply Rlt_le; lra).
    apply Rmult_le_pos; [exact Hc1 | exact Hc2].
  }
  assert (H0 : 0 <= 4 * rho * (1 - rho) * (a * a)).
  {
    apply Rmult_le_pos; [exact Hcq | apply Rle_0_sqr].
  }
  nra.
Qed.

Lemma delay_map_lyapunov_conserved_rho_eq_one (a b : R) :
  SatiatedDelayV 1 (SatiatedDelayMap 1 a b) a = SatiatedDelayV 1 a b.
Proof.
  unfold SatiatedDelayV, SatiatedDelayMap.
  nra.
Qed.

Lemma augmented_map_not_gradient (rho : R) :
  0 < rho -> - rho <> 1.
Proof.
  intros Hrho0 Hc.
  nra.
Qed.

(* --- Two-step machinery:  square identities behind the quadratic   *)
(*     form bounds, stated as exact squares + Rmult_le_pos so the    *)
(*     proofs never need the ring plugin absent from the WASM bundle  *)
(*     (nra/lra only).                                                *)

Lemma two_variable_form_excess (rho u v : R) :
  u * u + SatiatedDelayMap rho u v * SatiatedDelayMap rho u v
  = (1 - rho + rho * rho) * (u * u) + (rho * rho * rho) * (v * v)
    + (1 - rho) * ((u - rho * v) * (u - rho * v)).
Proof.
  intros.
  unfold SatiatedDelayMap.
  nra.
Qed.

Lemma two_variable_form_lower (rho u v : R) :
  0 < rho -> rho < 1 ->
  u * u + SatiatedDelayMap rho u v * SatiatedDelayMap rho u v
  >= (1 - rho + rho * rho) * (u * u) + (rho * rho * rho) * (v * v).
Proof.
  intros Hrho0 Hrho1.
  rewrite two_variable_form_excess.
  assert (Hsq : 0 <= (1 - rho) * ((u - rho * v) * (u - rho * v))).
  {
    apply Rmult_le_pos; [ apply Rlt_le; lra | ].
    apply Rle_0_sqr.
  }
  nra.
Qed.

Lemma pow3_lower_combine (rho u v : R) :
  rho < 1 ->
  (1 - rho + rho * rho) * (u * u) + (rho * rho * rho) * (v * v)
  >= (rho * rho * rho) * (u * u + v * v).
Proof.
  intros Hrho1.
  assert (Hdiff : (1 - rho + rho * rho) * (u * u) + (rho * rho * rho) * (v * v)
                  - (rho * rho * rho) * (u * u + v * v)
                  = (1 - rho) * (1 + rho * rho) * (u * u)).
  { nra. }
  assert (Hpos : 0 <= (1 - rho) * (1 + rho * rho) * (u * u)).
  {
    apply Rmult_le_pos.
    - apply Rmult_le_pos; [ lra | apply Rplus_le_le_0_compat; [ lra | apply Rle_0_sqr ] ].
    - apply Rle_0_sqr.
  }
  assert (Hd0 : 0 <= (1 - rho + rho * rho) * (u * u) + (rho * rho * rho) * (v * v)
                    - (rho * rho * rho) * (u * u + v * v)) by (rewrite Hdiff; exact Hpos).
  nra.
Qed.

Lemma two_variable_form_pow3_lower (rho u v : R) :
  0 < rho -> rho < 1 ->
  u * u + SatiatedDelayMap rho u v * SatiatedDelayMap rho u v
  >= (rho * rho * rho) * (u * u + v * v).
Proof.
  intros Hrho0 Hrho1.
  apply Rge_trans with ((1 - rho + rho * rho) * (u * u) + (rho * rho * rho) * (v * v)).
  - exact (two_variable_form_lower rho u v Hrho0 Hrho1).
  - exact (pow3_lower_combine rho u v Hrho1).
Qed.

Lemma lyapunov_state_upper_excess (rho u v : R) :
  2 * (u * u + v * v) - SatiatedDelayV rho u v
  = (1 - rho) * ((u + rho * v) * (u + rho * v)) + 2 * (1 - rho * rho) * (v * v).
Proof.
  intros.
  unfold SatiatedDelayV.
  nra.
Qed.

Lemma lyapunov_state_upper (rho u v : R) :
  0 < rho -> rho < 1 ->
  SatiatedDelayV rho u v <= 2 * (u * u + v * v).
Proof.
  intros Hrho0 Hrho1.
  pose proof (lyapunov_state_upper_excess rho u v) as Heq.
  assert (Hnonneg : 0 <= 2 * (u * u + v * v) - SatiatedDelayV rho u v).
  {
    rewrite Heq.
    apply Rplus_le_le_0_compat.
    - apply Rmult_le_pos; [ apply Rlt_le; lra | apply Rle_0_sqr ].
    - assert (Hs : 2 * (1 - rho * rho) = 2 * (1 - rho) * (1 + rho)) by nra.
      rewrite Hs.
      apply Rmult_le_pos; [ apply Rmult_le_pos; [ lra | lra ] | apply Rle_0_sqr ].
  }
  nra.
Qed.

Lemma lyapunov_state_upper_ge (rho u v : R) :
  0 < rho -> rho < 1 -> 2 * (u * u + v * v) >= SatiatedDelayV rho u v.
Proof.
  intros Hrho0 Hrho1.
  apply Rle_ge.
  apply lyapunov_state_upper; assumption.
Qed.

(* --- Lower (definiteness) bound for the form: division-free square  *)
(*     excess identity + nonneg corollary; this is what turns the      *)
(*     telescoping equality into an energy budget (nra/lra only).      *)

Lemma lyapunov_state_lower_excess (rho u v : R) :
  (1 + rho) * SatiatedDelayV rho u v
  = ((1 + rho) * u - rho * (1 - rho) * v)
      * ((1 + rho) * u - rho * (1 - rho) * v)
    + 4 * (rho * rho * rho) * (v * v).
Proof.
  intros.
  unfold SatiatedDelayV.
  nra.
Qed.

Lemma lyapunov_state_lower_nonneg (rho u v : R) :
  0 < rho -> 0 <= SatiatedDelayV rho u v.
Proof.
  intros Hrho0.
  apply (Rmult_le_reg_l (1 + rho) 0 (SatiatedDelayV rho u v)).
  - lra.
  - rewrite Rmult_0_r.
    rewrite lyapunov_state_lower_excess.
    apply Rplus_le_le_0_compat.
    + apply Rle_0_sqr.
    + apply Rmult_le_pos; [ | apply Rle_0_sqr ].
      assert (Hrr : 0 <= rho * rho).
      { apply Rmult_le_pos; apply Rlt_le; exact Hrho0. }
      apply Rmult_le_pos; [ lra | ].
      apply Rmult_le_pos; [ exact Hrr | apply Rlt_le; exact Hrho0 ].
Qed.

Lemma delay_map_lyapunov_two_step_contraction (rho a b : R) :
  0 < rho -> rho < 1 ->
  SatiatedDelayV rho
    (SatiatedDelayMap rho (SatiatedDelayMap rho a b) a) (SatiatedDelayMap rho a b)
  <= (1 - 2 * rho ^ 4 * (1 - rho)) * SatiatedDelayV rho a b.
Proof.
  intros Hrho0 Hrho1.
  set (c := 4 * rho * (1 - rho)).
  set (w := SatiatedDelayMap rho a b).
  set (m := 2 * rho ^ 4 * (1 - rho)).
  fold w.
  assert (Hw : SatiatedDelayV rho w a = SatiatedDelayV rho a b - c * (a * a)).
  { unfold c, w. exact (delay_map_lyapunov_decrement rho a b Hrho0 Hrho1). }
  assert (Hz : SatiatedDelayV rho (SatiatedDelayMap rho w a) w
               = SatiatedDelayV rho w a - c * (w * w)).
  { unfold c. exact (delay_map_lyapunov_decrement rho w a Hrho0 Hrho1). }
  assert (Htwo : SatiatedDelayV rho (SatiatedDelayMap rho w a) w
                 = SatiatedDelayV rho a b - c * (a * a + w * w)).
  { rewrite Hz, Hw. nra. }
  rewrite Htwo.
  assert (Hc : 0 <= c).
  {
    unfold c.
    assert (Hc1 : 0 <= 4 * rho).
    { apply Rmult_le_pos; [lra | apply Rlt_le; exact Hrho0]. }
    assert (Hc2 : 0 <= 1 - rho) by (apply Rlt_le; lra).
    apply Rmult_le_pos; [exact Hc1 | exact Hc2].
  }
  assert (Hform : a * a + w * w >= (rho * rho * rho) * (a * a + b * b)).
  { unfold w. exact (two_variable_form_pow3_lower rho a b Hrho0 Hrho1). }
  assert (Hup : 2 * (a * a + b * b) >= SatiatedDelayV rho a b).
  { exact (lyapunov_state_upper_ge rho a b Hrho0 Hrho1). }
  assert (Hm : 0 <= m).
  {
    unfold m.
    apply Rmult_le_pos; [ | lra ].
    apply Rmult_le_pos; [ lra | apply pow_le; lra ].
  }
  assert (HcsA : (c * (rho * rho * rho)) * (a * a + b * b) <= c * (a * a + w * w)).
  {
    rewrite (Rmult_assoc c (rho * rho * rho) (a * a + b * b)).
    apply Rmult_le_compat_l; [ exact Hc | apply Rge_le; exact Hform ].
  }
  assert (Hmup : m * SatiatedDelayV rho a b <= m * (2 * (a * a + b * b))).
  { apply Rmult_le_compat_l; [ exact Hm | apply Rge_le; exact Hup ]. }
  assert (HmVS : m * SatiatedDelayV rho a b <= 2 * m * (a * a + b * b)).
  {
    assert (Hp : m * (2 * (a * a + b * b)) = 2 * m * (a * a + b * b)) by nra.
    rewrite <- Hp.
    exact Hmup.
  }
  assert (Hx : c * (rho * rho * rho) = 2 * m).
  { unfold c, m; simpl; nra. }
  assert (H : m * SatiatedDelayV rho a b <= (c * (rho * rho * rho)) * (a * a + b * b)).
  {
    nra.
  }
  assert (Hfinal : SatiatedDelayV rho a b - c * (a * a + w * w)
                   <= (1 - m) * SatiatedDelayV rho a b).
  {
    assert (HmA : m * SatiatedDelayV rho a b <= c * (a * a + w * w)).
    { exact (Rle_trans _ _ _ H HcsA). }
    lra.
  }
  exact Hfinal.
Qed.

Lemma delay_map_lyapunov_energy_telescoping
      (rho a b : R) (d : nat -> R) (N : nat) :
  0 < rho -> rho < 1 ->
  d 0%nat = a ->
  d 1%nat = SatiatedDelayMap rho a b ->
  (forall t, d (S (S t)) = SatiatedDelayMap rho (d (S t)) (d t)) ->
  (4 * rho * (1 - rho)) * sum_f_R0 (fun t => d (S t) * d (S t)) N
  = SatiatedDelayV rho (d 1%nat) (d 0%nat)
    - SatiatedDelayV rho (d (S (S N))) (d (S N)).
Proof.
  intros Hrho0 Hrho1 Hd0 Hd1 Hrec.
  induction N as [ | N IH ].
  - simpl.
    rewrite (Hrec 0%nat).
    change (d (S 0%nat)) with (d 1%nat).
    rewrite Hd0, Hd1.
    set (mab := SatiatedDelayMap rho a b).
    assert (Hdec : SatiatedDelayV rho (SatiatedDelayMap rho mab a) mab
                   = SatiatedDelayV rho mab a - (4 * rho * (1 - rho)) * (mab * mab)).
    { subst mab. apply delay_map_lyapunov_decrement; assumption. }
    rewrite Hdec.
    nra.
  - assert (Hsum : sum_f_R0 (fun t => d (S t) * d (S t)) (S N)
                   = sum_f_R0 (fun t => d (S t) * d (S t)) N
                     + d (S (S N)) * d (S (S N))).
    { exact (tech5 (fun t => d (S t) * d (S t)) N). }
    rewrite Hsum.
    assert (Hdist : (4 * rho * (1 - rho))
                      * (sum_f_R0 (fun t => d (S t) * d (S t)) N + d (S (S N)) * d (S (S N)))
                    = (4 * rho * (1 - rho)) * sum_f_R0 (fun t => d (S t) * d (S t)) N
                      + (4 * rho * (1 - rho)) * (d (S (S N)) * d (S (S N)))) by nra.
    rewrite Hdist, IH.
    assert (HrecN : d (S (S (S N))) = SatiatedDelayMap rho (d (S (S N))) (d (S N))).
    { exact (Hrec (S N)). }
    rewrite HrecN.
    assert (HdecN : SatiatedDelayV rho (SatiatedDelayMap rho (d (S (S N))) (d (S N))) (d (S (S N)))
                    = SatiatedDelayV rho (d (S (S N))) (d (S N))
                      - (4 * rho * (1 - rho)) * (d (S (S N)) * d (S (S N)))).
    { apply delay_map_lyapunov_decrement; assumption. }
    rewrite HdecN.
    nra.
Qed.

(* --- Finite-horizon energy budget: telescope equality + definiteness *)
(*     V >= 0 remove the last by-hand step; kept in multiplied (no     *)
(*     division) form per project convention.                          *)

Lemma delay_map_lyapunov_energy_budget
      (rho a b : R) (d : nat -> R) (N : nat) :
  0 < rho -> rho < 1 ->
  d 0%nat = a ->
  d 1%nat = SatiatedDelayMap rho a b ->
  (forall t, d (S (S t)) = SatiatedDelayMap rho (d (S t)) (d t)) ->
  (4 * rho * (1 - rho)) * sum_f_R0 (fun t => d (S t) * d (S t)) N
  <= SatiatedDelayV rho (d 1%nat) (d 0%nat).
Proof.
  intros Hrho0 Hrho1 Hd0 Hd1 Hrec.
  pose proof (delay_map_lyapunov_energy_telescoping rho a b d N Hrho0 Hrho1 Hd0 Hd1 Hrec) as Htel.
  rewrite Htel.
  assert (Hterm : 0 <= SatiatedDelayV rho (d (S (S N))) (d (S N)))
    by (apply lyapunov_state_lower_nonneg; exact Hrho0).
  lra.
Qed.

(* --- Iterated two-step rate: theta >= 0 via a square identity on     *)
(*     rho, then the geometric bound on even-time states.             *)

Lemma delay_map_lyapunov_theta_nonneg (rho : R) :
  0 < rho -> rho < 1 -> 0 <= 1 - 2 * rho ^ 4 * (1 - rho).
Proof.
  intros Hrho0 Hrho1.
  assert (Hr1 : rho <= 1) by (apply Rlt_le; exact Hrho1).
  assert (Hro : 0 <= rho) by (apply Rlt_le; exact Hrho0).
  assert (Hrho3 : (rho * rho) * rho <= 1).
  {
    assert (Hrr : 0 <= rho * rho) by (apply Rmult_le_pos; exact Hro; exact Hro).
    assert (Hrr1 : rho * rho <= rho).
    {
      assert (Hrr1b : rho * rho <= rho * 1) by (apply Rmult_le_compat_l; [ exact Hro | exact Hr1 ]).
      assert (Hc : rho * 1 = rho) by nra.
      rewrite Hc in Hrr1b; exact Hrr1b.
    }
    assert (Hrr1c : rho * rho <= 1) by (exact (Rle_trans _ _ _ Hrr1 Hr1)).
    assert (Hr3l : (rho * rho) * rho <= (rho * rho) * 1)
      by (apply Rmult_le_compat_l; [ exact Hrr | exact Hr1 ]).
    assert (Hrl : (rho * rho) * 1 = rho * rho) by nra.
    rewrite Hrl in Hr3l.
    exact (Rle_trans _ _ _ Hr3l Hrr1c).
  }
  assert (Hrho4 : rho ^ 4 <= rho).
  {
    assert (Heq4 : rho ^ 4 = rho * ((rho * rho) * rho)) by (simpl; nra).
    rewrite Heq4.
    assert (Hmul : rho * ((rho * rho) * rho) <= rho * 1)
      by (apply Rmult_le_compat_l; [ exact Hro | exact Hrho3 ]).
    rewrite Rmult_1_r in Hmul.
    exact Hmul.
  }
  assert (Hfour : 4 * rho * (1 - rho) <= 1).
  {
    assert (Hs : 1 - 4 * rho * (1 - rho) = (2 * rho - 1) * (2 * rho - 1)) by nra.
    assert (Hsq : 0 <= (2 * rho - 1) * (2 * rho - 1)) by apply Rle_0_sqr.
    rewrite <- Hs in Hsq.
    nra.
  }
  assert (Hrho1ge : 0 <= 1 - rho) by (apply Rlt_le; lra).
  assert (Hpr : rho ^ 4 * (1 - rho) <= rho * (1 - rho)).
  {
    apply Rmult_le_compat_r; [ exact Hrho1ge | exact Hrho4 ].
  }
  assert (H2b : 2 * rho * (1 - rho) <= 4 * rho * (1 - rho)).
  {
    assert (Hro2 : 0 <= rho * (1 - rho)).
    { apply Rmult_le_pos; [ exact Hro | exact Hrho1ge ]. }
    nra.
  }
  assert (Hm1 : 2 * rho ^ 4 * (1 - rho) <= 1).
  { nra. }
  nra.
Qed.

Fixpoint delay_map_two_step_iter (rho a b : R) (n : nat) : R * R :=
  match n with
  | O => (a, b)
  | S m =>
      let (x, y) := delay_map_two_step_iter rho a b m in
      (SatiatedDelayMap rho (SatiatedDelayMap rho x y) x, SatiatedDelayMap rho x y)
  end.

Lemma delay_map_lyapunov_two_step_iterate (rho a b : R) (n : nat) :
  0 < rho -> rho < 1 ->
  SatiatedDelayV rho (fst (delay_map_two_step_iter rho a b n))
                     (snd (delay_map_two_step_iter rho a b n))
  <= (1 - 2 * rho ^ 4 * (1 - rho)) ^ n * SatiatedDelayV rho a b.
Proof.
  intros Hrho0 Hrho1.
  induction n as [ | n IH ].
  - simpl. nra.
  - assert (Ht : 0 <= 1 - 2 * rho ^ 4 * (1 - rho))
      by (apply delay_map_lyapunov_theta_nonneg; assumption).
    cbn [delay_map_two_step_iter].
    destruct (delay_map_two_step_iter rho a b n) as [x y].
    cbn [fst snd].
    assert (Hc : SatiatedDelayV rho
                   (SatiatedDelayMap rho (SatiatedDelayMap rho x y) x)
                   (SatiatedDelayMap rho x y)
                 <= (1 - 2 * rho ^ 4 * (1 - rho)) * SatiatedDelayV rho x y).
    { apply delay_map_lyapunov_two_step_contraction; assumption. }
    assert (Hmul : (1 - 2 * rho ^ 4 * (1 - rho)) * SatiatedDelayV rho x y
                   <= (1 - 2 * rho ^ 4 * (1 - rho))
                      * ((1 - 2 * rho ^ 4 * (1 - rho)) ^ n * SatiatedDelayV rho a b)).
    { apply Rmult_le_compat_l; [ exact Ht | exact IH ]. }
    assert (Hpow : (1 - 2 * rho ^ 4 * (1 - rho)) * (1 - 2 * rho ^ 4 * (1 - rho)) ^ n
                   * SatiatedDelayV rho a b
                   = (1 - 2 * rho ^ 4 * (1 - rho)) ^ (S n) * SatiatedDelayV rho a b).
    { rewrite tech_pow_Rmult. reflexivity. }
    assert (Hassoc : (1 - 2 * rho ^ 4 * (1 - rho))
                       * ((1 - 2 * rho ^ 4 * (1 - rho)) ^ n * SatiatedDelayV rho a b)
                     = (1 - 2 * rho ^ 4 * (1 - rho)) * (1 - 2 * rho ^ 4 * (1 - rho)) ^ n
                       * SatiatedDelayV rho a b) by nra.
    rewrite <- Hpow.
    rewrite <- Hassoc.
    exact (Rle_trans _ _ _ Hc Hmul).
Qed.
